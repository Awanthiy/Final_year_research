const express = require("express");

const router = express.Router();

const authenticateUser =
  require("../middleware/authMiddleware");

const {
  getMyNotifications,
  markNotificationAsRead,
  markAllNotificationsAsRead,
} = require("../controllers/notificationController");

// ==========================================================
// GET MY NOTIFICATIONS
// GET /api/notifications
// ==========================================================

router.get(
  "/",
  authenticateUser,
  getMyNotifications
);

// ==========================================================
// MARK ONE AS READ
// PATCH /api/notifications/:id/read
// ==========================================================

router.patch(
  "/:id/read",
  authenticateUser,
  markNotificationAsRead
);

// ==========================================================
// MARK ALL AS READ
// PATCH /api/notifications/read-all
// ==========================================================

router.patch(
  "/read-all",
  authenticateUser,
  markAllNotificationsAsRead
);

module.exports = router;