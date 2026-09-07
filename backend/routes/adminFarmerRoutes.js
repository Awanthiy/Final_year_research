const express = require('express');

const router = express.Router();

const {
  getAllFarmers,
  getFarmerById,
  approveFarmer,
  rejectFarmer,
  getFarmerSummary,
  getFarmerCollectionSummary,
} = require('../controllers/adminFarmerController');

// ==========================================================
// FARMER SUMMARY
// ==========================================================

router.get(
  '/summary',
  getFarmerSummary
);

// ==========================================================
// ALL FARMERS
// ==========================================================

router.get(
  '/',
  getAllFarmers
);

// ==========================================================
// FARMER COLLECTION SUMMARY
// IMPORTANT:
// This route must come BEFORE /:farmerId
// ==========================================================

router.get(
  '/:farmerId/collection-summary',
  getFarmerCollectionSummary
);

// ==========================================================
// SINGLE FARMER
// ==========================================================

router.get(
  '/:farmerId',
  getFarmerById
);

// ==========================================================
// APPROVE FARMER
// ==========================================================

router.patch(
  '/:farmerId/approve',
  approveFarmer
);

// ==========================================================
// REJECT FARMER
// ==========================================================

router.patch(
  '/:farmerId/reject',
  rejectFarmer
);

module.exports = router;