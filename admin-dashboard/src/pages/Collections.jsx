import {
  Search,
  SlidersHorizontal,
  Eye,
  ChevronLeft,
  ChevronRight,
  ChevronDown,
  Check,
  Scale,
  ClipboardList,
  BadgeCheck,
  Clock3,
  RefreshCw,
  X,
  XCircle,
} from "lucide-react";

import {
  useEffect,
  useMemo,
  useState,
} from "react";

import {
  useNavigate,
  useSearchParams,
} from "react-router-dom";

// ==========================================================
// API
// ==========================================================

const API_BASE_URL = "https://final-year-research-rust.vercel.app";

// ==========================================================
// STATUS OPTIONS
// ==========================================================

const STATUS_OPTIONS = [
  { value: "all", label: "All Status" },
  { value: "pending", label: "Pending" },
  { value: "verified", label: "Verified" },
  { value: "rejected", label: "Rejected" },
];

// ==========================================================
// HELPERS
// ==========================================================

const formatNumber = (value, decimals = 2) => {
  const number = Number(value);

  if (!Number.isFinite(number)) {
    return Number(0).toFixed(decimals);
  }

  return number.toLocaleString("en-LK", {
    minimumFractionDigits: decimals,
    maximumFractionDigits: decimals,
  });
};

const formatWeight = (value) => {
  return `${formatNumber(value, 2)} kg`;
};

const formatCurrency = (value) => {
  return `LKR ${formatNumber(value, 2)}`;
};

const formatDate = (value) => {
  if (!value) return "---";

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) {
    return "---";
  }

  return new Intl.DateTimeFormat("en-GB", {
    day: "2-digit",
    month: "short",
    year: "numeric",
  }).format(date);
};

const normaliseStatus = (value) => {
  const status = String(value || "pending").toLowerCase();

  if (status === "verified") return "Verified";
  if (status === "rejected") return "Rejected";

  return "Pending";
};

// ==========================================================
// CUSTOM DROPDOWN (same style as Farmers page)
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

// ==========================================================
// STATUS BADGE
// ==========================================================

const StatusBadge = ({ status }) => {
  const config = {
    Verified: {
      icon: BadgeCheck,
      wrapper: "bg-[#EDF8F0] text-[#0B6B2D]",
    },

    Pending: {
      icon: Clock3,
      wrapper: "bg-[#FFF7E8] text-[#B76E00]",
    },

    Rejected: {
      icon: XCircle,
      wrapper: "bg-[#FFF1F0] text-[#D92D20]",
    },
  };

  const current = config[status] || config.Pending;

  const Icon = current.icon;

  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full px-3 py-1.5 text-[10px] font-semibold ${current.wrapper}`}
    >
      <Icon size={13} />
      {status}
    </span>
  );
};

// ==========================================================
// STAT CARD
// ==========================================================

const StatCard = ({
  icon: Icon,
  label,
  value,
}) => {
  return (
    <div className="rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
            {label}
          </p>

          <p className="mt-1 text-[20px] font-bold text-[#18211D]">
            {value}
          </p>
        </div>

        <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-[#EDF8F0]">
          <Icon
            size={17}
            className="text-[#0B6B2D]"
          />
        </div>
      </div>
    </div>
  );
};

// ==========================================================
// COLLECTIONS PAGE
// ==========================================================

const Collections = () => {
  const navigate = useNavigate();

  const [searchParams, setSearchParams] =
    useSearchParams();

  // ========================================================
  // STATE
  // ========================================================

  const [collections, setCollections] = useState([]);

  const [loading, setLoading] = useState(true);

  const [error, setError] = useState("");

  const [search, setSearch] = useState(
    searchParams.get("search") || ""
  );

  const [statusFilter, setStatusFilter] =
    useState("all");

  const [currentPage, setCurrentPage] =
    useState(1);

  const itemsPerPage = 8;

  // ========================================================
  // KEEP SEARCH IN SYNC WITH URL
  // ========================================================

  useEffect(() => {
    const urlSearch =
      searchParams.get("search") || "";

    setSearch((currentSearch) => {
      if (currentSearch === urlSearch) {
        return currentSearch;
      }

      return urlSearch;
    });

    setCurrentPage(1);
  }, [searchParams]);

  // ========================================================
  // LOAD COLLECTIONS
  // ========================================================

  const loadCollections = async () => {
    try {
      setLoading(true);
      setError("");

      const token =
        localStorage.getItem("token") ||
        localStorage.getItem("adminToken") ||
        sessionStorage.getItem("token") ||
        sessionStorage.getItem("adminToken");

      const headers = {
        "Content-Type": "application/json",
      };

      if (token) {
        headers.Authorization =
          `Bearer ${token}`;
      }

      console.log(
        "ADMIN COLLECTION TOKEN:",
        token ? "FOUND" : "NOT FOUND"
      );

      const response = await fetch(
        `${API_BASE_URL}/api/collections/admin/all`,
        {
          method: "GET",
          headers,
        }
      );

      const data = await response.json();

      console.log(
        "ADMIN COLLECTION STATUS:",
        response.status
      );

      console.log(
        "ADMIN COLLECTION RESPONSE:",
        data
      );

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
        "Load collections error:",
        err
      );

      setError(
        err.message ||
          "Unable to load collections"
      );

      setCollections([]);
    } finally {
      setLoading(false);
    }
  };

  // ========================================================
  // INITIAL LOAD
  // ========================================================

  useEffect(() => {
    loadCollections();
  }, []);

  // ========================================================
  // FILTER COLLECTIONS
  // ========================================================

  const filteredCollections = useMemo(() => {
    const searchValue =
      search.trim().toLowerCase();

    return collections.filter(
      (collection) => {
        const status = normaliseStatus(
          collection.status
        );

        // ------------------------------
        // STATUS FILTER
        // ------------------------------

        const matchesStatus =
          statusFilter === "all" ||
          status.toLowerCase() ===
            statusFilter.toLowerCase();

        // ------------------------------
        // SEARCHABLE CONTENT
        // ------------------------------

        const searchableText = [
          collection.collection_id,

          collection.farmer_id,

          collection.farmer_name,

          collection.farmer_nic,

          collection.farmer_phone,

          collection.collector_id,

          collection.collector_name,

          collection.collector_nic,

          collection.collector_phone,

          collection.route_name,

          collection.route_id,

          collection.district,

          collection.collection_date,

          collection.net_weight,

          collection.estimated_value,
        ]
          .filter(
            (value) =>
              value !== null &&
              value !== undefined
          )
          .join(" ")
          .toLowerCase();

        const matchesSearch =
          !searchValue ||
          searchableText.includes(
            searchValue
          );

        return (
          matchesStatus &&
          matchesSearch
        );
      }
    );
  }, [
    collections,
    search,
    statusFilter,
  ]);

  // ========================================================
  // PAGINATION
  // ========================================================

  const totalPages = Math.max(
    1,
    Math.ceil(
      filteredCollections.length /
        itemsPerPage
    )
  );

  const safeCurrentPage = Math.min(
    currentPage,
    totalPages
  );

  const paginatedCollections =
    filteredCollections.slice(
      (safeCurrentPage - 1) *
        itemsPerPage,

      safeCurrentPage *
        itemsPerPage
    );

  // ========================================================
  // COUNTS
  // ========================================================

  const totalCount =
    collections.length;

  const pendingCount =
    collections.filter(
      (item) =>
        normaliseStatus(
          item.status
        ) === "Pending"
    ).length;

  const verifiedCount =
    collections.filter(
      (item) =>
        normaliseStatus(
          item.status
        ) === "Verified"
    ).length;

  const rejectedCount =
    collections.filter(
      (item) =>
        normaliseStatus(
          item.status
        ) === "Rejected"
    ).length;

  // ========================================================
  // VIEW COLLECTION
  // ========================================================

  const handleViewCollection = (
    collection
  ) => {
    if (!collection?.id) {
      console.error(
        "Collection ID missing:",
        collection
      );

      return;
    }

    console.log(
      "Opening collection:",
      collection.id
    );

    navigate(
      `/collections/${collection.id}`,
      {
        state: {
          collection,
        },
      }
    );
  };

  // ========================================================
  // PAGE CHANGE
  // ========================================================

  const goToPage = (page) => {
    if (
      page < 1 ||
      page > totalPages
    ) {
      return;
    }

    setCurrentPage(page);
  };

  // ========================================================
  // SEARCH CHANGE
  // ========================================================

  const handleSearchChange = (e) => {
    const value = e.target.value;

    setSearch(value);

    setCurrentPage(1);

    if (value.trim()) {
      setSearchParams(
        {
          search: value,
        },
        {
          replace: true,
        }
      );
    } else {
      setSearchParams(
        {},
        {
          replace: true,
        }
      );
    }
  };

  // ========================================================
  // CLEAR SEARCH
  // ========================================================

  const clearSearch = () => {
    setSearch("");

    setCurrentPage(1);

    setSearchParams(
      {},
      {
        replace: true,
      }
    );
  };

  // ========================================================
  // STATUS CHANGE (receives value directly from dropdown)
  // ========================================================

  const handleStatusChange = (value) => {
    setStatusFilter(value);

    setCurrentPage(1);
  };

  // ========================================================
  // RENDER
  // ========================================================

  return (
    <div className="w-full">

      {/* ==================================================
          STATS
      ================================================== */}

      <div className="mb-5 grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">

        <StatCard
          icon={ClipboardList}
          label="Total Collections"
          value={totalCount}
        />

        <StatCard
          icon={Clock3}
          label="Pending"
          value={pendingCount}
        />

        <StatCard
          icon={BadgeCheck}
          label="Verified"
          value={verifiedCount}
        />

        <StatCard
          icon={XCircle}
          label="Rejected"
          value={rejectedCount}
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
              onChange={
                handleSearchChange
              }
              placeholder="Search collection ID, farmer, collector..."
              className={`h-10 w-full rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] pl-9 ${
                search
                  ? "pr-10"
                  : "pr-3"
              } text-[11px] text-[#18211D] outline-none transition focus:border-[#0B6B2D] focus:bg-white`}
            />

            {/* CLEAR SEARCH */}

            {search && (
              <button
                type="button"
                onClick={clearSearch}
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
            onChange={handleStatusChange}
            options={STATUS_OPTIONS}
            icon={SlidersHorizontal}
            placeholder="All Status"
          />

          {/* REFRESH */}

          <button
            type="button"
            onClick={
              loadCollections
            }
            disabled={loading}
            className="flex h-10 items-center justify-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-4 text-[10px] font-semibold text-[#475467] transition hover:bg-[#F5F7F6] disabled:cursor-not-allowed disabled:opacity-60"
          >

            <RefreshCw
              size={14}
              className={
                loading
                  ? "animate-spin"
                  : ""
              }
            />

            Refresh

          </button>

        </div>

        {/* ACTIVE SEARCH INFO */}

        {search && (
          <div className="mt-3 flex items-center justify-between rounded-lg bg-[#F6FAF7] px-3 py-2">

            <p className="text-[10px] text-[#667085]">

              Searching for{" "}

              <span className="font-semibold text-[#0B6B2D]">
                "{search}"
              </span>

            </p>

            <p className="text-[10px] font-semibold text-[#475467]">
              {filteredCollections.length} result
              {filteredCollections.length !== 1
                ? "s"
                : ""}
            </p>

          </div>
        )}

      </div>

      {/* ==================================================
          ERROR
      ================================================== */}

      {error && (
        <div className="mb-5 flex items-center justify-between rounded-xl border border-[#F5C2C0] bg-[#FFF5F4] px-4 py-3 text-[11px] text-[#D92D20]">

          <span>
            {error}
          </span>

          <button
            type="button"
            onClick={loadCollections}
            className="rounded-lg px-2 py-1 text-[10px] font-semibold hover:bg-[#FDE8E6]"
          >
            Retry
          </button>

        </div>
      )}

      {/* ==================================================
          TABLE
      ================================================== */}

      <div className="overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="overflow-x-auto">

          <table className="w-full min-w-[900px]">

            <thead>

              <tr className="border-b border-[#EEF1EF] bg-[#FAFBFA]">

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Collection
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Farmer
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Collector
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Date
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Net Weight
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Value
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

              {/* LOADING */}

              {loading && (
                <tr>

                  <td
                    colSpan="8"
                    className="px-5 py-12 text-center"
                  >

                    <div className="flex flex-col items-center justify-center gap-3">

                      <RefreshCw
                        size={20}
                        className="animate-spin text-[#0B6B2D]"
                      />

                      <p className="text-[11px] text-[#667085]">
                        Loading collections...
                      </p>

                    </div>

                  </td>

                </tr>
              )}

              {/* EMPTY */}

              {!loading &&
                paginatedCollections.length ===
                  0 && (
                  <tr>

                    <td
                      colSpan="8"
                      className="px-5 py-12 text-center"
                    >

                      <div className="flex flex-col items-center">

                        <ClipboardList
                          size={28}
                          className="text-[#98A2B3]"
                        />

                        <p className="mt-3 text-[12px] font-semibold text-[#475467]">
                          {search
                            ? "No matching collections"
                            : "No collections found"}
                        </p>

                        <p className="mt-1 text-[10px] text-[#98A2B3]">
                          {search
                            ? "Try another collection ID, farmer, or collector."
                            : "Try changing your search or filter."}
                        </p>

                        {search && (
                          <button
                            type="button"
                            onClick={
                              clearSearch
                            }
                            className="mt-3 rounded-lg bg-[#EDF8F0] px-3 py-2 text-[10px] font-semibold text-[#0B6B2D] transition hover:bg-[#DDF2E2]"
                          >
                            Clear Search
                          </button>
                        )}

                      </div>

                    </td>

                  </tr>
                )}

              {/* DATA */}

              {!loading &&
                paginatedCollections.map(
                  (collection) => {
                    const status =
                      normaliseStatus(
                        collection.status
                      );

                    return (
                      <tr
                        key={
                          collection.id ||
                          collection.collection_id
                        }
                        className="border-b border-[#EEF1EF] last:border-b-0 transition hover:bg-[#FAFBFA]"
                      >

                        {/* COLLECTION */}

                        <td className="px-5 py-4">

                          <div>

                            <p className="text-[11px] font-bold text-[#18211D]">
                              {collection.collection_id ||
                                "---"}
                            </p>

                            <p className="mt-1 text-[9px] text-[#98A2B3]">
                              Route:{" "}
                              {collection.route_name ||
                                collection.route_id ||
                                "---"}
                            </p>

                          </div>

                        </td>

                        {/* FARMER */}

                        <td className="px-5 py-4">

                          <p className="text-[11px] font-semibold text-[#18211D]">
                            {collection.farmer_name ||
                              "---"}
                          </p>

                          <p className="mt-1 text-[9px] text-[#98A2B3]">
                            {collection.farmer_id ||
                              "---"}
                          </p>

                        </td>

                        {/* COLLECTOR */}

                        <td className="px-5 py-4">

                          <p className="text-[11px] font-semibold text-[#18211D]">
                            {collection.collector_name ||
                              "---"}
                          </p>

                          <p className="mt-1 text-[9px] text-[#98A2B3]">
                            {collection.collector_id ||
                              "---"}
                          </p>

                        </td>

                        {/* DATE */}

                        <td className="px-5 py-4">

                          <p className="text-[10px] font-medium text-[#475467]">
                            {formatDate(
                              collection.collection_date
                            )}
                          </p>

                        </td>

                        {/* NET WEIGHT */}

                        <td className="px-5 py-4">

                          <div className="flex items-center gap-1.5">

                            <Scale
                              size={13}
                              className="text-[#0B6B2D]"
                            />

                            <span className="text-[10px] font-semibold text-[#18211D]">
                              {formatWeight(
                                collection.net_weight
                              )}
                            </span>

                          </div>

                        </td>

                        {/* VALUE */}

                        <td className="px-5 py-4">

                          <p className="text-[10px] font-semibold text-[#18211D]">
                            {formatCurrency(
                              collection.estimated_value
                            )}
                          </p>

                        </td>

                        {/* STATUS */}

                        <td className="px-5 py-4">

                          <StatusBadge
                            status={status}
                          />

                        </td>

                        {/* ACTION */}

                        <td className="px-5 py-4 text-right">

                          <button
                            type="button"
                            onClick={() =>
                              handleViewCollection(
                                collection
                              )
                            }
                            className="inline-flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] bg-white text-[#475467] transition hover:border-[#0B6B2D] hover:bg-[#EDF8F0] hover:text-[#0B6B2D]"
                            title="View Collection Details"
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

        {!loading &&
          filteredCollections.length > 0 && (
            <div className="flex flex-col gap-3 border-t border-[#EEF1EF] px-5 py-4 sm:flex-row sm:items-center sm:justify-between">

              <p className="text-[10px] text-[#667085]">

                Showing{" "}

                <span className="font-semibold text-[#18211D]">
                  {(safeCurrentPage - 1) *
                    itemsPerPage +
                    1}
                </span>{" "}

                to{" "}

                <span className="font-semibold text-[#18211D]">
                  {Math.min(
                    safeCurrentPage *
                      itemsPerPage,
                    filteredCollections.length
                  )}
                </span>{" "}

                of{" "}

                <span className="font-semibold text-[#18211D]">
                  {filteredCollections.length}
                </span>{" "}

                collections

              </p>

              <div className="flex items-center gap-2">

                <button
                  type="button"
                  disabled={
                    safeCurrentPage === 1
                  }
                  onClick={() =>
                    goToPage(
                      safeCurrentPage - 1
                    )
                  }
                  className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] bg-white text-[#475467] transition hover:bg-[#F5F7F6] disabled:cursor-not-allowed disabled:opacity-40"
                >

                  <ChevronLeft size={14} />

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
                  onClick={() =>
                    goToPage(
                      safeCurrentPage + 1
                    )
                  }
                  className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] bg-white text-[#475467] transition hover:bg-[#F5F7F6] disabled:cursor-not-allowed disabled:opacity-40"
                >

                  <ChevronRight size={14} />

                </button>

              </div>

            </div>
          )}

      </div>

    </div>
  );
};

export default Collections;