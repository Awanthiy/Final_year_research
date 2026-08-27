const pool = require('../config/db');

// ==========================================================
// CONSTANTS
// ==========================================================

const RATE_PER_KG = 116.00;
const BAG_DEDUCTION_PER_BAG = 1.0;

// ==========================================================
// FIND FARMER FOR LOGGED-IN COLLECTOR
//
// GET /api/collections/farmers/:farmerId
//
// Collector can only find ACTIVE farmers
// assigned to the SAME route.
// ==========================================================

exports.findFarmerForCollector = async (req, res) => {
  const { farmerId } = req.params;

  const collectorDbId = req.user.id;

  if (!farmerId || !farmerId.trim()) {
    return res.status(400).json({
      success: false,
      message: 'Farmer ID is required',
    });
  }

  try {
    // ======================================================
    // GET LOGGED-IN COLLECTOR
    // ======================================================

    const [collectorRows] = await pool.query(
      `
      SELECT
        id,
        collector_id,
        full_name,
        status,
        route_id
      FROM collectors
      WHERE id = ?
      LIMIT 1
      `,
      [collectorDbId]
    );

    if (collectorRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Collector not found',
      });
    }

    const collector = collectorRows[0];

    // ======================================================
    // CHECK COLLECTOR STATUS
    // ======================================================

    if (collector.status !== 'active') {
      return res.status(403).json({
        success: false,
        message: 'Collector account is not active',
      });
    }

    // ======================================================
    // CHECK COLLECTOR ROUTE
    // ======================================================

    if (!collector.route_id) {
      return res.status(403).json({
        success: false,
        message:
          'No collection route has been assigned to your account',
      });
    }

    // ======================================================
    // FIND FARMER
    //
    // Farmer must:
    // - exist
    // - be active
    // - belong to same route
    // ======================================================

    const [farmerRows] = await pool.query(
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
        r.collection_center

      FROM farmers f

      LEFT JOIN routes r
        ON f.route_id = r.id

      WHERE UPPER(f.farmer_id) = UPPER(?)
        AND f.status = 'active'
        AND f.route_id = ?

      LIMIT 1
      `,
      [
        farmerId.trim(),
        collector.route_id,
      ]
    );

    if (farmerRows.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          'Farmer not found in your assigned route',
      });
    }

    const farmer = farmerRows[0];

    return res.status(200).json({
      success: true,

      farmer: {
        id: farmer.id,
        farmer_id: farmer.farmer_id,
        full_name: farmer.full_name,
        nic_number: farmer.nic_number,
        phone_number: farmer.phone_number,
        district: farmer.district,
        status: farmer.status,
        route_id: farmer.route_id,
        route_name: farmer.route_name,
        collection_center:
          farmer.collection_center,
      },
    });
  } catch (error) {
    console.error(
      'Find farmer for collector error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// CREATE COLLECTION
//
// POST /api/collections
//
// Collector is identified using JWT.
// Backend calculates:
// - bag deduction
// - total deduction
// - net weight
// - estimated value
// ==========================================================

exports.createCollection = async (req, res) => {
  const collectorDbId = req.user.id;

  const {
    farmer_id,
    collection_date,
    gross_weight,
    bag_count,
    other_deduction,
  } = req.body;

  // ========================================================
  // FARMER ID VALIDATION
  // ========================================================

  if (!farmer_id || !farmer_id.trim()) {
    return res.status(400).json({
      success: false,
      message: 'Farmer ID is required',
    });
  }

  // ========================================================
  // NUMBER VALIDATION
  // ========================================================

  const grossWeight =
    Number(gross_weight);

  const bagCount =
    Number(bag_count);

  const otherDeduction =
    other_deduction === undefined ||
    other_deduction === null ||
    other_deduction === ''
      ? 0
      : Number(other_deduction);

  if (
    !Number.isFinite(grossWeight) ||
    grossWeight <= 0
  ) {
    return res.status(400).json({
      success: false,
      message:
        'A valid gross weight is required',
    });
  }

  if (
    !Number.isInteger(bagCount) ||
    bagCount < 1
  ) {
    return res.status(400).json({
      success: false,
      message:
        'Bag count must be at least 1',
    });
  }

  if (
    !Number.isFinite(otherDeduction) ||
    otherDeduction < 0
  ) {
    return res.status(400).json({
      success: false,
      message:
        'Other deduction must be 0 or greater',
    });
  }

  // ========================================================
  // DATE
  // ========================================================

  const collectionDate =
    collection_date ||
    new Date().toISOString().slice(0, 10);

  try {
    // ======================================================
    // GET LOGGED-IN COLLECTOR
    // ======================================================

    const [collectorRows] = await pool.query(
      `
      SELECT
        id,
        collector_id,
        full_name,
        status,
        route_id
      FROM collectors
      WHERE id = ?
      LIMIT 1
      `,
      [collectorDbId]
    );

    if (collectorRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Collector not found',
      });
    }

    const collector =
      collectorRows[0];

    if (collector.status !== 'active') {
      return res.status(403).json({
        success: false,
        message:
          'Collector account is not active',
      });
    }

    if (!collector.route_id) {
      return res.status(403).json({
        success: false,
        message:
          'No collection route has been assigned to your account',
      });
    }

    // ======================================================
    // FIND FARMER AGAIN
    //
    // Even if farmer was searched before,
    // backend validates route again before saving.
    // ======================================================

    const [farmerRows] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        full_name,
        status,
        route_id
      FROM farmers
      WHERE UPPER(farmer_id) = UPPER(?)
        AND status = 'active'
        AND route_id = ?
      LIMIT 1
      `,
      [
        farmer_id.trim(),
        collector.route_id,
      ]
    );

    if (farmerRows.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          'Farmer not found in your assigned route',
      });
    }

    const farmer =
      farmerRows[0];

    // ======================================================
    // CALCULATIONS
    // ======================================================

    const bagDeduction =
      bagCount *
      BAG_DEDUCTION_PER_BAG;

    const totalDeduction =
      bagDeduction +
      otherDeduction;

    const netWeight =
      grossWeight -
      totalDeduction;

    if (netWeight <= 0) {
      return res.status(400).json({
        success: false,
        message:
          'Net weight must be greater than 0 kg',
      });
    }

    const estimatedValue =
      netWeight *
      RATE_PER_KG;

    // ======================================================
    // INSERT COLLECTION
    //
    // IMPORTANT:
    // Matches your existing DB schema exactly.
    // ======================================================

    const [result] = await pool.query(
      `
      INSERT INTO collections
      (
        farmer_id,
        collector_id,
        route_id,
        collection_date,
        gross_weight,
        bag_count,
        bag_deduction,
        other_deduction,
        total_deduction,
        net_weight,
        rate,
        estimated_value,
        status
      )
      VALUES
      (
        ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
      )
      `,
      [
        farmer.id,
        collector.id,
        collector.route_id,
        collectionDate,
        grossWeight,
        bagCount,
        bagDeduction,
        otherDeduction,
        totalDeduction,
        netWeight,
        RATE_PER_KG,
        estimatedValue,
        'pending',
      ]
    );

    // ======================================================
    // GENERATE COLLECTION ID
    //
    // Example:
    // COL00001
    // COL00002
    // ======================================================

    const collectionId =
      `COL${String(
        result.insertId
      ).padStart(5, '0')}`;

    await pool.query(
      `
      UPDATE collections
      SET collection_id = ?
      WHERE id = ?
      `,
      [
        collectionId,
        result.insertId,
      ]
    );

    // ======================================================
    // SUCCESS RESPONSE
    // ======================================================

    return res.status(201).json({
      success: true,

      message:
        'Collection saved successfully',

      collection: {
        id:
          result.insertId,

        collection_id:
          collectionId,

        farmer_id:
          farmer.farmer_id,

        farmer_name:
          farmer.full_name,

        collector_id:
          collector.collector_id,

        collector_name:
          collector.full_name,

        route_id:
          collector.route_id,

        collection_date:
          collectionDate,

        gross_weight:
          grossWeight,

        bag_count:
          bagCount,

        bag_deduction:
          bagDeduction,

        other_deduction:
          otherDeduction,

        total_deduction:
          totalDeduction,

        net_weight:
          netWeight,

        rate:
          RATE_PER_KG,

        estimated_value:
          estimatedValue,

        status:
          'pending',
      },
    });
  } catch (error) {
    console.error(
      'Create collection error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// GET LOGGED-IN COLLECTOR'S COLLECTIONS
//
// GET /api/collections/my
// ==========================================================

exports.getMyCollections = async (req, res) => {
  const collectorDbId =
    req.user.id;

  try {
    const [rows] = await pool.query(
      `
      SELECT
        col.id,
        col.collection_id,
        col.collection_date,

        col.gross_weight,
        col.bag_count,
        col.bag_deduction,
        col.other_deduction,
        col.total_deduction,
        col.net_weight,
        col.rate,
        col.estimated_value,
        col.status,
        col.created_at,
        col.updated_at,

        f.farmer_id,
        f.full_name AS farmer_name,

        r.route_name,
        r.collection_center

      FROM collections col

      INNER JOIN farmers f
        ON col.farmer_id = f.id

      LEFT JOIN routes r
        ON col.route_id = r.id

      WHERE col.collector_id = ?

      ORDER BY
        col.collection_date DESC,
        col.id DESC
      `,
      [collectorDbId]
    );

    return res.status(200).json({
      success: true,

      count:
        rows.length,

      collections:
        rows,
    });
  } catch (error) {
    console.error(
      'Get collector collections error:',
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
// GET ALL COLLECTIONS - ADMIN
//
// GET /api/collections/admin/all
// ==========================================================

exports.getAllCollections = async (req, res) => {
  try {
    const [rows] = await pool.query(
      `
      SELECT
        col.id,
        col.collection_id,
        col.collection_date,

        col.gross_weight,
        col.bag_count,
        col.bag_deduction,
        col.other_deduction,
        col.total_deduction,
        col.net_weight,
        col.rate,
        col.estimated_value,
        col.status,
        col.created_at,
        col.updated_at,

        f.farmer_id,
        f.full_name AS farmer_name,

        c.collector_id,
        c.full_name AS collector_name,

        r.route_name,
        r.collection_center

      FROM collections col

      INNER JOIN farmers f
        ON col.farmer_id = f.id

      INNER JOIN collectors c
        ON col.collector_id = c.id

      LEFT JOIN routes r
        ON col.route_id = r.id

      ORDER BY
        col.collection_date DESC,
        col.id DESC
      `
    );

    return res.status(200).json({
      success: true,

      count:
        rows.length,

      collections:
        rows,
    });
  } catch (error) {
    console.error(
      'Get all collections error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Server error',
    });
  }
};