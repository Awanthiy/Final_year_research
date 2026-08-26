const express = require('express');

const router = express.Router();

const {
  getAllFarmers,
  getFarmerById,
  approveFarmer,
  rejectFarmer,
  getFarmerSummary,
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
// SINGLE FARMER
// ==========================================================

router.get(
  '/:farmerId',
  getFarmerById
);

// ==========================================================
// APPROVE
// ==========================================================

router.patch(
  '/:farmerId/approve',
  approveFarmer
);

// ==========================================================
// REJECT
// ==========================================================

router.patch(
  '/:farmerId/reject',
  rejectFarmer
);

module.exports = router;