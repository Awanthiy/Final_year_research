const express = require("express");

const router = express.Router();

const {
  createCollector,
  getAllCollectors,
  getCollectorById,
  getRoutes,
  assignRoute,
  getCollectorFarmers,
} = require("../controllers/adminCollectorController");

/* =========================================================
   ROUTES
========================================================= */

// Get available routes
router.get("/routes", getRoutes);

// Create new collector
router.post("/", createCollector);

// Get all collectors
router.get("/", getAllCollectors);

// Get farmers belonging to collector's route
router.get(
  "/:collectorId/farmers",
  getCollectorFarmers
);

// Assign / change collector route
router.patch(
  "/:collectorId/route",
  assignRoute
);

// Get single collector
router.get(
  "/:collectorId",
  getCollectorById
);

module.exports = router;