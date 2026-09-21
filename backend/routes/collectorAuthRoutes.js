const express = require('express');

const router = express.Router();

const authenticateUser =
  require('../middleware/authMiddleware');

const {
  loginCollector,
  sendCollectorLoginOtp,
  verifyCollectorLoginOtp,
  changePassword,

  // FORGOT PASSWORD
  sendCollectorForgotPasswordOtp,
  verifyCollectorForgotPasswordOtp,
  resetCollectorPassword,
} = require(
  '../controllers/collectorAuthController'
);

// ==========================================================
// COLLECTOR LOGIN WITH PASSWORD
// POST /api/collector-auth/login
// ==========================================================

router.post(
  '/login',
  loginCollector
);

// ==========================================================
// COLLECTOR LOGIN WITH OTP
// ==========================================================

// Send OTP
// POST /api/collector-auth/login/otp/send

router.post(
  '/login/otp/send',
  sendCollectorLoginOtp
);

// Verify OTP
// POST /api/collector-auth/login/otp/verify

router.post(
  '/login/otp/verify',
  verifyCollectorLoginOtp
);

// ==========================================================
// COLLECTOR CHANGE PASSWORD
// PUT /api/collector-auth/change-password
// ==========================================================

router.put(
  '/change-password',
  authenticateUser,
  changePassword
);

// ==========================================================
// COLLECTOR FORGOT PASSWORD
// ==========================================================

// Send OTP
// POST /api/collector-auth/forgot-password/send-otp

router.post(
  '/forgot-password/send-otp',
  sendCollectorForgotPasswordOtp
);

// Verify OTP
// POST /api/collector-auth/forgot-password/verify-otp

router.post(
  '/forgot-password/verify-otp',
  verifyCollectorForgotPasswordOtp
);

// Reset password
// POST /api/collector-auth/forgot-password/reset

router.post(
  '/forgot-password/reset',
  resetCollectorPassword
);

module.exports = router;