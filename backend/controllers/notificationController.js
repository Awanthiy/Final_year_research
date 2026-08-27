const pool = require('../config/db');

// ==========================================================
// GET MY NOTIFICATIONS
// GET /api/notifications
// ==========================================================

exports.getMyNotifications = async (req, res) => {
  try {
    // ------------------------------------------------------
    // COLLECTOR ONLY
    // ------------------------------------------------------

    if (!req.user || req.user.role !== 'collector') {
      return res.status(403).json({
        success: false,
        message: 'Collector access required',
      });
    }

    const collectorId = req.user.id;

    // ------------------------------------------------------
    // GET NOTIFICATIONS
    // ------------------------------------------------------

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

    // ------------------------------------------------------
    // UNREAD COUNT
    // ------------------------------------------------------

    const [countRows] = await pool.query(
      `
      SELECT COUNT(*) AS unread_count
      FROM notifications
      WHERE collector_id = ?
        AND is_read = FALSE
      `,
      [collectorId]
    );

    return res.status(200).json({
      success: true,
      count: rows.length,
      unread_count:
        Number(countRows[0]?.unread_count || 0),
      notifications: rows,
    });
  } catch (error) {
    console.error(
      'Get notifications error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        'Server error while loading notifications',
    });
  }
};

// ==========================================================
// MARK ONE NOTIFICATION AS READ
// PATCH /api/notifications/:id/read
// ==========================================================

exports.markNotificationAsRead = async (
  req,
  res
) => {
  const { id } = req.params;

  try {
    // ------------------------------------------------------
    // COLLECTOR ONLY
    // ------------------------------------------------------

    if (!req.user || req.user.role !== 'collector') {
      return res.status(403).json({
        success: false,
        message: 'Collector access required',
      });
    }

    const collectorId = req.user.id;

    // ------------------------------------------------------
    // UPDATE
    // ------------------------------------------------------

    const [result] = await pool.query(
      `
      UPDATE notifications
      SET is_read = TRUE
      WHERE id = ?
        AND collector_id = ?
      `,
      [id, collectorId]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Notification not found',
      });
    }

    return res.status(200).json({
      success: true,
      message:
        'Notification marked as read',
    });
  } catch (error) {
    console.error(
      'Mark notification as read error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        'Server error',
    });
  }
};

// ==========================================================
// MARK ALL NOTIFICATIONS AS READ
// PATCH /api/notifications/read-all
// ==========================================================

exports.markAllNotificationsAsRead = async (
  req,
  res
) => {
  try {
    // ------------------------------------------------------
    // COLLECTOR ONLY
    // ------------------------------------------------------

    if (!req.user || req.user.role !== 'collector') {
      return res.status(403).json({
        success: false,
        message: 'Collector access required',
      });
    }

    const collectorId = req.user.id;

    // ------------------------------------------------------
    // UPDATE ALL
    // ------------------------------------------------------

    await pool.query(
      `
      UPDATE notifications
      SET is_read = TRUE
      WHERE collector_id = ?
        AND is_read = FALSE
      `,
      [collectorId]
    );

    return res.status(200).json({
      success: true,
      message:
        'All notifications marked as read',
    });
  } catch (error) {
    console.error(
      'Mark all notifications as read error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        'Server error',
    });
  }
};