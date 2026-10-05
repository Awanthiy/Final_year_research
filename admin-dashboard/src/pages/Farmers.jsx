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

function SummaryCard({ title, value, icon: Icon, iconClass }) {
  return (
    <div className="bg-white rounded-2xl border border-[#E7ECE9] p-5 shadow-sm">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-xs text-gray-500">{title}</p>

          <p className="text-xl font-bold text-[#123B25] mt-1">
            {value}
          </p>
        </div>

        <div
          className={`w-11 h-11 rounded-xl flex items-center justify-center ${iconClass}`}
        >
          <Icon size={20} />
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
    active: "bg-green-50 text-green-700 border-green-200",
    pending: "bg-yellow-50 text-yellow-700 border-yellow-200",
    rejected: "bg-red-50 text-red-700 border-red-200",
  };

  const labels = {
    active: "Active",
    pending: "Pending",
    rejected: "Rejected",
  };

  return (
    <span
      className={`inline-flex items-center px-2.5 py-1 rounded-full text-[11px] font-semibold border ${
        styles[normalizedStatus] ||
        "bg-gray-50 text-gray-600 border-gray-200"
      }`}
    >
      {labels[normalizedStatus] || status || "Unknown"}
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
        onClick={() => setOpen((prev) => !prev)}
        className="w-full min-w-[180px] h-11 px-4 bg-white border border-[#E1E8E3] rounded-xl flex items-center justify-between text-xs text-gray-700 hover:border-[#0B6B2D] transition"
      >
        <div className="flex items-center gap-2 min-w-0">
          {Icon && (
            <Icon
              size={16}
              className="text-[#0B6B2D] flex-shrink-0"
            />
          )}

          <span className="truncate">
            {selected?.label || placeholder}
          </span>
        </div>

        <ChevronDown
          size={16}
          className={`flex-shrink-0 transition-transform ${
            open ? "rotate-180" : ""
          }`}
        />
      </button>

      {open && (
        <>
          <div
            className="fixed inset-0 z-10"
            onClick={() => setOpen(false)}
          />

          <div className="absolute z-20 mt-2 w-full max-h-72 overflow-y-auto bg-white border border-[#E1E8E3] rounded-xl shadow-lg">
            {options.length === 0 ? (
              <div className="px-4 py-3 text-xs text-gray-400">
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
                  className="w-full px-4 py-2.5 text-left text-xs flex items-center justify-between gap-3 hover:bg-[#EDF6F0] transition"
                >
                  <span className="truncate">
                    {option.label}
                  </span>

                  {value === option.value && (
                    <Check
                      size={15}
                      className="text-[#0B6B2D] flex-shrink-0"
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

  const [farmers, setFarmers] = useState([]);

  const [summary, setSummary] = useState({
    total: 0,
    pending: 0,
    active: 0,
    rejected: 0,
  });

  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState("");

  const [search, setSearch] = useState(
    searchParams.get("search") || ""
  );

  const [statusFilter, setStatusFilter] = useState(
    searchParams.get("status") || "all"
  );

  const [areaFilter, setAreaFilter] = useState(
    searchParams.get("area") || "all"
  );

  const [currentPage, setCurrentPage] = useState(1);

  // ========================================================
  // FETCH FARMERS
  // ========================================================

  const fetchFarmers = async (showRefresh = false) => {
    try {
      if (showRefresh) {
        setRefreshing(true);
      } else {
        setLoading(true);
      }

      setError("");

      const params = new URLSearchParams();

      // Backend filters
      if (
        statusFilter &&
        statusFilter !== "all"
      ) {
        params.append("status", statusFilter);
      }

      if (search.trim()) {
        params.append(
          "search",
          search.trim()
        );
      }

      const queryString = params.toString();

      const farmersUrl = queryString
        ? `${API_BASE_URL}?${queryString}`
        : API_BASE_URL;

      const response = await fetch(farmersUrl);

      if (!response.ok) {
        throw new Error(
          `Failed to fetch farmers (${response.status})`
        );
      }

      const data = await response.json();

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

      const farmerList = Array.isArray(
        data.farmers
      )
        ? data.farmers
        : [];

      setFarmers(farmerList);

      // ----------------------------------------------------
      // SUMMARY
      // ----------------------------------------------------

      try {
        const summaryResponse = await fetch(
          `${API_BASE_URL}/summary`
        );

        if (summaryResponse.ok) {
          const summaryData =
            await summaryResponse.json();

          console.log(
            "Farmers summary:",
            summaryData
          );

          if (summaryData.success) {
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
      } catch (summaryError) {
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
      params.search = search.trim();
    }

    if (
      statusFilter &&
      statusFilter !== "all"
    ) {
      params.status = statusFilter;
    }

    if (
      areaFilter &&
      areaFilter !== "all"
    ) {
      params.area = areaFilter;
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
  // GET ALL UNIQUE ROUTES FROM API DATA
  // ========================================================

  const availableRoutes = useMemo(() => {
    const routeMap = new Map();

    farmers.forEach((farmer) => {
      const route =
        typeof farmer.route_name === "string"
          ? farmer.route_name.trim()
          : "";

      if (!route) {
        return;
      }

      const normalizedRoute =
        route.toLowerCase();

      if (!routeMap.has(normalizedRoute)) {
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
          farmerRoute === selectedRoute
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

  const safeCurrentPage = Math.min(
    Math.max(currentPage, 1),
    totalPages
  );

  const startIndex =
    (safeCurrentPage - 1) *
    ITEMS_PER_PAGE;

  const endIndex =
    startIndex + ITEMS_PER_PAGE;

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
      currentPage !== safeCurrentPage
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
            size={28}
            className="animate-spin text-[#0B6B2D]"
          />

          <p className="text-xs text-gray-500">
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
    <div className="space-y-6">
      {/* ==================================================
          HEADER
          ================================================== */}

      <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
        <div>
          <h1 className="text-xl font-bold text-[#123B25]">
            Farmers
          </h1>

          <p className="text-xs text-gray-500 mt-1">
            Manage registered farmers and
            their collection information.
          </p>
        </div>

        <button
          type="button"
          onClick={() =>
            fetchFarmers(true)
          }
          disabled={refreshing}
          className="inline-flex items-center justify-center gap-2 px-4 h-11 rounded-xl bg-[#0B6B2D] text-white text-xs font-semibold hover:bg-[#095B26] transition disabled:opacity-60"
        >
          <RefreshCw
            size={16}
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
        <div className="bg-red-50 border border-red-200 rounded-xl p-4 flex items-center justify-between gap-4">
          <p className="text-xs text-red-700">
            {error}
          </p>

          <button
            type="button"
            onClick={() =>
              fetchFarmers(true)
            }
            className="text-xs font-semibold text-red-700 hover:underline"
          >
            Retry
          </button>
        </div>
      )}

      {/* ==================================================
          SUMMARY
          ================================================== */}

      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <SummaryCard
          title="Total Farmers"
          value={summary.total}
          icon={Users}
          iconClass="bg-[#EDF6F0] text-[#0B6B2D]"
        />

        <SummaryCard
          title="Pending"
          value={summary.pending}
          icon={UserPlus}
          iconClass="bg-yellow-50 text-yellow-700"
        />

        <SummaryCard
          title="Active"
          value={summary.active}
          icon={UserCheck}
          iconClass="bg-green-50 text-green-700"
        />

        <SummaryCard
          title="Rejected"
          value={summary.rejected}
          icon={UserX}
          iconClass="bg-red-50 text-red-700"
        />
      </div>

      {/* ==================================================
          FILTERS
          ================================================== */}

      <div className="bg-white border border-[#E7ECE9] rounded-2xl p-4 shadow-sm">
        <div className="flex flex-col xl:flex-row gap-3">
          {/* SEARCH */}

          <div className="relative flex-1">
            <Search
              size={17}
              className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400"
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
              className="w-full h-11 pl-10 pr-10 rounded-xl border border-[#E1E8E3] outline-none text-xs focus:border-[#0B6B2D] focus:ring-2 focus:ring-[#0B6B2D]/10"
            />

            {search && (
              <button
                type="button"
                onClick={() =>
                  setSearch("")
                }
                className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
              >
                <X size={16} />
              </button>
            )}
          </div>

          {/* STATUS */}

          <CustomDropdown
            value={statusFilter}
            onChange={setStatusFilter}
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
              className="h-11 px-4 rounded-xl border border-[#E1E8E3] text-xs font-medium text-gray-600 hover:bg-gray-50 transition"
            >
              Clear
            </button>
          )}
        </div>
      </div>

      {/* ==================================================
          TABLE
          ================================================== */}

      <div className="bg-white border border-[#E7ECE9] rounded-2xl shadow-sm overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full min-w-[1100px]">
            <thead>
              <tr className="bg-[#F7FAF8] border-b border-[#E7ECE9]">
                <th className="px-5 py-4 text-left text-[10px] font-semibold text-gray-500 uppercase tracking-wide">
                  Farmer ID
                </th>

                <th className="px-5 py-4 text-left text-[10px] font-semibold text-gray-500 uppercase tracking-wide">
                  Farmer
                </th>

                <th className="px-5 py-4 text-left text-[10px] font-semibold text-gray-500 uppercase tracking-wide">
                  NIC
                </th>

                <th className="px-5 py-4 text-left text-[10px] font-semibold text-gray-500 uppercase tracking-wide">
                  Phone
                </th>

                <th className="px-5 py-4 text-left text-[10px] font-semibold text-gray-500 uppercase tracking-wide">
                  Route
                </th>

                <th className="px-5 py-4 text-left text-[10px] font-semibold text-gray-500 uppercase tracking-wide">
                  Total Weight
                </th>

                <th className="px-5 py-4 text-left text-[10px] font-semibold text-gray-500 uppercase tracking-wide">
                  Collections
                </th>

                <th className="px-5 py-4 text-left text-[10px] font-semibold text-gray-500 uppercase tracking-wide">
                  Status
                </th>

                <th className="px-5 py-4 text-center text-[10px] font-semibold text-gray-500 uppercase tracking-wide">
                  Actions
                </th>
              </tr>
            </thead>

            <tbody className="divide-y divide-[#EEF2EF]">
              {paginatedFarmers.length ===
              0 ? (
                <tr>
                  <td
                    colSpan={9}
                    className="px-5 py-14 text-center"
                  >
                    <div className="flex flex-col items-center">
                      <Users
                        size={34}
                        className="text-gray-300"
                      />

                      <p className="mt-3 text-xs font-semibold text-gray-600">
                        No farmers found
                      </p>

                      <p className="text-[11px] text-gray-400 mt-1">
                        Try changing your
                        search or filters.
                      </p>
                    </div>
                  </td>
                </tr>
              ) : (
                paginatedFarmers.map(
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
                        className="hover:bg-[#FAFCFB] transition"
                      >
                        {/* FARMER ID */}

                        <td className="px-5 py-4">
                          <span className="font-semibold text-xs text-[#0B6B2D]">
                            {farmer.farmer_id ||
                              "—"}
                          </span>
                        </td>

                        {/* FARMER */}

                        <td className="px-5 py-4">
                          <div>
                            <p className="text-xs font-semibold text-gray-800">
                              {farmer.full_name ||
                                "—"}
                            </p>

                            <p className="text-[10px] text-gray-400 mt-0.5">
                              {farmer.district ||
                                "Sri Lanka"}
                            </p>
                          </div>
                        </td>

                        {/* NIC */}

                        <td className="px-5 py-4 text-xs text-gray-600">
                          {farmer.nic_number ||
                            "—"}
                        </td>

                        {/* PHONE */}

                        <td className="px-5 py-4 text-xs text-gray-600">
                          {farmer.phone_number ||
                            "—"}
                        </td>

                        {/* ROUTE */}

                        <td className="px-5 py-4">
                          <div className="flex items-center gap-2">
                            <MapPin
                              size={14}
                              className="text-[#0B6B2D] flex-shrink-0"
                            />

                            <span className="text-xs text-gray-700">
                              {farmer.route_name ||
                                "Not assigned"}
                            </span>
                          </div>
                        </td>

                        {/* TOTAL WEIGHT */}

                        <td className="px-5 py-4">
                          <div className="flex items-baseline">
                            <span className="text-xs font-bold text-[#123B25]">
                              {totalWeight.toFixed(
                                1
                              )}
                            </span>

                            <span className="ml-1 text-[10px] text-gray-500">
                              kg
                            </span>
                          </div>
                        </td>

                        {/* COLLECTIONS */}

                        <td className="px-5 py-4">
                          <span className="text-xs font-semibold text-gray-700">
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

                        <td className="px-5 py-4 text-center">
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
                            className="inline-flex items-center justify-center w-8 h-8 rounded-lg border border-[#DCE6DF] text-[#0B6B2D] hover:bg-[#EDF6F0] transition disabled:opacity-40 disabled:cursor-not-allowed"
                            title="View farmer"
                          >
                            <Eye size={15} />
                          </button>
                        </td>
                      </tr>
                    );
                  }
                )
              )}
            </tbody>
          </table>
        </div>

        {/* ==================================================
            PAGINATION
            ================================================== */}

        {filteredFarmers.length > 0 && (
          <div className="border-t border-[#E7ECE9] px-5 py-4 flex items-center justify-between">
            {/* SHOWING */}

            <p className="text-xs text-gray-500">
              Showing{" "}
              <span className="font-semibold text-gray-700">
                {startIndex + 1}
              </span>{" "}
              to{" "}
              <span className="font-semibold text-gray-700">
                {Math.min(
                  endIndex,
                  filteredFarmers.length
                )}
              </span>{" "}
              of{" "}
              <span className="font-semibold text-gray-700">
                {filteredFarmers.length}
              </span>{" "}
              farmers
            </p>

            {/* BUTTONS */}

            <div className="flex items-center gap-2">
              {/* PREVIOUS */}

              <button
                type="button"
                disabled={
                  safeCurrentPage <= 1
                }
                onClick={
                  goToPreviousPage
                }
                className="w-8 h-8 rounded-lg border border-[#DCE6DF] flex items-center justify-center text-gray-600 hover:bg-gray-50 disabled:opacity-40 disabled:cursor-not-allowed transition"
                aria-label="Previous page"
              >
                <ChevronLeft
                  size={15}
                />
              </button>

              {/* PAGE */}

              <span className="px-3 text-xs text-gray-600">
                Page{" "}
                <span className="font-semibold text-gray-800">
                  {safeCurrentPage}
                </span>{" "}
                of{" "}
                <span className="font-semibold text-gray-800">
                  {totalPages}
                </span>
              </span>

              {/* NEXT */}

              <button
                type="button"
                disabled={
                  safeCurrentPage >=
                  totalPages
                }
                onClick={goToNextPage}
                className="w-8 h-8 rounded-lg border border-[#DCE6DF] flex items-center justify-center text-gray-600 hover:bg-gray-50 disabled:opacity-40 disabled:cursor-not-allowed transition"
                aria-label="Next page"
              >
                <ChevronRight
                  size={15}
                />
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}