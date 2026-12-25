
const express = require("express");
const helmet = require("helmet");
const cors = require("cors");
const { Pool } = require("pg");
require("dotenv").config();

const app = express();
const PORT = process.env.PORT || 5000;

const pool = new Pool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT),
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
});

app.use(helmet());
app.use(cors());
app.use(express.json());

// Check whether the backend server is running.
app.get("/health", (req, res) => {
  res.status(200).json({
    success: true,
    message: "ResolveAI backend is running",
  });
});

// Check whether PostgreSQL is connected.
app.get("/health/db", async (req, res) => {
  try {
    const result = await pool.query(
      "SELECT current_user, current_database()"
    );

    res.status(200).json({
      success: true,
      message: "Database connection successful",
      database: result.rows[0].current_database,
      user: result.rows[0].current_user,
    });
  } catch (error) {
    console.error("Database connection failed:", error.message);

    res.status(503).json({
      success: false,
      message: "Database connection failed",
    });
  }
});

// Start the backend server.
app.listen(PORT, () => {
  console.log(`ResolveAI backend running on port ${PORT}`);
});
