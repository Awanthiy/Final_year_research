const pool = require('../config/db');

// ==========================================================
// GET FARMER PROFILE
// Includes route + assigned collector
// ==========================================================

exports.getFarmerProfile = async (req, res) => {
  try {
    const [rows] = await pool.query(
      `
      SELECT
        f.id,
        f.farmer_id,
        f.full_name,
        f.nic_number,
        f.phone_number,
        f.district,
        f.status,
        f.route_id,

        r.route_name,
        r.collection_center,

        c.collector_id,
        c.full_name AS collector_name,
        c.phone_number AS collector_phone

      FROM farmers f

      LEFT JOIN routes r
        ON f.route_id = r.id

      LEFT JOIN collectors c
        ON f.route_id = c.route_id
        AND c.status = 'active'

      WHERE f.id = ?

      LIMIT 1
      `,
      [req.user.id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Farmer profile not found',
      });
    }

    return res.status(200).json({
      success: true,
      profile: rows[0],
    });
  } catch (err) {
    console.error(
      'Get farmer profile error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// UPDATE PROFILE
// ==========================================================

exports.updateFarmerProfile = async (req, res) => {
  const {
    full_name,
    phone_number,
    district,
  } = req.body;

  if (!full_name || !phone_number) {
    return res.status(400).json({
      success: false,
      message:
        'Full name and phone number are required',
    });
  }

  try {
    const [duplicate] = await pool.query(
      `
      SELECT id
      FROM farmers
      WHERE phone_number = ?
        AND id != ?
      `,
      [
        phone_number,
        req.user.id,
      ]
    );

    if (duplicate.length > 0) {
      return res.status(409).json({
        success: false,
        message:
          'Phone number already in use',
      });
    }

    const [result] = await pool.query(
      `
      UPDATE farmers
      SET
        full_name = ?,
        phone_number = ?,
        district = ?
      WHERE id = ?
      `,
      [
        full_name,
        phone_number,
        district || null,
        req.user.id,
      ]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message:
          'Farmer profile not found',
      });
    }

    return res.status(200).json({
      success: true,
      message:
        'Profile updated successfully',
    });
  } catch (err) {
    console.error(
      'Update farmer profile error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};