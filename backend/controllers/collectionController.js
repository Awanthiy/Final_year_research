const pool = require('../config/db');

// ==========================================================
// ADMIN CHECK
// ==========================================================

const checkAdmin = (req, res) => {
  if (!req.user) {
    res.status(401).json({
      success: false,
      message: 'Authentication required',
    });

    return false;
  }

  if (req.user.role !== 'admin') {
    res.status(403).json({
      success: false,
      message: 'Admin access required',
    });

    return false;
  }

  return true;
};

// ==========================================================
// FIND FARMER FOR COLLECTOR
// ==========================================================

exports.findFarmerForCollector = async (
  req,
  res
) => {
  const { farmerId } = req.params;

  if (!farmerId) {
    return res.status(400).json({
      success: false,
      message: 'Farmer ID is required',
    });
  }

  try {
    const [rows] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        full_name,
        nic_number,
        phone_number,
        district,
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
        message: 'Farmer not found',
      });
    }

    const farmer = rows[0];

    if (farmer.status !== 'active') {
      return res.status(403).json({
        success: false,
        message:
          'This farmer account is not active',
      });
    }

    return res.status(200).json({
      success: true,
      farmer,
    });
  } catch (error) {
    console.error(
      'Find farmer error:',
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
// ==========================================================

exports.createCollection = async (
  req,
  res
) => {
  const {
    farmer_id,
    route_id,
    collection_date,
    gross_weight,
    bag_count,
    bag_deduction,
    other_deduction,
    rate,
  } = req.body;

  if (
    !farmer_id ||
    !collection_date ||
    gross_weight === undefined ||
    bag_count === undefined
  ) {
    return res.status(400).json({
      success: false,
      message:
        'Farmer, collection date, gross weight and bag count are required',
    });
  }

  try {
    // ======================================================
    // GET COLLECTOR
    // ======================================================

    if (req.user.role !== 'collector') {
      return res.status(403).json({
        success: false,
        message:
          'Only collectors can create collections',
      });
    }

    const collectorId = req.user.id;

    // ======================================================
    // CHECK FARMER
    // ======================================================

    const [farmerRows] = await pool.query(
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
        message:
          'Farmer account is not active',
      });
    }

    // ======================================================
    // NUMERIC VALUES
    // ======================================================

    const grossWeight =
      Number(gross_weight);

    const bagCount =
      Number(bag_count);

    const bagDeduction =
      Number(bag_deduction || 0);

    const otherDeduction =
      Number(other_deduction || 0);

    const rateValue =
      Number(rate || 0);

    if (
      isNaN(grossWeight) ||
      grossWeight <= 0
    ) {
      return res.status(400).json({
        success: false,
        message:
          'Gross weight must be greater than zero',
      });
    }

    if (
      isNaN(bagCount) ||
      bagCount < 0
    ) {
      return res.status(400).json({
        success: false,
        message:
          'Invalid bag count',
      });
    }

    // ======================================================
    // CALCULATE DEDUCTIONS
    // ======================================================

    const calculatedBagDeduction =
      bagCount * bagDeduction;

    const totalDeduction =
      calculatedBagDeduction +
      otherDeduction;

    const netWeight =
      Math.max(
        0,
        grossWeight - totalDeduction
      );

    const estimatedValue =
      netWeight * rateValue;

    // ======================================================
    // GENERATE COLLECTION ID
    // ======================================================

    const now = new Date();

    const year =
      now.getFullYear();

    const month =
      String(
        now.getMonth() + 1
      ).padStart(2, '0');

    const day =
      String(
        now.getDate()
      ).padStart(2, '0');

    // ======================================================
    // INSERT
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
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      `,
      [
        farmer.id,
        collectorId,
        route_id || null,
        collection_date,
        grossWeight,
        bagCount,
        calculatedBagDeduction,
        otherDeduction,
        totalDeduction,
        netWeight,
        rateValue,
        estimatedValue,
        'pending',
      ]
    );

    // ======================================================
    // COLLECTION ID
    // ======================================================

    const collectionId =
      `COL-${year}-${month}${day}-${String(
        result.insertId
      ).padStart(3, '0')}`;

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

      message:
        'Collection submitted successfully and is waiting for verification',

      collection: {
        id: result.insertId,
        collection_id: collectionId,

        farmer_id: farmer.farmer_id,
        farmer_name: farmer.full_name,

        collector_id: collectorId,

        collection_date,

        gross_weight: grossWeight,
        bag_count: bagCount,

        bag_deduction:
          calculatedBagDeduction,

        other_deduction:
          otherDeduction,

        total_deduction:
          totalDeduction,

        net_weight: netWeight,

        rate: rateValue,

        estimated_value:
          estimatedValue,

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
// GET MY COLLECTIONS - COLLECTOR
// ==========================================================

exports.getMyCollections = async (
  req,
  res
) => {
  try {
    if (req.user.role !== 'collector') {
      return res.status(403).json({
        success: false,
        message:
          'Collector access required',
      });
    }

    const [rows] = await pool.query(
      `
      SELECT
        c.*,
        f.farmer_id,
        f.full_name AS farmer_name
      FROM collections c
      INNER JOIN farmers f
        ON c.farmer_id = f.id
      WHERE c.collector_id = ?
      ORDER BY
        c.collection_date DESC,
        c.id DESC
      `,
      [req.user.id]
    );

    return res.status(200).json({
      success: true,
      collections: rows,
    });
  } catch (error) {
    console.error(
      'Get my collections error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// ADMIN - GET ALL COLLECTIONS
// ==========================================================

exports.getAllCollections = async (
  req,
  res
) => {
  if (!checkAdmin(req, res)) {
    return;
  }

  try {
    const [rows] = await pool.query(
      `
      SELECT
        c.*,

        f.farmer_id,
        f.full_name AS farmer_name,

        col.collector_id,
        col.full_name AS collector_name

      FROM collections c

      INNER JOIN farmers f
        ON c.farmer_id = f.id

      INNER JOIN collectors col
        ON c.collector_id = col.id

      ORDER BY
        c.collection_date DESC,
        c.id DESC
      `
    );

    return res.status(200).json({
      success: true,
      collections: rows,
    });
  } catch (error) {
    console.error(
      'Get all collections error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// ADMIN - GET PENDING COLLECTIONS
// ==========================================================

exports.getPendingCollections = async (
  req,
  res
) => {
  if (!checkAdmin(req, res)) {
    return;
  }

  try {
    const [rows] = await pool.query(
      `
      SELECT
        c.*,

        f.farmer_id,
        f.full_name AS farmer_name,
        f.nic_number AS farmer_nic,
        f.phone_number AS farmer_phone,

        col.collector_id,
        col.full_name AS collector_name,
        col.phone_number AS collector_phone

      FROM collections c

      INNER JOIN farmers f
        ON c.farmer_id = f.id

      INNER JOIN collectors col
        ON c.collector_id = col.id

      WHERE c.status = 'pending'

      ORDER BY
        c.created_at DESC,
        c.id DESC
      `
    );

    return res.status(200).json({
      success: true,

      count: rows.length,

      collections: rows,
    });
  } catch (error) {
    console.error(
      'Get pending collections error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// ADMIN - APPROVE COLLECTION
// ==========================================================

exports.approveCollection = async (
  req,
  res
) => {
  if (!checkAdmin(req, res)) {
    return;
  }

  const { id } = req.params;

  try {
    const [rows] = await pool.query(
      `
      SELECT *
      FROM collections
      WHERE id = ?
      LIMIT 1
      `,
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          'Collection not found',
      });
    }

    const collection = rows[0];

    if (collection.status !== 'pending') {
      return res.status(400).json({
        success: false,
        message:
          `Collection is already ${collection.status}`,
      });
    }

    await pool.query(
      `
      UPDATE collections
      SET
        status = 'verified',
        updated_at = CURRENT_TIMESTAMP
      WHERE id = ?
      `,
      [id]
    );

    return res.status(200).json({
      success: true,

      message:
        'Collection approved successfully',

      status: 'verified',

      collection_id:
        collection.collection_id,
    });
  } catch (error) {
    console.error(
      'Approve collection error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// ADMIN - REJECT COLLECTION
// ==========================================================

exports.rejectCollection = async (
  req,
  res
) => {
  if (!checkAdmin(req, res)) {
    return;
  }

  const { id } = req.params;

  try {
    const [rows] = await pool.query(
      `
      SELECT *
      FROM collections
      WHERE id = ?
      LIMIT 1
      `,
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message:
          'Collection not found',
      });
    }

    const collection = rows[0];

    if (collection.status !== 'pending') {
      return res.status(400).json({
        success: false,
        message:
          `Collection is already ${collection.status}`,
      });
    }

    await pool.query(
      `
      UPDATE collections
      SET
        status = 'rejected',
        updated_at = CURRENT_TIMESTAMP
      WHERE id = ?
      `,
      [id]
    );

    return res.status(200).json({
      success: true,

      message:
        'Collection rejected successfully',

      status: 'rejected',

      collection_id:
        collection.collection_id,
    });
  } catch (error) {
    console.error(
      'Reject collection error:',
      error
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};