const express = require('express');

const router = express.Router();

const {
  loginWithPassword,

  // OTP LOGIN
  sendLoginOtp,
  verifyLoginOtp,

  register,

  // FORGOT PASSWORD
  sendForgotPasswordOtp,
  verifyForgotPasswordOtp,
  resetPassword,
} = require('../controllers/authController');

// ==========================================================
// PASSWORD LOGIN
// ==========================================================

router.post(
  '/login/password',
  loginWithPassword
);

// ==========================================================
// OTP LOGIN
// ==========================================================

// Send Login OTP
router.post(
  '/login/otp/send',
  sendLoginOtp
);

// Verify Login OTP
router.post(
  '/login/otp/verify',
  verifyLoginOtp
);

// ==========================================================
// REGISTER
// ==========================================================

router.post(
  '/register',
  register
);

// ==========================================================
// FORGOT PASSWORD
// ==========================================================

// Send OTP
router.post(
  '/forgot-password/send-otp',
  sendForgotPasswordOtp
);

// Verify OTP
router.post(
  '/forgot-password/verify-otp',
  verifyForgotPasswordOtp
);

// Reset password
router.post(
  '/forgot-password/reset',
  resetPassword
);

module.exports = router;