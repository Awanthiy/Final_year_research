const express = require("express");

const router = express.Router();

const {
  login,
  forgotPassword,
  resetPassword,
} = require("../controllers/adminAuthController");

// ==========================================================
// ADMIN LOGIN
// POST /api/admin-auth/login
// ==========================================================

router.post("/login", login);

// ==========================================================
// ADMIN FORGOT PASSWORD (SEND OTP VIA SMS)
// POST /api/admin-auth/forgot-password
// ==========================================================

router.post("/forgot-password", forgotPassword);

// ==========================================================
// ADMIN RESET PASSWORD (VERIFY OTP + SET NEW PASSWORD)
// POST /api/admin-auth/reset-password
// ==========================================================

router.post("/reset-password", resetPassword);

module.exports = router;