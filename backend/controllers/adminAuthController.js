const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");
const pool = require("../config/db");
const { sendTextLkSms } = require("../utils/sms");

// ==========================================================
// ADMIN LOGIN
// POST /api/admin-auth/login
// ==========================================================

exports.login = async (req, res) => {
  const { email, password } = req.body;

  // ========================================================
  // VALIDATION
  // ========================================================

  if (!email || !password) {
    return res.status(400).json({
      success: false,
      message: "Email and password are required",
    });
  }

  try {
    // ========================================================
    // FIND ADMIN + PROFILE IMAGE
    // ========================================================

    const [rows] = await pool.query(
      `
      SELECT
        a.id,
        a.admin_id,
        a.full_name,
        a.email,
        a.phone_number,
        a.password_hash,
        a.role,
        a.status,
        a.last_login,
        s.profile_image
      FROM admins a
      LEFT JOIN admin_settings s
        ON s.admin_id = a.id
      WHERE a.email = ?
      LIMIT 1
      `,
      [email.trim()]
    );

    // ========================================================
    // ADMIN NOT FOUND
    // ========================================================

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: "Invalid email or password",
      });
    }

    const admin = rows[0];

    // ========================================================
    // CHECK PASSWORD
    // ========================================================

    const passwordMatch = await bcrypt.compare(
      password,
      admin.password_hash
    );

    if (!passwordMatch) {
      return res.status(401).json({
        success: false,
        message: "Invalid email or password",
      });
    }

    // ========================================================
    // CHECK ACCOUNT STATUS
    // ========================================================

    if (admin.status !== "active") {
      return res.status(403).json({
        success: false,
        message: "Your admin account is inactive",
      });
    }

    // ========================================================
    // GENERATE JWT
    // ========================================================

    const token = jwt.sign(
      {
        id: admin.id,
        admin_id: admin.admin_id,
        role: admin.role,
      },
      process.env.JWT_SECRET,
      {
        expiresIn: "7d",
      }
    );

    // ========================================================
    // UPDATE LAST LOGIN
    // ========================================================

    await pool.query(
      `
      UPDATE admins
      SET last_login = NOW()
      WHERE id = ?
      `,
      [admin.id]
    );

    // ========================================================
    // PROFILE IMAGE URL
    // ========================================================

    let profileImage = admin.profile_image || "";

    if (
      profileImage &&
      !profileImage.startsWith("http://") &&
      !profileImage.startsWith("https://")
    ) {
      profileImage = `${req.protocol}://${req.get(
        "host"
      )}${profileImage.startsWith("/") ? "" : "/"}${profileImage}`;
    }

    // ========================================================
    // SUCCESS RESPONSE
    // ========================================================

    return res.status(200).json({
      success: true,
      message: "Admin login successful",

      token,

      admin: {
        id: admin.id,
        admin_id: admin.admin_id,
        full_name: admin.full_name,
        email: admin.email,
        phone_number: admin.phone_number,
        role: admin.role,
        status: admin.status,
        profile_image: profileImage,
      },
    });
  } catch (error) {
    console.error("Admin login error:", error);

    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};

// ==========================================================
// HELPERS
// ==========================================================

function generateOtp() {
  // 6-digit numeric OTP, e.g. "042917"
  return String(Math.floor(100000 + Math.random() * 900000));
}

function maskPhoneNumber(phoneNumber) {
  if (!phoneNumber || phoneNumber.length < 4) return "your registered number";

  const visible = phoneNumber.slice(-3);
  return `${phoneNumber.slice(0, 2)}${"*".repeat(
    phoneNumber.length - 5
  )}${visible}`;
}

// ==========================================================
// FORGOT PASSWORD (SEND OTP VIA SMS)
// POST /api/admin-auth/forgot-password
// ==========================================================

exports.forgotPassword = async (req, res) => {
  const { email } = req.body;

  // ========================================================
  // VALIDATION
  // ========================================================

  if (!email) {
    return res.status(400).json({
      success: false,
      message: "Email is required",
    });
  }

  try {
    // ========================================================
    // FIND ADMIN
    // ========================================================

    const [rows] = await pool.query(
      `
      SELECT id, full_name, email, phone_number, status
      FROM admins
      WHERE email = ?
      LIMIT 1
      `,
      [email.trim()]
    );

    // --------------------------------------------------------
    // Don't reveal whether the email exists — always respond
    // the same way to avoid leaking valid admin emails.
    // --------------------------------------------------------

    if (rows.length === 0) {
      return res.status(200).json({
        success: true,
        message:
          "If that email is registered, an OTP has been sent to the linked phone number.",
      });
    }

    const admin = rows[0];

    if (!admin.phone_number) {
      return res.status(400).json({
        success: false,
        message:
          "No phone number is linked to this admin account. Please contact the system administrator.",
      });
    }

    if (admin.status !== "active") {
      return res.status(403).json({
        success: false,
        message: "This admin account is inactive",
      });
    }

    // ========================================================
    // GENERATE + SAVE OTP (valid for 5 minutes)
    // ========================================================

    const otp = generateOtp();
    const otpExpiry = new Date(Date.now() + 5 * 60 * 1000);

    await pool.query(
      `
      UPDATE admins
      SET reset_otp = ?, reset_otp_expiry = ?
      WHERE id = ?
      `,
      [otp, otpExpiry, admin.id]
    );

    // ========================================================
    // SEND OTP VIA SMS
    // ========================================================

    const smsResult = await sendTextLkSms({
      phoneNumber: admin.phone_number,
      message: `Your Tea Collection admin password reset OTP is ${otp}. It expires in 5 minutes. Do not share this code.`,
    });

    if (!smsResult.success) {
      return res.status(500).json({
        success: false,
        message: smsResult.message || "Failed to send OTP. Please try again.",
      });
    }

    // ========================================================
    // SUCCESS RESPONSE
    // ========================================================

    return res.status(200).json({
      success: true,
      message: `An OTP has been sent to ${maskPhoneNumber(
        admin.phone_number
      )}.`,
    });
  } catch (error) {
    console.error("Admin forgot password error:", error);

    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};

// ==========================================================
// RESET PASSWORD (VERIFY OTP + SET NEW PASSWORD)
// POST /api/admin-auth/reset-password
// ==========================================================

exports.resetPassword = async (req, res) => {
  const { email, otp, newPassword } = req.body;

  // ========================================================
  // VALIDATION
  // ========================================================

  if (!email || !otp || !newPassword) {
    return res.status(400).json({
      success: false,
      message: "Email, OTP and new password are required",
    });
  }

  if (newPassword.length < 6) {
    return res.status(400).json({
      success: false,
      message: "Password must be at least 6 characters",
    });
  }

  try {
    // ========================================================
    // FIND ADMIN
    // ========================================================

    const [rows] = await pool.query(
      `
      SELECT id, reset_otp, reset_otp_expiry
      FROM admins
      WHERE email = ?
      LIMIT 1
      `,
      [email.trim()]
    );

    if (rows.length === 0) {
      return res.status(400).json({
        success: false,
        message: "Invalid or expired OTP",
      });
    }

    const admin = rows[0];

    // ========================================================
    // VALIDATE OTP
    // ========================================================

    if (!admin.reset_otp || admin.reset_otp !== String(otp).trim()) {
      return res.status(400).json({
        success: false,
        message: "Invalid or expired OTP",
      });
    }

    if (
      !admin.reset_otp_expiry ||
      new Date(admin.reset_otp_expiry) < new Date()
    ) {
      return res.status(400).json({
        success: false,
        message: "OTP has expired. Please request a new one.",
      });
    }

    // ========================================================
    // UPDATE PASSWORD + CLEAR OTP
    // ========================================================

    const passwordHash = await bcrypt.hash(newPassword, 10);

    await pool.query(
      `
      UPDATE admins
      SET password_hash = ?, reset_otp = NULL, reset_otp_expiry = NULL
      WHERE id = ?
      `,
      [passwordHash, admin.id]
    );

    // ========================================================
    // SUCCESS RESPONSE
    // ========================================================

    return res.status(200).json({
      success: true,
      message: "Password reset successful. You can now log in.",
    });
  } catch (error) {
    console.error("Admin reset password error:", error);

    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};