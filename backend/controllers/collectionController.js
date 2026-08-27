const pool = require('../config/db');

// ==========================================================
// CREATE COLLECTION
// ==========================================================

exports.createCollection = async (req, res) => {
  const {
    farmer_id,
    collector_id,
    collection_date,
    gross_weight,
    bag_count,
    other_deduction,
    rate,
  } = req.body;

  if (
    !farmer_id ||
    !collector_id ||
    !collection_date ||
    gross_weight === undefined ||
    bag_count === undefined ||
    rate === undefined
  ) {
    return res.status(400).json({
      success: false,
      message: 'All required collection fields must be provided',
    });
  }

  try {
    // ======================================================
    // FIND FARMER
    // ======================================================

    const [farmerRows] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        full_name,
        route_id,
        status
      FROM farmers
      WHERE farmer_id = ?
      LIMIT 1
      `,
      [farmer_id]
    );

    if (farmerRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Farmer not found',
      });
    }

    const farmer = farmerRows[0];

    if (farmer.status !== 'active') {
      return res.status(400).json({
        success: false,
        message: 'Farmer account is not active',
      });
    }

    // ======================================================
    // FIND COLLECTOR
    // ======================================================

    const [collectorRows] = await pool.query(
      `
      SELECT
        id,
        collector_id,
        full_name,
        route_id,
        status
      FROM collectors
      WHERE collector_id = ?
      LIMIT 1
      `,
      [collector_id]
    );

    if (collectorRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Collector not found',
      });
    }

    const collector = collectorRows[0];

    if (collector.status !== 'active') {
      return res.status(400).json({
        success: false,
        message: 'Collector account is not active',
      });
    }

    // ======================================================
    // CHECK FARMER + COLLECTOR SAME ROUTE
    // ======================================================

    if (
      !farmer.route_id ||
      !collector.route_id ||
      Number(farmer.route_id) !== Number(collector.route_id)
    ) {
      return res.status(403).json({
        success: false,
        message:
          'This farmer does not belong to the collector assigned route',
      });
    }

    // ======================================================
    // VALIDATE NUMBERS
    // ======================================================

    const grossWeight = Number(gross_weight);
    const bags = Number(bag_count);
    const otherDeduction = Number(other_deduction || 0);
    const collectionRate = Number(rate);

    if (
      grossWeight <= 0 ||
      bags < 0 ||
      otherDeduction < 0 ||
      collectionRate <= 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid collection values',
      });
    }

    // ======================================================
    // BACKEND CALCULATIONS
    // 1 KG BAG DEDUCTION PER BAG
    // ======================================================

    const bagDeduction = bags * 1.0;

    const totalDeduction =
      bagDeduction + otherDeduction;

    const netWeight =
      grossWeight - totalDeduction;

    if (netWeight <= 0) {
      return res.status(400).json({
        success: false,
        message:
          'Net weight must be greater than zero',
      });
    }

    const estimatedValue =
      netWeight * collectionRate;

    // ======================================================
    // INSERT COLLECTION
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
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending')
      `,
      [
        farmer.id,
        collector.id,
        farmer.route_id,
        collection_date,
        grossWeight,
        bags,
        bagDeduction,
        otherDeduction,
        totalDeduction,
        netWeight,
        collectionRate,
        estimatedValue,
      ]
    );

    // ======================================================
    // GENERATE COLLECTION ID
    // Example: COL-20260826-001
    // ======================================================

    const datePart =
      String(collection_date).replaceAll('-', '');

    const collectionId =
      `COL-${datePart}-${String(result.insertId).padStart(3, '0')}`;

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

    return res.status(201).json({
      success: true,
      message: 'Collection submitted successfully',

      collection: {
        id: result.insertId,
        collection_id: collectionId,

        farmer_id: farmer.farmer_id,
        farmer_name: farmer.full_name,

        collector_id: collector.collector_id,
        collector_name: collector.full_name,

        route_id: farmer.route_id,

        collection_date,

        gross_weight: grossWeight,
        bag_count: bags,

        bag_deduction: bagDeduction,
        other_deduction: otherDeduction,
        total_deduction: totalDeduction,

        net_weight: netWeight,

        rate: collectionRate,

        estimated_value: estimatedValue,

        status: 'pending',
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
// GET ALL COLLECTIONS - ADMIN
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

        f.farmer_id,
        f.full_name AS farmer_name,

        c.collector_id,
        c.full_name AS collector_name,

        r.route_name

      FROM collections col

      INNER JOIN farmers f
        ON col.farmer_id = f.id

      INNER JOIN collectors c
        ON col.collector_id = c.id

      LEFT JOIN routes r
        ON col.route_id = r.id

      ORDER BY col.id DESC
      `
    );

    return res.status(200).json({
      success: true,
      count: rows.length,
      collections: rows,
    });
  } catch (error) {
    console.error(
      'Get collections error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};