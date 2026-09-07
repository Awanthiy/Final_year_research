const express = require("express");
const multer = require("multer");
const path = require("path");
const fs = require("fs");

const {
  getAdminSettings,
  updateAdminSettings,
  changeAdminPassword,
} = require("../controllers/adminSettingsController");

const authenticateUser = require("../middleware/authMiddleware");

const router = express.Router();

// ==========================================================
// UPLOAD DIRECTORY
// ==========================================================

const uploadDirectory = path.join(
  __dirname,
  "../uploads/admin-profiles"
);

// IMPORTANT:
// Make sure the folder exists BEFORE multer tries to save.
if (!fs.existsSync(uploadDirectory)) {
  fs.mkdirSync(uploadDirectory, {
    recursive: true,
  });
}

console.log(
  "Admin profile upload directory:",
  uploadDirectory
);

// ==========================================================
// MULTER STORAGE
// ==========================================================

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDirectory);
  },

  filename: (req, file, cb) => {
    try {
      const extension = path
        .extname(file.originalname)
        .toLowerCase();

      const adminId =
        req.user?.id || "admin";

      const filename =
        `admin_${adminId}_${Date.now()}${extension}`;

      cb(null, filename);
    } catch (error) {
      cb(error);
    }
  },
});

// ==========================================================
// FILE FILTER
// ==========================================================

const fileFilter = (req, file, cb) => {
  const allowedTypes = [
    "image/jpeg",
    "image/jpg",
    "image/png",
    "image/webp",
  ];

  if (allowedTypes.includes(file.mimetype)) {
    cb(null, true);
  } else {
    cb(
      new Error(
        "Only JPG, JPEG, PNG and WEBP images are allowed."
      ),
      false
    );
  }
};

// ==========================================================
// MULTER
// ==========================================================

const upload = multer({
  storage,
  fileFilter,

  limits: {
    fileSize: 5 * 1024 * 1024,
  },
});

// ==========================================================
// GET SETTINGS
// ==========================================================

router.get(
  "/",
  authenticateUser,
  getAdminSettings
);

// ==========================================================
// UPDATE SETTINGS + PROFILE IMAGE
// ==========================================================

router.put(
  "/",
  authenticateUser,
  upload.single("profile_image"),
  updateAdminSettings
);

// ==========================================================
// CHANGE PASSWORD
// ==========================================================

router.put(
  "/password",
  authenticateUser,
  changeAdminPassword
);

// ==========================================================
// MULTER ERROR HANDLER
// ==========================================================

router.use(
  (error, req, res, next) => {
    console.error(
      "Admin settings upload error:",
      error
    );

    if (
      error instanceof multer.MulterError
    ) {
      if (
        error.code === "LIMIT_FILE_SIZE"
      ) {
        return res.status(400).json({
          success: false,
          message:
            "Profile image must be smaller than 5MB.",
        });
      }

      if (
        error.code === "LIMIT_UNEXPECTED_FILE"
      ) {
        return res.status(400).json({
          success: false,
          message:
            "Invalid profile image field. Expected: profile_image",
        });
      }

      return res.status(400).json({
        success: false,
        message: error.message,
      });
    }

    return res.status(400).json({
      success: false,
      message:
        error.message ||
        "Profile image upload failed.",
    });
  }
);

module.exports = router;