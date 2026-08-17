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
} from "lucide-react";
import {
  ResponsiveContainer,
  AreaChart,
  Area,
  CartesianGrid,
  XAxis,
  YAxis,
  Tooltip,
} from "recharts";

const monthlyData = [
  { month: "Jan", weight: 98500 },
  { month: "Feb", weight: 104200 },
  { month: "Mar", weight: 112800 },
  { month: "Apr", weight: 108400 },
  { month: "May", weight: 124650 },
];

const reportTypes = [
  {
    title: "Collection Report",
    description:
      "Detailed tea collection records including weights, deductions and values.",
    icon: ClipboardList,
  },
  {
    title: "Farmer Report",
    description:
      "Farmer collection totals, collection frequency and accumulated weights.",
    icon: Users,
  },
  {
    title: "Collector Performance",
    description:
      "Collection activity and performance summary for registered collectors.",
    icon: TrendingUp,
  },
  {
    title: "Verification Report",
    description:
      "Verified, pending and rejected collection records for the selected period.",
    icon: BadgeCheck,
  },
];

const recentReports = [
  {
    name: "Daily Collection Report",
    period: "23 May 2026",
    generated: "23 May 2026, 05:30 PM",
    type: "PDF",
  },
  {
    name: "Collector Performance Report",
    period: "01 May – 23 May 2026",
    generated: "23 May 2026, 04:15 PM",
    type: "PDF",
  },
  {
    name: "Farmer Collection Summary",
    period: "May 2026",
    generated: "22 May 2026, 06:20 PM",
    type: "Excel",
  },
  {
    name: "Verification Report",
    period: "16 May – 22 May 2026",
    generated: "22 May 2026, 05:45 PM",
    type: "PDF",
  },
];

const SummaryCard = ({
  title,
  value,
  subtitle,
  icon: Icon,
}) => {
  return (
    <div className="rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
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

        <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
          <Icon size={18} />
        </div>
      </div>
    </div>
  );
};

const Reports = () => {
  return (
    <div className="w-full">

      {/* =====================================================
          PAGE HEADER
      ===================================================== */}

      <div className="mb-5">
        <h1 className="text-[22px] font-bold tracking-[-0.03em] text-[#18211D]">
          Reports
        </h1>

        <p className="mt-1 text-[11px] text-[#667085]">
          Generate and review tea collection operational reports.
        </p>
      </div>

      {/* =====================================================
          REPORT PERIOD
      ===================================================== */}

      <section className="rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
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

              <div className="flex h-10 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-3">
                <CalendarDays
                  size={14}
                  className="text-[#667085]"
                />

                <input
                  type="date"
                  defaultValue="2026-05-01"
                  className="bg-transparent text-[10px] text-[#475467] outline-none"
                />
              </div>
            </div>

            {/* TO */}

            <div>
              <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-wide text-[#98A2B3]">
                To
              </label>

              <div className="flex h-10 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-3">
                <CalendarDays
                  size={14}
                  className="text-[#667085]"
                />

                <input
                  type="date"
                  defaultValue="2026-05-23"
                  className="bg-transparent text-[10px] text-[#475467] outline-none"
                />
              </div>
            </div>

            <button
              type="button"
              className="h-10 rounded-xl bg-[#0B6B2D] px-5 text-[10px] font-semibold text-white transition hover:bg-[#095A26]"
            >
              Apply Period
            </button>
          </div>
        </div>
      </section>

      {/* =====================================================
          SUMMARY
      ===================================================== */}

      <section className="mt-5 grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">

        <SummaryCard
          title="Total Collections"
          value="3,486"
          subtitle="01 May – 23 May 2026"
          icon={ClipboardList}
        />

        <SummaryCard
          title="Total Net Weight"
          value="124,650 kg"
          subtitle="Verified collection weight"
          icon={Scale}
        />

        <SummaryCard
          title="Farmers Served"
          value="1,426"
          subtitle="Unique farmers"
          icon={Users}
        />

        <SummaryCard
          title="Verified Records"
          value="3,392"
          subtitle="97.3% of collections"
          icon={BadgeCheck}
        />
      </section>

      {/* =====================================================
          COLLECTION OVERVIEW CHART
      ===================================================== */}

      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h2 className="text-[14px] font-bold text-[#18211D]">
              Collection Overview
            </h2>

            <p className="mt-1 text-[9px] text-[#667085]">
              Monthly verified net tea leaf weight.
            </p>
          </div>

          <div className="flex items-center gap-2">
            <span className="h-2 w-2 rounded-full bg-[#0B6B2D]" />

            <span className="text-[9px] font-medium text-[#667085]">
              Net Weight
            </span>
          </div>
        </div>

        <div className="mt-5 h-[260px]">
          <ResponsiveContainer
            width="100%"
            height="100%"
          >
            <AreaChart
              data={monthlyData}
              margin={{
                top: 10,
                right: 10,
                left: -10,
                bottom: 0,
              }}
            >
              <defs>
                <linearGradient
                  id="reportWeight"
                  x1="0"
                  y1="0"
                  x2="0"
                  y2="1"
                >
                  <stop
                    offset="0%"
                    stopColor="#0B6B2D"
                    stopOpacity={0.15}
                  />

                  <stop
                    offset="100%"
                    stopColor="#0B6B2D"
                    stopOpacity={0}
                  />
                </linearGradient>
              </defs>

              <CartesianGrid
                stroke="#EEF2EF"
                strokeDasharray="3 3"
                vertical={false}
              />

              <XAxis
                dataKey="month"
                axisLine={false}
                tickLine={false}
                tick={{
                  fontSize: 10,
                  fill: "#98A2B3",
                }}
              />

              <YAxis
                axisLine={false}
                tickLine={false}
                tick={{
                  fontSize: 10,
                  fill: "#98A2B3",
                }}
                tickFormatter={(value) =>
                  `${Math.round(value / 1000)}k`
                }
              />

              <Tooltip />

              <Area
                type="monotone"
                dataKey="weight"
                stroke="#0B6B2D"
                strokeWidth={2.2}
                fill="url(#reportWeight)"
                dot={{
                  r: 3,
                  fill: "#FFFFFF",
                  stroke: "#0B6B2D",
                  strokeWidth: 2,
                }}
              />
            </AreaChart>
          </ResponsiveContainer>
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

          {reportTypes.map((report) => {
            const Icon = report.icon;

            return (
              <div
                key={report.title}
                className="group rounded-2xl border border-[#E7ECE9] bg-white p-5 transition hover:border-[#CFE1D4] hover:shadow-[0_3px_10px_rgba(16,24,40,0.04)]"
              >
                <div className="flex items-start justify-between gap-4">

                  <div className="flex gap-3">
                    <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
                      <Icon size={18} />
                    </div>

                    <div>
                      <h3 className="text-[12px] font-bold text-[#18211D]">
                        {report.title}
                      </h3>

                      <p className="mt-1 max-w-[430px] text-[9px] leading-4 text-[#667085]">
                        {report.description}
                      </p>
                    </div>
                  </div>

                  <ChevronRight
                    size={16}
                    className="mt-1 shrink-0 text-[#98A2B3] transition group-hover:translate-x-0.5 group-hover:text-[#0B6B2D]"
                  />
                </div>

                <div className="mt-5 flex items-center gap-2 border-t border-[#EEF1EF] pt-4">

                  <button
                    type="button"
                    className="flex items-center gap-2 rounded-lg bg-[#0B6B2D] px-3 py-2 text-[9px] font-semibold text-white transition hover:bg-[#095A26]"
                  >
                    <FileText size={13} />
                    Generate PDF
                  </button>

                  <button
                    type="button"
                    className="flex items-center gap-2 rounded-lg border border-[#E7ECE9] bg-white px-3 py-2 text-[9px] font-semibold text-[#475467] transition hover:bg-[#F8FAF9]"
                  >
                    <FileSpreadsheet size={13} />
                    Export Excel
                  </button>
                </div>
              </div>
            );
          })}
        </div>
      </section>

      {/* =====================================================
          RECENT REPORTS
      ===================================================== */}

      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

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
              {recentReports.map((report) => (
                <tr
                  key={`${report.name}-${report.generated}`}
                  className="transition hover:bg-[#FBFCFB]"
                >
                  <td className="border-b border-[#F0F2F1] px-5 py-4">
                    <div className="flex items-center gap-3">

                      <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-[#EDF6F0] text-[#0B6B2D]">
                        <FileText size={14} />
                      </div>

                      <span className="text-[10px] font-semibold text-[#18211D]">
                        {report.name}
                      </span>
                    </div>
                  </td>

                  <td className="border-b border-[#F0F2F1] px-5 py-4 text-[10px] text-[#667085]">
                    {report.period}
                  </td>

                  <td className="border-b border-[#F0F2F1] px-5 py-4 text-[10px] text-[#667085]">
                    {report.generated}
                  </td>

                  <td className="border-b border-[#F0F2F1] px-5 py-4">
                    <span className="rounded-md bg-[#F2F4F7] px-2 py-1 text-[9px] font-semibold text-[#475467]">
                      {report.type}
                    </span>
                  </td>

                  <td className="border-b border-[#F0F2F1] px-5 py-4">
                    <button
                      type="button"
                      className="flex h-8 w-8 items-center justify-center rounded-lg text-[#667085] transition hover:bg-[#EDF6F0] hover:text-[#0B6B2D]"
                      title="Download report"
                    >
                      <Download size={14} />
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
};

export default Reports;