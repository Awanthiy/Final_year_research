const express = require('express');

const router = express.Router();

const {
  createCollection,
  getAllCollections,
} = require('../controllers/collectionController');

// Create collection from collector app
router.post(
  '/',
  createCollection
);

// Get all collections for admin
router.get(
  '/',
  getAllCollections
);

module.exports = router;