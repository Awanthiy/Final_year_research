const pool = require("../config/db");

// ==========================================================
// FIND FARMER FOR COLLECTOR
// GET /api/collections/farmers/:farmerId
// ==========================================================

exports.findFarmerForCollector = async (req, res) => {
  const { farmerId } = req.params;

  if (!farmerId) {
    return res.status(400).json({
      success: false,
      message: "Farmer ID is required",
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
        message: "Farmer not found",
      });
    }

    const farmer = rows[0];

    if (farmer.status !== "active") {
      return res.status(403).json({
        success: false,
        message: "This farmer account is not active",
      });
    }

    return res.status(200).json({
      success: true,
      farmer,
    });
  } catch (error) {
    console.error(
      "Find farmer error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};

// ==========================================================
// CREATE COLLECTION
// POST /api/collections
// ==========================================================

exports.createCollection = async (req, res) => {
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
        "Farmer, collection date, gross weight and bag count are required",
    });
  }

  try {
    // ------------------------------------------------------
    // CHECK COLLECTOR
    // ------------------------------------------------------

    if (
      !req.user ||
      req.user.role !== "collector"
    ) {
      return res.status(403).json({
        success: false,
        message:
          "Only collectors can create collections",
      });
    }

    const collectorId = req.user.id;

    // ------------------------------------------------------
    // FIND FARMER
    // ------------------------------------------------------

    const [farmerRows] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        full_name,
        status,
        route_id
      FROM farmers
      WHERE farmer_id = ?
      LIMIT 1
      `,
      [farmer_id]
    );

    if (farmerRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Farmer not found",
      });
    }

    const farmer = farmerRows[0];

    if (farmer.status !== "active") {
      return res.status(400).json({
        success: false,
        message:
          "Farmer account is not active",
      });
    }

    // ------------------------------------------------------
    // NUMBERS
    // ------------------------------------------------------

    const grossWeight = Number(
      gross_weight
    );

    const bagCount = Number(
      bag_count
    );

    const bagDeductionPerBag =
      bag_deduction === undefined
        ? 1
        : Number(bag_deduction);

    const otherDeduction =
      Number(other_deduction || 0);

    const rateValue =
      rate === undefined
        ? 116
        : Number(rate);

    // ------------------------------------------------------
    // VALIDATION
    // ------------------------------------------------------

    if (
      Number.isNaN(grossWeight) ||
      grossWeight <= 0
    ) {
      return res.status(400).json({
        success: false,
        message:
          "Gross weight must be greater than zero",
      });
    }

    if (
      Number.isNaN(bagCount) ||
      bagCount < 0
    ) {
      return res.status(400).json({
        success: false,
        message:
          "Invalid bag count",
      });
    }

    if (
      Number.isNaN(
        bagDeductionPerBag
      ) ||
      bagDeductionPerBag < 0
    ) {
      return res.status(400).json({
        success: false,
        message:
          "Invalid bag deduction",
      });
    }

    if (
      Number.isNaN(otherDeduction) ||
      otherDeduction < 0
    ) {
      return res.status(400).json({
        success: false,
        message:
          "Invalid other deduction",
      });
    }

    if (
      Number.isNaN(rateValue) ||
      rateValue < 0
    ) {
      return res.status(400).json({
        success: false,
        message:
          "Invalid rate",
      });
    }

    // ------------------------------------------------------
    // CALCULATIONS
    // ------------------------------------------------------

    const calculatedBagDeduction =
      bagCount *
      bagDeductionPerBag;

    const totalDeduction =
      calculatedBagDeduction +
      otherDeduction;

    const netWeight = Math.max(
      0,
      grossWeight -
        totalDeduction
    );

    const estimatedValue =
      netWeight *
      rateValue;

    // ------------------------------------------------------
    // ROUTE
    // ------------------------------------------------------

    const finalRouteId =
      route_id ||
      farmer.route_id ||
      null;

    // ------------------------------------------------------
    // CREATE COLLECTION
    // ------------------------------------------------------

    const [result] =
      await pool.query(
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
          finalRouteId,
          collection_date,
          grossWeight,
          bagCount,
          calculatedBagDeduction,
          otherDeduction,
          totalDeduction,
          netWeight,
          rateValue,
          estimatedValue,
          "pending",
        ]
      );

    // ------------------------------------------------------
    // COLLECTION ID
    // ------------------------------------------------------

    const date = new Date(
      collection_date
    );

    const year =
      date.getFullYear();

    const month = String(
      date.getMonth() + 1
    ).padStart(2, "0");

    const day = String(
      date.getDate()
    ).padStart(2, "0");

    const collectionId =
      `COL-${year}-${month}${day}-${String(
        result.insertId
      ).padStart(3, "0")}`;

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
        "Collection submitted successfully and is waiting for verification",

      collection: {
        id: result.insertId,
        collection_id:
          collectionId,

        farmer_id:
          farmer.farmer_id,

        farmer_name:
          farmer.full_name,

        collector_id:
          collectorId,

        route_id:
          finalRouteId,

        collection_date,

        gross_weight:
          grossWeight,

        bag_count:
          bagCount,

        bag_deduction:
          calculatedBagDeduction,

        other_deduction:
          otherDeduction,

        total_deduction:
          totalDeduction,

        net_weight:
          netWeight,

        rate:
          rateValue,

        estimated_value:
          estimatedValue,

        status:
          "pending",
      },
    });
  } catch (error) {
    console.error(
      "Create collection error:",
      error
    );

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        "Server error",
    });
  }
};

// ==========================================================
// GET MY COLLECTIONS
// GET /api/collections/my
// ==========================================================

exports.getMyCollections = async (
  req,
  res
) => {
  try {
    if (
      !req.user ||
      req.user.role !== "collector"
    ) {
      return res.status(403).json({
        success: false,
        message:
          "Collector access required",
      });
    }

    const [rows] =
      await pool.query(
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
      count: rows.length,
      collections: rows,
    });
  } catch (error) {
    console.error(
      "Get my collections error:",
      error
    );

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        "Server error",
    });
  }
};

// ==========================================================
// ADMIN - GET ALL COLLECTIONS
// GET /api/collections/admin/all
// ==========================================================

exports.getAllCollections = async (
  req,
  res
) => {
  try {
    const [rows] =
      await pool.query(
        `
        SELECT
          c.*,

          f.farmer_id,
          f.full_name AS farmer_name,
          f.nic_number AS farmer_nic,
          f.phone_number AS farmer_phone,

          col.collector_id,
          col.full_name AS collector_name,
          col.phone_number AS collector_phone,

          r.route_name,
          r.collection_center,
          r.district AS route_district

        FROM collections c

        INNER JOIN farmers f
          ON c.farmer_id = f.id

        INNER JOIN collectors col
          ON c.collector_id = col.id

        LEFT JOIN routes r
          ON c.route_id = r.id

        ORDER BY
          c.collection_date DESC,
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
      "Get all collections error:",
      error
    );

    return res.status(500).json({
      success: false,
      message:
        error.message ||
        "Server error",
    });
  }
};

// ==========================================================
// ADMIN - GET PENDING COLLECTIONS
// GET /api/collections/admin/pending
// ==========================================================

exports.getPendingCollections =
  async (req, res) => {
    try {
      const [rows] =
        await pool.query(
          `
          SELECT
            c.*,

            f.farmer_id,
            f.full_name AS farmer_name,
            f.nic_number AS farmer_nic,
            f.phone_number AS farmer_phone,

            col.collector_id,
            col.full_name AS collector_name,
            col.phone_number AS collector_phone,

            r.route_name,
            r.collection_center,
            r.district AS route_district

          FROM collections c

          INNER JOIN farmers f
            ON c.farmer_id = f.id

          INNER JOIN collectors col
            ON c.collector_id = col.id

          LEFT JOIN routes r
            ON c.route_id = r.id

          WHERE c.status = 'pending'

          ORDER BY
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
        "Get pending collections error:",
        error
      );

      return res.status(500).json({
        success: false,
        message:
          error.message ||
          "Server error",
      });
    }
  };

// ==========================================================
// ADMIN - APPROVE COLLECTION
//
// PATCH /api/collections/admin/:id/approve
//
// pending → verified
// + collector notification
// ==========================================================

exports.approveCollection =
  async (req, res) => {
    const { id } =
      req.params;

    try {
      // ------------------------------------------------------
      // VALIDATE ID
      // ------------------------------------------------------

      if (!id) {
        return res.status(400).json({
          success: false,
          message:
            "Collection ID is required",
        });
      }

      // ------------------------------------------------------
      // GET COLLECTION
      // ------------------------------------------------------

      const [rows] =
        await pool.query(
          `
          SELECT
            c.id,
            c.collection_id,
            c.collector_id,
            c.status,
            f.full_name AS farmer_name
          FROM collections c
          INNER JOIN farmers f
            ON c.farmer_id = f.id
          WHERE c.id = ?
          LIMIT 1
          `,
          [id]
        );

      if (rows.length === 0) {
        return res.status(404).json({
          success: false,
          message:
            "Collection not found",
        });
      }

      const collection =
        rows[0];

      // ------------------------------------------------------
      // CHECK STATUS
      // ------------------------------------------------------

      if (
        collection.status !==
        "pending"
      ) {
        return res.status(400).json({
          success: false,
          message:
            `Collection is already ${collection.status}`,
        });
      }

      // ------------------------------------------------------
      // UPDATE COLLECTION
      // ------------------------------------------------------

      const [result] =
        await pool.query(
          `
          UPDATE collections
          SET status = 'verified'
          WHERE id = ?
          AND status = 'pending'
          `,
          [id]
        );

      if (
        result.affectedRows !== 1
      ) {
        return res.status(409).json({
          success: false,
          message:
            "Collection could not be approved",
        });
      }

      // ------------------------------------------------------
      // CREATE NOTIFICATION
      // ------------------------------------------------------

      const notificationTitle =
        "Collection Approved";

      const notificationMessage =
        `Your collection ${collection.collection_id} for ${collection.farmer_name} has been approved by the admin.`;

      const notificationType =
        "collection_approved";

      const [notificationResult] =
        await pool.query(
          `
          INSERT INTO notifications
          (
            collector_id,
            title,
            message,
            type,
            reference_id,
            is_read
          )
          VALUES (?, ?, ?, ?, ?, 0)
          `,
          [
            collection.collector_id,
            notificationTitle,
            notificationMessage,
            notificationType,
            collection.id,
          ]
        );

      console.log(
        "=============================================="
      );

      console.log(
        `Collection ${id} approved successfully`
      );

      console.log(
        "Notification created for collector:",
        collection.collector_id
      );

      console.log(
        "Notification ID:",
        notificationResult.insertId
      );

      console.log(
        "=============================================="
      );

      // ------------------------------------------------------
      // GET UPDATED COLLECTION
      // ------------------------------------------------------

      const [updatedRows] =
        await pool.query(
          `
          SELECT
            id,
            collection_id,
            collector_id,
            status
          FROM collections
          WHERE id = ?
          LIMIT 1
          `,
          [id]
        );

      return res.status(200).json({
        success: true,

        message:
          "Collection approved successfully and collector notified",

        collection:
          updatedRows[0],

        notification_created:
          true,
      });
    } catch (error) {
      console.error(
        "APPROVE COLLECTION ERROR:",
        error
      );

      return res.status(500).json({
        success: false,
        message:
          error.message ||
          "Server error while approving collection",
      });
    }
  };

// ==========================================================
// ADMIN - REJECT COLLECTION
//
// PATCH /api/collections/admin/:id/reject
//
// pending → rejected
// + collector notification
// ==========================================================

exports.rejectCollection =
  async (req, res) => {
    const { id } =
      req.params;

    try {
      // ------------------------------------------------------
      // VALIDATE ID
      // ------------------------------------------------------

      if (!id) {
        return res.status(400).json({
          success: false,
          message:
            "Collection ID is required",
        });
      }

      // ------------------------------------------------------
      // GET COLLECTION
      // ------------------------------------------------------

      const [rows] =
        await pool.query(
          `
          SELECT
            c.id,
            c.collection_id,
            c.collector_id,
            c.status,
            f.full_name AS farmer_name
          FROM collections c
          INNER JOIN farmers f
            ON c.farmer_id = f.id
          WHERE c.id = ?
          LIMIT 1
          `,
          [id]
        );

      if (rows.length === 0) {
        return res.status(404).json({
          success: false,
          message:
            "Collection not found",
        });
      }

      const collection =
        rows[0];

      // ------------------------------------------------------
      // CHECK STATUS
      // ------------------------------------------------------

      if (
        collection.status !==
        "pending"
      ) {
        return res.status(400).json({
          success: false,
          message:
            `Collection is already ${collection.status}`,
        });
      }

      // ------------------------------------------------------
      // UPDATE COLLECTION
      // ------------------------------------------------------

      const [result] =
        await pool.query(
          `
          UPDATE collections
          SET status = 'rejected'
          WHERE id = ?
          AND status = 'pending'
          `,
          [id]
        );

      if (
        result.affectedRows !== 1
      ) {
        return res.status(409).json({
          success: false,
          message:
            "Collection could not be rejected",
        });
      }

      // ------------------------------------------------------
      // CREATE NOTIFICATION
      // ------------------------------------------------------

      const notificationTitle =
        "Collection Rejected";

      const notificationMessage =
        `Your collection ${collection.collection_id} for ${collection.farmer_name} has been rejected by the admin.`;

      const notificationType =
        "collection_rejected";

      const [notificationResult] =
        await pool.query(
          `
          INSERT INTO notifications
          (
            collector_id,
            title,
            message,
            type,
            reference_id,
            is_read
          )
          VALUES (?, ?, ?, ?, ?, 0)
          `,
          [
            collection.collector_id,
            notificationTitle,
            notificationMessage,
            notificationType,
            collection.id,
          ]
        );

      console.log(
        "=============================================="
      );

      console.log(
        `Collection ${id} rejected successfully`
      );

      console.log(
        "Notification created for collector:",
        collection.collector_id
      );

      console.log(
        "Notification ID:",
        notificationResult.insertId
      );

      console.log(
        "=============================================="
      );

      // ------------------------------------------------------
      // GET UPDATED COLLECTION
      // ------------------------------------------------------

      const [updatedRows] =
        await pool.query(
          `
          SELECT
            id,
            collection_id,
            collector_id,
            status
          FROM collections
          WHERE id = ?
          LIMIT 1
          `,
          [id]
        );

      return res.status(200).json({
        success: true,

        message:
          "Collection rejected successfully and collector notified",

        collection:
          updatedRows[0],

        notification_created:
          true,
      });
    } catch (error) {
      console.error(
        "REJECT COLLECTION ERROR:",
        error
      );

      return res.status(500).json({
        success: false,
        message:
          error.message ||
          "Server error while rejecting collection",
      });
    }
  };