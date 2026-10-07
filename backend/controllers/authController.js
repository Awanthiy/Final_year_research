const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const pool = require('../config/db');

// ==========================================================
// TEXT.LK SMS HELPER
// ==========================================================

async function sendTextLkSms({
  phoneNumber,
  message,
}) {
  try {
    const apiToken = process.env.TEXTLK_API_TOKEN;
    const senderId =
      process.env.TEXTLK_SENDER_ID || 'TEA ZONE';

    if (!apiToken) {
      console.error(
        'TEXTLK_API_TOKEN is missing in .env'
      );

      return {
        success: false,
        message: 'SMS service is not configured.',
      };
    }

    // ------------------------------------------------------
    // Convert Sri Lankan phone number
    // 0786674274 -> 94786674274
    // ------------------------------------------------------

    let recipient = String(phoneNumber).trim();

    if (recipient.startsWith('0')) {
      recipient = '94' + recipient.substring(1);
    }

    if (!recipient.startsWith('94')) {
      recipient = '94' + recipient;
    }

    const response = await fetch(
      'https://app.text.lk/api/v3/sms/send',
      {
        method: 'POST',

        headers: {
          Authorization: `Bearer ${apiToken}`,
          'Content-Type': 'application/json',
          Accept: 'application/json',
        },

        body: JSON.stringify({
          recipient,
          sender_id: senderId,
          type: 'plain',
          message,
        }),
      }
    );

    const data = await response.json();

    if (!response.ok) {
      console.error(
        'Text.lk SMS API error:',
        response.status,
        data
      );

      return {
        success: false,
        message:
          data?.message ||
          'Failed to send SMS.',
      };
    }

    console.log(
      `SMS sent successfully to ${recipient}`
    );

    return {
      success: true,
      data,
    };
  } catch (error) {
    console.error(
      'Text.lk SMS request failed:',
      error
    );

    return {
      success: false,
      message: 'Failed to send SMS.',
    };
  }
}

// ==========================================================
// LOGIN WITH PASSWORD
// ==========================================================

const loginWithPassword = async (req, res) => {
  try {
    const {
      phone_number,
      password,
    } = req.body;

    // ------------------------------------------------------
    // VALIDATION
    // ------------------------------------------------------

    if (!phone_number || !password) {
      return res.status(400).json({
        success: false,
        message:
          'Phone number and password are required.',
      });
    }

    // ------------------------------------------------------
    // FIND FARMER
    // ------------------------------------------------------

    const [rows] = await pool.query(
      `
      SELECT
        f.id,
        f.farmer_id,
        f.full_name,
        f.nic_number,
        f.phone_number,
        f.password_hash,
        f.district,
        f.status,
        f.route_id,

        r.route_name,
        r.collection_center,

        c.id AS collector_db_id,
        c.collector_id,
        c.full_name AS collector_name,
        c.phone_number AS collector_phone

      FROM farmers f

      LEFT JOIN routes r
        ON f.route_id = r.id

      LEFT JOIN collectors c
        ON c.route_id = r.id
        AND c.status = 'active'

      WHERE f.phone_number = ?

      LIMIT 1
      `,
      [phone_number.trim()]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message:
          'Invalid phone number or password.',
      });
    }

    const farmer = rows[0];

    // ------------------------------------------------------
    // CHECK FARMER STATUS
    // ------------------------------------------------------

    if (farmer.status !== 'active') {
      let message =
        'Your account is not active.';

      if (farmer.status === 'pending') {
        message =
          'Your account is still pending approval.';
      }

      if (farmer.status === 'rejected') {
        message =
          'Your account has been rejected.';
      }

      return res.status(403).json({
        success: false,
        message,
      });
    }

    // ------------------------------------------------------
    // CHECK PASSWORD
    // ------------------------------------------------------

    const passwordMatch =
      await bcrypt.compare(
        password,
        farmer.password_hash
      );

    if (!passwordMatch) {
      return res.status(401).json({
        success: false,
        message:
          'Invalid phone number or password.',
      });
    }

    // ------------------------------------------------------
    // CREATE JWT
    // ------------------------------------------------------

    if (!process.env.JWT_SECRET) {
      console.error(
        'JWT_SECRET is missing in .env'
      );

      return res.status(500).json({
        success: false,
        message:
          'Server authentication configuration error.',
      });
    }

    const token = jwt.sign(
      {
        id: farmer.id,
        farmer_id: farmer.id,
        farmer_code: farmer.farmer_id,
        role: 'farmer',
      },
      process.env.JWT_SECRET,
      {
        expiresIn: '7d',
      }
    );

    // ------------------------------------------------------
    // REMOVE PASSWORD HASH
    // ------------------------------------------------------

    delete farmer.password_hash;

    // ------------------------------------------------------
    // RESPONSE
    // ------------------------------------------------------

    return res.status(200).json({
      success: true,
      message: 'Login successful.',
      token,
      farmer,
    });
  } catch (error) {
    console.error(
      'loginWithPassword error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Server error. Please try again later.',
    });
  }
};

// ==========================================================
// LOGIN WITH OTP — SEND OTP
// ==========================================================

const sendLoginOtp = async (req, res) => {
  try {
    const {
      phone_number,
    } = req.body;

    // ------------------------------------------------------
    // VALIDATION
    // ------------------------------------------------------

    if (!phone_number) {
      return res.status(400).json({
        success: false,
        message:
          'Phone number is required.',
      });
    }

    const phone = phone_number.trim();

    // ------------------------------------------------------
    // FIND ACTIVE FARMER
    // ------------------------------------------------------

    const [farmers] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        full_name,
        phone_number,
        status

      FROM farmers

      WHERE phone_number = ?
      AND status = 'active'

      LIMIT 1
      `,
      [phone]
    );

    if (farmers.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          'No active farmer account found with this phone number.',
      });
    }

    const farmer = farmers[0];

    // ------------------------------------------------------
    // DELETE PREVIOUS LOGIN OTPs
    // ------------------------------------------------------

    await pool.query(
      `
      DELETE FROM login_otps

      WHERE farmer_id = ?
      `,
      [farmer.id]
    );

    // ------------------------------------------------------
    // GENERATE 6 DIGIT OTP
    // ------------------------------------------------------

    const otp =
      crypto.randomInt(
        100000,
        1000000
      ).toString();

    // ------------------------------------------------------
    // HASH OTP
    // ------------------------------------------------------

    const otpHash =
      await bcrypt.hash(
        otp,
        10
      );

    // ------------------------------------------------------
    // OTP EXPIRY
    // 5 MINUTES
    // ------------------------------------------------------

    const expiresAt =
      new Date(
        Date.now() +
          5 * 60 * 1000
      );

    // ------------------------------------------------------
    // SAVE OTP
    // ------------------------------------------------------

    await pool.query(
      `
      INSERT INTO login_otps (
        farmer_id,
        phone_number,
        otp_hash,
        expires_at
      )

      VALUES (?, ?, ?, ?)
      `,
      [
        farmer.id,
        phone,
        otpHash,
        expiresAt,
      ]
    );

    // ------------------------------------------------------
    // SMS MESSAGE
    // ------------------------------------------------------

    const smsMessage =
      `Your Tea Collection login OTP is ${otp}. ` +
      `This OTP is valid for 5 minutes.`;

    // ------------------------------------------------------
    // SEND SMS
    // ------------------------------------------------------

    const smsResult =
      await sendTextLkSms({
        phoneNumber: phone,
        message: smsMessage,
      });

    // ------------------------------------------------------
    // IF SMS FAILED
    // ------------------------------------------------------

    if (!smsResult.success) {
      await pool.query(
        `
        DELETE FROM login_otps

        WHERE farmer_id = ?
        `,
        [farmer.id]
      );

      return res.status(500).json({
        success: false,
        message:
          'Failed to send OTP SMS. Please try again.',
      });
    }

    console.log(
      `Login OTP SMS sent to ${phone}`
    );

    // ------------------------------------------------------
    // RESPONSE
    // ------------------------------------------------------

    return res.status(200).json({
      success: true,
      message:
        'Login OTP sent successfully to your registered phone number.',
      expires_in: 300,
    });
  } catch (error) {
    console.error(
      'sendLoginOtp error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Server error. Please try again later.',
    });
  }
};

// ==========================================================
// LOGIN WITH OTP — VERIFY OTP
// ==========================================================

const verifyLoginOtp = async (req, res) => {
  try {
    const {
      phone_number,
      otp,
    } = req.body;

    // ------------------------------------------------------
    // VALIDATION
    // ------------------------------------------------------

    if (!phone_number || !otp) {
      return res.status(400).json({
        success: false,
        message:
          'Phone number and OTP are required.',
      });
    }

    const phone =
      phone_number.trim();

    const enteredOtp =
      otp.trim();

    // ------------------------------------------------------
    // OTP FORMAT
    // ------------------------------------------------------

    if (!/^\d{6}$/.test(enteredOtp)) {
      return res.status(400).json({
        success: false,
        message:
          'OTP must contain exactly 6 digits.',
      });
    }

    // ------------------------------------------------------
    // GET LATEST LOGIN OTP
    // ------------------------------------------------------

    const [rows] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        phone_number,
        otp_hash,
        expires_at,
        verified_at,
        attempts

      FROM login_otps

      WHERE phone_number = ?

      ORDER BY id DESC

      LIMIT 1
      `,
      [phone]
    );

    // ------------------------------------------------------
    // NO OTP
    // ------------------------------------------------------

    if (rows.length === 0) {
      return res.status(400).json({
        success: false,
        message:
          'No OTP request found. Please request a new OTP.',
      });
    }

    const loginOtp = rows[0];

    // ------------------------------------------------------
    // CHECK ALREADY VERIFIED
    // ------------------------------------------------------

    if (loginOtp.verified_at) {
      return res.status(400).json({
        success: false,
        message:
          'This OTP has already been used. Please request a new OTP.',
      });
    }

    // ------------------------------------------------------
    // MAX ATTEMPTS
    // ------------------------------------------------------

    if (loginOtp.attempts >= 5) {
      return res.status(429).json({
        success: false,
        message:
          'Too many incorrect attempts. Please request a new OTP.',
      });
    }

    // ------------------------------------------------------
    // CHECK EXPIRY
    // ------------------------------------------------------

    const expiresAt =
      new Date(
        loginOtp.expires_at
      );

    if (
      Number.isNaN(
        expiresAt.getTime()
      ) ||
      expiresAt.getTime() <
        Date.now()
    ) {
      return res.status(400).json({
        success: false,
        message:
          'OTP has expired. Please request a new OTP.',
      });
    }

    // ------------------------------------------------------
    // COMPARE OTP
    // ------------------------------------------------------

    const otpMatch =
      await bcrypt.compare(
        enteredOtp,
        loginOtp.otp_hash
      );

    if (!otpMatch) {
      await pool.query(
        `
        UPDATE login_otps

        SET attempts = attempts + 1

        WHERE id = ?
        `,
        [loginOtp.id]
      );

      const remainingAttempts =
        Math.max(
          0,
          4 - loginOtp.attempts
        );

      return res.status(400).json({
        success: false,
        message:
          remainingAttempts > 0
            ? `Invalid OTP. ${remainingAttempts} attempts remaining.`
            : 'Too many incorrect attempts. Please request a new OTP.',
      });
    }

    // ------------------------------------------------------
    // FIND FARMER
    // ------------------------------------------------------

    const [farmerRows] =
      await pool.query(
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

          c.id AS collector_db_id,
          c.collector_id,
          c.full_name AS collector_name,
          c.phone_number AS collector_phone

        FROM farmers f

        LEFT JOIN routes r
          ON f.route_id = r.id

        LEFT JOIN collectors c
          ON c.route_id = r.id
          AND c.status = 'active'

        WHERE f.id = ?

        LIMIT 1
        `,
        [loginOtp.farmer_id]
      );

    if (farmerRows.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          'Farmer account not found.',
      });
    }

    const farmer =
      farmerRows[0];

    // ------------------------------------------------------
    // CHECK FARMER STATUS AGAIN
    // ------------------------------------------------------

    if (
      farmer.status !==
      'active'
    ) {
      let message =
        'Your account is not active.';

      if (
        farmer.status ===
        'pending'
      ) {
        message =
          'Your account is still pending approval.';
      }

      if (
        farmer.status ===
        'rejected'
      ) {
        message =
          'Your account has been rejected.';
      }

      return res.status(403).json({
        success: false,
        message,
      });
    }

    // ------------------------------------------------------
    // MARK OTP AS VERIFIED
    // ------------------------------------------------------

    await pool.query(
      `
      UPDATE login_otps

      SET verified_at = NOW()

      WHERE id = ?
      `,
      [loginOtp.id]
    );

    // ------------------------------------------------------
    // JWT SECRET CHECK
    // ------------------------------------------------------

    if (!process.env.JWT_SECRET) {
      console.error(
        'JWT_SECRET is missing in .env'
      );

      return res.status(500).json({
        success: false,
        message:
          'Server authentication configuration error.',
      });
    }

    // ------------------------------------------------------
    // CREATE JWT
    // ------------------------------------------------------

    const token =
      jwt.sign(
        {
          id:
            farmer.id,

          farmer_id:
            farmer.id,

          farmer_code:
            farmer.farmer_id,

          role:
            'farmer',
        },

        process.env.JWT_SECRET,

        {
          expiresIn: '7d',
        }
      );

    // ------------------------------------------------------
    // DELETE USED LOGIN OTP
    // ------------------------------------------------------

    await pool.query(
      `
      DELETE FROM login_otps

      WHERE farmer_id = ?
      `,
      [farmer.id]
    );

    // ------------------------------------------------------
    // RESPONSE
    // ------------------------------------------------------

    return res.status(200).json({
      success: true,
      message:
        'OTP login successful.',
      token,
      farmer,
    });
  } catch (error) {
    console.error(
      'verifyLoginOtp error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Server error. Please try again later.',
    });
  }
};

// ==========================================================
// REGISTER
// ==========================================================

const register = async (req, res) => {
  try {
    const {
      full_name,
      nic_number,
      phone_number,
      password,
      district,
    } = req.body;

    // ------------------------------------------------------
    // VALIDATION
    // ------------------------------------------------------

    if (
      !full_name ||
      !nic_number ||
      !phone_number ||
      !password
    ) {
      return res.status(400).json({
        success: false,
        message:
          'Full name, NIC, phone number and password are required.',
      });
    }

    // ------------------------------------------------------
    // CHECK EXISTING NIC
    // ------------------------------------------------------

    const [nicRows] = await pool.query(
      `
      SELECT id
      FROM farmers
      WHERE nic_number = ?
      LIMIT 1
      `,
      [nic_number.trim()]
    );

    if (nicRows.length > 0) {
      return res.status(409).json({
        success: false,
        message:
          'A farmer with this NIC number already exists.',
      });
    }

    // ------------------------------------------------------
    // CHECK EXISTING PHONE
    // ------------------------------------------------------

    const [phoneRows] = await pool.query(
      `
      SELECT id
      FROM farmers
      WHERE phone_number = ?
      LIMIT 1
      `,
      [phone_number.trim()]
    );

    if (phoneRows.length > 0) {
      return res.status(409).json({
        success: false,
        message:
          'A farmer with this phone number already exists.',
      });
    }

    // ------------------------------------------------------
    // HASH PASSWORD
    // ------------------------------------------------------

    const passwordHash =
      await bcrypt.hash(
        password,
        10
      );

    // ------------------------------------------------------
    // INSERT FARMER
    // farmer_id (FRM00077 format) is generated from the auto-increment
    // id, so it is unique and always follows the same pattern.
    // ------------------------------------------------------

    const connection = await pool.getConnection();

    let result;
    let farmerId;

    try {
      await connection.beginTransaction();

      [result] = await connection.query(
        `
        INSERT INTO farmers (
          full_name,
          nic_number,
          phone_number,
          password_hash,
          district,
          status
        )

        VALUES (?, ?, ?, ?, ?, 'pending')
        `,
        [
          full_name.trim(),
          nic_number.trim(),
          phone_number.trim(),
          passwordHash,
          district || null,
        ]
      );

      // FRM + 5 digit padded id  ->  FRM00077
      farmerId =
        'FRM' +
        String(result.insertId).padStart(5, '0');

      await connection.query(
        `
        UPDATE farmers
        SET farmer_id = ?
        WHERE id = ?
        `,
        [farmerId, result.insertId]
      );

      await connection.commit();
    } catch (insertError) {
      await connection.rollback();
      throw insertError;
    } finally {
      connection.release();
    }

    // ------------------------------------------------------
    // ADMIN NOTIFICATION
    // ------------------------------------------------------

    try {
      await pool.query(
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
          'New Farmer Registration',
          `A new farmer ${full_name.trim()} (${farmerId}) has registered and is waiting for administrator approval.`,
          'new_farmer',
          result.insertId,
        ]
      );
    } catch (notificationError) {
      console.error(
        'Admin notification insert error:',
        notificationError
      );
    }

    // ------------------------------------------------------
    // RESPONSE
    // ------------------------------------------------------

    return res.status(201).json({
      success: true,
      message:
        'Registration successful. Your account is pending approval.',
      farmer: {
        id: result.insertId,
        farmer_id: farmerId,
        full_name: full_name.trim(),
        nic_number: nic_number.trim(),
        phone_number: phone_number.trim(),
        district: district || null,
        status: 'pending',
      },
    });
  } catch (error) {
    console.error(
      'register error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Server error. Please try again later.',
    });
  }
};

// ==========================================================
// FORGOT PASSWORD — SEND OTP
// ==========================================================

const sendForgotPasswordOtp = async (
  req,
  res
) => {
  try {
    const {
      phone_number,
    } = req.body;

    if (!phone_number) {
      return res.status(400).json({
        success: false,
        message:
          'Phone number is required.',
      });
    }

    const phone =
      phone_number.trim();

    const [farmers] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        full_name,
        phone_number,
        status

      FROM farmers

      WHERE phone_number = ?
      AND status = 'active'

      LIMIT 1
      `,
      [phone]
    );

    if (farmers.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          'No active farmer account found with this phone number.',
      });
    }

    const farmer = farmers[0];

    await pool.query(
      `
      DELETE FROM password_reset_otps

      WHERE farmer_id = ?
      `,
      [farmer.id]
    );

    const otp =
      crypto.randomInt(
        100000,
        1000000
      ).toString();

    const otpHash =
      await bcrypt.hash(
        otp,
        10
      );

    const expiresAt =
      new Date(
        Date.now() +
          5 * 60 * 1000
      );

    await pool.query(
      `
      INSERT INTO password_reset_otps (
        farmer_id,
        phone_number,
        otp_hash,
        expires_at
      )

      VALUES (?, ?, ?, ?)
      `,
      [
        farmer.id,
        phone,
        otpHash,
        expiresAt,
      ]
    );

    const smsMessage =
      `Your Tea Collection password reset OTP is ${otp}. ` +
      `This OTP is valid for 5 minutes.`;

    const smsResult =
      await sendTextLkSms({
        phoneNumber: phone,
        message: smsMessage,
      });

    if (!smsResult.success) {
      await pool.query(
        `
        DELETE FROM password_reset_otps

        WHERE farmer_id = ?
        `,
        [farmer.id]
      );

      return res.status(500).json({
        success: false,
        message:
          'Failed to send OTP SMS. Please try again.',
      });
    }

    console.log(
      `Password reset OTP SMS sent to ${phone}`
    );

    return res.status(200).json({
      success: true,
      message:
        'OTP sent successfully to your registered phone number.',
      expires_in: 300,
    });
  } catch (error) {
    console.error(
      'sendForgotPasswordOtp error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Server error. Please try again later.',
    });
  }
};

// ==========================================================
// FORGOT PASSWORD — VERIFY OTP
// ==========================================================

const verifyForgotPasswordOtp = async (
  req,
  res
) => {
  try {
    const {
      phone_number,
      otp,
    } = req.body;

    if (!phone_number || !otp) {
      return res.status(400).json({
        success: false,
        message:
          'Phone number and OTP are required.',
      });
    }

    const phone =
      phone_number.trim();

    const enteredOtp =
      otp.trim();

    const [rows] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        phone_number,
        otp_hash,
        expires_at,
        verified_at,
        attempts

      FROM password_reset_otps

      WHERE phone_number = ?

      ORDER BY id DESC

      LIMIT 1
      `,
      [phone]
    );

    if (rows.length === 0) {
      return res.status(400).json({
        success: false,
        message:
          'No OTP request found. Please request a new OTP.',
      });
    }

    const resetOtp =
      rows[0];

    if (resetOtp.verified_at) {
      return res.status(400).json({
        success: false,
        message:
          'This OTP has already been used. Please request a new OTP.',
      });
    }

    if (resetOtp.attempts >= 5) {
      return res.status(429).json({
        success: false,
        message:
          'Too many incorrect attempts. Please request a new OTP.',
      });
    }

    const expiresAt =
      new Date(
        resetOtp.expires_at
      );

    if (
      Number.isNaN(
        expiresAt.getTime()
      ) ||
      expiresAt.getTime() <
        Date.now()
    ) {
      return res.status(400).json({
        success: false,
        message:
          'OTP has expired. Please request a new OTP.',
      });
    }

    const otpMatch =
      await bcrypt.compare(
        enteredOtp,
        resetOtp.otp_hash
      );

    if (!otpMatch) {
      await pool.query(
        `
        UPDATE password_reset_otps

        SET attempts = attempts + 1

        WHERE id = ?
        `,
        [resetOtp.id]
      );

      const remainingAttempts =
        Math.max(
          0,
          4 - resetOtp.attempts
        );

      return res.status(400).json({
        success: false,
        message:
          remainingAttempts > 0
            ? `Invalid OTP. ${remainingAttempts} attempts remaining.`
            : 'Too many incorrect attempts. Please request a new OTP.',
      });
    }

    await pool.query(
      `
      UPDATE password_reset_otps

      SET verified_at = NOW()

      WHERE id = ?
      `,
      [resetOtp.id]
    );

    if (!process.env.JWT_SECRET) {
      console.error(
        'JWT_SECRET is missing in .env'
      );

      return res.status(500).json({
        success: false,
        message:
          'Server authentication configuration error.',
      });
    }

    const resetToken =
      jwt.sign(
        {
          farmer_id:
            resetOtp.farmer_id,

          reset_otp_id:
            resetOtp.id,

          purpose:
            'password_reset',
        },
        process.env.JWT_SECRET,
        {
          expiresIn: '10m',
        }
      );

    return res.status(200).json({
      success: true,
      message:
        'OTP verified successfully.',
      reset_token:
        resetToken,
    });
  } catch (error) {
    console.error(
      'verifyForgotPasswordOtp error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Server error. Please try again later.',
    });
  }
};

// ==========================================================
// FORGOT PASSWORD — RESET PASSWORD
// ==========================================================

const resetPassword = async (
  req,
  res
) => {
  try {
    const {
      reset_token,
      new_password,
      confirm_password,
    } = req.body;

    if (!reset_token) {
      return res.status(400).json({
        success: false,
        message:
          'Reset session is missing. Please verify the OTP again.',
      });
    }

    if (
      !new_password ||
      !confirm_password
    ) {
      return res.status(400).json({
        success: false,
        message:
          'New password and confirmation password are required.',
      });
    }

    if (
      new_password !==
      confirm_password
    ) {
      return res.status(400).json({
        success: false,
        message:
          'Passwords do not match.',
      });
    }

    if (new_password.length < 6) {
      return res.status(400).json({
        success: false,
        message:
          'Password must be at least 6 characters long.',
      });
    }

    if (!process.env.JWT_SECRET) {
      console.error(
        'JWT_SECRET is missing in .env'
      );

      return res.status(500).json({
        success: false,
        message:
          'Server authentication configuration error.',
      });
    }

    let decoded;

    try {
      decoded =
        jwt.verify(
          reset_token,
          process.env.JWT_SECRET
        );
    } catch (error) {
      if (
        error.name ===
        'TokenExpiredError'
      ) {
        return res.status(400).json({
          success: false,
          message:
            'Reset session expired. Please request a new OTP.',
        });
      }

      return res.status(400).json({
        success: false,
        message:
          'Invalid reset session. Please verify the OTP again.',
      });
    }

    if (
      decoded.purpose !==
      'password_reset'
    ) {
      return res.status(400).json({
        success: false,
        message:
          'Invalid password reset session.',
      });
    }

    if (
      !decoded.farmer_id ||
      !decoded.reset_otp_id
    ) {
      return res.status(400).json({
        success: false,
        message:
          'Invalid password reset session.',
      });
    }

    const [otpRows] =
      await pool.query(
        `
        SELECT
          id,
          farmer_id,
          phone_number,
          verified_at,
          expires_at

        FROM password_reset_otps

        WHERE id = ?
        AND farmer_id = ?

        LIMIT 1
        `,
        [
          decoded.reset_otp_id,
          decoded.farmer_id,
        ]
      );

    if (otpRows.length === 0) {
      return res.status(400).json({
        success: false,
        message:
          'Reset session is invalid or has already been used.',
      });
    }

    const resetOtp =
      otpRows[0];

    if (!resetOtp.verified_at) {
      return res.status(400).json({
        success: false,
        message:
          'OTP verification is required before resetting the password.',
      });
    }

    const verifiedAt =
      new Date(
        resetOtp.verified_at
      );

    if (
      Number.isNaN(
        verifiedAt.getTime()
      )
    ) {
      return res.status(400).json({
        success: false,
        message:
          'Invalid reset session.',
      });
    }

    const tenMinutes =
      10 * 60 * 1000;

    if (
      Date.now() -
        verifiedAt.getTime() >
      tenMinutes
    ) {
      await pool.query(
        `
        DELETE FROM password_reset_otps

        WHERE id = ?
        `,
        [resetOtp.id]
      );

      return res.status(400).json({
        success: false,
        message:
          'Reset session expired. Please request a new OTP.',
      });
    }

    const [farmerRows] =
      await pool.query(
        `
        SELECT
          id,
          farmer_id,
          phone_number,
          status

        FROM farmers

        WHERE id = ?

        LIMIT 1
        `,
        [decoded.farmer_id]
      );

    if (farmerRows.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          'Farmer account not found.',
      });
    }

    const farmer =
      farmerRows[0];

    if (
      farmer.status !==
      'active'
    ) {
      return res.status(403).json({
        success: false,
        message:
          'This farmer account is not active.',
      });
    }

    const newPasswordHash =
      await bcrypt.hash(
        new_password,
        10
      );

    await pool.query(
      `
      UPDATE farmers

      SET
        password_hash = ?,
        updated_at = NOW()

      WHERE id = ?
      `,
      [
        newPasswordHash,
        farmer.id,
      ]
    );

    await pool.query(
      `
      DELETE FROM password_reset_otps

      WHERE farmer_id = ?
      `,
      [farmer.id]
    );

    return res.status(200).json({
      success: true,
      message:
        'Password reset successfully. You can now login with your new password.',
    });
  } catch (error) {
    console.error(
      'resetPassword error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Server error. Please try again later.',
    });
  }
};

// ==========================================================
// EXPORTS
// ==========================================================

module.exports = {
  loginWithPassword,

  // OTP LOGIN
  sendLoginOtp,
  verifyLoginOtp,

  register,

  // FORGOT PASSWORD
  sendForgotPasswordOtp,
  verifyForgotPasswordOtp,
  resetPassword,
};