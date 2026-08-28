const express = require('express');

const router = express.Router();

const authenticateUser =
  require('../middleware/authMiddleware');

const {
  getFarmerProfile,
  updateFarmerProfile,
  getFarmerPassbook,
  getFarmerCollections,
  getFarmerEarnings,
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

// ==========================================================
// FARMER COLLECTIONS
// ==========================================================

router.get(
  '/collections',
  authenticateUser,
  getFarmerCollections
);

// ==========================================================
// FARMER EARNINGS
// ==========================================================

router.get(
  '/earnings',
  authenticateUser,
  getFarmerEarnings
);

module.exports = router;