const express = require('express');
const router = express.Router();
const adminNotificationController = require('../controllers/adminNotificationController');

// ==========================================================
// IMPORTANT: /read-all must come BEFORE /:id/read
// Otherwise Express matches "read-all" as an :id param
// ==========================================================

router.get(
  '/',
  adminNotificationController.getAdminNotifications
);

router.patch(
  '/read-all',
  adminNotificationController.markAllAdminNotificationsAsRead
);

router.patch(
  '/:id/read',
  adminNotificationController.markAdminNotificationAsRead
);

router.delete(
  '/:id',
  adminNotificationController.deleteAdminNotification
);

router.delete(
  '/',
  adminNotificationController.clearAllAdminNotifications
);

module.exports = router;