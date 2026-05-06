// src/migrate.js
const sequelize = require("./db");
const { User, Skill, Session, Transaction, Review } = require("./models");

async function migrate() {
  try {
    // Sync all models (creates tables)
    await sequelize.sync({ force: true });
    console.log("✅ Database synchronized");
    process.exit(0);
  } catch (err) {
    console.error("❌ Migration failed:", err.message);
    process.exit(1);
  }
}

migrate();
