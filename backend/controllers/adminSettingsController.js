const pool = require("../config/db");

// ==========================================================
// GET ADMIN SETTINGS
// GET /api/admin/settings
// ==========================================================

exports.getAdminSettings = async (req, res) => {
  try {
    const adminId = req.user.id;

    if (!adminId) {
      return res.status(401).json({
        success: false,
        message: "Admin authentication required",
      });
    }

    // --------------------------------------------------------
    // GET ADMIN DETAILS
    // --------------------------------------------------------

    const [admins] = await pool.query(
      `
      SELECT
        id,
        admin_id,
        full_name,
        email,
        phone_number,
        role,
        status
      FROM admins
      WHERE id = ?
      LIMIT 1
      `,
      [adminId]
    );

    if (admins.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Admin account not found",
      });
    }

    const admin = admins[0];

    // --------------------------------------------------------
    // GET PROFILE IMAGE
    // --------------------------------------------------------

    const [settings] = await pool.query(
      `
      SELECT
        profile_image
      FROM admin_settings
      WHERE admin_id = ?
      LIMIT 1
      `,
      [adminId]
    );

    const profileImage =
      settings.length > 0
        ? settings[0].profile_image
        : null;

    // --------------------------------------------------------
    // RESPONSE
    // --------------------------------------------------------

    return res.status(200).json({
      success: true,
      message: "Admin settings loaded successfully",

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
    console.error(
      "Get admin settings error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Server error while loading admin settings",
    });
  }
};

// ==========================================================
// UPDATE ADMIN SETTINGS
// PUT /api/admin/settings
// ==========================================================

exports.updateAdminSettings = async (req, res) => {
  try {
    const adminId = req.user.id;

    if (!adminId) {
      return res.status(401).json({
        success: false,
        message: "Admin authentication required",
      });
    }

    const {
      full_name,
      email,
      phone_number,
      profile_image,
    } = req.body;

    // --------------------------------------------------------
    // VALIDATION
    // --------------------------------------------------------

    if (!full_name || !full_name.trim()) {
      return res.status(400).json({
        success: false,
        message: "Full name is required",
      });
    }

    if (!email || !email.trim()) {
      return res.status(400).json({
        success: false,
        message: "Email address is required",
      });
    }

    // --------------------------------------------------------
    // CHECK EMAIL
    // --------------------------------------------------------

    const [existingAdmin] = await pool.query(
      `
      SELECT
        id
      FROM admins
      WHERE email = ?
        AND id != ?
      LIMIT 1
      `,
      [email.trim(), adminId]
    );

    if (existingAdmin.length > 0) {
      return res.status(409).json({
        success: false,
        message: "This email address is already in use",
      });
    }

    // --------------------------------------------------------
    // UPDATE ADMINS TABLE
    // --------------------------------------------------------

    await pool.query(
      `
      UPDATE admins
      SET
        full_name = ?,
        email = ?,
        phone_number = ?
      WHERE id = ?
      `,
      [
        full_name.trim(),
        email.trim(),
        phone_number
          ? phone_number.trim()
          : null,
        adminId,
      ]
    );

    // --------------------------------------------------------
    // INSERT / UPDATE ADMIN SETTINGS
    // --------------------------------------------------------

    await pool.query(
      `
      INSERT INTO admin_settings
        (
          admin_id,
          full_name,
          email,
          phone_number,
          profile_image
        )
      VALUES
        (?, ?, ?, ?, ?)
      ON DUPLICATE KEY UPDATE
        full_name = VALUES(full_name),
        email = VALUES(email),
        phone_number = VALUES(phone_number),
        profile_image = VALUES(profile_image)
      `,
      [
        adminId,
        full_name.trim(),
        email.trim(),
        phone_number
          ? phone_number.trim()
          : null,
        profile_image || null,
      ]
    );

    // --------------------------------------------------------
    // GET UPDATED ADMIN
    // --------------------------------------------------------

    const [updatedAdmins] = await pool.query(
      `
      SELECT
        id,
        admin_id,
        full_name,
        email,
        phone_number,
        role,
        status
      FROM admins
      WHERE id = ?
      LIMIT 1
      `,
      [adminId]
    );

    const updatedAdmin =
      updatedAdmins[0];

    // --------------------------------------------------------
    // GET UPDATED PROFILE IMAGE
    // --------------------------------------------------------

    const [updatedSettings] =
      await pool.query(
        `
        SELECT
          profile_image
        FROM admin_settings
        WHERE admin_id = ?
        LIMIT 1
        `,
        [adminId]
      );

    const updatedProfileImage =
      updatedSettings.length > 0
        ? updatedSettings[0].profile_image
        : null;

    // --------------------------------------------------------
    // RESPONSE
    // --------------------------------------------------------

    return res.status(200).json({
      success: true,
      message: "Admin settings updated successfully",

      admin: {
        id: updatedAdmin.id,
        admin_id: updatedAdmin.admin_id,
        full_name: updatedAdmin.full_name,
        email: updatedAdmin.email,
        phone_number:
          updatedAdmin.phone_number,
        role: updatedAdmin.role,
        status: updatedAdmin.status,
        profile_image:
          updatedProfileImage,
      },
    });
  } catch (error) {
    console.error(
      "Update admin settings error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Server error while updating admin settings",
    });
  }
};