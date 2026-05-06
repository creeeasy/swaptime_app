const User = require("./User");
const Skill = require("./Skill");
const Session = require("./Session");
const Transaction = require("./Transaction");
const Review = require("./Review");

User.hasMany(Skill, {
  foreignKey: "userId",
  as: "skills",
  onDelete: "CASCADE",
});
Skill.belongsTo(User, { foreignKey: "userId" });

Session.belongsTo(User, { foreignKey: "teacherId", as: "teacher" });
Session.belongsTo(User, { foreignKey: "learnerId", as: "learner" });

Transaction.belongsTo(User, { foreignKey: "userId" });
Transaction.belongsTo(Session, { foreignKey: "sessionId" });

Review.belongsTo(User, { foreignKey: "reviewerId", as: "reviewer" });
Review.belongsTo(User, { foreignKey: "revieweeId", as: "reviewee" });
Review.belongsTo(Session, { foreignKey: "sessionId" });

module.exports = { User, Skill, Session, Transaction, Review };
