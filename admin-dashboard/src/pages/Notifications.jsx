import {
  Send,
  Search,
  CheckCircle,
  Clock,
  Users,
  User,
  Wallet,
  AlertCircle,
  Check,
  ChevronDown,
  X,
} from "lucide-react";

import { useCallback, useEffect, useMemo, useState } from "react";

// ==========================================================
// API
// ==========================================================

const API_BASE_URL = "https://final-year-research-rust.vercel.app/api";

// ==========================================================
// AUTH HELPERS
// ==========================================================

const getToken = () =>
  localStorage.getItem("adminToken") ||
  sessionStorage.getItem("adminToken") ||
  localStorage.getItem("token") ||
  sessionStorage.getItem("token") ||
  "";

const getAuthHeaders = () => {
  const token = getToken();

  return {
    "Content-Type": "application/json",
    ...(token ? { Authorization: `Bearer ${token}` } : {}),
  };
};

// ==========================================================
// FETCH HELPER
// ==========================================================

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
      data.error || data.sqlMessage || data.message || "Request failed"
    );
  }

  return data;
};

// ==========================================================
// HELPERS
// ==========================================================

const formatDate = (value) => {
  if (!value) return "-";

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) {
    return String(value).split("T")[0];
  }

  return date.toLocaleDateString("en-CA");
};

const formatDateTime = (value) => {
  if (!value) return "-";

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

const formatAmount = (value) =>
  Number(value).toLocaleString("en-LK", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  });

const normalizeStatus = (status) => String(status || "pending").toLowerCase();

const extractList = (data, keys = []) => {
  if (Array.isArray(data)) return data;

  for (const key of keys) {
    if (Array.isArray(data?.[key])) return data[key];
  }

  if (Array.isArray(data?.data)) return data.data;

  return [];
};

const TYPE_LABELS = {
  monthly_payment: "Monthly Payment",
  advance_request: "Advance Request",
  collection_update: "Collection Update",
  verification_update: "Verification Update",
  general: "General",
};

// ==========================================================
// STATIC OPTIONS
// ==========================================================

const RECIPIENT_OPTIONS = [
  { value: "all-farmers", label: "All Farmers" },
  { value: "all-collectors", label: "All Collectors" },
  { value: "farmer", label: "Selected Farmer" },
  { value: "collector", label: "Selected Collector" },
];

const NOTIFICATION_TYPE_OPTIONS = [
  { value: "General Announcement", label: "General Announcement" },
  { value: "Monthly Payment Issued", label: "Monthly Payment Issued" },
  { value: "Advance Request Update", label: "Advance Request Update" },
  { value: "Collection Update", label: "Collection Update" },
  { value: "Verification Update", label: "Verification Update" },
];

const MONTH_NAMES = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
];

// All 12 months of the current year
const CURRENT_YEAR = new Date().getFullYear();

const MONTH_OPTIONS = MONTH_NAMES.map((month) => ({
  value: `${month} ${CURRENT_YEAR}`,
  label: `${month} ${CURRENT_YEAR}`,
}));

const DEFAULT_MONTH = `${MONTH_NAMES[new Date().getMonth()]} ${CURRENT_YEAR}`;

// ==========================================================
// SHARED STYLES
// ==========================================================

const thClass =
  "px-5 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]";

const labelClass =
  "mb-1.5 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]";

const tdClass = "px-3 py-3 sm:px-5 sm:py-4";

// ==========================================================
// CUSTOM DROPDOWN (same style as Collectors / Farmers pages)
// ==========================================================

function CustomDropdown({ value, onChange, options, icon: Icon, placeholder }) {
  const [open, setOpen] = useState(false);

  const selected = options.find(
    (option) => String(option.value) === String(value)
  );

  return (
    <div className="relative">
      <button
        type="button"
        onClick={() => setOpen((previous) => !previous)}
        className="h-10 w-full min-w-0 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-4 text-[11px] text-[#18211D] transition hover:border-[#0B6B2D]"
      >
        <div className="flex items-center justify-between gap-3">
          <div className="flex min-w-0 items-center gap-2">
            {Icon && (
              <Icon size={14} className="flex-shrink-0 text-[#98A2B3]" />
            )}

            <span
              className={`truncate ${
                selected ? "" : "text-[#98A2B3]"
              }`}
            >
              {selected?.label || placeholder}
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
            onClick={() => setOpen(false)}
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
                  <span className="truncate">{option.label}</span>

                  {String(value) === String(option.value) && (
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
// COMPONENT
// ==========================================================

function Notifications() {
  // DATA
  const [farmers, setFarmers] = useState([]);
  const [collectors, setCollectors] = useState([]);
  const [advanceRequests, setAdvanceRequests] = useState([]);
  const [notifications, setNotifications] = useState([]);

  // MANUAL SENT ADVANCE NOTIFICATIONS
  const [sentAdvanceNotifications, setSentAdvanceNotifications] = useState(
    new Set()
  );

  // LOADING
  const [loading, setLoading] = useState(true);
  const [sending, setSending] = useState(false);
  const [processingRequest, setProcessingRequest] = useState(false);

  // RECIPIENT
  const [recipientType, setRecipientType] = useState("all-farmers");
  const [selectedRecipient, setSelectedRecipient] = useState("");

  // NOTIFICATION
  const [notificationType, setNotificationType] = useState(
    "Monthly Payment Issued"
  );
  const [paymentMonth, setPaymentMonth] = useState(DEFAULT_MONTH);
  const [title, setTitle] = useState("Monthly Payment Issued");
  const [messageText, setMessageText] = useState(
    `Your ${DEFAULT_MONTH} tea collection payment has been issued. Please check your registered bank account.`
  );

  // SEARCH
  const [search, setSearch] = useState("");

  // GLOBAL MESSAGE
  const [message, setMessage] = useState({ type: "", text: "" });

  // ADVANCE ACTION MODAL
  const [advanceActionModal, setAdvanceActionModal] = useState({
    open: false,
    action: "",
    request: null,
  });

  // SELECTED ADVANCE REQUEST
  const [selectedAdvanceRequestId, setSelectedAdvanceRequestId] =
    useState(null);

  // ========================================================
  // DROPDOWN OPTIONS FOR FARMERS / COLLECTORS
  // ========================================================

  const farmerOptions = useMemo(
    () =>
      farmers.map((farmer) => ({
        value: String(farmer.id),
        label: `${farmer.name} (${farmer.farmerCode || farmer.id})`,
      })),
    [farmers]
  );

  const collectorOptions = useMemo(
    () =>
      collectors.map((collector) => ({
        value: String(collector.id),
        label: `${collector.name} (${collector.id})`,
      })),
    [collectors]
  );

  // ========================================================
  // LOAD ALL DATA
  // ========================================================

  const loadData = useCallback(async () => {
    setLoading(true);

    try {
      const results = await Promise.allSettled([
        fetchJson(`${API_BASE_URL}/advance-requests/admin`),
        // Sent notifications history (farmer_notifications)
        fetchJson(`${API_BASE_URL}/farmer-notifications/admin/history`),
        fetchJson(`${API_BASE_URL}/admin/farmers`),
        fetchJson(`${API_BASE_URL}/admin/collectors`),
      ]);

      // ---------------- ADVANCE REQUESTS ----------------

      if (results[0].status === "fulfilled") {
        const list = extractList(results[0].value, [
          "advance_requests",
          "advanceRequests",
        ]);

        setAdvanceRequests(
          list.map((item) => ({
            id: item.id,
            farmerId: item.farmer_code || item.farmer_id || "",
            farmerInternalId: item.farmer_id || "",
            farmer: item.farmer_name || item.full_name || "Unknown Farmer",
            phone: item.farmer_phone || item.phone_number || item.phone || "",
            nic: item.farmer_nic || item.nic_number || "",
            amount: Number(item.amount) || 0,
            reason: item.reason || "-",
            note: item.note || "",
            date: formatDate(item.created_at),
            createdAt: item.created_at,
            updatedAt: item.updated_at,
            status: normalizeStatus(item.status),
          }))
        );
      } else {
        console.error("Advance requests load error:", results[0].reason);
        setAdvanceRequests([]);
      }

      // ---------------- NOTIFICATION HISTORY ----------------

      if (results[1].status === "fulfilled") {
        const list = extractList(results[1].value, ["notifications"]);

        setNotifications(
          list.map((item) => ({
            id: item.id,
            title: item.title || "Notification",
            message: item.message || "",
            recipient: item.recipient || "Farmer",
            type: TYPE_LABELS[item.type] || item.type || "Notification",
            date: formatDateTime(item.created_at),
            status:
              Number(item.is_read) === 1 || item.is_read === true
                ? "Read"
                : "Unread",
            referenceId: item.reference_id,
          }))
        );
      } else {
        console.error("Notification history load error:", results[1].reason);
        setNotifications([]);
      }

      // ---------------- FARMERS ----------------

      if (results[2].status === "fulfilled") {
        const list = extractList(results[2].value, ["farmers", "data"]);

        setFarmers(
          list
            .map((item) => ({
              id: item.id,
              farmerCode: item.farmer_id || item.farmer_code || "",
              name: item.full_name || item.name || "Unknown Farmer",
              phone: item.phone_number || item.phone || "",
            }))
            .filter(
              (item) =>
                item.id !== undefined && item.id !== null && item.id !== ""
            )
        );
      } else {
        console.error("Farmers load error:", results[2].reason);
        setFarmers([]);
      }

      // ---------------- COLLECTORS ----------------

      if (results[3].status === "fulfilled") {
        const list = extractList(results[3].value, ["collectors", "data"]);

        setCollectors(
          list
            .map((item) => ({
              id: item.collector_id || item.id,
              name: item.full_name || item.name || "Unknown Collector",
              phone: item.phone_number || item.phone || "",
            }))
            .filter(
              (item) =>
                item.id !== undefined && item.id !== null && item.id !== ""
            )
        );
      } else {
        console.error("Collectors load error:", results[3].reason);
        setCollectors([]);
      }
    } catch (error) {
      console.error("Notifications load error:", error);

      setMessage({
        type: "error",
        text: error.message || "Failed to load notification data.",
      });
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  // ========================================================
  // BACKEND NOTIFICATION TYPE
  // ========================================================

  const getBackendNotificationType = () => {
    switch (notificationType) {
      case "Monthly Payment Issued":
        return "monthly_payment";
      case "Advance Request Update":
        return "advance_request";
      case "Collection Update":
        return "collection_update";
      case "Verification Update":
        return "verification_update";
      default:
        return "general";
    }
  };

  // ========================================================
  // RECIPIENT TYPE CHANGE
  // ========================================================

  const handleRecipientTypeChange = (value) => {
    setRecipientType(value);
    setSelectedRecipient("");
    setSelectedAdvanceRequestId(null);
  };

  // ========================================================
  // NOTIFICATION TYPE CHANGE
  // ========================================================

  const handleNotificationTypeChange = (value) => {
    setNotificationType(value);

    if (value === "Monthly Payment Issued") {
      setTitle("Monthly Payment Issued");
      setMessageText(
        `Your ${paymentMonth} tea collection payment has been issued. Please check your registered bank account.`
      );
      return;
    }

    if (value === "Advance Request Update") {
      setTitle("Advance Request Update");
      setMessageText(
        "Your advance request has been reviewed. Please check your request status."
      );
      return;
    }

    if (value === "Collection Update") {
      setTitle("Collection Update");
      setMessageText("Your tea collection information has been updated.");
      return;
    }

    if (value === "Verification Update") {
      setTitle("Verification Update");
      setMessageText(
        "Your farmer verification information has been updated."
      );
      return;
    }

    setTitle("General Announcement");
    setMessageText("");
  };

  // ========================================================
  // MONTH CHANGE
  // ========================================================

  const handleMonthChange = (value) => {
    setPaymentMonth(value);

    if (notificationType === "Monthly Payment Issued") {
      setTitle("Monthly Payment Issued");
      setMessageText(
        `Your ${value} tea collection payment has been issued. Please check your registered bank account.`
      );
    }
  };

  // ========================================================
  // RECIPIENT NAME
  // ========================================================

  const getRecipientName = () => {
    if (recipientType === "all-farmers") {
      return `All Farmers (${farmers.length})`;
    }

    if (recipientType === "all-collectors") {
      return `All Collectors (${collectors.length})`;
    }

    if (recipientType === "farmer") {
      const farmer = farmers.find(
        (item) => String(item.id) === String(selectedRecipient)
      );
      return farmer?.name || "Select Farmer";
    }

    if (recipientType === "collector") {
      const collector = collectors.find(
        (item) => String(item.id) === String(selectedRecipient)
      );
      return collector?.name || "Select Collector";
    }

    return "Select recipient";
  };

  // ========================================================
  // NOTIFY FARMER FROM ADVANCE REQUEST
  // ========================================================

  const handleNotifyAdvance = (request) => {
    setSelectedAdvanceRequestId(request.id);
    setRecipientType("farmer");

    let farmer = farmers.find(
      (item) => String(item.id) === String(request.farmerInternalId)
    );

    if (!farmer) {
      farmer = farmers.find(
        (item) => String(item.farmerCode) === String(request.farmerId)
      );
    }

    setSelectedRecipient(
      farmer ? String(farmer.id) : String(request.farmerInternalId || "")
    );

    setNotificationType("Advance Request Update");
    setTitle("Advance Request Update");

    const amount = formatAmount(request.amount);
    const status = normalizeStatus(request.status);

    if (status === "approved") {
      setMessageText(
        `Your advance request of LKR ${amount} has been approved by the admin.`
      );
    } else if (status === "rejected") {
      setMessageText(
        `Your advance request of LKR ${amount} has been rejected by the admin.`
      );
    } else {
      setMessageText(
        `Your advance request of LKR ${amount} is currently pending review.`
      );
    }

    setMessage({ type: "", text: "" });

    setTimeout(() => {
      document
        .getElementById("send-notification-section")
        ?.scrollIntoView({ behavior: "smooth", block: "start" });
    }, 100);
  };

  // ========================================================
  // SEND NOTIFICATION (single farmer OR all farmers)
  // ========================================================

  const handleSendNotification = async (event) => {
    event.preventDefault();

    setMessage({ type: "", text: "" });

    // ---------------- VALIDATION ----------------

    if (!title.trim()) {
      setMessage({ type: "error", text: "Notification title is required." });
      return;
    }

    if (!messageText.trim()) {
      setMessage({ type: "error", text: "Notification message is required." });
      return;
    }

    if (recipientType === "farmer" && !selectedRecipient) {
      setMessage({ type: "error", text: "Please select a farmer." });
      return;
    }

    if (recipientType === "collector" && !selectedRecipient) {
      setMessage({ type: "error", text: "Please select a collector." });
      return;
    }

    // Collectors are not supported by the backend yet
    if (recipientType === "all-collectors" || recipientType === "collector") {
      setMessage({
        type: "error",
        text: "Collector notifications are not supported yet.",
      });
      return;
    }

    const isAllFarmers = recipientType === "all-farmers";

    if (isAllFarmers) {
      if (farmers.length === 0) {
        setMessage({ type: "error", text: "No farmers found to notify." });
        return;
      }

      const confirmed = window.confirm(
        `Send this notification to all ${farmers.length} farmers?`
      );

      if (!confirmed) return;
    }

    try {
      setSending(true);

      // IMPORTANT: do NOT send reference_id
      // (farmer_notifications table does not have that column)

      const endpoint = isAllFarmers
        ? `${API_BASE_URL}/farmer-notifications/admin/send-all`
        : `${API_BASE_URL}/farmer-notifications/admin/send`;

      const payload = {
        title: title.trim(),
        message: messageText.trim(),
        type: getBackendNotificationType(),
        ...(isAllFarmers ? {} : { farmer_id: Number(selectedRecipient) }),
      };

      const response = await fetchJson(endpoint, {
        method: "POST",
        body: JSON.stringify(payload),
      });

      // Mark manual advance notification as sent
      if (
        notificationType === "Advance Request Update" &&
        selectedAdvanceRequestId
      ) {
        setSentAdvanceNotifications((previous) => {
          const updated = new Set(previous);
          updated.add(String(selectedAdvanceRequestId));
          return updated;
        });
      }

      setMessage({
        type: "success",
        text: response?.message || "Notification sent successfully.",
      });

      // Reset form
      setSelectedRecipient("");
      setSelectedAdvanceRequestId(null);
      setRecipientType("all-farmers");
      setNotificationType("General Announcement");
      setTitle("General Announcement");
      setMessageText("");

      // Refresh history
      await loadData();
    } catch (error) {
      console.error("Send notification error:", error);

      setMessage({
        type: "error",
        text: error.message || "Failed to send notification.",
      });
    } finally {
      setSending(false);
    }
  };

  // ========================================================
  // APPROVE / REJECT MODAL
  // ========================================================

  const openAdvanceActionModal = (request, action) => {
    setAdvanceActionModal({ open: true, action, request });
  };

  const closeAdvanceActionModal = () => {
    if (processingRequest) return;

    setAdvanceActionModal({ open: false, action: "", request: null });
  };

  const handleAdvanceAction = async () => {
    const request = advanceActionModal.request;
    const action = advanceActionModal.action;

    if (!request?.id) return;
    if (action !== "approve" && action !== "reject") return;

    try {
      setProcessingRequest(true);
      setMessage({ type: "", text: "" });

      const response = await fetchJson(
        `${API_BASE_URL}/advance-requests/admin/${request.id}/${action}`,
        { method: "PATCH" }
      );

      setAdvanceActionModal({ open: false, action: "", request: null });

      setMessage({
        type: "success",
        text:
          response?.message ||
          `Advance request ${
            action === "approve" ? "approved" : "rejected"
          } successfully.`,
      });

      // Backend automatically creates the farmer notification
      await loadData();
    } catch (error) {
      console.error("Advance action error:", error);

      setMessage({
        type: "error",
        text: error.message || `Failed to ${action} advance request.`,
      });
    } finally {
      setProcessingRequest(false);
    }
  };

  // ========================================================
  // FILTER NOTIFICATIONS
  // ========================================================

  const filteredNotifications = useMemo(() => {
    const keyword = search.trim().toLowerCase();

    if (!keyword) return notifications;

    return notifications.filter((notification) =>
      [
        notification.title,
        notification.message,
        notification.recipient,
        notification.type,
      ].some((field) =>
        String(field || "")
          .toLowerCase()
          .includes(keyword)
      )
    );
  }, [notifications, search]);

  // ========================================================
  // COUNTS
  // ========================================================

  const pendingAdvanceCount = advanceRequests.filter(
    (item) => normalizeStatus(item.status) === "pending"
  ).length;

  const notificationCount = notifications.length;

  // ========================================================
  // RENDER
  // ========================================================

  return (
    <div className="w-full min-w-0 space-y-0 overflow-x-hidden">
      {/* GLOBAL MESSAGE */}

      {message.text && (
        <div
          className={`mb-4 flex min-w-0 items-start gap-2 rounded-xl border p-3 sm:mb-5 sm:gap-3 sm:p-4 ${
            message.type === "success"
              ? "border-[#BFE0C7] bg-[#EDF8F0] text-[#0B6B2D]"
              : "border-[#F5C2BE] bg-[#FFF5F4] text-[#D92D20]"
          }`}
        >
          {message.type === "success" ? (
            <CheckCircle size={16} className="mt-0.5 shrink-0" />
          ) : (
            <AlertCircle size={16} className="mt-0.5 shrink-0" />
          )}

          <p className="text-[10px] font-semibold leading-5">
            {message.text}
          </p>

          <button
            type="button"
            onClick={() => setMessage({ type: "", text: "" })}
            className="ml-auto rounded-lg p-1 transition hover:bg-black/5"
          >
            <X size={14} />
          </button>
        </div>
      )}

      {/* SUMMARY */}

      <div className="mb-4 grid grid-cols-1 gap-3 sm:mb-5 sm:grid-cols-2 sm:gap-4 xl:grid-cols-3">
        <div className="min-w-0 rounded-2xl border border-[#E7ECE9] bg-white p-3 shadow-[0_1px_3px_rgba(16,24,40,0.03)] sm:p-4">
          <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
            Pending Advance Requests
          </p>

          <div className="mt-1 flex items-center justify-between">
            <p className="text-[20px] font-bold text-[#18211D]">
              {pendingAdvanceCount}
            </p>

            <div className="rounded-xl bg-[#FFF7E8] p-2.5">
              <Clock size={17} className="text-[#B76E00]" />
            </div>
          </div>
        </div>

        <div className="min-w-0 rounded-2xl border border-[#E7ECE9] bg-white p-3 shadow-[0_1px_3px_rgba(16,24,40,0.03)] sm:p-4">
          <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
            Sent Notifications
          </p>

          <div className="mt-1 flex items-center justify-between">
            <p className="text-[20px] font-bold text-[#18211D]">
              {notificationCount}
            </p>

            <div className="rounded-xl bg-[#EDF8F0] p-2.5">
              <Send size={17} className="text-[#0B6B2D]" />
            </div>
          </div>
        </div>

        <div className="min-w-0 rounded-2xl border border-[#E7ECE9] bg-white p-3 shadow-[0_1px_3px_rgba(16,24,40,0.03)] sm:p-4">
          <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
            Registered Recipients
          </p>

          <div className="mt-1 flex items-center justify-between">
            <p className="text-[20px] font-bold text-[#18211D]">
              {farmers.length + collectors.length}
            </p>

            <div className="rounded-xl bg-[#F2F4F7] p-2.5">
              <Users size={17} className="text-[#667085]" />
            </div>
          </div>
        </div>
      </div>

      {/* ADVANCE REQUESTS */}

      <div className="mb-4 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)] sm:mb-5">
        <div className="flex flex-col gap-3 border-b border-[#EEF1EF] px-3 py-3 sm:px-5 sm:py-4 md:flex-row md:items-center md:justify-between">
          <div>
            <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
              Advance Management
            </p>

            <h2 className="mt-1 text-[15px] font-bold text-[#18211D]">
              Advance Requests
            </h2>

            <p className="mt-1 text-[10px] text-[#667085]">
              Review farmer advance requests and notify farmers about the
              request status.
            </p>
          </div>

          <div className="flex h-9 items-center gap-2 rounded-xl bg-[#F8FAF8] px-3">
            <Wallet size={14} className="text-[#0B6B2D]" />

            <span className="min-w-0 break-words text-[10px] font-semibold text-[#475467]">
              {pendingAdvanceCount} Pending
            </span>
          </div>
        </div>

        <div className="w-full overflow-x-auto overscroll-x-contain">
          <table className="w-full min-w-[760px]">
            <thead>
              <tr className="border-b border-[#EEF1EF] bg-[#FAFBFA]">
                <th className={thClass}>Farmer</th>
                <th className={thClass}>Amount</th>
                <th className={thClass}>Reason</th>
                <th className={thClass}>Date</th>
                <th className={thClass}>Status</th>
                <th className={`${thClass} !text-right`}>Action</th>
              </tr>
            </thead>

            <tbody>
              {loading && (
                <tr>
                  <td colSpan="6" className="px-5 py-12 text-center">
                    <p className="text-[11px] font-semibold text-[#475467]">
                      Loading advance requests...
                    </p>
                  </td>
                </tr>
              )}

              {!loading && advanceRequests.length === 0 && (
                <tr>
                  <td colSpan="6" className="px-5 py-12 text-center">
                    <div className="flex flex-col items-center">
                      <Wallet size={20} className="text-[#98A2B3]" />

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
                advanceRequests.map((request) => {
                  const status = normalizeStatus(request.status);
                  const isSent = sentAdvanceNotifications.has(
                    String(request.id)
                  );

                  return (
                    <tr
                      key={request.id}
                      className="border-b border-[#EEF1EF] transition last:border-b-0 hover:bg-[#FAFBFA]"
                    >
                      {/* FARMER */}
                      <td className={tdClass}>
                        <p className="break-words text-[11px] font-bold text-[#18211D]">
                          {request.farmer}
                        </p>

                        <p className="mt-1 text-[9px] text-[#98A2B3]">
                          {request.farmerId}
                        </p>
                      </td>

                      {/* AMOUNT */}
                      <td className={tdClass}>
                        <p className="whitespace-nowrap text-[10px] font-semibold text-[#18211D]">
                          LKR {formatAmount(request.amount)}
                        </p>
                      </td>

                      {/* REASON */}
                      <td className={tdClass}>
                        <p className="max-w-[220px] break-words text-[10px] font-medium text-[#475467]">
                          {request.reason}
                        </p>
                      </td>

                      {/* DATE */}
                      <td className={tdClass}>
                        <p className="break-words text-[10px] font-medium text-[#475467]">
                          {request.date}
                        </p>
                      </td>

                      {/* STATUS */}
                      <td className={tdClass}>
                        {status === "pending" && (
                          <button
                            type="button"
                            onClick={() =>
                              openAdvanceActionModal(request, "approve")
                            }
                            title="Review pending request"
                            className="inline-flex items-center gap-1.5 rounded-full bg-[#FFF7E8] px-3 py-1.5 text-[10px] font-semibold text-[#B76E00] transition hover:bg-[#FFEFCF]"
                          >
                            <Clock size={12} />
                            Pending
                          </button>
                        )}

                        {status === "approved" && (
                          <span className="inline-flex items-center gap-1.5 rounded-full bg-[#EDF8F0] px-3 py-1.5 text-[10px] font-semibold text-[#0B6B2D]">
                            <CheckCircle size={12} />
                            Approved
                          </span>
                        )}

                        {status === "rejected" && (
                          <span className="inline-flex items-center gap-1.5 rounded-full bg-[#FFF5F4] px-3 py-1.5 text-[10px] font-semibold text-[#D92D20]">
                            <AlertCircle size={12} />
                            Rejected
                          </span>
                        )}
                      </td>

                      {/* ACTION */}
                      <td className="px-5 py-4 text-right">
                        <div className="flex items-center justify-end gap-2">
                          {status === "pending" && (
                            <>
                              <button
                                type="button"
                                onClick={() =>
                                  openAdvanceActionModal(request, "approve")
                                }
                                title="Approve advance request"
                                className="inline-flex h-8 w-8 items-center justify-center rounded-lg bg-[#EDF8F0] text-[#0B6B2D] ring-1 ring-[#BFE0C7] transition hover:bg-[#DFF3E4]"
                              >
                                <Check size={15} strokeWidth={2.5} />
                              </button>

                              <button
                                type="button"
                                onClick={() =>
                                  openAdvanceActionModal(request, "reject")
                                }
                                title="Reject advance request"
                                className="inline-flex h-8 w-8 items-center justify-center rounded-lg bg-[#FFF5F4] text-[#D92D20] ring-1 ring-[#F5C2BE] transition hover:bg-[#FFE8E6]"
                              >
                                <X size={15} strokeWidth={2.5} />
                              </button>
                            </>
                          )}

                          {/* NOTIFY */}
                          <button
                            type="button"
                            onClick={() => handleNotifyAdvance(request)}
                            title={
                              isSent
                                ? "Send notification again"
                                : "Notify Farmer"
                            }
                            className={`group inline-flex h-9 w-9 items-center justify-center rounded-xl transition ${
                              isSent
                                ? "bg-[#EDF8F0] text-[#0B6B2D] ring-1 ring-[#BFE0C7] hover:bg-[#DFF3E4]"
                                : "bg-[#F2F4F7] text-[#667085] ring-1 ring-[#E4E7EC] hover:bg-[#EDF8F0] hover:text-[#0B6B2D] hover:ring-[#BFE0C7]"
                            }`}
                          >
                            {isSent ? (
                              <div className="relative">
                                <Send size={17} strokeWidth={2} />

                                <span className="absolute -bottom-1 -right-1 flex h-3.5 w-3.5 items-center justify-center rounded-full bg-[#0B6B2D] text-white">
                                  <Check size={9} strokeWidth={3} />
                                </span>
                              </div>
                            ) : (
                              <Send size={17} strokeWidth={2} />
                            )}
                          </button>
                        </div>
                      </td>
                    </tr>
                  );
                })}
            </tbody>
          </table>
        </div>
      </div>

      {/* SEND NOTIFICATION */}

      <div
        id="send-notification-section"
        className="mb-5 scroll-mt-5 rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]"
      >
        <div className="border-b border-[#EEF1EF] px-5 py-4">
          <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
            Notification Management
          </p>

          <h2 className="mt-1 text-[15px] font-bold text-[#18211D]">
            Send Notification
          </h2>

          <p className="mt-1 text-[10px] text-[#667085]">
            Send payment updates, advance updates and other notifications to
            farmers. Collector notifications are coming soon.
          </p>
        </div>

        <form onSubmit={handleSendNotification} className="p-3 sm:p-5">
          <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
            {/* RECIPIENT */}
            <div>
              <label className={labelClass}>Recipient</label>

              <CustomDropdown
                value={recipientType}
                onChange={handleRecipientTypeChange}
                options={RECIPIENT_OPTIONS}
                icon={Users}
                placeholder="Select recipient type"
              />
            </div>

            {/* SELECTED RECIPIENT */}
            {(recipientType === "farmer" || recipientType === "collector") && (
              <div>
                <label className={labelClass}>
                  Select {recipientType === "farmer" ? "Farmer" : "Collector"}
                </label>

                <CustomDropdown
                  value={selectedRecipient}
                  onChange={(value) => {
                    setSelectedRecipient(value);

                    if (recipientType === "farmer") {
                      setSelectedAdvanceRequestId(null);
                    }
                  }}
                  options={
                    recipientType === "farmer"
                      ? farmerOptions
                      : collectorOptions
                  }
                  icon={User}
                  placeholder={
                    recipientType === "farmer"
                      ? "Select farmer"
                      : "Select collector"
                  }
                />
              </div>
            )}

            {/* NOTIFICATION TYPE */}
            <div>
              <label className={labelClass}>Notification Type</label>

              <CustomDropdown
                value={notificationType}
                onChange={handleNotificationTypeChange}
                options={NOTIFICATION_TYPE_OPTIONS}
                icon={Send}
                placeholder="Select notification type"
              />
            </div>

            {/* PAYMENT MONTH */}
            {notificationType === "Monthly Payment Issued" && (
              <div>
                <label className={labelClass}>Payment Month</label>

                <CustomDropdown
                  value={paymentMonth}
                  onChange={handleMonthChange}
                  options={MONTH_OPTIONS}
                  icon={Clock}
                  placeholder="Select month"
                />
              </div>
            )}

            {/* TITLE */}
            <div className="md:col-span-2">
              <label className={labelClass}>Notification Title</label>

              <input
                type="text"
                value={title}
                onChange={(event) => setTitle(event.target.value)}
                placeholder="Enter notification title"
                className="box-border h-10 w-full min-w-0 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-4 text-[11px] text-[#18211D] outline-none transition placeholder:text-[#98A2B3] focus:border-[#0B6B2D]"
              />
            </div>

            {/* MESSAGE */}
            <div className="md:col-span-2">
              <label className={labelClass}>Message</label>

              <textarea
                rows="4"
                value={messageText}
                onChange={(event) => setMessageText(event.target.value)}
                placeholder="Enter notification message"
                className="box-border w-full min-w-0 resize-none rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-4 py-3 text-[11px] text-[#18211D] outline-none transition placeholder:text-[#98A2B3] focus:border-[#0B6B2D]"
              />
            </div>
          </div>

          {/* MONTHLY PAYMENT INFO */}
          {notificationType === "Monthly Payment Issued" && (
            <div className="mt-4 flex min-w-0 gap-3 rounded-xl border border-[#D9E9DD] bg-[#F5FAF6] p-3 sm:p-4">
              <AlertCircle
                size={15}
                className="mt-0.5 shrink-0 text-[#0B6B2D]"
              />

              <div>
                <p className="break-words text-[10px] font-bold text-[#18211D]">
                  Monthly Payment Notification
                </p>

                <p className="mt-1 text-[9px] leading-4 text-[#667085]">
                  This notification informs the selected recipient that the
                  monthly tea collection payment has been issued.
                </p>
              </div>
            </div>
          )}

          {/* ADVANCE INFO */}
          {notificationType === "Advance Request Update" &&
            selectedAdvanceRequestId && (
              <div className="mt-4 flex min-w-0 gap-3 rounded-xl border border-[#D9E9DD] bg-[#F5FAF6] p-3 sm:p-4">
                <Wallet
                  size={15}
                  className="mt-0.5 shrink-0 text-[#0B6B2D]"
                />

                <div>
                  <p className="break-words text-[10px] font-bold text-[#18211D]">
                    Advance Request Update
                  </p>

                  <p className="mt-1 text-[9px] leading-4 text-[#667085]">
                    This notification is being sent to the farmer related to
                    the selected advance request.
                  </p>
                </div>
              </div>
            )}

          {/* AUDIENCE */}
          <div className="mt-4 min-w-0 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] p-3 sm:p-4">
            <div className="flex items-center gap-3">
              <div className="rounded-lg bg-white p-2">
                <Users size={14} className="text-[#0B6B2D]" />
              </div>

              <div>
                <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
                  Notification Audience
                </p>

                <p className="mt-1 text-[11px] font-bold text-[#18211D]">
                  {getRecipientName()}
                </p>
              </div>
            </div>
          </div>

          {/* SEND BUTTON */}
          <div className="mt-5 flex w-full justify-stretch sm:justify-end">
            <button
              type="submit"
              disabled={sending}
              className={`inline-flex h-10 w-full items-center justify-center gap-2 rounded-xl px-4 text-[10px] font-bold text-white transition sm:h-9 sm:w-auto sm:px-5 ${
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
                  <Send size={13} />
                  Send Notification
                </>
              )}
            </button>
          </div>
        </form>
      </div>

      {/* NOTIFICATION HISTORY */}

      <div className="overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="flex flex-col gap-3 border-b border-[#EEF1EF] px-3 py-3 sm:px-5 sm:py-4 md:flex-row md:items-center md:justify-between">
          <div>
            <p className="text-[9px] font-medium uppercase tracking-[0.05em] text-[#98A2B3]">
              Communication Records
            </p>

            <h2 className="mt-1 text-[15px] font-bold text-[#18211D]">
              Notification History
            </h2>

            <p className="mt-1 text-[10px] text-[#667085]">
              Previously sent notifications and communication records.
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
              onChange={(event) => setSearch(event.target.value)}
              className="h-9 w-full rounded-xl border border-[#E7ECE9] bg-white pl-9 pr-3 text-[10px] text-[#475467] outline-none transition placeholder:text-[#98A2B3] focus:border-[#0B6B2D] focus:ring-2 focus:ring-[#EAF5ED]"
            />
          </div>
        </div>

        <div className="w-full overflow-x-auto overscroll-x-contain">
          <table className="w-full min-w-[760px]">
            <thead>
              <tr className="border-b border-[#EEF1EF] bg-[#FAFBFA]">
                <th className={thClass}>Notification</th>
                <th className={thClass}>Recipient</th>
                <th className={thClass}>Type</th>
                <th className={thClass}>Date</th>
                <th className={thClass}>Status</th>
              </tr>
            </thead>

            <tbody>
              {loading && (
                <tr>
                  <td colSpan="5" className="px-5 py-12 text-center">
                    <p className="text-[11px] font-semibold text-[#475467]">
                      Loading notifications...
                    </p>
                  </td>
                </tr>
              )}

              {!loading && filteredNotifications.length === 0 && (
                <tr>
                  <td colSpan="5" className="px-5 py-12 text-center">
                    <div className="flex flex-col items-center">
                      <div className="rounded-xl bg-[#EDF8F0] p-2.5">
                        <Send size={20} className="text-[#98A2B3]" />
                      </div>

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
                filteredNotifications.map((notification) => (
                  <tr
                    key={notification.id}
                    className="border-b border-[#EEF1EF] transition last:border-b-0 hover:bg-[#FAFBFA]"
                  >
                    {/* NOTIFICATION */}
                    <td className={tdClass}>
                      <div className="flex items-start gap-3">
                        <div className="rounded-lg bg-[#EDF8F0] p-2">
                          <Send size={13} className="text-[#0B6B2D]" />
                        </div>

                        <div>
                          <p className="break-words text-[11px] font-bold text-[#18211D]">
                            {notification.title}
                          </p>

                          <p className="mt-1 max-w-[400px] break-words text-[9px] leading-4 text-[#667085]">
                            {notification.message}
                          </p>
                        </div>
                      </div>
                    </td>

                    {/* RECIPIENT */}
                    <td className={tdClass}>
                      <div className="flex items-center gap-2">
                        <User size={13} className="text-[#98A2B3]" />

                        <span className="min-w-0 break-words text-[10px] font-semibold text-[#475467]">
                          {notification.recipient}
                        </span>
                      </div>
                    </td>

                    {/* TYPE */}
                    <td className={tdClass}>
                      <span className="inline-flex rounded-full bg-[#F2F4F7] px-3 py-1.5 text-[9px] font-semibold text-[#667085]">
                        {notification.type}
                      </span>
                    </td>

                    {/* DATE */}
                    <td className={tdClass}>
                      <p className="break-words text-[10px] font-medium text-[#475467]">
                        {notification.date}
                      </p>
                    </td>

                    {/* STATUS */}
                    <td className={tdClass}>
                      <span
                        className={`inline-flex items-center gap-1.5 rounded-full px-3 py-1.5 text-[10px] font-semibold ${
                          notification.status === "Unread"
                            ? "bg-[#FFF7E8] text-[#B76E00]"
                            : "bg-[#EDF8F0] text-[#0B6B2D]"
                        }`}
                      >
                        {notification.status === "Unread" ? (
                          <Clock size={12} />
                        ) : (
                          <CheckCircle size={12} />
                        )}

                        {notification.status}
                      </span>
                    </td>
                  </tr>
                ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* APPROVE / REJECT MODAL */}

      {advanceActionModal.open && advanceActionModal.request && (
        <div className="fixed inset-0 z-[9999] flex items-end justify-center bg-black/40 px-0 pb-0 backdrop-blur-[2px] sm:items-center sm:px-4 sm:py-4">
          <div className="max-h-[92vh] w-full max-w-[420px] overflow-y-auto rounded-t-2xl border border-[#E7ECE9] bg-white shadow-[0_20px_60px_rgba(16,24,40,0.18)] sm:max-h-[90vh] sm:rounded-2xl">
            {/* HEADER */}
            <div className="flex items-start justify-between gap-3 border-b border-[#EEF1EF] px-4 py-3 sm:px-5 sm:py-4">
              <div>
                <p className="text-[9px] font-semibold uppercase tracking-[0.05em] text-[#98A2B3]">
                  Advance Management
                </p>

                <h3 className="mt-1 text-[15px] font-bold text-[#18211D]">
                  {advanceActionModal.action === "approve"
                    ? "Approve Advance Request"
                    : "Reject Advance Request"}
                </h3>
              </div>

              <button
                type="button"
                onClick={closeAdvanceActionModal}
                disabled={processingRequest}
                className="rounded-lg p-1.5 text-[#98A2B3] transition hover:bg-[#F2F4F7] hover:text-[#475467]"
              >
                <X size={16} />
              </button>
            </div>

            {/* BODY */}
            <div className="px-4 py-4 sm:px-5 sm:py-5">
              <div className="rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] p-4">
                <div className="flex items-center justify-between">
                  <div>
                    <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
                      Farmer
                    </p>

                    <p className="mt-1 text-[11px] font-bold text-[#18211D]">
                      {advanceActionModal.request.farmer}
                    </p>
                  </div>

                  <div className="text-right">
                    <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
                      Amount
                    </p>

                    <p className="mt-1 text-[12px] font-bold text-[#0B6B2D]">
                      LKR {formatAmount(advanceActionModal.request.amount)}
                    </p>
                  </div>
                </div>

                <div className="mt-4 border-t border-[#E7ECE9] pt-3">
                  <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
                    Reason
                  </p>

                  <p className="mt-1 text-[10px] font-medium leading-5 text-[#475467]">
                    {advanceActionModal.request.reason}
                  </p>
                </div>

                {advanceActionModal.request.note && (
                  <div className="mt-4 border-t border-[#E7ECE9] pt-3">
                    <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
                      Note
                    </p>

                    <p className="mt-1 text-[10px] font-medium leading-5 text-[#475467]">
                      {advanceActionModal.request.note}
                    </p>
                  </div>
                )}
              </div>

              <div
                className={`mt-4 flex gap-3 rounded-xl border p-4 ${
                  advanceActionModal.action === "approve"
                    ? "border-[#BFE0C7] bg-[#F5FAF6]"
                    : "border-[#F5C2BE] bg-[#FFF8F7]"
                }`}
              >
                {advanceActionModal.action === "approve" ? (
                  <CheckCircle
                    size={16}
                    className="mt-0.5 shrink-0 text-[#0B6B2D]"
                  />
                ) : (
                  <AlertCircle
                    size={16}
                    className="mt-0.5 shrink-0 text-[#D92D20]"
                  />
                )}

                <p className="break-words text-[10px] font-medium leading-5 text-[#475467]">
                  {advanceActionModal.action === "approve"
                    ? "This will approve the request and automatically notify the farmer."
                    : "This will reject the request and automatically notify the farmer."}
                </p>
              </div>
            </div>

            {/* ACTIONS */}
            <div className="flex flex-col-reverse gap-2 border-t border-[#EEF1EF] px-4 py-3 sm:flex-row sm:justify-end sm:px-5 sm:py-4">
              <button
                type="button"
                onClick={closeAdvanceActionModal}
                disabled={processingRequest}
                className="h-10 w-full rounded-xl border border-[#E4E7EC] bg-white px-4 text-[10px] font-bold text-[#475467] transition hover:bg-[#F8FAF8] disabled:cursor-not-allowed disabled:opacity-50 sm:h-9 sm:w-auto"
              >
                Cancel
              </button>

              <button
                type="button"
                onClick={handleAdvanceAction}
                disabled={processingRequest}
                className={`inline-flex h-10 w-full items-center justify-center gap-2 rounded-xl px-4 text-[10px] font-bold text-white transition disabled:cursor-not-allowed disabled:bg-[#98A2B3] sm:h-9 sm:w-auto ${
                  advanceActionModal.action === "approve"
                    ? "bg-[#0B6B2D] hover:bg-[#095A26]"
                    : "bg-[#D92D20] hover:bg-[#B42318]"
                }`}
              >
                {processingRequest ? (
                  <>
                    <span className="h-3 w-3 animate-spin rounded-full border-2 border-white border-t-transparent" />
                    Processing...
                  </>
                ) : advanceActionModal.action === "approve" ? (
                  <>
                    <Check size={13} />
                    Approve
                  </>
                ) : (
                  <>
                    <X size={13} />
                    Reject
                  </>
                )}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

export default Notifications;