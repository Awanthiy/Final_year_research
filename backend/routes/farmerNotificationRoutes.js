const express = require("express");

const router = express.Router();

const {
  getFarmerNotifications,
  sendNotificationToFarmer,
  markNotificationAsRead,
  markAllNotificationsAsRead,
} = require("../controllers/farmerNotificationController");

const authenticateUser = require("../middleware/authMiddleware");

// ==========================================================
// ROLE GUARD — FARMER ONLY (does not apply to /admin/send)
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


// Farmer notifications
router.get(
  "/",
  authenticateUser,
  requireFarmer,
  getFarmerNotifications
);


// Farmer marks one notification as read
router.patch(
  "/:id/read",
  authenticateUser,
  requireFarmer,
  markNotificationAsRead
);


// Farmer marks all notifications as read
router.patch(
  "/read-all",
  authenticateUser,
  requireFarmer,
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