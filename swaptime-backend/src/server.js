require("dotenv").config();
const express = require("express");
const cors = require("cors");
const morgan = require("morgan");
const sequelize = require("./db");

require("./models/index");

const authRoutes = require("./routes/auth");
const userRoutes = require("./routes/users");
const skillRoutes = require("./routes/skills");
const sessionRoutes = require("./routes/sessions");
const walletRoutes = require("./routes/wallet");
const reviewRoutes = require("./routes/reviews");

const app = express();

app.use(cors());
app.use(morgan("dev"));
app.use(express.json());

app.use("/api/auth", authRoutes);
app.use("/api/users", userRoutes);
app.use("/api/skills", skillRoutes);
app.use("/api/sessions", sessionRoutes);
app.use("/api/wallet", walletRoutes);
app.use("/api/reviews", reviewRoutes);

app.get("/api/health", (req, res) =>
  res.json({ status: "ok", app: "SwapTime" }),
);

app.use((err, req, res, next) => {
  console.error(err.stack);
  res
    .status(err.status || 500)
    .json({ message: err.message || "Internal server error" });
});

sequelize
  .sync({ alter: true })
  .then(() => {
    console.log("✅ MySQL connected & tables synced");
    app.listen(process.env.PORT || 3000, () =>
      console.log(`🚀 SwapTime running on port ${process.env.PORT || 3000}`),
    );
  })
  .catch((err) => {
    console.error("❌ DB connection error:", err);
    process.exit(1);
  });
