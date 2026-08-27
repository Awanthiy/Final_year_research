import {
  Eye,
  RefreshCw,
} from "lucide-react";

import {
  useEffect,
  useState,
} from "react";

// ==========================================================
// API
// ==========================================================

const API_BASE_URL =
  "http://localhost:5000";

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
  const [
    collections,
    setCollections,
  ] = useState([]);

  const [
    loading,
    setLoading,
  ] = useState(true);

  const [
    actionLoading,
    setActionLoading,
  ] = useState(false);

  const [
    selectedCollection,
    setSelectedCollection,
  ] = useState(null);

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
  // LOAD PENDING COLLECTIONS
  // ========================================================

  const loadPendingCollections =
    async () => {
      setLoading(true);

      try {
        setMessage({
          type: "",
          text: "",
        });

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
  }, []);


  // ========================================================
  // APPROVE COLLECTION
  // ========================================================

  const handleApprove =
    async (id) => {
      if (!id) {
        setMessage({
          type: "error",
          text:
            "Collection ID is missing.",
        });

        return;
      }

      const confirmed =
        window.confirm(
          "Are you sure you want to approve this collection?"
        );

      if (!confirmed) {
        return;
      }

      setActionLoading(true);

      try {
        console.log(
          "APPROVING COLLECTION ID:",
          id
        );

        const response =
          await fetch(
            `${API_BASE_URL}/api/collections/admin/${id}/approve`,
            {
              method: "PATCH",
              headers:
                getHeaders(),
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

        setMessage({
          type: "success",
          text:
            "Collection approved successfully.",
        });

        setSelectedCollection(
          null
        );

        // Reload pending list.
        // Approved record will disappear.
        await loadPendingCollections();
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
      } finally {
        setActionLoading(false);
      }
    };


  // ========================================================
  // REJECT COLLECTION
  // ========================================================

  const handleReject =
    async (id) => {
      if (!id) {
        setMessage({
          type: "error",
          text:
            "Collection ID is missing.",
        });

        return;
      }

      const confirmed =
        window.confirm(
          "Are you sure you want to reject this collection?"
        );

      if (!confirmed) {
        return;
      }

      setActionLoading(true);

      try {
        console.log(
          "REJECTING COLLECTION ID:",
          id
        );

        const response =
          await fetch(
            `${API_BASE_URL}/api/collections/admin/${id}/reject`,
            {
              method: "PATCH",
              headers:
                getHeaders(),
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

        setMessage({
          type: "success",
          text:
            "Collection rejected successfully.",
        });

        setSelectedCollection(
          null
        );

        // Reload pending list.
        // Rejected record will disappear.
        await loadPendingCollections();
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
      } finally {
        setActionLoading(false);
      }
    };


  // ========================================================
  // PAGE
  // ========================================================

  return (
    <div className="w-full">

      {/* ==================================================
          HEADER
      ================================================== */}

      <div className="mb-6 flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">

        <div>
          <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
            Collection Verification
          </p>

          <h1 className="mt-1 text-[24px] font-bold text-[#18211D]">
            Verifications
          </h1>

          <p className="mt-1 text-[11px] text-[#667085]">
            Review and verify collection
            records submitted by collectors.
          </p>
        </div>


        <button
          type="button"
          onClick={
            loadPendingCollections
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

        <div className="border-b border-[#EEF1EF] px-5 py-4">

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
                            setSelectedCollection(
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


      {/* ==================================================
          DETAILS MODAL
      ================================================== */}

      {selectedCollection && (
        <div
          className="fixed inset-0 z-[1000] flex items-center justify-center bg-[rgba(20,30,24,0.45)] p-5"
          onClick={() =>
            setSelectedCollection(null)
          }
        >

          <div
            className="w-full max-w-[760px] max-h-[90vh] overflow-y-auto rounded-2xl bg-white shadow-[0_20px_60px_rgba(0,0,0,0.18)]"
            onClick={(event) =>
              event.stopPropagation()
            }
          >

            {/* MODAL HEADER */}

            <div className="flex items-start justify-between border-b border-[#EEF1EF] px-6 py-5">

              <div>

                <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
                  Collection Details
                </p>

                <h2 className="mt-1 text-[17px] font-bold text-[#18211D]">
                  {selectedCollection.collection_id ||
                    "---"}
                </h2>

              </div>

              <button
                type="button"
                onClick={() =>
                  setSelectedCollection(
                    null
                  )
                }
                className="flex h-8 w-8 items-center justify-center rounded-full bg-[#F4F6F4] text-[20px] text-[#667085]"
              >
                ×
              </button>

            </div>


            {/* ==================================================
                COLLECTION INFORMATION
            ================================================== */}

            <div className="border-b border-[#EEF1EF] px-6 py-5">

              <h3 className="mb-4 text-[13px] font-bold text-[#18211D]">
                Collection Information
              </h3>

              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">

                <Detail
                  label="Collection ID"
                  value={
                    selectedCollection.collection_id
                  }
                />

                <Detail
                  label="Date"
                  value={formatDate(
                    selectedCollection.collection_date
                  )}
                />

                <Detail
                  label="Gross Weight"
                  value={`${Number(
                    selectedCollection.gross_weight ||
                      0
                  ).toFixed(2)} kg`}
                />

                <Detail
                  label="Bag Count"
                  value={
                    selectedCollection.bag_count
                  }
                />

                <Detail
                  label="Bag Deduction"
                  value={`${Number(
                    selectedCollection.bag_deduction ||
                      0
                  ).toFixed(2)} kg`}
                />

                <Detail
                  label="Other Deduction"
                  value={`${Number(
                    selectedCollection.other_deduction ||
                      0
                  ).toFixed(2)} kg`}
                />

                <Detail
                  label="Total Deduction"
                  value={`${Number(
                    selectedCollection.total_deduction ||
                      0
                  ).toFixed(2)} kg`}
                />

                <Detail
                  label="Net Weight"
                  value={`${Number(
                    selectedCollection.net_weight ||
                      0
                  ).toFixed(2)} kg`}
                  highlight
                />

                <Detail
                  label="Rate"
                  value={formatMoney(
                    selectedCollection.rate
                  )}
                />

                <Detail
                  label="Estimated Value"
                  value={formatMoney(
                    selectedCollection.estimated_value
                  )}
                  highlight
                />

              </div>

            </div>


            {/* ==================================================
                FARMER INFORMATION
            ================================================== */}

            <div className="border-b border-[#EEF1EF] px-6 py-5">

              <h3 className="mb-4 text-[13px] font-bold text-[#18211D]">
                Farmer Information
              </h3>

              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">

                <Detail
                  label="Farmer ID"
                  value={
                    selectedCollection.farmer_id
                  }
                />

                <Detail
                  label="Name"
                  value={
                    selectedCollection.farmer_name
                  }
                />

                <Detail
                  label="NIC"
                  value={
                    selectedCollection.farmer_nic ||
                    "-"
                  }
                />

                <Detail
                  label="Phone"
                  value={
                    selectedCollection.farmer_phone ||
                    "-"
                  }
                />

              </div>

            </div>


            {/* ==================================================
                COLLECTOR INFORMATION
            ================================================== */}

            <div className="border-b border-[#EEF1EF] px-6 py-5">

              <h3 className="mb-4 text-[13px] font-bold text-[#18211D]">
                Collector Information
              </h3>

              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">

                <Detail
                  label="Collector ID"
                  value={
                    selectedCollection.collector_id
                  }
                />

                <Detail
                  label="Name"
                  value={
                    selectedCollection.collector_name
                  }
                />

                <Detail
                  label="Phone"
                  value={
                    selectedCollection.collector_phone ||
                    "-"
                  }
                />

              </div>

            </div>


            {/* ==================================================
                ACTIONS
            ================================================== */}

            <div className="flex justify-end gap-3 px-6 py-5">

              <button
                type="button"
                disabled={actionLoading}
                onClick={() =>
                  handleReject(
                    selectedCollection.id
                  )
                }
                className="rounded-xl bg-[#FFF1F0] px-5 py-2.5 text-[11px] font-bold text-[#D92D20] transition hover:bg-[#FDE5E3] disabled:cursor-not-allowed disabled:opacity-50"
              >
                Reject
              </button>


              <button
                type="button"
                disabled={actionLoading}
                onClick={() =>
                  handleApprove(
                    selectedCollection.id
                  )
                }
                className="rounded-xl bg-[#0B6B2D] px-5 py-2.5 text-[11px] font-bold text-white transition hover:bg-[#095A26] disabled:cursor-not-allowed disabled:opacity-50"
              >
                {actionLoading
                  ? "Processing..."
                  : "Approve Collection"}
              </button>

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


export default Verifications;