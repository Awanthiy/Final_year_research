const pool = require('../config/db');

/**
 * ============================================================
 * CREATE ADVANCE REQUEST
 * Farmer only
 * POST /api/advance-requests
 * ============================================================
 */
exports.createAdvanceRequest = async (req, res) => {
  const connection = await pool.getConnection();

  try {
    // ----------------------------------------------------------
    // Check authentication / role
    // ----------------------------------------------------------
    if (!req.user || req.user.role !== 'farmer') {
      return res.status(403).json({
        success: false,
        message: 'Only farmers can create advance requests',
      });
    }

    const farmerId = req.user.id;

    const {
      amount,
      reason,
      note,
    } = req.body;

    // ----------------------------------------------------------
    // Validate amount
    // ----------------------------------------------------------
    const parsedAmount = Number(amount);

    if (
      !Number.isFinite(parsedAmount) ||
      parsedAmount <= 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'Please enter a valid advance amount',
      });
    }

    // ----------------------------------------------------------
    // Validate reason
    // ----------------------------------------------------------
    if (
      !reason ||
      String(reason).trim().length === 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'Advance request reason is required',
      });
    }

    // ----------------------------------------------------------
    // Get farmer
    // ----------------------------------------------------------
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

    // ----------------------------------------------------------
    // Start transaction
    // ----------------------------------------------------------
    await connection.beginTransaction();

    // ----------------------------------------------------------
    // Insert advance request
    // ----------------------------------------------------------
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
        note
          ? String(note).trim()
          : null,
      ]
    );

    const advanceRequestId =
      requestResult.insertId;

    // ----------------------------------------------------------
    // Create ADMIN notification
    // ----------------------------------------------------------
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
        'New Advance Request',
        `${farmer.full_name} requested LKR ${parsedAmount.toFixed(
          2
        )} as an advance.`,
        'new_advance_request',
        advanceRequestId,
      ]
    );

    // ----------------------------------------------------------
    // Commit transaction
    // ----------------------------------------------------------
    await connection.commit();

    return res.status(201).json({
      success: true,
      message: 'Advance request submitted successfully',

      advance_request: {
        id: advanceRequestId,
        farmer_id: farmer.id,
        farmer_code: farmer.farmer_id,
        farmer_name: farmer.full_name,
        amount: parsedAmount,
        reason: String(reason).trim(),
        note: note
          ? String(note).trim()
          : null,
        status: 'pending',
      },

      notification_created: true,
    });
  } catch (error) {
    try {
      await connection.rollback();
    } catch (rollbackError) {
      console.error(
        'Advance request rollback error:',
        rollbackError
      );
    }

    console.error(
      'Create advance request error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Failed to create advance request',
      error: error.message,
    });
  } finally {
    connection.release();
  }
};


/**
 * ============================================================
 * GET MY ADVANCE REQUESTS
 * Farmer only
 * GET /api/advance-requests/my
 * ============================================================
 */
exports.getMyAdvanceRequests = async (req, res) => {
  try {
    // ----------------------------------------------------------
    // Check authentication / role
    // ----------------------------------------------------------
    if (!req.user || req.user.role !== 'farmer') {
      return res.status(403).json({
        success: false,
        message: 'Only farmers can view their advance requests',
      });
    }

    const farmerId = req.user.id;

    // ----------------------------------------------------------
    // Get requests
    // ----------------------------------------------------------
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
      advance_requests: rows,
    });
  } catch (error) {
    console.error(
      'Get my advance requests error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Failed to load advance requests',
      error: error.message,
    });
  }
};


/**
 * ============================================================
 * GET ALL ADVANCE REQUESTS
 * Admin
 * GET /api/advance-requests/admin
 * ============================================================
 *
 * IMPORTANT:
 * This query only uses farmer columns that are already
 * required by the advance request system:
 *
 * farmers.id
 * farmers.farmer_id
 * farmers.full_name
 *
 * We intentionally do NOT select phone_number / nic here
 * because those columns may not exist in the current
 * farmers table.
 * ============================================================
 */
exports.getAllAdvanceRequests = async (req, res) => {
  try {
    const [rows] = await pool.query(
      `
      SELECT
        ar.id,
        ar.farmer_id,

        f.farmer_id AS farmer_code,
        f.full_name AS farmer_name,

        ar.amount,
        ar.reason,
        ar.note,
        ar.status,
        ar.created_at,
        ar.updated_at

      FROM advance_requests ar

      INNER JOIN farmers f
        ON f.id = ar.farmer_id

      ORDER BY
        ar.created_at DESC,
        ar.id DESC
      `
    );

    return res.status(200).json({
      success: true,
      count: rows.length,
      advance_requests: rows,
    });
  } catch (error) {
    console.error(
      'Get all advance requests error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Failed to load advance requests',
      error: error.message,
    });
  }
};


/**
 * ============================================================
 * GET SINGLE ADVANCE REQUEST
 * Admin
 * GET /api/advance-requests/admin/:id
 * ============================================================
 */
exports.getAdvanceRequestById = async (
  req,
  res
) => {
  try {
    const { id } = req.params;

    const [rows] = await pool.query(
      `
      SELECT
        ar.id,
        ar.farmer_id,

        f.farmer_id AS farmer_code,
        f.full_name AS farmer_name,

        ar.amount,
        ar.reason,
        ar.note,
        ar.status,
        ar.created_at,
        ar.updated_at

      FROM advance_requests ar

      INNER JOIN farmers f
        ON f.id = ar.farmer_id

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
      advance_request: rows[0],
    });
  } catch (error) {
    console.error(
      'Get advance request by id error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Failed to load advance request',
      error: error.message,
    });
  }
};


/**
 * ============================================================
 * APPROVE ADVANCE REQUEST
 * Admin
 * PATCH /api/advance-requests/admin/:id/approve
 *
 * ALSO CREATES FARMER NOTIFICATION
 * ============================================================
 */
exports.approveAdvanceRequest = async (
  req,
  res
) => {
  const connection = await pool.getConnection();

  try {
    const { id } = req.params;

    // ----------------------------------------------------------
    // Get request + farmer
    // ----------------------------------------------------------
    const [rows] = await connection.query(
      `
      SELECT
        ar.id,
        ar.farmer_id,
        ar.amount,
        ar.reason,
        ar.status,

        f.full_name AS farmer_name

      FROM advance_requests ar

      INNER JOIN farmers f
        ON f.id = ar.farmer_id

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

    // ----------------------------------------------------------
    // Only pending requests can be approved
    // ----------------------------------------------------------
    if (request.status !== 'pending') {
      return res.status(400).json({
        success: false,
        message: `This request is already ${request.status}`,
      });
    }

    // ----------------------------------------------------------
    // Start transaction
    // ----------------------------------------------------------
    await connection.beginTransaction();

    // ----------------------------------------------------------
    // Update request status
    // ----------------------------------------------------------
    await connection.query(
      `
      UPDATE advance_requests
      SET status = 'approved'
      WHERE id = ?
      `,
      [id]
    );

    // ----------------------------------------------------------
    // Create FARMER notification
    // ----------------------------------------------------------
    await connection.query(
      `
      INSERT INTO farmer_notifications
      (
        farmer_id,
        title,
        message,
        type,
        reference_id,
        is_read
      )
      VALUES (?, ?, ?, ?, ?, FALSE)
      `,
      [
        request.farmer_id,
        'Advance Request Approved',
        `Your advance request of LKR ${Number(
          request.amount
        ).toFixed(
          2
        )} has been approved by the admin.`,
        'advance_request_approved',
        request.id,
      ]
    );

    // ----------------------------------------------------------
    // Commit
    // ----------------------------------------------------------
    await connection.commit();

    return res.status(200).json({
      success: true,
      message: 'Advance request approved successfully',

      advance_request: {
        id: request.id,
        farmer_id: request.farmer_id,
        amount: Number(request.amount),
        reason: request.reason,
        status: 'approved',
      },

      notification_created: true,
    });
  } catch (error) {
    try {
      await connection.rollback();
    } catch (rollbackError) {
      console.error(
        'Approve rollback error:',
        rollbackError
      );
    }

    console.error(
      'Approve advance request error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Failed to approve advance request',
      error: error.message,
    });
  } finally {
    connection.release();
  }
};


/**
 * ============================================================
 * REJECT ADVANCE REQUEST
 * Admin
 * PATCH /api/advance-requests/admin/:id/reject
 *
 * ALSO CREATES FARMER NOTIFICATION
 * ============================================================
 */
exports.rejectAdvanceRequest = async (
  req,
  res
) => {
  const connection = await pool.getConnection();

  try {
    const { id } = req.params;

    // ----------------------------------------------------------
    // Get request + farmer
    // ----------------------------------------------------------
    const [rows] = await connection.query(
      `
      SELECT
        ar.id,
        ar.farmer_id,
        ar.amount,
        ar.reason,
        ar.status,

        f.full_name AS farmer_name

      FROM advance_requests ar

      INNER JOIN farmers f
        ON f.id = ar.farmer_id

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

    // ----------------------------------------------------------
    // Only pending requests can be rejected
    // ----------------------------------------------------------
    if (request.status !== 'pending') {
      return res.status(400).json({
        success: false,
        message: `This request is already ${request.status}`,
      });
    }

    // ----------------------------------------------------------
    // Start transaction
    // ----------------------------------------------------------
    await connection.beginTransaction();

    // ----------------------------------------------------------
    // Update request status
    // ----------------------------------------------------------
    await connection.query(
      `
      UPDATE advance_requests
      SET status = 'rejected'
      WHERE id = ?
      `,
      [id]
    );

    // ----------------------------------------------------------
    // Create FARMER notification
    // ----------------------------------------------------------
    await connection.query(
      `
      INSERT INTO farmer_notifications
      (
        farmer_id,
        title,
        message,
        type,
        reference_id,
        is_read
      )
      VALUES (?, ?, ?, ?, ?, FALSE)
      `,
      [
        request.farmer_id,
        'Advance Request Rejected',
        `Your advance request of LKR ${Number(
          request.amount
        ).toFixed(
          2
        )} has been rejected by the admin.`,
        'advance_request_rejected',
        request.id,
      ]
    );

    // ----------------------------------------------------------
    // Commit
    // ----------------------------------------------------------
    await connection.commit();

    return res.status(200).json({
      success: true,
      message: 'Advance request rejected successfully',

      advance_request: {
        id: request.id,
        farmer_id: request.farmer_id,
        amount: Number(request.amount),
        reason: request.reason,
        status: 'rejected',
      },

      notification_created: true,
    });
  } catch (error) {
    try {
      await connection.rollback();
    } catch (rollbackError) {
      console.error(
        'Reject rollback error:',
        rollbackError
      );
    }

    console.error(
      'Reject advance request error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Failed to reject advance request',
      error: error.message,
    });
  } finally {
    connection.release();
  }
};