import {
  FileText,
  Download,
  CalendarDays,
  Scale,
  Users,
  ClipboardList,
  BadgeCheck,
  TrendingUp,
  FileSpreadsheet,
  ChevronRight,
  RefreshCw,
} from "lucide-react";

import {
  ResponsiveContainer,
  AreaChart,
  Area,
  CartesianGrid,
  XAxis,
  YAxis,
  Tooltip,
  PieChart,
  Pie,
  Cell,
  BarChart,
  Bar,
} from "recharts";

import {
  useEffect,
  useState,
} from "react";

/* =========================================================
   API
========================================================= */

const API_BASE_URL =
  "http://localhost:5000";

/* =========================================================
   SUMMARY CARD
========================================================= */

const SummaryCard = ({
  title,
  value,
  subtitle,
  icon: Icon,
}) => {
  return (
    <div
      className="
        rounded-2xl
        border border-[#E5EBE7]
        bg-white
        p-5
        shadow-[0_2px_8px_rgba(16,24,40,0.035)]
      "
    >
      <div className="flex items-start justify-between">
        <div>
          <p className="text-[10px] font-medium text-[#667085]">
            {title}
          </p>

          <p className="mt-2 text-[22px] font-bold tracking-[-0.03em] text-[#18211D]">
            {value}
          </p>

          <p className="mt-1 text-[9px] text-[#98A2B3]">
            {subtitle}
          </p>
        </div>

        <div
          className="
            flex
            h-10
            w-10
            items-center
            justify-center
            rounded-xl
            bg-[#EDF6F0]
            text-[#0B6B2D]
          "
        >
          <Icon size={18} />
        </div>
      </div>
    </div>
  );
};

/* =========================================================
   CHART TOOLTIP
========================================================= */

const ChartTooltip = ({
  active,
  payload,
  label,
  suffix = "",
}) => {
  if (
    !active ||
    !payload?.length
  ) {
    return null;
  }

  return (
    <div
      className="
        rounded-xl
        border border-[#E2E8E4]
        bg-white
        px-3
        py-2.5
        shadow-[0_10px_30px_rgba(16,24,40,0.10)]
      "
    >
      {label && (
        <p className="mb-1 text-[9px] font-medium text-[#98A2B3]">
          {label}
        </p>
      )}

      <p className="text-[11px] font-bold text-[#18211D]">
        {Number(
          payload[0].value
        ).toLocaleString()}
        {suffix}
      </p>
    </div>
  );
};

/* =========================================================
   REPORTS
========================================================= */

const Reports = () => {
  /* =======================================================
     STATE
  ======================================================= */

  const [fromDate, setFromDate] =
    useState("2026-05-01");

  const [toDate, setToDate] =
    useState("2026-05-23");

  const [
    appliedFromDate,
    setAppliedFromDate,
  ] = useState("2026-05-01");

  const [
    appliedToDate,
    setAppliedToDate,
  ] = useState("2026-05-23");

  const [
    monthlyData,
    setMonthlyData,
  ] = useState([]);

  const [
    verificationData,
    setVerificationData,
  ] = useState([
    {
      name: "Verified",
      value: 0,
      color: "#0B6B2D",
    },
    {
      name: "Pending",
      value: 0,
      color: "#D99A2B",
    },
    {
      name: "Rejected",
      value: 0,
      color: "#D96565",
    },
  ]);

  const [
    collectorPerformanceData,
    setCollectorPerformanceData,
  ] = useState([]);

  const [
    recentReports,
    setRecentReports,
  ] = useState([]);

  const [
    summary,
    setSummary,
  ] = useState({
    total_collections: 0,
    total_net_weight: 0,
    farmers_served: 0,
    verified_records: 0,
  });

  const [
    loading,
    setLoading,
  ] = useState(false);

  const [
    pdfLoading,
    setPdfLoading,
  ] = useState("");

  const [
    error,
    setError,
  ] = useState("");

  /* =======================================================
     LOAD REPORT DATA
  ======================================================= */

  const loadReportData = async (
    from = appliedFromDate,
    to = appliedToDate
  ) => {
    try {
      setLoading(true);
      setError("");

      const response =
        await fetch(
          `${API_BASE_URL}/api/reports?from=${encodeURIComponent(
            from
          )}&to=${encodeURIComponent(
            to
          )}`
        );

      if (!response.ok) {
        throw new Error(
          `Server returned ${response.status}`
        );
      }

      const data =
        await response.json();

      if (!data.success) {
        throw new Error(
          data.message ||
            "Failed to load report data"
        );
      }

      /* ---------------------------------------------------
         SUMMARY
      --------------------------------------------------- */

      setSummary({
        total_collections:
          Number(
            data.summary
              ?.total_collections ||
              0
          ),

        total_net_weight:
          Number(
            data.summary
              ?.total_net_weight ||
              0
          ),

        farmers_served:
          Number(
            data.summary
              ?.farmers_served ||
              0
          ),

        verified_records:
          Number(
            data.summary
              ?.verified_records ||
              0
          ),
      });

      /* ---------------------------------------------------
         MONTHLY DATA
      --------------------------------------------------- */

      setMonthlyData(
        Array.isArray(
          data.monthlyData
        )
          ? data.monthlyData
          : []
      );

      /* ---------------------------------------------------
         VERIFICATION DATA
      --------------------------------------------------- */

      setVerificationData(
        Array.isArray(
          data.verificationData
        )
          ? data.verificationData
          : [
              {
                name: "Verified",
                value: 0,
                color:
                  "#0B6B2D",
              },
              {
                name: "Pending",
                value: 0,
                color:
                  "#D99A2B",
              },
              {
                name: "Rejected",
                value: 0,
                color:
                  "#D96565",
              },
            ]
      );

      /* ---------------------------------------------------
         COLLECTOR PERFORMANCE
      --------------------------------------------------- */

      setCollectorPerformanceData(
        Array.isArray(
          data.collectorPerformanceData
        )
          ? data.collectorPerformanceData
          : []
      );

      /* ---------------------------------------------------
         RECENT REPORTS
      --------------------------------------------------- */

      setRecentReports(
        Array.isArray(
          data.recentReports
        )
          ? data.recentReports
          : []
      );
    } catch (err) {
      console.error(
        "REPORT DATA ERROR:",
        err
      );

      setError(
        err.message ||
          "Failed to fetch report data"
      );
    } finally {
      setLoading(false);
    }
  };

  /* =======================================================
     INITIAL LOAD
  ======================================================= */

  useEffect(() => {
    loadReportData();
  }, []);

  /* =======================================================
     APPLY PERIOD
  ======================================================= */

  const handleApplyPeriod = () => {
    if (
      !fromDate ||
      !toDate
    ) {
      setError(
        "Please select both dates"
      );

      return;
    }

    if (
      fromDate > toDate
    ) {
      setError(
        "From date cannot be after To date"
      );

      return;
    }

    setAppliedFromDate(
      fromDate
    );

    setAppliedToDate(
      toDate
    );

    loadReportData(
      fromDate,
      toDate
    );
  };

  /* =======================================================
     CALCULATE VERIFICATION TOTAL
  ======================================================= */

  const verificationTotal =
    verificationData.reduce(
      (total, item) =>
        total +
        Number(
          item.value || 0
        ),
      0
    );

  const verifiedCount =
    verificationData.find(
      (item) =>
        item.name ===
        "Verified"
    )?.value || 0;

  const verifiedPercentage =
    verificationTotal > 0
      ? (
          (Number(
            verifiedCount
          ) /
            verificationTotal) *
          100
        ).toFixed(1)
      : "0.0";

  /* =======================================================
     FORMAT NUMBER
  ======================================================= */

  const formatNumber = (
    value
  ) => {
    return Number(
      value || 0
    ).toLocaleString(
      undefined,
      {
        maximumFractionDigits: 2,
      }
    );
  };

  /* =======================================================
     REPORT TYPES
  ======================================================= */

  const reportTypes = [
    {
      title:
        "Collection Report",

      description:
        "Detailed tea collection records including weights, deductions and values.",

      icon:
        ClipboardList,

      type:
        "collection",
    },

    {
      title:
        "Farmer Report",

      description:
        "Farmer collection totals, collection frequency and accumulated weights.",

      icon:
        Users,

      type:
        "farmer",
    },

    {
      title:
        "Collector Performance",

      description:
        "Collection activity and performance summary for registered collectors.",

      icon:
        TrendingUp,

      type:
        "collector-performance",
    },

    {
      title:
        "Verification Report",

      description:
        "Verified, pending and rejected collection records for the selected period.",

      icon:
        BadgeCheck,

      type:
        "verification",
    },
  ];

  /* =======================================================
     GENERATE PDF
  ======================================================= */

  const handleGeneratePDF =
    async (report) => {
      try {
        setPdfLoading(
          report.type
        );

        setError("");

        const url =
          `${API_BASE_URL}/api/reports/pdf` +
          `?from=${encodeURIComponent(
            appliedFromDate
          )}` +
          `&to=${encodeURIComponent(
            appliedToDate
          )}` +
          `&type=${encodeURIComponent(
            report.type
          )}`;

        const response =
          await fetch(url);

        if (!response.ok) {
          let message =
            `Failed to generate ${report.title}`;

          try {
            const data =
              await response.json();

            if (
              data?.message
            ) {
              message =
                data.message;
            }
          } catch {
            // Ignore JSON parsing error
          }

          throw new Error(
            message
          );
        }

        const blob =
          await response.blob();

        if (
          blob.size === 0
        ) {
          throw new Error(
            "Generated PDF is empty"
          );
        }

        /* -------------------------------------------------
           GET FILE NAME
        ------------------------------------------------- */

        let filename =
          `${report.type}-report-${appliedFromDate}-to-${appliedToDate}.pdf`;

        const contentDisposition =
          response.headers.get(
            "Content-Disposition"
          );

        if (
          contentDisposition
        ) {
          const match =
            contentDisposition.match(
              /filename="?([^"]+)"?/i
            );

          if (
            match?.[1]
          ) {
            filename =
              match[1];
          }
        }

        /* -------------------------------------------------
           CREATE DOWNLOAD
        ------------------------------------------------- */

        const blobUrl =
          window.URL.createObjectURL(
            blob
          );

        const link =
          document.createElement(
            "a"
          );

        link.href =
          blobUrl;

        link.download =
          filename;

        document.body.appendChild(
          link
        );

        link.click();

        link.remove();

        window.URL.revokeObjectURL(
          blobUrl
        );
      } catch (err) {
        console.error(
          "PDF GENERATION ERROR:",
          err
        );

        setError(
          err.message ||
            "Failed to generate PDF"
        );
      } finally {
        setPdfLoading("");
      }
    };

  /* =======================================================
     EXPORT EXCEL
  ======================================================= */

  const handleExportExcel = (
    report
  ) => {
    alert(
      `${report.title} Excel export will be connected to the export backend.`
    );
  };

  /* =======================================================
     RETURN
  ======================================================= */

  return (
    <div className="w-full">

      {/* =====================================================
          REPORT PERIOD
      ===================================================== */}

      <section
        className="
          rounded-2xl
          border border-[#E5EBE7]
          bg-white
          p-5
          shadow-[0_2px_8px_rgba(16,24,40,0.035)]
        "
      >
        <div className="flex flex-col justify-between gap-4 xl:flex-row xl:items-end">

          <div>
            <h2 className="text-[14px] font-bold text-[#18211D]">
              Report Period
            </h2>

            <p className="mt-1 text-[9px] text-[#667085]">
              Select the date range used for report summaries and exports.
            </p>
          </div>

          <div className="flex flex-wrap items-end gap-3">

            {/* FROM */}

            <div>
              <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-wide text-[#98A2B3]">
                From
              </label>

              <div
                className="
                  flex
                  h-10
                  items-center
                  gap-2
                  rounded-xl
                  border border-[#E5EBE7]
                  bg-white
                  px-3
                "
              >
                <CalendarDays
                  size={14}
                  className="text-[#667085]"
                />

                <input
                  type="date"
                  value={fromDate}
                  onChange={(e) =>
                    setFromDate(
                      e.target.value
                    )
                  }
                  className="bg-transparent text-[10px] text-[#475467] outline-none"
                />
              </div>
            </div>

            {/* TO */}

            <div>
              <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-wide text-[#98A2B3]">
                To
              </label>

              <div
                className="
                  flex
                  h-10
                  items-center
                  gap-2
                  rounded-xl
                  border border-[#E5EBE7]
                  bg-white
                  px-3
                "
              >
                <CalendarDays
                  size={14}
                  className="text-[#667085]"
                />

                <input
                  type="date"
                  value={toDate}
                  onChange={(e) =>
                    setToDate(
                      e.target.value
                    )
                  }
                  className="bg-transparent text-[10px] text-[#475467] outline-none"
                />
              </div>
            </div>

            <button
              type="button"
              onClick={
                handleApplyPeriod
              }
              disabled={
                loading
              }
              className="
                flex
                h-10
                items-center
                gap-2
                rounded-xl
                bg-[#0B6B2D]
                px-5
                text-[10px]
                font-semibold
                text-white
                transition
                hover:bg-[#095A26]
                disabled:cursor-not-allowed
                disabled:opacity-60
              "
            >
              {loading && (
                <RefreshCw
                  size={13}
                  className="animate-spin"
                />
              )}

              {loading
                ? "Loading..."
                : "Apply Period"}
            </button>
          </div>
        </div>

        {/* ERROR */}

        {error && (
          <div
            className="
              mt-4
              rounded-xl
              border border-[#F3D0D0]
              bg-[#FFF7F7]
              px-4
              py-3
              text-[9px]
              font-medium
              text-[#B42318]
            "
          >
            {error}
          </div>
        )}
      </section>

      {/* =====================================================
          SUMMARY CARDS
      ===================================================== */}

      <section className="mt-5 grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">

        <SummaryCard
          title="Total Collections"
          value={formatNumber(
            summary.total_collections
          )}
          subtitle={`${appliedFromDate} – ${appliedToDate}`}
          icon={
            ClipboardList
          }
        />

        <SummaryCard
          title="Total Net Weight"
          value={`${formatNumber(
            summary.total_net_weight
          )} kg`}
          subtitle="Verified collection weight"
          icon={Scale}
        />

        <SummaryCard
          title="Farmers Served"
          value={formatNumber(
            summary.farmers_served
          )}
          subtitle="Unique farmers"
          icon={Users}
        />

        <SummaryCard
          title="Verified Records"
          value={formatNumber(
            summary.verified_records
          )}
          subtitle={`${verifiedPercentage}% of collections`}
          icon={BadgeCheck}
        />

      </section>

      {/* =====================================================
          CHART ROW
      ===================================================== */}

      <section
        className="
          mt-5
          grid
          grid-cols-1
          gap-5
          xl:grid-cols-[1.55fr_0.75fr]
        "
      >

        {/* COLLECTION OVERVIEW */}

        <div
          className="
            rounded-2xl
            border border-[#E5EBE7]
            bg-white
            p-5
            shadow-[0_2px_8px_rgba(16,24,40,0.035)]
          "
        >
          <div className="flex items-start justify-between">

            <div>
              <h2 className="text-[14px] font-bold text-[#18211D]">
                Collection Overview
              </h2>

              <p className="mt-1 text-[9px] text-[#7D8981]">
                Monthly verified net tea leaf weight
              </p>
            </div>

            <div
              className="
                rounded-lg
                bg-[#EDF6F0]
                px-2.5
                py-1.5
                text-[9px]
                font-semibold
                text-[#0B6B2D]
              "
            >
              Net Weight
            </div>
          </div>

          <div className="mt-6 h-[260px]">

            {monthlyData.length ===
            0 ? (
              <div className="flex h-full items-center justify-center text-[10px] text-[#98A2B3]">
                No collection data available for this period.
              </div>
            ) : (
              <ResponsiveContainer
                width="100%"
                height="100%"
              >
                <AreaChart
                  data={
                    monthlyData
                  }
                  margin={{
                    top: 8,
                    right: 5,
                    left: -15,
                    bottom: 0,
                  }}
                >
                  <defs>
                    <linearGradient
                      id="professionalWeight"
                      x1="0"
                      y1="0"
                      x2="0"
                      y2="1"
                    >
                      <stop
                        offset="0%"
                        stopColor="#0B6B2D"
                        stopOpacity={
                          0.12
                        }
                      />

                      <stop
                        offset="100%"
                        stopColor="#0B6B2D"
                        stopOpacity={
                          0
                        }
                      />
                    </linearGradient>
                  </defs>

                  <CartesianGrid
                    vertical={false}
                    stroke="#EEF2EF"
                    strokeDasharray="4 6"
                  />

                  <XAxis
                    dataKey="month"
                    axisLine={false}
                    tickLine={false}
                    tick={{
                      fontSize: 9,
                      fill: "#98A2B3",
                    }}
                    dy={8}
                  />

                  <YAxis
                    axisLine={false}
                    tickLine={false}
                    tick={{
                      fontSize: 9,
                      fill: "#98A2B3",
                    }}
                    tickFormatter={(
                      value
                    ) =>
                      `${Math.round(
                        value /
                          1000
                      )}k`
                    }
                  />

                  <Tooltip
                    cursor={{
                      stroke:
                        "#D9E5DC",
                      strokeDasharray:
                        "4 4",
                    }}
                    content={
                      <ChartTooltip
                        suffix=" kg"
                      />
                    }
                  />

                  <Area
                    type="monotone"
                    dataKey="weight"
                    stroke="#0B6B2D"
                    strokeWidth={
                      2.4
                    }
                    fill="url(#professionalWeight)"
                    dot={false}
                    activeDot={{
                      r: 4,
                      fill:
                        "#0B6B2D",
                      stroke:
                        "#FFFFFF",
                      strokeWidth: 2,
                    }}
                  />
                </AreaChart>
              </ResponsiveContainer>
            )}
          </div>
        </div>

        {/* VERIFICATION STATUS */}

        <div
          className="
            rounded-2xl
            border border-[#E5EBE7]
            bg-white
            p-5
            shadow-[0_2px_8px_rgba(16,24,40,0.035)]
          "
        >
          <div>
            <h2 className="text-[14px] font-bold text-[#18211D]">
              Verification Status
            </h2>

            <p className="mt-1 text-[9px] text-[#7D8981]">
              Collection verification distribution
            </p>
          </div>

          <div className="relative mt-3 h-[190px]">

            <ResponsiveContainer
              width="100%"
              height="100%"
            >
              <PieChart>
                <Pie
                  data={
                    verificationData
                  }
                  dataKey="value"
                  nameKey="name"
                  cx="50%"
                  cy="50%"
                  innerRadius={64}
                  outerRadius={78}
                  paddingAngle={2}
                  cornerRadius={5}
                  stroke="none"
                >
                  {verificationData.map(
                    (item) => (
                      <Cell
                        key={
                          item.name
                        }
                        fill={
                          item.color
                        }
                      />
                    )
                  )}
                </Pie>

                <Tooltip
                  content={
                    <ChartTooltip />
                  }
                />
              </PieChart>
            </ResponsiveContainer>

            <div
              className="
                pointer-events-none
                absolute
                inset-0
                flex
                items-center
                justify-center
              "
            >
              <div className="text-center">

                <p
                  className="
                    text-[24px]
                    font-bold
                    tracking-[-0.04em]
                    text-[#18211D]
                  "
                >
                  {
                    verifiedPercentage
                  }%
                </p>

                <p className="mt-0.5 text-[8px] font-medium text-[#98A2B3]">
                  Verified
                </p>

              </div>
            </div>
          </div>

          {/* LEGEND */}

          <div className="mt-2 space-y-2.5">

            {verificationData.map(
              (item) => {
                const percent =
                  verificationTotal >
                  0
                    ? (
                        (Number(
                          item.value
                        ) /
                          verificationTotal) *
                        100
                      ).toFixed(
                        1
                      )
                    : "0.0";

                return (
                  <div
                    key={
                      item.name
                    }
                    className="flex items-center justify-between"
                  >
                    <div className="flex items-center gap-2">

                      <span
                        className="h-2 w-2 rounded-full"
                        style={{
                          backgroundColor:
                            item.color,
                        }}
                      />

                      <span className="text-[9px] text-[#667085]">
                        {
                          item.name
                        }
                      </span>
                    </div>

                    <div className="flex items-center gap-3">

                      <span className="text-[8px] text-[#98A2B3]">
                        {Number(
                          item.value
                        ).toLocaleString()}
                      </span>

                      <span className="w-[36px] text-right text-[9px] font-semibold text-[#344054]">
                        {
                          percent
                        }%
                      </span>

                    </div>
                  </div>
                );
              }
            )}

          </div>
        </div>
      </section>

      {/* =====================================================
          COLLECTOR PERFORMANCE
      ===================================================== */}

      <section
        className="
          mt-5
          rounded-2xl
          border border-[#E5EBE7]
          bg-white
          p-5
          shadow-[0_2px_8px_rgba(16,24,40,0.035)]
        "
      >
        <div className="flex items-start justify-between">

          <div>
            <h2 className="text-[14px] font-bold text-[#18211D]">
              Collector Performance
            </h2>

            <p className="mt-1 text-[9px] text-[#7D8981]">
              Top collectors by verified net collection weight
            </p>
          </div>

          <div
            className="
              flex
              items-center
              gap-1.5
              rounded-lg
              bg-[#EDF6F0]
              px-2.5
              py-1.5
              text-[#0B6B2D]
            "
          >
            <TrendingUp
              size={12}
            />

            <span className="text-[9px] font-semibold">
              Top 5
            </span>
          </div>
        </div>

        <div className="mt-6 h-[265px]">

          {collectorPerformanceData.length ===
          0 ? (
            <div className="flex h-full items-center justify-center text-[10px] text-[#98A2B3]">
              No collector data available for this period.
            </div>
          ) : (
            <ResponsiveContainer
              width="100%"
              height="100%"
            >
              <BarChart
                data={
                  collectorPerformanceData
                }
                layout="vertical"
                margin={{
                  top: 0,
                  right: 25,
                  left: 25,
                  bottom: 0,
                }}
              >
                <CartesianGrid
                  horizontal={false}
                  stroke="#EEF2EF"
                  strokeDasharray="4 6"
                />

                <XAxis
                  type="number"
                  axisLine={false}
                  tickLine={false}
                  tick={{
                    fontSize: 8,
                    fill: "#98A2B3",
                  }}
                  tickFormatter={(
                    value
                  ) =>
                    `${Math.round(
                      value /
                        1000
                    )}k`
                  }
                />

                <YAxis
                  type="category"
                  dataKey="name"
                  axisLine={false}
                  tickLine={false}
                  width={95}
                  tick={{
                    fontSize: 9,
                    fill: "#475467",
                    fontWeight: 500,
                  }}
                />

                <Tooltip
                  cursor={{
                    fill:
                      "#F7FAF8",
                  }}
                  content={
                    <ChartTooltip
                      suffix=" kg"
                    />
                  }
                />

                <Bar
                  dataKey="weight"
                  fill="#0B6B2D"
                  radius={[
                    0,
                    7,
                    7,
                    0,
                  ]}
                  barSize={18}
                />
              </BarChart>
            </ResponsiveContainer>
          )}
        </div>
      </section>

      {/* =====================================================
          GENERATE REPORTS
      ===================================================== */}

      <section className="mt-5">

        <div className="mb-3">

          <h2 className="text-[14px] font-bold text-[#18211D]">
            Generate Reports
          </h2>

          <p className="mt-1 text-[9px] text-[#667085]">
            Select the report required for the chosen period.
          </p>

        </div>

        <div className="grid grid-cols-1 gap-4 md:grid-cols-2">

          {reportTypes.map(
            (report) => {
              const Icon =
                report.icon;

              const isGenerating =
                pdfLoading ===
                report.type;

              return (
                <div
                  key={
                    report.title
                  }
                  className="
                    group
                    rounded-2xl
                    border border-[#E5EBE7]
                    bg-white
                    p-5
                    transition
                    hover:border-[#CFE1D4]
                    hover:shadow-[0_4px_12px_rgba(16,24,40,0.045)]
                  "
                >

                  <div className="flex items-start justify-between gap-4">

                    <div className="flex gap-3">

                      <div
                        className="
                          flex
                          h-10
                          w-10
                          shrink-0
                          items-center
                          justify-center
                          rounded-xl
                          bg-[#EDF6F0]
                          text-[#0B6B2D]
                        "
                      >
                        <Icon
                          size={18}
                        />
                      </div>

                      <div>

                        <h3 className="text-[12px] font-bold text-[#18211D]">
                          {
                            report.title
                          }
                        </h3>

                        <p className="mt-1 max-w-[430px] text-[9px] leading-4 text-[#667085]">
                          {
                            report.description
                          }
                        </p>

                      </div>

                    </div>

                    <ChevronRight
                      size={16}
                      className="
                        mt-1
                        shrink-0
                        text-[#98A2B3]
                        transition
                        group-hover:translate-x-0.5
                        group-hover:text-[#0B6B2D]
                      "
                    />

                  </div>

                  <div className="mt-5 flex items-center gap-2 border-t border-[#EEF1EF] pt-4">

                    {/* PDF */}

                    <button
                      type="button"
                      onClick={() =>
                        handleGeneratePDF(
                          report
                        )
                      }
                      disabled={
                        isGenerating
                      }
                      className="
                        flex
                        items-center
                        gap-2
                        rounded-lg
                        bg-[#0B6B2D]
                        px-3
                        py-2
                        text-[9px]
                        font-semibold
                        text-white
                        transition
                        hover:bg-[#095A26]
                        disabled:cursor-not-allowed
                        disabled:opacity-60
                      "
                    >
                      {isGenerating ? (
                        <RefreshCw
                          size={13}
                          className="animate-spin"
                        />
                      ) : (
                        <FileText
                          size={13}
                        />
                      )}

                      {isGenerating
                        ? "Generating..."
                        : "Generate PDF"}
                    </button>

                    {/* EXCEL */}

                    <button
                      type="button"
                      onClick={() =>
                        handleExportExcel(
                          report
                        )
                      }
                      className="
                        flex
                        items-center
                        gap-2
                        rounded-lg
                        border border-[#E7ECE9]
                        bg-white
                        px-3
                        py-2
                        text-[9px]
                        font-semibold
                        text-[#475467]
                        transition
                        hover:bg-[#F8FAF9]
                      "
                    >
                      <FileSpreadsheet
                        size={13}
                      />

                      Export Excel
                    </button>

                  </div>

                </div>
              );
            }
          )}

        </div>
      </section>

      {/* =====================================================
          RECENT REPORTS
      ===================================================== */}

      <section
        className="
          mt-5
          overflow-hidden
          rounded-2xl
          border border-[#E5EBE7]
          bg-white
          shadow-[0_2px_8px_rgba(16,24,40,0.035)]
        "
      >

        <div className="border-b border-[#EEF1EF] px-5 py-4">

          <h2 className="text-[14px] font-bold text-[#18211D]">
            Recent Reports
          </h2>

          <p className="mt-1 text-[9px] text-[#667085]">
            Recently generated administrative reports.
          </p>

        </div>

        <div className="overflow-x-auto">

          <table className="w-full min-w-[850px] border-collapse">

            <thead>

              <tr className="bg-[#FAFBFA]">

                {[
                  "Report",
                  "Report Period",
                  "Generated",
                  "Format",
                  "Action",
                ].map(
                  (heading) => (
                    <th
                      key={
                        heading
                      }
                      className="
                        border-b
                        border-[#EEF1EF]
                        px-5
                        py-3
                        text-left
                        text-[9px]
                        font-semibold
                        uppercase
                        tracking-[0.04em]
                        text-[#98A2B3]
                      "
                    >
                      {
                        heading
                      }
                    </th>
                  )
                )}

              </tr>

            </thead>

            <tbody>

              {recentReports.length ===
              0 ? (
                <tr>

                  <td
                    colSpan={5}
                    className="
                      px-5
                      py-8
                      text-center
                      text-[10px]
                      text-[#98A2B3]
                    "
                  >
                    No recent reports available.
                  </td>

                </tr>
              ) : (
                recentReports.map(
                  (report) => (
                    <tr
                      key={`${report.name}-${report.generated}`}
                      className="transition hover:bg-[#FBFCFB]"
                    >

                      <td className="border-b border-[#F0F2F1] px-5 py-4">

                        <div className="flex items-center gap-3">

                          <div
                            className="
                              flex
                              h-8
                              w-8
                              items-center
                              justify-center
                              rounded-lg
                              bg-[#EDF6F0]
                              text-[#0B6B2D]
                            "
                          >
                            <FileText
                              size={14}
                            />
                          </div>

                          <span className="text-[10px] font-semibold text-[#18211D]">
                            {
                              report.name
                            }
                          </span>

                        </div>

                      </td>

                      <td className="border-b border-[#F0F2F1] px-5 py-4 text-[10px] text-[#667085]">
                        {
                          report.period
                        }
                      </td>

                      <td className="border-b border-[#F0F2F1] px-5 py-4 text-[10px] text-[#667085]">
                        {
                          report.generated
                        }
                      </td>

                      <td className="border-b border-[#F0F2F1] px-5 py-4">

                        <span className="rounded-md bg-[#F2F4F7] px-2 py-1 text-[9px] font-semibold text-[#475467]">
                          {
                            report.type
                          }
                        </span>

                      </td>

                      <td className="border-b border-[#F0F2F1] px-5 py-4">

                        <button
                          type="button"
                          onClick={() =>
                            handleGeneratePDF(
                              {
                                title:
                                  report.name ||
                                  "Report",

                                type:
                                  report.report_type ||
                                  "collection",
                              }
                            )
                          }
                          className="
                            flex
                            h-8
                            w-8
                            items-center
                            justify-center
                            rounded-lg
                            text-[#667085]
                            transition
                            hover:bg-[#EDF6F0]
                            hover:text-[#0B6B2D]
                          "
                          title="Download report"
                        >
                          <Download
                            size={14}
                          />
                        </button>

                      </td>

                    </tr>
                  )
                )
              )}

            </tbody>

          </table>

        </div>

      </section>

    </div>
  );
};

export default Reports;