import { useEffect, useMemo, useState } from "react";
import { useNavigate, useSearchParams } from "react-router-dom";
import {
  Users,
  UserCheck,
  UserX,
  UserPlus,
  Search,
  Eye,
  ChevronLeft,
  ChevronRight,
  MapPin,
  RefreshCw,
  X,
  ChevronDown,
  Check,
} from "lucide-react";

// ==========================================================
// API
// ==========================================================

const API_BASE_URL =
  "https://final-year-research-rust.vercel.app/api/admin/farmers";

const ITEMS_PER_PAGE = 10;

// ==========================================================
// SUMMARY CARD
// ==========================================================

function SummaryCard({
  title,
  value,
  icon: Icon,
  iconClass,
}) {
  return (
    <div className="rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
            {title}
          </p>

          <p className="mt-1 text-[20px] font-bold text-[#18211D]">
            {value}
          </p>
        </div>

        <div
          className={`flex h-9 w-9 items-center justify-center rounded-xl ${iconClass}`}
        >
          <Icon size={17} />
        </div>
      </div>
    </div>
  );
}

// ==========================================================
// STATUS BADGE
// ==========================================================

function StatusBadge({ status }) {
  const normalizedStatus =
    typeof status === "string"
      ? status.trim().toLowerCase()
      : "";

  const styles = {
    active:
      "bg-[#EDF8F0] text-[#0B6B2D]",

    pending:
      "bg-[#FFF7E8] text-[#B76E00]",

    rejected:
      "bg-[#FFF1F0] text-[#D92D20]",
  };

  const labels = {
    active: "Active",
    pending: "Pending",
    rejected: "Rejected",
  };

  return (
    <span
      className={`inline-flex items-center rounded-full px-3 py-1.5 text-[10px] font-semibold ${
        styles[normalizedStatus] ||
        "bg-gray-50 text-gray-600"
      }`}
    >
      {labels[normalizedStatus] ||
        status ||
        "Unknown"}
    </span>
  );
}

// ==========================================================
// CUSTOM DROPDOWN
// ==========================================================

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
                No routes available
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

// ==========================================================
// FARMERS PAGE
// ==========================================================

export default function Farmers() {
  const navigate = useNavigate();

  const [searchParams, setSearchParams] =
    useSearchParams();

  const [farmers, setFarmers] = useState(
    []
  );

  const [summary, setSummary] = useState({
    total: 0,
    pending: 0,
    active: 0,
    rejected: 0,
  });

  const [loading, setLoading] =
    useState(true);

  const [refreshing, setRefreshing] =
    useState(false);

  const [error, setError] =
    useState("");

  const [search, setSearch] =
    useState(
      searchParams.get("search") || ""
    );

  const [statusFilter, setStatusFilter] =
    useState(
      searchParams.get("status") ||
        "all"
    );

  const [areaFilter, setAreaFilter] =
    useState(
      searchParams.get("area") ||
        "all"
    );

  const [currentPage, setCurrentPage] =
    useState(1);

  // ========================================================
  // FETCH FARMERS
  // ========================================================

  const fetchFarmers = async (
    showRefresh = false
  ) => {
    try {
      if (showRefresh) {
        setRefreshing(true);
      } else {
        setLoading(true);
      }

      setError("");

      const params =
        new URLSearchParams();

      if (
        statusFilter &&
        statusFilter !== "all"
      ) {
        params.append(
          "status",
          statusFilter
        );
      }

      if (search.trim()) {
        params.append(
          "search",
          search.trim()
        );
      }

      const queryString =
        params.toString();

      const farmersUrl = queryString
        ? `${API_BASE_URL}?${queryString}`
        : API_BASE_URL;

      const response = await fetch(
        farmersUrl
      );

      if (!response.ok) {
        throw new Error(
          `Failed to fetch farmers (${response.status})`
        );
      }

      const data =
        await response.json();

      console.log(
        "Farmers API response:",
        data
      );

      if (!data.success) {
        throw new Error(
          data.message ||
            "Failed to load farmers"
        );
      }

      const farmerList =
        Array.isArray(data.farmers)
          ? data.farmers
          : [];

      setFarmers(farmerList);

      // ----------------------------------------------------
      // SUMMARY
      // ----------------------------------------------------

      try {
        const summaryResponse =
          await fetch(
            `${API_BASE_URL}/summary`
          );

        if (summaryResponse.ok) {
          const summaryData =
            await summaryResponse.json();

          console.log(
            "Farmers summary:",
            summaryData
          );

          if (
            summaryData.success
          ) {
            setSummary(
              summaryData.summary || {
                total: 0,
                pending: 0,
                active: 0,
                rejected: 0,
              }
            );
          }
        }
      } catch (
        summaryError
      ) {
        console.error(
          "Summary fetch error:",
          summaryError
        );
      }
    } catch (err) {
      console.error(
        "Fetch farmers error:",
        err
      );

      setError(
        err.message ||
          "Unable to load farmers"
      );
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  };

  // ========================================================
  // FETCH WHEN SEARCH / STATUS CHANGES
  // ========================================================

  useEffect(() => {
    fetchFarmers();
  }, [statusFilter, search]);

  // ========================================================
  // UPDATE URL
  // ========================================================

  useEffect(() => {
    const params = {};

    if (search.trim()) {
      params.search =
        search.trim();
    }

    if (
      statusFilter &&
      statusFilter !== "all"
    ) {
      params.status =
        statusFilter;
    }

    if (
      areaFilter &&
      areaFilter !== "all"
    ) {
      params.area =
        areaFilter;
    }

    setSearchParams(params, {
      replace: true,
    });
  }, [
    search,
    statusFilter,
    areaFilter,
    setSearchParams,
  ]);

  // ========================================================
  // RESET PAGE WHEN FILTERS CHANGE
  // ========================================================

  useEffect(() => {
    setCurrentPage(1);
  }, [
    search,
    statusFilter,
    areaFilter,
  ]);

  // ========================================================
  // GET ALL UNIQUE ROUTES FROM API
  // ========================================================

  const availableRoutes = useMemo(() => {
    const routeMap = new Map();

    farmers.forEach((farmer) => {
      const route =
        typeof farmer.route_name ===
        "string"
          ? farmer.route_name.trim()
          : "";

      if (!route) {
        return;
      }

      const normalizedRoute =
        route.toLowerCase();

      if (
        !routeMap.has(
          normalizedRoute
        )
      ) {
        routeMap.set(
          normalizedRoute,
          route
        );
      }
    });

    return Array.from(
      routeMap.values()
    ).sort((a, b) =>
      a.localeCompare(b)
    );
  }, [farmers]);

  // ========================================================
  // AREA / ROUTE OPTIONS
  // ========================================================

  const areaOptions = useMemo(() => {
    return [
      {
        value: "all",
        label: "All Areas",
      },
      ...availableRoutes.map(
        (route) => ({
          value: route,
          label: route,
        })
      ),
    ];
  }, [availableRoutes]);

  // ========================================================
  // FILTER BY ROUTE
  // ========================================================

  const filteredFarmers = useMemo(() => {
    if (
      !areaFilter ||
      areaFilter === "all"
    ) {
      return farmers;
    }

    const selectedRoute =
      areaFilter
        .trim()
        .toLowerCase();

    return farmers.filter(
      (farmer) => {
        const farmerRoute =
          typeof farmer.route_name ===
          "string"
            ? farmer.route_name
                .trim()
                .toLowerCase()
            : "";

        return (
          farmerRoute ===
          selectedRoute
        );
      }
    );
  }, [
    farmers,
    areaFilter,
  ]);

  // ========================================================
  // PAGINATION
  // ========================================================

  const totalPages = Math.max(
    1,
    Math.ceil(
      filteredFarmers.length /
        ITEMS_PER_PAGE
    )
  );

  const safeCurrentPage =
    Math.min(
      Math.max(currentPage, 1),
      totalPages
    );

  const startIndex =
    (safeCurrentPage - 1) *
    ITEMS_PER_PAGE;

  const endIndex =
    startIndex +
    ITEMS_PER_PAGE;

  const paginatedFarmers =
    filteredFarmers.slice(
      startIndex,
      endIndex
    );

  // ========================================================
  // PAGE SAFETY
  // ========================================================

  useEffect(() => {
    if (
      currentPage !==
      safeCurrentPage
    ) {
      setCurrentPage(
        safeCurrentPage
      );
    }
  }, [
    currentPage,
    safeCurrentPage,
  ]);

  // ========================================================
  // PAGINATION FUNCTIONS
  // ========================================================

  const goToPreviousPage = () => {
    setCurrentPage((page) =>
      Math.max(1, page - 1)
    );
  };

  const goToNextPage = () => {
    setCurrentPage((page) =>
      Math.min(
        totalPages,
        page + 1
      )
    );
  };

  // ========================================================
  // CLEAR FILTERS
  // ========================================================

  const clearFilters = () => {
    setSearch("");
    setStatusFilter("all");
    setAreaFilter("all");
    setCurrentPage(1);
  };

  const hasFilters =
    search.trim() !== "" ||
    statusFilter !== "all" ||
    areaFilter !== "all";

  // ========================================================
  // STATUS OPTIONS
  // ========================================================

  const statusOptions = [
    {
      value: "all",
      label: "All Status",
    },
    {
      value: "pending",
      label: "Pending",
    },
    {
      value: "active",
      label: "Active",
    },
    {
      value: "rejected",
      label: "Rejected",
    },
  ];

  // ========================================================
  // LOADING
  // ========================================================

  if (loading) {
    return (
      <div className="min-h-[500px] flex items-center justify-center">
        <div className="flex flex-col items-center gap-3">
          <RefreshCw
            size={20}
            className="animate-spin text-[#0B6B2D]"
          />

          <p className="text-[11px] text-[#667085]">
            Loading farmers...
          </p>
        </div>
      </div>
    );
  }

  // ========================================================
  // MAIN UI
  // ========================================================

  return (
    <div className="w-full">
      {/* ==================================================
          HEADER
      ================================================== */}

      <div className="mb-5 flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
        <div>
          <h1 className="text-[20px] font-bold text-[#18211D]">
            Farmers
          </h1>

          <p className="mt-1 text-[10px] text-[#667085]">
            Manage registered farmers
            and their collection
            information.
          </p>
        </div>

        <button
          type="button"
          onClick={() =>
            fetchFarmers(true)
          }
          disabled={refreshing}
          className="inline-flex h-10 items-center justify-center gap-2 rounded-xl bg-[#0B6B2D] px-4 text-[10px] font-semibold text-white transition hover:bg-[#095B26] disabled:cursor-not-allowed disabled:opacity-60"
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
      </div>

      {/* ==================================================
          ERROR
      ================================================== */}

      {error && (
        <div className="mb-5 flex items-center justify-between rounded-xl border border-[#F5C2C0] bg-[#FFF5F4] px-4 py-3 text-[11px] text-[#D92D20]">
          <span>{error}</span>

          <button
            type="button"
            onClick={() =>
              fetchFarmers(true)
            }
            className="rounded-lg px-2 py-1 text-[10px] font-semibold hover:bg-[#FDE8E6]"
          >
            Retry
          </button>
        </div>
      )}

      {/* ==================================================
          SUMMARY
      ================================================== */}

      <div className="mb-5 grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <SummaryCard
          title="Total Farmers"
          value={summary.total}
          icon={Users}
          iconClass="bg-[#EDF8F0] text-[#0B6B2D]"
        />

        <SummaryCard
          title="Pending"
          value={summary.pending}
          icon={UserPlus}
          iconClass="bg-[#FFF7E8] text-[#B76E00]"
        />

        <SummaryCard
          title="Active"
          value={summary.active}
          icon={UserCheck}
          iconClass="bg-[#EDF8F0] text-[#0B6B2D]"
        />

        <SummaryCard
          title="Rejected"
          value={summary.rejected}
          icon={UserX}
          iconClass="bg-[#FFF1F0] text-[#D92D20]"
        />
      </div>

      {/* ==================================================
          FILTERS
      ================================================== */}

      <div className="mb-5 rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="flex flex-col gap-3 lg:flex-row">
          {/* SEARCH */}

          <div className="relative flex-1">
            <Search
              size={15}
              className="absolute left-3 top-1/2 -translate-y-1/2 text-[#98A2B3]"
            />

            <input
              type="text"
              value={search}
              onChange={(e) =>
                setSearch(
                  e.target.value
                )
              }
              placeholder="Search farmer ID, name, NIC, phone or route..."
              className={`h-10 w-full rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] pl-9 ${
                search
                  ? "pr-10"
                  : "pr-3"
              } text-[11px] text-[#18211D] outline-none transition focus:border-[#0B6B2D] focus:bg-white`}
            />

            {search && (
              <button
                type="button"
                onClick={() =>
                  setSearch("")
                }
                className="absolute right-2.5 top-1/2 flex h-6 w-6 -translate-y-1/2 items-center justify-center rounded-md text-[#98A2B3] transition hover:bg-[#EDF8F0] hover:text-[#0B6B2D]"
                title="Clear search"
              >
                <X size={14} />
              </button>
            )}
          </div>

          {/* STATUS */}

          <CustomDropdown
            value={statusFilter}
            onChange={
              setStatusFilter
            }
            options={statusOptions}
            placeholder="All Status"
          />

          {/* ROUTE */}

          <CustomDropdown
            value={areaFilter}
            onChange={setAreaFilter}
            options={areaOptions}
            icon={MapPin}
            placeholder="All Areas"
          />

          {/* CLEAR */}

          {hasFilters && (
            <button
              type="button"
              onClick={clearFilters}
              className="h-10 rounded-xl border border-[#E7ECE9] bg-white px-4 text-[10px] font-semibold text-[#475467] transition hover:bg-[#F5F7F6]"
            >
              Clear
            </button>
          )}
        </div>
      </div>

      {/* ==================================================
          TABLE
      ================================================== */}

      <div className="overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="overflow-x-auto">
          <table className="w-full min-w-[1050px]">
            <thead>
              <tr className="border-b border-[#EEF1EF] bg-[#FAFBFA]">
                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Farmer ID
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Farmer
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  NIC
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Phone
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Route
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Total Weight
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Collections
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Status
                </th>

                <th className="px-5 py-3 text-right text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Action
                </th>
              </tr>
            </thead>

            <tbody>
              {/* EMPTY */}

              {paginatedFarmers.length ===
                0 && (
                <tr>
                  <td
                    colSpan="9"
                    className="px-5 py-12 text-center"
                  >
                    <div className="flex flex-col items-center">
                      <Users
                        size={28}
                        className="text-[#98A2B3]"
                      />

                      <p className="mt-3 text-[12px] font-semibold text-[#475467]">
                        No farmers found
                      </p>

                      <p className="mt-1 text-[10px] text-[#98A2B3]">
                        Try changing your
                        search or filter.
                      </p>
                    </div>
                  </td>
                </tr>
              )}

              {/* DATA */}

              {paginatedFarmers.map(
                (farmer) => {
                  const totalWeight =
                    Number(
                      farmer.total_weight
                    ) || 0;

                  const collectionCount =
                    Number(
                      farmer.collections
                    ) || 0;

                  return (
                    <tr
                      key={
                        farmer.id ||
                        farmer.farmer_id
                      }
                      className="border-b border-[#EEF1EF] last:border-b-0 transition hover:bg-[#FAFBFA]"
                    >
                      {/* FARMER ID */}

                      <td className="px-5 py-4">
                        <p className="text-[11px] font-bold text-[#0B6B2D]">
                          {farmer.farmer_id ||
                            "---"}
                        </p>
                      </td>

                      {/* FARMER */}

                      <td className="px-5 py-4">
                        <div>
                          <p className="text-[11px] font-semibold text-[#18211D]">
                            {farmer.full_name ||
                              "---"}
                          </p>

                          <p className="mt-1 text-[9px] text-[#98A2B3]">
                            {farmer.district ||
                              "Sri Lanka"}
                          </p>
                        </div>
                      </td>

                      {/* NIC */}

                      <td className="px-5 py-4">
                        <p className="text-[10px] font-medium text-[#475467]">
                          {farmer.nic_number ||
                            "---"}
                        </p>
                      </td>

                      {/* PHONE */}

                      <td className="px-5 py-4">
                        <p className="text-[10px] font-medium text-[#475467]">
                          {farmer.phone_number ||
                            "---"}
                        </p>
                      </td>

                      {/* ROUTE */}

                      <td className="px-5 py-4">
                        <div className="flex items-center gap-1.5">
                          <MapPin
                            size={13}
                            className="text-[#0B6B2D]"
                          />

                          <span className="text-[10px] font-medium text-[#475467]">
                            {farmer.route_name ||
                              "---"}
                          </span>
                        </div>
                      </td>

                      {/* TOTAL WEIGHT */}

                      <td className="px-5 py-4">
                        <div className="flex items-baseline">
                          <span className="text-[10px] font-semibold text-[#18211D]">
                            {totalWeight.toFixed(
                              1
                            )}
                          </span>

                          <span className="ml-1 text-[9px] text-[#98A2B3]">
                            kg
                          </span>
                        </div>
                      </td>

                      {/* COLLECTIONS */}

                      <td className="px-5 py-4">
                        <span className="text-[10px] font-semibold text-[#18211D]">
                          {collectionCount}
                        </span>
                      </td>

                      {/* STATUS */}

                      <td className="px-5 py-4">
                        <StatusBadge
                          status={
                            farmer.status
                          }
                        />
                      </td>

                      {/* ACTION */}

                      <td className="px-5 py-4 text-right">
                        <button
                          type="button"
                          onClick={() =>
                            navigate(
                              `/farmers/${farmer.farmer_id}`
                            )
                          }
                          disabled={
                            !farmer.farmer_id
                          }
                          className="inline-flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] bg-white text-[#475467] transition hover:border-[#0B6B2D] hover:bg-[#EDF8F0] hover:text-[#0B6B2D] disabled:cursor-not-allowed disabled:opacity-40"
                          title="View Farmer Details"
                        >
                          <Eye size={15} />
                        </button>
                      </td>
                    </tr>
                  );
                }
              )}
            </tbody>
          </table>
        </div>

        {/* ==================================================
            PAGINATION
        ================================================== */}

        {filteredFarmers.length >
          0 && (
          <div className="flex flex-col gap-3 border-t border-[#EEF1EF] px-5 py-4 sm:flex-row sm:items-center sm:justify-between">
            <p className="text-[10px] text-[#667085]">
              Showing{" "}
              <span className="font-semibold text-[#18211D]">
                {startIndex + 1}
              </span>{" "}
              to{" "}
              <span className="font-semibold text-[#18211D]">
                {Math.min(
                  endIndex,
                  filteredFarmers.length
                )}
              </span>{" "}
              of{" "}
              <span className="font-semibold text-[#18211D]">
                {filteredFarmers.length}
              </span>{" "}
              farmers
            </p>

            <div className="flex items-center gap-2">
              <button
                type="button"
                disabled={
                  safeCurrentPage === 1
                }
                onClick={
                  goToPreviousPage
                }
                className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] bg-white text-[#475467] transition hover:bg-[#F5F7F6] disabled:cursor-not-allowed disabled:opacity-40"
                aria-label="Previous page"
              >
                <ChevronLeft
                  size={14}
                />
              </button>

              <span className="min-w-[70px] text-center text-[10px] font-medium text-[#667085]">
                Page{" "}
                {safeCurrentPage} of{" "}
                {totalPages}
              </span>

              <button
                type="button"
                disabled={
                  safeCurrentPage ===
                  totalPages
                }
                onClick={
                  goToNextPage
                }
                className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] bg-white text-[#475467] transition hover:bg-[#F5F7F6] disabled:cursor-not-allowed disabled:opacity-40"
                aria-label="Next page"
              >
                <ChevronRight
                  size={14}
                />
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}