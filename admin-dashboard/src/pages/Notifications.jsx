import {
  Bell,
  Send,
  Search,
  CheckCircle,
  Clock,
  Users,
  User,
  Wallet,
  AlertCircle,
} from "lucide-react";

import {
  useCallback,
  useEffect,
  useMemo,
  useState,
} from "react";

// ==========================================================
// API
// ==========================================================

const API_BASE_URL = "http://localhost:5000/api";

const getToken = () => {
  return (
    localStorage.getItem("adminToken") ||
    sessionStorage.getItem("adminToken") ||
    localStorage.getItem("token") ||
    sessionStorage.getItem("token") ||
    ""
  );
};

const getAuthHeaders = () => {
  const token = getToken();

  return {
    "Content-Type": "application/json",
    ...(token
      ? {
          Authorization: `Bearer ${token}`,
        }
      : {}),
  };
};

const fetchJson = async (url, options = {}) => {
  const response = await fetch(url, {
    ...options,
    headers: {
      ...getAuthHeaders(),
      ...(options.headers || {}),
    },
  });

  let data = null;

  try {
    data = await response.json();
  } catch {
    data = null;
  }

  if (!response.ok) {
    throw new Error(
      data?.error ||
        data?.sqlMessage ||
        data?.message ||
        `Request failed with status ${response.status}`
    );
  }

  if (data && data.success === false) {
    throw new Error(
      data.error ||
        data.sqlMessage ||
        data.message ||
        "Request failed"
    );
  }

  return data;
};

// ==========================================================
// HELPERS
// ==========================================================

const formatDate = (value) => {
  if (!value) {
    return "-";
  }

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) {
    return String(value).split("T")[0];
  }

  return date.toLocaleDateString("en-CA");
};

const formatDateTime = (value) => {
  if (!value) {
    return "-";
  }

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) {
    return String(value);
  }

  return date.toLocaleString("en-GB", {
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
  });
};

const normalizeStatus = (status) => {
  return String(status || "pending").toLowerCase();
};

const extractList = (data, keys = []) => {
  if (Array.isArray(data)) {
    return data;
  }

  for (const key of keys) {
    if (Array.isArray(data?.[key])) {
      return data[key];
    }
  }

  if (Array.isArray(data?.data)) {
    return data.data;
  }

  return [];
};

// ==========================================================
// NOTIFICATIONS
// ==========================================================

function Notifications() {
  // ========================================================
  // REAL FARMERS
  // ========================================================

  const [farmers, setFarmers] = useState([]);

  // ========================================================
  // REAL COLLECTORS
  // ========================================================

  const [collectors, setCollectors] = useState([]);

  // ========================================================
  // ADVANCE REQUESTS
  // ========================================================

  const [advanceRequests, setAdvanceRequests] = useState([]);

  // ========================================================
  // NOTIFICATION HISTORY
  // ========================================================

  const [notifications, setNotifications] = useState([]);

  // ========================================================
  // LOADING
  // ========================================================

  const [loading, setLoading] = useState(true);
  const [sending, setSending] = useState(false);

  // ========================================================
  // FORM STATES
  // ========================================================

  const [recipientType, setRecipientType] =
    useState("all-farmers");

  const [selectedRecipient, setSelectedRecipient] =
    useState("");

  const [notificationType, setNotificationType] =
    useState("Monthly Payment Issued");

  const [paymentMonth, setPaymentMonth] =
    useState("August 2026");

  const [title, setTitle] = useState(
    "Monthly Payment Issued"
  );

  const [messageText, setMessageText] = useState(
    "Your August 2026 tea collection payment has been issued. Please check your registered bank account."
  );

  const [search, setSearch] = useState("");

  const [message, setMessage] = useState({
    type: "",
    text: "",
  });

  // ========================================================
  // LOAD DATA
  // ========================================================

  const loadData = useCallback(async () => {
    setLoading(true);

    try {
      const results = await Promise.allSettled([
        fetchJson(
          `${API_BASE_URL}/advance-requests/admin`
        ),

        fetchJson(
          `${API_BASE_URL}/admin-notifications`
        ),

        fetchJson(
          `${API_BASE_URL}/admin/farmers`
        ),

        fetchJson(
          `${API_BASE_URL}/admin/collectors`
        ),
      ]);

      // ======================================================
      // ADVANCE REQUESTS
      // ======================================================

      const advanceResult = results[0];

      if (advanceResult.status === "fulfilled") {
        const data = advanceResult.value;

        const list = extractList(data, [
          "advance_requests",
          "advanceRequests",
          "requests",
        ]);

        const mappedRequests = list.map((item) => ({
          id: item.id,

          farmerId:
            item.farmer_code ||
            item.farmer_id ||
            "",

          farmer:
            item.farmer_name ||
            item.full_name ||
            "Unknown Farmer",

          phone:
            item.farmer_phone ||
            item.phone_number ||
            "",

          nic:
            item.farmer_nic ||
            item.nic_number ||
            "",

          amount: Number(item.amount) || 0,

          reason:
            item.reason || "-",

          note:
            item.note || "",

          date:
            formatDate(item.created_at),

          status:
            normalizeStatus(item.status),
        }));

        setAdvanceRequests(mappedRequests);
      } else {
        console.error(
          "Failed to load advance requests:",
          advanceResult.reason
        );

        setAdvanceRequests([]);

        setMessage({
          type: "error",
          text:
            advanceResult.reason?.message ||
            "Failed to load advance requests.",
        });
      }

      // ======================================================
      // ADMIN NOTIFICATIONS
      // ======================================================

      const notificationResult = results[1];

      if (
        notificationResult.status ===
        "fulfilled"
      ) {
        const data = notificationResult.value;

        const list = extractList(data, [
          "notifications",
          "admin_notifications",
        ]);

        const mappedNotifications = list.map(
          (item) => ({
            id: item.id,

            title:
              item.title ||
              "Notification",

            message:
              item.message ||
              "",

            recipient:
              item.recipient ||
              "Admin",

            type:
              item.type ===
              "new_advance_request"
                ? "New Advance Request"
                : item.type ||
                  "Notification",

            date:
              formatDateTime(
                item.created_at
              ),

            status:
              Number(item.is_read) === 1 ||
              item.is_read === true
                ? "Read"
                : "Unread",

            referenceId:
              item.reference_id,
          })
        );

        setNotifications(
          mappedNotifications
        );
      } else {
        console.error(
          "Failed to load notifications:",
          notificationResult.reason
        );

        setNotifications([]);
      }

      // ======================================================
      // FARMERS
      // ======================================================

      const farmerResult = results[2];

      if (
        farmerResult.status ===
        "fulfilled"
      ) {
        const data =
          farmerResult.value;

        const list = extractList(data, [
          "farmers",
          "data",
        ]);

        /*
         * IMPORTANT
         *
         * farmer_notifications.farmer_id
         * uses farmers.id.
         *
         * Do NOT use farmer_id code here
         * as the option value.
         */

        const mappedFarmers = list.map(
          (item) => ({
            id: item.id,

            farmerCode:
              item.farmer_id || "",

            name:
              item.full_name ||
              item.name ||
              "Unknown Farmer",

            phone:
              item.phone_number ||
              item.phone ||
              "",
          })
        );

        setFarmers(
          mappedFarmers.filter(
            (item) => item.id
          )
        );
      } else {
        console.error(
          "Failed to load farmers:",
          farmerResult.reason
        );

        setFarmers([]);
      }

      // ======================================================
      // COLLECTORS
      // ======================================================

      const collectorResult = results[3];

      if (
        collectorResult.status ===
        "fulfilled"
      ) {
        const data =
          collectorResult.value;

        const list = extractList(data, [
          "collectors",
          "data",
        ]);

        const mappedCollectors =
          list.map((item) => ({
            id:
              item.collector_id ||
              item.id,

            name:
              item.full_name ||
              item.name ||
              "Unknown Collector",
          }));

        setCollectors(
          mappedCollectors.filter(
            (item) => item.id
          )
        );
      } else {
        console.error(
          "Failed to load collectors:",
          collectorResult.reason
        );

        setCollectors([]);
      }
    } catch (error) {
      console.error(
        "Failed to load notification data:",
        error
      );

      setMessage({
        type: "error",
        text:
          error.message ||
          "Failed to load notification data.",
      });
    } finally {
      setLoading(false);
    }
  }, []);

  // ========================================================
  // INITIAL LOAD
  // ========================================================

  useEffect(() => {
    loadData();
  }, [loadData]);

  // ========================================================
  // GET RECIPIENT NAME
  // ========================================================

  const getRecipientName = () => {
    if (
      recipientType ===
      "all-farmers"
    ) {
      return "All Farmers";
    }

    if (
      recipientType ===
      "all-collectors"
    ) {
      return "All Collectors";
    }

    if (
      recipientType ===
      "farmer"
    ) {
      const farmer =
        farmers.find(
          (item) =>
            String(item.id) ===
            String(
              selectedRecipient
            )
        );

      return farmer
        ? farmer.name
        : "Selected Farmer";
    }

    if (
      recipientType ===
      "collector"
    ) {
      const collector =
        collectors.find(
          (item) =>
            String(item.id) ===
            String(
              selectedRecipient
            )
        );

      return collector
        ? collector.name
        : "Selected Collector";
    }

    return "Recipient";
  };

  // ========================================================
  // NOTIFICATION TYPE CHANGE
  // ========================================================

  const handleNotificationTypeChange =
    (value) => {
      setNotificationType(value);

      if (
        value ===
        "Monthly Payment Issued"
      ) {
        setTitle(
          "Monthly Payment Issued"
        );

        setMessageText(
          `Your ${paymentMonth} tea collection payment has been issued. Please check your registered bank account.`
        );
      }

      if (
        value ===
        "General Announcement"
      ) {
        setTitle(
          "General Announcement"
        );

        setMessageText("");
      }

      if (
        value ===
        "Advance Request Update"
      ) {
        setTitle(
          "Advance Request Update"
        );

        setMessageText(
          "Your advance request has been reviewed. Please check your notification for the latest update."
        );
      }

      if (
        value ===
        "Collection Update"
      ) {
        setTitle(
          "Collection Update"
        );

        setMessageText(
          "Your tea leaf collection details have been updated successfully."
        );
      }

      if (
        value ===
        "Verification Update"
      ) {
        setTitle(
          "Verification Update"
        );

        setMessageText(
          "Your tea leaf collection verification status has been updated."
        );
      }
    };

  // ========================================================
  // PAYMENT MONTH CHANGE
  // ========================================================

  const handleMonthChange = (value) => {
    setPaymentMonth(value);

    if (
      notificationType ===
      "Monthly Payment Issued"
    ) {
      setMessageText(
        `Your ${value} tea collection payment has been issued. Please check your registered bank account.`
      );
    }
  };

  // ========================================================
  // NOTIFY ADVANCE REQUEST
  // ========================================================

  const handleNotifyAdvance = (
    request
  ) => {
    setRecipientType("farmer");

    /*
     * farmerId from advance API may be
     * farmer_code or DB id.
     *
     * Find matching farmer and use DB id.
     */

    const matchingFarmer =
      farmers.find(
        (farmer) =>
          String(farmer.id) ===
            String(request.farmerId) ||
          String(farmer.farmerCode) ===
            String(request.farmerId)
      );

    setSelectedRecipient(
      matchingFarmer
        ? String(matchingFarmer.id)
        : String(request.farmerId)
    );

    setNotificationType(
      "Advance Request Update"
    );

    setTitle(
      "Advance Request Update"
    );

    const status =
      normalizeStatus(
        request.status
      );

    let statusText =
      "has been reviewed.";

    if (
      status === "approved"
    ) {
      statusText =
        "has been approved.";
    }

    if (
      status === "rejected"
    ) {
      statusText =
        "has been rejected.";
    }

    if (
      status === "pending"
    ) {
      statusText =
        "is currently pending review.";
    }

    setMessageText(
      `Your advance request of LKR ${Number(
        request.amount
      ).toLocaleString(
        "en-LK"
      )} ${statusText}`
    );

    window.scrollTo({
      top: 0,
      behavior: "smooth",
    });
  };

  // ========================================================
  // GET BACKEND NOTIFICATION TYPE
  // ========================================================

  const getBackendNotificationType =
    () => {
      switch (
        notificationType
      ) {
        case "Monthly Payment Issued":
          return "payment";

        case "Advance Request Update":
          return "advance_request";

        case "Collection Update":
          return "collection_update";

        case "Verification Update":
          return "verification";

        case "General Announcement":
        default:
          return "notice";
      }
    };

  // ========================================================
  // SEND NOTIFICATION
  // ========================================================

  const handleSendNotification =
    async (event) => {
      event.preventDefault();

      // ----------------------------------------------------
      // VALIDATION
      // ----------------------------------------------------

      if (!title.trim()) {
        setMessage({
          type: "error",
          text:
            "Please enter a notification title.",
        });

        return;
      }

      if (!messageText.trim()) {
        setMessage({
          type: "error",
          text:
            "Please enter a notification message.",
        });

        return;
      }

      if (
        recipientType === "farmer" &&
        !selectedRecipient
      ) {
        setMessage({
          type: "error",
          text:
            "Please select a farmer.",
        });

        return;
      }

      // ----------------------------------------------------
      // SELECTED FARMER
      // ----------------------------------------------------

      if (
        recipientType === "farmer"
      ) {
        try {
          setSending(true);

          setMessage({
            type: "",
            text: "",
          });

          const response =
            await fetchJson(
              `${API_BASE_URL}/farmer-notifications/admin/send`,
              {
                method: "POST",

                body: JSON.stringify({
                  farmer_id:
                    Number(
                      selectedRecipient
                    ),

                  title:
                    title.trim(),

                  message:
                    messageText.trim(),

                  type:
                    getBackendNotificationType(),
                }),
              }
            );

          console.log(
            "Farmer notification sent:",
            response
          );

          const farmer =
            farmers.find(
              (item) =>
                String(item.id) ===
                String(
                  selectedRecipient
                )
            );

          setMessage({
            type: "success",
            text: `Notification sent successfully to ${
              farmer?.name ||
              "the farmer"
            }.`,
          });

          // Reset form
          setSelectedRecipient("");

          setNotificationType(
            "General Announcement"
          );

          setTitle(
            "General Announcement"
          );

          setMessageText("");

          // Reload notification history
          await loadData();
        } catch (error) {
          console.error(
            "Failed to send farmer notification:",
            error
          );

          setMessage({
            type: "error",
            text:
              error.message ||
              "Failed to send notification.",
          });
        } finally {
          setSending(false);
        }

        return;
      }

      // ----------------------------------------------------
      // ALL FARMERS
      // ----------------------------------------------------

      if (
        recipientType ===
        "all-farmers"
      ) {
        setMessage({
          type: "error",
          text:
            "Please select a specific farmer. All Farmers sending is not enabled yet.",
        });

        return;
      }

      // ----------------------------------------------------
      // COLLECTOR
      // ----------------------------------------------------

      if (
        recipientType ===
          "collector" ||
        recipientType ===
          "all-collectors"
      ) {
        setMessage({
          type: "error",
          text:
            "Collector notification sending is not connected yet.",
        });

        return;
      }
    };

  // ========================================================
  // SEARCH
  // ========================================================

  const filteredNotifications =
    useMemo(() => {
      const keyword =
        search
          .toLowerCase()
          .trim();

      return notifications.filter(
        (notification) => {
          return (
            String(
              notification.title ||
                ""
            )
              .toLowerCase()
              .includes(keyword) ||
            String(
              notification.message ||
                ""
            )
              .toLowerCase()
              .includes(keyword) ||
            String(
              notification.recipient ||
                ""
            )
              .toLowerCase()
              .includes(keyword) ||
            String(
              notification.type ||
                ""
            )
              .toLowerCase()
              .includes(keyword)
          );
        }
      );
    }, [
      notifications,
      search,
    ]);

  // ========================================================
  // COUNTS
  // ========================================================

  const pendingAdvanceCount =
    advanceRequests.filter(
      (item) =>
        normalizeStatus(
          item.status
        ) === "pending"
    ).length;

  const notificationCount =
    notifications.length;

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

      <div className="mb-5 grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-3">

        <div className="rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

          <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
            Pending Advance Requests
          </p>

          <div className="mt-1 flex items-center justify-between">

            <p className="text-[20px] font-bold text-[#18211D]">
              {pendingAdvanceCount}
            </p>

            <div className="rounded-xl bg-[#FFF7E8] p-2.5">
              <Clock
                size={17}
                className="text-[#B76E00]"
              />
            </div>

          </div>

        </div>

        <div className="rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

          <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
            Notifications
          </p>

          <div className="mt-1 flex items-center justify-between">

            <p className="text-[20px] font-bold text-[#18211D]">
              {notificationCount}
            </p>

            <div className="rounded-xl bg-[#EDF8F0] p-2.5">
              <Send
                size={17}
                className="text-[#0B6B2D]"
              />
            </div>

          </div>

        </div>

        <div className="rounded-2xl border border-[#E7ECE9] bg-white p-4 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

          <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
            Registered Recipients
          </p>

          <div className="mt-1 flex items-center justify-between">

            <p className="text-[20px] font-bold text-[#18211D]">
              {farmers.length +
                collectors.length}
            </p>

            <div className="rounded-xl bg-[#F2F4F7] p-2.5">
              <Users
                size={17}
                className="text-[#667085]"
              />
            </div>

          </div>

        </div>

      </div>

      {/* ==================================================
          ADVANCE REQUESTS
      ================================================== */}

      <div className="mb-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="flex flex-col gap-3 border-b border-[#EEF1EF] px-5 py-4 sm:flex-row sm:items-center sm:justify-between">

          <div>

            <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
              Advance Management
            </p>

            <h2 className="mt-1 text-[15px] font-bold text-[#18211D]">
              Advance Requests
            </h2>

            <p className="mt-1 text-[10px] text-[#667085]">
              Review farmer advance requests and
              notify farmers about the request status.
            </p>

          </div>

          <div className="flex h-9 items-center gap-2 rounded-xl bg-[#F8FAF8] px-3">

            <Wallet
              size={14}
              className="text-[#0B6B2D]"
            />

            <span className="text-[10px] font-semibold text-[#475467]">
              {pendingAdvanceCount} Pending
            </span>

          </div>

        </div>

        <div className="overflow-x-auto">

          <table className="w-full min-w-[850px]">

            <thead>

              <tr className="border-b border-[#EEF1EF] bg-[#FAFBFA]">

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Farmer
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Amount
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Reason
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Date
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

              {loading && (
                <tr>

                  <td
                    colSpan="6"
                    className="px-5 py-12 text-center"
                  >

                    <p className="text-[11px] font-semibold text-[#475467]">
                      Loading advance requests...
                    </p>

                  </td>

                </tr>
              )}

              {!loading &&
                advanceRequests.length ===
                  0 && (
                  <tr>

                    <td
                      colSpan="6"
                      className="px-5 py-12 text-center"
                    >

                      <div className="flex flex-col items-center">

                        <Wallet
                          size={20}
                          className="text-[#98A2B3]"
                        />

                        <p className="mt-3 text-[11px] font-semibold text-[#475467]">
                          No advance requests found
                        </p>

                        <p className="mt-1 text-[10px] text-[#98A2B3]">
                          New farmer advance requests will appear here.
                        </p>

                      </div>

                    </td>

                  </tr>
                )}

              {!loading &&
                advanceRequests.map(
                  (request) => {
                    const status =
                      normalizeStatus(
                        request.status
                      );

                    return (
                      <tr
                        key={
                          request.id
                        }
                        className="border-b border-[#EEF1EF] last:border-b-0 transition hover:bg-[#FAFBFA]"
                      >

                        <td className="px-5 py-4">

                          <p className="text-[11px] font-bold text-[#18211D]">
                            {
                              request.farmer
                            }
                          </p>

                          <p className="mt-1 text-[9px] text-[#98A2B3]">
                            {
                              request.farmerId
                            }
                          </p>

                        </td>

                        <td className="px-5 py-4">

                          <p className="text-[10px] font-semibold text-[#18211D]">
                            LKR{" "}
                            {Number(
                              request.amount
                            ).toLocaleString(
                              "en-LK",
                              {
                                minimumFractionDigits: 2,
                                maximumFractionDigits: 2,
                              }
                            )}
                          </p>

                        </td>

                        <td className="px-5 py-4">

                          <p className="text-[10px] font-medium text-[#475467]">
                            {
                              request.reason
                            }
                          </p>

                        </td>

                        <td className="px-5 py-4">

                          <p className="text-[10px] font-medium text-[#475467]">
                            {
                              request.date
                            }
                          </p>

                        </td>

                        <td className="px-5 py-4">

                          {status ===
                            "pending" && (
                            <span className="inline-flex items-center gap-1.5 rounded-full bg-[#FFF7E8] px-3 py-1.5 text-[10px] font-semibold text-[#B76E00]">

                              <Clock
                                size={12}
                              />

                              Pending

                            </span>
                          )}

                          {status ===
                            "approved" && (
                            <span className="inline-flex items-center gap-1.5 rounded-full bg-[#EDF8F0] px-3 py-1.5 text-[10px] font-semibold text-[#0B6B2D]">

                              <CheckCircle
                                size={12}
                              />

                              Approved

                            </span>
                          )}

                          {status ===
                            "rejected" && (
                            <span className="inline-flex items-center gap-1.5 rounded-full bg-[#FFF5F4] px-3 py-1.5 text-[10px] font-semibold text-[#D92D20]">

                              <AlertCircle
                                size={12}
                              />

                              Rejected

                            </span>
                          )}

                        </td>

                        <td className="px-5 py-4 text-right">

                          <button
                            type="button"
                            onClick={() =>
                              handleNotifyAdvance(
                                request
                              )
                            }
                            className="inline-flex h-8 items-center justify-center gap-2 rounded-lg bg-[#0B6B2D] px-3 text-[10px] font-semibold text-white transition hover:bg-[#095A26]"
                          >

                            <Bell
                              size={13}
                            />

                            Notify Farmer

                          </button>

                        </td>

                      </tr>
                    );
                  }
                )}

            </tbody>

          </table>

        </div>

      </div>

      {/* ==================================================
          SEND NOTIFICATION
      ================================================== */}

      <div className="mb-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="border-b border-[#EEF1EF] px-5 py-4">

          <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
            Notification Management
          </p>

          <h2 className="mt-1 text-[15px] font-bold text-[#18211D]">
            Send Notification
          </h2>

          <p className="mt-1 text-[10px] text-[#667085]">
            Send payment updates, advance updates and
            other notifications to farmers and collectors.
          </p>

        </div>

        <form
          onSubmit={
            handleSendNotification
          }
          className="p-5"
        >

          <div className="grid grid-cols-1 gap-4 md:grid-cols-2">

            {/* RECIPIENT */}

            <div>

              <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]">
                Recipient
              </label>

              <select
                value={
                  recipientType
                }
                onChange={(event) => {
                  setRecipientType(
                    event.target.value
                  );

                  setSelectedRecipient(
                    ""
                  );
                }}
                className="h-10 w-full rounded-xl border border-[#E7ECE9] bg-white px-3 text-[10px] font-medium text-[#475467] outline-none transition focus:border-[#0B6B2D] focus:ring-2 focus:ring-[#EAF5ED]"
              >

                <option value="all-farmers">
                  All Farmers
                </option>

                <option value="all-collectors">
                  All Collectors
                </option>

                <option value="farmer">
                  Selected Farmer
                </option>

                <option value="collector">
                  Selected Collector
                </option>

              </select>

            </div>

            {/* SELECTED RECIPIENT */}

            {(recipientType ===
                "farmer" ||
              recipientType ===
                "collector") && (
              <div>

                <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]">
                  Select{" "}
                  {recipientType ===
                  "farmer"
                    ? "Farmer"
                    : "Collector"}
                </label>

                <select
                  value={
                    selectedRecipient
                  }
                  onChange={(event) =>
                    setSelectedRecipient(
                      event.target.value
                    )
                  }
                  className="h-10 w-full rounded-xl border border-[#E7ECE9] bg-white px-3 text-[10px] font-medium text-[#475467] outline-none transition focus:border-[#0B6B2D] focus:ring-2 focus:ring-[#EAF5ED]"
                >

                  <option value="">
                    Select recipient
                  </option>

                  {recipientType ===
                    "farmer" &&
                    farmers.map(
                      (farmer) => (
                        <option
                          key={
                            farmer.id
                          }
                          value={
                            farmer.id
                          }
                        >
                          {
                            farmer.name
                          }{" "}
                          (
                          {
                            farmer.farmerCode ||
                            farmer.id
                          }
                          )
                        </option>
                      )
                    )}

                  {recipientType ===
                    "collector" &&
                    collectors.map(
                      (collector) => (
                        <option
                          key={
                            collector.id
                          }
                          value={
                            collector.id
                          }
                        >
                          {
                            collector.name
                          }{" "}
                          (
                          {
                            collector.id
                          }
                          )
                        </option>
                      )
                    )}

                </select>

              </div>
            )}

            {/* NOTIFICATION TYPE */}

            <div>

              <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]">
                Notification Type
              </label>

              <select
                value={
                  notificationType
                }
                onChange={(event) =>
                  handleNotificationTypeChange(
                    event.target.value
                  )
                }
                className="h-10 w-full rounded-xl border border-[#E7ECE9] bg-white px-3 text-[10px] font-medium text-[#475467] outline-none transition focus:border-[#0B6B2D] focus:ring-2 focus:ring-[#EAF5ED]"
              >

                <option value="General Announcement">
                  General Announcement
                </option>

                <option value="Monthly Payment Issued">
                  Monthly Payment Issued
                </option>

                <option value="Advance Request Update">
                  Advance Request Update
                </option>

                <option value="Collection Update">
                  Collection Update
                </option>

                <option value="Verification Update">
                  Verification Update
                </option>

              </select>

            </div>

            {/* PAYMENT MONTH */}

            {notificationType ===
              "Monthly Payment Issued" && (
              <div>

                <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]">
                  Payment Month
                </label>

                <select
                  value={
                    paymentMonth
                  }
                  onChange={(event) =>
                    handleMonthChange(
                      event.target.value
                    )
                  }
                  className="h-10 w-full rounded-xl border border-[#E7ECE9] bg-white px-3 text-[10px] font-medium text-[#475467] outline-none transition focus:border-[#0B6B2D] focus:ring-2 focus:ring-[#EAF5ED]"
                >

                  <option>
                    August 2026
                  </option>

                  <option>
                    July 2026
                  </option>

                  <option>
                    June 2026
                  </option>

                  <option>
                    May 2026
                  </option>

                  <option>
                    April 2026
                  </option>

                  <option>
                    March 2026
                  </option>

                  <option>
                    February 2026
                  </option>

                  <option>
                    January 2026
                  </option>

                </select>

              </div>
            )}

            {/* TITLE */}

            <div className="md:col-span-2">

              <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]">
                Notification Title
              </label>

              <input
                type="text"
                value={title}
                onChange={(event) =>
                  setTitle(
                    event.target.value
                  )
                }
                placeholder="Enter notification title"
                className="h-10 w-full rounded-xl border border-[#E7ECE9] bg-white px-3 text-[10px] font-medium text-[#475467] outline-none transition placeholder:text-[#98A2B3] focus:border-[#0B6B2D] focus:ring-2 focus:ring-[#EAF5ED]"
              />

            </div>

            {/* MESSAGE */}

            <div className="md:col-span-2">

              <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]">
                Message
              </label>

              <textarea
                rows="4"
                value={
                  messageText
                }
                onChange={(event) =>
                  setMessageText(
                    event.target.value
                  )
                }
                placeholder="Enter notification message"
                className="w-full resize-none rounded-xl border border-[#E7ECE9] bg-white px-3 py-3 text-[10px] font-medium text-[#475467] outline-none transition placeholder:text-[#98A2B3] focus:border-[#0B6B2D] focus:ring-2 focus:ring-[#EAF5ED]"
              />

            </div>

          </div>

          {/* MONTHLY PAYMENT INFORMATION */}

          {notificationType ===
            "Monthly Payment Issued" && (
            <div className="mt-4 flex gap-3 rounded-xl border border-[#D9E9DD] bg-[#F5FAF6] p-4">

              <AlertCircle
                size={15}
                className="mt-0.5 shrink-0 text-[#0B6B2D]"
              />

              <div>

                <p className="text-[10px] font-bold text-[#18211D]">
                  Monthly Payment Notification
                </p>

                <p className="mt-1 text-[9px] leading-4 text-[#667085]">
                  This notification informs the selected
                  recipients that their monthly tea collection
                  payment has been issued and asks them to
                  check their registered bank account.
                </p>

              </div>

            </div>
          )}

          {/* AUDIENCE */}

          <div className="mt-4 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] p-4">

            <div className="flex items-center gap-3">

              <div className="rounded-lg bg-white p-2">

                <Users
                  size={14}
                  className="text-[#0B6B2D]"
                />

              </div>

              <div>

                <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
                  Notification Audience
                </p>

                <p className="mt-1 text-[11px] font-bold text-[#18211D]">
                  {
                    getRecipientName()
                  }
                </p>

              </div>

            </div>

          </div>

          {/* SEND BUTTON */}

          <div className="mt-5 flex justify-end">

            <button
              type="submit"
              disabled={sending}
              className={`inline-flex h-9 items-center justify-center gap-2 rounded-xl px-5 text-[10px] font-bold text-white transition ${
                sending
                  ? "cursor-not-allowed bg-[#98A2B3]"
                  : "bg-[#0B6B2D] hover:bg-[#095A26]"
              }`}
            >

              {sending ? (
                <>
                  <span className="h-3 w-3 animate-spin rounded-full border-2 border-white border-t-transparent" />

                  Sending...
                </>
              ) : (
                <>
                  <Send
                    size={13}
                  />

                  Send Notification
                </>
              )}

            </button>

          </div>

        </form>

      </div>

      {/* ==================================================
          NOTIFICATION HISTORY
      ================================================== */}

      <div className="overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="flex flex-col gap-3 border-b border-[#EEF1EF] px-5 py-4 sm:flex-row sm:items-center sm:justify-between">

          <div>

            <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
              Communication Records
            </p>

            <h2 className="mt-1 text-[15px] font-bold text-[#18211D]">
              Notification History
            </h2>

            <p className="mt-1 text-[10px] text-[#667085]">
              Previously sent notifications and
              communication records.
            </p>

          </div>

          <div className="relative w-full sm:w-[260px]">

            <Search
              size={14}
              className="absolute left-3 top-1/2 -translate-y-1/2 text-[#98A2B3]"
            />

            <input
              type="text"
              placeholder="Search notifications..."
              value={search}
              onChange={(event) =>
                setSearch(
                  event.target.value
                )
              }
              className="h-9 w-full rounded-xl border border-[#E7ECE9] bg-white pl-9 pr-3 text-[10px] text-[#475467] outline-none transition placeholder:text-[#98A2B3] focus:border-[#0B6B2D] focus:ring-2 focus:ring-[#EAF5ED]"
            />

          </div>

        </div>

        <div className="overflow-x-auto">

          <table className="w-full min-w-[950px]">

            <thead>

              <tr className="border-b border-[#EEF1EF] bg-[#FAFBFA]">

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Notification
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Recipient
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Type
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Date
                </th>

                <th className="px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]">
                  Status
                </th>

              </tr>

            </thead>

            <tbody>

              {loading && (
                <tr>

                  <td
                    colSpan="5"
                    className="px-5 py-12 text-center"
                  >

                    <p className="text-[11px] font-semibold text-[#475467]">
                      Loading notifications...
                    </p>

                  </td>

                </tr>
              )}

              {!loading &&
                filteredNotifications.length ===
                  0 && (
                  <tr>

                    <td
                      colSpan="5"
                      className="px-5 py-12 text-center"
                    >

                      <div className="flex flex-col items-center">

                        <Bell
                          size={20}
                          className="text-[#98A2B3]"
                        />

                        <p className="mt-3 text-[11px] font-semibold text-[#475467]">
                          No notifications found
                        </p>

                        <p className="mt-1 text-[10px] text-[#98A2B3]">
                          Try another search keyword.
                        </p>

                      </div>

                    </td>

                  </tr>
                )}

              {!loading &&
                filteredNotifications.map(
                  (notification) => (
                    <tr
                      key={
                        notification.id
                      }
                      className="border-b border-[#EEF1EF] last:border-b-0 transition hover:bg-[#FAFBFA]"
                    >

                      <td className="px-5 py-4">

                        <div className="flex items-start gap-3">

                          <div className="rounded-lg bg-[#EDF8F0] p-2">

                            <Bell
                              size={13}
                              className="text-[#0B6B2D]"
                            />

                          </div>

                          <div>

                            <p className="text-[11px] font-bold text-[#18211D]">
                              {
                                notification.title
                              }
                            </p>

                            <p className="mt-1 max-w-[400px] text-[9px] leading-4 text-[#667085]">
                              {
                                notification.message
                              }
                            </p>

                          </div>

                        </div>

                      </td>

                      <td className="px-5 py-4">

                        <div className="flex items-center gap-2">

                          <User
                            size={13}
                            className="text-[#98A2B3]"
                          />

                          <span className="text-[10px] font-semibold text-[#475467]">
                            {
                              notification.recipient
                            }
                          </span>

                        </div>

                      </td>

                      <td className="px-5 py-4">

                        <span className="inline-flex rounded-full bg-[#F2F4F7] px-3 py-1.5 text-[9px] font-semibold text-[#667085]">
                          {
                            notification.type
                          }
                        </span>

                      </td>

                      <td className="px-5 py-4">

                        <p className="text-[10px] font-medium text-[#475467]">
                          {
                            notification.date
                          }
                        </p>

                      </td>

                      <td className="px-5 py-4">

                        <span
                          className={`inline-flex items-center gap-1.5 rounded-full px-3 py-1.5 text-[10px] font-semibold ${
                            notification.status ===
                            "Unread"
                              ? "bg-[#FFF7E8] text-[#B76E00]"
                              : "bg-[#EDF8F0] text-[#0B6B2D]"
                          }`}
                        >

                          {notification.status ===
                          "Unread" ? (
                            <Clock
                              size={12}
                            />
                          ) : (
                            <CheckCircle
                              size={12}
                            />
                          )}

                          {
                            notification.status
                          }

                        </span>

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

export default Notifications;