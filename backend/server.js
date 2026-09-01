const express = require("express");
const cors = require("cors");

require("dotenv").config();

// ==========================================================
// ROUTES
// ==========================================================

const authRoutes =
  require("./routes/authRoutes");

const farmerRoutes =
  require("./routes/farmerRoutes");

const adminAuthRoutes =
  require("./routes/adminAuthRoutes");

const adminFarmerRoutes =
  require("./routes/adminFarmerRoutes");

const adminCollectorRoutes =
  require("./routes/adminCollectorRoutes");

const collectorAuthRoutes =
  require("./routes/collectorAuthRoutes");

const collectionRoutes =
  require("./routes/collectionRoutes");

const notificationRoutes =
  require("./routes/notificationRoutes");

const adminNotificationRoutes =
  require("./routes/adminNotificationRoutes");

const reportRoutes =
  require("./routes/reportRoutes");

// ==========================================================
// ADMIN SETTINGS ROUTES
// ==========================================================

const adminSettingsRoutes =
  require("./routes/adminSettingsRoutes");

// ==========================================================
// APP
// ==========================================================

const app = express();

// ==========================================================
// MIDDLEWARE
// ==========================================================

app.use(cors());

app.use(express.json());

// ==========================================================
// FARMER AUTH
// ==========================================================

app.use(
  "/api/auth",
  authRoutes
);

// ==========================================================
// FARMER PROFILE
// ==========================================================

app.use(
  "/api/farmers",
  farmerRoutes
);

// ==========================================================
// ADMIN AUTH
// ==========================================================

app.use(
  "/api/admin-auth",
  adminAuthRoutes
);

// ==========================================================
// COLLECTOR AUTH
// ==========================================================

app.use(
  "/api/collector-auth",
  collectorAuthRoutes
);

// ==========================================================
// ADMIN FARMER MANAGEMENT
// ==========================================================

app.use(
  "/api/admin/farmers",
  adminFarmerRoutes
);

// ==========================================================
// ADMIN COLLECTOR MANAGEMENT
// ==========================================================

app.use(
  "/api/admin/collectors",
  adminCollectorRoutes
);

// ==========================================================
// COLLECTION MANAGEMENT
// ==========================================================

app.use(
  "/api/collections",
  collectionRoutes
);

// ==========================================================
// REPORTS
// ==========================================================

app.use(
  "/api/reports",
  reportRoutes
);

// ==========================================================
// COLLECTOR NOTIFICATIONS
// ==========================================================

app.use(
  "/api/notifications",
  notificationRoutes
);

// ==========================================================
// ADMIN NOTIFICATIONS
// ==========================================================

app.use(
  "/api/admin-notifications",
  adminNotificationRoutes
);

// ==========================================================
// ADMIN SETTINGS
// ==========================================================
// GET    /api/admin/settings
// PUT    /api/admin/settings
// ==========================================================

app.use(
  "/api/admin/settings",
  adminSettingsRoutes
);

// ==========================================================
// TEST ROUTE
// ==========================================================

app.get(
  "/",
  (req, res) => {
    res.json({
      success: true,
      message:
        "Tea Collection API is running",
    });
  }
);

// ==========================================================
// SERVER
// ==========================================================

const PORT =
  process.env.PORT || 5000;

app.listen(
  PORT,
  () => {
    console.log(
      `Server running on port ${PORT}`
    );
  }
);