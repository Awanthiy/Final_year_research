const express = require("express");

const router = express.Router();

const {
  getFarmerNotifications,
  sendNotificationToFarmer,
  markNotificationAsRead,
  markAllNotificationsAsRead,
} = require("../controllers/farmerNotificationController");

const authenticateUser = require("../middleware/authMiddleware");


// Farmer notifications
router.get(
  "/",
  authenticateUser,
  getFarmerNotifications
);


// Farmer marks one notification as read
router.patch(
  "/:id/read",
  authenticateUser,
  markNotificationAsRead
);


// Farmer marks all notifications as read
router.patch(
  "/read-all",
  authenticateUser,
  markAllNotificationsAsRead
);


// Admin sends notification to farmer
// Put this BEFORE /:id/read
router.post(
  "/admin/send",
  authenticateUser,
  sendNotificationToFarmer
);


module.exports = router;