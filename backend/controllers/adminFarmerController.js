const pool = require('../config/db');

// ==========================================================
// GET ALL FARMERS
// ==========================================================

exports.getAllFarmers = async (req, res) => {
  try {
    const {
      status,
      search,
      district,
    } = req.query;

    let query = `
      SELECT
        f.id,
        f.farmer_id,
        f.full_name,
        f.nic_number,
        f.phone_number,
        f.district,
        f.status,
        f.route_id,
        f.approved_at,
        f.rejected_at,
        r.route_name,
        r.collection_center,
        0 AS monthly_weight,
        0 AS collections
      FROM farmers f
      LEFT JOIN routes r
        ON f.route_id = r.id
      WHERE 1 = 1
    `;

    const params = [];

    // ======================================================
    // FILTER BY STATUS
    // ======================================================

    if (
      status &&
      status !== 'all'
    ) {
      query += ' AND f.status = ?';
      params.push(status);
    }

    // ======================================================
    // FILTER BY DISTRICT
    // ======================================================

    if (
      district &&
      district !== 'all'
    ) {
      query += ' AND f.district = ?';
      params.push(district);
    }

    // ======================================================
    // SEARCH
    // ======================================================

    if (search) {
      query += `
        AND (
          f.farmer_id LIKE ?
          OR f.full_name LIKE ?
          OR f.nic_number LIKE ?
          OR f.phone_number LIKE ?
          OR r.route_name LIKE ?
        )
      `;

      const searchValue =
        `%${search}%`;

      params.push(
        searchValue,
        searchValue,
        searchValue,
        searchValue,
        searchValue
      );
    }

    query += ' ORDER BY f.id DESC';

    const [rows] =
      await pool.query(
        query,
        params
      );

    return res.status(200).json({
      success: true,
      count: rows.length,
      farmers: rows,
    });
  } catch (err) {
    console.error(
      'Get farmers error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// GET SINGLE FARMER
// ==========================================================

exports.getFarmerById = async (req, res) => {
  const { farmerId } = req.params;

  try {
    const [rows] =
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
          f.approved_at,
          f.rejected_at,
          r.route_name,
          r.collection_center,
          r.district AS route_district
        FROM farmers f
        LEFT JOIN routes r
          ON f.route_id = r.id
        WHERE f.farmer_id = ?
        LIMIT 1
        `,
        [farmerId]
      );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Farmer not found',
      });
    }

    return res.status(200).json({
      success: true,
      farmer: rows[0],
    });
  } catch (err) {
    console.error(
      'Get farmer details error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// APPROVE FARMER + ASSIGN ROUTE
// ==========================================================

exports.approveFarmer = async (req, res) => {
  const { farmerId } = req.params;

  const {
    route_id,
  } = req.body;

  // Route is required before approval
  if (!route_id) {
    return res.status(400).json({
      success: false,
      message:
        'Please select a route before approving the farmer',
    });
  }

  try {
    // ======================================================
    // CHECK FARMER EXISTS
    // ======================================================

    const [farmerRows] =
      await pool.query(
        `
        SELECT
          id,
          farmer_id,
          full_name,
          status
        FROM farmers
        WHERE farmer_id = ?
        LIMIT 1
        `,
        [farmerId]
      );

    if (farmerRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Farmer not found',
      });
    }

    const farmer =
      farmerRows[0];

    if (farmer.status === 'active') {
      return res.status(400).json({
        success: false,
        message:
          'Farmer has already been approved',
      });
    }

    // ======================================================
    // CHECK ROUTE EXISTS
    // ======================================================

    const [routeRows] =
      await pool.query(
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
        message:
          'Selected route does not exist',
      });
    }

    const route =
      routeRows[0];

    // ======================================================
    // OPTIONAL:
    // CHECK WHETHER ROUTE HAS AN ASSIGNED COLLECTOR
    // ======================================================

    const [collectorRows] =
      await pool.query(
        `
        SELECT
          collector_id,
          full_name
        FROM collectors
        WHERE route_id = ?
          AND status = 'active'
        LIMIT 1
        `,
        [route_id]
      );

    if (collectorRows.length === 0) {
      return res.status(400).json({
        success: false,
        message:
          'This route does not have an active collector assigned yet',
      });
    }

    const collector =
      collectorRows[0];

    // ======================================================
    // APPROVE FARMER + SAVE ROUTE
    // ======================================================

    await pool.query(
      `
      UPDATE farmers
      SET
        status = 'active',
        route_id = ?,
        approved_at = NOW(),
        rejected_at = NULL
      WHERE farmer_id = ?
      `,
      [
        route_id,
        farmerId,
      ]
    );

    return res.status(200).json({
      success: true,

      message:
        'Farmer approved and route assigned successfully',

      farmer: {
        farmer_id:
          farmer.farmer_id,

        full_name:
          farmer.full_name,

        status:
          'active',
      },

      route: {
        id:
          route.id,

        route_name:
          route.route_name,

        collection_center:
          route.collection_center,

        district:
          route.district,
      },

      collector: {
        collector_id:
          collector.collector_id,

        full_name:
          collector.full_name,
      },
    });
  } catch (err) {
    console.error(
      'Approve farmer error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// REJECT FARMER
// ==========================================================

exports.rejectFarmer = async (req, res) => {
  const { farmerId } = req.params;

  try {
    const [rows] =
      await pool.query(
        `
        SELECT
          id,
          status
        FROM farmers
        WHERE farmer_id = ?
        LIMIT 1
        `,
        [farmerId]
      );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          'Farmer not found',
      });
    }

    const farmer = rows[0];

    if (farmer.status === 'active') {
      return res.status(400).json({
        success: false,
        message:
          'An active farmer cannot be rejected.',
      });
    }

    await pool.query(
      `
      UPDATE farmers
      SET
        status = 'rejected',
        route_id = NULL,
        rejected_at = NOW(),
        approved_at = NULL
      WHERE farmer_id = ?
      `,
      [farmerId]
    );

    return res.status(200).json({
      success: true,
      message:
        'Farmer registration rejected successfully',
    });
  } catch (err) {
    console.error(
      'Reject farmer error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// FARMER COUNTS / SUMMARY
// ==========================================================

exports.getFarmerSummary = async (req, res) => {
  try {
    const [rows] =
      await pool.query(`
        SELECT
          COUNT(*) AS total,
          SUM(status = 'pending') AS pending,
          SUM(status = 'active') AS active,
          SUM(status = 'rejected') AS rejected
        FROM farmers
      `);

    const summary =
      rows[0];

    return res.status(200).json({
      success: true,

      summary: {
        total:
          Number(
            summary.total
          ) || 0,

        pending:
          Number(
            summary.pending
          ) || 0,

        active:
          Number(
            summary.active
          ) || 0,

        rejected:
          Number(
            summary.rejected
          ) || 0,
      },
    });
  } catch (err) {
    console.error(
      'Farmer summary error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};