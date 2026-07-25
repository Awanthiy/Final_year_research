const express = require('express');
const router = express.Router();
const { loginWithPassword } = require('../controllers/authController');

router.post('/login/password', loginWithPassword);

module.exports = router;