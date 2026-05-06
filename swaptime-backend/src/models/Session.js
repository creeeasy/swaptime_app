const { DataTypes } = require("sequelize");
const sequelize = require("../db");

const Session = sequelize.define("Session", {
  id: { type: DataTypes.INTEGER, autoIncrement: true, primaryKey: true },
  teacherId: { type: DataTypes.INTEGER, allowNull: false },
  learnerId: { type: DataTypes.INTEGER, allowNull: false },
  skill: { type: DataTypes.STRING, allowNull: false },
  durationHours: { type: DataTypes.FLOAT, allowNull: false },
  scheduledAt: { type: DataTypes.DATE, allowNull: false },
  status: {
    type: DataTypes.ENUM("pending", "confirmed", "completed", "cancelled"),
    defaultValue: "pending",
  },
  notes: { type: DataTypes.TEXT, defaultValue: "" },
  creditsTransferred: { type: DataTypes.INTEGER, defaultValue: 0 },
  teacherReviewed: { type: DataTypes.BOOLEAN, defaultValue: false },
  learnerReviewed: { type: DataTypes.BOOLEAN, defaultValue: false },
});

module.exports = Session;
