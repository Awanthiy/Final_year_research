const express = require("express");
const cors = require("cors");
const path = require("path");
const fs = require("fs");

require("dotenv").config();

// ==========================================================
// ROUTES
// ==========================================================

const authRoutes = require("./routes/authRoutes");
const farmerRoutes = require("./routes/farmerRoutes");

const adminAuthRoutes = require("./routes/adminAuthRoutes");
const adminFarmerRoutes = require("./routes/adminFarmerRoutes");
const adminCollectorRoutes = require("./routes/adminCollectorRoutes");
const adminSearchRoutes = require("./routes/adminSearchRoutes");

const collectorAuthRoutes = require("./routes/collectorAuthRoutes");
const collectionRoutes = require("./routes/collectionRoutes");
const notificationRoutes = require("./routes/notificationRoutes");
const adminNotificationRoutes = require("./routes/adminNotificationRoutes");
const reportRoutes = require("./routes/reportRoutes");
const farmerNotificationRoutes = require("./routes/farmerNotificationRoutes");
const advanceRequestRoutes = require("./routes/advanceRequestRoutes");
const adminSettingsRoutes = require("./routes/adminSettingsRoutes");

// ==========================================================
// APP
// ==========================================================

const app = express();

// ==========================================================
// UPLOAD DIRECTORY
// ==========================================================

const uploadsDirectory = path.join(
  __dirname,
  "uploads"
);

const adminProfilesDirectory = path.join(
  uploadsDirectory,
  "admin-profiles"
);

if (!fs.existsSync(adminProfilesDirectory)) {
  fs.mkdirSync(
    adminProfilesDirectory,
    {
      recursive: true,
    }
  );
}

console.log(
  "Admin profile directory:",
  adminProfilesDirectory
);

// ==========================================================
// MIDDLEWARE
// ==========================================================

app.use(
  cors({
    origin: true,
    credentials: true,
  })
);

app.use(
  express.json()
);

app.use(
  express.urlencoded({
    extended: true,
  })
);

// ==========================================================
// STATIC UPLOADS
// ==========================================================

app.use(
  "/uploads",
  express.static(
    uploadsDirectory
  )
);

// ==========================================================
// ROUTES
// ==========================================================

app.use(
  "/api/auth",
  authRoutes
);

app.use(
  "/api/farmers",
  farmerRoutes
);

app.use(
  "/api/admin-auth",
  adminAuthRoutes
);

app.use(
  "/api/collector-auth",
  collectorAuthRoutes
);

app.use(
  "/api/admin/farmers",
  adminFarmerRoutes
);

app.use(
  "/api/admin/collectors",
  adminCollectorRoutes
);

// ==========================================================
// ADMIN SEARCH
// ==========================================================

app.use(
  "/api/admin",
  adminSearchRoutes
);

app.use(
  "/api/collections",
  collectionRoutes
);

app.use(
  "/api/reports",
  reportRoutes
);

app.use(
  "/api/notifications",
  notificationRoutes
);

app.use(
  "/api/admin-notifications",
  adminNotificationRoutes
);

app.use(
  "/api/farmer-notifications",
  farmerNotificationRoutes
);

app.use(
  "/api/advance-requests",
  advanceRequestRoutes
);

app.use(
  "/api/admin/settings",
  adminSettingsRoutes
);

// ==========================================================
// HEALTH CHECK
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
// API 404 HANDLER
// ==========================================================

app.use(
  (req, res, next) => {
    if (
      req.path.startsWith("/api/")
    ) {
      return res.status(404).json({
        success: false,
        message:
          `API route not found: ${req.method} ${req.originalUrl}`,
      });
    }

    next();
  }
);

// ==========================================================
// GLOBAL ERROR HANDLER
// ==========================================================

app.use(
  (
    err,
    req,
    res,
    next
  ) => {
    console.error(
      "Unhandled server error:",
      err
    );

    return res.status(500).json({
      success: false,
      message:
        err.message ||
        "Internal server error",
    });
  }
);

// ==========================================================
// VERCEL EXPORT
// ==========================================================

module.exports = app;

// ==========================================================
// LOCAL DEVELOPMENT
// ==========================================================

if (
  require.main === module
) {
  const PORT =
    process.env.PORT || 5000;

  app.listen(
    PORT,
    () => {
      console.log(
        `Server running on port ${PORT}`
      );

      console.log(
        `Profile images available at: http://localhost:${PORT}/uploads/admin-profiles/`
      );
    }
  );
}