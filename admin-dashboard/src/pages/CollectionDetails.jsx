import {
  ArrowLeft,
  CheckCircle2,
  Clock3,
  XCircle,
  UserRound,
  ContactRound,
  MapPin,
  CalendarDays,
  Scale,
  Package,
  Calculator,
  Banknote,
  RefreshCw,
  AlertCircle,
} from "lucide-react";

import { useCallback, useEffect, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";

// ==========================================================
// API
// ==========================================================

const API_BASE_URL = "https://final-year-research-rust.vercel.app";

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

const formatDateTime = (value) => {
  if (!value) return "---";

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) {
    return "---";
  }

  return new Intl.DateTimeFormat("en-GB", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  }).format(date);
};

const normaliseStatus = (value) => {
  const status = String(value || "pending").toLowerCase();

  if (status === "verified") return "Verified";
  if (status === "rejected") return "Rejected";

  return "Pending";
};

// ==========================================================
// STATUS BADGE
// ==========================================================

const StatusBadge = ({ status }) => {
  const config = {
    Verified: {
      icon: CheckCircle2,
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
// INFO ITEM
// ==========================================================

const InfoItem = ({
  icon: Icon,
  label,
  value,
}) => {
  return (
    <div className="rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] p-4">
      <div className="flex items-center gap-2">
        <Icon
          size={14}
          className="text-[#0B6B2D]"
        />

        <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
          {label}
        </p>
      </div>

      <p className="mt-2 text-[12px] font-semibold text-[#18211D]">
        {value || "---"}
      </p>
    </div>
  );
};

// ==========================================================
// WEIGHT ROW
// ==========================================================

const WeightRow = ({
  label,
  value,
  highlight = false,
  negative = false,
}) => {
  return (
    <div
      className={`flex items-center justify-between border-b border-[#EEF1EF] py-3 last:border-b-0 ${
        highlight
          ? "rounded-lg bg-[#EDF8F0] px-3"
          : ""
      }`}
    >
      <span className="text-[10px] text-[#667085]">
        {label}
      </span>

      <span
        className={`text-[11px] font-semibold ${
          highlight
            ? "text-[#0B6B2D]"
            : negative
            ? "text-[#D92D20]"
            : "text-[#18211D]"
        }`}
      >
        {value}
      </span>
    </div>
  );
};

// ==========================================================
// COLLECTION DETAILS
// ==========================================================

const CollectionDetails = () => {
  const { id } = useParams();
  const navigate = useNavigate();

  const [collection, setCollection] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  // ========================================================
  // LOAD COLLECTION
  // ========================================================

  const loadCollection = useCallback(async () => {
    if (!id) {
      setError("Collection ID is missing.");
      setLoading(false);
      return;
    }

    try {
      setLoading(true);
      setError("");

      const token =
        localStorage.getItem("adminToken") ||
        localStorage.getItem("token");

      const headers = {
        "Content-Type": "application/json",
      };

      if (token) {
        headers.Authorization = `Bearer ${token}`;
      }

      // ====================================================
      // GET ALL COLLECTIONS
      //
      // We use the existing admin/all endpoint and
      // find the requested collection by database ID.
      // ====================================================

      const response = await fetch(
        `${API_BASE_URL}/api/collections/admin/all`,
        {
          method: "GET",
          headers,
        }
      );

      const data = await response.json();

      console.log(
        "COLLECTION DETAILS STATUS:",
        response.status
      );

      console.log(
        "COLLECTION DETAILS RESPONSE:",
        data
      );

      if (!response.ok) {
        throw new Error(
          data?.message ||
            "Failed to load collection details"
        );
      }

      const collections =
        Array.isArray(data?.collections)
          ? data.collections
          : [];

      // ====================================================
      // FIND COLLECTION BY DATABASE ID
      // ====================================================

      const foundCollection =
        collections.find(
          (item) =>
            String(item.id) === String(id)
        );

      if (!foundCollection) {
        throw new Error(
          "Collection not found."
        );
      }

      setCollection(foundCollection);
    } catch (err) {
      console.error(
        "Load collection details error:",
        err
      );

      setError(
        err?.message ||
          "Unable to load collection details."
      );
    } finally {
      setLoading(false);
    }
  }, [id]);

  // ========================================================
  // INITIAL LOAD
  // ========================================================

  useEffect(() => {
    loadCollection();
  }, [loadCollection]);

  // ========================================================
  // BACK
  // ========================================================

  const handleBack = () => {
    navigate("/collections");
  };

  // ========================================================
  // LOADING
  // ========================================================

  if (loading) {
    return (
      <div className="flex min-h-[500px] w-full items-center justify-center">
        <div className="flex flex-col items-center gap-3">
          <RefreshCw
            size={24}
            className="animate-spin text-[#0B6B2D]"
          />

          <p className="text-[12px] text-[#667085]">
            Loading collection details...
          </p>
        </div>
      </div>
    );
  }

  // ========================================================
  // ERROR
  // ========================================================

  if (error || !collection) {
    return (
      <div className="w-full">
        <div className="mb-5 flex items-center gap-3">
          <button
            type="button"
            onClick={handleBack}
            className="flex h-9 w-9 items-center justify-center rounded-xl border border-[#E7ECE9] bg-white text-[#475467] transition hover:bg-[#F5F7F6]"
          >
            <ArrowLeft size={16} />
          </button>

          <div>
            <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
              Collection Details
            </p>

            <h1 className="mt-1 text-[20px] font-bold text-[#18211D]">
              Collection
            </h1>
          </div>
        </div>

        <div className="rounded-2xl border border-[#F2D0CE] bg-[#FFF8F7] p-6">
          <div className="flex items-start gap-3">
            <AlertCircle
              size={20}
              className="mt-0.5 text-[#D92D20]"
            />

            <div>
              <h2 className="text-[13px] font-bold text-[#18211D]">
                Unable to load collection
              </h2>

              <p className="mt-1 text-[11px] text-[#667085]">
                {error ||
                  "Collection could not be found."}
              </p>

              <div className="mt-4 flex gap-2">
                <button
                  type="button"
                  onClick={loadCollection}
                  className="flex items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 py-2 text-[10px] font-semibold text-white transition hover:bg-[#095A25]"
                >
                  <RefreshCw size={13} />
                  Try Again
                </button>

                <button
                  type="button"
                  onClick={handleBack}
                  className="rounded-xl border border-[#E7ECE9] bg-white px-4 py-2 text-[10px] font-semibold text-[#475467] transition hover:bg-[#F5F7F6]"
                >
                  Back to Collections
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    );
  }

  // ========================================================
  // VALUES
  // ========================================================

  const totalDeduction = Number(
    collection.total_deduction || 0
  );

  const status = normaliseStatus(
    collection.status
  );

  // ========================================================
  // PAGE
  // ========================================================

  return (
    <div className="w-full">

      {/* ====================================================
          HEADER
      ==================================================== */}

      <div className="mb-5 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="flex items-center gap-3">

          <button
            type="button"
            onClick={handleBack}
            className="flex h-9 w-9 items-center justify-center rounded-xl border border-[#E7ECE9] bg-white text-[#475467] transition hover:bg-[#F5F7F6]"
            title="Back to Collections"
          >
            <ArrowLeft size={16} />
          </button>

          <div>
            <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
              Collection Details
            </p>

            <h1 className="mt-1 text-[20px] font-bold text-[#18211D]">
              {collection.collection_id ||
                "---"}
            </h1>
          </div>
        </div>

        <div className="flex items-center gap-2">

          <StatusBadge status={status} />

          <button
            type="button"
            onClick={loadCollection}
            className="flex h-9 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[10px] font-medium text-[#475467] transition hover:bg-[#F5F7F6]"
          >
            <RefreshCw size={14} />
            Refresh
          </button>

        </div>
      </div>

      {/* ====================================================
          PEOPLE / ROUTE
      ==================================================== */}

      <section className="grid grid-cols-1 gap-4 lg:grid-cols-3">

        <InfoItem
          icon={UserRound}
          label="Farmer"
          value={
            collection.farmer_name ||
            collection.farmer_id ||
            "---"
          }
        />

        <InfoItem
          icon={ContactRound}
          label="Collector"
          value={
            collection.collector_name ||
            collection.collector_id ||
            "---"
          }
        />

        <InfoItem
          icon={MapPin}
          label="Route"
          value={
            collection.route_name ||
            collection.route_id ||
            "---"
          }
        />

      </section>

      {/* ====================================================
          COLLECTION INFORMATION
      ==================================================== */}

      <section className="mt-4 rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="mb-4 flex items-center gap-2">
          <CalendarDays
            size={16}
            className="text-[#0B6B2D]"
          />

          <h2 className="text-[13px] font-bold text-[#18211D]">
            Collection Information
          </h2>
        </div>

        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-4">

          <InfoItem
            icon={CalendarDays}
            label="Collection Date"
            value={formatDate(
              collection.collection_date
            )}
          />

          <InfoItem
            icon={Package}
            label="Bag Count"
            value={
              collection.bag_count ??
              "0"
            }
          />

          <InfoItem
            icon={Scale}
            label="Gross Weight"
            value={formatWeight(
              collection.gross_weight
            )}
          />

          <InfoItem
            icon={Scale}
            label="Net Weight"
            value={formatWeight(
              collection.net_weight
            )}
          />

        </div>
      </section>

      {/* ====================================================
          WEIGHT / DEDUCTION
      ==================================================== */}

      <section className="mt-4 grid grid-cols-1 gap-4 lg:grid-cols-2">

        {/* ==================================================
            WEIGHT
        ================================================== */}

        <div className="rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

          <div className="mb-3 flex items-center gap-2">
            <Scale
              size={16}
              className="text-[#0B6B2D]"
            />

            <h2 className="text-[13px] font-bold text-[#18211D]">
              Weight & Deductions
            </h2>
          </div>

          <WeightRow
            label="Gross Weight"
            value={formatWeight(
              collection.gross_weight
            )}
          />

          <WeightRow
            label="Bag Deduction"
            value={`- ${formatWeight(
              collection.bag_deduction
            )}`}
            negative
          />

          <WeightRow
            label="Other Deduction"
            value={`- ${formatWeight(
              collection.other_deduction
            )}`}
            negative
          />

          <WeightRow
            label="Total Deduction"
            value={`- ${formatWeight(
              totalDeduction
            )}`}
            negative
          />

          <WeightRow
            label="Net Weight"
            value={formatWeight(
              collection.net_weight
            )}
            highlight
          />

        </div>

        {/* ==================================================
            COLLECTION VALUE
        ================================================== */}

        <div className="rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

          <div className="mb-3 flex items-center gap-2">
            <Calculator
              size={16}
              className="text-[#0B6B2D]"
            />

            <h2 className="text-[13px] font-bold text-[#18211D]">
              Collection Value
            </h2>
          </div>

          <div className="rounded-xl bg-[#F7FAF7] p-4">

            <div className="flex items-center justify-between border-b border-[#E7ECE9] pb-3">

              <span className="text-[10px] text-[#667085]">
                Rate
              </span>

              <span className="text-[12px] font-semibold text-[#18211D]">
                {formatCurrency(
                  collection.rate
                )}
              </span>

            </div>

            <div className="mt-3 flex items-center justify-between">

              <div>
                <p className="text-[9px] text-[#98A2B3]">
                  Estimated Value
                </p>

                <p className="mt-1 text-[21px] font-bold text-[#0B6B2D]">
                  {formatCurrency(
                    collection.estimated_value
                  )}
                </p>
              </div>

              <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#EAF5ED]">
                <Banknote
                  size={20}
                  className="text-[#0B6B2D]"
                />
              </div>

            </div>
          </div>

          <p className="mt-3 text-[9px] leading-5 text-[#98A2B3]">
            Estimated value is calculated from
            the recorded net weight and
            applicable tea collection rate.
          </p>

        </div>

      </section>

      {/* ====================================================
          RECORD INFORMATION
      ==================================================== */}

      <section className="mt-4 rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <h2 className="text-[13px] font-bold text-[#18211D]">
          Record Information
        </h2>

        <div className="mt-4 grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3">

          <InfoItem
            icon={CalendarDays}
            label="Created At"
            value={formatDateTime(
              collection.created_at
            )}
          />

          <InfoItem
            icon={CalendarDays}
            label="Updated At"
            value={formatDateTime(
              collection.updated_at
            )}
          />

          <InfoItem
            icon={CheckCircle2}
            label="Status"
            value={status}
          />

        </div>
      </section>

    </div>
  );
};

export default CollectionDetails;