const pool = require('../config/db');

// GET /api/admin-notifications
exports.getAdminNotifications = async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT
        id,
        title,
        message,
        type,
        reference_id,
        is_read,
        created_at
      FROM admin_notifications
      ORDER BY created_at DESC, id DESC
      LIMIT 50
    `);

    const [countRows] = await pool.query(`
      SELECT COUNT(*) AS unread_count
      FROM admin_notifications
      WHERE is_read = FALSE
    `);

    return res.status(200).json({
      success: true,
      count: rows.length,
      unread_count: Number(countRows[0]?.unread_count || 0),
      notifications: rows,
    });
  } catch (error) {
    console.error(
      'Get admin notifications error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Failed to load admin notifications',
    });
  }
};


// PATCH /api/admin-notifications/read-all
exports.markAllAdminNotificationsAsRead = async (
  req,
  res
) => {
  try {
    const [result] = await pool.query(`
      UPDATE admin_notifications
      SET is_read = TRUE
      WHERE is_read = FALSE
    `);

    return res.status(200).json({
      success: true,
      message: 'All notifications marked as read',
      updated_count: result.affectedRows,
    });
  } catch (error) {
    console.error(
      'Mark all admin notifications error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Failed to mark notifications as read',
    });
  }
};


// PATCH /api/admin-notifications/:id/read
exports.markAdminNotificationAsRead = async (
  req,
  res
) => {
  try {
    const { id } = req.params;

    const [result] = await pool.query(
      `
      UPDATE admin_notifications
      SET is_read = TRUE
      WHERE id = ?
      `,
      [id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Notification not found',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Notification marked as read',
    });
  } catch (error) {
    console.error(
      'Mark admin notification as read error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Failed to mark notification as read',
    });
  }
};


// DELETE /api/admin-notifications/:id
exports.deleteAdminNotification = async (
  req,
  res
) => {
  try {
    const { id } = req.params;

    const [result] = await pool.query(
      `
      DELETE FROM admin_notifications
      WHERE id = ?
      `,
      [id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Notification not found',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Notification deleted successfully',
    });
  } catch (error) {
    console.error(
      'Delete admin notification error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Failed to delete notification',
    });
  }
};


// DELETE /api/admin-notifications
exports.clearAllAdminNotifications = async (
  req,
  res
) => {
  try {
    const [result] = await pool.query(`
      DELETE FROM admin_notifications
    `);

    return res.status(200).json({
      success: true,
      message: 'All notifications deleted successfully',
      deleted_count: result.affectedRows,
    });
  } catch (error) {
    console.error(
      'Clear admin notifications error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Failed to clear notifications',
    });
  }
};