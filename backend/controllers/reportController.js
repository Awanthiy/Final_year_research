const pool = require("../config/db");
const PDFDocument = require("pdfkit");

// ==========================================================
// HELPERS
// ==========================================================

const validateDates = (from, to) => {
  if (!from || !to) {
    return { valid: false, message: "From date and To date are required" };
  }

  const fromDate = new Date(`${from}T00:00:00`);
  const toDate = new Date(`${to}T23:59:59`);

  if (Number.isNaN(fromDate.getTime()) || Number.isNaN(toDate.getTime())) {
    return { valid: false, message: "Invalid date format" };
  }

  if (from > to) {
    return { valid: false, message: "From date cannot be after To date" };
  }

  return { valid: true, fromDate, toDate };
};

const formatNumber = (value, decimals = 2) => {
  return Number(value || 0).toLocaleString("en-US", {
    minimumFractionDigits: 0,
    maximumFractionDigits: decimals,
  });
};

const getReportTitle = (reportType) => {
  const type = String(reportType || "").toLowerCase().trim();

  if (type === "collection") return "Collection Report";
  if (type === "farmer") return "Farmer Report";
  if (type === "collector" || type === "collector-performance") {
    return "Collector Performance Report";
  }
  if (type === "verification") return "Verification Report";

  return "Tea Collection Report";
};

// ----------------------------------------------------------
// PDF TABLE HELPERS
// ----------------------------------------------------------

const TABLE_X = 45;
const TABLE_WIDTH = 505;
const ROW_HEIGHT = 28;

const drawTableHeader = (doc, y, columns) => {
  doc.rect(TABLE_X, y, TABLE_WIDTH, 22).fill("#0B6B2D");

  doc.font("Helvetica-Bold").fontSize(7).fillColor("#FFFFFF");

  columns.forEach((col) => {
    doc.text(col.label, TABLE_X + col.x, y + 7, {
      width: col.w,
      align: col.align || "left",
    });
  });

  return y + 22;
};

const drawTable = (doc, { columns, rows, fontSize = 8, emptyMessage }) => {
  let y = drawTableHeader(doc, doc.y, columns);

  rows.forEach((row, index) => {
    if (y > 745) {
      doc.addPage();
      y = drawTableHeader(doc, 45, columns);
    }

    if (index % 2 === 0) {
      doc.rect(TABLE_X, y, TABLE_WIDTH, ROW_HEIGHT).fill("#F7FAF8");
    }

    doc.font("Helvetica").fontSize(fontSize).fillColor("#344054");

    columns.forEach((col) => {
      doc.text(String(col.value(row)), TABLE_X + col.x, y + 9, {
        width: col.w,
        align: col.align || "left",
        ellipsis: true,
      });
    });

    y += ROW_HEIGHT;
  });

  if (rows.length === 0) {
    doc
      .font("Helvetica")
      .fontSize(9)
      .fillColor("#98A2B3")
      .text(emptyMessage, TABLE_X, y + 15);
  }
};

// ==========================================================
// ADMIN - REPORT DATA
// GET /api/reports?from=YYYY-MM-DD&to=YYYY-MM-DD
// ==========================================================

exports.getReportData = async (req, res) => {
  const { from, to } = req.query;

  const dateValidation = validateDates(from, to);

  if (!dateValidation.valid) {
    return res.status(400).json({
      success: false,
      message: dateValidation.message,
    });
  }

  try {
    // 1. SUMMARY

    const [summaryRows] = await pool.query(
      `
      SELECT
        COUNT(*) AS total_collections,

        COALESCE(
          SUM(CASE WHEN status = 'verified' THEN net_weight ELSE 0 END),
          0
        ) AS total_net_weight,

        COUNT(DISTINCT farmer_id) AS farmers_served,

        COALESCE(
          SUM(CASE WHEN status = 'verified' THEN 1 ELSE 0 END),
          0
        ) AS verified_records

      FROM collections

      WHERE collection_date BETWEEN ? AND ?
      `,
      [from, to]
    );

    const summary = {
      total_collections: Number(summaryRows[0]?.total_collections || 0),
      total_net_weight: Number(summaryRows[0]?.total_net_weight || 0),
      farmers_served: Number(summaryRows[0]?.farmers_served || 0),
      verified_records: Number(summaryRows[0]?.verified_records || 0),
    };

    // 2. MONTHLY COLLECTION DATA

    const [monthlyRows] = await pool.query(
      `
      SELECT
        DATE_FORMAT(collection_date, '%Y-%m') AS month_key,
        DATE_FORMAT(collection_date, '%b') AS month,

        COALESCE(
          SUM(CASE WHEN status = 'verified' THEN net_weight ELSE 0 END),
          0
        ) AS weight

      FROM collections

      WHERE collection_date BETWEEN ? AND ?

      GROUP BY
        DATE_FORMAT(collection_date, '%Y-%m'),
        DATE_FORMAT(collection_date, '%b')

      ORDER BY month_key ASC
      `,
      [from, to]
    );

    const monthlyData = monthlyRows.map((row) => ({
      month: row.month,
      weight: Number(row.weight || 0),
    }));

    // 3. VERIFICATION STATUS

    const [verificationRows] = await pool.query(
      `
      SELECT status, COUNT(*) AS count
      FROM collections
      WHERE collection_date BETWEEN ? AND ?
      GROUP BY status
      `,
      [from, to]
    );

    const verificationCounts = { verified: 0, pending: 0, rejected: 0 };

    verificationRows.forEach((row) => {
      const status = String(row.status || "").toLowerCase();

      if (Object.prototype.hasOwnProperty.call(verificationCounts, status)) {
        verificationCounts[status] = Number(row.count || 0);
      }
    });

    const verificationData = [
      { name: "Verified", value: verificationCounts.verified, color: "#0B6B2D" },
      { name: "Pending", value: verificationCounts.pending, color: "#D99A2B" },
      { name: "Rejected", value: verificationCounts.rejected, color: "#D96565" },
    ];

    // 4. COLLECTOR PERFORMANCE

    const [collectorRows] = await pool.query(
      `
      SELECT
        col.id,
        col.collector_id,
        col.full_name AS name,

        COALESCE(
          SUM(CASE WHEN c.status = 'verified' THEN c.net_weight ELSE 0 END),
          0
        ) AS weight

      FROM collections c

      INNER JOIN collectors col
        ON c.collector_id = col.id

      WHERE c.collection_date BETWEEN ? AND ?

      GROUP BY col.id, col.collector_id, col.full_name

      HAVING weight > 0

      ORDER BY weight DESC

      LIMIT 5
      `,
      [from, to]
    );

    const collectorPerformanceData = collectorRows.map((row) => ({
      id: row.id,
      collector_id: row.collector_id,
      name: row.name || row.collector_id || "Unknown",
      weight: Number(row.weight || 0),
    }));

    // 5. RECENT REPORTS (from generated_reports table)

    let recentReports = [];

    try {
      const [recentRows] = await pool.query(
        `
        SELECT
          report_name,
          report_type,
          DATE_FORMAT(from_date, '%Y-%m-%d') AS from_date,
          DATE_FORMAT(to_date, '%Y-%m-%d') AS to_date,
          generated_at
        FROM generated_reports
        ORDER BY generated_at DESC
        LIMIT 10
        `
      );

      recentReports = recentRows.map((r) => ({
        name: r.report_name,
        period: `${r.from_date} – ${r.to_date}`,
        generated: new Date(r.generated_at).toLocaleString("en-GB"),
        type: "PDF",
        report_type: r.report_type,
      }));
    } catch (recentError) {
      // Do not break the whole report page if this table has a problem
      console.error("RECENT REPORTS ERROR:", recentError);
    }

    // FINAL RESPONSE

    return res.status(200).json({
      success: true,
      period: { from, to },
      summary,
      monthlyData,
      verificationData,
      collectorPerformanceData,
      recentReports,
    });
  } catch (error) {
    console.error("GET REPORT DATA ERROR:", error);

    return res.status(500).json({
      success: false,
      message: error.message || "Failed to load report data",
    });
  }
};

// ==========================================================
// ADMIN - GENERATE PDF REPORT
// GET /api/reports/pdf?from=2026-05-01&to=2026-05-23&type=collection
// ==========================================================

exports.generatePDFReport = async (req, res) => {
  const { from, to, type } = req.query;

  const dateValidation = validateDates(from, to);

  if (!dateValidation.valid) {
    return res.status(400).json({
      success: false,
      message: dateValidation.message,
    });
  }

  const reportType = String(type || "collection").toLowerCase().trim();

  const allowedTypes = [
    "collection",
    "farmer",
    "collector",
    "collector-performance",
    "verification",
  ];

  if (!allowedTypes.includes(reportType)) {
    return res.status(400).json({
      success: false,
      message: "Invalid report type",
    });
  }

  try {
    const doc = new PDFDocument({
      size: "A4",
      margin: 45,
      bufferPages: true,
    });

    // RESPONSE HEADERS

    const title = getReportTitle(reportType);

    const safeTitle = title.replace(/[^a-zA-Z0-9]/g, "_").replace(/_+/g, "_");

    const filename = `${safeTitle}_${from}_to_${to}.pdf`;

    res.setHeader("Content-Type", "application/pdf");
    res.setHeader("Content-Disposition", `attachment; filename="${filename}"`);

    doc.pipe(res);

    // PDF HEADER

    doc
      .font("Helvetica-Bold")
      .fontSize(20)
      .fillColor("#0B6B2D")
      .text("Tea Collection Management System", { align: "center" });

    doc.moveDown(0.5);

    doc
      .font("Helvetica-Bold")
      .fontSize(16)
      .fillColor("#18211D")
      .text(title, { align: "center" });

    doc.moveDown(0.5);

    doc
      .font("Helvetica")
      .fontSize(9)
      .fillColor("#667085")
      .text(`Report Period: ${from} to ${to}`, { align: "center" });

    doc.moveDown(1.5);

    // ======================================================
    // COLLECTION REPORT
    // ======================================================

    if (reportType === "collection") {
      const [rows] = await pool.query(
        `
        SELECT
          c.collection_id,
          c.collection_date,
          f.farmer_id,
          f.full_name AS farmer_name,
          col.collector_id,
          col.full_name AS collector_name,
          c.gross_weight,
          c.bag_count,
          c.bag_deduction,
          c.other_deduction,
          c.total_deduction,
          c.net_weight,
          c.rate,
          c.estimated_value,
          c.status

        FROM collections c

        INNER JOIN farmers f
          ON c.farmer_id = f.id

        INNER JOIN collectors col
          ON c.collector_id = col.id

        WHERE c.collection_date BETWEEN ? AND ?

        ORDER BY c.collection_date ASC, c.id ASC
        `,
        [from, to]
      );

      const [summaryRows] = await pool.query(
        `
        SELECT
          COUNT(*) AS total,

          COALESCE(
            SUM(CASE WHEN status = 'verified' THEN net_weight ELSE 0 END),
            0
          ) AS verified_weight,

          COALESCE(
            SUM(CASE WHEN status = 'verified' THEN estimated_value ELSE 0 END),
            0
          ) AS verified_value

        FROM collections

        WHERE collection_date BETWEEN ? AND ?
        `,
        [from, to]
      );

      const summary = summaryRows[0] || {};

      doc.font("Helvetica-Bold").fontSize(11).fillColor("#18211D").text("Summary");

      doc.moveDown(0.4);

      doc
        .font("Helvetica")
        .fontSize(9)
        .fillColor("#475467")
        .text(`Total Collections: ${formatNumber(summary.total)}`)
        .text(`Verified Net Weight: ${formatNumber(summary.verified_weight)} kg`)
        .text(
          `Verified Estimated Value: LKR ${formatNumber(summary.verified_value)}`
        );

      doc.moveDown(1);

      drawTable(doc, {
        fontSize: 7,
        rows,
        emptyMessage: "No collection records found for the selected period.",
        columns: [
          {
            label: "Date",
            x: 5,
            w: 55,
            value: (r) =>
              r.collection_date
                ? new Date(r.collection_date).toISOString().split("T")[0]
                : "-",
          },
          { label: "Collection ID", x: 60, w: 75, value: (r) => r.collection_id || "-" },
          { label: "Farmer", x: 135, w: 95, value: (r) => r.farmer_name || "-" },
          { label: "Collector", x: 230, w: 90, value: (r) => r.collector_name || "-" },
          {
            label: "Net kg",
            x: 320,
            w: 50,
            align: "right",
            value: (r) => formatNumber(r.net_weight),
          },
          {
            label: "Rate",
            x: 375,
            w: 45,
            align: "right",
            value: (r) => formatNumber(r.rate),
          },
          {
            label: "Status",
            x: 425,
            w: 70,
            value: (r) => String(r.status || "-").toUpperCase(),
          },
        ],
      });
    }

    // ======================================================
    // FARMER REPORT
    // ======================================================

    if (reportType === "farmer") {
      const [rows] = await pool.query(
        `
        SELECT
          f.farmer_id,
          f.full_name AS farmer_name,

          COUNT(c.id) AS collection_count,

          COALESCE(
            SUM(CASE WHEN c.status = 'verified' THEN c.net_weight ELSE 0 END),
            0
          ) AS total_weight,

          COALESCE(
            SUM(CASE WHEN c.status = 'verified' THEN c.estimated_value ELSE 0 END),
            0
          ) AS total_value

        FROM farmers f

        INNER JOIN collections c
          ON c.farmer_id = f.id

        WHERE c.collection_date BETWEEN ? AND ?

        GROUP BY f.id, f.farmer_id, f.full_name

        ORDER BY total_weight DESC
        `,
        [from, to]
      );

      doc
        .font("Helvetica-Bold")
        .fontSize(11)
        .fillColor("#18211D")
        .text("Farmer Collection Summary");

      doc.moveDown(0.7);

      drawTable(doc, {
        rows,
        emptyMessage: "No farmer records found for the selected period.",
        columns: [
          { label: "Farmer ID", x: 5, w: 75, value: (r) => r.farmer_id || "-" },
          { label: "Farmer", x: 80, w: 150, value: (r) => r.farmer_name || "-" },
          {
            label: "Collections",
            x: 230,
            w: 70,
            align: "right",
            value: (r) => formatNumber(r.collection_count),
          },
          {
            label: "Net kg",
            x: 305,
            w: 65,
            align: "right",
            value: (r) => formatNumber(r.total_weight),
          },
          {
            label: "Value",
            x: 375,
            w: 125,
            align: "right",
            value: (r) => `LKR ${formatNumber(r.total_value)}`,
          },
        ],
      });
    }

    // ======================================================
    // COLLECTOR PERFORMANCE REPORT
    // ======================================================

    if (reportType === "collector" || reportType === "collector-performance") {
      const [rows] = await pool.query(
        `
        SELECT
          col.collector_id,
          col.full_name AS collector_name,

          COUNT(c.id) AS collection_count,

          COALESCE(
            SUM(CASE WHEN c.status = 'verified' THEN c.net_weight ELSE 0 END),
            0
          ) AS total_weight

        FROM collectors col

        INNER JOIN collections c
          ON c.collector_id = col.id

        WHERE c.collection_date BETWEEN ? AND ?

        GROUP BY col.id, col.collector_id, col.full_name

        ORDER BY total_weight DESC
        `,
        [from, to]
      );

      doc
        .font("Helvetica-Bold")
        .fontSize(11)
        .fillColor("#18211D")
        .text("Collector Performance");

      doc.moveDown(0.7);

      drawTable(doc, {
        rows,
        emptyMessage: "No collector records found for the selected period.",
        columns: [
          { label: "Collector ID", x: 5, w: 100, value: (r) => r.collector_id || "-" },
          { label: "Collector", x: 105, w: 180, value: (r) => r.collector_name || "-" },
          {
            label: "Collections",
            x: 285,
            w: 80,
            align: "right",
            value: (r) => formatNumber(r.collection_count),
          },
          {
            label: "Verified Net kg",
            x: 370,
            w: 130,
            align: "right",
            value: (r) => formatNumber(r.total_weight),
          },
        ],
      });
    }

    // ======================================================
    // VERIFICATION REPORT
    // ======================================================

    if (reportType === "verification") {
      const [rows] = await pool.query(
        `
        SELECT status, COUNT(*) AS count
        FROM collections
        WHERE collection_date BETWEEN ? AND ?
        GROUP BY status
        ORDER BY status
        `,
        [from, to]
      );

      const counts = { verified: 0, pending: 0, rejected: 0 };

      rows.forEach((row) => {
        const status = String(row.status || "").toLowerCase();

        if (Object.prototype.hasOwnProperty.call(counts, status)) {
          counts[status] = Number(row.count || 0);
        }
      });

      const total = counts.verified + counts.pending + counts.rejected;

      doc
        .font("Helvetica-Bold")
        .fontSize(12)
        .fillColor("#18211D")
        .text("Verification Summary");

      doc.moveDown(1);

      const verificationRows = [
        ["Verified", counts.verified],
        ["Pending", counts.pending],
        ["Rejected", counts.rejected],
        ["Total", total],
      ];

      let y = doc.y;

      verificationRows.forEach(([status, count], index) => {
        const isTotal = index === verificationRows.length - 1;

        if (isTotal) {
          doc.rect(45, y, 505, 32).fill("#EDF6F0");
        }

        doc
          .font(isTotal ? "Helvetica-Bold" : "Helvetica")
          .fontSize(11)
          .fillColor("#344054")
          .text(status, 60, y + 10)
          .text(formatNumber(count), 450, y + 10, {
            width: 80,
            align: "right",
          });

        y += 42;
      });

      doc.y = y;
      doc.moveDown(1);

      doc
        .font("Helvetica")
        .fontSize(10)
        .fillColor("#667085")
        .text(
          `Verified Percentage: ${
            total > 0 ? ((counts.verified / total) * 100).toFixed(1) : "0.0"
          }%`,
          45
        );
    }

    // ======================================================
    // FOOTER ON ALL PAGES
    // ======================================================

    const range = doc.bufferedPageRange();

    for (let i = range.start; i < range.start + range.count; i++) {
      doc.switchToPage(i);

      // Stop PDFKit from creating a new page for footer text
      doc.page.margins.bottom = 0;

      doc
        .font("Helvetica")
        .fontSize(7)
        .fillColor("#98A2B3")
        .text(
          `Tea Collection Management System  •  ${title}  •  Page ${
            i + 1
          } of ${range.count}`,
          45,
          805,
          { width: 505, align: "center" }
        );
    }

    // ======================================================
    // SAVE TO RECENT REPORTS (before the PDF finishes)
    // ======================================================

    try {
      await pool.query(
        `
        INSERT INTO generated_reports
          (report_name, report_type, from_date, to_date)
        VALUES (?, ?, ?, ?)
        `,
        [
          title,
          reportType === "collector" ? "collector-performance" : reportType,
          from,
          to,
        ]
      );
    } catch (logError) {
      console.error("SAVE RECENT REPORT ERROR:", logError);
    }

    // FINALIZE PDF

    doc.end();
  } catch (error) {
    console.error("GENERATE PDF REPORT ERROR:", error);

    if (!res.headersSent) {
      return res.status(500).json({
        success: false,
        message: error.message || "Failed to generate PDF report",
      });
    }

    res.end();
  }
};