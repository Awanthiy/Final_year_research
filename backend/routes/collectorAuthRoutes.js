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
// Both URL styles are supported so the Flutter app works
// with either one.
// ==========================================================

// Send OTP
// POST /api/collector-auth/forgot-password/send-otp
// POST /api/collector-auth/forgot-password/otp/send

router.post(
  [
    '/forgot-password/send-otp',
    '/forgot-password/otp/send',
  ],
  sendCollectorForgotPasswordOtp
);

// Verify OTP
// POST /api/collector-auth/forgot-password/verify-otp
// POST /api/collector-auth/forgot-password/otp/verify

router.post(
  [
    '/forgot-password/verify-otp',
    '/forgot-password/otp/verify',
  ],
  verifyCollectorForgotPasswordOtp
);

// Reset password
// POST /api/collector-auth/forgot-password/reset

router.post(
  '/forgot-password/reset',
  resetCollectorPassword
);

module.exports = router;