const express = require("express");
const router = express.Router();
const { Op } = require("sequelize");
const auth = require("../middleware/auth");
const { User, Skill } = require("../models/index");

// ✅ categories FIRST — before the '/' catch-all
router.get("/categories", auth, async (req, res) => {
  try {
    const rows = await Skill.findAll({
      attributes: ["category"],
      group: ["category"],
    });
    res.json(rows.map((r) => r.category));
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.get("/", auth, async (req, res) => {
  try {
    const { q, category } = req.query;
    const skillWhere = {};
    if (q) skillWhere.name = { [Op.like]: `%${q}%` };
    if (category) skillWhere.category = { [Op.like]: `%${category}%` };
    const hasFilter = Object.keys(skillWhere).length > 0;

    const users = await User.findAll({
      where: { id: { [Op.ne]: req.user.id } },
      attributes: ["id", "name", "avatar", "rating", "reviewCount"],
      include: [
        {
          model: Skill,
          as: "skills",
          where: hasFilter ? skillWhere : undefined,
          required: true,
        },
      ],
      order: [["rating", "DESC"]],
    });

    const cards = [];
    users.forEach((u) => {
      u.skills.forEach((s) => {
        cards.push({
          teacher: {
            _id: u.id,
            id: u.id,
            name: u.name,
            avatar: u.avatar,
            rating: u.rating,
            reviewCount: u.reviewCount,
          },
          skill: {
            _id: s.id,
            id: s.id,
            name: s.name,
            category: s.category,
            level: s.level,
            description: s.description,
          },
        });
      });
    });

    res.json(cards);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;
