const express = require('express');

const router = express.Router();

const authenticateUser =
  require('../middleware/authMiddleware');

const {
  loginCollector,
  sendCollectorLoginOtp,
  verifyCollectorLoginOtp,
  changePassword,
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

module.exports = router;