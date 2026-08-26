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
  MapPin,
  RefreshCw,
} from "lucide-react";

import { useNavigate } from "react-router-dom";
import {
  useEffect,
  useMemo,
  useState,
} from "react";

const API_URL =
  "http://localhost:5000/api/admin/collectors";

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
  const normalized =
    String(status || "").toLowerCase();

  const styles = {
    active:
      "bg-[#EDF8F0] text-[#0B6B2D]",

    inactive:
      "bg-[#F2F4F7] text-[#667085]",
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

  const [collectors, setCollectors] =
    useState([]);

  const [searchText, setSearchText] =
    useState("");

  const [selectedArea, setSelectedArea] =
    useState("All Areas");

  const [selectedStatus, setSelectedStatus] =
    useState("All Status");

  const [isLoading, setIsLoading] =
    useState(true);

  const [error, setError] =
    useState("");

  /* =========================================================
     LOAD COLLECTORS FROM BACKEND
  ========================================================= */

  const loadCollectors = async () => {
    try {
      setIsLoading(true);
      setError("");

      const response = await fetch(API_URL);

      const data = await response.json();

      if (!response.ok || !data.success) {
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
    }
  };

  /* =========================================================
     INITIAL LOAD
  ========================================================= */

  useEffect(() => {
    loadCollectors();
  }, []);

  /* =========================================================
     SUMMARY DATA
  ========================================================= */

  const totalCollectors =
    collectors.length;

  const activeCollectors =
    collectors.filter(
      (collector) =>
        String(
          collector.status
        ).toLowerCase() === "active"
    ).length;

  const inactiveCollectors =
    collectors.filter(
      (collector) =>
        String(
          collector.status
        ).toLowerCase() === "inactive"
    ).length;

  const unassignedCollectors =
    collectors.filter(
      (collector) =>
        !collector.route_id
    ).length;

  /* =========================================================
     AVAILABLE AREAS
  ========================================================= */

  const availableAreas = useMemo(() => {
    const areas = collectors
      .map(
        (collector) =>
          collector.district
      )
      .filter(Boolean);

    return [
      ...new Set(areas),
    ];
  }, [collectors]);

  /* =========================================================
     FILTER COLLECTORS
  ========================================================= */

  const filteredCollectors =
    useMemo(() => {
      const search =
        searchText
          .trim()
          .toLowerCase();

      return collectors.filter(
        (collector) => {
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

          const matchesStatus =
            selectedStatus ===
              "All Status" ||
            String(
              collector.status
            ).toLowerCase() ===
              selectedStatus.toLowerCase();

          const matchesArea =
            selectedArea ===
              "All Areas" ||
            collector.district ===
              selectedArea;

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

  return (
    <div className="w-full">

      {/* =====================================================
          PAGE ACTION
      ===================================================== */}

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

      {/* =====================================================
          SUMMARY CARDS
      ===================================================== */}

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
          value={
            unassignedCollectors
          }
          icon={MapPinned}
          iconBg="bg-[#FFF4E5]"
          iconColor="text-[#D97706]"
        />

      </section>

      {/* =====================================================
          SEARCH + FILTERS
      ===================================================== */}

      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="flex flex-col gap-3 xl:flex-row xl:items-center">

          {/* SEARCH */}

          <div className="flex h-10 flex-1 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-3">

            <Search
              size={16}
              className="text-[#98A2B3]"
            />

            <input
              type="text"
              value={searchText}
              onChange={(event) =>
                setSearchText(
                  event.target.value
                )
              }
              placeholder="Search by Collector ID, name, NIC or phone..."
              className="w-full border-none bg-transparent text-[11px] text-[#18211D] outline-none placeholder:text-[#98A2B3]"
            />

          </div>

          {/* AREA */}

          <select
            value={selectedArea}
            onChange={(event) =>
              setSelectedArea(
                event.target.value
              )
            }
            className="h-10 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] text-[#475467] outline-none focus:border-[#0B6B2D]"
          >
            <option value="All Areas">
              All Areas
            </option>

            {availableAreas.map(
              (area) => (
                <option
                  key={area}
                  value={area}
                >
                  {area}
                </option>
              )
            )}

          </select>

          {/* STATUS */}

          <select
            value={selectedStatus}
            onChange={(event) =>
              setSelectedStatus(
                event.target.value
              )
            }
            className="h-10 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] text-[#475467] outline-none focus:border-[#0B6B2D]"
          >
            <option value="All Status">
              All Status
            </option>

            <option value="active">
              Active
            </option>

            <option value="inactive">
              Inactive
            </option>

          </select>

          {/* REFRESH */}

          <button
            type="button"
            onClick={loadCollectors}
            disabled={isLoading}
            title="Refresh Collectors"
            className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-[#E7ECE9] bg-white text-[#667085] transition hover:bg-[#F8FAF9] hover:text-[#0B6B2D] disabled:opacity-50"
          >
            <RefreshCw
              size={15}
              className={
                isLoading
                  ? "animate-spin"
                  : ""
              }
            />
          </button>

        </div>

      </section>

      {/* =====================================================
          ERROR MESSAGE
      ===================================================== */}

      {error && (
        <div className="mt-5 flex items-center justify-between gap-4 rounded-xl border border-[#F7C5C1] bg-[#FFF4F3] px-4 py-3">

          <p className="text-[10px] font-semibold text-[#B42318]">
            {error}
          </p>

          <button
            type="button"
            onClick={loadCollectors}
            className="text-[10px] font-semibold text-[#B42318] underline"
          >
            Try Again
          </button>

        </div>
      )}

      {/* =====================================================
          COLLECTORS TABLE
      ===================================================== */}

      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        {/* TABLE TITLE */}

        <div className="flex items-center justify-between border-b border-[#EEF1EF] px-5 py-4">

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
              collectors
            </span>
          )}

        </div>

        {/* =================================================
            LOADING
        ================================================= */}

        {isLoading ? (
          <div className="flex min-h-[280px] items-center justify-center">

            <div className="flex flex-col items-center gap-3">

              <div className="h-8 w-8 animate-spin rounded-full border-2 border-[#DDE7E0] border-t-[#0B6B2D]" />

              <p className="text-[10px] font-medium text-[#667085]">
                Loading collectors...
              </p>

            </div>

          </div>
        ) : filteredCollectors.length >
          0 ? (
          <>
            {/* =============================================
                TABLE
            ============================================= */}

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
                            <Eye
                              size={14}
                            />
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
            ============================================= */}

            <div className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">

              <p className="text-[9px] text-[#98A2B3]">
                Showing{" "}
                {filteredCollectors.length}{" "}
                of {totalCollectors} collectors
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
             EMPTY DATABASE
          ================================================= */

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
                  : "No collectors match the current search or filters."}

              </p>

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