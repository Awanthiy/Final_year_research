const pool = require("../config/db");
const bcrypt = require("bcrypt");

/* =========================================================
   CREATE COLLECTOR
========================================================= */

exports.createCollector = async (req, res) => {
  const {
    full_name,
    nic_number,
    phone_number,
    password,
  } = req.body;

  if (
    !full_name ||
    !nic_number ||
    !phone_number ||
    !password
  ) {
    return res.status(400).json({
      success: false,
      message: "All required fields must be filled",
    });
  }

  try {
    // Check duplicate NIC
    const [existingNic] = await pool.query(
      `
      SELECT id
      FROM collectors
      WHERE nic_number = ?
      LIMIT 1
      `,
      [nic_number]
    );

    if (existingNic.length > 0) {
      return res.status(409).json({
        success: false,
        message: "NIC number already registered",
      });
    }

    // Check duplicate phone
    const [existingPhone] = await pool.query(
      `
      SELECT id
      FROM collectors
      WHERE phone_number = ?
      LIMIT 1
      `,
      [phone_number]
    );

    if (existingPhone.length > 0) {
      return res.status(409).json({
        success: false,
        message: "Phone number already registered",
      });
    }

    // Hash temporary password
    const password_hash = await bcrypt.hash(
      password,
      10
    );

    // Create collector first
    const [result] = await pool.query(
      `
      INSERT INTO collectors
      (
        full_name,
        nic_number,
        phone_number,
        password_hash,
        status
      )
      VALUES (?, ?, ?, ?, 'active')
      `,
      [
        full_name,
        nic_number,
        phone_number,
        password_hash,
      ]
    );

    // Generate COL00001 type ID
    const collectorId =
      `COL${String(result.insertId).padStart(5, "0")}`;

    await pool.query(
      `
      UPDATE collectors
      SET collector_id = ?
      WHERE id = ?
      `,
      [
        collectorId,
        result.insertId,
      ]
    );

    return res.status(201).json({
      success: true,
      message: "Collector created successfully",

      collector: {
        id: result.insertId,
        collector_id: collectorId,
        full_name,
        nic_number,
        phone_number,
        status: "active",
        route_id: null,
      },
    });
  } catch (error) {
    console.error(
      "Create collector error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};

/* =========================================================
   GET ALL COLLECTORS
========================================================= */

exports.getAllCollectors = async (req, res) => {
  try {
    const [collectors] = await pool.query(`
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
      ORDER BY c.id DESC
    `);

    return res.status(200).json({
      success: true,
      collectors,
    });
  } catch (error) {
    console.error(
      "Get collectors error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};

/* =========================================================
   GET SINGLE COLLECTOR
========================================================= */

exports.getCollectorById = async (req, res) => {
  const { collectorId } = req.params;

  try {
    const [rows] = await pool.query(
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

    return res.status(200).json({
      success: true,
      collector: rows[0],
    });
  } catch (error) {
    console.error(
      "Get collector error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};

/* =========================================================
   GET ALL ROUTES
========================================================= */

exports.getRoutes = async (req, res) => {
  try {
    const [routes] = await pool.query(`
      SELECT
        id,
        route_name,
        collection_center,
        district
      FROM routes
      ORDER BY route_name ASC
    `);

    return res.status(200).json({
      success: true,
      routes,
    });
  } catch (error) {
    console.error(
      "Get routes error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};

/* =========================================================
   ASSIGN / CHANGE COLLECTOR ROUTE
========================================================= */

exports.assignRoute = async (req, res) => {
  const { collectorId } = req.params;
  const { route_id } = req.body;

  if (!route_id) {
    return res.status(400).json({
      success: false,
      message: "Route is required",
    });
  }

  try {
    // Check route exists
    const [routes] = await pool.query(
      `
      SELECT
        id,
        route_name,
        collection_center
      FROM routes
      WHERE id = ?
      LIMIT 1
      `,
      [route_id]
    );

    if (routes.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Route not found",
      });
    }

    // One route = one collector
    const [assignedCollectors] =
      await pool.query(
        `
        SELECT collector_id
        FROM collectors
        WHERE route_id = ?
          AND collector_id != ?
        LIMIT 1
        `,
        [
          route_id,
          collectorId,
        ]
      );

    if (assignedCollectors.length > 0) {
      return res.status(409).json({
        success: false,
        message:
          "This route is already assigned to another collector",
      });
    }

    const [result] = await pool.query(
      `
      UPDATE collectors
      SET route_id = ?
      WHERE collector_id = ?
      `,
      [
        route_id,
        collectorId,
      ]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: "Collector not found",
      });
    }

    return res.status(200).json({
      success: true,
      message: "Route assigned successfully",
      route: routes[0],
    });
  } catch (error) {
    console.error(
      "Assign route error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};

/* =========================================================
   GET FARMERS BELONGING TO COLLECTOR ROUTE
========================================================= */

exports.getCollectorFarmers = async (req, res) => {
  const { collectorId } = req.params;

  try {
    // Find collector route
    const [collectors] = await pool.query(
      `
      SELECT route_id
      FROM collectors
      WHERE collector_id = ?
      LIMIT 1
      `,
      [collectorId]
    );

    if (collectors.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Collector not found",
      });
    }

    const routeId =
      collectors[0].route_id;

    // No route assigned yet
    if (!routeId) {
      return res.status(200).json({
        success: true,
        farmers: [],
      });
    }

    // Get active farmers in same route
    const [farmers] = await pool.query(
      `
      SELECT
        farmer_id,
        full_name,
        nic_number,
        phone_number,
        district,
        status
      FROM farmers
      WHERE route_id = ?
        AND status = 'active'
      ORDER BY full_name ASC
      `,
      [routeId]
    );

    return res.status(200).json({
      success: true,
      farmers,
    });
  } catch (error) {
    console.error(
      "Get collector farmers error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};