
const express = require("express");
const helmet = require("helmet");
const cors = require("cors");
require("dotenv").config();

const app = express();
const PORT = process.env.PORT || 5000;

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

// Start the backend server.
app.listen(PORT, () => {
  console.log(`ResolveAI backend running on port ${PORT}`);
});
