const pool = require('../config/db');
const { sendTextLkSms } = require('../utils/sms');

// ==========================================================
// NOTIFY FARMER
// In-app notification + SMS
// SMS failure never breaks the main request
// ==========================================================

async function notifyFarmer({ farmer, title, message, type }) {
  const result = {
    notification: false,
    sms: false,
    smsMessage: null,
  };

  // --------------------------------------------------------
  // IN-APP NOTIFICATION
  // --------------------------------------------------------

  try {
    await pool.query(
      `
      INSERT INTO farmer_notifications
        (farmer_id, title, message, type, is_read, created_at)
      VALUES (?, ?, ?, ?, 0, NOW())
      `,
      [
        farmer.id,
        title,
        message,
        type,
      ]
    );

    result.notification = true;
  } catch (err) {
    console.error(
      'Farmer notification insert error:',
      err
    );
  }

  // --------------------------------------------------------
  // SMS
  // --------------------------------------------------------

  try {
    if (farmer.phone_number) {
      const sms = await sendTextLkSms({
        phoneNumber: farmer.phone_number,
        message,
      });

      result.sms = sms.success;
      result.smsMessage = sms.message || null;
    } else {
      result.smsMessage =
        'Farmer has no phone number';
    }
  } catch (err) {
    console.error(
      'Farmer SMS error:',
      err
    );

    result.smsMessage =
      'Failed to send SMS.';
  }

  return result;
}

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

        /* ==================================================
           TOTAL COLLECTION WEIGHT
           Includes all pending + verified collections
           ================================================== */

        COALESCE(
          (
            SELECT SUM(c.net_weight)
            FROM collections c
            WHERE c.farmer_id = f.id
              AND c.status IN ('pending', 'verified')
          ),
          0
        ) AS total_weight,

        /* ==================================================
           CURRENT MONTH COLLECTION WEIGHT
           ================================================== */

        COALESCE(
          (
            SELECT SUM(c3.net_weight)
            FROM collections c3
            WHERE c3.farmer_id = f.id
              AND c3.status IN ('pending', 'verified')
              AND YEAR(c3.collection_date) = YEAR(CURDATE())
              AND MONTH(c3.collection_date) = MONTH(CURDATE())
          ),
          0
        ) AS monthly_weight,

        /* ==================================================
           TOTAL VALID COLLECTION COUNT
           ================================================== */

        COALESCE(
          (
            SELECT COUNT(*)
            FROM collections c2
            WHERE c2.farmer_id = f.id
              AND c2.status IN ('pending', 'verified')
          ),
          0
        ) AS collections

      FROM farmers f

      LEFT JOIN routes r
        ON f.route_id = r.id

      WHERE 1 = 1
    `;

    const params = [];

    // ======================================================
    // STATUS FILTER
    // ======================================================

    if (status && status !== 'all') {
      query += `
        AND f.status = ?
      `;

      params.push(status);
    }

    // ======================================================
    // DISTRICT FILTER
    // ======================================================

    if (district && district !== 'all') {
      query += `
        AND f.district = ?
      `;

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

      const searchValue = `%${search}%`;

      params.push(
        searchValue,
        searchValue,
        searchValue,
        searchValue,
        searchValue
      );
    }

    // ======================================================
    // ORDER
    // ======================================================

    query += `
      ORDER BY f.id DESC
    `;

    const [rows] = await pool.query(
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
        f.approved_at,
        f.rejected_at,

        r.route_name,
        r.collection_center,
        r.district AS route_district,

        c.collector_id,
        c.full_name AS collector_name,
        c.phone_number AS collector_phone

      FROM farmers f

      LEFT JOIN routes r
        ON f.route_id = r.id

      LEFT JOIN collectors c
        ON f.route_id = c.route_id
        AND c.status = 'active'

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
  const { route_id } = req.body;

  if (!route_id) {
    return res.status(400).json({
      success: false,
      message:
        'Please select a route before approving the farmer',
    });
  }

  try {
    // ------------------------------------------------------
    // FIND FARMER
    // ------------------------------------------------------

    const [farmerRows] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        full_name,
        phone_number,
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

    const farmer = farmerRows[0];

    if (farmer.status === 'active') {
      return res.status(400).json({
        success: false,
        message:
          'Farmer has already been approved',
      });
    }

    // ------------------------------------------------------
    // CHECK ROUTE
    // ------------------------------------------------------

    const [routeRows] = await pool.query(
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

    const route = routeRows[0];

    // ------------------------------------------------------
    // FIND ACTIVE COLLECTOR
    // ------------------------------------------------------

    const [collectorRows] = await pool.query(
      `
      SELECT
        collector_id,
        full_name,
        phone_number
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

    const collector = collectorRows[0];

    // ------------------------------------------------------
    // APPROVE FARMER
    // ------------------------------------------------------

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

    // ------------------------------------------------------
    // NOTIFY FARMER
    // ------------------------------------------------------

    const notifyResult = await notifyFarmer({
      farmer,

      title:
        'Registration Approved',

      type:
        'approval',

      message:
        `Dear ${farmer.full_name}, your registration has been approved. ` +
        `Farmer ID: ${farmer.farmer_id}. ` +
        `Route: ${route.route_name} (${route.collection_center}). ` +
        `Collector: ${collector.full_name} - ${collector.phone_number}. ` +
        `You can now log in to the app.`,
    });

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

        phone_number:
          collector.phone_number,
      },

      sms_sent:
        notifyResult.sms,

      sms_message:
        notifyResult.smsMessage,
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
    const [rows] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        full_name,
        phone_number,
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

    // ------------------------------------------------------
    // REJECTION REASON
    // ------------------------------------------------------

    const rejectionReason =
      req.body?.reason &&
      String(req.body.reason).trim() !== ''
        ? String(req.body.reason).trim()
        : null;

    // ------------------------------------------------------
    // NOTIFY FARMER
    // ------------------------------------------------------

    const notifyResult =
      await notifyFarmer({
        farmer,

        title:
          'Registration Rejected',

        type:
          'rejection',

        message:
          `Dear ${farmer.full_name}, your registration has been rejected. ` +
          (
            rejectionReason
              ? `Reason: ${rejectionReason}. `
              : ''
          ) +
          `Please contact our office for more details.`,
      });

    return res.status(200).json({
      success: true,

      message:
        'Farmer registration rejected successfully',

      sms_sent:
        notifyResult.sms,

      sms_message:
        notifyResult.smsMessage,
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
    const [rows] = await pool.query(`
      SELECT
        COUNT(*) AS total,

        SUM(
          status = 'pending'
        ) AS pending,

        SUM(
          status = 'active'
        ) AS active,

        SUM(
          status = 'rejected'
        ) AS rejected

      FROM farmers
    `);

    const summary = rows[0];

    return res.status(200).json({
      success: true,

      summary: {
        total:
          Number(summary.total) || 0,

        pending:
          Number(summary.pending) || 0,

        active:
          Number(summary.active) || 0,

        rejected:
          Number(summary.rejected) || 0,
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

// ==========================================================
// GET FARMER COLLECTION & EARNINGS SUMMARY
//
// GET
// /api/admin/farmers/:farmerId/collection-summary
// ==========================================================

exports.getFarmerCollectionSummary = async (
  req,
  res
) => {
  const { farmerId } = req.params;

  try {
    // ------------------------------------------------------
    // FIND FARMER
    // ------------------------------------------------------

    const [farmerRows] = await pool.query(
      `
      SELECT
        id,
        farmer_id,
        full_name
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

    const farmer = farmerRows[0];

    // ------------------------------------------------------
    // GET COLLECTIONS
    // ------------------------------------------------------

    const [collections] = await pool.query(
      `
      SELECT
        c.id,
        c.collection_id,
        c.collection_date,
        c.net_weight,
        c.rate,
        c.total_deduction,
        c.estimated_value,
        c.status,
        c.created_at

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
      [farmer.id]
    );

    // ------------------------------------------------------
    // TOTALS
    // ------------------------------------------------------

    let totalKg = 0;
    let totalEarnings = 0;

    let thisMonthKg = 0;
    let thisMonthEarnings = 0;

    const now = new Date();

    const currentYear =
      now.getFullYear();

    const currentMonth =
      now.getMonth() + 1;

    const monthlyMap = {};

    // ------------------------------------------------------
    // PROCESS COLLECTIONS
    // ------------------------------------------------------

    collections.forEach((item) => {
      const kg =
        Number(item.net_weight) || 0;

      const earnings =
        Number(item.estimated_value) || 0;

      totalKg += kg;
      totalEarnings += earnings;

      if (!item.collection_date) {
        return;
      }

      const collectionDate =
        new Date(item.collection_date);

      if (
        Number.isNaN(
          collectionDate.getTime()
        )
      ) {
        return;
      }

      const year =
        collectionDate.getFullYear();

      const monthNumber =
        collectionDate.getMonth() + 1;

      // ----------------------------------------------------
      // CURRENT MONTH
      // ----------------------------------------------------

      if (
        year === currentYear &&
        monthNumber === currentMonth
      ) {
        thisMonthKg += kg;
        thisMonthEarnings += earnings;
      }

      // ----------------------------------------------------
      // MONTHLY CHART
      // ----------------------------------------------------

      const monthKey =
        `${year}-${String(
          monthNumber
        ).padStart(2, '0')}`;

      if (!monthlyMap[monthKey]) {
        monthlyMap[monthKey] = {
          year,
          monthNumber,
          kg: 0,
          earnings: 0,
        };
      }

      monthlyMap[monthKey].kg += kg;
      monthlyMap[monthKey].earnings += earnings;
    });

    // ------------------------------------------------------
    // MONTH NAMES
    // ------------------------------------------------------

    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    // ------------------------------------------------------
    // MONTHLY DATA
    // ------------------------------------------------------

    const monthly =
      Object.keys(monthlyMap)
        .sort()
        .map((key) => {
          const item =
            monthlyMap[key];

          return {
            month:
              `${monthNames[
                item.monthNumber - 1
              ]} ${String(
                item.year
              ).slice(-2)}`,

            kg:
              Number(
                item.kg.toFixed(2)
              ),

            earnings:
              Number(
                item.earnings.toFixed(2)
              ),
          };
        });

    // ------------------------------------------------------
    // RECENT COLLECTIONS
    // ------------------------------------------------------

    const recent =
      collections
        .slice(0, 10)
        .map((item) => ({
          id:
            item.id,

          collection_id:
            item.collection_id,

          date:
            item.collection_date,

          kg:
            Number(
              item.net_weight
            ) || 0,

          rate:
            Number(
              item.rate
            ) || 0,

          amount:
            Number(
              item.estimated_value
            ) || 0,

          deductions:
            Number(
              item.total_deduction
            ) || 0,

          status:
            item.status,
        }));

    // ------------------------------------------------------
    // RESPONSE
    // ------------------------------------------------------

    return res.status(200).json({
      success: true,

      farmer: {
        farmer_id:
          farmer.farmer_id,

        full_name:
          farmer.full_name,
      },

      summary: {
        total_kg:
          Number(
            totalKg.toFixed(2)
          ),

        this_month_kg:
          Number(
            thisMonthKg.toFixed(2)
          ),

        total_earnings:
          Number(
            totalEarnings.toFixed(2)
          ),

        this_month_earnings:
          Number(
            thisMonthEarnings.toFixed(2)
          ),
      },

      monthly,

      recent,
    });
  } catch (err) {
    console.error(
      'Get farmer collection summary error:',
      err
    );

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};