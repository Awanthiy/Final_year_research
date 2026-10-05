import {
  Users,
  UserRound,
  Scale,
  BadgeCheck,
  ArrowUpRight,
  ArrowDownRight,
  ChevronRight,
  Eye,
  FileText,
  Clock3,
  ShieldCheck,
  RefreshCw,
} from "lucide-react";

import { useEffect, useMemo, useState } from "react";

import {
  ResponsiveContainer,
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  PieChart,
  Pie,
  Cell,
} from "recharts";

import { useNavigate } from "react-router-dom";

/* =========================================================
   API
========================================================= */

const API_BASE_URL = "https://final-year-research-rust.vercel.app";

/* =========================================================
   AUTH TOKEN
========================================================= */

const getToken = () =>
  localStorage.getItem("token") ||
  localStorage.getItem("authToken") ||
  localStorage.getItem("accessToken") ||
  sessionStorage.getItem("token") ||
  sessionStorage.getItem("authToken") ||
  sessionStorage.getItem("accessToken");

/* =========================================================
   NUMBER FORMAT
========================================================= */

const formatNumber = (value, decimals = 1) => {
  const number = Number(value || 0);

  return number.toLocaleString("en-US", {
    minimumFractionDigits: decimals,
    maximumFractionDigits: decimals,
  });
};

/* =========================================================
   DATE HELPERS
========================================================= */

const getDateKey = (dateValue) => {
  if (!dateValue) return "";

  const date = new Date(dateValue);

  if (Number.isNaN(date.getTime())) {
    return String(dateValue).slice(0, 10);
  }

  return date.toISOString().slice(0, 10);
};

const formatDate = (dateValue) => {
  if (!dateValue) return "-";

  const date = new Date(dateValue);

  if (Number.isNaN(date.getTime())) {
    return String(dateValue);
  }

  return date.toLocaleDateString("en-GB", {
    day: "2-digit",
    month: "short",
    year: "numeric",
  });
};

const formatTime = (dateValue) => {
  if (!dateValue) return "-";

  const date = new Date(dateValue);

  if (Number.isNaN(date.getTime())) return "-";

  return date.toLocaleTimeString("en-US", {
    hour: "2-digit",
    minute: "2-digit",
  });
};

/* =========================================================
   STATUS NORMALIZER
========================================================= */

const normalizeStatus = (status) => {
  if (!status) return "Pending";

  const value = String(status).toLowerCase();

  if (value === "verified" || value === "approved") return "Verified";
  if (value === "rejected") return "Rejected";

  return "Pending";
};

/* =========================================================
   KPI CARD
========================================================= */

const StatCard = ({
  title,
  value,
  icon: Icon,
  change,
  positive = true,
  warning = false,
}) => (
  <div className="min-w-0 rounded-2xl border border-[#E7ECE9] bg-white p-3.5 shadow-[0_1px_3px_rgba(16,24,40,0.03)] sm:p-5">
    <div className="flex items-start justify-between gap-2">
      <div className="min-w-0">
        <p className="truncate text-[10px] font-medium text-[#667085] sm:text-[11px]">
          {title}
        </p>

        <h3 className="mt-1.5 truncate text-[19px] font-bold tracking-[-0.03em] text-[#18211D] sm:mt-2 sm:text-[24px]">
          {value}
        </h3>
      </div>

      <div
        className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-xl sm:h-10 sm:w-10 ${
          warning
            ? "bg-[#FFF4E5] text-[#D97706]"
            : "bg-[#EDF6F0] text-[#0B6B2D]"
        }`}
      >
        <Icon size={16} strokeWidth={2} />
      </div>
    </div>

    {change && (
      <div className="mt-3 flex items-center gap-1 sm:mt-4 sm:gap-1.5">
        {positive ? (
          <ArrowUpRight size={12} className="shrink-0 text-[#16803C]" />
        ) : (
          <ArrowDownRight size={12} className="shrink-0 text-[#D97706]" />
        )}

        <span
          className={`truncate text-[9px] font-semibold ${
            positive ? "text-[#16803C]" : "text-[#D97706]"
          }`}
        >
          {change}
        </span>
      </div>
    )}
  </div>
);

/* =========================================================
   STATUS BADGE
========================================================= */

const StatusBadge = ({ status }) => {
  const styles = {
    Verified: "bg-[#EDF8F0] text-[#0B6B2D]",
    Pending: "bg-[#FFF4E5] text-[#B76E00]",
    Rejected: "bg-[#FDECEC] text-[#C83E3E]",
  };

  return (
    <span
      className={`inline-flex shrink-0 rounded-full px-2.5 py-1 text-[9px] font-semibold ${
        styles[status] || "bg-[#F2F4F7] text-[#667085]"
      }`}
    >
      {status}
    </span>
  );
};

/* =========================================================
   TOOLTIP
========================================================= */

const CustomTooltip = ({ active, payload, label }) => {
  if (!active || !payload?.length) return null;

  return (
    <div className="rounded-xl border border-[#E7ECE9] bg-white px-3 py-2 shadow-lg">
      <p className="text-[9px] text-[#667085]">{label}</p>

      <p className="mt-0.5 text-[11px] font-bold text-[#0B6B2D]">
        {formatNumber(payload[0].value)} kg
      </p>
    </div>
  );
};

/* =========================================================
   DASHBOARD
========================================================= */

const Dashboard = () => {
  const navigate = useNavigate();

  const [collections, setCollections] = useState([]);
  const [pendingCollections, setPendingCollections] = useState([]);

  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);

  const [error, setError] = useState("");

  /* =======================================================
     FETCH HELPERS
  ======================================================= */

  const authHeaders = () => {
    const token = getToken();

    return {
      "Content-Type": "application/json",
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    };
  };

  const fetchCollections = async () => {
    const response = await fetch(`${API_BASE_URL}/api/collections/admin/all`, {
      method: "GET",
      headers: authHeaders(),
    });

    const data = await response.json();

    if (!response.ok) {
      throw new Error(data.message || "Failed to load collections");
    }

    setCollections(Array.isArray(data.collections) ? data.collections : []);
  };

  const fetchPendingCollections = async () => {
    const response = await fetch(
      `${API_BASE_URL}/api/collections/admin/pending`,
      {
        method: "GET",
        headers: authHeaders(),
      }
    );

    const data = await response.json();

    if (!response.ok) {
      throw new Error(data.message || "Failed to load pending collections");
    }

    setPendingCollections(
      Array.isArray(data.collections) ? data.collections : []
    );
  };

  /* =======================================================
     LOAD DASHBOARD
  ======================================================= */

  const loadDashboard = async (showLoader = true) => {
    try {
      if (showLoader) {
        setLoading(true);
      } else {
        setRefreshing(true);
      }

      setError("");

      await Promise.all([fetchCollections(), fetchPendingCollections()]);
    } catch (err) {
      console.error("Dashboard loading error:", err);
      setError(err.message || "Failed to load dashboard data");
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  };

  useEffect(() => {
    loadDashboard(true);
  }, []);

  /* =======================================================
     DERIVED DATA
  ======================================================= */

  const totalFarmers = useMemo(() => {
    const ids = new Set();

    collections.forEach((item) => {
      if (item.farmer_id) ids.add(String(item.farmer_id));
    });

    return ids.size;
  }, [collections]);

  const activeCollectors = useMemo(() => {
    const ids = new Set();

    collections.forEach((item) => {
      if (item.collector_id) ids.add(String(item.collector_id));
    });

    return ids.size;
  }, [collections]);

  const todayKey = useMemo(() => getDateKey(new Date()), []);

  const todayNetWeight = useMemo(
    () =>
      collections
        .filter((item) => getDateKey(item.collection_date) === todayKey)
        .reduce((total, item) => total + Number(item.net_weight || 0), 0),
    [collections, todayKey]
  );

  const yesterdayNetWeight = useMemo(() => {
    const yesterday = new Date();
    yesterday.setDate(yesterday.getDate() - 1);

    const yesterdayKey = getDateKey(yesterday);

    return collections
      .filter((item) => getDateKey(item.collection_date) === yesterdayKey)
      .reduce((total, item) => total + Number(item.net_weight || 0), 0);
  }, [collections]);

  const weightChange = useMemo(() => {
    if (yesterdayNetWeight === 0) {
      return todayNetWeight > 0 ? "+100% from yesterday" : "No change";
    }

    const percentage =
      ((todayNetWeight - yesterdayNetWeight) / yesterdayNetWeight) * 100;

    const rounded = Math.abs(percentage).toFixed(1);

    return percentage >= 0
      ? `+${rounded}% from yesterday`
      : `-${rounded}% from yesterday`;
  }, [todayNetWeight, yesterdayNetWeight]);

  const pendingCount = pendingCollections.length;

  const statusCounts = useMemo(() => {
    let verified = 0;
    let pending = 0;
    let rejected = 0;

    collections.forEach((item) => {
      const status = normalizeStatus(item.status);

      if (status === "Verified") verified++;
      else if (status === "Rejected") rejected++;
      else pending++;
    });

    return { verified, pending, rejected };
  }, [collections]);

  const statusData = useMemo(() => {
    const total = collections.length;

    const percent = (count) =>
      total === 0 ? 0 : Math.round((count / total) * 100);

    return [
      {
        name: "Verified",
        value: percent(statusCounts.verified),
        color: "#0B6B2D",
      },
      {
        name: "Pending",
        value: percent(statusCounts.pending),
        color: "#F59E0B",
      },
      {
        name: "Rejected",
        value: percent(statusCounts.rejected),
        color: "#E05252",
      },
    ];
  }, [collections.length, statusCounts]);

  /* Last 7 calendar days */

  const trendData = useMemo(() => {
    const result = [];

    for (let i = 6; i >= 0; i--) {
      const date = new Date();

      date.setHours(0, 0, 0, 0);
      date.setDate(date.getDate() - i);

      const key = getDateKey(date);

      const weight = collections
        .filter((item) => getDateKey(item.collection_date) === key)
        .reduce((total, item) => total + Number(item.net_weight || 0), 0);

      result.push({
        day: date.toLocaleDateString("en-GB", {
          day: "2-digit",
          month: "short",
        }),
        weight,
      });
    }

    return result;
  }, [collections]);

  const recentCollections = useMemo(
    () =>
      [...collections]
        .sort((a, b) => {
          const dateA = new Date(a.collection_date).getTime();
          const dateB = new Date(b.collection_date).getTime();

          if (dateB !== dateA) return dateB - dateA;

          return Number(b.id || 0) - Number(a.id || 0);
        })
        .slice(0, 5),
    [collections]
  );

  const pendingPreview = useMemo(
    () =>
      pendingCollections.slice(0, 3).map((item) => ({
        ...item,
        displayStatus: normalizeStatus(item.status),
      })),
    [pendingCollections]
  );

  /* =======================================================
     REPORT
  ======================================================= */

  const handleGenerateReport = () => {
    const reportWindow = window.open("", "_blank", "width=1100,height=800");

    if (!reportWindow) {
      alert("Please allow pop-ups for this website to generate the report.");
      return;
    }

    // Escape values before inserting database content into the report HTML.
    const escapeHtml = (value) =>
      String(value ?? "-").replace(/[&<>"']/g, (character) => {
        const entities = {
          "&": "&amp;",
          "<": "&lt;",
          ">": "&gt;",
          '"': "&quot;",
          "'": "&#39;",
        };

        return entities[character];
      });

    const generatedDate = new Date().toLocaleString("en-GB", {
      day: "2-digit",
      month: "long",
      year: "numeric",
      hour: "2-digit",
      minute: "2-digit",
    });

    const totalCollections = collections.length;

    const totalNetWeight = collections.reduce(
      (total, item) => total + Number(item.net_weight || 0),
      0
    );

    const verifiedCount = collections.filter(
      (item) => normalizeStatus(item.status) === "Verified"
    ).length;

    const pendingCountReport = collections.filter(
      (item) => normalizeStatus(item.status) === "Pending"
    ).length;

    const rejectedCount = collections.filter(
      (item) => normalizeStatus(item.status) === "Rejected"
    ).length;

    const collectionRows = [...collections]
      .sort((a, b) => {
        const dateA = new Date(a.collection_date || 0).getTime();
        const dateB = new Date(b.collection_date || 0).getTime();
        return dateB - dateA;
      })
      .map((item) => {
        const status = normalizeStatus(item.status);

        return `
          <tr>
            <td>${escapeHtml(item.collection_id || `COL-${item.id || "-"}`)}</td>
            <td>${escapeHtml(item.farmer_name || "-")}</td>
            <td>${escapeHtml(item.collector_name || "-")}</td>
            <td class="numeric">${escapeHtml(formatNumber(item.net_weight))} kg</td>
            <td>${escapeHtml(formatDate(item.collection_date))}</td>
            <td><span class="status status-${status.toLowerCase()}">${escapeHtml(status)}</span></td>
          </tr>
        `;
      })
      .join("");

    const emptyRows = `
      <tr>
        <td colspan="6" class="empty">No collection records are available.</td>
      </tr>
    `;

    reportWindow.document.open();
    reportWindow.document.write(`
      <!DOCTYPE html>
      <html lang="en">
        <head>
          <meta charset="UTF-8" />
          <meta name="viewport" content="width=device-width, initial-scale=1.0" />
          <title>Tea Leaf Collection Administrative Report</title>
          <style>
            * { box-sizing: border-box; }

            body {
              margin: 0;
              padding: 28px;
              background: #f3f6f4;
              color: #17211c;
              font-family: Arial, Helvetica, sans-serif;
              font-size: 12px;
              line-height: 1.45;
            }

            .report {
              max-width: 1120px;
              margin: 0 auto;
              padding: 34px;
              background: #fff;
              border: 1px solid #e1e8e3;
            }

            .header {
              padding-bottom: 20px;
              border-bottom: 3px solid #0b6b2d;
            }

            .eyebrow {
              margin: 0 0 7px;
              color: #0b6b2d;
              font-size: 10px;
              font-weight: 700;
              letter-spacing: 1.5px;
              text-transform: uppercase;
            }

            h1 {
              margin: 0;
              color: #0b6b2d;
              font-size: 25px;
              line-height: 1.25;
            }

            .subtitle { margin-top: 7px; color: #667085; font-size: 13px; }
            .generated { margin-top: 10px; color: #667085; font-size: 10px; }

            .section-title {
              margin: 25px 0 12px;
              font-size: 16px;
              color: #17211c;
            }

            .summary-grid {
              display: grid;
              grid-template-columns: repeat(4, minmax(0, 1fr));
              gap: 10px;
            }

            .summary-card {
              min-width: 0;
              padding: 14px;
              border: 1px solid #dce7df;
              border-radius: 8px;
              background: #fbfdfb;
            }

            .summary-label { color: #667085; font-size: 10px; }

            .summary-value {
              margin-top: 6px;
              color: #0b6b2d;
              font-size: 21px;
              font-weight: 700;
              overflow-wrap: anywhere;
            }

            .status-grid {
              display: grid;
              grid-template-columns: repeat(3, minmax(0, 1fr));
              gap: 10px;
            }

            .status-card {
              padding: 13px 15px;
              border: 1px solid #dce7df;
              border-radius: 8px;
            }

            .status-label { color: #667085; font-size: 10px; }
            .status-value { margin-top: 5px; font-size: 20px; font-weight: 700; }

            .verified-value { color: #0b6b2d; }
            .pending-value { color: #b76e00; }
            .rejected-value { color: #c83e3e; }

            .table-wrap { width: 100%; margin-top: 12px; }

            table {
              width: 100%;
              border-collapse: collapse;
              table-layout: fixed;
            }

            thead { display: table-header-group; }

            th {
              padding: 10px 8px;
              background: #f0f7f2;
              color: #475467;
              border: 1px solid #dce7df;
              font-size: 9px;
              text-align: left;
              overflow-wrap: anywhere;
            }

            td {
              padding: 9px 8px;
              border: 1px solid #e7ede9;
              color: #344054;
              font-size: 9px;
              overflow-wrap: anywhere;
              vertical-align: top;
            }

            tbody tr:nth-child(even) { background: #fafcfb; }

            .numeric { text-align: right; white-space: nowrap; }

            .status {
              display: inline-block;
              padding: 3px 6px;
              border-radius: 12px;
              font-size: 8px;
              font-weight: 700;
              white-space: nowrap;
            }

            .status-verified { background: #e5f2e9; color: #0b6b2d; }
            .status-pending { background: #fff4e5; color: #b76e00; }
            .status-rejected { background: #fdecec; color: #c83e3e; }

            .empty { padding: 22px; color: #667085; text-align: center; }

            .footer {
              margin-top: 28px;
              padding-top: 12px;
              border-top: 1px solid #dce7df;
              color: #667085;
              font-size: 9px;
              text-align: center;
            }

            .print-actions {
              display: flex;
              justify-content: flex-end;
              gap: 8px;
              max-width: 1120px;
              margin: 0 auto 12px;
            }

            .print-actions button {
              padding: 9px 14px;
              border: 0;
              border-radius: 6px;
              background: #0b6b2d;
              color: #fff;
              font-weight: 700;
              cursor: pointer;
            }

            .print-actions .close-button { background: #667085; }

            @page { size: A4 landscape; margin: 12mm; }

            @media print {
              body {
                padding: 0;
                background: #fff;
                print-color-adjust: exact;
                -webkit-print-color-adjust: exact;
              }

              .report { max-width: none; padding: 0; border: 0; }
              .print-actions { display: none; }
              .section-title { break-after: avoid; }
              .summary-card, .status-card { break-inside: avoid; }
              tr { break-inside: avoid; }
            }

            @media screen and (max-width: 700px) {
              body { padding: 12px; }
              .report { padding: 18px; }
              .summary-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
              .status-grid { grid-template-columns: 1fr; }
              .table-wrap { overflow-x: auto; }
              table { min-width: 640px; }
              h1 { font-size: 20px; }
            }
          </style>
        </head>

        <body>
          <div class="print-actions">
            <button type="button" onclick="window.print()">Print / Save as PDF</button>
            <button type="button" class="close-button" onclick="window.close()">Close</button>
          </div>

          <main class="report">
            <header class="header">
              <p class="eyebrow">Administrative Report</p>
              <h1>Digital Tea Leaf Collection Management System</h1>
              <div class="subtitle">Collection Summary and Collection Records</div>
              <div class="generated">Generated on: ${escapeHtml(generatedDate)}</div>
            </header>

            <section>
              <h2 class="section-title">Report Summary</h2>
              <div class="summary-grid">
                <div class="summary-card">
                  <div class="summary-label">Total Farmers in Collection Records</div>
                  <div class="summary-value">${escapeHtml(totalFarmers)}</div>
                </div>
                <div class="summary-card">
                  <div class="summary-label">Active Collectors in Collection Records</div>
                  <div class="summary-value">${escapeHtml(activeCollectors)}</div>
                </div>
                <div class="summary-card">
                  <div class="summary-label">Total Collections</div>
                  <div class="summary-value">${escapeHtml(totalCollections)}</div>
                </div>
                <div class="summary-card">
                  <div class="summary-label">Total Net Weight</div>
                  <div class="summary-value">${escapeHtml(formatNumber(totalNetWeight))} kg</div>
                </div>
              </div>
            </section>

            <section>
              <h2 class="section-title">Collection Status</h2>
              <div class="status-grid">
                <div class="status-card">
                  <div class="status-label">Verified Collections</div>
                  <div class="status-value verified-value">${escapeHtml(verifiedCount)}</div>
                </div>
                <div class="status-card">
                  <div class="status-label">Pending Collections</div>
                  <div class="status-value pending-value">${escapeHtml(pendingCountReport)}</div>
                </div>
                <div class="status-card">
                  <div class="status-label">Rejected Collections</div>
                  <div class="status-value rejected-value">${escapeHtml(rejectedCount)}</div>
                </div>
              </div>
            </section>

            <section>
              <h2 class="section-title">Collection Records (${escapeHtml(totalCollections)})</h2>
              <div class="table-wrap">
                <table>
                  <thead>
                    <tr>
                      <th style="width: 18%">Collection ID</th>
                      <th style="width: 18%">Farmer</th>
                      <th style="width: 18%">Collector</th>
                      <th style="width: 13%">Net Weight</th>
                      <th style="width: 15%">Date</th>
                      <th style="width: 18%">Status</th>
                    </tr>
                  </thead>
                  <tbody>
                    ${collectionRows || emptyRows}
                  </tbody>
                </table>
              </div>
            </section>

            <footer class="footer">
              Digital Tea Leaf Collection Management System · Administrative Report
            </footer>
          </main>
        </body>
      </html>
    `);
    reportWindow.document.close();
    reportWindow.focus();
  };

  /* =======================================================
     LOADING
  ======================================================= */

  if (loading) {
    return (
      <div className="flex min-h-[400px] w-full items-center justify-center">
        <div className="flex flex-col items-center gap-3">
          <div className="h-8 w-8 animate-spin rounded-full border-2 border-[#DDE7E0] border-t-[#0B6B2D]" />

          <p className="text-[10px] font-medium text-[#667085]">
            Loading dashboard...
          </p>
        </div>
      </div>
    );
  }

  /* =======================================================
     DASHBOARD UI
  ======================================================= */

  return (
    <div className="w-full min-w-0">
      {/* HEADER ACTIONS */}

      <div className="mb-4 flex gap-2 sm:mb-5 sm:justify-end">
        <button
          type="button"
          onClick={() => loadDashboard(false)}
          disabled={refreshing}
          className="flex flex-1 items-center justify-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-4 py-2.5 text-[11px] font-semibold text-[#475467] transition hover:bg-[#F8FAF9] disabled:opacity-50 sm:flex-none"
        >
          <RefreshCw size={14} className={refreshing ? "animate-spin" : ""} />
          Refresh
        </button>

        <button
          type="button"
          onClick={handleGenerateReport}
          className="flex flex-1 items-center justify-center gap-2 rounded-xl bg-[#0B6B2D] px-4 py-2.5 text-[11px] font-semibold text-white transition hover:bg-[#095A26] sm:flex-none"
        >
          <FileText size={14} />
          Generate Report
        </button>
      </div>

      {/* ERROR */}

      {error && (
        <div className="mb-4 flex items-center justify-between gap-4 rounded-xl border border-[#F7C5C1] bg-[#FFF4F3] px-4 py-3 sm:mb-5">
          <p className="min-w-0 break-words text-[10px] font-semibold text-[#B42318]">
            {error}
          </p>

          <button
            type="button"
            onClick={() => loadDashboard(false)}
            className="shrink-0 text-[10px] font-semibold text-[#B42318] underline"
          >
            Retry
          </button>
        </div>
      )}

      {/* KPI CARDS */}

      <section className="grid grid-cols-2 gap-3 sm:gap-4 xl:grid-cols-4">
        <StatCard
          title="Total Farmers"
          value={totalFarmers.toLocaleString()}
          icon={Users}
          change="From collection records"
        />

        <StatCard
          title="Active Collectors"
          value={activeCollectors.toLocaleString()}
          icon={UserRound}
          change="Collectors with records"
        />

        <StatCard
          title="Today's Net Weight"
          value={`${formatNumber(todayNetWeight)} kg`}
          icon={Scale}
          change={weightChange}
          positive={todayNetWeight >= yesterdayNetWeight}
        />

        <StatCard
          title="Pending Verifications"
          value={pendingCount.toLocaleString()}
          icon={BadgeCheck}
          change={
            pendingCount === 0
              ? "All collections reviewed"
              : "Require admin review"
          }
          positive={false}
          warning
        />
      </section>

      {/* COLLECTION TREND + STATUS */}

      <section className="mt-4 grid grid-cols-1 gap-4 sm:mt-5 sm:gap-5 xl:grid-cols-[1.55fr_0.75fr]">
        {/* TREND */}

        <div className="min-w-0 rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)] sm:p-5">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div>
              <h2 className="text-[14px] font-bold text-[#18211D]">
                Collection Trend
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Daily net tea leaf collection
              </p>
            </div>

            <span className="rounded-lg border border-[#E7ECE9] bg-white px-2.5 py-1.5 text-[9px] font-medium text-[#475467]">
              Last 7 Days
            </span>
          </div>

          <div className="mt-4">
            <p className="mb-2 text-[9px] font-medium text-[#98A2B3]">
              Net Weight (kg)
            </p>

            <div className="h-[210px] w-full sm:h-[250px]">
              <ResponsiveContainer width="100%" height="100%">
                <LineChart
                  data={trendData}
                  margin={{ top: 8, right: 8, left: -22, bottom: 4 }}
                >
                  <CartesianGrid
                    stroke="#EDF1EE"
                    strokeDasharray="3 3"
                    vertical={false}
                  />

                  <XAxis
                    dataKey="day"
                    axisLine={false}
                    tickLine={false}
                    tick={{ fill: "#98A2B3", fontSize: 9 }}
                    interval="preserveStartEnd"
                    minTickGap={12}
                    dy={8}
                  />

                  <YAxis
                    axisLine={false}
                    tickLine={false}
                    tick={{ fill: "#98A2B3", fontSize: 9 }}
                    tickFormatter={(value) =>
                      value >= 1000 ? `${(value / 1000).toFixed(1)}k` : value
                    }
                  />

                  <Tooltip
                    content={<CustomTooltip />}
                    cursor={{ stroke: "#DDE7E0", strokeWidth: 1 }}
                  />

                  <Line
                    type="monotone"
                    dataKey="weight"
                    stroke="#0B6B2D"
                    strokeWidth={2.5}
                    activeDot={{
                      r: 5,
                      fill: "#0B6B2D",
                      stroke: "#FFFFFF",
                      strokeWidth: 2,
                    }}
                    dot={{
                      r: 3,
                      fill: "#FFFFFF",
                      stroke: "#0B6B2D",
                      strokeWidth: 2,
                    }}
                  />
                </LineChart>
              </ResponsiveContainer>
            </div>
          </div>
        </div>

        {/* STATUS */}

        <div className="min-w-0 rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)] sm:p-5">
          <h2 className="text-[14px] font-bold text-[#18211D]">
            Collection Status
          </h2>

          <p className="mt-1 text-[9px] text-[#667085]">
            Overall verification overview
          </p>

          <div className="relative mx-auto mt-3 h-[180px] max-w-[320px] sm:h-[200px]">
            <ResponsiveContainer width="100%" height="100%">
              <PieChart>
                <Pie
                  data={statusData}
                  dataKey="value"
                  nameKey="name"
                  cx="50%"
                  cy="50%"
                  innerRadius={56}
                  outerRadius={78}
                  paddingAngle={3}
                  stroke="none"
                >
                  {statusData.map((item) => (
                    <Cell key={item.name} fill={item.color} />
                  ))}
                </Pie>
              </PieChart>
            </ResponsiveContainer>

            <div className="pointer-events-none absolute inset-0 flex items-center justify-center">
              <div className="text-center">
                <p className="text-[22px] font-bold text-[#18211D]">
                  {collections.length}
                </p>

                <p className="text-[9px] text-[#667085]">Collections</p>
              </div>
            </div>
          </div>

          <div className="mt-2 space-y-2.5">
            {statusData.map((item) => (
              <div
                key={item.name}
                className="flex items-center justify-between"
              >
                <div className="flex items-center gap-2">
                  <span
                    className="h-2.5 w-2.5 rounded-full"
                    style={{ backgroundColor: item.color }}
                  />

                  <span className="text-[10px] text-[#667085]">
                    {item.name}
                  </span>
                </div>

                <span className="text-[10px] font-bold text-[#18211D]">
                  {item.value}%
                </span>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* PENDING VERIFICATIONS */}

      <section className="mt-4 sm:mt-5">
        <div className="rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)] sm:p-5">
          <div className="flex items-center justify-between gap-3">
            <div className="min-w-0">
              <h2 className="text-[14px] font-bold text-[#18211D]">
                Pending Verifications
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Collection records requiring admin review
              </p>
            </div>

            <button
              type="button"
              onClick={() => navigate("/verifications")}
              className="flex shrink-0 items-center gap-1 text-[10px] font-semibold text-[#0B6B2D]"
            >
              View All
              <ChevronRight size={13} />
            </button>
          </div>

          {pendingPreview.length === 0 ? (
            <div className="mt-4 flex flex-col items-center justify-center rounded-xl border border-dashed border-[#DDE7E0] bg-[#FAFCFA] px-4 py-8 text-center">
              <div className="flex h-10 w-10 items-center justify-center rounded-full bg-[#EDF6F0] text-[#0B6B2D]">
                <ShieldCheck size={18} />
              </div>

              <p className="mt-3 text-[11px] font-semibold text-[#18211D]">
                No Pending Verifications
              </p>

              <p className="mt-1 text-[9px] text-[#98A2B3]">
                All collection records have been reviewed.
              </p>
            </div>
          ) : (
            <>
              <div className="mt-3 divide-y divide-[#EEF1EF]">
                {pendingPreview.map((record) => (
                  <div
                    key={record.id || record.collection_id}
                    className="flex flex-col gap-3 py-3.5 md:flex-row md:items-center md:gap-4"
                  >
                    {/* IDENTITY */}

                    <div className="flex min-w-0 items-center gap-3 md:min-w-[180px] md:flex-1">
                      <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-[#FFF4E5] text-[#D97706]">
                        <Clock3 size={16} />
                      </div>

                      <div className="min-w-0 flex-1">
                        <p className="truncate text-[11px] font-bold text-[#18211D]">
                          {record.farmer_name || "-"}
                        </p>

                        <p className="mt-0.5 truncate text-[9px] text-[#98A2B3]">
                          {record.collection_id || `Collection #${record.id}`}
                        </p>
                      </div>

                      {/* mobile-only badge */}
                      <div className="md:hidden">
                        <StatusBadge status={record.displayStatus} />
                      </div>
                    </div>

                    {/* DETAILS */}

                    <div className="grid grid-cols-3 gap-3 md:flex md:items-center md:gap-6">
                      <div className="min-w-0 md:min-w-[120px]">
                        <p className="text-[9px] text-[#98A2B3]">Collector</p>

                        <p className="mt-0.5 truncate text-[10px] font-medium text-[#475467]">
                          {record.collector_name || "-"}
                        </p>
                      </div>

                      <div className="min-w-0 md:min-w-[90px]">
                        <p className="text-[9px] text-[#98A2B3]">Net Weight</p>

                        <p className="mt-0.5 truncate text-[10px] font-bold text-[#0B6B2D]">
                          {formatNumber(record.net_weight)} kg
                        </p>
                      </div>

                      <div className="min-w-0 md:min-w-[90px]">
                        <p className="text-[9px] text-[#98A2B3]">Date</p>

                        <p className="mt-0.5 truncate text-[10px] font-medium text-[#475467]">
                          {formatDate(record.collection_date)}
                        </p>
                      </div>
                    </div>

                    {/* ACTIONS */}

                    <div className="flex items-center gap-3 md:justify-end">
                      <div className="hidden md:block">
                        <StatusBadge status={record.displayStatus} />
                      </div>

                      <button
                        type="button"
                        onClick={() => navigate(`/verifications/${record.id}`)}
                        className="flex h-8 w-full items-center justify-center gap-1.5 rounded-lg border border-[#E7ECE9] text-[10px] font-semibold text-[#667085] transition hover:border-[#BFD8C6] hover:bg-[#EDF6F0] hover:text-[#0B6B2D] md:w-8"
                        aria-label="View verification"
                      >
                        <Eye size={14} />
                        <span className="md:hidden">Review</span>
                      </button>
                    </div>
                  </div>
                ))}
              </div>

              <button
                type="button"
                onClick={() => navigate("/verifications")}
                className="mt-2 flex w-full items-center justify-center gap-2 rounded-xl border border-[#BFD8C6] bg-[#F4F9F5] py-2.5 text-[10px] font-semibold text-[#0B6B2D] transition hover:bg-[#EDF6F0]"
              >
                <ShieldCheck size={14} />
                Review All Pending Verifications
              </button>
            </>
          )}
        </div>
      </section>

      {/* RECENT COLLECTIONS */}

      <section className="mt-4 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)] sm:mt-5">
        <div className="flex items-center justify-between gap-3 border-b border-[#EEF1EF] px-4 py-4 sm:px-5">
          <div className="min-w-0">
            <h2 className="text-[14px] font-bold text-[#18211D]">
              Recent Collections
            </h2>

            <p className="mt-1 text-[9px] text-[#667085]">
              Latest tea collection records
            </p>
          </div>

          <button
            type="button"
            onClick={() => navigate("/collections")}
            className="flex shrink-0 items-center gap-1 text-[10px] font-semibold text-[#0B6B2D]"
          >
            View All
            <ChevronRight size={13} />
          </button>
        </div>

        {recentCollections.length === 0 ? (
          <div className="flex flex-col items-center justify-center px-4 py-10 text-center">
            <Scale size={26} className="text-[#98A2B3]" />

            <p className="mt-3 text-[11px] font-semibold text-[#475467]">
              No collections found
            </p>

            <p className="mt-1 text-[9px] text-[#98A2B3]">
              Collection records will appear here.
            </p>
          </div>
        ) : (
          <>
            {/* MOBILE: CARD LIST */}

            <div className="divide-y divide-[#F0F2F1] md:hidden">
              {recentCollections.map((item) => {
                const status = normalizeStatus(item.status);

                return (
                  <div key={item.id || item.collection_id} className="px-4 py-3.5">
                    <div className="flex items-start justify-between gap-3">
                      <div className="min-w-0">
                        <p className="truncate text-[11px] font-semibold text-[#18211D]">
                          {item.farmer_name || "-"}
                        </p>

                        <p className="mt-0.5 truncate text-[9px] text-[#98A2B3]">
                          {item.collection_id || `COL-${item.id}`}
                        </p>
                      </div>

                      <StatusBadge status={status} />
                    </div>

                    <div className="mt-3 grid grid-cols-3 gap-3">
                      <div className="min-w-0">
                        <p className="text-[9px] text-[#98A2B3]">Collector</p>

                        <p className="mt-0.5 truncate text-[10px] text-[#667085]">
                          {item.collector_name || "-"}
                        </p>
                      </div>

                      <div className="min-w-0">
                        <p className="text-[9px] text-[#98A2B3]">Net Weight</p>

                        <p className="mt-0.5 truncate text-[10px] font-bold text-[#0B6B2D]">
                          {formatNumber(item.net_weight)} kg
                        </p>
                      </div>

                      <div className="min-w-0">
                        <p className="text-[9px] text-[#98A2B3]">Date</p>

                        <p className="mt-0.5 truncate text-[10px] text-[#475467]">
                          {formatDate(item.collection_date)}
                        </p>
                      </div>
                    </div>

                    <button
                      type="button"
                      onClick={() => navigate(`/collections/${item.id}`)}
                      className="mt-3 flex h-8 w-full items-center justify-center gap-1.5 rounded-lg border border-[#E7ECE9] text-[10px] font-semibold text-[#0B6B2D] transition hover:bg-[#EDF6F0]"
                    >
                      <Eye size={14} />
                      View
                    </button>
                  </div>
                );
              })}
            </div>

            {/* DESKTOP / TABLET: TABLE */}

            <div className="hidden overflow-x-auto md:block">
              <table className="w-full min-w-[820px] border-collapse">
                <thead>
                  <tr className="bg-[#FAFBFA]">
                    {[
                      "Collection ID",
                      "Farmer",
                      "Collector",
                      "Net Weight",
                      "Date & Time",
                      "Status",
                      "Action",
                    ].map((heading) => (
                      <th
                        key={heading}
                        className="border-b border-[#EEF1EF] px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]"
                      >
                        {heading}
                      </th>
                    ))}
                  </tr>
                </thead>

                <tbody>
                  {recentCollections.map((item) => {
                    const status = normalizeStatus(item.status);

                    return (
                      <tr
                        key={item.id || item.collection_id}
                        className="transition hover:bg-[#FBFCFB]"
                      >
                        <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] font-semibold text-[#0B6B2D]">
                          {item.collection_id || `COL-${item.id}`}
                        </td>

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                          <p className="whitespace-nowrap text-[11px] font-semibold text-[#18211D]">
                            {item.farmer_name || "-"}
                          </p>

                          <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                            {item.farmer_id || ""}
                          </p>
                        </td>

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                          <p className="whitespace-nowrap text-[10px] text-[#667085]">
                            {item.collector_name || "-"}
                          </p>

                          {item.collector_id && (
                            <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                              {item.collector_id}
                            </p>
                          )}
                        </td>

                        <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] font-bold text-[#0B6B2D]">
                          {formatNumber(item.net_weight)} kg
                        </td>

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                          <p className="whitespace-nowrap text-[10px] font-medium text-[#475467]">
                            {formatDate(item.collection_date)}
                          </p>

                          <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                            {formatTime(item.collection_date)}
                          </p>
                        </td>

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                          <StatusBadge status={status} />
                        </td>

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                          <button
                            type="button"
                            title="View Collection"
                            onClick={() => navigate(`/collections/${item.id}`)}
                            className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#667085] transition hover:border-[#BFD8C6] hover:bg-[#EDF6F0] hover:text-[#0B6B2D]"
                          >
                            <Eye size={14} />
                          </button>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          </>
        )}

        {/* FOOTER */}

        <div className="flex flex-wrap items-center justify-between gap-3 px-4 py-4 sm:px-5">
          <p className="text-[9px] text-[#98A2B3]">
            Showing {Math.min(recentCollections.length, 5)} of{" "}
            {collections.length} collections
          </p>

          <button
            type="button"
            onClick={() => navigate("/collections")}
            className="flex items-center gap-1 rounded-lg border border-[#E7ECE9] px-3 py-2 text-[9px] font-semibold text-[#667085] transition hover:bg-[#F8FAF9]"
          >
            View All Collections
            <ChevronRight size={13} />
          </button>
        </div>
      </section>
    </div>
  );
};

export default Dashboard;