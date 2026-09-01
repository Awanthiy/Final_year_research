const express = require("express");

const router = express.Router();

const authenticateUser =
  require("../middleware/authMiddleware");

const {
  getAdminSettings,
  updateAdminSettings,
} = require("../controllers/adminSettingsController");

// ==========================================================
// GET ADMIN SETTINGS
// GET /api/admin/settings
// ==========================================================

router.get(
  "/",
  authenticateUser,
  getAdminSettings
);

// ==========================================================
// UPDATE ADMIN SETTINGS
// PUT /api/admin/settings
// ==========================================================

router.put(
  "/",
  authenticateUser,
  updateAdminSettings
);

module.exports = router;