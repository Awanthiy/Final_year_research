import {
  UserRound,
  UserCheck,
  UserX,
  MapPinned,
  Search,
  Plus,
  Eye,
  ChevronLeft,
  ChevronRight,
  ChevronDown,
  Check,
  MapPin,
  RefreshCw,
  X,
} from "lucide-react";

import {
  useNavigate,
  useSearchParams,
} from "react-router-dom";

import {
  useEffect,
  useMemo,
  useState,
} from "react";

const API_URL =
  "https://final-year-research-rust.vercel.app/api/admin/collectors";

/* =========================================================
   BALANGODA AREA LIST
========================================================= */

const BALANGODA_AREAS = [
  "Balangoda",
  "Pambahinna",
  "Imbulpe",
  "Kaltota",
  "Weligepola",
  "Rajawaka",
  "Opanayake",
  "Belihuloya",
  "Samanalawewa",
  "Kiriella",
];

/* =========================================================
   STATUS OPTIONS
========================================================= */

const STATUS_OPTIONS = [
  { value: "All Status", label: "All Status" },
  { value: "active", label: "Active" },
  { value: "inactive", label: "Inactive" },
];

/* =========================================================
   CUSTOM DROPDOWN (same style as Farmers page)
========================================================= */

function CustomDropdown({
  value,
  onChange,
  options,
  icon: Icon,
  placeholder,
}) {
  const [open, setOpen] = useState(false);

  const selected = options.find(
    (option) => option.value === value
  );

  return (
    <div className="relative">
      <button
        type="button"
        onClick={() =>
          setOpen((prev) => !prev)
        }
        className="h-10 w-full min-w-[180px] rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-4 text-[11px] text-[#18211D] transition hover:border-[#0B6B2D]"
      >
        <div className="flex items-center justify-between gap-3">
          <div className="flex min-w-0 items-center gap-2">
            {Icon && (
              <Icon
                size={14}
                className="flex-shrink-0 text-[#98A2B3]"
              />
            )}

            <span className="truncate">
              {selected?.label ||
                placeholder}
            </span>
          </div>

          <ChevronDown
            size={14}
            className={`flex-shrink-0 transition-transform ${
              open ? "rotate-180" : ""
            }`}
          />
        </div>
      </button>

      {open && (
        <>
          <div
            className="fixed inset-0 z-10"
            onClick={() =>
              setOpen(false)
            }
          />

          <div className="absolute z-20 mt-2 max-h-72 w-full overflow-y-auto rounded-xl border border-[#E7ECE9] bg-white shadow-lg">
            {options.length === 0 ? (
              <div className="px-4 py-3 text-[10px] text-[#98A2B3]">
                No options available
              </div>
            ) : (
              options.map((option) => (
                <button
                  key={option.value}
                  type="button"
                  onClick={() => {
                    onChange(option.value);
                    setOpen(false);
                  }}
                  className="flex w-full items-center justify-between gap-3 px-4 py-2.5 text-left text-[10px] text-[#475467] transition hover:bg-[#EDF8F0]"
                >
                  <span className="truncate">
                    {option.label}
                  </span>

                  {value ===
                    option.value && (
                    <Check
                      size={14}
                      className="flex-shrink-0 text-[#0B6B2D]"
                    />
                  )}
                </button>
              ))
            )}
          </div>
        </>
      )}
    </div>
  );
}

/* =========================================================
   SUMMARY CARD
========================================================= */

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

/* =========================================================
   STATUS BADGE
========================================================= */

const StatusBadge = ({ status }) => {
  const normalized = String(status || "").toLowerCase();

  const styles = {
    active: "bg-[#EDF8F0] text-[#0B6B2D]",
    inactive: "bg-[#F2F4F7] text-[#667085]",
  };

  return (
    <span
      className={`inline-flex rounded-full px-2.5 py-1 text-[9px] font-semibold ${
        styles[normalized] ||
        "bg-[#F2F4F7] text-[#667085]"
      }`}
    >
      {normalized
        ? normalized.charAt(0).toUpperCase() +
          normalized.slice(1)
        : "Unknown"}
    </span>
  );
};

/* =========================================================
   ROUTE DISPLAY
========================================================= */

const RouteDisplay = ({ route }) => {
  if (!route) {
    return (
      <span className="inline-flex rounded-full bg-[#FFF4E5] px-2.5 py-1 text-[9px] font-semibold text-[#B76E00]">
        Not Assigned
      </span>
    );
  }

  return (
    <div className="flex items-center gap-2">

      <MapPin
        size={13}
        className="shrink-0 text-[#0B6B2D]"
      />

      <span className="whitespace-nowrap text-[10px] font-medium text-[#475467]">
        {route}
      </span>

    </div>
  );
};

/* =========================================================
   MAIN COMPONENT
========================================================= */

const Collectors = () => {
  const navigate = useNavigate();

  const [searchParams, setSearchParams] =
    useSearchParams();

  const [collectors, setCollectors] =
    useState([]);

  /*
   * Search value comes from URL too.
   *
   * Example:
   * /collectors?search=COL001
   */
  const [searchText, setSearchText] =
    useState(
      searchParams.get("search") || ""
    );

  const [selectedArea, setSelectedArea] =
    useState("All Areas");

  const [selectedStatus, setSelectedStatus] =
    useState("All Status");

  const [isLoading, setIsLoading] =
    useState(true);

  const [isRefreshing, setIsRefreshing] =
    useState(false);

  const [error, setError] =
    useState("");

  /* =======================================================
     LOAD COLLECTORS
  ======================================================= */

  const loadCollectors = async (
    showRefreshState = false
  ) => {
    try {
      if (showRefreshState) {
        setIsRefreshing(true);
      } else {
        setIsLoading(true);
      }

      setError("");

      const response =
        await fetch(API_URL);

      const data =
        await response.json();

      if (
        !response.ok ||
        !data.success
      ) {
        throw new Error(
          data.message ||
            "Failed to load collectors"
        );
      }

      setCollectors(
        data.collectors || []
      );
    } catch (err) {
      console.error(
        "Load collectors error:",
        err
      );

      setError(
        err.message ||
          "Could not load collectors."
      );
    } finally {
      setIsLoading(false);
      setIsRefreshing(false);
    }
  };

  /* =======================================================
     INITIAL LOAD
  ======================================================= */

  useEffect(() => {
    loadCollectors();
  }, []);

  /* =======================================================
     SYNC URL SEARCH -> INPUT
  ======================================================= */

  useEffect(() => {
    const urlSearch =
      searchParams.get("search") || "";

    setSearchText(urlSearch);
  }, [searchParams]);

  /* =======================================================
     SEARCH HANDLER
  ======================================================= */

  const handleSearchChange = (event) => {
    const value =
      event.target.value;

    setSearchText(value);

    const params =
      new URLSearchParams(
        searchParams
      );

    if (value.trim()) {
      params.set(
        "search",
        value
      );
    } else {
      params.delete("search");
    }

    setSearchParams(
      params,
      {
        replace: true,
      }
    );
  };

  /* =======================================================
     CLEAR SEARCH
  ======================================================= */

  const clearSearch = () => {
    setSearchText("");

    const params =
      new URLSearchParams(
        searchParams
      );

    params.delete("search");

    setSearchParams(
      params,
      {
        replace: true,
      }
    );
  };

  /* =======================================================
     SUMMARY DATA
  ======================================================= */

  const totalCollectors =
    collectors.length;

  const activeCollectors =
    collectors.filter(
      (collector) =>
        String(
          collector.status
        ).toLowerCase() ===
        "active"
    ).length;

  const inactiveCollectors =
    collectors.filter(
      (collector) =>
        String(
          collector.status
        ).toLowerCase() ===
        "inactive"
    ).length;

  const unassignedCollectors =
    collectors.filter(
      (collector) =>
        !collector.route_id
    ).length;

  /* =======================================================
     AREA OPTIONS (for custom dropdown)
  ======================================================= */

  const areaOptions = useMemo(
    () => [
      { value: "All Areas", label: "All Areas" },
      ...BALANGODA_AREAS.map((area) => ({
        value: area,
        label: area,
      })),
    ],
    []
  );

  /* =======================================================
     FILTER COLLECTORS
  ======================================================= */

  const filteredCollectors =
    useMemo(() => {
      const search =
        searchText
          .trim()
          .toLowerCase();

      return collectors.filter(
        (collector) => {

          /* -----------------------------------------------
             SEARCH
          ------------------------------------------------ */

          const searchableValues = [
            collector.collector_id,
            collector.full_name,
            collector.nic_number,
            collector.phone_number,
            collector.route_name,
            collector.collection_center,
            collector.district,
          ];

          const matchesSearch =
            !search ||
            searchableValues
              .filter(Boolean)
              .join(" ")
              .toLowerCase()
              .includes(search);

          /* -----------------------------------------------
             STATUS
          ------------------------------------------------ */

          const matchesStatus =
            selectedStatus ===
              "All Status" ||
            String(
              collector.status
            ).toLowerCase() ===
              selectedStatus.toLowerCase();

          /* -----------------------------------------------
             AREA
          ------------------------------------------------ */

          const matchesArea =
            selectedArea ===
              "All Areas" ||
            String(
              collector.district || ""
            )
              .trim()
              .toLowerCase() ===
              selectedArea.toLowerCase();

          return (
            matchesSearch &&
            matchesStatus &&
            matchesArea
          );
        }
      );
    }, [
      collectors,
      searchText,
      selectedArea,
      selectedStatus,
    ]);

  /* =======================================================
     RENDER
  ======================================================= */

  return (
    <div className="w-full">

      {/* ===================================================
          PAGE ACTION
      ==================================================== */}

      <div className="mb-5 flex justify-end">

        <button
          type="button"
          onClick={() =>
            navigate(
              "/collectors/add"
            )
          }
          className="flex items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 py-2.5 text-[11px] font-semibold text-white transition hover:bg-[#095A26]"
        >
          <Plus size={15} />

          Add Collector
        </button>

      </div>

      {/* ===================================================
          SUMMARY CARDS
      ==================================================== */}

      <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">

        <SummaryCard
          title="Total Collectors"
          value={totalCollectors}
          icon={UserRound}
        />

        <SummaryCard
          title="Active Collectors"
          value={activeCollectors}
          icon={UserCheck}
        />

        <SummaryCard
          title="Inactive Collectors"
          value={inactiveCollectors}
          icon={UserX}
          iconBg="bg-[#F2F4F7]"
          iconColor="text-[#667085]"
        />

        <SummaryCard
          title="Route Not Assigned"
          value={unassignedCollectors}
          icon={MapPinned}
          iconBg="bg-[#FFF4E5]"
          iconColor="text-[#D97706]"
        />

      </section>

      {/* ===================================================
          SEARCH + FILTERS
      ==================================================== */}

      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="flex flex-col gap-3 xl:flex-row xl:items-center">

          {/* SEARCH */}

          <div className="flex h-10 flex-1 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-3">

            <Search
              size={16}
              className="shrink-0 text-[#98A2B3]"
            />

            <input
              type="text"
              value={searchText}
              onChange={
                handleSearchChange
              }
              placeholder="Search by Collector ID, name, NIC or phone..."
              className="w-full border-none bg-transparent text-[11px] text-[#18211D] outline-none placeholder:text-[#98A2B3]"
            />

            {searchText && (
              <button
                type="button"
                onClick={clearSearch}
                title="Clear search"
                className="flex h-6 w-6 shrink-0 items-center justify-center rounded-md text-[#98A2B3] transition hover:bg-[#EDF6F0] hover:text-[#0B6B2D]"
              >
                <X size={13} />
              </button>
            )}

          </div>

          {/* AREA */}

          <CustomDropdown
            value={selectedArea}
            onChange={setSelectedArea}
            options={areaOptions}
            icon={MapPin}
            placeholder="All Areas"
          />

          {/* STATUS */}

          <CustomDropdown
            value={selectedStatus}
            onChange={setSelectedStatus}
            options={STATUS_OPTIONS}
            placeholder="All Status"
          />

          {/* REFRESH */}

          <button
            type="button"
            onClick={() =>
              loadCollectors(true)
            }
            disabled={isRefreshing}
            title="Refresh Collectors"
            className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-[#E7ECE9] bg-white text-[#667085] transition hover:bg-[#F8FAF9] hover:text-[#0B6B2D] disabled:cursor-not-allowed disabled:opacity-50"
          >

            <RefreshCw
              size={15}
              className={
                isRefreshing
                  ? "animate-spin"
                  : ""
              }
            />

          </button>

        </div>

        {/* SEARCH INFO */}

        {searchText.trim() && (
          <div className="mt-3 flex items-center justify-between rounded-xl bg-[#F5F9F6] px-3 py-2">

            <p className="text-[9px] text-[#667085]">
              Searching for{" "}
              <span className="font-semibold text-[#0B6B2D]">
                "{searchText}"
              </span>
            </p>

            <p className="text-[9px] font-semibold text-[#0B6B2D]">
              {filteredCollectors.length}{" "}
              result
              {filteredCollectors.length ===
              1
                ? ""
                : "s"}
            </p>

          </div>
        )}

      </section>

      {/* ===================================================
          ERROR
      ==================================================== */}

      {error && (
        <div className="mt-5 flex items-center justify-between gap-4 rounded-xl border border-[#F7C5C1] bg-[#FFF4F3] px-4 py-3">

          <p className="text-[10px] font-semibold text-[#B42318]">
            {error}
          </p>

          <button
            type="button"
            onClick={() =>
              loadCollectors()
            }
            className="text-[10px] font-semibold text-[#B42318] underline"
          >
            Try Again
          </button>

        </div>
      )}

      {/* ===================================================
          COLLECTORS TABLE
      ==================================================== */}

      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        {/* TABLE HEADER */}

        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#EEF1EF] px-5 py-4">

          <div>

            <h2 className="text-[14px] font-bold text-[#18211D]">
              Registered Collectors
            </h2>

            <p className="mt-1 text-[9px] text-[#667085]">
              Collector accounts and route assignments.
            </p>

          </div>

          {!isLoading && (
            <span className="text-[10px] font-medium text-[#667085]">
              {filteredCollectors.length}{" "}
              collector
              {filteredCollectors.length ===
              1
                ? ""
                : "s"}
            </span>
          )}

        </div>

        {/* =================================================
            LOADING
        ================================================== */}

        {isLoading ? (

          <div className="flex min-h-[280px] items-center justify-center">

            <div className="flex flex-col items-center gap-3">

              <div className="h-8 w-8 animate-spin rounded-full border-2 border-[#DDE7E0] border-t-[#0B6B2D]" />

              <p className="text-[10px] font-medium text-[#667085]">
                Loading collectors...
              </p>

            </div>

          </div>

        ) : filteredCollectors.length > 0 ? (

          <>
            {/* =============================================
                TABLE
            ============================================== */}

            <div className="overflow-x-auto">

              <table className="w-full min-w-[1050px] border-collapse">

                <thead>

                  <tr className="bg-[#FAFBFA]">

                    {[
                      "Collector ID",
                      "Collector",
                      "NIC",
                      "Phone",
                      "Assigned Route",
                      "Collection Center",
                      "Status",
                      "Action",
                    ].map(
                      (heading) => (
                        <th
                          key={heading}
                          className="border-b border-[#EEF1EF] px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]"
                        >
                          {heading}
                        </th>
                      )
                    )}

                  </tr>

                </thead>

                <tbody>

                  {filteredCollectors.map(
                    (collector) => (

                      <tr
                        key={collector.id}
                        className="transition hover:bg-[#FBFCFB]"
                      >

                        {/* COLLECTOR ID */}

                        <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] font-semibold text-[#0B6B2D]">
                          {collector.collector_id ||
                            "—"}
                        </td>

                        {/* COLLECTOR */}

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">

                          <div className="flex items-center gap-3">

                            <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-[#EDF6F0] text-[10px] font-bold text-[#0B6B2D]">

                              {(
                                collector.full_name ||
                                "C"
                              )
                                .charAt(0)
                                .toUpperCase()}

                            </div>

                            <p className="whitespace-nowrap text-[11px] font-semibold text-[#18211D]">
                              {collector.full_name ||
                                "Unknown"}
                            </p>

                          </div>

                        </td>

                        {/* NIC */}

                        <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] text-[#667085]">
                          {collector.nic_number ||
                            "—"}
                        </td>

                        {/* PHONE */}

                        <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] text-[#667085]">
                          {collector.phone_number ||
                            "—"}
                        </td>

                        {/* ROUTE */}

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">

                          <RouteDisplay
                            route={
                              collector.route_name
                            }
                          />

                        </td>

                        {/* CENTER */}

                        <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] text-[#475467]">

                          {collector.collection_center ? (
                            collector.collection_center
                          ) : (
                            <span className="text-[#98A2B3]">
                              —
                            </span>
                          )}

                        </td>

                        {/* STATUS */}

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">

                          <StatusBadge
                            status={
                              collector.status
                            }
                          />

                        </td>

                        {/* VIEW */}

                        <td className="border-b border-[#F0F2F1] px-5 py-3.5">

                          <button
                            type="button"
                            title="View Collector Details"
                            disabled={
                              !collector.collector_id
                            }
                            onClick={() =>
                              navigate(
                                `/collectors/${collector.collector_id}`
                              )
                            }
                            className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#667085] transition hover:border-[#BFD8C6] hover:bg-[#EDF6F0] hover:text-[#0B6B2D] disabled:cursor-not-allowed disabled:opacity-40"
                          >
                            <Eye size={14} />
                          </button>

                        </td>

                      </tr>

                    )
                  )}

                </tbody>

              </table>

            </div>

            {/* =============================================
                PAGINATION
            ============================================== */}

            <div className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">

              <p className="text-[9px] text-[#98A2B3]">
                Showing{" "}
                {filteredCollectors.length}{" "}
                of{" "}
                {totalCollectors}{" "}
                collectors
              </p>

              <div className="flex items-center gap-1">

                <button
                  type="button"
                  disabled
                  className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#98A2B3] opacity-50"
                >
                  <ChevronLeft
                    size={14}
                  />
                </button>

                <button
                  type="button"
                  className="flex h-8 w-8 items-center justify-center rounded-lg bg-[#0B6B2D] text-[10px] font-semibold text-white"
                >
                  1
                </button>

                <button
                  type="button"
                  disabled
                  className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#98A2B3] opacity-50"
                >
                  <ChevronRight
                    size={14}
                  />
                </button>

              </div>

            </div>

          </>

        ) : (

          /* =================================================
             EMPTY
          ================================================== */

          <div className="flex min-h-[280px] items-center justify-center p-6">

            <div className="max-w-[320px] text-center">

              <div className="mx-auto flex h-12 w-12 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">

                <UserRound
                  size={22}
                />

              </div>

              <p className="mt-4 text-[12px] font-bold text-[#18211D]">
                {collectors.length === 0
                  ? "No collectors registered yet"
                  : "No collectors found"}
              </p>

              <p className="mt-1 text-[9px] leading-4 text-[#667085]">

                {collectors.length === 0
                  ? "Create your first collector account to start assigning collection routes."
                  : searchText.trim()
                  ? `No collectors match "${searchText}".`
                  : "No collectors match the current filters."}

              </p>

              {/* CLEAR SEARCH */}

              {searchText.trim() && (
                <button
                  type="button"
                  onClick={clearSearch}
                  className="mt-4 rounded-lg bg-[#EDF6F0] px-3 py-2 text-[9px] font-semibold text-[#0B6B2D] transition hover:bg-[#DDEFE1]"
                >
                  Clear Search
                </button>
              )}

              {/* ADD COLLECTOR */}

              {collectors.length === 0 && (
                <button
                  type="button"
                  onClick={() =>
                    navigate(
                      "/collectors/add"
                    )
                  }
                  className="mx-auto mt-4 flex items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 py-2.5 text-[10px] font-semibold text-white transition hover:bg-[#095A26]"
                >

                  <Plus size={14} />

                  Add Collector

                </button>
              )}

            </div>

          </div>

        )}

      </section>

    </div>
  );
};

export default Collectors;