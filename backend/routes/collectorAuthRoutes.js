const express = require('express');

const router = express.Router();

const authenticateUser =
  require('../middleware/authMiddleware');

const {
  loginCollector,
  changePassword,
} = require(
  '../controllers/collectorAuthController'
);

// ==========================================================
// COLLECTOR LOGIN
// POST /api/collector-auth/login
// ==========================================================

router.post(
  '/login',
  loginCollector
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