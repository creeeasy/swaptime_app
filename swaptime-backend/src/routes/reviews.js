const express = require("express");
const router = express.Router();
const auth = require("../middleware/auth");
const { Review, Session, User } = require("../models/index");

router.post("/", auth, async (req, res) => {
  try {
    const { sessionId, rating, comment } = req.body;
    const session = await Session.findByPk(sessionId, {
      include: [
        { model: User, as: "teacher", attributes: ["id", "name"] },
        { model: User, as: "learner", attributes: ["id", "name"] },
      ],
    });

    if (!session) return res.status(404).json({ message: "Session not found" });
    if (session.status !== "completed")
      return res
        .status(400)
        .json({ message: "Can only review completed sessions" });

    const isTeacher = session.teacherId === req.user.id;
    const isLearner = session.learnerId === req.user.id;
    if (!isTeacher && !isLearner)
      return res.status(403).json({ message: "Not a participant" });

    const revieweeId = isTeacher ? session.learnerId : session.teacherId;
    const role = isTeacher ? "learner" : "teacher";

    const existing = await Review.findOne({
      where: { sessionId, reviewerId: req.user.id },
    });
    if (existing) return res.status(400).json({ message: "Already reviewed" });

    const review = await Review.create({
      sessionId,
      reviewerId: req.user.id,
      revieweeId,
      rating,
      comment,
      role,
    });

    if (isTeacher) await session.update({ teacherReviewed: true });
    else await session.update({ learnerReviewed: true });

    const allReviews = await Review.findAll({ where: { revieweeId } });
    const avg =
      allReviews.reduce((sum, r) => sum + r.rating, 0) / allReviews.length;
    await User.update(
      { rating: Math.round(avg * 10) / 10, reviewCount: allReviews.length },
      { where: { id: revieweeId } },
    );

    res.status(201).json(review);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.get("/user/:userId", auth, async (req, res) => {
  try {
    const reviews = await Review.findAll({
      where: { revieweeId: req.params.userId },
      include: [
        { model: User, as: "reviewer", attributes: ["id", "name", "avatar"] },
      ],
      order: [["createdAt", "DESC"]],
    });
    res.json(reviews);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;
