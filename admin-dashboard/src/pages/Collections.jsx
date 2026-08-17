import {
  Search,
  SlidersHorizontal,
  Eye,
  ChevronLeft,
  ChevronRight,
  Scale,
  ClipboardList,
  BadgeCheck,
  Clock3,
} from "lucide-react";

const collections = [
  {
    id: "COL-2026-0523-001",
    farmerId: "FRM00125",
    farmer: "Kamal Perera",
    collectorId: "COL00125",
    collector: "Nimal Silva",
    grossWeight: "26.0 kg",
    bagCount: 1,
    deductions: "1.5 kg",
    netWeight: "24.5 kg",
    rate: "LKR 116.00",
    value: "LKR 2,842.00",
    date: "23 May 2026",
    time: "08:45 AM",
    status: "Verified",
  },
  {
    id: "COL-2026-0523-002",
    farmerId: "FRM00098",
    farmer: "Saman Wijesinghe",
    collectorId: "COL00125",
    collector: "Nimal Silva",
    grossWeight: "34.0 kg",
    bagCount: 1,
    deductions: "2.0 kg",
    netWeight: "32.0 kg",
    rate: "LKR 116.00",
    value: "LKR 3,712.00",
    date: "23 May 2026",
    time: "09:30 AM",
    status: "Verified",
  },
  {
    id: "COL-2026-0523-003",
    farmerId: "FRM00110",
    farmer: "Nimal Jayasuriya",
    collectorId: "COL00098",
    collector: "Sunil Perera",
    grossWeight: "20.0 kg",
    bagCount: 1,
    deductions: "2.0 kg",
    netWeight: "18.0 kg",
    rate: "LKR 116.00",
    value: "LKR 2,088.00",
    date: "23 May 2026",
    time: "10:15 AM",
    status: "Pending",
  },
  {
    id: "COL-2026-0523-004",
    farmerId: "FRM00076",
    farmer: "Ruwan Bandara",
    collectorId: "COL00110",
    collector: "Thilina Perera",
    grossWeight: "28.0 kg",
    bagCount: 1,
    deductions: "2.0 kg",
    netWeight: "26.0 kg",
    rate: "LKR 116.00",
    value: "LKR 3,016.00",
    date: "23 May 2026",
    time: "11:05 AM",
    status: "Verified",
  },
  {
    id: "COL-2026-0523-005",
    farmerId: "FRM00045",
    farmer: "Ajantha Perera",
    collectorId: "COL00076",
    collector: "Chathura Silva",
    grossWeight: "23.0 kg",
    bagCount: 1,
    deductions: "1.5 kg",
    netWeight: "21.5 kg",
    rate: "LKR 116.00",
    value: "LKR 2,494.00",
    date: "23 May 2026",
    time: "11:45 AM",
    status: "Rejected",
  },
];

const SummaryCard = ({
  title,
  value,
  icon: Icon,
  iconBg = "bg-[#EDF6F0]",
  iconColor = "text-[#0B6B2D]",
}) => {
  return (
    <div className="rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-[11px] font-medium text-[#667085]">
            {title}
          </p>

          <p className="mt-2 text-[24px] font-bold tracking-[-0.03em] text-[#18211D]">
            {value}
          </p>
        </div>

        <div
          className={`flex h-10 w-10 items-center justify-center rounded-xl ${iconBg} ${iconColor}`}
        >
          <Icon size={18} />
        </div>
      </div>
    </div>
  );
};

const StatusBadge = ({ status }) => {
  const styles = {
    Verified: "bg-[#EDF8F0] text-[#0B6B2D]",
    Pending: "bg-[#FFF7E8] text-[#B76E00]",
    Rejected: "bg-[#FFF1F0] text-[#D92D20]",
  };

  return (
    <span
      className={`inline-flex rounded-full px-2.5 py-1 text-[10px] font-semibold ${
        styles[status] || "bg-[#F2F4F7] text-[#667085]"
      }`}
    >
      {status}
    </span>
  );
};

const Collections = () => {
  return (
    <div className="w-full">
      {/* PAGE HEADER */}
      <div className="mb-5">
        <h1 className="text-[22px] font-bold tracking-[-0.03em] text-[#18211D]">
          Collections
        </h1>

        <p className="mt-1 text-[11px] text-[#667085]">
          Monitor and review tea leaf collection records.
        </p>
      </div>

      {/* SUMMARY */}
      <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <SummaryCard
          title="Today's Collections"
          value="148"
          icon={ClipboardList}
        />

        <SummaryCard
          title="Today's Net Weight"
          value="4,825.5 kg"
          icon={Scale}
        />

        <SummaryCard
          title="Verified"
          value="112"
          icon={BadgeCheck}
        />

        <SummaryCard
          title="Pending"
          value="32"
          icon={Clock3}
          iconBg="bg-[#FFF7E8]"
          iconColor="text-[#D97706]"
        />
      </section>

      {/* SEARCH & FILTERS */}
      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="flex flex-col gap-3 xl:flex-row xl:items-center">
          <div className="flex h-10 flex-1 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-3">
            <Search size={16} className="text-[#98A2B3]" />

            <input
              type="text"
              placeholder="Search collection ID, farmer or collector..."
              className="w-full border-none bg-transparent text-[11px] text-[#18211D] outline-none placeholder:text-[#98A2B3]"
            />
          </div>

          <select className="h-10 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] text-[#475467] outline-none">
            <option>All Status</option>
            <option>Verified</option>
            <option>Pending</option>
            <option>Rejected</option>
          </select>

          <select className="h-10 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] text-[#475467] outline-none">
            <option>Today</option>
            <option>Last 7 Days</option>
            <option>This Month</option>
            <option>Custom Date</option>
          </select>

          <button className="flex h-10 items-center justify-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] font-medium text-[#475467] transition hover:bg-[#F8FAF9]">
            <SlidersHorizontal size={15} />
            Filters
          </button>
        </div>
      </section>

      {/* TABLE */}
      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="flex items-center justify-between border-b border-[#EEF1EF] px-5 py-4">
          <div>
            <h2 className="text-[14px] font-bold text-[#18211D]">
              Collection Records
            </h2>

            <p className="mt-1 text-[9px] text-[#667085]">
              Tea collection records submitted through the collector application.
            </p>
          </div>

          <span className="text-[10px] font-medium text-[#667085]">
            148 records today
          </span>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[1450px] border-collapse">
            <thead>
              <tr className="bg-[#FAFBFA]">
                {[
                  "Collection ID",
                  "Farmer",
                  "Collector",
                  "Gross Weight",
                  "Bags",
                  "Deductions",
                  "Net Weight",
                  "Rate",
                  "Estimated Value",
                  "Date & Time",
                  "Status",
                  "Action",
                ].map((heading) => (
                  <th
                    key={heading}
                    className="border-b border-[#EEF1EF] px-4 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]"
                  >
                    {heading}
                  </th>
                ))}
              </tr>
            </thead>

            <tbody>
              {collections.map((item) => (
                <tr
                  key={item.id}
                  className="transition hover:bg-[#FBFCFB]"
                >
                  <td className="whitespace-nowrap border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] font-semibold text-[#0B6B2D]">
                    {item.id}
                  </td>

                  <td className="border-b border-[#F0F2F1] px-4 py-3.5">
                    <p className="whitespace-nowrap text-[11px] font-semibold text-[#18211D]">
                      {item.farmer}
                    </p>

                    <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                      {item.farmerId}
                    </p>
                  </td>

                  <td className="border-b border-[#F0F2F1] px-4 py-3.5">
                    <p className="whitespace-nowrap text-[10px] font-medium text-[#475467]">
                      {item.collector}
                    </p>

                    <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                      {item.collectorId}
                    </p>
                  </td>

                  <td className="border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] font-medium text-[#475467]">
                    {item.grossWeight}
                  </td>

                  <td className="border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] text-[#667085]">
                    {item.bagCount}
                  </td>

                  <td className="border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] text-[#D92D20]">
                    - {item.deductions}
                  </td>

                  <td className="border-b border-[#F0F2F1] px-4 py-3.5 text-[11px] font-bold text-[#0B6B2D]">
                    {item.netWeight}
                  </td>

                  <td className="whitespace-nowrap border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] text-[#667085]">
                    {item.rate}
                  </td>

                  <td className="whitespace-nowrap border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] font-semibold text-[#18211D]">
                    {item.value}
                  </td>

                  <td className="whitespace-nowrap border-b border-[#F0F2F1] px-4 py-3.5">
                    <p className="text-[10px] font-medium text-[#475467]">
                      {item.date}
                    </p>

                    <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                      {item.time}
                    </p>
                  </td>

                  <td className="border-b border-[#F0F2F1] px-4 py-3.5">
                    <StatusBadge status={item.status} />
                  </td>

                  <td className="border-b border-[#F0F2F1] px-4 py-3.5">
                    <button
                      type="button"
                      title="View Collection"
                      className="flex items-center gap-1.5 rounded-lg px-2 py-1.5 text-[10px] font-semibold text-[#0B6B2D] transition hover:bg-[#EDF6F0]"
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
            <button className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#667085] hover:bg-[#F8FAF9]">
              <ChevronLeft size={14} />
            </button>

            <button className="flex h-8 w-8 items-center justify-center rounded-lg bg-[#0B6B2D] text-[10px] font-semibold text-white">
              1
            </button>

            <button className="flex h-8 w-8 items-center justify-center rounded-lg text-[10px] text-[#667085] hover:bg-[#F5F7F6]">
              2
            </button>

            <button className="flex h-8 w-8 items-center justify-center rounded-lg text-[10px] text-[#667085] hover:bg-[#F5F7F6]">
              3
            </button>

            <button className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#667085] hover:bg-[#F8FAF9]">
              <ChevronRight size={14} />
            </button>
          </div>
        </div>
      </section>
    </div>
  );
};

export default Collections;