const express = require('express');

const router = express.Router();

const authenticateUser =
  require('../middleware/authMiddleware');

const {
  findFarmerForCollector,
  createCollection,
  getMyCollections,
  getAllCollections,
  getPendingCollections,
  approveCollection,
  rejectCollection,
} =
  require('../controllers/collectionController');

// ==========================================================
// FIND FARMER
// ==========================================================

router.get(
  '/farmers/:farmerId',
  authenticateUser,
  findFarmerForCollector
);

// ==========================================================
// COLLECTOR - MY COLLECTIONS
// ==========================================================

router.get(
  '/my',
  authenticateUser,
  getMyCollections
);

// ==========================================================
// CREATE COLLECTION
// ==========================================================

router.post(
  '/',
  authenticateUser,
  createCollection
);

// ==========================================================
// ADMIN - ALL COLLECTIONS
// ==========================================================

router.get(
  '/admin/all',
  getAllCollections
);

// ==========================================================
// ADMIN - PENDING COLLECTIONS
// ==========================================================

router.get(
  '/admin/pending',
  getPendingCollections
);

// ==========================================================
// ADMIN - APPROVE
// ==========================================================

router.patch(
  '/admin/:id/approve',
  approveCollection
);

// ==========================================================
// ADMIN - REJECT
// ==========================================================

router.patch(
  '/admin/:id/reject',
  rejectCollection
);

module.exports = router;