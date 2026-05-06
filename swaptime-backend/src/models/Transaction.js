const { DataTypes } = require("sequelize");
const sequelize = require("../db");

const Transaction = sequelize.define("Transaction", {
  id: { type: DataTypes.INTEGER, autoIncrement: true, primaryKey: true },
  userId: { type: DataTypes.INTEGER, allowNull: false },
  type: { type: DataTypes.ENUM("credit", "debit"), allowNull: false },
  amount: { type: DataTypes.INTEGER, allowNull: false },
  reason: { type: DataTypes.STRING, allowNull: false },
  sessionId: { type: DataTypes.INTEGER, defaultValue: null },
  balanceAfter: { type: DataTypes.INTEGER, allowNull: false },
});

module.exports = Transaction;
