const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const pool = require('../config/db');

// ==========================================================
// LOGIN WITH PASSWORD
// ==========================================================

exports.loginWithPassword = async (req, res) => {
  const { phone_number, password } = req.body;

  if (!phone_number || !password) {
    return res.status(400).json({
      success: false,
      message: 'Phone number and password are required',
    });
  }

  try {
    const [rows] = await pool.query(
      'SELECT * FROM farmers WHERE phone_number = ? LIMIT 1',
      [phone_number]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Invalid phone number or password',
      });
    }

    const farmer = rows[0];

    const isMatch = await bcrypt.compare(
      password,
      farmer.password_hash
    );

    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Invalid phone number or password',
      });
    }

    // ======================================================
    // ADMIN APPROVAL CHECK
    // ======================================================

    if (farmer.status === 'pending') {
      return res.status(403).json({
        success: false,
        status: 'pending',
        message:
          'Your registration is waiting for administrator approval.',
      });
    }

    if (farmer.status === 'rejected') {
      return res.status(403).json({
        success: false,
        status: 'rejected',
        message:
          'Your farmer registration has been rejected.',
      });
    }

    if (farmer.status !== 'active') {
      return res.status(403).json({
        success: false,
        message: 'Your farmer account is not active.',
      });
    }

    // ======================================================
    // GENERATE TOKEN
    // ======================================================

    const token = jwt.sign(
      {
        id: farmer.id,
        role: 'farmer',
      },
      process.env.JWT_SECRET,
      {
        expiresIn: '7d',
      }
    );

    return res.status(200).json({
      success: true,
      token,

      farmer: {
        id: farmer.id,
        farmer_id: farmer.farmer_id,
        full_name: farmer.full_name,
        nic_number: farmer.nic_number,
        phone_number: farmer.phone_number,
        district: farmer.district,
        status: farmer.status,
      },
    });
  } catch (err) {
    console.error('Farmer login error:', err);

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// REGISTER FARMER
// ==========================================================

exports.register = async (req, res) => {
  const {
    full_name,
    nic_number,
    phone_number,
    password,
    district,
  } = req.body;

  if (
    !full_name ||
    !nic_number ||
    !phone_number ||
    !password
  ) {
    return res.status(400).json({
      success: false,
      message: 'All required fields must be filled',
    });
  }

  try {
    // ======================================================
    // CHECK PHONE NUMBER
    // ======================================================

    const [existingPhone] = await pool.query(
      'SELECT id FROM farmers WHERE phone_number = ? LIMIT 1',
      [phone_number]
    );

    if (existingPhone.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Phone number already registered',
      });
    }

    // ======================================================
    // CHECK NIC
    // ======================================================

    const [existingNic] = await pool.query(
      'SELECT id FROM farmers WHERE nic_number = ? LIMIT 1',
      [nic_number]
    );

    if (existingNic.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'NIC number already registered',
      });
    }

    // ======================================================
    // HASH PASSWORD
    // ======================================================

    const password_hash = await bcrypt.hash(
      password,
      10
    );

    // ======================================================
    // CREATE FARMER
    //
    // IMPORTANT:
    // New farmer always starts as pending.
    // ======================================================

    const [result] = await pool.query(
      `INSERT INTO farmers
      (
        full_name,
        nic_number,
        phone_number,
        password_hash,
        district,
        status
      )
      VALUES (?, ?, ?, ?, ?, ?)`,
      [
        full_name,
        nic_number,
        phone_number,
        password_hash,
        district || null,
        'pending',
      ]
    );

    // ======================================================
    // GENERATE FARMER ID
    // Example: FRM00001
    // ======================================================

    const farmerId =
      `FRM${String(result.insertId).padStart(5, '0')}`;

    await pool.query(
      `UPDATE farmers
       SET farmer_id = ?
       WHERE id = ?`,
      [
        farmerId,
        result.insertId,
      ]
    );

    // ======================================================
    // DO NOT ISSUE JWT YET
    //
    // Farmer must first be approved by admin.
    // ======================================================

    return res.status(201).json({
      success: true,

      message:
        'Registration submitted successfully. Your account is waiting for administrator approval.',

      farmer: {
        id: result.insertId,
        farmer_id: farmerId,
        full_name,
        nic_number,
        phone_number,
        district: district || null,
        status: 'pending',
      },
    });
  } catch (err) {
    console.error('Farmer registration error:', err);

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};