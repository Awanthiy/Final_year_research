import {
  Eye,
  RefreshCw,
} from "lucide-react";

import {
  useEffect,
  useState,
} from "react";

import {
  useLocation,
  useNavigate,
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

// ==========================================================
// VERIFICATIONS
// ==========================================================

function Verifications() {
  const navigate = useNavigate();

  const location = useLocation();

  const [
    collections,
    setCollections,
  ] = useState([]);

  const [
    loading,
    setLoading,
  ] = useState(true);

  // --------------------------------------------------------
  // Message can arrive from the details page
  // (after approve / reject)
  // --------------------------------------------------------

  const [
    message,
    setMessage,
  ] = useState(
    location.state?.message || {
      type: "",
      text: "",
    }
  );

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
  // LOAD PENDING COLLECTIONS
  // ========================================================

  const loadPendingCollections =
    async () => {
      setLoading(true);

      try {
        const response =
          await fetch(
            `${API_BASE_URL}/api/collections/admin/pending`,
            {
              method: "GET",
              headers:
                getHeaders(),
            }
          );

        const data =
          await response.json();

        console.log(
          "PENDING RESPONSE:",
          response.status,
          data
        );

        if (
          !response.ok ||
          !data.success
        ) {
          throw new Error(
            data.message ||
              "Failed to load pending collections"
          );
        }

        setCollections(
          Array.isArray(
            data.collections
          )
            ? data.collections
            : []
        );
      } catch (error) {
        console.error(
          "Verification load error:",
          error
        );

        setMessage({
          type: "error",
          text:
            error.message ||
            "Unable to load pending collections",
        });
      } finally {
        setLoading(false);
      }
    };

  // ========================================================
  // INITIAL LOAD
  // ========================================================

  useEffect(() => {
    loadPendingCollections();

    // Clear router state so the message
    // does not reappear after a browser refresh
    if (location.state?.message) {
      navigate(location.pathname, {
        replace: true,
        state: null,
      });
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // ========================================================
  // REFRESH
  // ========================================================

  const handleRefresh = () => {
    setMessage({
      type: "",
      text: "",
    });

    loadPendingCollections();
  };

  // ========================================================
  // OPEN DETAILS PAGE
  // ========================================================

  const openDetails = (collection) => {
    navigate(
      `/verifications/${collection.id}`,
      {
        state: { collection },
      }
    );
  };

  // ========================================================
  // PAGE
  // ========================================================

  return (
    <div className="w-full">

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
          SUMMARY
      ================================================== */}

      <div className="mb-5 grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">

        <div className="rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

          <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
            Pending Collections
          </p>

          <p className="mt-1 text-[20px] font-bold text-[#18211D]">
            {collections.length}
          </p>

        </div>

      </div>

      {/* ==================================================
          TABLE CARD
      ================================================== */}

      <div className="overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        {/* TABLE HEADER */}

        <div className="flex flex-col gap-3 border-b border-[#EEF1EF] px-5 py-4 sm:flex-row sm:items-center sm:justify-between">

          <div>

            <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
              Verification Queue
            </p>

            <h2 className="mt-1 text-[15px] font-bold text-[#18211D]">
              Pending Collections
            </h2>

            <p className="mt-1 text-[10px] text-[#667085]">
              These collection records require
              administrator verification.
            </p>

          </div>

          {/* REFRESH */}

          <button
            type="button"
            onClick={handleRefresh}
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

        {/* ==================================================
            TABLE
        ================================================== */}

        <div className="overflow-x-auto">

          <table className="w-full min-w-[950px]">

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

              {/* ==================================================
                  LOADING
              ================================================== */}

              {loading && (
                <tr>

                  <td
                    colSpan="8"
                    className="px-5 py-12 text-center"
                  >

                    <div className="flex flex-col items-center justify-center gap-3">

                      <RefreshCw
                        size={20}
                        className="animate-spin text-[#98A2B3]"
                      />

                      <p className="text-[11px] text-[#667085]">
                        Loading collections...
                      </p>

                    </div>

                  </td>

                </tr>
              )}

              {/* ==================================================
                  EMPTY
              ================================================== */}

              {!loading &&
                collections.length ===
                  0 && (
                  <tr>

                    <td
                      colSpan="8"
                      className="px-5 py-12 text-center"
                    >

                      <p className="text-[12px] font-semibold text-[#475467]">
                        No pending collections
                      </p>

                      <p className="mt-1 text-[10px] text-[#98A2B3]">
                        All submitted collections
                        have been reviewed.
                      </p>

                    </td>

                  </tr>
                )}

              {/* ==================================================
                  COLLECTION DATA
              ================================================== */}

              {!loading &&
                collections.map(
                  (collection) => (
                    <tr
                      key={
                        collection.id ||
                        collection.collection_id
                      }
                      className="border-b border-[#EEF1EF] last:border-b-0 transition hover:bg-[#FAFBFA]"
                    >

                      {/* COLLECTION */}

                      <td className="px-5 py-4">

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

                        <span className="text-[10px] font-semibold text-[#18211D]">
                          {Number(
                            collection.net_weight ||
                              0
                          ).toFixed(2)}{" "}
                          kg
                        </span>

                      </td>

                      {/* VALUE */}

                      <td className="px-5 py-4">

                        <p className="text-[10px] font-semibold text-[#18211D]">
                          {formatMoney(
                            collection.estimated_value
                          )}
                        </p>

                      </td>

                      {/* STATUS */}

                      <td className="px-5 py-4">

                        <span className="inline-flex items-center rounded-full bg-[#FFF7E8] px-3 py-1.5 text-[10px] font-semibold text-[#B76E00]">
                          Pending
                        </span>

                      </td>

                      {/* ACTION */}

                      <td className="px-5 py-4 text-right">

                        <button
                          type="button"
                          onClick={() =>
                            openDetails(
                              collection
                            )
                          }
                          className="inline-flex h-8 w-8 items-center justify-center rounded-lg border border-[#E7ECE9] bg-white text-[#475467] transition hover:bg-[#F5F7F6]"
                          title="View Collection Details"
                        >

                          <Eye size={15} />

                        </button>

                      </td>

                    </tr>
                  )
                )}

            </tbody>

          </table>

        </div>

      </div>

    </div>
  );
}

export default Verifications;