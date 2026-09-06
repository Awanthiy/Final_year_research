const express = require('express');

const router = express.Router();

const {
  createAdvanceRequest,
  getMyAdvanceRequests,
  getAllAdvanceRequests,
  getAdvanceRequestById,
  approveAdvanceRequest,
  rejectAdvanceRequest,
} = require('../controllers/advanceRequestController');

// authMiddleware is exported directly
const authenticateUser =
  require('../middleware/authMiddleware');

// ==========================================================
// FARMER
// ==========================================================

// POST /api/advance-requests
router.post(
  '/',
  authenticateUser,
  createAdvanceRequest
);

// GET /api/advance-requests/my
router.get(
  '/my',
  authenticateUser,
  getMyAdvanceRequests
);

// ==========================================================
// ADMIN
// ==========================================================

// GET /api/advance-requests/admin
router.get(
  '/admin',
  getAllAdvanceRequests
);

// GET /api/advance-requests/admin/:id
router.get(
  '/admin/:id',
  getAdvanceRequestById
);

// PATCH /api/advance-requests/admin/:id/approve
router.patch(
  '/admin/:id/approve',
  approveAdvanceRequest
);

// PATCH /api/advance-requests/admin/:id/reject
router.patch(
  '/admin/:id/reject',
  rejectAdvanceRequest
);

module.exports = router;