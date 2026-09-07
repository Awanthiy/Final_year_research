const express = require("express");

const router = express.Router();

const {
  createAdvanceRequest,
  getMyAdvanceRequests,
  getAllAdvanceRequests,
  getAdvanceRequestById,
  approveAdvanceRequest,
  rejectAdvanceRequest,
} = require("../controllers/advanceRequestController");

const authenticateUser =
  require("../middleware/authMiddleware");

// ==========================================================
// FARMER
// ==========================================================

router.post(
  "/",
  authenticateUser,
  createAdvanceRequest
);

router.get(
  "/my",
  authenticateUser,
  getMyAdvanceRequests
);

// ==========================================================
// ADMIN
// ==========================================================

router.get(
  "/admin",
  getAllAdvanceRequests
);

router.get(
  "/admin/:id",
  getAdvanceRequestById
);

router.patch(
  "/admin/:id/approve",
  approveAdvanceRequest
);

router.patch(
  "/admin/:id/reject",
  rejectAdvanceRequest
);

module.exports = router;