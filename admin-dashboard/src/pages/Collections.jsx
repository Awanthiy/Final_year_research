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
  RefreshCw,
} from "lucide-react";
import { useEffect, useMemo, useState } from "react";
import CollectionDetails from "./CollectionDetails";

const API_BASE_URL = "http://localhost:5000";

const formatNumber = (value, decimals = 2) => {
  const number = Number(value);
  if (!Number.isFinite(number)) return Number(0).toFixed(decimals);

  return number.toLocaleString("en-LK", {
    minimumFractionDigits: decimals,
    maximumFractionDigits: decimals,
  });
};

const formatWeight = (value) => `${formatNumber(value, 2)} kg`;
const formatCurrency = (value) => `LKR ${formatNumber(value, 2)}`;

const formatDate = (value) => {
  if (!value) return "---";

  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return "---";

  return new Intl.DateTimeFormat("en-GB", {
    day: "2-digit",
    month: "short",
    year: "numeric",
  }).format(date);
};

const formatTime = (value) => {
  if (!value) return "---";

  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return "---";

  return new Intl.DateTimeFormat("en-US", {
    hour: "2-digit",
    minute: "2-digit",
    hour12: true,
  }).format(date);
};

const normaliseStatus = (value) => {
  const status = String(value || "pending").toLowerCase();

  if (status === "verified") return "Verified";
  if (status === "rejected") return "Rejected";

  return "Pending";
};

const isSameDay = (value, target) => {
  const date = new Date(value);

  if (Number.isNaN(date.getTime()) || !target) return false;

  return (
    date.getFullYear() === target.getFullYear() &&
    date.getMonth() === target.getMonth() &&
    date.getDate() === target.getDate()
  );
};

const SummaryCard = ({
  title,
  value,
  icon: Icon,
  iconBg = "bg-[#EDF6F0]",
  iconColor = "text-[#0B6B2D]",
}) => (
  <div className="rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
    <div className="flex items-center justify-between">
      <div>
        <p className="text-[11px] font-medium text-[#667085]">{title}</p>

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
  const [collections, setCollections] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState("");

  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState("All Status");
  const [dateFilter, setDateFilter] = useState("Today");
  const [currentPage, setCurrentPage] = useState(1);

  // Selected collection for the View screen.
  const [selectedCollection, setSelectedCollection] = useState(null);

  const itemsPerPage = 8;

  const loadCollections = async () => {
    setIsLoading(true);
    setError("");

    try {
      const response = await fetch(
        `${API_BASE_URL}/api/collections/admin/all`
      );

      const data = await response.json();

      if (!response.ok || data.success !== true) {
        throw new Error(data.message || "Unable to load collections");
      }

      setCollections(
        Array.isArray(data.collections) ? data.collections : []
      );
    } catch (err) {
      console.error("Load collections error:", err);

      setCollections([]);
      setError(
        err.message || "Unable to load collection records."
      );
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => {
    loadCollections();
  }, []);

  const summary = useMemo(() => {
    const today = new Date();

    const todaysRecords = collections.filter((item) =>
      isSameDay(
        item.collection_date || item.created_at,
        today
      )
    );

    const todayNetWeight = todaysRecords.reduce(
      (total, item) =>
        total + Number(item.net_weight || 0),
      0
    );

    return {
      todayCount: todaysRecords.length,
      todayNetWeight,

      verified: collections.filter(
        (item) =>
          String(item.status).toLowerCase() ===
          "verified"
      ).length,

      pending: collections.filter(
        (item) =>
          String(item.status).toLowerCase() ===
          "pending"
      ).length,
    };
  }, [collections]);

  const filteredCollections = useMemo(() => {
    const query = search.trim().toLowerCase();
    const now = new Date();

    return collections.filter((item) => {
      const status = normaliseStatus(item.status);

      if (
        statusFilter !== "All Status" &&
        status !== statusFilter
      ) {
        return false;
      }

      const rawDate =
        item.collection_date || item.created_at;

      const itemDate = new Date(rawDate);

      if (
        dateFilter === "Today" &&
        !isSameDay(rawDate, now)
      ) {
        return false;
      }

      if (
        dateFilter === "Last 7 Days" &&
        !Number.isNaN(itemDate.getTime())
      ) {
        const sevenDaysAgo = new Date();

        sevenDaysAgo.setDate(
          now.getDate() - 6
        );

        sevenDaysAgo.setHours(0, 0, 0, 0);

        if (
          itemDate < sevenDaysAgo ||
          itemDate > now
        ) {
          return false;
        }
      }

      if (
        dateFilter === "This Month" &&
        !Number.isNaN(itemDate.getTime())
      ) {
        if (
          itemDate.getMonth() !==
            now.getMonth() ||
          itemDate.getFullYear() !==
            now.getFullYear()
        ) {
          return false;
        }
      }

      if (!query) return true;

      return [
        item.collection_id,
        item.farmer_id,
        item.farmer_name,
        item.collector_id,
        item.collector_name,
        item.route_name,
      ].some((value) =>
        String(value || "")
          .toLowerCase()
          .includes(query)
      );
    });
  }, [
    collections,
    search,
    statusFilter,
    dateFilter,
  ]);

  useEffect(() => {
    setCurrentPage(1);
  }, [
    search,
    statusFilter,
    dateFilter,
  ]);

  const totalPages = Math.max(
    1,
    Math.ceil(
      filteredCollections.length /
        itemsPerPage
    )
  );

  const startIndex =
    (currentPage - 1) * itemsPerPage;

  const pageItems =
    filteredCollections.slice(
      startIndex,
      startIndex + itemsPerPage
    );

  const visiblePages = Array.from(
    { length: Math.min(3, totalPages) },
    (_, index) => {
      if (totalPages <= 3) {
        return index + 1;
      }

      if (currentPage <= 2) {
        return index + 1;
      }

      if (currentPage >= totalPages - 1) {
        return totalPages - 2 + index;
      }

      return currentPage - 1 + index;
    }
  );

  // =========================================================
  // COLLECTION DETAILS SCREEN
  // =========================================================

  if (selectedCollection) {
    return (
      <CollectionDetails
        collection={selectedCollection}
        onBack={() => setSelectedCollection(null)}
        onRefresh={loadCollections}
      />
    );
  }

  return (
    <div className="w-full">
      <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <SummaryCard
          title="Today's Collections"
          value={summary.todayCount}
          icon={ClipboardList}
        />

        <SummaryCard
          title="Today's Net Weight"
          value={`${formatNumber(
            summary.todayNetWeight,
            2
          )} kg`}
          icon={Scale}
        />

        <SummaryCard
          title="Verified"
          value={summary.verified}
          icon={BadgeCheck}
        />

        <SummaryCard
          title="Pending"
          value={summary.pending}
          icon={Clock3}
          iconBg="bg-[#FFF7E8]"
          iconColor="text-[#D97706]"
        />
      </section>

      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="flex flex-col gap-3 xl:flex-row xl:items-center">
          <div className="flex h-10 flex-1 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-3">
            <Search
              size={16}
              className="text-[#98A2B3]"
            />

            <input
              type="text"
              value={search}
              onChange={(event) =>
                setSearch(event.target.value)
              }
              placeholder="Search collection ID, farmer or collector..."
              className="w-full border-none bg-transparent text-[11px] text-[#18211D] outline-none placeholder:text-[#98A2B3]"
            />
          </div>

          <select
            value={statusFilter}
            onChange={(event) =>
              setStatusFilter(event.target.value)
            }
            className="h-10 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] text-[#475467] outline-none"
          >
            <option>All Status</option>
            <option>Verified</option>
            <option>Pending</option>
            <option>Rejected</option>
          </select>

          <select
            value={dateFilter}
            onChange={(event) =>
              setDateFilter(event.target.value)
            }
            className="h-10 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] text-[#475467] outline-none"
          >
            <option>Today</option>
            <option>Last 7 Days</option>
            <option>This Month</option>
            <option>All Time</option>
          </select>

          <button
            type="button"
            onClick={loadCollections}
            className="flex h-10 items-center justify-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] font-medium text-[#475467] transition hover:bg-[#F8FAF9]"
          >
            <RefreshCw
              size={15}
              className={
                isLoading ? "animate-spin" : ""
              }
            />

            Refresh
          </button>

          <button
            type="button"
            className="flex h-10 items-center justify-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] font-medium text-[#475467] transition hover:bg-[#F8FAF9]"
          >
            <SlidersHorizontal size={15} />
            Filters
          </button>
        </div>
      </section>

      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="flex items-center justify-between border-b border-[#EEF1EF] px-5 py-4">
          <div>
            <h2 className="text-[14px] font-bold text-[#18211D]">
              Collection Records
            </h2>

            <p className="mt-1 text-[9px] text-[#667085]">
              Tea collection records submitted through
              the collector application.
            </p>
          </div>

          <span className="text-[10px] font-medium text-[#667085]">
            {filteredCollections.length} record
            {filteredCollections.length === 1
              ? ""
              : "s"}
          </span>
        </div>

        {error && (
          <div className="border-b border-[#FEE4E2] bg-[#FFF6F5] px-5 py-3 text-[10px] font-medium text-[#D92D20]">
            {error}
          </div>
        )}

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
              {isLoading ? (
                <tr>
                  <td
                    colSpan={12}
                    className="px-4 py-10 text-center text-[11px] text-[#667085]"
                  >
                    Loading collection records...
                  </td>
                </tr>
              ) : pageItems.length === 0 ? (
                <tr>
                  <td
                    colSpan={12}
                    className="px-4 py-10 text-center"
                  >
                    <p className="text-[11px] font-semibold text-[#475467]">
                      No collection records found.
                    </p>

                    <p className="mt-1 text-[9px] text-[#98A2B3]">
                      New collections submitted by
                      collectors will appear here.
                    </p>
                  </td>
                </tr>
              ) : (
                pageItems.map((item) => {
                  const status =
                    normaliseStatus(
                      item.status
                    );

                  const totalDeductions =
                    Number(
                      item.total_deduction || 0
                    );

                  return (
                    <tr
                      key={item.id}
                      className="transition hover:bg-[#FBFCFB]"
                    >
                      <td className="whitespace-nowrap border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] font-semibold text-[#0B6B2D]">
                        {item.collection_id ||
                          "---"}
                      </td>

                      <td className="border-b border-[#F0F2F1] px-4 py-3.5">
                        <p className="whitespace-nowrap text-[11px] font-semibold text-[#18211D]">
                          {item.farmer_name ||
                            "---"}
                        </p>

                        <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                          {item.farmer_id ||
                            "---"}
                        </p>
                      </td>

                      <td className="border-b border-[#F0F2F1] px-4 py-3.5">
                        <p className="whitespace-nowrap text-[10px] font-medium text-[#475467]">
                          {item.collector_name ||
                            "---"}
                        </p>

                        <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                          {item.collector_id ||
                            "---"}
                        </p>
                      </td>

                      <td className="border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] font-medium text-[#475467]">
                        {formatWeight(
                          item.gross_weight
                        )}
                      </td>

                      <td className="border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] text-[#667085]">
                        {item.bag_count ?? 0}
                      </td>

                      <td className="border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] text-[#D92D20]">
                        -{" "}
                        {formatWeight(
                          totalDeductions
                        )}
                      </td>

                      <td className="border-b border-[#F0F2F1] px-4 py-3.5 text-[11px] font-bold text-[#0B6B2D]">
                        {formatWeight(
                          item.net_weight
                        )}
                      </td>

                      <td className="whitespace-nowrap border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] text-[#667085]">
                        {formatCurrency(
                          item.rate
                        )}
                      </td>

                      <td className="whitespace-nowrap border-b border-[#F0F2F1] px-4 py-3.5 text-[10px] font-semibold text-[#18211D]">
                        {formatCurrency(
                          item.estimated_value
                        )}
                      </td>

                      <td className="whitespace-nowrap border-b border-[#F0F2F1] px-4 py-3.5">
                        <p className="text-[10px] font-medium text-[#475467]">
                          {formatDate(
                            item.collection_date
                          )}
                        </p>

                        <p className="mt-0.5 text-[9px] text-[#98A2B3]">
                          {formatTime(
                            item.created_at
                          )}
                        </p>
                      </td>

                      <td className="border-b border-[#F0F2F1] px-4 py-3.5">
                        <StatusBadge
                          status={status}
                        />
                      </td>

                      <td className="border-b border-[#F0F2F1] px-4 py-3.5">
                        <button
                          type="button"
                          title="View Collection"
                          onClick={() =>
                            setSelectedCollection(
                              item
                            )
                          }
                          className="flex items-center gap-1.5 rounded-lg px-2 py-1.5 text-[10px] font-semibold text-[#0B6B2D] transition hover:bg-[#EDF6F0]"
                        >
                          <Eye size={14} />
                          View
                        </button>
                      </td>
                    </tr>
                  );
                })
              )}
            </tbody>
          </table>
        </div>

        <div className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">
          <p className="text-[9px] text-[#98A2B3]">
            {filteredCollections.length === 0
              ? "Showing 0 collections"
              : `Showing ${
                  startIndex + 1
                } to ${Math.min(
                  startIndex + itemsPerPage,
                  filteredCollections.length
                )} of ${
                  filteredCollections.length
                } collections`}
          </p>

          <div className="flex items-center gap-1">
            <button
              type="button"
              disabled={currentPage === 1}
              onClick={() =>
                setCurrentPage((page) =>
                  Math.max(1, page - 1)
                )
              }
              className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#667085] hover:bg-[#F8FAF9] disabled:cursor-not-allowed disabled:opacity-40"
            >
              <ChevronLeft size={14} />
            </button>

            {visiblePages.map((page) => (
              <button
                key={page}
                type="button"
                onClick={() =>
                  setCurrentPage(page)
                }
                className={`flex h-8 w-8 items-center justify-center rounded-lg text-[10px] font-semibold ${
                  currentPage === page
                    ? "bg-[#0B6B2D] text-white"
                    : "text-[#667085] hover:bg-[#F5F7F6]"
                }`}
              >
                {page}
              </button>
            ))}

            <button
              type="button"
              disabled={
                currentPage === totalPages
              }
              onClick={() =>
                setCurrentPage((page) =>
                  Math.min(
                    totalPages,
                    page + 1
                  )
                )
              }
              className="flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] text-[#667085] hover:bg-[#F8FAF9] disabled:cursor-not-allowed disabled:opacity-40"
            >
              <ChevronRight size={14} />
            </button>
          </div>
        </div>
      </section>
    </div>
  );
};

export default Collections;
