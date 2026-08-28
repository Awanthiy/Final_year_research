const express = require("express");

const router =
  express.Router();

const {
  getReportData,
  generatePDFReport,
} =
  require("../controllers/reportController");

// ==========================================================
// ADMIN - REPORT DATA
//
// GET /api/reports?from=2026-05-01&to=2026-05-23
// ==========================================================

router.get(
  "/",
  getReportData
);

// ==========================================================
// ADMIN - GENERATE PDF
//
// GET /api/reports/pdf
//
// Example:
// /api/reports/pdf?from=2026-05-01&to=2026-05-23&type=collection
// ==========================================================

router.get(
  "/pdf",
  generatePDFReport
);

module.exports = router;