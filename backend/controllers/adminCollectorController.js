const db = require("../config/db");
const bcrypt = require("bcryptjs");

// ============================================================
// TEXT.LK SMS HELPER
// ============================================================
const sendTextLkSms = async (phoneNumber, message) => {
  try {
    const token = process.env.TEXTLK_API_TOKEN;
    const senderId = process.env.TEXTLK_SENDER_ID || "TextLKDemo";

    if (!token) {
      console.log("TEXTLK_API_TOKEN not configured. SMS skipped.");
      return { success: false, message: "SMS token not configured" };
    }

    let phone = String(phoneNumber).replace(/\D/g, "");

    if (phone.startsWith("0")) {
      phone = "94" + phone.substring(1);
    } else if (phone.startsWith("7")) {
      phone = "94" + phone;
    }

    const response = await fetch("https://app.text.lk/api/v3/sms/send", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${token}`,
        "Content-Type": "application/json",
        Accept: "application/json",
      },
      body: JSON.stringify({
        recipient: phone,
        sender_id: senderId,
        message,
      }),
    });

    const data = await response.json();

    if (!response.ok) {
      console.error("Text.lk SMS error:", data);
      return { success: false, data };
    }

    return { success: true, data };
  } catch (error) {
    console.error("SMS sending failed:", error.message);
    return { success: false, message: error.message };
  }
};

// ============================================================
// CREATE COLLECTOR
// ============================================================
exports.createCollector = async (req, res) => {
  try {
    const {
      full_name,
      nic_number,
      phone_number,
      password,
    } = req.body;

    if (!full_name || !nic_number || !phone_number || !password) {
      return res.status(400).json({
        success: false,
        message:
          "Full name, NIC number, phone number and password are required",
      });
    }

    // Check duplicate NIC
    const [nicRows] = await db.query(
      `SELECT id FROM collectors WHERE nic_number = ? LIMIT 1`,
      [nic_number]
    );

    if (nicRows.length > 0) {
      return res.status(409).json({
        success: false,
        message: "NIC number already exists",
      });
    }

    // Check duplicate phone
    const [phoneRows] = await db.query(
      `SELECT id FROM collectors WHERE phone_number = ? LIMIT 1`,
      [phone_number]
    );

    if (phoneRows.length > 0) {
      return res.status(409).json({
        success: false,
        message: "Phone number already exists",
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const [result] = await db.query(
      `
      INSERT INTO collectors
      (
        full_name,
        nic_number,
        phone_number,
        password,
        status
      )
      VALUES (?, ?, ?, ?, 'active')
      `,
      [
        full_name,
        nic_number,
        phone_number,
        hashedPassword,
      ]
    );

    const insertId = result.insertId;

    // Public collector ID
    const collectorId = `COL${String(insertId).padStart(5, "0")}`;

    await db.query(
      `
      UPDATE collectors
      SET collector_id = ?
      WHERE id = ?
      `,
      [collectorId, insertId]
    );

    // Send login credentials by SMS
    const smsMessage =
      `Tea Collection System\n` +
      `Collector ID: ${collectorId}\n` +
      `Password: ${password}\n` +
      `Please keep these credentials safe.`;

    await sendTextLkSms(phone_number, smsMessage);

    return res.status(201).json({
      success: true,
      message: "Collector created successfully",
      collector: {
        id: insertId,
        collector_id: collectorId,
        full_name,
        nic_number,
        phone_number,
        status: "active",
        route_id: null,
      },
    });
  } catch (error) {
    console.error("Create collector error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to create collector",
      error: error.message,
    });
  }
};

// ============================================================
// GET ALL COLLECTORS
// ============================================================
exports.getAllCollectors = async (req, res) => {
  try {
    const [rows] = await db.query(`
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
        r.district,

        /* Total verified collections */
        (
          SELECT COUNT(*)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
        ) AS total_collections,

        /* Total verified KG */
        (
          SELECT COALESCE(SUM(col.net_weight), 0)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
        ) AS total_kg,

        /* Total verified value */
        (
          SELECT COALESCE(SUM(col.estimated_value), 0)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
        ) AS total_value,

        /* Current month verified collections */
        (
          SELECT COUNT(*)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
            AND YEAR(col.collection_date) = YEAR(CURDATE())
            AND MONTH(col.collection_date) = MONTH(CURDATE())
        ) AS current_month_collections,

        /* Current month verified KG */
        (
          SELECT COALESCE(SUM(col.net_weight), 0)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
            AND YEAR(col.collection_date) = YEAR(CURDATE())
            AND MONTH(col.collection_date) = MONTH(CURDATE())
        ) AS current_month_kg,

        /* Current month verified value */
        (
          SELECT COALESCE(SUM(col.estimated_value), 0)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
            AND YEAR(col.collection_date) = YEAR(CURDATE())
            AND MONTH(col.collection_date) = MONTH(CURDATE())
        ) AS current_month_value

      FROM collectors c

      LEFT JOIN routes r
        ON c.route_id = r.id

      ORDER BY c.id DESC
    `);

    return res.json({
      success: true,
      collectors: rows,
    });
  } catch (error) {
    console.error("Get all collectors error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to fetch collectors",
      error: error.message,
    });
  }
};

// ============================================================
// GET SINGLE COLLECTOR
// ============================================================
exports.getCollectorById = async (req, res) => {
  try {
    const { collectorId } = req.params;

    const [rows] = await db.query(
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
        r.district,

        /* ====================================================
           TOTAL VERIFIED COLLECTIONS
           collections.collector_id -> collectors.id
           ==================================================== */
        (
          SELECT COUNT(*)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
        ) AS total_collections,

        /* ====================================================
           TOTAL VERIFIED KG
           ==================================================== */
        (
          SELECT COALESCE(SUM(col.net_weight), 0)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
        ) AS total_kg,

        /* ====================================================
           TOTAL VERIFIED VALUE
           ==================================================== */
        (
          SELECT COALESCE(SUM(col.estimated_value), 0)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
        ) AS total_value,

        /* ====================================================
           THIS MONTH - COLLECTION COUNT
           ==================================================== */
        (
          SELECT COUNT(*)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
            AND YEAR(col.collection_date) = YEAR(CURDATE())
            AND MONTH(col.collection_date) = MONTH(CURDATE())
        ) AS current_month_collections,

        /* ====================================================
           THIS MONTH - KG
           ==================================================== */
        (
          SELECT COALESCE(SUM(col.net_weight), 0)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
            AND YEAR(col.collection_date) = YEAR(CURDATE())
            AND MONTH(col.collection_date) = MONTH(CURDATE())
        ) AS current_month_kg,

        /* ====================================================
           THIS MONTH - VALUE
           ==================================================== */
        (
          SELECT COALESCE(SUM(col.estimated_value), 0)
          FROM collections col
          WHERE col.collector_id = c.id
            AND col.status = 'verified'
            AND YEAR(col.collection_date) = YEAR(CURDATE())
            AND MONTH(col.collection_date) = MONTH(CURDATE())
        ) AS current_month_value

      FROM collectors c

      LEFT JOIN routes r
        ON c.route_id = r.id

      WHERE c.collector_id = ?

      LIMIT 1
      `,
      [collectorId]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Collector not found",
      });
    }

    return res.json({
      success: true,
      collector: rows[0],
    });
  } catch (error) {
    console.error("Get collector by ID error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to fetch collector details",
      error: error.message,
    });
  }
};

// ============================================================
// GET ROUTES
// ============================================================
exports.getRoutes = async (req, res) => {
  try {
    const [rows] = await db.query(`
      SELECT
        id,
        route_name,
        collection_center,
        district
      FROM routes
      ORDER BY route_name ASC
    `);

    return res.json({
      success: true,
      routes: rows,
    });
  } catch (error) {
    console.error("Get routes error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to fetch routes",
      error: error.message,
    });
  }
};

// ============================================================
// ASSIGN / CHANGE COLLECTOR ROUTE
// ============================================================
exports.assignRoute = async (req, res) => {
  try {
    const { collectorId } = req.params;
    const { route_id } = req.body;

    if (!route_id) {
      return res.status(400).json({
        success: false,
        message: "Route ID is required",
      });
    }

    // Check route exists
    const [routeRows] = await db.query(
      `
      SELECT
        id,
        route_name,
        collection_center,
        district
      FROM routes
      WHERE id = ?
      LIMIT 1
      `,
      [route_id]
    );

    if (routeRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Route not found",
      });
    }

    // Check whether route is already assigned
    const [existingRows] = await db.query(
      `
      SELECT collector_id
      FROM collectors
      WHERE route_id = ?
        AND collector_id != ?
      LIMIT 1
      `,
      [route_id, collectorId]
    );

    if (existingRows.length > 0) {
      return res.status(409).json({
        success: false,
        message: "This route is already assigned to another collector",
      });
    }

    // Update route
    const [result] = await db.query(
      `
      UPDATE collectors
      SET route_id = ?
      WHERE collector_id = ?
      `,
      [route_id, collectorId]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: "Collector not found",
      });
    }

    return res.json({
      success: true,
      message: "Route assigned successfully",
      route: routeRows[0],
    });
  } catch (error) {
    console.error("Assign route error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to assign route",
      error: error.message,
    });
  }
};

// ============================================================
// GET FARMERS ASSIGNED TO COLLECTOR
// ============================================================
exports.getCollectorFarmers = async (req, res) => {
  try {
    const { collectorId } = req.params;

    // --------------------------------------------------------
    // Get collector's route
    // --------------------------------------------------------
    const [collectorRows] = await db.query(
      `
      SELECT
        id,
        route_id
      FROM collectors
      WHERE collector_id = ?
      LIMIT 1
      `,
      [collectorId]
    );

    if (collectorRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Collector not found",
      });
    }

    const routeId = collectorRows[0].route_id;

    // Collector has no assigned route
    if (!routeId) {
      return res.json({
        success: true,
        farmers: [],
      });
    }

    // --------------------------------------------------------
    // Get active farmers + verified collection statistics
    //
    // IMPORTANT:
    // collections.farmer_id references farmers.id
    // --------------------------------------------------------
    const [farmers] = await db.query(
      `
      SELECT
        f.farmer_id,
        f.full_name,
        f.nic_number,
        f.phone_number,
        f.district,
        f.status,

        /* Total verified collections */
        (
          SELECT COUNT(*)
          FROM collections col
          WHERE col.farmer_id = f.id
            AND col.status = 'verified'
        ) AS total_collections,

        /* Total verified KG */
        (
          SELECT COALESCE(SUM(col.net_weight), 0)
          FROM collections col
          WHERE col.farmer_id = f.id
            AND col.status = 'verified'
        ) AS total_kg,

        /* Total verified value */
        (
          SELECT COALESCE(SUM(col.estimated_value), 0)
          FROM collections col
          WHERE col.farmer_id = f.id
            AND col.status = 'verified'
        ) AS total_value

      FROM farmers f

      WHERE f.route_id = ?
        AND f.status = 'active'

      ORDER BY f.full_name ASC
      `,
      [routeId]
    );

    return res.json({
      success: true,
      farmers,
    });
  } catch (error) {
    console.error("Get collector farmers error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to fetch assigned farmers",
      error: error.message,
    });
  }
};