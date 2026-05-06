const express = require("express");
const router = express.Router();
const auth = require("../middleware/auth");
const { User, Transaction, Session } = require("../models/index");

router.get("/", auth, async (req, res) => {
  try {
    const user = await User.findByPk(req.user.id, {
      attributes: ["timeBalance", "totalHoursTaught", "totalHoursLearned"],
    });
    const transactions = await Transaction.findAll({
      where: { userId: req.user.id },
      include: [{ model: Session, attributes: ["skill", "scheduledAt"] }],
      order: [["createdAt", "DESC"]],
      limit: 50,
    });
    res.json({
      balance: user.timeBalance,
      balanceHours: (user.timeBalance / 60).toFixed(1),
      totalHoursTaught: user.totalHoursTaught,
      totalHoursLearned: user.totalHoursLearned,
      transactions,
    });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;
