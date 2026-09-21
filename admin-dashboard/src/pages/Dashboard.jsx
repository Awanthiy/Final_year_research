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

const getToken = () => {
  return (
    localStorage.getItem("token") ||
    localStorage.getItem("authToken") ||
    localStorage.getItem("accessToken") ||
    sessionStorage.getItem("token") ||
    sessionStorage.getItem("authToken") ||
    sessionStorage.getItem("accessToken")
  );
};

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

  if (Number.isNaN(date.getTime())) {
    return "-";
  }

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

  if (value === "verified" || value === "approved") {
    return "Verified";
  }

  if (value === "rejected") {
    return "Rejected";
  }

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
}) => {
  return (
    <div className="rounded-2xl border border-[#DDE7E0] bg-white p-5 shadow-[0_3px_14px_rgba(16,24,40,0.045)]">
      <div className="flex items-start justify-between">
        <div>
          <p className="text-[12px] font-medium text-[#667085]">
            {title}
          </p>

          <h3 className="mt-2 text-[27px] font-bold tracking-[-0.04em] text-[#17211C]">
            {value}
          </h3>
        </div>

        <div
          className={`flex h-11 w-11 items-center justify-center rounded-xl ${
            warning
              ? "bg-[#FFF3DE] text-[#D97706]"
              : "bg-[#E5F2E9] text-[#0B6B2D]"
          }`}
        >
          <Icon size={20} strokeWidth={2} />
        </div>
      </div>

      {change && (
        <div className="mt-4 flex items-center gap-1.5">
          {positive ? (
            <ArrowUpRight
              size={14}
              className="text-[#16803C]"
            />
          ) : (
            <ArrowDownRight
              size={14}
              className="text-[#D97706]"
            />
          )}

          <span
            className={`text-[10px] font-semibold ${
              positive
                ? "text-[#16803C]"
                : "text-[#D97706]"
            }`}
          >
            {change}
          </span>
        </div>
      )}
    </div>
  );
};

/* =========================================================
   STATUS BADGE
========================================================= */

const StatusBadge = ({ status }) => {
  const styles = {
    Verified:
      "bg-[#E5F2E9] text-[#0B6B2D]",

    Pending:
      "bg-[#FFF4E5] text-[#B76E00]",

    Rejected:
      "bg-[#FDECEC] text-[#C83E3E]",
  };

  return (
    <span
      className={`inline-flex rounded-full px-2.5 py-1 text-[10px] font-semibold ${
        styles[status] ||
        "bg-gray-100 text-gray-600"
      }`}
    >
      {status}
    </span>
  );
};

/* =========================================================
   TOOLTIP
========================================================= */

const CustomTooltip = ({
  active,
  payload,
  label,
}) => {
  if (!active || !payload?.length) {
    return null;
  }

  return (
    <div className="rounded-xl border border-[#DDE7E0] bg-white px-3 py-2 shadow-xl">
      <p className="text-[10px] text-[#667085]">
        {label}
      </p>

      <p className="mt-1 text-[12px] font-bold text-[#0B6B2D]">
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
  const [pendingCollections, setPendingCollections] =
    useState([]);

  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);

  const [error, setError] = useState("");

  /* =======================================================
     FETCH ALL COLLECTIONS
  ======================================================= */

  const fetchCollections = async () => {
    const token = getToken();

    try {
      const response = await fetch(
        `${API_BASE_URL}/api/collections/admin/all`,
        {
          method: "GET",

          headers: {
            "Content-Type": "application/json",

            ...(token
              ? {
                  Authorization: `Bearer ${token}`,
                }
              : {}),
          },
        }
      );

      const data = await response.json();

      if (!response.ok) {
        throw new Error(
          data.message ||
            "Failed to load collections"
        );
      }

      setCollections(
        Array.isArray(data.collections)
          ? data.collections
          : []
      );
    } catch (err) {
      console.error(
        "Dashboard collections error:",
        err
      );

      throw err;
    }
  };

  /* =======================================================
     FETCH PENDING COLLECTIONS
  ======================================================= */

  const fetchPendingCollections =
    async () => {
      const token = getToken();

      try {
        const response = await fetch(
          `${API_BASE_URL}/api/collections/admin/pending`,
          {
            method: "GET",

            headers: {
              "Content-Type": "application/json",

              ...(token
                ? {
                    Authorization: `Bearer ${token}`,
                  }
                : {}),
            },
          }
        );

        const data = await response.json();

        if (!response.ok) {
          throw new Error(
            data.message ||
              "Failed to load pending collections"
          );
        }

        setPendingCollections(
          Array.isArray(data.collections)
            ? data.collections
            : []
        );
      } catch (err) {
        console.error(
          "Dashboard pending collections error:",
          err
        );

        throw err;
      }
    };

  /* =======================================================
     LOAD DASHBOARD
  ======================================================= */

  const loadDashboard = async (
    showLoader = true
  ) => {
    try {
      if (showLoader) {
        setLoading(true);
      } else {
        setRefreshing(true);
      }

      setError("");

      await Promise.all([
        fetchCollections(),
        fetchPendingCollections(),
      ]);
    } catch (err) {
      console.error(
        "Dashboard loading error:",
        err
      );

      setError(
        err.message ||
          "Failed to load dashboard data"
      );
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  };

  /* =======================================================
     INITIAL LOAD
  ======================================================= */

  useEffect(() => {
    loadDashboard(true);
  }, []);

  /* =======================================================
     TOTAL FARMERS
     
     Since no farmer API was provided yet,
     calculate unique farmers from collections.
  ======================================================= */

  const totalFarmers = useMemo(() => {
    const farmerIds = new Set();

    collections.forEach((item) => {
      if (item.farmer_id) {
        farmerIds.add(String(item.farmer_id));
      }
    });

    return farmerIds.size;
  }, [collections]);

  /* =======================================================
     ACTIVE COLLECTORS
     
     Calculate unique collectors from collection data.
  ======================================================= */

  const activeCollectors = useMemo(() => {
    const collectorIds = new Set();

    collections.forEach((item) => {
      if (item.collector_id) {
        collectorIds.add(
          String(item.collector_id)
        );
      }
    });

    return collectorIds.size;
  }, [collections]);

  /* =======================================================
     TODAY
  ======================================================= */

  const todayKey = useMemo(() => {
    return getDateKey(new Date());
  }, []);

  /* =======================================================
     TODAY NET WEIGHT
  ======================================================= */

  const todayNetWeight = useMemo(() => {
    return collections
      .filter(
        (item) =>
          getDateKey(
            item.collection_date
          ) === todayKey
      )
      .reduce(
        (total, item) =>
          total +
          Number(item.net_weight || 0),
        0
      );
  }, [collections, todayKey]);

  /* =======================================================
     YESTERDAY NET WEIGHT
  ======================================================= */

  const yesterdayNetWeight = useMemo(() => {
    const yesterday = new Date();

    yesterday.setDate(
      yesterday.getDate() - 1
    );

    const yesterdayKey =
      getDateKey(yesterday);

    return collections
      .filter(
        (item) =>
          getDateKey(
            item.collection_date
          ) === yesterdayKey
      )
      .reduce(
        (total, item) =>
          total +
          Number(item.net_weight || 0),
        0
      );
  }, [collections]);

  /* =======================================================
     WEIGHT CHANGE
  ======================================================= */

  const weightChange = useMemo(() => {
    if (yesterdayNetWeight === 0) {
      return todayNetWeight > 0
        ? "+100% from yesterday"
        : "No change";
    }

    const percentage =
      ((todayNetWeight -
        yesterdayNetWeight) /
        yesterdayNetWeight) *
      100;

    const rounded =
      Math.abs(percentage).toFixed(1);

    if (percentage >= 0) {
      return `+${rounded}% from yesterday`;
    }

    return `-${rounded}% from yesterday`;
  }, [
    todayNetWeight,
    yesterdayNetWeight,
  ]);

  /* =======================================================
     PENDING COUNT
  ======================================================= */

  const pendingCount =
    pendingCollections.length;

  /* =======================================================
     STATUS COUNTS
  ======================================================= */

  const statusCounts = useMemo(() => {
    let verified = 0;
    let pending = 0;
    let rejected = 0;

    collections.forEach((item) => {
      const status =
        normalizeStatus(item.status);

      if (status === "Verified") {
        verified++;
      } else if (status === "Rejected") {
        rejected++;
      } else {
        pending++;
      }
    });

    return {
      verified,
      pending,
      rejected,
    };
  }, [collections]);

  /* =======================================================
     STATUS DATA
  ======================================================= */

  const statusData = useMemo(() => {
    const total = collections.length;

    if (total === 0) {
      return [
        {
          name: "Verified",
          value: 0,
          color: "#0B6B2D",
        },
        {
          name: "Pending",
          value: 0,
          color: "#F59E0B",
        },
        {
          name: "Rejected",
          value: 0,
          color: "#E05252",
        },
      ];
    }

    return [
      {
        name: "Verified",
        value: Math.round(
          (statusCounts.verified /
            total) *
            100
        ),
        color: "#0B6B2D",
      },
      {
        name: "Pending",
        value: Math.round(
          (statusCounts.pending /
            total) *
            100
        ),
        color: "#F59E0B",
      },
      {
        name: "Rejected",
        value: Math.round(
          (statusCounts.rejected /
            total) *
            100
        ),
        color: "#E05252",
      },
    ];
  }, [
    collections.length,
    statusCounts,
  ]);

  /* =======================================================
     COLLECTION TREND
     
     Last 7 calendar days
  ======================================================= */

  const trendData = useMemo(() => {
    const result = [];

    for (let i = 6; i >= 0; i--) {
      const date = new Date();

      date.setHours(0, 0, 0, 0);

      date.setDate(
        date.getDate() - i
      );

      const key = getDateKey(date);

      const weight = collections
        .filter(
          (item) =>
            getDateKey(
              item.collection_date
            ) === key
        )
        .reduce(
          (total, item) =>
            total +
            Number(item.net_weight || 0),
          0
        );

      result.push({
        day: date.toLocaleDateString(
          "en-GB",
          {
            day: "2-digit",
            month: "short",
          }
        ),

        weight,
      });
    }

    return result;
  }, [collections]);

  /* =======================================================
     RECENT COLLECTIONS
  ======================================================= */

  const recentCollections =
    useMemo(() => {
      return [...collections]
        .sort((a, b) => {
          const dateA = new Date(
            a.collection_date
          ).getTime();

          const dateB = new Date(
            b.collection_date
          ).getTime();

          if (dateB !== dateA) {
            return dateB - dateA;
          }

          return (
            Number(b.id || 0) -
            Number(a.id || 0)
          );
        })
        .slice(0, 5);
    }, [collections]);

  /* =======================================================
     PENDING PREVIEW
  ======================================================= */

  const pendingPreview =
    useMemo(() => {
      return pendingCollections
        .slice(0, 3)
        .map((item) => ({
          ...item,
          displayStatus:
            normalizeStatus(item.status),
        }));
    }, [pendingCollections]);

  /* =======================================================
     REPORT
  ======================================================= */

  const handleGenerateReport = () => {
    window.print();
  };

  /* =======================================================
     LOADING
  ======================================================= */

  if (loading) {
    return (
      <div className="flex min-h-[500px] w-full items-center justify-center">
        <div className="flex flex-col items-center gap-3">
          <div className="flex h-12 w-12 items-center justify-center rounded-full bg-[#E5F2E9]">
            <RefreshCw
              size={22}
              className="animate-spin text-[#0B6B2D]"
            />
          </div>

          <p className="text-[12px] font-medium text-[#667085]">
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
    <div className="w-full">
      {/* =====================================================
          HEADER ACTIONS
      ===================================================== */}

      <div className="mb-5 flex justify-end gap-2">
        <button
          type="button"
          onClick={() =>
            loadDashboard(false)
          }
          disabled={refreshing}
          className="flex items-center gap-2 rounded-xl border border-[#DDE7E0] bg-white px-4 py-2.5 text-[11px] font-semibold text-[#475467] shadow-sm transition hover:bg-[#F7FAF8] disabled:opacity-50"
        >
          <RefreshCw
            size={14}
            className={
              refreshing
                ? "animate-spin"
                : ""
            }
          />

          Refresh
        </button>

        <button
          type="button"
          onClick={handleGenerateReport}
          className="flex items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 py-2.5 text-[11px] font-semibold text-white shadow-sm transition hover:bg-[#075523]"
        >
          <FileText size={15} />

          Generate Report
        </button>
      </div>

      {/* =====================================================
          ERROR
      ===================================================== */}

      {error && (
        <div className="mb-5 flex items-center justify-between rounded-xl border border-[#F3C4C4] bg-[#FFF5F5] px-4 py-3">
          <p className="text-[11px] font-medium text-[#C83E3E]">
            {error}
          </p>

          <button
            type="button"
            onClick={() =>
              loadDashboard(false)
            }
            className="text-[10px] font-semibold text-[#C83E3E] underline"
          >
            Retry
          </button>
        </div>
      )}

      {/* =====================================================
          KPI CARDS
      ===================================================== */}

      <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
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
          value={`${formatNumber(
            todayNetWeight
          )} kg`}
          icon={Scale}
          change={weightChange}
          positive={
            todayNetWeight >=
            yesterdayNetWeight
          }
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

      {/* =====================================================
          COLLECTION TREND + STATUS
      ===================================================== */}

      <section className="mt-5 grid grid-cols-1 gap-5 xl:grid-cols-[1.55fr_0.75fr]">
        {/* COLLECTION TREND */}

        <div className="rounded-2xl border border-[#DDE7E0] bg-white p-5 shadow-[0_3px_14px_rgba(16,24,40,0.045)]">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h2 className="text-[16px] font-bold text-[#17211C]">
                Collection Trend
              </h2>

              <p className="mt-1 text-[10px] text-[#667085]">
                Daily net tea leaf collection
              </p>
            </div>

            <span className="rounded-xl border border-[#DDE7E0] bg-white px-3 py-2 text-[10px] font-medium text-[#475467]">
              Last 7 Days
            </span>
          </div>

          <div className="mt-5">
            <p className="mb-2 text-[9px] font-medium text-[#98A2B3]">
              Net Weight (kg)
            </p>

            <div className="h-[250px] w-full">
              <ResponsiveContainer
                width="100%"
                height="100%"
              >
                <LineChart
                  data={trendData}
                  margin={{
                    top: 8,
                    right: 10,
                    left: -18,
                    bottom: 4,
                  }}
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
                    tick={{
                      fill: "#98A2B3",
                      fontSize: 10,
                    }}
                    dy={8}
                  />

                  <YAxis
                    axisLine={false}
                    tickLine={false}
                    tick={{
                      fill: "#98A2B3",
                      fontSize: 10,
                    }}
                    tickFormatter={(value) =>
                      value >= 1000
                        ? `${(
                            value / 1000
                          ).toFixed(1)}k`
                        : value
                    }
                  />

                  <Tooltip
                    content={
                      <CustomTooltip />
                    }
                    cursor={{
                      stroke: "#DDE7E0",
                      strokeWidth: 1,
                    }}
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

        {/* COLLECTION STATUS */}

        <div className="rounded-2xl border border-[#DDE7E0] bg-white p-5 shadow-[0_3px_14px_rgba(16,24,40,0.045)]">
          <h2 className="text-[16px] font-bold text-[#17211C]">
            Collection Status
          </h2>

          <p className="mt-1 text-[10px] text-[#667085]">
            Overall verification overview
          </p>

          <div className="relative mx-auto mt-4 h-[205px]">
            <ResponsiveContainer
              width="100%"
              height="100%"
            >
              <PieChart>
                <Pie
                  data={statusData}
                  dataKey="value"
                  nameKey="name"
                  cx="50%"
                  cy="50%"
                  innerRadius={62}
                  outerRadius={86}
                  paddingAngle={3}
                  stroke="none"
                >
                  {statusData.map(
                    (item) => (
                      <Cell
                        key={item.name}
                        fill={item.color}
                      />
                    )
                  )}
                </Pie>
              </PieChart>
            </ResponsiveContainer>

            <div className="pointer-events-none absolute inset-0 flex items-center justify-center">
              <div className="text-center">
                <p className="text-[27px] font-bold text-[#17211C]">
                  {collections.length}
                </p>

                <p className="text-[9px] text-[#667085]">
                  Collections
                </p>
              </div>
            </div>
          </div>

          <div className="mt-2 space-y-3">
            {statusData.map(
              (item) => (
                <div
                  key={item.name}
                  className="flex items-center justify-between"
                >
                  <div className="flex items-center gap-2">
                    <span
                      className="h-2.5 w-2.5 rounded-full"
                      style={{
                        backgroundColor:
                          item.color,
                      }}
                    />

                    <span className="text-[11px] text-[#667085]">
                      {item.name}
                    </span>
                  </div>

                  <span className="text-[11px] font-bold text-[#17211C]">
                    {item.value}%
                  </span>
                </div>
              )
            )}
          </div>
        </div>
      </section>

      {/* =====================================================
          PENDING VERIFICATIONS
      ===================================================== */}

      <section className="mt-5">
        <div className="rounded-2xl border border-[#DDE7E0] bg-white p-5 shadow-[0_3px_14px_rgba(16,24,40,0.045)]">
          <div className="flex items-center justify-between">
            <div>
              <h2 className="text-[16px] font-bold text-[#17211C]">
                Pending Verifications
              </h2>

              <p className="mt-1 text-[10px] text-[#667085]">
                Collection records requiring admin review
              </p>
            </div>

            <button
              type="button"
              onClick={() =>
                navigate("/verifications")
              }
              className="flex items-center gap-1 text-[10px] font-semibold text-[#0B6B2D]"
            >
              View All

              <ChevronRight size={14} />
            </button>
          </div>

          {pendingPreview.length ===
          0 ? (
            <div className="mt-5 flex flex-col items-center justify-center rounded-xl border border-dashed border-[#DDE7E0] bg-[#FAFCFA] py-10">
              <div className="flex h-11 w-11 items-center justify-center rounded-full bg-[#E5F2E9] text-[#0B6B2D]">
                <ShieldCheck size={20} />
              </div>

              <p className="mt-3 text-[12px] font-semibold text-[#17211C]">
                No Pending Verifications
              </p>

              <p className="mt-1 text-[10px] text-[#98A2B3]">
                All collection records have been reviewed.
              </p>
            </div>
          ) : (
            <>
              <div className="mt-4 divide-y divide-[#EDF1EE]">
                {pendingPreview.map(
                  (record) => (
                    <div
                      key={
                        record.id ||
                        record.collection_id
                      }
                      className="flex flex-wrap items-center gap-4 py-4"
                    >
                      <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-[#FFF4E5] text-[#D97706]">
                        <Clock3 size={17} />
                      </div>

                      <div className="min-w-[180px] flex-1">
                        <p className="text-[11px] font-bold text-[#17211C]">
                          {record.farmer_name ||
                            "-"}
                        </p>

                        <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                          {record.collection_id ||
                            `Collection #${record.id}`}
                        </p>
                      </div>

                      <div className="min-w-[150px]">
                        <p className="text-[9px] text-[#98A2B3]">
                          Collector
                        </p>

                        <p className="mt-0.5 text-[10px] font-medium text-[#475467]">
                          {record.collector_name ||
                            "-"}
                        </p>
                      </div>

                      <div className="min-w-[110px]">
                        <p className="text-[9px] text-[#98A2B3]">
                          Net Weight
                        </p>

                        <p className="mt-0.5 text-[11px] font-bold text-[#0B6B2D]">
                          {formatNumber(
                            record.net_weight
                          )}{" "}
                          kg
                        </p>
                      </div>

                      <div className="min-w-[95px]">
                        <p className="text-[9px] text-[#98A2B3]">
                          Date
                        </p>

                        <p className="mt-0.5 text-[10px] font-medium text-[#475467]">
                          {formatDate(
                            record.collection_date
                          )}
                        </p>
                      </div>

                      <StatusBadge
                        status={
                          record.displayStatus
                        }
                      />

                      <button
                        type="button"
                        onClick={() =>
                          navigate(
                            `/verifications/${record.id}`
                          )
                        }
                        className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#DDE7E0] text-[#667085] transition hover:bg-[#E5F2E9] hover:text-[#0B6B2D]"
                      >
                        <Eye size={15} />
                      </button>
                    </div>
                  )
                )}
              </div>

              <button
                type="button"
                onClick={() =>
                  navigate("/verifications")
                }
                className="mt-3 flex w-full items-center justify-center gap-2 rounded-xl border border-[#BFD8C6] bg-[#F4F9F5] py-2.5 text-[10px] font-semibold text-[#0B6B2D] transition hover:bg-[#E5F2E9]"
              >
                <ShieldCheck size={15} />

                Review All Pending Verifications
              </button>
            </>
          )}
        </div>
      </section>

      {/* =====================================================
          RECENT COLLECTIONS
      ===================================================== */}

      <section className="mt-5 overflow-hidden rounded-2xl border border-[#DDE7E0] bg-white shadow-[0_3px_14px_rgba(16,24,40,0.045)]">
        <div className="flex items-center justify-between border-b border-[#EDF1EE] px-5 py-4">
          <div>
            <h2 className="text-[16px] font-bold text-[#17211C]">
              Recent Collections
            </h2>

            <p className="mt-1 text-[10px] text-[#667085]">
              Latest tea collection records
            </p>
          </div>

          <button
            type="button"
            onClick={() =>
              navigate("/collections")
            }
            className="flex items-center gap-1 text-[10px] font-semibold text-[#0B6B2D]"
          >
            View All

            <ChevronRight size={14} />
          </button>
        </div>

        {recentCollections.length ===
        0 ? (
          <div className="flex flex-col items-center justify-center py-12">
            <Scale
              size={28}
              className="text-[#98A2B3]"
            />

            <p className="mt-3 text-[12px] font-semibold text-[#475467]">
              No collections found
            </p>

            <p className="mt-1 text-[10px] text-[#98A2B3]">
              Collection records will appear here.
            </p>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full min-w-[900px] border-collapse">
              <thead>
                <tr className="bg-[#F7FAF8]">
                  {[
                    "Collection ID",
                    "Farmer",
                    "Collector",
                    "Net Weight",
                    "Date & Time",
                    "Status",
                    "Action",
                  ].map(
                    (heading) => (
                      <th
                        key={heading}
                        className="border-b border-[#EDF1EE] px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]"
                      >
                        {heading}
                      </th>
                    )
                  )}
                </tr>
              </thead>

              <tbody>
                {recentCollections.map(
                  (item) => {
                    const status =
                      normalizeStatus(
                        item.status
                      );

                    return (
                      <tr
                        key={
                          item.id ||
                          item.collection_id
                        }
                        className="transition hover:bg-[#FAFCFA]"
                      >
                        <td className="border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] font-semibold text-[#475467]">
                          {item.collection_id ||
                            `COL-${item.id}`}
                        </td>

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                          <p className="text-[11px] font-semibold text-[#17211C]">
                            {item.farmer_name ||
                              "-"}
                          </p>

                          <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                            {item.farmer_id ||
                              ""}
                          </p>
                        </td>

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                          <p className="text-[10px] text-[#667085]">
                            {item.collector_name ||
                              "-"}
                          </p>

                          {item.collector_id && (
                            <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                              {item.collector_id}
                            </p>
                          )}
                        </td>

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5 text-[11px] font-bold text-[#0B6B2D]">
                          {formatNumber(
                            item.net_weight
                          )}{" "}
                          kg
                        </td>

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                          <p className="text-[10px] font-medium text-[#475467]">
                            {formatDate(
                              item.collection_date
                            )}
                          </p>

                          <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                            {formatTime(
                              item.collection_date
                            )}
                          </p>
                        </td>

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                          <StatusBadge
                            status={status}
                          />
                        </td>

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                          <button
                            type="button"
                            onClick={() =>
                              navigate(
                                `/collections/${item.id}`
                              )
                            }
                            className="flex items-center gap-1.5 rounded-lg px-2 py-1.5 text-[10px] font-semibold text-[#0B6B2D] transition hover:bg-[#E5F2E9]"
                          >
                            <Eye size={14} />

                            View
                          </button>
                        </td>
                      </tr>
                    );
                  }
                )}
              </tbody>
            </table>
          </div>
        )}

        {/* ===================================================
            PAGINATION / SUMMARY
        =================================================== */}

        <div className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">
          <p className="text-[9px] text-[#98A2B3]">
            Showing{" "}
            {Math.min(
              recentCollections.length,
              5
            )}{" "}
            of{" "}
            {collections.length}{" "}
            collections
          </p>

          <button
            type="button"
            onClick={() =>
              navigate("/collections")
            }
            className="flex items-center gap-1 rounded-lg border border-[#DDE7E0] px-3 py-2 text-[9px] font-semibold text-[#667085] transition hover:bg-[#F7FAF8]"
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