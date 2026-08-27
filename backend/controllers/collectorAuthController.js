const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

const pool =
  require('../config/db');

// ==========================================================
// COLLECTOR LOGIN
// ==========================================================

exports.loginCollector = async (req, res) => {
  const {
    phone_number,
    password,
  } = req.body;

  if (!phone_number || !password) {
    return res.status(400).json({
      success: false,
      message:
        'Phone number and password are required',
    });
  }

  try {
    const [rows] = await pool.query(
      `
      SELECT
        c.id,
        c.collector_id,
        c.full_name,
        c.nic_number,
        c.phone_number,
        c.password_hash,
        c.status,
        c.route_id,
        c.created_at,

        r.route_name,
        r.collection_center,
        r.district

      FROM collectors c

      LEFT JOIN routes r
        ON c.route_id = r.id

      WHERE c.phone_number = ?

      LIMIT 1
      `,
      [phone_number]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message:
          'Invalid phone number or password',
      });
    }

    const collector =
      rows[0];

    // ======================================================
    // PASSWORD CHECK
    // ======================================================

    const isMatch =
      await bcrypt.compare(
        password,
        collector.password_hash
      );

    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message:
          'Invalid phone number or password',
      });
    }

    // ======================================================
    // STATUS CHECK
    // ======================================================

    if (
      collector.status !== 'active'
    ) {
      return res.status(403).json({
        success: false,
        message:
          'Your collector account is inactive. Please contact the administrator.',
      });
    }

    // ======================================================
    // JWT TOKEN
    // ======================================================

    const token =
      jwt.sign(
        {
          id:
            collector.id,

          collector_id:
            collector.collector_id,

          role:
            'collector',
        },

        process.env.JWT_SECRET,

        {
          expiresIn:
            '7d',
        }
      );

    // ======================================================
    // LOGIN RESPONSE
    // ======================================================

    return res.status(200).json({
      success: true,
      token,

      collector: {
        id:
          collector.id,

        collector_id:
          collector.collector_id,

        full_name:
          collector.full_name,

        nic_number:
          collector.nic_number,

        phone_number:
          collector.phone_number,

        status:
          collector.status,

        route_id:
          collector.route_id,

        route_name:
          collector.route_name,

        collection_center:
          collector.collection_center,

        district:
          collector.district,
      },
    });
  } catch (error) {
    console.error(
      'Collector login error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Server error',
    });
  }
};

// ==========================================================
// CHANGE COLLECTOR PASSWORD
// ==========================================================

exports.changePassword = async (req, res) => {
  // JWT middleware sets req.user.id
  const collectorId =
    req.user.id;

  const {
    current_password,
    new_password,
  } = req.body;

  // ========================================================
  // VALIDATION
  // ========================================================

  if (
    !current_password ||
    !new_password
  ) {
    return res.status(400).json({
      success: false,
      message:
        'Current password and new password are required',
    });
  }

  if (
    new_password.length < 6
  ) {
    return res.status(400).json({
      success: false,
      message:
        'New password must contain at least 6 characters',
    });
  }

  if (
    current_password ===
    new_password
  ) {
    return res.status(400).json({
      success: false,
      message:
        'New password must be different from current password',
    });
  }

  try {
    // ======================================================
    // FIND LOGGED-IN COLLECTOR
    // ======================================================

    const [rows] =
      await pool.query(
        `
        SELECT
          id,
          collector_id,
          full_name,
          password_hash,
          status
        FROM collectors
        WHERE id = ?
        LIMIT 1
        `,
        [collectorId]
      );

    if (
      rows.length === 0
    ) {
      return res.status(404).json({
        success: false,
        message:
          'Collector account not found',
      });
    }

    const collector =
      rows[0];

    if (
      collector.status !==
      'active'
    ) {
      return res.status(403).json({
        success: false,
        message:
          'Collector account is inactive',
      });
    }

    // ======================================================
    // CURRENT PASSWORD CHECK
    // ======================================================

    const currentPasswordMatch =
      await bcrypt.compare(
        current_password,
        collector.password_hash
      );

    if (
      !currentPasswordMatch
    ) {
      return res.status(400).json({
        success: false,
        message:
          'Current password is incorrect',
      });
    }

    // ======================================================
    // MAKE SURE NEW PASSWORD IS DIFFERENT
    // ======================================================

    const samePassword =
      await bcrypt.compare(
        new_password,
        collector.password_hash
      );

    if (samePassword) {
      return res.status(400).json({
        success: false,
        message:
          'New password must be different from current password',
      });
    }

    // ======================================================
    // HASH NEW PASSWORD
    // ======================================================

    const newPasswordHash =
      await bcrypt.hash(
        new_password,
        10
      );

    // ======================================================
    // UPDATE DATABASE
    // ======================================================

    const [result] =
      await pool.query(
        `
        UPDATE collectors
        SET password_hash = ?
        WHERE id = ?
        `,
        [
          newPasswordHash,
          collectorId,
        ]
      );

    if (
      result.affectedRows === 0
    ) {
      return res.status(404).json({
        success: false,
        message:
          'Collector account not found',
      });
    }

    return res.status(200).json({
      success: true,
      message:
        'Password updated successfully',
    });
  } catch (error) {
    console.error(
      'Collector change password error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Server error',
    });
  }
};