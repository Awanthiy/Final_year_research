const express = require("express");

const router = express.Router();

const {
  getFarmerNotifications,
  sendNotificationToFarmer,
  sendNotificationToAllFarmers,
  getSentFarmerNotifications,
  markNotificationAsRead,
  markAllNotificationsAsRead,
} = require("../controllers/farmerNotificationController");

const authenticateUser = require("../middleware/authMiddleware");

// ==========================================================
// ROLE GUARD — FARMER ONLY (does not apply to /admin/*)
// ==========================================================

function requireFarmer(req, res, next) {
  if (!req.user || req.user.role !== "farmer") {
    return res.status(403).json({
      success: false,
      message: "Farmer account required.",
    });
  }

  next();
}

// ==========================================================
// ADMIN ROUTES
// (role check is done inside the controllers)
// Keep these ABOVE the /:id routes
// ==========================================================

// Admin sends notification to one farmer
router.post(
  "/admin/send",
  authenticateUser,
  sendNotificationToFarmer
);

// Admin sends notification to ALL farmers
router.post(
  "/admin/send-all",
  authenticateUser,
  sendNotificationToAllFarmers
);

// Admin views sent notification history
router.get(
  "/admin/history",
  authenticateUser,
  getSentFarmerNotifications
);

// ==========================================================
// FARMER ROUTES
// ==========================================================

// Farmer notifications
router.get(
  "/",
  authenticateUser,
  requireFarmer,
  getFarmerNotifications
);

// Farmer marks all notifications as read
router.patch(
  "/read-all",
  authenticateUser,
  requireFarmer,
  markAllNotificationsAsRead
);

// Farmer marks one notification as read
router.patch(
  "/:id/read",
  authenticateUser,
  requireFarmer,
  markNotificationAsRead
);

module.exports = router;