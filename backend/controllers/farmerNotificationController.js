const db = require("../config/db");

// ==========================================
// HELPERS
// ==========================================

const isAdminUser = (user) =>
  Boolean(user) && user.role !== "farmer" && user.role !== "collector";

// ==========================================
// GET FARMER NOTIFICATIONS
// GET /api/farmer-notifications
// ==========================================

const getFarmerNotifications = async (req, res) => {
  try {
    const farmerId = req.user.id;

    const [rows] = await db.query(
      `
      SELECT
        id,
        farmer_id,
        title,
        message,
        type,
        is_read,
        created_at
      FROM farmer_notifications
      WHERE farmer_id = ?
      ORDER BY created_at DESC, id DESC
      `,
      [farmerId]
    );

    return res.status(200).json({
      success: true,
      notifications: rows,
    });
  } catch (error) {
    console.error("Get farmer notifications error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to load notifications",
    });
  }
};

// ==========================================
// SEND NOTIFICATION FROM ADMIN TO ONE FARMER
// POST /api/farmer-notifications/admin/send
// ==========================================

const sendNotificationToFarmer = async (req, res) => {
  try {
    // ROLE CHECK — ADMIN ONLY
    if (!isAdminUser(req.user)) {
      return res.status(403).json({
        success: false,
        message: "Only admins can send notifications to farmers",
      });
    }

    const { farmer_id, title, message, type } = req.body;

    // VALIDATION
    if (
      farmer_id === undefined ||
      farmer_id === null ||
      String(farmer_id).trim() === ""
    ) {
      return res.status(400).json({
        success: false,
        message: "farmer_id is required",
      });
    }

    if (!title || !String(title).trim()) {
      return res.status(400).json({
        success: false,
        message: "Notification title is required",
      });
    }

    if (!message || !String(message).trim()) {
      return res.status(400).json({
        success: false,
        message: "Notification message is required",
      });
    }

    // FIND FARMER (supports 14 or FRM00014)
    const farmerValue = String(farmer_id).trim();

    const [farmerRows] = await db.query(
      `
      SELECT
        id,
        farmer_id,
        full_name
      FROM farmers
      WHERE id = ?
         OR farmer_id = ?
      LIMIT 1
      `,
      [farmerValue, farmerValue]
    );

    if (farmerRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Farmer not found",
      });
    }

    const farmer = farmerRows[0];
    const actualFarmerId = farmer.id;

    const notificationType =
      type && String(type).trim() ? String(type).trim() : "notice";

    // INSERT
    const [result] = await db.query(
      `
      INSERT INTO farmer_notifications
      (
        farmer_id,
        title,
        message,
        type,
        is_read,
        created_at
      )
      VALUES (?, ?, ?, ?, 0, NOW())
      `,
      [
        actualFarmerId,
        String(title).trim(),
        String(message).trim(),
        notificationType,
      ]
    );

    console.log("Farmer notification created:", {
      notificationId: result.insertId,
      farmerId: actualFarmerId,
      farmerCode: farmer.farmer_id,
      farmerName: farmer.full_name,
    });

    return res.status(201).json({
      success: true,
      message: "Notification sent successfully",

      notification: {
        id: result.insertId,
        farmer_id: actualFarmerId,
        farmer_code: farmer.farmer_id,
        farmer_name: farmer.full_name,
        title: String(title).trim(),
        message: String(message).trim(),
        type: notificationType,
        is_read: 0,
      },
    });
  } catch (error) {
    console.error("Send farmer notification error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to send notification",
    });
  }
};

// ==========================================
// SEND NOTIFICATION FROM ADMIN TO ALL FARMERS
// POST /api/farmer-notifications/admin/send-all
// ==========================================

const sendNotificationToAllFarmers = async (req, res) => {
  try {
    // ROLE CHECK — ADMIN ONLY
    if (!isAdminUser(req.user)) {
      return res.status(403).json({
        success: false,
        message: "Only admins can send notifications to farmers",
      });
    }

    const { title, message, type } = req.body;

    if (!title || !String(title).trim()) {
      return res.status(400).json({
        success: false,
        message: "Notification title is required",
      });
    }

    if (!message || !String(message).trim()) {
      return res.status(400).json({
        success: false,
        message: "Notification message is required",
      });
    }

    const notificationType =
      type && String(type).trim() ? String(type).trim() : "notice";

    // One INSERT for every farmer.
    // NOW() is evaluated once per statement, so all rows share the
    // same created_at (this is what the history query groups on).
    const [result] = await db.query(
      `
      INSERT INTO farmer_notifications
      (
        farmer_id,
        title,
        message,
        type,
        is_read,
        created_at
      )
      SELECT
        id,
        ?,
        ?,
        ?,
        0,
        NOW()
      FROM farmers
      `,
      [String(title).trim(), String(message).trim(), notificationType]
    );

    return res.status(201).json({
      success: true,
      message: `Notification sent to ${result.affectedRows} farmers`,
      sent_count: result.affectedRows,
    });
  } catch (error) {
    console.error("Send notification to all farmers error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to send notification to all farmers",
    });
  }
};

// ==========================================
// SENT NOTIFICATION HISTORY (ADMIN)
// GET /api/farmer-notifications/admin/history
//
// "Send to all" broadcasts are grouped into one row.
// ==========================================

const getSentFarmerNotifications = async (req, res) => {
  try {
    // ROLE CHECK — ADMIN ONLY
    if (!isAdminUser(req.user)) {
      return res.status(403).json({
        success: false,
        message: "Only admins can view sent notifications",
      });
    }

    const [rows] = await db.query(`
      SELECT
        MIN(fn.id) AS id,
        fn.title,
        fn.message,
        fn.type,
        MIN(fn.is_read) AS is_read,
        fn.created_at,
        COUNT(*) AS recipient_count,
        IF(
          COUNT(*) > 1,
          CONCAT('All Farmers (', COUNT(*), ')'),
          MIN(f.full_name)
        ) AS recipient
      FROM farmer_notifications fn
      LEFT JOIN farmers f ON f.id = fn.farmer_id
      GROUP BY fn.title, fn.message, fn.type, fn.created_at
      ORDER BY fn.created_at DESC, id DESC
      LIMIT 100
    `);

    return res.status(200).json({
      success: true,
      count: rows.length,
      notifications: rows,
    });
  } catch (error) {
    console.error("Get sent farmer notifications error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to load sent notifications",
    });
  }
};

// ==========================================
// MARK ONE AS READ
// PATCH /api/farmer-notifications/:id/read
// ==========================================

const markNotificationAsRead = async (req, res) => {
  try {
    const farmerId = req.user.id;
    const notificationId = req.params.id;

    const [result] = await db.query(
      `
      UPDATE farmer_notifications
      SET is_read = 1
      WHERE id = ?
        AND farmer_id = ?
      `,
      [notificationId, farmerId]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: "Notification not found",
      });
    }

    return res.status(200).json({
      success: true,
      message: "Notification marked as read",
    });
  } catch (error) {
    console.error("Mark notification as read error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to update notification",
    });
  }
};

// ==========================================
// MARK ALL AS READ
// PATCH /api/farmer-notifications/read-all
// ==========================================

const markAllNotificationsAsRead = async (req, res) => {
  try {
    const farmerId = req.user.id;

    await db.query(
      `
      UPDATE farmer_notifications
      SET is_read = 1
      WHERE farmer_id = ?
        AND is_read = 0
      `,
      [farmerId]
    );

    return res.status(200).json({
      success: true,
      message: "All notifications marked as read",
    });
  } catch (error) {
    console.error("Mark all notifications as read error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to update notifications",
    });
  }
};

module.exports = {
  getFarmerNotifications,
  sendNotificationToFarmer,
  sendNotificationToAllFarmers,
  getSentFarmerNotifications,
  markNotificationAsRead,
  markAllNotificationsAsRead,
};