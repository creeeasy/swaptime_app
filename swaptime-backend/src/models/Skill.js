const { DataTypes } = require("sequelize");
const sequelize = require("../db");

const Skill = sequelize.define("Skill", {
  id: { type: DataTypes.INTEGER, autoIncrement: true, primaryKey: true },
  userId: { type: DataTypes.INTEGER, allowNull: false },
  name: { type: DataTypes.STRING, allowNull: false },
  category: { type: DataTypes.STRING, defaultValue: "General" },
  level: {
    type: DataTypes.ENUM("Beginner", "Intermediate", "Expert"),
    defaultValue: "Intermediate",
  },
  description: { type: DataTypes.TEXT, defaultValue: "" },
});

module.exports = Skill;
