import { useCallback, useEffect, useMemo, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";

import {
  ArrowLeft,
  UserRound,
  CreditCard,
  Phone,
  MapPin,
  CheckCircle2,
  XCircle,
  Route,
  Building2,
  Users,
  RefreshCw,
  Scale,
  Wallet,
  TrendingUp,
  CalendarDays,
  AlertCircle,
  Eye,
} from "lucide-react";

import {
  Area,
  AreaChart,
  CartesianGrid,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";

const FARMER_API = "https://final-year-research-rust.vercel.app/api/admin/farmers";
const ROUTES_API = "https://final-year-research-rust.vercel.app/api/admin/collectors/routes";

const COLLECTION_SUMMARY_API = (farmerId) =>
  `${FARMER_API}/${farmerId}/collection-summary`;

/* =========================================================
   FORMATTERS
========================================================= */

const formatNumber = (value) => {
  const number = Number(value || 0);

  return new Intl.NumberFormat("en-US", {
    maximumFractionDigits: 2,
  }).format(number);
};

const formatCurrency = (value) => {
  const number = Number(value || 0);

  return `Rs. ${new Intl.NumberFormat("en-US", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  }).format(number)}`;
};

const formatDate = (value) => {
  if (!value) return "—";

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) {
    return String(value);
  }

  return new Intl.DateTimeFormat("en-GB", {
    day: "2-digit",
    month: "short",
    year: "numeric",
  }).format(date);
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
   COLLECTION STATUS BADGE
========================================================= */

const CollectionStatusBadge = ({ status }) => {
  const normalizedStatus = String(status || "").toLowerCase();

  const styles = {
    verified: "bg-[#EDF8F0] text-[#0B6B2D]",
    pending: "bg-[#FFF4E5] text-[#B76E00]",
    rejected: "bg-[#FDECEC] text-[#C83E3E]",
  };

  const labels = {
    verified: "Verified",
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
   SUMMARY CARD
========================================================= */

const SummaryCard = ({
  title,
  value,
  subtitle,
  icon: Icon,
  iconBg = "bg-[#EDF6F0]",
  iconColor = "text-[#0B6B2D]",
}) => {
  return (
    <div className="rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
      <div className="flex items-start justify-between gap-4">
        <div>
          <p className="text-[11px] font-medium text-[#667085]">
            {title}
          </p>

          <p className="mt-2 text-[24px] font-bold tracking-[-0.03em] text-[#18211D]">
            {value}
          </p>

          {subtitle && (
            <p className="mt-1 text-[9px] text-[#98A2B3]">
              {subtitle}
            </p>
          )}
        </div>

        <div
          className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ${iconBg} ${iconColor}`}
        >
          <Icon size={18} />
        </div>
      </div>
    </div>
  );
};

/* =========================================================
   INFO ITEM
========================================================= */

const InfoItem = ({
  icon: Icon,
  label,
  value,
}) => {
  return (
    <div className="flex items-start gap-3">
      <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[#F3F8F4] text-[#0B6B2D]">
        <Icon size={15} />
      </div>

      <div className="min-w-0">
        <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
          {label}
        </p>

        <p className="mt-1 break-words text-[11px] font-semibold text-[#18211D]">
          {value || "—"}
        </p>
      </div>
    </div>
  );
};

/* =========================================================
   SECTION HEADER
========================================================= */

const SectionHeader = ({
  icon: Icon,
  title,
  description,
  rightContent,
}) => {
  return (
    <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#EEF1EF] px-5 py-4">
      <div className="flex items-center gap-3">
        <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
          <Icon size={18} />
        </div>

        <div>
          <h2 className="text-[14px] font-bold text-[#18211D]">
            {title}
          </h2>

          {description && (
            <p className="mt-1 text-[9px] text-[#667085]">
              {description}
            </p>
          )}
        </div>
      </div>

      {rightContent}
    </div>
  );
};

/* =========================================================
   ASSIGNMENT CARD
========================================================= */

const AssignmentCard = ({
  icon: Icon,
  label,
  value,
}) => {
  return (
    <div className="rounded-xl border border-[#E7ECE9] bg-[#FAFCFB] p-4">
      <div className="flex items-start gap-3">
        <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[#EDF6F0] text-[#0B6B2D]">
          <Icon size={15} />
        </div>

        <div className="min-w-0">
          <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
            {label}
          </p>

          <p className="mt-1 break-words text-[10px] font-semibold text-[#18211D]">
            {value || "Not Assigned"}
          </p>
        </div>
      </div>
    </div>
  );
};

/* =========================================================
   EMPTY CHART
========================================================= */

const EmptyChart = ({
  message = "No monthly data available.",
}) => {
  return (
    <div className="flex h-[280px] flex-col items-center justify-center text-center">
      <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#F3F8F4] text-[#98A2B3]">
        <TrendingUp size={19} />
      </div>

      <p className="mt-3 text-[11px] font-semibold text-[#18211D]">
        No collection data yet
      </p>

      <p className="mt-1 max-w-xs text-[9px] leading-4 text-[#98A2B3]">
        {message}
      </p>
    </div>
  );
};

/* =========================================================
   CHART TOOLTIP - COLLECTION
========================================================= */

const CollectionTooltip = ({
  active,
  payload,
  label,
}) => {
  if (!active || !payload || !payload.length) {
    return null;
  }

  return (
    <div className="rounded-xl border border-[#E7ECE9] bg-white px-3 py-2 shadow-lg">
      <p className="text-[9px] font-semibold text-[#667085]">
        {label}
      </p>

      <p className="mt-1 text-[10px] font-bold text-[#0B6B2D]">
        {formatNumber(payload[0]?.value)} kg
      </p>
    </div>
  );
};

/* =========================================================
   CHART TOOLTIP - EARNINGS
========================================================= */

const EarningsTooltip = ({
  active,
  payload,
  label,
}) => {
  if (!active || !payload || !payload.length) {
    return null;
  }

  return (
    <div className="rounded-xl border border-[#E7ECE9] bg-white px-3 py-2 shadow-lg">
      <p className="text-[9px] font-semibold text-[#667085]">
        {label}
      </p>

      <p className="mt-1 text-[10px] font-bold text-[#2563EB]">
        {formatCurrency(payload[0]?.value)}
      </p>
    </div>
  );
};

/* =========================================================
   MAIN COMPONENT
========================================================= */

const FarmerRegistrationDetails = () => {
  const navigate = useNavigate();
  const { farmerId } = useParams();

  const [farmer, setFarmer] = useState(null);
  const [routes, setRoutes] = useState([]);

  const [selectedRouteId, setSelectedRouteId] =
    useState("");

  const [collectionSummary, setCollectionSummary] =
    useState(null);

  const [isLoading, setIsLoading] =
    useState(true);

  const [isRefreshing, setIsRefreshing] =
    useState(false);

  const [routesLoading, setRoutesLoading] =
    useState(true);

  const [summaryLoading, setSummaryLoading] =
    useState(false);

  const [actionLoading, setActionLoading] =
    useState(false);

  const [error, setError] = useState("");
  const [actionError, setActionError] =
    useState("");

  const [successMessage, setSuccessMessage] =
    useState("");

  /* =======================================================
     LOAD FARMER
  ======================================================= */

  const loadFarmer = useCallback(async () => {
    if (!farmerId) return;

    try {
      setError("");

      const response = await fetch(
        `${FARMER_API}/${farmerId}`
      );

      const data = await response.json();

      if (!response.ok || !data.success) {
        throw new Error(
          data.message ||
            "Failed to load farmer details."
        );
      }

      setFarmer(data.farmer);

      setSelectedRouteId(
        data.farmer?.route_id
          ? String(data.farmer.route_id)
          : ""
      );
    } catch (err) {
      console.error(
        "Load farmer error:",
        err
      );

      setError(
        err.message ||
          "Could not load farmer details."
      );

      throw err;
    }
  }, [farmerId]);

  /* =======================================================
     LOAD ROUTES
  ======================================================= */

  const loadRoutes = useCallback(async () => {
    try {
      setRoutesLoading(true);

      const response = await fetch(
        ROUTES_API
      );

      const data = await response.json();

      if (!response.ok || !data.success) {
        throw new Error(
          data.message ||
            "Failed to load collection routes."
        );
      }

      setRoutes(data.routes || []);
    } catch (err) {
      console.error(
        "Load routes error:",
        err
      );

      setActionError(
        err.message ||
          "Failed to load collection routes."
      );
    } finally {
      setRoutesLoading(false);
    }
  }, []);

  /* =======================================================
     LOAD COLLECTION SUMMARY
  ======================================================= */

  const loadCollectionSummary =
    useCallback(async () => {
      if (!farmerId) return;

      try {
        setSummaryLoading(true);

        const response = await fetch(
          COLLECTION_SUMMARY_API(farmerId)
        );

        const data = await response.json();

        if (!response.ok || !data.success) {
          throw new Error(
            data.message ||
              "Failed to load collection summary."
          );
        }

        setCollectionSummary({
          summary: data.summary || {},
          monthly: Array.isArray(data.monthly)
            ? data.monthly
            : [],
          recent: Array.isArray(data.recent)
            ? data.recent
            : [],
        });
      } catch (err) {
        console.error(
          "Collection summary error:",
          err
        );

        setCollectionSummary(null);
      } finally {
        setSummaryLoading(false);
      }
    }, [farmerId]);

  /* =======================================================
     INITIAL LOAD
  ======================================================= */

  useEffect(() => {
    let mounted = true;

    const loadPage = async () => {
      try {
        setIsLoading(true);
        setError("");

        await Promise.all([
          loadFarmer(),
          loadRoutes(),
        ]);
      } catch (err) {
        if (mounted) {
          setError(
            err.message ||
              "Could not load farmer details."
          );
        }
      } finally {
        if (mounted) {
          setIsLoading(false);
        }
      }
    };

    loadPage();

    return () => {
      mounted = false;
    };
  }, [
    loadFarmer,
    loadRoutes,
  ]);

  /* =======================================================
     LOAD COLLECTIONS WHEN ACTIVE / REJECTED
  ======================================================= */

  useEffect(() => {
    if (
      farmer &&
      String(farmer.status).toLowerCase() !==
        "pending"
    ) {
      loadCollectionSummary();
    } else {
      setCollectionSummary(null);
    }
  }, [
    farmer,
    loadCollectionSummary,
  ]);

  /* =======================================================
     SELECTED ROUTE
  ======================================================= */

  const selectedRoute = useMemo(() => {
    if (!selectedRouteId) {
      return null;
    }

    return routes.find(
      (route) =>
        String(route.id) ===
        String(selectedRouteId)
    );
  }, [
    routes,
    selectedRouteId,
  ]);

  /* =======================================================
     APPROVE
  ======================================================= */

  const handleApprove = async () => {
    if (!farmerId) return;

    if (!selectedRouteId) {
      setActionError(
        "Please select a collection route before approving the farmer."
      );
      return;
    }

    const confirmed = window.confirm(
      `Approve ${farmer?.full_name || "this farmer"} and assign the selected route?`
    );

    if (!confirmed) return;

    try {
      setActionLoading(true);
      setActionError("");
      setSuccessMessage("");

      const response = await fetch(
        `${FARMER_API}/${farmerId}/approve`,
        {
          method: "PATCH",
          headers: {
            "Content-Type":
              "application/json",
          },
          body: JSON.stringify({
            route_id:
              Number(selectedRouteId),
          }),
        }
      );

      const data = await response.json();

      if (!response.ok || !data.success) {
        throw new Error(
          data.message ||
            "Failed to approve farmer."
        );
      }

      setSuccessMessage(
        data.message ||
          "Farmer approved and route assigned successfully."
      );

      await loadFarmer();

      await loadCollectionSummary();

      window.setTimeout(() => {
        setSuccessMessage("");
      }, 4000);
    } catch (err) {
      console.error(
        "Approve farmer error:",
        err
      );

      setActionError(
        err.message ||
          "Failed to approve farmer."
      );
    } finally {
      setActionLoading(false);
    }
  };

  /* =======================================================
     REJECT
  ======================================================= */

  const handleReject = async () => {
    if (!farmerId) return;

    const confirmed = window.confirm(
      `Are you sure you want to reject ${
        farmer?.full_name || "this farmer"
      }?`
    );

    if (!confirmed) return;

    try {
      setActionLoading(true);
      setActionError("");
      setSuccessMessage("");

      const response = await fetch(
        `${FARMER_API}/${farmerId}/reject`,
        {
          method: "PATCH",
        }
      );

      const data = await response.json();

      if (!response.ok || !data.success) {
        throw new Error(
          data.message ||
            "Failed to reject farmer."
        );
      }

      setSuccessMessage(
        data.message ||
          "Farmer registration rejected successfully."
      );

      await loadFarmer();

      window.setTimeout(() => {
        setSuccessMessage("");
      }, 4000);
    } catch (err) {
      console.error(
        "Reject farmer error:",
        err
      );

      setActionError(
        err.message ||
          "Failed to reject farmer."
      );
    } finally {
      setActionLoading(false);
    }
  };

  /* =======================================================
     REFRESH
  ======================================================= */

  const handleRefresh = async () => {
    try {
      setIsRefreshing(true);
      setActionError("");

      await loadFarmer();
      await loadRoutes();

      const currentStatus =
        String(farmer?.status || "").toLowerCase();

      if (currentStatus !== "pending") {
        await loadCollectionSummary();
      }
    } catch (err) {
      setActionError(
        err.message ||
          "Failed to refresh farmer details."
      );
    } finally {
      setIsRefreshing(false);
    }
  };

  /* =======================================================
     LOADING
  ======================================================= */

  if (isLoading) {
    return (
      <div className="w-full">
        <div className="flex min-h-[420px] items-center justify-center">
          <div className="flex flex-col items-center gap-3">
            <div className="h-7 w-7 animate-spin rounded-full border-2 border-[#DDE7E0] border-t-[#0B6B2D]" />

            <p className="text-[10px] font-medium text-[#667085]">
              Loading farmer details...
            </p>
          </div>
        </div>
      </div>
    );
  }

  /* =======================================================
     ERROR / NOT FOUND
  ======================================================= */

  if (error || !farmer) {
    return (
      <div className="w-full">
        <button
          type="button"
          onClick={() =>
            navigate("/farmers")
          }
          className="flex h-10 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-4 text-[10px] font-semibold text-[#667085] transition hover:bg-[#F8FAF9] hover:text-[#0B6B2D]"
        >
          <ArrowLeft size={15} />
          Back to Farmers
        </button>

        <div className="mt-5 rounded-2xl border border-[#F7C5C1] bg-[#FFF4F3] p-6">
          <div className="flex items-start gap-3">
            <AlertCircle
              size={18}
              className="mt-0.5 shrink-0 text-[#B42318]"
            />

            <div>
              <p className="text-[11px] font-semibold text-[#B42318]">
                Unable to load farmer
              </p>

              <p className="mt-1 text-[10px] text-[#B42318]">
                {error ||
                  "Farmer not found."}
              </p>

              <button
                type="button"
                onClick={loadFarmer}
                className="mt-4 flex h-9 items-center gap-2 rounded-xl bg-[#0B6B2D] px-3 text-[10px] font-semibold text-white transition hover:bg-[#095A26]"
              >
                <RefreshCw size={14} />
                Try Again
              </button>
            </div>
          </div>
        </div>
      </div>
    );
  }

  /* =======================================================
     DATA
  ======================================================= */

  const normalizedStatus = String(
    farmer.status || ""
  ).toLowerCase();

  const isPending =
    normalizedStatus === "pending";

  const summary =
    collectionSummary?.summary || {};

  const monthly =
    collectionSummary?.monthly || [];

  const recent =
    collectionSummary?.recent || [];

  const hasCollectionData =
    monthly.length > 0 ||
    recent.length > 0 ||
    Number(summary.total_kg || 0) > 0 ||
    Number(summary.total_earnings || 0) > 0;

  return (
    <div className="w-full pb-8">

      {/* ==================================================
          HEADER
      ================================================== */}

      <section className="flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <button
            type="button"
            onClick={() =>
              navigate("/farmers")
            }
            className="flex h-10 w-10 items-center justify-center rounded-xl border border-[#E7ECE9] bg-white text-[#667085] transition hover:bg-[#F8FAF9] hover:text-[#0B6B2D]"
          >
            <ArrowLeft size={16} />
          </button>

          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-[#EDF6F0] text-[#0B6B2D]">
              <UserRound size={18} />
            </div>

            <div>
              <div className="flex flex-wrap items-center gap-2">
                <h1 className="text-[17px] font-bold tracking-[-0.02em] text-[#18211D]">
                  Farmer Details
                </h1>

                <StatusBadge
                  status={farmer.status}
                />
              </div>

              <p className="mt-1 text-[10px] text-[#667085]">
                {farmer.farmer_id || "—"}
              </p>
            </div>
          </div>
        </div>

        <button
          type="button"
          onClick={handleRefresh}
          disabled={
            isRefreshing ||
            actionLoading
          }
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
      </section>

      {/* ==================================================
          ALERTS
      ================================================== */}

      {successMessage && (
        <div className="mt-5 flex items-center gap-2 rounded-xl border border-[#B7DFC2] bg-[#F0F9F2] px-4 py-3">
          <CheckCircle2
            size={15}
            className="shrink-0 text-[#0B6B2D]"
          />

          <p className="text-[10px] font-semibold text-[#0B6B2D]">
            {successMessage}
          </p>
        </div>
      )}

      {actionError && (
        <div className="mt-5 flex items-center gap-2 rounded-xl border border-[#F7C5C1] bg-[#FFF4F3] px-4 py-3">
          <AlertCircle
            size={15}
            className="shrink-0 text-[#B42318]"
          />

          <p className="text-[10px] font-semibold text-[#B42318]">
            {actionError}
          </p>

          <button
            type="button"
            onClick={() =>
              setActionError("")
            }
            className="ml-auto text-[16px] leading-none text-[#B42318]"
          >
            ×
          </button>
        </div>
      )}

      {/* ==================================================
          FARMER INFORMATION + COLLECTOR
      ================================================== */}

      <section className="mt-5 grid grid-cols-1 gap-5 xl:grid-cols-3">

        {/* FARMER INFORMATION */}

        <div className="xl:col-span-2 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
          <SectionHeader
            icon={UserRound}
            title="Farmer Information"
            description="Registration and contact details."
            rightContent={
              <StatusBadge
                status={farmer.status}
              />
            }
          />

          <div className="grid grid-cols-1 gap-x-10 gap-y-5 p-5 sm:grid-cols-2">
            <InfoItem
              icon={UserRound}
              label="Full Name"
              value={
                farmer.full_name
              }
            />

            <InfoItem
              icon={CreditCard}
              label="NIC Number"
              value={
                farmer.nic_number
              }
            />

            <InfoItem
              icon={Phone}
              label="Phone Number"
              value={
                farmer.phone_number
              }
            />

            <InfoItem
              icon={MapPin}
              label="District"
              value={
                farmer.district
              }
            />

            <InfoItem
              icon={Route}
              label="Route"
              value={
                farmer.route_name
              }
            />

            <InfoItem
              icon={Building2}
              label="Collection Center"
              value={
                farmer.collection_center
              }
            />
          </div>
        </div>

        {/* COLLECTOR */}

        <div className="overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
          <SectionHeader
            icon={Users}
            title="Assigned Collector"
            description="Current route collector."
          />

          <div className="p-5">
            {farmer.collector_name ? (
              <>
                <div className="flex items-center gap-3">
                  <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-[#EDF6F0] text-[12px] font-bold text-[#0B6B2D]">
                    {farmer.collector_name
                      .charAt(0)
                      .toUpperCase()}
                  </div>

                  <div className="min-w-0">
                    <p className="truncate text-[11px] font-semibold text-[#18211D]">
                      {
                        farmer.collector_name
                      }
                    </p>

                    <p className="mt-1 text-[9px] text-[#98A2B3]">
                      Collector ID:{" "}
                      {farmer.collector_id ||
                        farmer.collectorId ||
                        "—"}
                    </p>
                  </div>
                </div>

                {farmer.collector_phone && (
                  <div className="mt-5 flex items-center gap-2 rounded-xl border border-[#E7ECE9] bg-[#FAFCFB] px-3 py-3">
                    <Phone
                      size={14}
                      className="text-[#0B6B2D]"
                    />

                    <span className="text-[10px] font-medium text-[#475467]">
                      {
                        farmer.collector_phone
                      }
                    </span>
                  </div>
                )}
              </>
            ) : (
              <div className="flex min-h-[130px] flex-col items-center justify-center rounded-xl border border-[#EEF1EF] bg-[#FAFCFB] px-4 text-center">
                <Users
                  size={25}
                  className="text-[#98A2B3]"
                />

                <p className="mt-2 text-[10px] font-semibold text-[#475467]">
                  No collector assigned
                </p>

                <p className="mt-1 max-w-[230px] text-[9px] leading-4 text-[#98A2B3]">
                  A collector will appear here after route assignment.
                </p>
              </div>
            )}
          </div>
        </div>
      </section>

      {/* ==================================================
          PENDING ROUTE ASSIGNMENT
      ================================================== */}

      {isPending && (
        <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

          <SectionHeader
            icon={Route}
            title="Collection Route Assignment"
            description="Select a route before approving this farmer."
          />

          <div className="p-5">

            <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">

              <div>
                <label className="mb-2 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]">
                  Collection Route
                  <span className="ml-1 text-[#D92D20]">
                    *
                  </span>
                </label>

                <select
                  value={
                    selectedRouteId
                  }
                  onChange={(event) => {
                    setSelectedRouteId(
                      event.target.value
                    );
                    setActionError("");
                  }}
                  disabled={
                    routesLoading ||
                    actionLoading
                  }
                  className="h-10 w-full rounded-xl border border-[#E7ECE9] bg-white px-3 text-[10px] font-medium text-[#475467] outline-none transition focus:border-[#0B6B2D]"
                >
                  <option value="">
                    {routesLoading
                      ? "Loading routes..."
                      : "Select a collection route"}
                  </option>

                  {routes.map(
                    (route) => (
                      <option
                        key={route.id}
                        value={route.id}
                      >
                        {route.route_name}
                        {route.collection_center
                          ? ` — ${route.collection_center}`
                          : ""}
                      </option>
                    )
                  )}
                </select>
              </div>

              {selectedRoute ? (
                <div className="rounded-xl border border-[#DDE8E0] bg-[#F8FBF9] p-4">
                  <div className="flex items-start gap-3">
                    <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[#EAF5ED] text-[#0B6B2D]">
                      <Route
                        size={15}
                      />
                    </div>

                    <div>
                      <p className="text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                        Selected Route
                      </p>

                      <p className="mt-1 text-[11px] font-semibold text-[#18211D]">
                        {
                          selectedRoute.route_name
                        }
                      </p>

                      <p className="mt-1 text-[9px] text-[#667085]">
                        Collection Center:{" "}
                        {selectedRoute.collection_center ||
                          "—"}
                      </p>

                      {selectedRoute.collector_name && (
                        <p className="mt-1 text-[9px] text-[#667085]">
                          Collector:{" "}
                          {
                            selectedRoute.collector_name
                          }
                        </p>
                      )}
                    </div>
                  </div>
                </div>
              ) : (
                <div className="flex items-center rounded-xl border border-dashed border-[#DDE7E0] bg-[#FAFCFB] px-4 py-3">
                  <p className="text-[9px] leading-4 text-[#98A2B3]">
                    Select a route to view the collection center and assigned collector.
                  </p>
                </div>
              )}
            </div>

            <p className="mt-4 text-[9px] leading-4 text-[#667085]">
              The farmer will automatically belong to the active collector assigned to the selected route.
            </p>

            <div className="mt-5 flex flex-wrap justify-end gap-2">

              <button
                type="button"
                onClick={handleReject}
                disabled={
                  actionLoading
                }
                className="flex h-9 items-center justify-center gap-2 rounded-xl border border-[#F2B8B5] bg-white px-4 text-[10px] font-semibold text-[#D92D20] transition hover:bg-[#FFF4F3] disabled:cursor-not-allowed disabled:opacity-50"
              >
                {actionLoading ? (
                  <div className="h-3.5 w-3.5 animate-spin rounded-full border-2 border-[#F2B8B5] border-t-[#D92D20]" />
                ) : (
                  <XCircle
                    size={14}
                  />
                )}

                Reject
              </button>

              <button
                type="button"
                onClick={handleApprove}
                disabled={
                  actionLoading ||
                  !selectedRouteId
                }
                className="flex h-9 items-center justify-center gap-2 rounded-xl bg-[#0B6B2D] px-4 text-[10px] font-semibold text-white transition hover:bg-[#095A26] disabled:cursor-not-allowed disabled:opacity-50"
              >
                {actionLoading ? (
                  <div className="h-3.5 w-3.5 animate-spin rounded-full border-2 border-white/40 border-t-white" />
                ) : (
                  <CheckCircle2
                    size={14}
                  />
                )}

                Approve Farmer
              </button>
            </div>
          </div>
        </section>
      )}

      {/* ==================================================
          COLLECTION & EARNINGS
      ================================================== */}

      {!isPending && (
        <section className="mt-5">

          <div className="mb-4 flex flex-wrap items-end justify-between gap-3">
            <div>
              <h2 className="text-[14px] font-bold text-[#18211D]">
                Collection & Earnings
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Collection performance and estimated farmer earnings.
              </p>
            </div>

            {summaryLoading && (
              <div className="flex items-center gap-2 text-[9px] font-medium text-[#667085]">
                <RefreshCw
                  size={12}
                  className="animate-spin"
                />

                Updating...
              </div>
            )}
          </div>

          {/* ==================================================
              SUMMARY CARDS
          ================================================== */}

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">

            <SummaryCard
              title="Total Collected"
              value={`${formatNumber(
                summary.total_kg
              )} kg`}
              subtitle="All valid collections"
              icon={Scale}
            />

            <SummaryCard
              title="This Month"
              value={`${formatNumber(
                summary.this_month_kg
              )} kg`}
              subtitle="Current month collection"
              icon={CalendarDays}
            />

            <SummaryCard
              title="Total Earnings"
              value={formatCurrency(
                summary.total_earnings
              )}
              subtitle="Estimated earnings"
              icon={Wallet}
            />

            <SummaryCard
              title="This Month Earnings"
              value={formatCurrency(
                summary.this_month_earnings
              )}
              subtitle="Current month earnings"
              icon={TrendingUp}
            />
          </div>

          {/* ==================================================
              NO DATA
          ================================================== */}

          {!summaryLoading &&
            !hasCollectionData && (
              <div className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
                <div className="flex min-h-[220px] flex-col items-center justify-center px-5 text-center">
                  <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#F3F8F4] text-[#98A2B3]">
                    <Scale size={20} />
                  </div>

                  <p className="mt-3 text-[11px] font-semibold text-[#18211D]">
                    No collection data available
                  </p>

                  <p className="mt-1 max-w-md text-[9px] leading-4 text-[#667085]">
                    Collection and earnings will appear here after this farmer has tea collection records.
                  </p>
                </div>
              </div>
            )}

          {/* ==================================================
              CHARTS
          ================================================== */}

          {hasCollectionData && (
            <div className="mt-5 grid grid-cols-1 gap-5 xl:grid-cols-2">

              {/* MONTHLY COLLECTION */}

              <div className="overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
                <div className="border-b border-[#EEF1EF] px-5 py-4">
                  <h3 className="text-[12px] font-bold text-[#18211D]">
                    Monthly Collections
                  </h3>

                  <p className="mt-1 text-[9px] text-[#667085]">
                    Net tea collection by month.
                  </p>
                </div>

                <div className="p-4">
                  {monthly.length === 0 ? (
                    <EmptyChart
                      message="Monthly collection records will appear here."
                    />
                  ) : (
                    <ResponsiveContainer
                      width="100%"
                      height={280}
                    >
                      <AreaChart
                        data={monthly}
                        margin={{
                          top: 10,
                          right: 10,
                          left: -18,
                          bottom: 0,
                        }}
                      >
                        <CartesianGrid
                          strokeDasharray="3 3"
                          vertical={false}
                          stroke="#EEF1EF"
                        />

                        <XAxis
                          dataKey="month"
                          tick={{
                            fontSize: 9,
                            fill: "#667085",
                          }}
                          axisLine={false}
                          tickLine={false}
                        />

                        <YAxis
                          tick={{
                            fontSize: 9,
                            fill: "#667085",
                          }}
                          axisLine={false}
                          tickLine={false}
                        />

                        <Tooltip
                          content={
                            <CollectionTooltip />
                          }
                        />

                        <Area
                          type="monotone"
                          dataKey="kg"
                          stroke="#0B6B2D"
                          fill="#DDF1E3"
                          strokeWidth={2}
                        />
                      </AreaChart>
                    </ResponsiveContainer>
                  )}
                </div>
              </div>

              {/* MONTHLY EARNINGS */}

              <div className="overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
                <div className="border-b border-[#EEF1EF] px-5 py-4">
                  <h3 className="text-[12px] font-bold text-[#18211D]">
                    Monthly Earnings
                  </h3>

                  <p className="mt-1 text-[9px] text-[#667085]">
                    Estimated farmer earnings by month.
                  </p>
                </div>

                <div className="p-4">
                  {monthly.length === 0 ? (
                    <EmptyChart
                      message="Monthly earnings records will appear here."
                    />
                  ) : (
                    <ResponsiveContainer
                      width="100%"
                      height={280}
                    >
                      <AreaChart
                        data={monthly}
                        margin={{
                          top: 10,
                          right: 10,
                          left: -8,
                          bottom: 0,
                        }}
                      >
                        <CartesianGrid
                          strokeDasharray="3 3"
                          vertical={false}
                          stroke="#EEF1EF"
                        />

                        <XAxis
                          dataKey="month"
                          tick={{
                            fontSize: 9,
                            fill: "#667085",
                          }}
                          axisLine={false}
                          tickLine={false}
                        />

                        <YAxis
                          tick={{
                            fontSize: 9,
                            fill: "#667085",
                          }}
                          axisLine={false}
                          tickLine={false}
                        />

                        <Tooltip
                          content={
                            <EarningsTooltip />
                          }
                        />

                        <Area
                          type="monotone"
                          dataKey="earnings"
                          stroke="#2563EB"
                          fill="#DBEAFE"
                          strokeWidth={2}
                        />
                      </AreaChart>
                    </ResponsiveContainer>
                  )}
                </div>
              </div>
            </div>
          )}

          {/* ==================================================
              RECENT COLLECTIONS
          ================================================== */}

          {hasCollectionData && (
            <div className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

              <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#EEF1EF] px-5 py-4">
                <div>
                  <h3 className="text-[12px] font-bold text-[#18211D]">
                    Recent Collections
                  </h3>

                  <p className="mt-1 text-[9px] text-[#667085]">
                    Latest valid collection records for this farmer.
                  </p>
                </div>

                <span className="text-[9px] font-medium text-[#98A2B3]">
                  {recent.length} record
                  {recent.length === 1
                    ? ""
                    : "s"}
                </span>
              </div>

              {recent.length === 0 ? (
                <div className="flex min-h-[180px] items-center justify-center px-5 text-center">
                  <div>
                    <Scale
                      size={28}
                      className="mx-auto text-[#98A2B3]"
                    />

                    <p className="mt-3 text-[10px] font-semibold text-[#475467]">
                      No recent collection records
                    </p>

                    <p className="mt-1 text-[9px] text-[#98A2B3]">
                      Collection records will appear here.
                    </p>
                  </div>
                </div>
              ) : (
                <div className="overflow-x-auto">
                  <table className="w-full min-w-[900px] border-collapse">
                    <thead>
                      <tr className="bg-[#FAFBFA]">
                        <th className="border-b border-[#EEF1EF] px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                          Date
                        </th>

                        <th className="border-b border-[#EEF1EF] px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                          Collection ID
                        </th>

                        <th className="border-b border-[#EEF1EF] px-5 py-3 text-right text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                          Weight
                        </th>

                        <th className="border-b border-[#EEF1EF] px-5 py-3 text-right text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                          Rate / Kg
                        </th>

                        <th className="border-b border-[#EEF1EF] px-5 py-3 text-right text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                          Deductions
                        </th>

                        <th className="border-b border-[#EEF1EF] px-5 py-3 text-right text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                          Amount
                        </th>

                        <th className="border-b border-[#EEF1EF] px-5 py-3 text-center text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                          Status
                        </th>
                      </tr>
                    </thead>

                    <tbody>
                      {recent.map(
                        (item, index) => (
                          <tr
                            key={
                              item.id ||
                              item.collection_id ||
                              `${item.date}-${index}`
                            }
                            className="transition hover:bg-[#FBFCFB]"
                          >
                            <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] font-medium text-[#475467]">
                              {formatDate(
                                item.date
                              )}
                            </td>

                            <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-[10px] font-semibold text-[#18211D]">
                              {item.collection_id ||
                                `#${item.id}`}
                            </td>

                            <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-right text-[10px] font-bold text-[#18211D]">
                              {formatNumber(
                                item.kg
                              )}{" "}
                              kg
                            </td>

                            <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-right text-[10px] text-[#667085]">
                              {formatCurrency(
                                item.rate
                              )}
                            </td>

                            <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-right text-[10px] text-[#667085]">
                              {formatCurrency(
                                item.deductions
                              )}
                            </td>

                            <td className="whitespace-nowrap border-b border-[#F0F2F1] px-5 py-3.5 text-right text-[10px] font-bold text-[#0B6B2D]">
                              {formatCurrency(
                                item.amount
                              )}
                            </td>

                            <td className="border-b border-[#F0F2F1] px-5 py-3.5 text-center">
                              <CollectionStatusBadge
                                status={
                                  item.status
                                }
                              />
                            </td>
                          </tr>
                        )
                      )}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          )}
        </section>
      )}

      {/* ==================================================
          REGISTRATION STATUS
      ================================================== */}

      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
              Registration Status
            </p>

            <p className="mt-1 text-[11px] font-semibold text-[#18211D]">
              Farmer account status
            </p>
          </div>

          <StatusBadge
            status={farmer.status}
          />
        </div>

        <div className="mt-4 rounded-xl bg-[#FAFCFB] px-4 py-3">
          {normalizedStatus ===
            "pending" && (
            <p className="text-[9px] leading-4 text-[#667085]">
              Select the farmer's collection route and approve the registration to activate the farmer account.
            </p>
          )}

          {normalizedStatus ===
            "active" && (
            <p className="text-[9px] leading-4 text-[#667085]">
              This farmer is approved and currently assigned to a collection route.
            </p>
          )}

          {normalizedStatus ===
            "rejected" && (
            <p className="text-[9px] leading-4 text-[#667085]">
              This farmer registration has been rejected.
            </p>
          )}

          {![
            "pending",
            "active",
            "rejected",
          ].includes(
            normalizedStatus
          ) && (
            <p className="text-[9px] leading-4 text-[#667085]">
              Current registration status:{" "}
              {farmer.status || "Unknown"}.
            </p>
          )}
        </div>
      </section>
    </div>
  );
};

export default FarmerRegistrationDetails;