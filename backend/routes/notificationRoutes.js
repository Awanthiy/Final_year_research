const express = require("express");

const router = express.Router();

// ==========================================================
// AUTH MIDDLEWARE
// ==========================================================

const authenticateUser = require("../middleware/authMiddleware");

// ==========================================================
// DATABASE
// ==========================================================

const pool = require("../config/db");

// ==========================================================
// GET COLLECTOR NOTIFICATIONS
//
// GET /api/notifications
//
// Returns notifications for the currently logged-in collector.
// ==========================================================

router.get("/", authenticateUser, async (req, res) => {
  try {
    // --------------------------------------------------------
    // CHECK AUTHENTICATION
    // --------------------------------------------------------

    if (!req.user) {
      return res.status(401).json({
        success: false,
        message: "Authentication required",
      });
    }

    // --------------------------------------------------------
    // CHECK COLLECTOR ROLE
    // --------------------------------------------------------

    if (req.user.role !== "collector") {
      return res.status(403).json({
        success: false,
        message: "Only collectors can access notifications",
      });
    }

    // --------------------------------------------------------
    // GET COLLECTOR ID
    // --------------------------------------------------------

    const collectorId = req.user.id;

    if (!collectorId) {
      return res.status(401).json({
        success: false,
        message: "Collector ID not found in session",
      });
    }

    console.log(
      "=============================================="
    );

    console.log(
      "GET NOTIFICATIONS"
    );

    console.log(
      "Collector ID:",
      collectorId
    );

    // --------------------------------------------------------
    // GET NOTIFICATIONS
    // --------------------------------------------------------

    const [rows] = await pool.query(
      `
      SELECT
        id,
        collector_id,
        title,
        message,
        type,
        reference_id,
        is_read,
        created_at
      FROM notifications
      WHERE collector_id = ?
      ORDER BY created_at DESC, id DESC
      `,
      [collectorId]
    );

    // --------------------------------------------------------
    // DEBUG
    // --------------------------------------------------------

    console.log(
      `Notifications found: ${rows.length}`
    );

    console.log(
      rows
    );

    console.log(
      "=============================================="
    );

    // --------------------------------------------------------
    // RESPONSE
    // --------------------------------------------------------

    return res.status(200).json({
      success: true,
      count: rows.length,
      notifications: rows,
    });
  } catch (error) {
    console.error(
      "GET NOTIFICATIONS ERROR:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Failed to load notifications",
    });
  }
});

// ==========================================================
// GET UNREAD NOTIFICATION COUNT
//
// GET /api/notifications/unread-count
//
// Optional endpoint for notification badge.
// ==========================================================

router.get(
  "/unread-count",
  authenticateUser,
  async (req, res) => {
    try {
      // ------------------------------------------------------
      // CHECK AUTHENTICATION
      // ------------------------------------------------------

      if (!req.user) {
        return res.status(401).json({
          success: false,
          message: "Authentication required",
        });
      }

      // ------------------------------------------------------
      // CHECK ROLE
      // ------------------------------------------------------

      if (req.user.role !== "collector") {
        return res.status(403).json({
          success: false,
          message:
            "Only collectors can access notifications",
        });
      }

      // ------------------------------------------------------
      // GET COLLECTOR ID
      // ------------------------------------------------------

      const collectorId = req.user.id;

      if (!collectorId) {
        return res.status(401).json({
          success: false,
          message:
            "Collector ID not found in session",
        });
      }

      // ------------------------------------------------------
      // COUNT UNREAD
      // ------------------------------------------------------

      const [rows] = await pool.query(
        `
        SELECT COUNT(*) AS unread_count
        FROM notifications
        WHERE collector_id = ?
          AND is_read = 0
        `,
        [collectorId]
      );

      const unreadCount =
        Number(rows[0]?.unread_count || 0);

      return res.status(200).json({
        success: true,
        unread_count: unreadCount,
      });
    } catch (error) {
      console.error(
        "GET UNREAD COUNT ERROR:",
        error
      );

      return res.status(500).json({
        success: false,
        message:
          "Failed to load unread notification count",
      });
    }
  }
);

// ==========================================================
// MARK ONE NOTIFICATION AS READ
//
// PATCH /api/notifications/:id/read
// ==========================================================

router.patch(
  "/:id/read",
  authenticateUser,
  async (req, res) => {
    try {
      // ------------------------------------------------------
      // CHECK AUTHENTICATION
      // ------------------------------------------------------

      if (!req.user) {
        return res.status(401).json({
          success: false,
          message: "Authentication required",
        });
      }

      // ------------------------------------------------------
      // CHECK ROLE
      // ------------------------------------------------------

      if (req.user.role !== "collector") {
        return res.status(403).json({
          success: false,
          message:
            "Only collectors can update notifications",
        });
      }

      // ------------------------------------------------------
      // GET IDS
      // ------------------------------------------------------

      const collectorId = req.user.id;
      const notificationId = req.params.id;

      if (!collectorId) {
        return res.status(401).json({
          success: false,
          message:
            "Collector ID not found in session",
        });
      }

      if (!notificationId) {
        return res.status(400).json({
          success: false,
          message:
            "Notification ID is required",
        });
      }

      // ------------------------------------------------------
      // UPDATE
      //
      // IMPORTANT:
      // Only the logged-in collector can update their
      // own notification.
      // ------------------------------------------------------

      const [result] = await pool.query(
        `
        UPDATE notifications
        SET is_read = 1
        WHERE id = ?
          AND collector_id = ?
        `,
        [
          notificationId,
          collectorId,
        ]
      );

      if (result.affectedRows === 0) {
        return res.status(404).json({
          success: false,
          message:
            "Notification not found",
        });
      }

      return res.status(200).json({
        success: true,
        message:
          "Notification marked as read",
      });
    } catch (error) {
      console.error(
        "MARK NOTIFICATION READ ERROR:",
        error
      );

      return res.status(500).json({
        success: false,
        message:
          "Failed to update notification",
      });
    }
  }
);

// ==========================================================
// MARK ALL NOTIFICATIONS AS READ
//
// PATCH /api/notifications/read-all
// ==========================================================

router.patch(
  "/read-all",
  authenticateUser,
  async (req, res) => {
    try {
      // ------------------------------------------------------
      // CHECK AUTHENTICATION
      // ------------------------------------------------------

      if (!req.user) {
        return res.status(401).json({
          success: false,
          message: "Authentication required",
        });
      }

      // ------------------------------------------------------
      // CHECK ROLE
      // ------------------------------------------------------

      if (req.user.role !== "collector") {
        return res.status(403).json({
          success: false,
          message:
            "Only collectors can update notifications",
        });
      }

      // ------------------------------------------------------
      // GET COLLECTOR ID
      // ------------------------------------------------------

      const collectorId = req.user.id;

      if (!collectorId) {
        return res.status(401).json({
          success: false,
          message:
            "Collector ID not found in session",
        });
      }

      // ------------------------------------------------------
      // UPDATE ALL UNREAD NOTIFICATIONS
      // ------------------------------------------------------

      const [result] = await pool.query(
        `
        UPDATE notifications
        SET is_read = 1
        WHERE collector_id = ?
          AND is_read = 0
        `,
        [collectorId]
      );

      return res.status(200).json({
        success: true,
        message:
          "All notifications marked as read",
        updated:
          result.affectedRows,
      });
    } catch (error) {
      console.error(
        "MARK ALL NOTIFICATIONS ERROR:",
        error
      );

      return res.status(500).json({
        success: false,
        message:
          "Failed to update notifications",
      });
    }
  }
);

// ==========================================================
// EXPORT
// ==========================================================

module.exports = router;