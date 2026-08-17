import {
  UserRound,
  UserCheck,
  UserX,
  UserPlus,
  Search,
  SlidersHorizontal,
  Plus,
  Eye,
  Pencil,
  MoreHorizontal,
  ChevronLeft,
  ChevronRight,
  MapPin,
} from "lucide-react";

const collectors = [
  {
    id: "COL00125",
    name: "Nimal Silva",
    nic: "199012345678",
    phone: "+94 77 123 4567",
    route: "Bogawantalawa - Route 02",
    center: "Bogawantalawa Center",
    collections: 36,
    status: "Active",
  },
  {
    id: "COL00098",
    name: "Sunil Perera",
    nic: "198845612345",
    phone: "+94 71 456 7821",
    route: "Hatton - Route 01",
    center: "Hatton Collection Center",
    collections: 29,
    status: "Active",
  },
  {
    id: "COL00110",
    name: "Thilina Perera",
    nic: "199156781234",
    phone: "+94 76 245 9812",
    route: "Nuwara Eliya - Route 03",
    center: "Nuwara Eliya Center",
    collections: 0,
    status: "Inactive",
  },
  {
    id: "COL00076",
    name: "Chathura Silva",
    nic: "199034567812",
    phone: "+94 75 881 2145",
    route: "Talawakelle - Route 01",
    center: "Talawakelle Center",
    collections: 24,
    status: "Active",
  },
  {
    id: "COL00045",
    name: "Ruwan Fernando",
    nic: "198732145678",
    phone: "+94 77 625 3418",
    route: "Bogawantalawa - Route 04",
    center: "Bogawantalawa Center",
    collections: 31,
    status: "Active",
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
  const active = status === "Active";

  return (
    <span
      className={`inline-flex rounded-full px-2.5 py-1 text-[10px] font-semibold ${
        active
          ? "bg-[#EDF8F0] text-[#0B6B2D]"
          : "bg-[#F2F4F7] text-[#667085]"
      }`}
    >
      {status}
    </span>
  );
};

const Collectors = () => {
  return (
    <div className="w-full">
      {/* PAGE HEADER */}
      <div className="mb-5 flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-[22px] font-bold tracking-[-0.03em] text-[#18211D]">
            Collectors
          </h1>

          <p className="mt-1 text-[11px] text-[#667085]">
            Manage tea collectors, assigned routes and collection centers.
          </p>
        </div>

        <button
          type="button"
          className="flex items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 py-2.5 text-[11px] font-semibold text-white transition hover:bg-[#095A26]"
        >
          <Plus size={15} />
          Add Collector
        </button>
      </div>

      {/* SUMMARY CARDS */}
      <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <SummaryCard
          title="Total Collectors"
          value="64"
          icon={UserRound}
        />

        <SummaryCard
          title="Active Collectors"
          value="58"
          icon={UserCheck}
        />

        <SummaryCard
          title="Inactive Collectors"
          value="6"
          icon={UserX}
          iconBg="bg-[#F2F4F7]"
          iconColor="text-[#667085]"
        />

        <SummaryCard
          title="New This Month"
          value="4"
          icon={UserPlus}
        />
      </section>

      {/* SEARCH AND FILTERS */}
      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="flex flex-col gap-3 xl:flex-row xl:items-center">
          <div className="flex h-10 flex-1 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-3">
            <Search size={16} className="text-[#98A2B3]" />

            <input
              type="text"
              placeholder="Search by Collector ID, name or NIC..."
              className="w-full border-none bg-transparent text-[11px] text-[#18211D] outline-none placeholder:text-[#98A2B3]"
            />
          </div>

          <select className="h-10 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] text-[#475467] outline-none">
            <option>All Areas</option>
            <option>Bogawantalawa</option>
            <option>Hatton</option>
            <option>Nuwara Eliya</option>
            <option>Talawakelle</option>
          </select>

          <select className="h-10 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] text-[#475467] outline-none">
            <option>All Status</option>
            <option>Active</option>
            <option>Inactive</option>
          </select>

          <button className="flex h-10 items-center justify-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] font-medium text-[#475467] transition hover:bg-[#F8FAF9]">
            <SlidersHorizontal size={15} />
            Filters
          </button>
        </div>
      </section>

      {/* COLLECTORS TABLE */}
      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="flex items-center justify-between border-b border-[#EEF1EF] px-5 py-4">
          <div>
            <h2 className="text-[14px] font-bold text-[#18211D]">
              Registered Collectors
            </h2>

            <p className="mt-1 text-[9px] text-[#667085]">
              Collector accounts and operational assignments.
            </p>
          </div>

          <span className="text-[10px] font-medium text-[#667085]">
            64 collectors
          </span>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[1150px] border-collapse">
            <thead>
              <tr className="bg-[#FAFBFA]">
                {[
                  "Collector ID",
                  "Collector",
                  "NIC",
                  "Phone",
                  "Assigned Route / Area",
                  "Collection Center",
                  "Today's Collections",
                  "Status",
                  "Actions",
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
              {collectors.map((collector) => (
                <tr
                  key={collector.id}
                  className="transition hover:bg-[#FBFCFB]"
                >
                  {/* ID */}
                  <td className="border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] font-semibold text-[#0B6B2D]">
                    {collector.id}
                  </td>

                  {/* COLLECTOR */}
                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <div className="flex items-center gap-3">
                      <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-[#EDF6F0] text-[10px] font-bold text-[#0B6B2D]">
                        {collector.name.charAt(0)}
                      </div>

                      <p className="whitespace-nowrap text-[11px] font-semibold text-[#18211D]">
                        {collector.name}
                      </p>
                    </div>
                  </td>

                  {/* NIC */}
                  <td className="border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] text-[#667085]">
                    {collector.nic}
                  </td>

                  {/* PHONE */}
                  <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] text-[#667085]">
                    {collector.phone}
                  </td>

                  {/* ROUTE */}
                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <div className="flex items-center gap-2">
                      <MapPin
                        size={13}
                        className="shrink-0 text-[#0B6B2D]"
                      />

                      <span className="text-[10px] font-medium text-[#475467]">
                        {collector.route}
                      </span>
                    </div>
                  </td>

                  {/* CENTER */}
                  <td className="border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] text-[#475467]">
                    {collector.center}
                  </td>

                  {/* TODAY COLLECTIONS */}
                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <span className="text-[12px] font-bold text-[#18211D]">
                      {collector.collections}
                    </span>
                  </td>

                  {/* STATUS */}
                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <StatusBadge status={collector.status} />
                  </td>

                  {/* ACTIONS */}
                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <div className="flex items-center gap-1">
                      <button
                        type="button"
                        title="View Collector"
                        className="flex h-8 w-8 items-center justify-center rounded-lg text-[#667085] transition hover:bg-[#EDF6F0] hover:text-[#0B6B2D]"
                      >
                        <Eye size={15} />
                      </button>

                      <button
                        type="button"
                        title="Edit Collector"
                        className="flex h-8 w-8 items-center justify-center rounded-lg text-[#667085] transition hover:bg-[#EDF6F0] hover:text-[#0B6B2D]"
                      >
                        <Pencil size={14} />
                      </button>

                      <button
                        type="button"
                        title="More"
                        className="flex h-8 w-8 items-center justify-center rounded-lg text-[#667085] transition hover:bg-[#F5F7F6] hover:text-[#18211D]"
                      >
                        <MoreHorizontal size={16} />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* PAGINATION */}
        <div className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">
          <p className="text-[9px] text-[#98A2B3]">
            Showing 1 to 5 of 64 collectors
          </p>

          <div className="flex items-center gap-1">
            <button className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#667085] transition hover:bg-[#F8FAF9]">
              <ChevronLeft size={14} />
            </button>

            <button className="flex h-8 w-8 items-center justify-center rounded-lg bg-[#0B6B2D] text-[10px] font-semibold text-white">
              1
            </button>

            <button className="flex h-8 w-8 items-center justify-center rounded-lg text-[10px] text-[#667085] transition hover:bg-[#F5F7F6]">
              2
            </button>

            <button className="flex h-8 w-8 items-center justify-center rounded-lg text-[10px] text-[#667085] transition hover:bg-[#F5F7F6]">
              3
            </button>

            <button className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#667085] transition hover:bg-[#F8FAF9]">
              <ChevronRight size={14} />
            </button>
          </div>
        </div>
      </section>
    </div>
  );
};

export default Collectors;