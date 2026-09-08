const pool = require('../config/db');

// ==========================================================
// GET FARMER PROFILE
// ==========================================================

exports.getFarmerProfile = async (req, res) => {
  try {
    const [rows] = await pool.query(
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
        r.collection_center,

        c.collector_id,
        c.full_name AS collector_name,
        c.phone_number AS collector_phone

      FROM farmers f

      LEFT JOIN routes r
        ON f.route_id = r.id

      LEFT JOIN collectors c
        ON f.route_id = c.route_id
        AND c.status = 'active'

      WHERE f.id = ?

      LIMIT 1
      `,
      [req.user.id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Farmer profile not found',
      });
    }

    return res.status(200).json({
      success: true,
      profile: rows[0],
    });
  } catch (err) {
    console.error(
      'Get farmer profile error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// UPDATE FARMER PROFILE
// ==========================================================

exports.updateFarmerProfile = async (req, res) => {
  const {
    full_name,
    phone_number,
    district,
  } = req.body;

  if (!full_name || !phone_number) {
    return res.status(400).json({
      success: false,
      message:
        'Full name and phone number are required',
    });
  }

  try {
    const [duplicate] = await pool.query(
      `
      SELECT id
      FROM farmers
      WHERE phone_number = ?
      AND id != ?
      `,
      [
        phone_number,
        req.user.id,
      ]
    );

    if (duplicate.length > 0) {
      return res.status(409).json({
        success: false,
        message:
          'Phone number already in use',
      });
    }

    const [result] = await pool.query(
      `
      UPDATE farmers
      SET
        full_name = ?,
        phone_number = ?,
        district = ?
      WHERE id = ?
      `,
      [
        full_name,
        phone_number,
        district || null,
        req.user.id,
      ]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message:
          'Farmer profile not found',
      });
    }

    return res.status(200).json({
      success: true,
      message:
        'Profile updated successfully',
    });
  } catch (err) {
    console.error(
      'Update farmer profile error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// GET FARMER PASSBOOK
// ==========================================================

exports.getFarmerPassbook = async (req, res) => {
  try {
    const farmerDbId = req.user.id;

    if (!farmerDbId) {
      return res.status(401).json({
        success: false,
        message: 'Farmer ID not found',
      });
    }

    const [collections] = await pool.query(
      `
      SELECT
        c.id,
        c.collection_id,
        c.farmer_id,
        c.collector_id,
        c.route_id,
        c.collection_date,

        c.gross_weight,
        c.bag_count,
        c.bag_deduction,
        c.other_deduction,
        c.total_deduction,

        c.net_weight,
        c.rate,
        c.estimated_value,

        c.status,
        c.created_at,
        c.updated_at

      FROM collections c

      WHERE c.farmer_id = ?

      ORDER BY
        c.collection_date DESC,
        c.id DESC
      `,
      [farmerDbId]
    );

    let totalWeight = 0;
    let totalEarnings = 0;
    let totalDeductions = 0;

    collections.forEach((item) => {
      totalWeight += Number(
        item.net_weight || 0
      );

      totalEarnings += Number(
        item.estimated_value || 0
      );

      totalDeductions += Number(
        item.total_deduction || 0
      );
    });

    const netAmount =
      totalEarnings - totalDeductions;

    return res.status(200).json({
      success: true,

      summary: {
        total_weight:
          Number(
            totalWeight.toFixed(2)
          ),

        total_earnings:
          Number(
            totalEarnings.toFixed(2)
          ),

        total_deductions:
          Number(
            totalDeductions.toFixed(2)
          ),

        net_amount:
          Number(
            netAmount.toFixed(2)
          ),
      },

      collections,
    });
  } catch (err) {
    console.error(
      'Get farmer passbook error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// GET FARMER COLLECTIONS
// ==========================================================

exports.getFarmerCollections = async (
  req,
  res
) => {
  try {
    const farmerDbId = req.user.id;

    if (!farmerDbId) {
      return res.status(401).json({
        success: false,
        message: 'Farmer ID not found',
      });
    }

    const [collections] = await pool.query(
      `
      SELECT
        c.id,
        c.collection_id,
        c.farmer_id,
        c.collector_id,
        c.route_id,

        c.collection_date,

        c.gross_weight,
        c.bag_count,
        c.bag_deduction,
        c.other_deduction,
        c.total_deduction,

        c.net_weight,
        c.rate,
        c.estimated_value,

        c.status,

        c.created_at,
        c.updated_at,

        col.full_name AS collector_name,

        r.route_name,
        r.collection_center

      FROM collections c

      LEFT JOIN collectors col
        ON c.collector_id = col.id

      LEFT JOIN routes r
        ON c.route_id = r.id

      WHERE c.farmer_id = ?

      ORDER BY
        c.collection_date DESC,
        c.id DESC
      `,
      [farmerDbId]
    );

    return res.status(200).json({
      success: true,
      collections,
    });
  } catch (err) {
    console.error(
      'Get farmer collections error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// ==========================================================
// GET FARMER EARNINGS
// ==========================================================
//
// Earnings are calculated dynamically from collections.
//
// Included statuses:
//   - pending
//   - verified
//
// Rejected collections are excluded.
//
// Flutter EarningsScreen receives:
//   summary
//   collections
//   monthly_earnings
//
// No separate earnings table is required.
// ==========================================================

exports.getFarmerEarnings = async (
  req,
  res
) => {
  try {
    // ======================================================
    // FARMER DATABASE ID
    // ======================================================

    const farmerDbId = req.user.id;

    if (!farmerDbId) {
      return res.status(401).json({
        success: false,
        message: 'Farmer ID not found',
      });
    }

    // ======================================================
    // GET COLLECTIONS
    // ======================================================

    const [collections] = await pool.query(
      `
      SELECT
        c.id,
        c.collection_id,
        c.farmer_id,
        c.collector_id,
        c.route_id,

        c.collection_date,

        c.gross_weight,
        c.net_weight,

        c.rate,

        c.bag_deduction,
        c.other_deduction,
        c.total_deduction,

        c.estimated_value,

        c.status,

        c.created_at,
        c.updated_at

      FROM collections c

      WHERE c.farmer_id = ?

      AND c.status IN (
        'pending',
        'verified'
      )

      ORDER BY
        c.collection_date DESC,
        c.id DESC
      `,
      [farmerDbId]
    );

    // ======================================================
    // SUMMARY VARIABLES
    // ======================================================

    let totalWeight = 0;
    let totalEarnings = 0;
    let totalDeductions = 0;

    const collectionDays = new Set();

    // ======================================================
    // MONTHLY EARNINGS
    // ======================================================

    const monthlyMap = {};

    // ======================================================
    // PROCESS COLLECTIONS
    // ======================================================

    collections.forEach((item) => {
      const netWeight =
        Number(
          item.net_weight || 0
        );

      const estimatedValue =
        Number(
          item.estimated_value || 0
        );

      const deductions =
        Number(
          item.total_deduction || 0
        );

      // ----------------------------------------------------
      // TOTAL WEIGHT
      // ----------------------------------------------------

      totalWeight += netWeight;

      // ----------------------------------------------------
      // TOTAL EARNINGS
      // ----------------------------------------------------

      totalEarnings += estimatedValue;

      // ----------------------------------------------------
      // TOTAL DEDUCTIONS
      // ----------------------------------------------------

      totalDeductions += deductions;

      // ----------------------------------------------------
      // COLLECTION DAYS
      // ----------------------------------------------------

      if (item.collection_date) {
        const dateString =
          new Date(
            item.collection_date
          )
            .toISOString()
            .split('T')[0];

        collectionDays.add(
          dateString
        );
      }

      // ----------------------------------------------------
      // MONTHLY DATA
      // ----------------------------------------------------

      if (item.collection_date) {
        const date =
          new Date(
            item.collection_date
          );

        const year =
          date.getFullYear();

        const monthNumber =
          date.getMonth() + 1;

        const monthKey =
          `${year}-${String(
            monthNumber
          ).padStart(2, '0')}`;

        if (!monthlyMap[monthKey]) {
          monthlyMap[monthKey] = {
            month: monthKey,
            year: year,
            month_number:
              monthNumber,
            earnings: 0,
            weight: 0,
          };
        }

        monthlyMap[
          monthKey
        ].earnings +=
          estimatedValue;

        monthlyMap[
          monthKey
        ].weight +=
          netWeight;
      }
    });

    // ======================================================
    // AVERAGE RATE
    // ======================================================

    const averageRate =
      totalWeight > 0
        ? totalEarnings /
          totalWeight
        : 0;

    // ======================================================
    // NET AMOUNT
    // ======================================================

    const netAmount =
      totalEarnings -
      totalDeductions;

    // ======================================================
    // FORMAT COLLECTIONS
    // ======================================================

    const formattedCollections =
      collections.map((item) => {
        const estimatedValue =
          Number(
            item.estimated_value || 0
          );

        const deductions =
          Number(
            item.total_deduction || 0
          );

        const collectionNetAmount =
          estimatedValue -
          deductions;

        return {
          id:
            item.id,

          collection_id:
            item.collection_id,

          farmer_id:
            item.farmer_id,

          collector_id:
            item.collector_id,

          route_id:
            item.route_id,

          collection_date:
            item.collection_date,

          gross_weight:
            Number(
              item.gross_weight || 0
            ),

          net_weight:
            Number(
              item.net_weight || 0
            ),

          rate:
            Number(
              item.rate || 0
            ),

          bag_deduction:
            Number(
              item.bag_deduction || 0
            ),

          other_deduction:
            Number(
              item.other_deduction || 0
            ),

          total_deduction:
            Number(
              item.total_deduction || 0
            ),

          estimated_value:
            Number(
              estimatedValue.toFixed(2)
            ),

          net_amount:
            Number(
              collectionNetAmount.toFixed(2)
            ),

          status:
            item.status,

          created_at:
            item.created_at,

          updated_at:
            item.updated_at,
        };
      });

    // ======================================================
    // FORMAT MONTHLY EARNINGS
    // ======================================================

    const monthlyEarnings =
      Object.values(monthlyMap)
        .map((item) => ({
          month:
            item.month,

          year:
            item.year,

          month_number:
            item.month_number,

          earnings:
            Number(
              item.earnings.toFixed(2)
            ),

          weight:
            Number(
              item.weight.toFixed(2)
            ),
        }))
        .sort(
          (a, b) =>
            a.month.localeCompare(
              b.month
            )
        );

    // ======================================================
    // FINAL RESPONSE
    // ======================================================

    return res.status(200).json({
      success: true,

      // ====================================================
      // SUMMARY
      // ====================================================

      summary: {
        total_weight:
          Number(
            totalWeight.toFixed(2)
          ),

        total_earnings:
          Number(
            totalEarnings.toFixed(2)
          ),

        average_rate:
          Number(
            averageRate.toFixed(2)
          ),

        collection_days:
          collectionDays.size,

        // Kept for backend compatibility.
        // Not displayed in EarningsScreen.

        total_deductions:
          Number(
            totalDeductions.toFixed(2)
          ),

        net_amount:
          Number(
            netAmount.toFixed(2)
          ),
      },

      // ====================================================
      // COLLECTIONS
      // ====================================================

      collections:
        formattedCollections,

      // ====================================================
      // MONTHLY EARNINGS
      // ====================================================

      monthly_earnings:
        monthlyEarnings,
    });
  } catch (err) {
    console.error(
      'Get farmer earnings error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};