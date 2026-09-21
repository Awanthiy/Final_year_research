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
// ROLE GUARD — FARMER ONLY
// ==========================================================

function requireFarmer(req, res, next) {
  if (!req.user || req.user.role !== 'farmer') {
    return res.status(403).json({
      success: false,
      message: 'Farmer account required.',
    });
  }

  next();
}

// ==========================================================
// FARMER PROFILE
// ==========================================================

router.get(
  '/profile',
  authenticateUser,
  requireFarmer,
  getFarmerProfile
);

router.put(
  '/profile',
  authenticateUser,
  requireFarmer,
  updateFarmerProfile
);

// ==========================================================
// FARMER PASSBOOK
// ==========================================================

router.get(
  '/passbook',
  authenticateUser,
  requireFarmer,
  getFarmerPassbook
);

// ==========================================================
// FARMER COLLECTIONS
// ==========================================================

router.get(
  '/collections',
  authenticateUser,
  requireFarmer,
  getFarmerCollections
);

// ==========================================================
// FARMER EARNINGS
// ==========================================================

router.get(
  '/earnings',
  authenticateUser,
  requireFarmer,
  getFarmerEarnings
);

module.exports = router;