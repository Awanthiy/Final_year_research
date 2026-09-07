const pool = require("../config/db");
const bcrypt = require("bcryptjs");
const fs = require("fs");
const path = require("path");

// ==========================================================
// UPLOAD DIRECTORY
// ==========================================================

const uploadDirectory = path.join(
  __dirname,
  "../uploads/admin-profiles"
);

if (!fs.existsSync(uploadDirectory)) {
  fs.mkdirSync(uploadDirectory, {
    recursive: true,
  });
}

// ==========================================================
// PROFILE IMAGE URL
// ==========================================================

const getProfileImageUrl = (
  req,
  imagePath
) => {
  if (!imagePath) {
    return null;
  }

  // Already full URL
  if (
    imagePath.startsWith("http://") ||
    imagePath.startsWith("https://")
  ) {
    return imagePath;
  }

  const cleanPath =
    imagePath.startsWith("/")
      ? imagePath
      : `/${imagePath}`;

  return `${req.protocol}://${req.get(
    "host"
  )}${cleanPath}`;
};

// ==========================================================
// DELETE OLD PROFILE IMAGE
// ==========================================================

const deleteProfileImageFile = (
  imagePath
) => {
  if (!imagePath) {
    return;
  }

  try {
    let cleanPath = imagePath;

    // If DB contains full URL
    if (
      cleanPath.startsWith("http://") ||
      cleanPath.startsWith("https://")
    ) {
      const url = new URL(cleanPath);
      cleanPath = url.pathname;
    }

    cleanPath = cleanPath
      .replace(/^\/+/, "");

    // Support old path format
    cleanPath = cleanPath.replace(
      /^uploads[\\/]/,
      ""
    );

    if (
      !cleanPath.startsWith(
        "admin-profiles/"
      )
    ) {
      return;
    }

    const filename = path.basename(
      cleanPath
    );

    const filePath = path.join(
      uploadDirectory,
      filename
    );

    if (fs.existsSync(filePath)) {
      fs.unlinkSync(filePath);

      console.log(
        "Deleted old profile image:",
        filePath
      );
    }
  } catch (error) {
    console.warn(
      "Could not delete old profile image:",
      error.message
    );
  }
};

// ==========================================================
// GET ADMIN SETTINGS
// ==========================================================

exports.getAdminSettings = async (
  req,
  res
) => {
  try {
    const adminId = req.user?.id;

    if (!adminId) {
      return res.status(401).json({
        success: false,
        message:
          "Administrator authentication required.",
      });
    }

    const [rows] = await pool.query(
      `
      SELECT
        a.id,
        a.admin_id,
        a.full_name,
        a.email,
        a.phone_number,
        a.role,
        a.status,
        a.last_login,
        a.created_at,
        a.updated_at,
        s.profile_image
      FROM admins a
      LEFT JOIN admin_settings s
        ON s.admin_id = a.id
      WHERE a.id = ?
      LIMIT 1
      `,
      [adminId]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          "Administrator account not found.",
      });
    }

    const admin = rows[0];

    admin.profile_image =
      getProfileImageUrl(
        req,
        admin.profile_image
      );

    return res.status(200).json({
      success: true,
      admin,
    });
  } catch (error) {
    console.error(
      "Get admin settings error:",
      error
    );

    return res.status(500).json({
      success: false,
      message:
        "Failed to load administrator settings.",
    });
  }
};

// ==========================================================
// UPDATE ADMIN SETTINGS
// ==========================================================

exports.updateAdminSettings = async (
  req,
  res
) => {
  let uploadedFilePath = null;

  try {
    const adminId = req.user?.id;

    if (!adminId) {
      return res.status(401).json({
        success: false,
        message:
          "Administrator authentication required.",
      });
    }

    // IMPORTANT
    const {
      full_name,
      email,
      phone_number,
      remove_profile_image,
    } = req.body || {};

    console.log(
      "========== ADMIN PROFILE UPDATE =========="
    );

    console.log("Admin ID:", adminId);

    console.log(
      "Request body:",
      req.body
    );

    console.log(
      "Uploaded file:",
      req.file
        ? {
            fieldname:
              req.file.fieldname,
            originalname:
              req.file.originalname,
            filename:
              req.file.filename,
            mimetype:
              req.file.mimetype,
            size:
              req.file.size,
            path:
              req.file.path,
          }
        : null
    );

    console.log(
      "==========================================="
    );

    // ======================================================
    // VALIDATION
    // ======================================================

    if (
      !full_name ||
      !String(full_name).trim()
    ) {
      return res.status(400).json({
        success: false,
        message:
          "Full name is required.",
      });
    }

    if (
      !email ||
      !String(email).trim()
    ) {
      return res.status(400).json({
        success: false,
        message:
          "Email address is required.",
      });
    }

    const cleanFullName =
      String(full_name).trim();

    const cleanEmail =
      String(email).trim();

    const cleanPhone =
      phone_number
        ? String(phone_number).trim()
        : "";

    // ======================================================
    // GET CURRENT ADMIN
    // ======================================================

    const [adminRows] =
      await pool.query(
        `
        SELECT
          id,
          full_name,
          email,
          phone_number
        FROM admins
        WHERE id = ?
        LIMIT 1
        `,
        [adminId]
      );

    if (adminRows.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          "Administrator account not found.",
      });
    }

    // ======================================================
    // CHECK EMAIL
    // ======================================================

    const [duplicateRows] =
      await pool.query(
        `
        SELECT id
        FROM admins
        WHERE email = ?
          AND id <> ?
        LIMIT 1
        `,
        [
          cleanEmail,
          adminId,
        ]
      );

    if (duplicateRows.length > 0) {
      return res.status(409).json({
        success: false,
        message:
          "This email address is already used by another administrator.",
      });
    }

    // ======================================================
    // CURRENT PROFILE IMAGE
    // ======================================================

    const [settingsRows] =
      await pool.query(
        `
        SELECT
          admin_id,
          profile_image
        FROM admin_settings
        WHERE admin_id = ?
        LIMIT 1
        `,
        [adminId]
      );

    const oldProfileImage =
      settingsRows.length > 0
        ? settingsRows[0]
            .profile_image
        : null;

    // ======================================================
    // NEW PROFILE IMAGE
    // ======================================================

    let profileImage =
      oldProfileImage;

    const shouldRemoveImage =
      String(
        remove_profile_image
      ).toLowerCase() === "true" ||
      String(
        remove_profile_image
      ) === "1";

    if (req.file) {
      uploadedFilePath =
        req.file.path;

      // IMPORTANT:
      // Store URL path in DB
      profileImage =
        `/uploads/admin-profiles/${req.file.filename}`;

      console.log(
        "New profile image path:",
        profileImage
      );
    } else if (
      shouldRemoveImage
    ) {
      profileImage = null;
    }

    // ======================================================
    // UPDATE ADMINS TABLE
    // ======================================================

    await pool.query(
      `
      UPDATE admins
      SET
        full_name = ?,
        email = ?,
        phone_number = ?,
        updated_at = CURRENT_TIMESTAMP
      WHERE id = ?
      `,
      [
        cleanFullName,
        cleanEmail,
        cleanPhone,
        adminId,
      ]
    );

    // ======================================================
    // UPDATE / INSERT ADMIN SETTINGS
    // ======================================================

    if (settingsRows.length > 0) {
      await pool.query(
        `
        UPDATE admin_settings
        SET profile_image = ?
        WHERE admin_id = ?
        `,
        [
          profileImage,
          adminId,
        ]
      );
    } else {
      await pool.query(
        `
        INSERT INTO admin_settings
        (
          admin_id,
          profile_image
        )
        VALUES (?, ?)
        `,
        [
          adminId,
          profileImage,
        ]
      );
    }

    // ======================================================
    // DELETE OLD IMAGE
    // ======================================================

    if (
      (req.file ||
        shouldRemoveImage) &&
      oldProfileImage &&
      oldProfileImage !==
        profileImage
    ) {
      deleteProfileImageFile(
        oldProfileImage
      );
    }

    // ======================================================
    // GET UPDATED ADMIN
    // ======================================================

    const [updatedRows] =
      await pool.query(
        `
        SELECT
          a.id,
          a.admin_id,
          a.full_name,
          a.email,
          a.phone_number,
          a.role,
          a.status,
          a.last_login,
          a.created_at,
          a.updated_at,
          s.profile_image
        FROM admins a
        LEFT JOIN admin_settings s
          ON s.admin_id = a.id
        WHERE a.id = ?
        LIMIT 1
        `,
        [adminId]
      );

    const updatedAdmin =
      updatedRows[0];

    updatedAdmin.profile_image =
      getProfileImageUrl(
        req,
        updatedAdmin.profile_image
      );

    console.log(
      "Profile update successful."
    );

    console.log(
      "Returned image URL:",
      updatedAdmin.profile_image
    );

    return res.status(200).json({
      success: true,
      message:
        "Administrator profile updated successfully.",
      admin: updatedAdmin,
    });
  } catch (error) {
    console.error(
      "Update admin settings error:",
      error
    );

    // If DB update failed after multer saved file,
    // remove newly uploaded file.
    if (
      uploadedFilePath &&
      fs.existsSync(uploadedFilePath)
    ) {
      try {
        fs.unlinkSync(
          uploadedFilePath
        );

        console.log(
          "Removed uploaded file after failed update."
        );
      } catch (deleteError) {
        console.warn(
          "Could not remove failed upload:",
          deleteError.message
        );
      }
    }

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        "Failed to update administrator settings.",
    });
  }
};

// ==========================================================
// CHANGE ADMIN PASSWORD
// ==========================================================

exports.changeAdminPassword = async (
  req,
  res
) => {
  try {
    const adminId = req.user?.id;

    if (!adminId) {
      return res.status(401).json({
        success: false,
        message:
          "Administrator authentication required.",
      });
    }

    const {
      current_password,
      new_password,
      confirm_password,
    } = req.body || {};

    if (!current_password) {
      return res.status(400).json({
        success: false,
        message:
          "Please enter your current password.",
      });
    }

    if (!new_password) {
      return res.status(400).json({
        success: false,
        message:
          "Please enter a new password.",
      });
    }

    if (
      new_password.length < 8
    ) {
      return res.status(400).json({
        success: false,
        message:
          "New password must contain at least 8 characters.",
      });
    }

    if (
      new_password !==
      confirm_password
    ) {
      return res.status(400).json({
        success: false,
        message:
          "New password and confirm password do not match.",
      });
    }

    if (
      current_password ===
      new_password
    ) {
      return res.status(400).json({
        success: false,
        message:
          "New password must be different from the current password.",
      });
    }

    const [rows] =
      await pool.query(
        `
        SELECT password_hash
        FROM admins
        WHERE id = ?
        LIMIT 1
        `,
        [adminId]
      );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          "Administrator account not found.",
      });
    }

    const isPasswordCorrect =
      await bcrypt.compare(
        current_password,
        rows[0].password_hash
      );

    if (!isPasswordCorrect) {
      return res.status(401).json({
        success: false,
        message:
          "Current password is incorrect.",
      });
    }

    const newPasswordHash =
      await bcrypt.hash(
        new_password,
        10
      );

    await pool.query(
      `
      UPDATE admins
      SET
        password_hash = ?,
        updated_at = CURRENT_TIMESTAMP
      WHERE id = ?
      `,
      [
        newPasswordHash,
        adminId,
      ]
    );

    return res.status(200).json({
      success: true,
      message:
        "Password changed successfully.",
    });
  } catch (error) {
    console.error(
      "Change admin password error:",
      error
    );

    return res.status(500).json({
      success: false,
      message:
        "Failed to change password.",
    });
  }
};