const express = require("express");
const router = express.Router();
const { Op } = require("sequelize");
const auth = require("../middleware/auth");
const { User, Skill } = require("../models/index");

router.get("/me", auth, async (req, res) => {
  try {
    const user = await User.findByPk(req.user.id, {
      attributes: { exclude: ["password"] },
      include: [{ model: Skill, as: "skills" }],
    });
    res.json(user);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.put("/me", auth, async (req, res) => {
  try {
    const { name, bio, avatar, learningGoals } = req.body;
    await User.update(
      { name, bio, avatar, learningGoals },
      { where: { id: req.user.id } },
    );
    const user = await User.findByPk(req.user.id, {
      attributes: { exclude: ["password"] },
      include: [{ model: Skill, as: "skills" }],
    });
    res.json(user);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.post("/me/skills", auth, async (req, res) => {
  try {
    const { name, category, level, description } = req.body;
    await Skill.create({
      userId: req.user.id,
      name,
      category,
      level,
      description,
    });
    const user = await User.findByPk(req.user.id, {
      attributes: { exclude: ["password"] },
      include: [{ model: Skill, as: "skills" }],
    });
    res.json(user);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.delete("/me/skills/:skillId", auth, async (req, res) => {
  try {
    await Skill.destroy({
      where: { id: req.params.skillId, userId: req.user.id },
    });
    const user = await User.findByPk(req.user.id, {
      attributes: { exclude: ["password"] },
      include: [{ model: Skill, as: "skills" }],
    });
    res.json(user);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// ⚠️ MUST be before /:id
router.get("/match/skills", auth, async (req, res) => {
  try {
    const { q, category } = req.query;
    if (!q) return res.status(400).json({ message: "Query required" });

    const skillWhere = { name: { [Op.like]: `%${q}%` } };
    if (category) skillWhere.category = { [Op.like]: `%${category}%` };

    const users = await User.findAll({
      where: { id: { [Op.ne]: req.user.id } },
      attributes: { exclude: ["password"] },
      include: [{ model: Skill, as: "skills", where: skillWhere }],
      order: [["rating", "DESC"]],
      limit: 20,
    });
    res.json(users);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.get("/:id", auth, async (req, res) => {
  try {
    const user = await User.findByPk(req.params.id, {
      attributes: { exclude: ["password"] },
      include: [{ model: Skill, as: "skills" }],
    });
    if (!user) return res.status(404).json({ message: "User not found" });
    res.json(user);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;
