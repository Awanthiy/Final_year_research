const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');

const pool =
  require('../config/db');

// ==========================================================
// TEXT.LK SMS HELPER
// ==========================================================

async function sendTextLkSms({
  phoneNumber,
  message,
}) {
  try {
    const apiToken =
      process.env.TEXTLK_API_TOKEN;

    const senderId =
      process.env.TEXTLK_SENDER_ID ||
      'TextLKDemo';

    if (!apiToken) {
      console.error(
        'TEXTLK_API_TOKEN is missing in .env'
      );

      return {
        success: false,
        message:
          'SMS service is not configured.',
      };
    }

    // ------------------------------------------------------
    // Convert Sri Lankan number
    // 0786674274 -> 94786674274
    // ------------------------------------------------------

    let recipient =
      String(phoneNumber).trim();

    if (recipient.startsWith('0')) {
      recipient =
        '94' +
        recipient.substring(1);
    }

    if (!recipient.startsWith('94')) {
      recipient =
        '94' +
        recipient;
    }

    // ------------------------------------------------------
    // SEND SMS
    // ------------------------------------------------------

    const response =
      await fetch(
        'https://app.text.lk/api/v3/sms/send',
        {
          method: 'POST',

          headers: {
            Authorization:
              `Bearer ${apiToken}`,

            'Content-Type':
              'application/json',

            Accept:
              'application/json',
          },

          body: JSON.stringify({
            recipient,
            sender_id: senderId,
            type: 'plain',
            message,
          }),
        }
      );

    const data =
      await response.json();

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
      message:
        'Failed to send SMS.',
    };
  }
}

// ==========================================================
// COLLECTOR LOGIN WITH PASSWORD
// ==========================================================

const loginCollector = async (
  req,
  res
) => {
  try {
    const {
      phone_number,
      password,
    } = req.body;

    // ------------------------------------------------------
    // VALIDATION
    // ------------------------------------------------------

    if (
      !phone_number ||
      !password
    ) {
      return res.status(400).json({
        success: false,
        message:
          'Phone number and password are required.',
      });
    }

    const phone =
      phone_number.trim();

    // ------------------------------------------------------
    // FIND COLLECTOR
    // ------------------------------------------------------

    const [rows] =
      await pool.query(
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
        [phone]
      );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message:
          'Invalid phone number or password.',
      });
    }

    const collector =
      rows[0];

    // ------------------------------------------------------
    // PASSWORD CHECK
    // ------------------------------------------------------

    const passwordMatch =
      await bcrypt.compare(
        password,
        collector.password_hash
      );

    if (!passwordMatch) {
      return res.status(401).json({
        success: false,
        message:
          'Invalid phone number or password.',
      });
    }

    // ------------------------------------------------------
    // STATUS CHECK
    // ------------------------------------------------------

    if (
      collector.status !==
      'active'
    ) {
      return res.status(403).json({
        success: false,
        message:
          'Your collector account is inactive. Please contact the administrator.',
      });
    }

    // ------------------------------------------------------
    // JWT SECRET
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

    // ------------------------------------------------------
    // REMOVE PASSWORD HASH
    // ------------------------------------------------------

    delete collector.password_hash;

    // ------------------------------------------------------
    // RESPONSE
    // ------------------------------------------------------

    return res.status(200).json({
      success: true,
      message:
        'Login successful.',
      token,
      collector,
    });
  } catch (error) {
    console.error(
      'Collector login error:',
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
// COLLECTOR LOGIN WITH OTP — SEND
// ==========================================================

const sendCollectorLoginOtp =
  async (
    req,
    res
  ) => {
    try {
      const {
        phone_number,
      } = req.body;

      // ----------------------------------------------------
      // VALIDATION
      // ----------------------------------------------------

      if (!phone_number) {
        return res.status(400).json({
          success: false,
          message:
            'Phone number is required.',
        });
      }

      const phone =
        phone_number.trim();

      // ----------------------------------------------------
      // FIND ACTIVE COLLECTOR
      // ----------------------------------------------------

      const [collectors] =
        await pool.query(
          `
          SELECT
            id,
            collector_id,
            full_name,
            phone_number,
            status

          FROM collectors

          WHERE phone_number = ?
          AND status = 'active'

          LIMIT 1
          `,
          [phone]
        );

      if (
        collectors.length === 0
      ) {
        return res.status(404).json({
          success: false,
          message:
            'No active collector account found with this phone number.',
        });
      }

      const collector =
        collectors[0];

      // ----------------------------------------------------
      // DELETE OLD OTPs
      // ----------------------------------------------------

      await pool.query(
        `
        DELETE FROM collector_login_otps

        WHERE collector_id = ?
        `,
        [collector.id]
      );

      // ----------------------------------------------------
      // GENERATE 6 DIGIT OTP
      // ----------------------------------------------------

      const otp =
        crypto
          .randomInt(
            100000,
            1000000
          )
          .toString();

      // ----------------------------------------------------
      // HASH OTP
      // ----------------------------------------------------

      const otpHash =
        await bcrypt.hash(
          otp,
          10
        );

      // ----------------------------------------------------
      // OTP EXPIRY
      // 5 MINUTES
      // ----------------------------------------------------

      const expiresAt =
        new Date(
          Date.now() +
          5 * 60 * 1000
        );

      // ----------------------------------------------------
      // SAVE OTP
      // ----------------------------------------------------

      await pool.query(
        `
        INSERT INTO collector_login_otps (
          collector_id,
          phone_number,
          otp_hash,
          expires_at
        )

        VALUES (?, ?, ?, ?)
        `,
        [
          collector.id,
          phone,
          otpHash,
          expiresAt,
        ]
      );

      // ----------------------------------------------------
      // SMS MESSAGE
      // ----------------------------------------------------

      const smsMessage =
        `Your Tea Collection collector login OTP is ${otp}. ` +
        `This OTP is valid for 5 minutes.`;

      // ----------------------------------------------------
      // SEND SMS
      // ----------------------------------------------------

      const smsResult =
        await sendTextLkSms({
          phoneNumber: phone,
          message:
            smsMessage,
        });

      // ----------------------------------------------------
      // SMS FAILED
      // ----------------------------------------------------

      if (!smsResult.success) {
        await pool.query(
          `
          DELETE FROM collector_login_otps

          WHERE collector_id = ?
          `,
          [collector.id]
        );

        return res.status(500).json({
          success: false,
          message:
            'Failed to send OTP SMS. Please try again.',
        });
      }

      console.log(
        `Collector login OTP SMS sent to ${phone}`
      );

      // ----------------------------------------------------
      // RESPONSE
      // ----------------------------------------------------

      return res.status(200).json({
        success: true,
        message:
          'Login OTP sent successfully to your registered phone number.',
        expires_in: 300,
      });
    } catch (error) {
      console.error(
        'sendCollectorLoginOtp error:',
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
// COLLECTOR LOGIN WITH OTP — VERIFY
// ==========================================================

const verifyCollectorLoginOtp =
  async (
    req,
    res
  ) => {
    try {
      const {
        phone_number,
        otp,
      } = req.body;

      // ----------------------------------------------------
      // VALIDATION
      // ----------------------------------------------------

      if (
        !phone_number ||
        !otp
      ) {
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

      // ----------------------------------------------------
      // OTP FORMAT
      // ----------------------------------------------------

      if (
        !/^\d{6}$/.test(
          enteredOtp
        )
      ) {
        return res.status(400).json({
          success: false,
          message:
            'OTP must contain exactly 6 digits.',
        });
      }

      // ----------------------------------------------------
      // GET LATEST OTP
      // ----------------------------------------------------

      const [rows] =
        await pool.query(
          `
          SELECT
            id,
            collector_id,
            phone_number,
            otp_hash,
            expires_at,
            verified_at,
            attempts

          FROM collector_login_otps

          WHERE phone_number = ?

          ORDER BY id DESC

          LIMIT 1
          `,
          [phone]
        );

      // ----------------------------------------------------
      // NO OTP
      // ----------------------------------------------------

      if (rows.length === 0) {
        return res.status(400).json({
          success: false,
          message:
            'No OTP request found. Please request a new OTP.',
        });
      }

      const loginOtp =
        rows[0];

      // ----------------------------------------------------
      // ALREADY VERIFIED
      // ----------------------------------------------------

      if (
        loginOtp.verified_at
      ) {
        return res.status(400).json({
          success: false,
          message:
            'This OTP has already been used. Please request a new OTP.',
        });
      }

      // ----------------------------------------------------
      // MAX ATTEMPTS
      // ----------------------------------------------------

      if (
        loginOtp.attempts >= 5
      ) {
        return res.status(429).json({
          success: false,
          message:
            'Too many incorrect attempts. Please request a new OTP.',
        });
      }

      // ----------------------------------------------------
      // CHECK EXPIRY
      // ----------------------------------------------------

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

      // ----------------------------------------------------
      // COMPARE OTP
      // ----------------------------------------------------

      const otpMatch =
        await bcrypt.compare(
          enteredOtp,
          loginOtp.otp_hash
        );

      if (!otpMatch) {
        await pool.query(
          `
          UPDATE collector_login_otps

          SET attempts =
            attempts + 1

          WHERE id = ?
          `,
          [loginOtp.id]
        );

        const remainingAttempts =
          Math.max(
            0,
            4 -
              loginOtp.attempts
          );

        return res.status(400).json({
          success: false,
          message:
            remainingAttempts > 0
              ? `Invalid OTP. ${remainingAttempts} attempts remaining.`
              : 'Too many incorrect attempts. Please request a new OTP.',
        });
      }

      // ----------------------------------------------------
      // FIND COLLECTOR
      // ----------------------------------------------------

      const [
        collectorRows,
      ] =
        await pool.query(
          `
          SELECT
            c.id,
            c.collector_id,
            c.full_name,
            c.nic_number,
            c.phone_number,
            c.status,
            c.route_id,
            c.created_at,

            r.route_name,
            r.collection_center,
            r.district

          FROM collectors c

          LEFT JOIN routes r
            ON c.route_id = r.id

          WHERE c.id = ?

          LIMIT 1
          `,
          [
            loginOtp.collector_id,
          ]
        );

      if (
        collectorRows.length === 0
      ) {
        return res.status(404).json({
          success: false,
          message:
            'Collector account not found.',
        });
      }

      const collector =
        collectorRows[0];

      // ----------------------------------------------------
      // CHECK STATUS AGAIN
      // ----------------------------------------------------

      if (
        collector.status !==
        'active'
      ) {
        return res.status(403).json({
          success: false,
          message:
            'Your collector account is inactive. Please contact the administrator.',
        });
      }

      // ----------------------------------------------------
      // MARK OTP VERIFIED
      // ----------------------------------------------------

      await pool.query(
        `
        UPDATE collector_login_otps

        SET verified_at = NOW()

        WHERE id = ?
        `,
        [loginOtp.id]
      );

      // ----------------------------------------------------
      // JWT SECRET CHECK
      // ----------------------------------------------------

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

      // ----------------------------------------------------
      // CREATE JWT
      // ----------------------------------------------------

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

      // ----------------------------------------------------
      // DELETE USED OTP
      // ----------------------------------------------------

      await pool.query(
        `
        DELETE FROM collector_login_otps

        WHERE collector_id = ?
        `,
        [collector.id]
      );

      // ----------------------------------------------------
      // RESPONSE
      // ----------------------------------------------------

      return res.status(200).json({
        success: true,
        message:
          'OTP login successful.',
        token,
        collector,
      });
    } catch (error) {
      console.error(
        'verifyCollectorLoginOtp error:',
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
// CHANGE COLLECTOR PASSWORD
// ==========================================================

const changePassword = async (
  req,
  res
) => {
  try {
    // ------------------------------------------------------
    // JWT MIDDLEWARE
    // ------------------------------------------------------

    const collectorId =
      req.user.id;

    const {
      current_password,
      new_password,
    } = req.body;

    // ------------------------------------------------------
    // VALIDATION
    // ------------------------------------------------------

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

    // ------------------------------------------------------
    // FIND COLLECTOR
    // ------------------------------------------------------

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

    // ------------------------------------------------------
    // STATUS CHECK
    // ------------------------------------------------------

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

    // ------------------------------------------------------
    // CURRENT PASSWORD CHECK
    // ------------------------------------------------------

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

    // ------------------------------------------------------
    // SAME PASSWORD CHECK
    // ------------------------------------------------------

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

    // ------------------------------------------------------
    // HASH PASSWORD
    // ------------------------------------------------------

    const newPasswordHash =
      await bcrypt.hash(
        new_password,
        10
      );

    // ------------------------------------------------------
    // UPDATE
    // ------------------------------------------------------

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

    // ------------------------------------------------------
    // RESPONSE
    // ------------------------------------------------------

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

// ==========================================================
// COLLECTOR FORGOT PASSWORD — SEND OTP
// ==========================================================

const sendCollectorForgotPasswordOtp = async (
  req,
  res
) => {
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

    const phone =
      phone_number.trim();

    // ------------------------------------------------------
    // FIND ACTIVE COLLECTOR
    // ------------------------------------------------------

    const [collectors] =
      await pool.query(
        `
        SELECT
          id,
          collector_id,
          full_name,
          phone_number,
          status

        FROM collectors

        WHERE phone_number = ?
        AND status = 'active'

        LIMIT 1
        `,
        [phone]
      );

    if (collectors.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          'No active collector account found with this phone number.',
      });
    }

    const collector =
      collectors[0];

    // ------------------------------------------------------
    // DELETE OLD RESET OTPs
    // ------------------------------------------------------

    await pool.query(
      `
      DELETE FROM collector_password_reset_otps

      WHERE collector_id = ?
      `,
      [collector.id]
    );

    // ------------------------------------------------------
    // GENERATE 6 DIGIT OTP
    // ------------------------------------------------------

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

    // ------------------------------------------------------
    // OTP EXPIRY — 5 MINUTES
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
      INSERT INTO collector_password_reset_otps (
        collector_id,
        phone_number,
        otp_hash,
        expires_at
      )

      VALUES (?, ?, ?, ?)
      `,
      [
        collector.id,
        phone,
        otpHash,
        expiresAt,
      ]
    );

    // ------------------------------------------------------
    // SEND SMS
    // ------------------------------------------------------

    const smsMessage =
      `Your Tea Collection collector password reset OTP is ${otp}. ` +
      `This OTP is valid for 5 minutes.`;

    const smsResult =
      await sendTextLkSms({
        phoneNumber: phone,
        message: smsMessage,
      });

    if (!smsResult.success) {
      await pool.query(
        `
        DELETE FROM collector_password_reset_otps

        WHERE collector_id = ?
        `,
        [collector.id]
      );

      return res.status(500).json({
        success: false,
        message:
          'Failed to send OTP SMS. Please try again.',
      });
    }

    console.log(
      `Collector password reset OTP SMS sent to ${phone}`
    );

    return res.status(200).json({
      success: true,
      message:
        'OTP sent successfully to your registered phone number.',
      expires_in: 300,
    });
  } catch (error) {
    console.error(
      'sendCollectorForgotPasswordOtp error:',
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
// COLLECTOR FORGOT PASSWORD — VERIFY OTP
// ==========================================================

const verifyCollectorForgotPasswordOtp = async (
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

    // ------------------------------------------------------
    // FIND LATEST RESET OTP
    // ------------------------------------------------------

    const [rows] =
      await pool.query(
        `
        SELECT
          id,
          collector_id,
          phone_number,
          otp_hash,
          expires_at,
          verified_at,
          attempts

        FROM collector_password_reset_otps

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
        UPDATE collector_password_reset_otps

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

    // ------------------------------------------------------
    // MARK VERIFIED
    // ------------------------------------------------------

    await pool.query(
      `
      UPDATE collector_password_reset_otps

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

    // ------------------------------------------------------
    // ISSUE SHORT-LIVED RESET TOKEN
    // ------------------------------------------------------

    const resetToken =
      jwt.sign(
        {
          collector_id:
            resetOtp.collector_id,

          reset_otp_id:
            resetOtp.id,

          purpose:
            'collector_password_reset',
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
      'verifyCollectorForgotPasswordOtp error:',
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
// COLLECTOR FORGOT PASSWORD — RESET PASSWORD
// ==========================================================

const resetCollectorPassword = async (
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

    if (!new_password || !confirm_password) {
      return res.status(400).json({
        success: false,
        message:
          'New password and confirmation password are required.',
      });
    }

    if (new_password !== confirm_password) {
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

    // ------------------------------------------------------
    // VERIFY RESET TOKEN
    // ------------------------------------------------------

    let decoded;

    try {
      decoded =
        jwt.verify(
          reset_token,
          process.env.JWT_SECRET
        );
    } catch (error) {
      if (error.name === 'TokenExpiredError') {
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

    if (decoded.purpose !== 'collector_password_reset') {
      return res.status(400).json({
        success: false,
        message:
          'Invalid password reset session.',
      });
    }

    if (
      !decoded.collector_id ||
      !decoded.reset_otp_id
    ) {
      return res.status(400).json({
        success: false,
        message:
          'Invalid password reset session.',
      });
    }

    // ------------------------------------------------------
    // FIND & VALIDATE OTP RECORD
    // ------------------------------------------------------

    const [otpRows] =
      await pool.query(
        `
        SELECT
          id,
          collector_id,
          phone_number,
          verified_at,
          expires_at

        FROM collector_password_reset_otps

        WHERE id = ?
        AND collector_id = ?

        LIMIT 1
        `,
        [
          decoded.reset_otp_id,
          decoded.collector_id,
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

    if (Number.isNaN(verifiedAt.getTime())) {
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
        DELETE FROM collector_password_reset_otps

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

    // ------------------------------------------------------
    // FIND COLLECTOR
    // ------------------------------------------------------

    const [collectorRows] =
      await pool.query(
        `
        SELECT
          id,
          collector_id,
          phone_number,
          status

        FROM collectors

        WHERE id = ?

        LIMIT 1
        `,
        [decoded.collector_id]
      );

    if (collectorRows.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          'Collector account not found.',
      });
    }

    const collector =
      collectorRows[0];

    if (collector.status !== 'active') {
      return res.status(403).json({
        success: false,
        message:
          'This collector account is not active.',
      });
    }

    // ------------------------------------------------------
    // UPDATE PASSWORD
    // ------------------------------------------------------

    const newPasswordHash =
      await bcrypt.hash(
        new_password,
        10
      );

    await pool.query(
      `
      UPDATE collectors

      SET password_hash = ?

      WHERE id = ?
      `,
      [
        newPasswordHash,
        collector.id,
      ]
    );

    await pool.query(
      `
      DELETE FROM collector_password_reset_otps

      WHERE collector_id = ?
      `,
      [collector.id]
    );

    return res.status(200).json({
      success: true,
      message:
        'Password reset successfully. You can now login with your new password.',
    });
  } catch (error) {
    console.error(
      'resetCollectorPassword error:',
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
  loginCollector,
  sendCollectorLoginOtp,
  verifyCollectorLoginOtp,
  changePassword,

  // FORGOT PASSWORD
  sendCollectorForgotPasswordOtp,
  verifyCollectorForgotPasswordOtp,
  resetCollectorPassword,
};