const express = require('express');
const router = express.Router();
const authenticateUser = require('../middleware/authMiddleware');
const { getFarmerProfile, updateFarmerProfile } = require('../controllers/farmerController');

router.get('/profile', authenticateUser, getFarmerProfile);
router.put('/profile', authenticateUser, updateFarmerProfile);

module.exports = router;