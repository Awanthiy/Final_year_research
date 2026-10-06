const express = require('express');

const router = express.Router();

// Adjust these paths/names to match your project
const authMiddleware = require('../middleware/authMiddleware');
const adminOnly = require('../middleware/adminOnly');

const {
  getAdminNotifications,
  markAdminNotificationAsRead,
  markAllAdminNotificationsAsRead,
  deleteAdminNotification,
  clearAllAdminNotifications,
} = require('../controllers/adminNotificationController');

// Every route below requires a logged-in admin
router.use(authMiddleware, adminOnly);

router.get('/', getAdminNotifications);

router.patch('/read-all', markAllAdminNotificationsAsRead);

router.patch('/:id/read', markAdminNotificationAsRead);

router.delete('/:id', deleteAdminNotification);

router.delete('/', clearAllAdminNotifications);

module.exports = router;