const express = require('express');

const router = express.Router();

const authenticateUser = require('../middleware/authMiddleware');

const {
  getFarmerProfile,
  updateFarmerProfile,
  getFarmerPassbook,
} = require('../controllers/farmerController');

// ==========================================================
// FARMER PROFILE
// ==========================================================

router.get(
  '/profile',
  authenticateUser,
  getFarmerProfile
);

router.put(
  '/profile',
  authenticateUser,
  updateFarmerProfile
);

// ==========================================================
// FARMER PASSBOOK
// ==========================================================

router.get(
  '/passbook',
  authenticateUser,
  getFarmerPassbook
);

module.exports = router;