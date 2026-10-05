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

const API_BASE_URL =
  "https://final-year-research-rust.vercel.app/api/admin/farmers";

/* =========================================================
   BALANGODA AREA / ROUTE LIST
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
  const normalizedStatus = String(status || "").toLowerCase();

  const styles = {
    active: "bg-[#EDF8F0] text-[#0B6B2D]",
    pending: "bg-[#FFF4E5] text-[#B76E00]",
    rejected: "bg-[#FDECEC] text-[#C83E3E]",
  };

  const labels = {
    active: "Active",
    pending: "Pending",
    rejected: "Rejected",
  };

  return (
    <span
      className={`inline-flex rounded-full px-2.5 py-1 text-[10px] font-semibold ${
        styles[normalizedStatus] ||
        "bg-[#F2F4F7] text-[#667085]"
      }`}
    >
      {labels[normalizedStatus] || status || "Unknown"}
    </span>
  );
};

/* =========================================================
   CUSTOM DROPDOWN
========================================================= */

const CustomDropdown = ({
  value,
  options,
  onChange,
  icon: Icon,
  width = "w-full",
}) => {
  const [isOpen, setIsOpen] = useState(false);

  useEffect(() => {
    const handleClickOutside = () => {
      setIsOpen(false);
    };

    if (isOpen) {
      document.addEventListener("click", handleClickOutside);
    }

    return () => {
      document.removeEventListener("click", handleClickOutside);
    };
  }, [isOpen]);

  const handleButtonClick = (event) => {
    event.stopPropagation();
    setIsOpen((previous) => !previous);
  };

  const handleOptionClick = (option, event) => {
    event.stopPropagation();
    onChange(option);
    setIsOpen(false);
  };

  return (
    <div
      className={`relative ${width}`}
      onClick={(event) => event.stopPropagation()}
    >
      <button
        type="button"
        onClick={handleButtonClick}
        className={`flex h-10 w-full items-center justify-between gap-2 rounded-xl border bg-white px-3 text-[11px] outline-none transition ${
          isOpen
            ? "border-[#0B6B2D] ring-2 ring-[#0B6B2D]/10"
            : "border-[#E7ECE9] hover:border-[#C8DCCF]"
        }`}
      >
        <div className="flex min-w-0 items-center gap-2">
          {Icon && (
            <Icon
              size={14}
              className="shrink-0 text-[#667085]"
            />
          )}

          <span className="truncate text-[#475467]">
            {value}
          </span>
        </div>

        <ChevronDown
          size={14}
          className={`shrink-0 text-[#667085] transition-transform ${
            isOpen ? "rotate-180 text-[#0B6B2D]" : ""
          }`}
        />
      </button>

      {isOpen && (
        <div className="absolute left-0 top-[calc(100%+6px)] z-50 w-full overflow-hidden rounded-xl border border-[#E1EAE4] bg-white p-1.5 shadow-[0_8px_24px_rgba(16,24,40,0.12)]">
          <div className="max-h-60 overflow-y-auto">
            {options.map((option) => {
              const selected = option === value;

              return (
                <button
                  key={option}
                  type="button"
                  onClick={(event) =>
                    handleOptionClick(option, event)
                  }
                  className={`flex w-full items-center justify-between rounded-lg px-3 py-2.5 text-left text-[11px] transition ${
                    selected
                      ? "bg-[#EDF6F0] font-semibold text-[#0B6B2D]"
                      : "text-[#475467] hover:bg-[#F3F8F4] hover:text-[#0B6B2D]"
                  }`}
                >
                  <span>{option}</span>

                  {selected && (
                    <Check
                      size={14}
                      className="shrink-0 text-[#0B6B2D]"
                    />
                  )}
                </button>
              );
            })}
          </div>
        </div>
      )}
    </div>
  );
};

/* =========================================================
   FARMERS PAGE
========================================================= */

const Farmers = () => {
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

  const [selectedTab, setSelectedTab] =
    useState("All Farmers");

  const [searchText, setSearchText] = useState(
    searchParams.get("search") || ""
  );

  const [selectedArea, setSelectedArea] =
    useState("All Areas");

  const [selectedStatus, setSelectedStatus] =
    useState("All Status");

  const [isLoading, setIsLoading] = useState(true);

  const [isRefreshing, setIsRefreshing] = useState(false);

  const [error, setError] = useState("");

  /* =======================================================
     LOAD FARMERS
  ======================================================= */

  const loadFarmers = async (showRefreshState = false) => {
    try {
      if (showRefreshState) {
        setIsRefreshing(true);
      } else {
        setIsLoading(true);
      }

      setError("");

      const [
        farmersResponse,
        summaryResponse,
      ] = await Promise.all([
        fetch(API_BASE_URL),
        fetch(`${API_BASE_URL}/summary`),
      ]);

      const farmersData =
        await farmersResponse.json();

      const summaryData =
        await summaryResponse.json();

      if (
        !farmersResponse.ok ||
        farmersData.success !== true
      ) {
        throw new Error(
          farmersData.message ||
            "Failed to load farmers"
        );
      }

      if (
        !summaryResponse.ok ||
        summaryData.success !== true
      ) {
        throw new Error(
          summaryData.message ||
            "Failed to load farmer summary"
        );
      }

      /*
       * Backend farmer data
       *
       * Important fields:
       * farmer_id
       * full_name
       * nic_number
       * phone_number
       * route_name
       * monthly_weight
       * collections
       * status
       */

      setFarmers(
        Array.isArray(farmersData.farmers)
          ? farmersData.farmers
          : []
      );

      setSummary({
        total:
          Number(
            summaryData.summary?.total
          ) || 0,

        pending:
          Number(
            summaryData.summary?.pending
          ) || 0,

        active:
          Number(
            summaryData.summary?.active
          ) || 0,

        rejected:
          Number(
            summaryData.summary?.rejected
          ) || 0,
      });
    } catch (err) {
      console.error(
        "Load farmers error:",
        err
      );

      setError(
        err.message ||
          "Could not connect to the backend. Please make sure the server is running."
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
    loadFarmers();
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
    const value = event.target.value;

    setSearchText(value);

    const params = new URLSearchParams(
      searchParams
    );

    if (value.trim()) {
      params.set("search", value);
    } else {
      params.delete("search");
    }

    setSearchParams(params, {
      replace: true,
    });
  };

  /* =======================================================
     CLEAR SEARCH
  ======================================================= */

  const clearSearch = () => {
    setSearchText("");

    const params = new URLSearchParams(
      searchParams
    );

    params.delete("search");

    setSearchParams(params, {
      replace: true,
    });
  };

  /* =======================================================
     FILTER FARMERS
  ======================================================= */

  const filteredFarmers = useMemo(() => {
    const tabStatusMap = {
      Pending: "pending",
      Active: "active",
      Rejected: "rejected",
    };

    const normalizedSearch =
      searchText.trim().toLowerCase();

    return farmers.filter((farmer) => {
      const farmerStatus = String(
        farmer.status || ""
      ).toLowerCase();

      const tabStatus =
        tabStatusMap[selectedTab];

      /* =================================================
         TAB FILTER
      ================================================= */

      if (
        tabStatus &&
        farmerStatus !== tabStatus
      ) {
        return false;
      }

      /* =================================================
         STATUS FILTER
      ================================================= */

      if (
        selectedStatus !== "All Status" &&
        farmerStatus !==
          selectedStatus.toLowerCase()
      ) {
        return false;
      }

      /* =================================================
         ROUTE / AREA FILTER
      ================================================= */

      if (
        selectedArea !== "All Areas"
      ) {
        const farmerRoute = String(
          farmer.route_name || ""
        ).toLowerCase();

        if (
          !farmerRoute.includes(
            selectedArea.toLowerCase()
          )
        ) {
          return false;
        }
      }

      /* =================================================
         SEARCH FILTER
      ================================================= */

      if (normalizedSearch) {
        const searchableText = [
          farmer.farmer_id,
          farmer.full_name,
          farmer.nic_number,
          farmer.phone_number,
          farmer.route_name,
        ]
          .filter(Boolean)
          .join(" ")
          .toLowerCase();

        if (
          !searchableText.includes(
            normalizedSearch
          )
        ) {
          return false;
        }
      }

      return true;
    });
  }, [
    farmers,
    searchText,
    selectedArea,
    selectedStatus,
    selectedTab,
  ]);

  /* =======================================================
     AVAILABLE AREAS / ROUTES
  ======================================================= */

  const availableAreas = useMemo(() => {
    return BALANGODA_AREAS;
  }, []);

  /* =======================================================
     RENDER
  ======================================================= */

  return (
    <div className="w-full">

      {/* ===================================================
          SUMMARY CARDS
      ==================================================== */}

      <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">

        <SummaryCard
          title="Total Farmers"
          value={summary.total}
          icon={Users}
        />

        <SummaryCard
          title="Pending Approval"
          value={summary.pending}
          icon={UserPlus}
          iconBg="bg-[#FFF4E5]"
          iconColor="text-[#D97706]"
        />

        <SummaryCard
          title="Active Farmers"
          value={summary.active}
          icon={UserCheck}
        />

        <SummaryCard
          title="Rejected"
          value={summary.rejected}
          icon={UserX}
          iconBg="bg-[#FDECEC]"
          iconColor="text-[#C83E3E]"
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
              onChange={handleSearchChange}
              placeholder="Search by Farmer ID, name, NIC, phone or route..."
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

          {/* ROUTE DROPDOWN */}

          <div className="w-full xl:w-[150px]">
            <CustomDropdown
              value={selectedArea}
              options={[
                "All Areas",
                ...availableAreas,
              ]}
              onChange={setSelectedArea}
              icon={MapPin}
            />
          </div>

          {/* STATUS DROPDOWN */}

          <div className="w-full xl:w-[145px]">
            <CustomDropdown
              value={selectedStatus}
              options={[
                "All Status",
                "Pending",
                "Active",
                "Rejected",
              ]}
              onChange={setSelectedStatus}
            />
          </div>

          {/* REFRESH */}

          <button
            type="button"
            onClick={() =>
              loadFarmers(true)
            }
            disabled={isRefreshing}
            className="flex h-10 items-center justify-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[10px] font-semibold text-[#475467] transition hover:bg-[#F8FAF9] disabled:cursor-not-allowed disabled:opacity-60"
          >

            <RefreshCw
              size={14}
              className={
                isRefreshing
                  ? "animate-spin"
                  : ""
              }
            />

            Refresh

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
              {filteredFarmers.length} result
              {filteredFarmers.length === 1
                ? ""
                : "s"}
            </p>

          </div>
        )}

      </section>

      {/* ===================================================
          TABS
      ==================================================== */}

      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white px-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="flex flex-wrap gap-1">

          {[
            "All Farmers",
            "Pending",
            "Active",
            "Rejected",
          ].map((tab) => {

            const active =
              tab === selectedTab;

            return (
              <button
                key={tab}
                type="button"
                onClick={() => {
                  setSelectedTab(tab);
                  setSelectedStatus(
                    "All Status"
                  );
                }}
                className={`relative px-4 py-3 text-[10px] font-semibold transition ${
                  active
                    ? "text-[#0B6B2D]"
                    : "text-[#667085] hover:text-[#18211D]"
                }`}
              >

                {tab}

                {active && (
                  <span className="absolute bottom-0 left-3 right-3 h-0.5 rounded-full bg-[#0B6B2D]" />
                )}

              </button>
            );
          })}

        </div>

      </section>

      {/* ===================================================
          ERROR
      ==================================================== */}

      {error && (
        <div className="mt-5 rounded-xl border border-[#F7C5C1] bg-[#FFF4F3] px-4 py-3 text-[10px] font-medium text-[#B42318]">
          {error}
        </div>
      )}

      {/* ===================================================
          FARMER TABLE
      ==================================================== */}

      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        {/* HEADER */}

        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#EEF1EF] px-5 py-4">

          <div>

            <h2 className="text-[14px] font-bold text-[#18211D]">
              Farmer Registrations
            </h2>

            <p className="mt-1 text-[9px] text-[#667085]">
              Review farmer registrations and manage approved farmer accounts.
            </p>

          </div>

          <span className="text-[10px] font-medium text-[#667085]">
            {filteredFarmers.length} farmer
            {filteredFarmers.length === 1
              ? ""
              : "s"}
          </span>

        </div>

        {/* =================================================
            LOADING
        ================================================== */}

        {isLoading ? (

          <div className="flex min-h-[260px] items-center justify-center">

            <div className="flex flex-col items-center gap-3">

              <div className="h-7 w-7 animate-spin rounded-full border-2 border-[#DDE7E0] border-t-[#0B6B2D]" />

              <p className="text-[10px] font-medium text-[#667085]">
                Loading farmers...
              </p>

            </div>

          </div>

        ) : filteredFarmers.length === 0 ? (

          /* =================================================
             EMPTY
          ================================================== */

          <div className="flex min-h-[240px] items-center justify-center px-5">

            <div className="text-center">

              <Users
                size={30}
                className="mx-auto text-[#98A2B3]"
              />

              <p className="mt-3 text-[11px] font-semibold text-[#18211D]">
                No farmers found
              </p>

              <p className="mt-1 text-[9px] text-[#667085]">
                {searchText.trim()
                  ? `No farmers match "${searchText}".`
                  : "No farmer registrations match the selected filters."}
              </p>

              {searchText.trim() && (
                <button
                  type="button"
                  onClick={clearSearch}
                  className="mt-3 rounded-lg bg-[#EDF6F0] px-3 py-2 text-[9px] font-semibold text-[#0B6B2D] transition hover:bg-[#DDEFE1]"
                >
                  Clear Search
                </button>
              )}

            </div>

          </div>

        ) : (

          /* =================================================
             TABLE
          ================================================== */

          <div className="overflow-x-auto">

            <table className="w-full min-w-[1150px] border-collapse">

              <thead>

                <tr className="bg-[#FAFBFA]">

                  {[
                    "Farmer ID",
                    "Farmer",
                    "NIC",
                    "Phone",
                    "Route",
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

                {filteredFarmers.map((farmer) => {

                  /*
                   * MONTHLY WEIGHT
                   *
                   * Main backend field:
                   * farmer.monthly_weight
                   *
                   * Number() makes sure MySQL string values
                   * such as "125.50" are displayed correctly.
                   */

                  const monthlyWeight =
                    Number(
                      farmer.monthly_weight ?? 0
                    );

                  /*
                   * COLLECTION COUNT
                   */

                  const collectionCount =
                    Number(
                      farmer.collections ?? 0
                    );

                  return (

                    <tr
                      key={
                        farmer.id ||
                        farmer.farmer_id
                      }
                      className="transition hover:bg-[#FBFCFB]"
                    >

                      {/* FARMER ID */}

                      <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] font-semibold text-[#0B6B2D]">
                        {farmer.farmer_id || "—"}
                      </td>

                      {/* FARMER */}

                      <td className="border-b border-[#F0F2F1] px-5 py-3.5">

                        <div className="flex items-center gap-3">

                          <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-[#EDF6F0] text-[10px] font-bold text-[#0B6B2D]">

                            {(farmer.full_name || "F")
                              .charAt(0)
                              .toUpperCase()}

                          </div>

                          <p className="whitespace-nowrap text-[11px] font-semibold text-[#18211D]">
                            {farmer.full_name ||
                              "Unknown Farmer"}
                          </p>

                        </div>

                      </td>

                      {/* NIC */}

                      <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] text-[#667085]">
                        {farmer.nic_number || "—"}
                      </td>

                      {/* PHONE */}

                      <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] text-[#667085]">
                        {farmer.phone_number || "—"}
                      </td>

                      {/* ROUTE */}

                      <td className="border-b border-[#F0F2F1] px-5 py-3.5">

                        <div className="flex items-center gap-2">

                          <MapPin
                            size={13}
                            className="shrink-0 text-[#0B6B2D]"
                          />

                          <span className="whitespace-nowrap text-[10px] font-medium text-[#475467]">
                            {farmer.route_name ||
                              "Not assigned"}
                          </span>

                        </div>

                      </td>

                      {/* MONTHLY WEIGHT */}

                      <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5">

                        <div className="flex items-baseline">

                          <span className="text-[11px] font-bold text-[#18211D]">
                            {monthlyWeight.toLocaleString(
                              "en-US",
                              {
                                minimumFractionDigits: 1,
                                maximumFractionDigits: 1,
                              }
                            )}
                          </span>

                          <span className="ml-1 text-[9px] font-medium text-[#98A2B3]">
                            kg
                          </span>

                        </div>

                      </td>

                      {/* COLLECTIONS */}

                      <td className="border-b border-[#F0F2F1] px-5 py-3.5 text-[11px] font-semibold text-[#475467]">

                        {Number.isNaN(
                          collectionCount
                        )
                          ? 0
                          : collectionCount}

                      </td>

                      {/* STATUS */}

                      <td className="border-b border-[#F0F2F1] px-5 py-3.5">

                        <StatusBadge
                          status={farmer.status}
                        />

                      </td>

                      {/* ACTION */}

                      <td className="border-b border-[#F0F2F1] px-5 py-3.5">

                        <button
                          type="button"
                          title="View Farmer Details"
                          onClick={() =>
                            navigate(
                              `/farmers/${farmer.farmer_id}`
                            )
                          }
                          className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#667085] transition hover:border-[#BFD8C6] hover:bg-[#EDF6F0] hover:text-[#0B6B2D]"
                        >

                          <Eye size={14} />

                        </button>

                      </td>

                    </tr>

                  );
                })}

              </tbody>

            </table>

          </div>

        )}

        {/* =================================================
            FOOTER
        ================================================== */}

        {!isLoading &&
          filteredFarmers.length > 0 && (

            <div className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">

              <p className="text-[9px] text-[#98A2B3]">
                Showing{" "}
                {filteredFarmers.length} of{" "}
                {summary.total} farmers
              </p>

              <div className="flex items-center gap-1">

                <button
                  type="button"
                  disabled
                  className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#98A2B3] opacity-50"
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
                  disabled
                  className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#98A2B3] opacity-50"
                >
                  <ChevronRight size={14} />
                </button>

              </div>

            </div>

          )}

      </section>

    </div>
  );
};

export default Farmers;
