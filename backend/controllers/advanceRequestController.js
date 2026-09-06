const pool = require('../config/db');

// ==========================================================
// FARMER - CREATE ADVANCE REQUEST
// POST /api/advance-requests
// ==========================================================

exports.createAdvanceRequest = async (req, res) => {
  const connection = await pool.getConnection();

  try {
    // ------------------------------------------------------
    // FARMER AUTH CHECK
    // ------------------------------------------------------

    if (!req.user || req.user.role !== 'farmer') {
      return res.status(403).json({
        success: false,
        message: 'Farmer access required',
      });
    }

    const farmerId = req.user.id;

    const {
      amount,
      reason,
      note,
    } = req.body;

    // ------------------------------------------------------
    // VALIDATION
    // ------------------------------------------------------

    if (
      amount === undefined ||
      amount === null ||
      amount === ''
    ) {
      return res.status(400).json({
        success: false,
        message: 'Advance amount is required',
      });
    }

    const parsedAmount = Number(amount);

    if (
      Number.isNaN(parsedAmount) ||
      parsedAmount <= 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'Please enter a valid advance amount',
      });
    }

    if (!reason || !String(reason).trim()) {
      return res.status(400).json({
        success: false,
        message: 'Reason is required',
      });
    }

    // ------------------------------------------------------
    // LOAD FARMER
    // ------------------------------------------------------

    const [farmerRows] = await connection.query(
      `
      SELECT
        id,
        farmer_id,
        full_name
      FROM farmers
      WHERE id = ?
      LIMIT 1
      `,
      [farmerId]
    );

    if (farmerRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Farmer not found',
      });
    }

    const farmer = farmerRows[0];

    // ------------------------------------------------------
    // START TRANSACTION
    // ------------------------------------------------------

    await connection.beginTransaction();

    // ------------------------------------------------------
    // CREATE ADVANCE REQUEST
    // ------------------------------------------------------

    const [requestResult] = await connection.query(
      `
      INSERT INTO advance_requests
      (
        farmer_id,
        amount,
        reason,
        note,
        status
      )
      VALUES (?, ?, ?, ?, 'pending')
      `,
      [
        farmer.id,
        parsedAmount,
        String(reason).trim(),
        note ? String(note).trim() : null,
      ]
    );

    const advanceRequestId =
      requestResult.insertId;

    // ------------------------------------------------------
    // CREATE ADMIN NOTIFICATION
    // ------------------------------------------------------

    const notificationTitle =
      'New Advance Request';

    const notificationMessage =
      `${farmer.full_name} requested LKR ${parsedAmount.toFixed(2)} as an advance.`;

    const notificationType =
      'new_advance_request';

    await connection.query(
      `
      INSERT INTO admin_notifications
      (
        title,
        message,
        type,
        reference_id,
        is_read
      )
      VALUES (?, ?, ?, ?, FALSE)
      `,
      [
        notificationTitle,
        notificationMessage,
        notificationType,
        advanceRequestId,
      ]
    );

    // ------------------------------------------------------
    // COMMIT
    // ------------------------------------------------------

    await connection.commit();

    // ------------------------------------------------------
    // RESPONSE
    // ------------------------------------------------------

    return res.status(201).json({
      success: true,
      message:
        'Advance request submitted successfully',

      advance_request: {
        id: advanceRequestId,
        farmer_id: farmer.id,
        farmer_code: farmer.farmer_id,
        farmer_name: farmer.full_name,
        amount: parsedAmount,
        reason: String(reason).trim(),
        note: note ? String(note).trim() : null,
        status: 'pending',
      },

      notification_created: true,
    });
  } catch (error) {
    await connection.rollback();

    console.error(
      'Create advance request error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        'Server error while creating advance request',
    });
  } finally {
    connection.release();
  }
};

// ==========================================================
// FARMER - GET MY ADVANCE REQUESTS
// GET /api/advance-requests/my
// ==========================================================

exports.getMyAdvanceRequests = async (req, res) => {
  try {
    if (!req.user || req.user.role !== 'farmer') {
      return res.status(403).json({
        success: false,
        message: 'Farmer access required',
      });
    }

    const farmerId = req.user.id;

    const [rows] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        amount,
        reason,
        note,
        status,
        created_at,
        updated_at
      FROM advance_requests
      WHERE farmer_id = ?
      ORDER BY created_at DESC, id DESC
      `,
      [farmerId]
    );

    return res.status(200).json({
      success: true,
      count: rows.length,
      requests: rows,
    });
  } catch (error) {
    console.error(
      'Get my advance requests error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        'Server error while loading advance requests',
    });
  }
};

// ==========================================================
// ADMIN - GET ALL ADVANCE REQUESTS
// GET /api/advance-requests/admin
// ==========================================================

exports.getAllAdvanceRequests = async (req, res) => {
  try {
    const [rows] = await pool.query(
      `
      SELECT
        ar.id,
        ar.farmer_id,
        f.farmer_id AS farmer_code,
        f.full_name AS farmer_name,
        f.phone_number AS farmer_phone,

        ar.amount,
        ar.reason,
        ar.note,
        ar.status,
        ar.created_at,
        ar.updated_at

      FROM advance_requests ar

      INNER JOIN farmers f
        ON ar.farmer_id = f.id

      ORDER BY
        ar.created_at DESC,
        ar.id DESC
      `
    );

    return res.status(200).json({
      success: true,
      count: rows.length,
      requests: rows,
    });
  } catch (error) {
    console.error(
      'Get all advance requests error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        'Server error while loading advance requests',
    });
  }
};

// ==========================================================
// ADMIN - GET SINGLE ADVANCE REQUEST
// GET /api/advance-requests/admin/:id
// ==========================================================

exports.getAdvanceRequestById = async (req, res) => {
  const { id } = req.params;

  try {
    const [rows] = await pool.query(
      `
      SELECT
        ar.id,
        ar.farmer_id,

        f.farmer_id AS farmer_code,
        f.full_name AS farmer_name,
        f.phone_number AS farmer_phone,
        f.nic_number AS farmer_nic,

        ar.amount,
        ar.reason,
        ar.note,
        ar.status,
        ar.created_at,
        ar.updated_at

      FROM advance_requests ar

      INNER JOIN farmers f
        ON ar.farmer_id = f.id

      WHERE ar.id = ?

      LIMIT 1
      `,
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Advance request not found',
      });
    }

    return res.status(200).json({
      success: true,
      request: rows[0],
    });
  } catch (error) {
    console.error(
      'Get advance request error:',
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
// ADMIN - APPROVE ADVANCE REQUEST
// PATCH /api/advance-requests/admin/:id/approve
// ==========================================================

exports.approveAdvanceRequest = async (req, res) => {
  const { id } = req.params;

  const connection = await pool.getConnection();

  try {
    const [rows] = await connection.query(
      `
      SELECT
        ar.id,
        ar.amount,
        ar.status,
        f.full_name AS farmer_name
      FROM advance_requests ar
      INNER JOIN farmers f
        ON ar.farmer_id = f.id
      WHERE ar.id = ?
      LIMIT 1
      `,
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Advance request not found',
      });
    }

    const request = rows[0];

    if (request.status !== 'pending') {
      return res.status(400).json({
        success: false,
        message:
          `Advance request is already ${request.status}`,
      });
    }

    await connection.beginTransaction();

    await connection.query(
      `
      UPDATE advance_requests
      SET status = 'approved'
      WHERE id = ?
      AND status = 'pending'
      `,
      [id]
    );

    await connection.commit();

    return res.status(200).json({
      success: true,
      message:
        'Advance request approved successfully',
    });
  } catch (error) {
    await connection.rollback();

    console.error(
      'Approve advance request error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        'Server error while approving request',
    });
  } finally {
    connection.release();
  }
};

// ==========================================================
// ADMIN - REJECT ADVANCE REQUEST
// PATCH /api/advance-requests/admin/:id/reject
// ==========================================================

exports.rejectAdvanceRequest = async (req, res) => {
  const { id } = req.params;

  const connection = await pool.getConnection();

  try {
    const [rows] = await connection.query(
      `
      SELECT
        id,
        status
      FROM advance_requests
      WHERE id = ?
      LIMIT 1
      `,
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Advance request not found',
      });
    }

    if (rows[0].status !== 'pending') {
      return res.status(400).json({
        success: false,
        message:
          `Advance request is already ${rows[0].status}`,
      });
    }

    await connection.beginTransaction();

    await connection.query(
      `
      UPDATE advance_requests
      SET status = 'rejected'
      WHERE id = ?
      AND status = 'pending'
      `,
      [id]
    );

    await connection.commit();

    return res.status(200).json({
      success: true,
      message:
        'Advance request rejected successfully',
    });
  } catch (error) {
    await connection.rollback();

    console.error(
      'Reject advance request error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        'Server error while rejecting request',
    });
  } finally {
    connection.release();
  }
};