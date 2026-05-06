const express = require("express");
const router = express.Router();
const { Op } = require("sequelize");
const auth = require("../middleware/auth");
const { Session, User, Transaction } = require("../models/index");

const teacherAttrs = ["id", "name", "avatar", "rating", "bio"];
const learnerAttrs = ["id", "name", "avatar", "rating"];

router.post("/", auth, async (req, res) => {
  try {
    const { teacherId, skill, durationHours, scheduledAt, notes } = req.body;
    if (parseInt(teacherId) === req.user.id)
      return res.status(400).json({ message: "You cannot book yourself" });

    const teacher = await User.findByPk(teacherId);
    if (!teacher) return res.status(404).json({ message: "Teacher not found" });

    const cost = Math.round(durationHours * 60);
    if (req.user.timeBalance < cost)
      return res.status(400).json({
        message: `Insufficient balance. Need ${cost}min, have ${req.user.timeBalance}min.`,
      });

    const session = await Session.create({
      teacherId,
      learnerId: req.user.id,
      skill,
      durationHours,
      scheduledAt,
      notes,
      creditsTransferred: cost,
    });
    res.status(201).json(session);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.get("/", auth, async (req, res) => {
  try {
    const { role, status } = req.query;
    const where = {};
    if (role === "teacher") where.teacherId = req.user.id;
    else if (role === "learner") where.learnerId = req.user.id;
    else
      where[Op.or] = [{ teacherId: req.user.id }, { learnerId: req.user.id }];
    if (status) where.status = status;

    const sessions = await Session.findAll({
      where,
      include: [
        { model: User, as: "teacher", attributes: teacherAttrs },
        { model: User, as: "learner", attributes: learnerAttrs },
      ],
      order: [["scheduledAt", "DESC"]],
    });
    res.json(sessions);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.get("/:id", auth, async (req, res) => {
  try {
    const session = await Session.findByPk(req.params.id, {
      include: [
        { model: User, as: "teacher", attributes: teacherAttrs },
        { model: User, as: "learner", attributes: learnerAttrs },
      ],
    });
    if (!session) return res.status(404).json({ message: "Session not found" });
    res.json(session);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.patch("/:id/confirm", auth, async (req, res) => {
  try {
    const session = await Session.findByPk(req.params.id);
    console.log(session);
    if (!session) return res.status(404).json({ message: "Session not found" });
    if (session.teacherId !== req.user.id)
      return res.status(403).json({ message: "Only the teacher can confirm" });
    if (session.status !== "pending")
      return res.status(400).json({ message: "Session is not pending" });

    session.status = "confirmed";
    await session.save();
    res.json(session);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.patch("/:id/complete", auth, async (req, res) => {
  try {
    const session = await Session.findByPk(req.params.id);
    if (!session) return res.status(404).json({ message: "Session not found" });

    const isParticipant =
      session.teacherId === req.user.id || session.learnerId === req.user.id;
    if (!isParticipant)
      return res.status(403).json({ message: "Not a participant" });
    if (session.status !== "confirmed")
      return res
        .status(400)
        .json({ message: "Session must be confirmed first" });

    const cost = session.creditsTransferred;
    const learner = await User.findByPk(session.learnerId);
    const teacher = await User.findByPk(session.teacherId);

    if (learner.timeBalance < cost)
      return res
        .status(400)
        .json({ message: "Learner has insufficient balance" });

    await learner.decrement("timeBalance", { by: cost });
    await learner.increment("totalHoursLearned", { by: session.durationHours });
    await teacher.increment("timeBalance", { by: cost });
    await teacher.increment("totalHoursTaught", { by: session.durationHours });

    await Transaction.create({
      userId: learner.id,
      type: "debit",
      amount: cost,
      reason: `Learned ${session.skill} from ${teacher.name}`,
      sessionId: session.id,
      balanceAfter: learner.timeBalance - cost,
    });
    await Transaction.create({
      userId: teacher.id,
      type: "credit",
      amount: cost,
      reason: `Taught ${session.skill} to ${learner.name}`,
      sessionId: session.id,
      balanceAfter: teacher.timeBalance + cost,
    });

    session.status = "completed";
    await session.save();

    res.json({
      session,
      learnerBalance: learner.timeBalance - cost,
      teacherBalance: teacher.timeBalance + cost,
    });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.patch("/:id/cancel", auth, async (req, res) => {
  try {
    const session = await Session.findByPk(req.params.id);
    if (!session) return res.status(404).json({ message: "Session not found" });

    const isParticipant =
      session.teacherId === req.user.id || session.learnerId === req.user.id;
    if (!isParticipant)
      return res.status(403).json({ message: "Not a participant" });
    if (["completed", "cancelled"].includes(session.status))
      return res.status(400).json({ message: "Cannot cancel this session" });

    session.status = "cancelled";
    await session.save();
    res.json(session);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;
