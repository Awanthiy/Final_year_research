const express = require("express");

const router = express.Router();

const {
  login,
} = require("../controllers/adminAuthController");

// ==========================================================
// ADMIN LOGIN
// POST /api/admin-auth/login
// ==========================================================

router.post("/login", login);

module.exports = router;