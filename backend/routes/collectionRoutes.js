const express = require('express');

const router = express.Router();

const authenticateUser =
  require('../middleware/authMiddleware');

const {
  getActiveFarmersForCollector,
  findFarmerForCollector,
  createCollection,
  getMyCollections,
  getAllCollections,
  getPendingCollections,
  approveCollection,
  rejectCollection,
  syncCollections,
} =
  require('../controllers/collectionController');

// ==========================================================
// GET ACTIVE FARMERS FOR COLLECTOR
// GET /api/collections/farmers
// ==========================================================

router.get(
  '/farmers',
  authenticateUser,
  getActiveFarmersForCollector
);

// ==========================================================
// FIND FARMER
// GET /api/collections/farmers/:farmerId
// ==========================================================

router.get(
  '/farmers/:farmerId',
  authenticateUser,
  findFarmerForCollector
);

// ==========================================================
// COLLECTOR - MY COLLECTIONS
// GET /api/collections/my
// ==========================================================

router.get(
  '/my',
  authenticateUser,
  getMyCollections
);

// ==========================================================
// CREATE COLLECTION
// POST /api/collections
// ==========================================================

router.post(
  '/',
  authenticateUser,
  createCollection
);

// ==========================================================
// COLLECTOR - SYNC OFFLINE COLLECTIONS
// POST /api/collections/sync
// ==========================================================

router.post(
  '/sync',
  authenticateUser,
  syncCollections
);

// ==========================================================
// ADMIN - ALL COLLECTIONS
// GET /api/collections/admin/all
// ==========================================================

router.get(
  '/admin/all',
  getAllCollections
);

// ==========================================================
// ADMIN - PENDING COLLECTIONS
// GET /api/collections/admin/pending
// ==========================================================

router.get(
  '/admin/pending',
  getPendingCollections
);

// ==========================================================
// ADMIN - APPROVE
// PATCH /api/collections/admin/:id/approve
// ==========================================================

router.patch(
  '/admin/:id/approve',
  approveCollection
);

// ==========================================================
// ADMIN - REJECT
// PATCH /api/collections/admin/:id/reject
// ==========================================================

router.patch(
  '/admin/:id/reject',
  rejectCollection
);

module.exports = router;