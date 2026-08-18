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
  MapPin,
  Clock3,
  ShieldCheck,
} from "lucide-react";

import {
  ResponsiveContainer,
  AreaChart,
  Area,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  PieChart,
  Pie,
  Cell,
} from "recharts";

import tealand from "../assets/images/tealand.jpg";

/* =========================================================
   TEMPORARY DATA
========================================================= */

const trendData = [
  { day: "17 May", weight: 2450 },
  { day: "18 May", weight: 3120 },
  { day: "19 May", weight: 2980 },
  { day: "20 May", weight: 3760 },
  { day: "21 May", weight: 4120 },
  { day: "22 May", weight: 5320 },
  { day: "23 May", weight: 4825 },
];

const statusData = [
  { name: "Verified", value: 76, color: "#0B6B2D" },
  { name: "Pending", value: 18, color: "#F59E0B" },
  { name: "Rejected", value: 6, color: "#E05252" },
];

const pendingRecords = [
  {
    id: "COL-2026-0523-045",
    farmer: "Kamal Perera",
    collector: "Nimal Silva",
    weight: "24.5 kg",
    time: "08:45 AM",
  },
  {
    id: "COL-2026-0523-046",
    farmer: "Saman Wijesinghe",
    collector: "Nimal Silva",
    weight: "32.0 kg",
    time: "09:30 AM",
  },
  {
    id: "COL-2026-0523-047",
    farmer: "Nimal Jayasuriya",
    collector: "Sunil Perera",
    weight: "18.0 kg",
    time: "10:15 AM",
  },
];

const recentCollections = [
  {
    id: "COL-2026-0523-001",
    farmer: "Kamal Perera",
    collector: "Nimal Silva",
    weight: "24.5 kg",
    date: "23 May 2026",
    time: "08:45 AM",
    status: "Verified",
  },
  {
    id: "COL-2026-0523-002",
    farmer: "Saman Wijesinghe",
    collector: "Nimal Silva",
    weight: "32.0 kg",
    date: "23 May 2026",
    time: "09:30 AM",
    status: "Verified",
  },
  {
    id: "COL-2026-0523-003",
    farmer: "Nimal Jayasuriya",
    collector: "Sunil Perera",
    weight: "18.0 kg",
    date: "23 May 2026",
    time: "10:15 AM",
    status: "Pending",
  },
  {
    id: "COL-2026-0523-004",
    farmer: "Ruwan Bandara",
    collector: "Thilina Perera",
    weight: "26.0 kg",
    date: "23 May 2026",
    time: "11:05 AM",
    status: "Verified",
  },
  {
    id: "COL-2026-0523-005",
    farmer: "Ajantha Perera",
    collector: "Chathura Silva",
    weight: "21.5 kg",
    date: "23 May 2026",
    time: "11:45 AM",
    status: "Verified",
  },
];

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

      <div className="mt-4 flex items-center gap-1.5">
        {positive ? (
          <ArrowUpRight size={14} className="text-[#16803C]" />
        ) : (
          <ArrowDownRight size={14} className="text-[#D97706]" />
        )}

        <span
          className={`text-[10px] font-semibold ${
            positive ? "text-[#16803C]" : "text-[#D97706]"
          }`}
        >
          {change}
        </span>
      </div>
    </div>
  );
};

/* =========================================================
   STATUS BADGE
========================================================= */

const StatusBadge = ({ status }) => {
  const styles = {
    Verified: "bg-[#E5F2E9] text-[#0B6B2D]",
    Pending: "bg-[#FFF4E5] text-[#B76E00]",
    Rejected: "bg-[#FDECEC] text-[#C83E3E]",
  };

  return (
    <span
      className={`inline-flex rounded-full px-2.5 py-1 text-[10px] font-semibold ${
        styles[status] || "bg-gray-100 text-gray-600"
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
    <div className="rounded-xl border border-[#DDE7E0] bg-white px-3 py-2 shadow-xl">
      <p className="text-[10px] text-[#667085]">
        {label}
      </p>

      <p className="mt-1 text-[12px] font-bold text-[#0B6B2D]">
        {payload[0].value.toLocaleString()} kg
      </p>
    </div>
  );
};

/* =========================================================
   DASHBOARD
========================================================= */

const Dashboard = () => {
  return (
    <div className="w-full">
      {/* =====================================================
          REPORT ACTION
      ===================================================== */}

      <div className="mb-5 flex justify-end">
        <button
          type="button"
          className="flex items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 py-2.5 text-[11px] font-semibold text-white shadow-sm transition hover:bg-[#075523]"
        >
          <FileText size={15} />
          Generate Report
        </button>
      </div>

      {/* =====================================================
          KPI CARDS
      ===================================================== */}

      <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard
          title="Total Farmers"
          value="1,842"
          icon={Users}
          change="+28 from last month"
        />

        <StatCard
          title="Active Collectors"
          value="58"
          icon={UserRound}
          change="+6 from last month"
        />

        <StatCard
          title="Today's Net Weight"
          value="4,825.5 kg"
          icon={Scale}
          change="+720.3 kg from yesterday"
        />

        <StatCard
          title="Pending Verifications"
          value="32"
          icon={BadgeCheck}
          change="8 fewer than yesterday"
          positive={false}
          warning
        />
      </section>

      {/* =====================================================
          COLLECTION TREND + TEA IMAGE
      ===================================================== */}

      <section className="mt-5 grid grid-cols-1 gap-5 xl:grid-cols-[1.55fr_0.75fr]">
        {/* COLLECTION TREND */}

        <div className="rounded-2xl border border-[#DDE7E0] bg-white p-5 shadow-[0_3px_14px_rgba(16,24,40,0.045)]">
          <div className="flex items-center justify-between">
            <div>
              <h2 className="text-[16px] font-bold text-[#17211C]">
                Collection Trend
              </h2>

              <p className="mt-1 text-[10px] text-[#667085]">
                Daily net tea leaf collection
              </p>
            </div>

            <select className="rounded-xl border border-[#DDE7E0] bg-white px-3 py-2 text-[10px] font-medium text-[#475467] outline-none">
              <option>Last 7 Days</option>
              <option>This Month</option>
              <option>Last Month</option>
            </select>
          </div>

          <div className="mt-6 h-[285px] w-full">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart
                data={trendData}
                margin={{
                  top: 10,
                  right: 8,
                  left: -20,
                  bottom: 0,
                }}
              >
                <defs>
                  <linearGradient
                    id="collectionFill"
                    x1="0"
                    y1="0"
                    x2="0"
                    y2="1"
                  >
                    <stop
                      offset="0%"
                      stopColor="#0B6B2D"
                      stopOpacity={0.2}
                    />

                    <stop
                      offset="100%"
                      stopColor="#0B6B2D"
                      stopOpacity={0.01}
                    />
                  </linearGradient>
                </defs>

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
                  tickFormatter={(value) => `${value / 1000}k`}
                />

                <Tooltip content={<CustomTooltip />} />

                <Area
                  type="monotone"
                  dataKey="weight"
                  stroke="#0B6B2D"
                  strokeWidth={2.5}
                  fill="url(#collectionFill)"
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
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* TEA COLLECTION AREA */}

        <div className="overflow-hidden rounded-2xl border border-[#DDE7E0] bg-white shadow-[0_3px_14px_rgba(16,24,40,0.045)]">
          <div className="relative h-[250px] overflow-hidden bg-[#0B6B2D]">
            <img
              src={tealand}
              alt="Tea plantation"
              className="h-full w-full object-cover"
            />

            <div className="absolute inset-0 bg-gradient-to-t from-[#052E17]/90 via-black/15 to-black/5" />

            <div className="absolute left-4 top-4">
              <span className="inline-flex items-center gap-1.5 rounded-full bg-white/90 px-3 py-1.5 text-[9px] font-semibold text-[#0B6B2D] backdrop-blur-sm">
                <MapPin size={12} />
                Collection Area
              </span>
            </div>

            <div className="absolute bottom-5 left-5 text-white">
              <h3 className="text-[21px] font-bold">
                Bogawantalawa
              </h3>

              <p className="mt-1 text-[10px] text-white/80">
                Nuwara Eliya District
              </p>
            </div>
          </div>

          <div className="grid grid-cols-2 divide-x divide-[#DDE7E0] bg-white p-5">
            <div>
              <p className="text-[9px] font-medium text-[#98A2B3]">
                Active Collectors
              </p>

              <p className="mt-1.5 text-[18px] font-bold text-[#17211C]">
                12
              </p>
            </div>

            <div className="pl-5">
              <p className="text-[9px] font-medium text-[#98A2B3]">
                Today's Weight
              </p>

              <p className="mt-1.5 text-[18px] font-bold text-[#0B6B2D]">
                1,248.5 kg
              </p>
            </div>
          </div>
        </div>
      </section>

      {/* =====================================================
          PENDING VERIFICATIONS + COLLECTION STATUS
      ===================================================== */}

      <section className="mt-5 grid grid-cols-1 gap-5 xl:grid-cols-[1.35fr_0.65fr]">
        {/* PENDING */}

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
              className="flex items-center gap-1 text-[10px] font-semibold text-[#0B6B2D]"
            >
              View All
              <ChevronRight size={14} />
            </button>
          </div>

          <div className="mt-4 divide-y divide-[#EDF1EE]">
            {pendingRecords.map((record) => (
              <div
                key={record.id}
                className="flex flex-wrap items-center gap-4 py-4"
              >
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-[#FFF4E5] text-[#D97706]">
                  <Clock3 size={17} />
                </div>

                <div className="min-w-[150px] flex-1">
                  <p className="text-[11px] font-bold text-[#17211C]">
                    {record.farmer}
                  </p>

                  <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                    {record.id}
                  </p>
                </div>

                <div className="min-w-[120px]">
                  <p className="text-[9px] text-[#98A2B3]">
                    Collector
                  </p>

                  <p className="mt-0.5 text-[10px] font-medium text-[#475467]">
                    {record.collector}
                  </p>
                </div>

                <div>
                  <p className="text-[11px] font-bold text-[#0B6B2D]">
                    {record.weight}
                  </p>

                  <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                    {record.time}
                  </p>
                </div>

                <StatusBadge status="Pending" />

                <button
                  type="button"
                  className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#DDE7E0] text-[#667085] transition hover:bg-[#E5F2E9] hover:text-[#0B6B2D]"
                >
                  <Eye size={15} />
                </button>
              </div>
            ))}
          </div>

          <button
            type="button"
            className="mt-3 flex w-full items-center justify-center gap-2 rounded-xl border border-[#BFD8C6] bg-[#F4F9F5] py-2.5 text-[10px] font-semibold text-[#0B6B2D] transition hover:bg-[#E5F2E9]"
          >
            <ShieldCheck size={15} />
            Review All Pending Verifications
          </button>
        </div>

        {/* COLLECTION STATUS */}

        <div className="rounded-2xl border border-[#DDE7E0] bg-white p-5 shadow-[0_3px_14px_rgba(16,24,40,0.045)]">
          <h2 className="text-[16px] font-bold text-[#17211C]">
            Collection Status
          </h2>

          <p className="mt-1 text-[10px] text-[#667085]">
            Today's verification overview
          </p>

          <div className="relative mx-auto mt-4 h-[205px]">
            <ResponsiveContainer width="100%" height="100%">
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
                  {statusData.map((item) => (
                    <Cell
                      key={item.name}
                      fill={item.color}
                    />
                  ))}
                </Pie>
              </PieChart>
            </ResponsiveContainer>

            <div className="pointer-events-none absolute inset-0 flex items-center justify-center">
              <div className="text-center">
                <p className="text-[27px] font-bold text-[#17211C]">
                  148
                </p>

                <p className="text-[9px] text-[#667085]">
                  Collections
                </p>
              </div>
            </div>
          </div>

          <div className="mt-2 space-y-3">
            {statusData.map((item) => (
              <div
                key={item.name}
                className="flex items-center justify-between"
              >
                <div className="flex items-center gap-2">
                  <span
                    className="h-2.5 w-2.5 rounded-full"
                    style={{
                      backgroundColor: item.color,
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
            ))}
          </div>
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
            className="flex items-center gap-1 text-[10px] font-semibold text-[#0B6B2D]"
          >
            View All
            <ChevronRight size={14} />
          </button>
        </div>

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
                ].map((heading) => (
                  <th
                    key={heading}
                    className="border-b border-[#EDF1EE] px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]"
                  >
                    {heading}
                  </th>
                ))}
              </tr>
            </thead>

            <tbody>
              {recentCollections.map((item) => (
                <tr
                  key={item.id}
                  className="transition hover:bg-[#FAFCFA]"
                >
                  <td className="border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] font-semibold text-[#475467]">
                    {item.id}
                  </td>

                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <p className="text-[11px] font-semibold text-[#17211C]">
                      {item.farmer}
                    </p>
                  </td>

                  <td className="border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] text-[#667085]">
                    {item.collector}
                  </td>

                  <td className="border-b border-[#F0F2F1] px-5 py-3.5 text-[11px] font-bold text-[#0B6B2D]">
                    {item.weight}
                  </td>

                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <p className="text-[10px] font-medium text-[#475467]">
                      {item.date}
                    </p>

                    <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                      {item.time}
                    </p>
                  </td>

                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <StatusBadge status={item.status} />
                  </td>

                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <button
                      type="button"
                      className="flex items-center gap-1.5 rounded-lg px-2 py-1.5 text-[10px] font-semibold text-[#0B6B2D] transition hover:bg-[#E5F2E9]"
                    >
                      <Eye size={14} />
                      View
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* PAGINATION */}

        <div className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">
          <p className="text-[9px] text-[#98A2B3]">
            Showing 1 to 5 of 148 collections
          </p>

          <div className="flex items-center gap-1">
            <button
              type="button"
              className="flex h-8 min-w-8 items-center justify-center rounded-lg border border-[#DDE7E0] px-2 text-[9px] text-[#667085] transition hover:bg-[#F7FAF8]"
            >
              Previous
            </button>

            <button
              type="button"
              className="flex h-8 w-8 items-center justify-center rounded-lg bg-[#0B6B2D] text-[9px] font-semibold text-white"
            >
              1
            </button>

            <button
              type="button"
              className="flex h-8 w-8 items-center justify-center rounded-lg text-[9px] text-[#667085] hover:bg-[#F7FAF8]"
            >
              2
            </button>

            <button
              type="button"
              className="flex h-8 w-8 items-center justify-center rounded-lg text-[9px] text-[#667085] hover:bg-[#F7FAF8]"
            >
              3
            </button>

            <button
              type="button"
              className="flex h-8 min-w-8 items-center justify-center rounded-lg border border-[#DDE7E0] px-2 text-[9px] text-[#667085] transition hover:bg-[#F7FAF8]"
            >
              Next
            </button>
          </div>
        </div>
      </section>
    </div>
  );
};

export default Dashboard;