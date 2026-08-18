import {
  Users,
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

const farmers = [
  {
    id: "FRM00125",
    name: "Kamal Perera",
    nic: "199012345678",
    phone: "+94 77 123 4567",
    area: "Bogawantalawa",
    totalWeight: "420.0 kg",
    collections: 18,
    status: "Active",
  },
  {
    id: "FRM00098",
    name: "Saman Wijesinghe",
    nic: "198845612345",
    phone: "+94 71 456 7821",
    area: "Hatton",
    totalWeight: "368.5 kg",
    collections: 15,
    status: "Active",
  },
  {
    id: "FRM00110",
    name: "Nimal Jayasuriya",
    nic: "199156781234",
    phone: "+94 76 245 9812",
    area: "Nuwara Eliya",
    totalWeight: "295.0 kg",
    collections: 12,
    status: "Inactive",
  },
  {
    id: "FRM00076",
    name: "Ruwan Bandara",
    nic: "199034567812",
    phone: "+94 75 881 2145",
    area: "Talawakelle",
    totalWeight: "512.5 kg",
    collections: 21,
    status: "Active",
  },
  {
    id: "FRM00045",
    name: "Ajantha Perera",
    nic: "198732145678",
    phone: "+94 77 625 3418",
    area: "Bogawantalawa",
    totalWeight: "446.0 kg",
    collections: 19,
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

const Farmers = () => {
  return (
    <div className="w-full">

      {/* ==========================================
          TOP ACTION
          Page title removed because Topbar handles it
      ========================================== */}

      <div className="mb-5 flex justify-end">
        <button
          type="button"
          className="flex items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 py-2.5 text-[11px] font-semibold text-white transition hover:bg-[#095A26]"
        >
          <Plus size={15} />
          Add Farmer
        </button>
      </div>

      {/* ==========================================
          SUMMARY CARDS
      ========================================== */}

      <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <SummaryCard
          title="Total Farmers"
          value="1,842"
          icon={Users}
        />

        <SummaryCard
          title="Active Farmers"
          value="1,726"
          icon={UserCheck}
        />

        <SummaryCard
          title="Inactive Farmers"
          value="116"
          icon={UserX}
          iconBg="bg-[#F2F4F7]"
          iconColor="text-[#667085]"
        />

        <SummaryCard
          title="New This Month"
          value="38"
          icon={UserPlus}
        />
      </section>

      {/* ==========================================
          SEARCH + FILTERS
      ========================================== */}

      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="flex flex-col gap-3 xl:flex-row xl:items-center">

          {/* Search */}

          <div className="flex h-10 flex-1 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-3">
            <Search
              size={16}
              className="shrink-0 text-[#98A2B3]"
            />

            <input
              type="text"
              placeholder="Search by Farmer ID, name, NIC or phone..."
              className="w-full border-none bg-transparent text-[11px] text-[#18211D] outline-none placeholder:text-[#98A2B3]"
            />
          </div>

          {/* Area */}

          <select className="h-10 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] text-[#475467] outline-none focus:border-[#0B6B2D]">
            <option>All Areas</option>
            <option>Bogawantalawa</option>
            <option>Hatton</option>
            <option>Nuwara Eliya</option>
            <option>Talawakelle</option>
          </select>

          {/* Status */}

          <select className="h-10 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] text-[#475467] outline-none focus:border-[#0B6B2D]">
            <option>All Status</option>
            <option>Active</option>
            <option>Inactive</option>
          </select>

          {/* Filter */}

          <button
            type="button"
            className="flex h-10 items-center justify-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] font-medium text-[#475467] transition hover:bg-[#F8FAF9]"
          >
            <SlidersHorizontal size={15} />
            Filters
          </button>
        </div>
      </section>

      {/* ==========================================
          FARMERS TABLE
      ========================================== */}

      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        {/* Table Header */}

        <div className="flex items-center justify-between border-b border-[#EEF1EF] px-5 py-4">
          <div>
            <h2 className="text-[14px] font-bold text-[#18211D]">
              Registered Farmers
            </h2>

            <p className="mt-1 text-[9px] text-[#667085]">
              Farmer accounts registered with the tea collection system.
            </p>
          </div>

          <span className="text-[10px] font-medium text-[#667085]">
            1,842 farmers
          </span>
        </div>

        {/* Table */}

        <div className="overflow-x-auto">
          <table className="w-full min-w-[1150px] border-collapse">
            <thead>
              <tr className="bg-[#FAFBFA]">
                {[
                  "Farmer ID",
                  "Farmer",
                  "NIC",
                  "Phone",
                  "Area",
                  "Monthly Weight",
                  "Collections",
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
              {farmers.map((farmer) => (
                <tr
                  key={farmer.id}
                  className="transition hover:bg-[#FBFCFB]"
                >
                  {/* Farmer ID */}

                  <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] font-semibold text-[#0B6B2D]">
                    {farmer.id}
                  </td>

                  {/* Farmer */}

                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <div className="flex items-center gap-3">
                      <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-[#EDF6F0] text-[10px] font-bold text-[#0B6B2D]">
                        {farmer.name.charAt(0)}
                      </div>

                      <p className="whitespace-nowrap text-[11px] font-semibold text-[#18211D]">
                        {farmer.name}
                      </p>
                    </div>
                  </td>

                  {/* NIC */}

                  <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] text-[#667085]">
                    {farmer.nic}
                  </td>

                  {/* Phone */}

                  <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] text-[#667085]">
                    {farmer.phone}
                  </td>

                  {/* Area */}

                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <div className="flex items-center gap-2">
                      <MapPin
                        size={13}
                        className="shrink-0 text-[#0B6B2D]"
                      />

                      <span className="whitespace-nowrap text-[10px] font-medium text-[#475467]">
                        {farmer.area}
                      </span>
                    </div>
                  </td>

                  {/* Monthly Weight */}

                  <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[11px] font-bold text-[#18211D]">
                    {farmer.totalWeight}
                  </td>

                  {/* Collections */}

                  <td className="border-b border-[#F0F2F1] px-5 py-3.5 text-[11px] font-semibold text-[#475467]">
                    {farmer.collections}
                  </td>

                  {/* Status */}

                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <StatusBadge status={farmer.status} />
                  </td>

                  {/* Actions */}

                  <td className="border-b border-[#F0F2F1] px-5 py-3.5">
                    <div className="flex items-center gap-1">

                      {/* View */}

                      <button
                        type="button"
                        title="View Farmer"
                        className="flex h-8 w-8 items-center justify-center rounded-lg text-[#667085] transition hover:bg-[#EDF6F0] hover:text-[#0B6B2D]"
                      >
                        <Eye size={15} />
                      </button>

                      {/* Edit */}

                      <button
                        type="button"
                        title="Edit Farmer"
                        className="flex h-8 w-8 items-center justify-center rounded-lg text-[#667085] transition hover:bg-[#EDF6F0] hover:text-[#0B6B2D]"
                      >
                        <Pencil size={14} />
                      </button>

                      {/* More */}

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

        {/* ==========================================
            PAGINATION
        ========================================== */}

        <div className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">
          <p className="text-[9px] text-[#98A2B3]">
            Showing 1 to 5 of 1,842 farmers
          </p>

          <div className="flex items-center gap-1">
            <button
              type="button"
              className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#667085] transition hover:bg-[#F8FAF9]"
            >
              <ChevronLeft size={14} />
            </button>

            <button
              type="button"
              className="flex h-8 w-8 items-center justify-center rounded-lg bg-[#0B6B2D] text-[10px] font-semibold text-white"
            >
              1
            </button>

            <button
              type="button"
              className="flex h-8 w-8 items-center justify-center rounded-lg text-[10px] text-[#667085] transition hover:bg-[#F5F7F6]"
            >
              2
            </button>

            <button
              type="button"
              className="flex h-8 w-8 items-center justify-center rounded-lg text-[10px] text-[#667085] transition hover:bg-[#F5F7F6]"
            >
              3
            </button>

            <span className="px-1 text-[10px] text-[#98A2B3]">
              ...
            </span>

            <button
              type="button"
              className="flex h-8 w-8 items-center justify-center rounded-lg text-[10px] text-[#667085] transition hover:bg-[#F5F7F6]"
            >
              369
            </button>

            <button
              type="button"
              className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#667085] transition hover:bg-[#F8FAF9]"
            >
              <ChevronRight size={14} />
            </button>
          </div>
        </div>
      </section>
    </div>
  );
};

export default Farmers;