const express = require('express');

const router = express.Router();

const authenticateUser =
  require('../middleware/authMiddleware');

const {
  findFarmerForCollector,
  createCollection,
  getMyCollections,
  getAllCollections,
} = require(
  '../controllers/collectionController'
);

// ==========================================================
// FIND FARMER FOR COLLECTOR
// ==========================================================

router.get(
  '/farmers/:farmerId',
  authenticateUser,
  findFarmerForCollector
);

// ==========================================================
// LOGGED-IN COLLECTOR COLLECTIONS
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
// ADMIN - GET ALL COLLECTIONS
// ==========================================================

router.get(
  '/admin/all',
  getAllCollections
);

module.exports = router;