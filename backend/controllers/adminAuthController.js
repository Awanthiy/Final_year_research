const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");
const pool = require("../config/db");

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