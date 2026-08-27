const express = require("express");

const router = express.Router();

const authenticateUser =
  require("../middleware/authMiddleware");

const {
  findFarmerForCollector,
  createCollection,
  getMyCollections,
  getAllCollections,
  getPendingCollections,
  approveCollection,
  rejectCollection,
} = require("../controllers/collectionController");

// ==========================================================
// FIND FARMER FOR COLLECTOR
// GET /api/collections/farmers/:farmerId
// ==========================================================

router.get(
  "/farmers/:farmerId",
  authenticateUser,
  findFarmerForCollector
);

// ==========================================================
// LOGGED-IN COLLECTOR COLLECTIONS
// GET /api/collections/my
// ==========================================================

router.get(
  "/my",
  authenticateUser,
  getMyCollections
);

// ==========================================================
// CREATE COLLECTION
// POST /api/collections
// ==========================================================

router.post(
  "/",
  authenticateUser,
  createCollection
);

// ==========================================================
// ADMIN - GET ALL COLLECTIONS
// GET /api/collections/admin/all
//
// NO authenticateUser
// because admin authentication is not implemented.
// ==========================================================

router.get(
  "/admin/all",
  getAllCollections
);

// ==========================================================
// ADMIN - GET PENDING COLLECTIONS
// GET /api/collections/admin/pending
// ==========================================================

router.get(
  "/admin/pending",
  getPendingCollections
);

// ==========================================================
// ADMIN - APPROVE COLLECTION
// PATCH /api/collections/admin/:id/approve
// ==========================================================

router.patch(
  "/admin/:id/approve",
  approveCollection
);

// ==========================================================
// ADMIN - REJECT COLLECTION
// PATCH /api/collections/admin/:id/reject
// ==========================================================

router.patch(
  "/admin/:id/reject",
  rejectCollection
);

module.exports = router;