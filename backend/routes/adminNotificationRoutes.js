const express = require('express');

const router = express.Router();

const {
  getAdminNotifications,
  markAdminNotificationAsRead,
  markAllAdminNotificationsAsRead,
  deleteAdminNotification,
  clearAllAdminNotifications,
} = require('../controllers/adminNotificationController');


router.get('/', getAdminNotifications);

router.patch(
  '/read-all',
  markAllAdminNotificationsAsRead
);

router.patch(
  '/:id/read',
  markAdminNotificationAsRead
);

router.delete(
  '/:id',
  deleteAdminNotification
);

router.delete(
  '/',
  clearAllAdminNotifications
);


module.exports = router;