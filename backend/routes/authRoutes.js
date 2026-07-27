const express = require('express');
const router = express.Router();
const { loginWithPassword, register } = require('../controllers/authController');

router.post('/login/password', loginWithPassword);
router.post('/register', register);

module.exports = router;