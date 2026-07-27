const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const pool = require('../config/db');

// ============ LOGIN (Password) ============
exports.loginWithPassword = async (req, res) => {
  const { phone_number, password } = req.body;

  if (!phone_number || !password) {
    return res.status(400).json({ success: false, message: 'Phone number and password are required' });
  }

  try {
    const [rows] = await pool.query(
      'SELECT * FROM farmers WHERE phone_number = ?',
      [phone_number]
    );

    if (rows.length === 0) {
      return res.status(401).json({ success: false, message: 'Invalid phone number or password' });
    }

    const farmer = rows[0];
    const isMatch = await bcrypt.compare(password, farmer.password_hash);

    if (!isMatch) {
      return res.status(401).json({ success: false, message: 'Invalid phone number or password' });
    }

    const token = jwt.sign(
      { id: farmer.id, role: 'farmer' },
      process.env.JWT_SECRET,
      { expiresIn: '7d' }
    );

    return res.status(200).json({
      success: true,
      token,
      farmer: {
        id: farmer.id,
        full_name: farmer.full_name,
        phone_number: farmer.phone_number,
      },
    });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error' });
  }
};

// ============ REGISTER ============
exports.register = async (req, res) => {
  const { full_name, phone_number, password, district } = req.body;

  if (!full_name || !phone_number || !password) {
    return res.status(400).json({ success: false, message: 'All required fields must be filled' });
  }

  try {
    // Check if phone number already registered
    const [existing] = await pool.query(
      'SELECT id FROM farmers WHERE phone_number = ?',
      [phone_number]
    );

    if (existing.length > 0) {
      return res.status(409).json({ success: false, message: 'Phone number already registered' });
    }

    const password_hash = await bcrypt.hash(password, 10);

    const [result] = await pool.query(
      'INSERT INTO farmers (full_name, phone_number, password_hash, district) VALUES (?, ?, ?, ?)',
      [full_name, phone_number, password_hash, district || null]
    );

    const token = jwt.sign(
      { id: result.insertId, role: 'farmer' },
      process.env.JWT_SECRET,
      { expiresIn: '7d' }
    );

    return res.status(201).json({
      success: true,
      token,
      farmer: {
        id: result.insertId,
        full_name,
        phone_number,
      },
    });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error' });
  }
};