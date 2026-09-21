import {
  ArrowLeft,
  RefreshCw,
} from "lucide-react";

import {
  useEffect,
  useState,
} from "react";

import {
  useLocation,
  useNavigate,
  useParams,
} from "react-router-dom";

// ==========================================================
// API
// ==========================================================

const API_BASE_URL =
  "https://final-year-research-rust.vercel.app";

// ==========================================================
// HELPERS
// ==========================================================

const formatDate = (date) => {
  if (!date) {
    return "-";
  }

  const parsedDate = new Date(date);

  if (Number.isNaN(parsedDate.getTime())) {
    return "-";
  }

  return parsedDate.toLocaleDateString(
    "en-GB",
    {
      day: "2-digit",
      month: "short",
      year: "numeric",
    }
  );
};

const formatMoney = (value) => {
  return `LKR ${Number(
    value || 0
  ).toLocaleString("en-LK", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  })}`;
};

const formatKg = (value) => {
  return `${Number(value || 0).toFixed(
    2
  )} kg`;
};

// ==========================================================
// VERIFICATION DETAILS
// ==========================================================

function VerificationDetails() {
  const { id } = useParams();

  const location = useLocation();

  const navigate = useNavigate();

  // --------------------------------------------------------
  // If the user came from the Verifications list,
  // the collection is passed through router state.
  // --------------------------------------------------------

  const stateCollection =
    location.state?.collection || null;

  const [
    collection,
    setCollection,
  ] = useState(stateCollection);

  const [
    loading,
    setLoading,
  ] = useState(!stateCollection);

  const [
    actionLoading,
    setActionLoading,
  ] = useState(false);

  const [
    message,
    setMessage,
  ] = useState({
    type: "",
    text: "",
  });

  // ========================================================
  // GET TOKEN
  // ========================================================

  const getToken = () => {
    return (
      localStorage.getItem("admin_token") ||
      localStorage.getItem("adminToken") ||
      localStorage.getItem("auth_token") ||
      localStorage.getItem("token") ||
      sessionStorage.getItem("admin_token") ||
      sessionStorage.getItem("adminToken") ||
      sessionStorage.getItem("auth_token") ||
      sessionStorage.getItem("token")
    );
  };

  // ========================================================
  // COMMON HEADERS
  // ========================================================

  const getHeaders = () => {
    const token = getToken();

    return {
      "Content-Type":
        "application/json",

      ...(token
        ? {
            Authorization:
              `Bearer ${token}`,
          }
        : {}),
    };
  };

  // ========================================================
  // LOAD COLLECTION
  // Used when the page is refreshed or opened directly
  // (no router state). Uses the existing pending endpoint
  // and finds the matching collection.
  // ========================================================

  const loadCollection = async () => {
    setLoading(true);

    try {
      setMessage({
        type: "",
        text: "",
      });

      const response = await fetch(
        `${API_BASE_URL}/api/collections/admin/pending`,
        {
          method: "GET",
          headers: getHeaders(),
        }
      );

      const data =
        await response.json();

      if (
        !response.ok ||
        !data.success
      ) {
        throw new Error(
          data.message ||
            "Failed to load collection"
        );
      }

      const list = Array.isArray(
        data.collections
      )
        ? data.collections
        : [];

      const found = list.find(
        (item) =>
          String(item.id) ===
            String(id) ||
          String(item.collection_id) ===
            String(id)
      );

      if (!found) {
        setCollection(null);

        setMessage({
          type: "error",
          text:
            "This collection is not pending. It may already have been reviewed.",
        });

        return;
      }

      setCollection(found);
    } catch (error) {
      console.error(
        "Verification details load error:",
        error
      );

      setMessage({
        type: "error",
        text:
          error.message ||
          "Unable to load collection",
      });
    } finally {
      setLoading(false);
    }
  };

  // ========================================================
  // INITIAL LOAD
  // ========================================================

  useEffect(() => {
    if (!stateCollection) {
      loadCollection();
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [id]);

  // ========================================================
  // GO BACK TO LIST
  // ========================================================

  const goBack = (flashMessage) => {
    navigate("/verifications", {
      state: flashMessage
        ? { message: flashMessage }
        : undefined,
    });
  };

  // ========================================================
  // APPROVE COLLECTION
  // ========================================================

  const handleApprove = async () => {
    if (!collection?.id) {
      setMessage({
        type: "error",
        text: "Collection ID is missing.",
      });

      return;
    }

    const confirmed = window.confirm(
      "Are you sure you want to approve this collection?"
    );

    if (!confirmed) {
      return;
    }

    setActionLoading(true);

    try {
      const response = await fetch(
        `${API_BASE_URL}/api/collections/admin/${collection.id}/approve`,
        {
          method: "PATCH",
          headers: getHeaders(),
        }
      );

      const data =
        await response.json();

      console.log(
        "APPROVE RESPONSE:",
        response.status,
        data
      );

      if (
        !response.ok ||
        !data.success
      ) {
        throw new Error(
          data.message ||
            "Failed to approve collection"
        );
      }

      goBack({
        type: "success",
        text:
          "Collection approved successfully.",
      });
    } catch (error) {
      console.error(
        "Approve error:",
        error
      );

      setMessage({
        type: "error",
        text:
          error.message ||
          "Unable to approve collection.",
      });

      setActionLoading(false);
    }
  };

  // ========================================================
  // REJECT COLLECTION
  // ========================================================

  const handleReject = async () => {
    if (!collection?.id) {
      setMessage({
        type: "error",
        text: "Collection ID is missing.",
      });

      return;
    }

    const confirmed = window.confirm(
      "Are you sure you want to reject this collection?"
    );

    if (!confirmed) {
      return;
    }

    setActionLoading(true);

    try {
      const response = await fetch(
        `${API_BASE_URL}/api/collections/admin/${collection.id}/reject`,
        {
          method: "PATCH",
          headers: getHeaders(),
        }
      );

      const data =
        await response.json();

      console.log(
        "REJECT RESPONSE:",
        response.status,
        data
      );

      if (
        !response.ok ||
        !data.success
      ) {
        throw new Error(
          data.message ||
            "Failed to reject collection"
        );
      }

      goBack({
        type: "success",
        text:
          "Collection rejected successfully.",
      });
    } catch (error) {
      console.error(
        "Reject error:",
        error
      );

      setMessage({
        type: "error",
        text:
          error.message ||
          "Unable to reject collection.",
      });

      setActionLoading(false);
    }
  };

  // ========================================================
  // PAGE
  // ========================================================

  return (
    <div className="w-full">

      {/* ==================================================
          TOP BAR
          Back button + Approve / Reject actions
      ================================================== */}

      <div className="mb-5 flex flex-wrap items-center justify-between gap-3">

        <button
          type="button"
          onClick={() => goBack()}
          className="inline-flex h-10 items-center justify-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-4 text-[10px] font-semibold text-[#475467] transition hover:bg-[#F5F7F6]"
        >
          <ArrowLeft size={14} />
          Back to Verifications
        </button>

        {!loading && collection && (
          <div className="flex items-center gap-3">

            <button
              type="button"
              disabled={actionLoading}
              onClick={handleReject}
              className="rounded-xl bg-[#FFF1F0] px-5 py-2.5 text-[11px] font-bold text-[#D92D20] transition hover:bg-[#FDE5E3] disabled:cursor-not-allowed disabled:opacity-50"
            >
              Reject
            </button>

            <button
              type="button"
              disabled={actionLoading}
              onClick={handleApprove}
              className="rounded-xl bg-[#0B6B2D] px-5 py-2.5 text-[11px] font-bold text-white transition hover:bg-[#095A26] disabled:cursor-not-allowed disabled:opacity-50"
            >
              {actionLoading
                ? "Processing..."
                : "Approve Collection"}
            </button>

          </div>
        )}

      </div>

      {/* ==================================================
          MESSAGE
      ================================================== */}

      {message.text && (
        <div
          className={`mb-5 flex items-center justify-between rounded-xl px-4 py-3 text-[11px] ${
            message.type === "error"
              ? "border border-[#F5C2C0] bg-[#FFF5F4] text-[#D92D20]"
              : "border border-[#CFE7D5] bg-[#EDF8F0] text-[#0B6B2D]"
          }`}
        >

          <span>
            {message.text}
          </span>

          <button
            type="button"
            onClick={() =>
              setMessage({
                type: "",
                text: "",
              })
            }
            className="ml-4 text-[16px]"
          >
            ×
          </button>

        </div>
      )}

      {/* ==================================================
          LOADING
      ================================================== */}

      {loading && (
        <div className="flex flex-col items-center justify-center gap-3 rounded-2xl border border-[#E7ECE9] bg-white px-5 py-16 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

          <RefreshCw
            size={20}
            className="animate-spin text-[#98A2B3]"
          />

          <p className="text-[11px] text-[#667085]">
            Loading collection...
          </p>

        </div>
      )}

      {/* ==================================================
          DETAILS CARD
      ================================================== */}

      {!loading && collection && (
        <div className="overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

          {/* HEADER */}

          <div className="flex items-start justify-between border-b border-[#EEF1EF] px-6 py-5">

            <div>

              <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
                Collection Details
              </p>

              <h2 className="mt-1 text-[17px] font-bold text-[#18211D]">
                {collection.collection_id ||
                  "---"}
              </h2>

            </div>

            <span className="inline-flex items-center rounded-full bg-[#FFF7E8] px-3 py-1.5 text-[10px] font-semibold text-[#B76E00]">
              Pending
            </span>

          </div>

          {/* ================================================
              COLLECTION INFORMATION
          ================================================ */}

          <div className="border-b border-[#EEF1EF] px-6 py-5">

            <h3 className="mb-4 text-[13px] font-bold text-[#18211D]">
              Collection Information
            </h3>

            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3">

              <Detail
                label="Collection ID"
                value={
                  collection.collection_id
                }
              />

              <Detail
                label="Date"
                value={formatDate(
                  collection.collection_date
                )}
              />

              <Detail
                label="Route"
                value={
                  collection.route_name ||
                  collection.route_id
                }
              />

              <Detail
                label="Gross Weight"
                value={formatKg(
                  collection.gross_weight
                )}
              />

              <Detail
                label="Bag Count"
                value={
                  collection.bag_count
                }
              />

              <Detail
                label="Bag Deduction"
                value={formatKg(
                  collection.bag_deduction
                )}
              />

              <Detail
                label="Other Deduction"
                value={formatKg(
                  collection.other_deduction
                )}
              />

              <Detail
                label="Total Deduction"
                value={formatKg(
                  collection.total_deduction
                )}
              />

              <Detail
                label="Net Weight"
                value={formatKg(
                  collection.net_weight
                )}
                highlight
              />

              <Detail
                label="Rate"
                value={formatMoney(
                  collection.rate
                )}
              />

              <Detail
                label="Estimated Value"
                value={formatMoney(
                  collection.estimated_value
                )}
                highlight
              />

            </div>

          </div>

          {/* ================================================
              FARMER INFORMATION
          ================================================ */}

          <div className="border-b border-[#EEF1EF] px-6 py-5">

            <h3 className="mb-4 text-[13px] font-bold text-[#18211D]">
              Farmer Information
            </h3>

            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-4">

              <Detail
                label="Farmer ID"
                value={collection.farmer_id}
              />

              <Detail
                label="Name"
                value={
                  collection.farmer_name
                }
              />

              <Detail
                label="NIC"
                value={
                  collection.farmer_nic ||
                  "-"
                }
              />

              <Detail
                label="Phone"
                value={
                  collection.farmer_phone ||
                  "-"
                }
              />

            </div>

          </div>

          {/* ================================================
              COLLECTOR INFORMATION
          ================================================ */}

          <div className="px-6 py-5">

            <h3 className="mb-4 text-[13px] font-bold text-[#18211D]">
              Collector Information
            </h3>

            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3">

              <Detail
                label="Collector ID"
                value={
                  collection.collector_id
                }
              />

              <Detail
                label="Name"
                value={
                  collection.collector_name
                }
              />

              <Detail
                label="Phone"
                value={
                  collection.collector_phone ||
                  "-"
                }
              />

            </div>

          </div>

        </div>
      )}

    </div>
  );
}

// ==========================================================
// DETAIL COMPONENT
// ==========================================================

function Detail({
  label,
  value,
  highlight = false,
}) {
  return (
    <div className="rounded-xl bg-[#F8FAF8] p-3">

      <span className="block text-[9px] text-[#7B8794]">
        {label}
      </span>

      <span
        className={`mt-1 block text-[11px] font-bold ${
          highlight
            ? "text-[#0B6B2D]"
            : "text-[#18211D]"
        }`}
      >
        {value || "-"}
      </span>

    </div>
  );
}

export default VerificationDetails;