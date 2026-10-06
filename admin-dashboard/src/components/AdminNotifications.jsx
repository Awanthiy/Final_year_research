import { useEffect, useRef, useState } from "react";
import { createPortal } from "react-dom";

import {
  Bell,
  CheckCheck,
  Clock3,
  AlertCircle,
  CheckCircle2,
  Info,
  Trash2,
  X,
  UserPlus,
  PackagePlus,
  RefreshCw,
} from "lucide-react";

const API_BASE_URL = "https://final-year-research-rust.vercel.app";

const AdminNotifications = ({ onClose }) => {
  const [notifications, setNotifications] = useState([]);
  const [unreadCount, setUnreadCount] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [actionLoading, setActionLoading] = useState(false);

  const dropdownRef = useRef(null);

  // ==========================================================
  // TOKEN + HEADERS
  // ==========================================================

  const getToken = () =>
    localStorage.getItem("adminToken") ||
    sessionStorage.getItem("adminToken") ||
    localStorage.getItem("token") ||
    sessionStorage.getItem("token");

  const getHeaders = () => ({
    Authorization: `Bearer ${getToken()}`,
    "Content-Type": "application/json",
  });

  // ==========================================================
  // LOAD NOTIFICATIONS
  // ==========================================================

  const loadNotifications = async () => {
    try {
      setLoading(true);
      setError("");

      const token = getToken();

      if (!token) {
        setNotifications([]);
        setUnreadCount(0);
        setError("Admin login token not found. Please login again.");
        return;
      }

      const response = await fetch(`${API_BASE_URL}/api/admin-notifications`, {
        method: "GET",
        headers: getHeaders(),
      });

      const data = await response.json();

      if (!response.ok) {
        throw new Error(data.message || "Failed to load notifications");
      }

      if (data.success) {
        setNotifications(data.notifications || []);
        setUnreadCount(Number(data.unread_count || 0));
      } else {
        setNotifications([]);
        setUnreadCount(0);
      }
    } catch (err) {
      console.error("Notification loading error:", err);
      setNotifications([]);
      setUnreadCount(0);
      setError(err.message || "Could not load notifications");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadNotifications();
  }, []);

  // ==========================================================
  // CLOSE WHEN CLICKING OUTSIDE
  // (bell button has data-notification-toggle so tapping the
  //  bell doesn't close + reopen the panel)
  // ==========================================================

  useEffect(() => {
    const handleClickOutside = (event) => {
      if (event.target.closest?.("[data-notification-toggle]")) return;

      if (dropdownRef.current && !dropdownRef.current.contains(event.target)) {
        onClose();
      }
    };

    document.addEventListener("mousedown", handleClickOutside);
    document.addEventListener("touchstart", handleClickOutside);

    return () => {
      document.removeEventListener("mousedown", handleClickOutside);
      document.removeEventListener("touchstart", handleClickOutside);
    };
  }, [onClose]);

  // ==========================================================
  // HELPERS
  // ==========================================================

  const formatDate = (dateValue) => {
    if (!dateValue) return "";

    const date = new Date(dateValue);
    if (Number.isNaN(date.getTime())) return "";

    return date.toLocaleString("en-US", {
      month: "short",
      day: "numeric",
      hour: "numeric",
      minute: "2-digit",
    });
  };

  const getNotificationIcon = (type) => {
    switch (type) {
      case "new_farmer":
        return <UserPlus size={17} className="text-[#2563EB]" />;
      case "new_collection":
        return <PackagePlus size={17} className="text-[#0B6B2D]" />;
      case "success":
        return <CheckCircle2 size={17} className="text-[#0B6B2D]" />;
      case "warning":
        return <AlertCircle size={17} className="text-[#D97706]" />;
      case "info":
        return <Info size={17} className="text-[#2563EB]" />;
      default:
        return <Bell size={17} className="text-[#0B6B2D]" />;
    }
  };

  // ==========================================================
  // ACTIONS
  // ==========================================================

  const markAsRead = async (notificationId) => {
    try {
      if (!getToken()) return;

      const response = await fetch(
        `${API_BASE_URL}/api/admin-notifications/${notificationId}/read`,
        { method: "PATCH", headers: getHeaders() }
      );

      const data = await response.json();

      if (!response.ok) {
        throw new Error(data.message || "Failed to mark notification as read");
      }

      setNotifications((prev) =>
        prev.map((n) => (n.id === notificationId ? { ...n, is_read: 1 } : n))
      );
      setUnreadCount((prev) => Math.max(0, prev - 1));
    } catch (err) {
      console.error("Mark notification read error:", err);
    }
  };

  const markAllAsRead = async () => {
    try {
      if (!getToken()) return;

      setActionLoading(true);

      const response = await fetch(
        `${API_BASE_URL}/api/admin-notifications/read-all`,
        { method: "PATCH", headers: getHeaders() }
      );

      const data = await response.json();

      if (!response.ok) {
        throw new Error(
          data.message || "Failed to mark all notifications as read"
        );
      }

      setNotifications((prev) => prev.map((n) => ({ ...n, is_read: 1 })));
      setUnreadCount(0);
    } catch (err) {
      console.error("Mark all notifications read error:", err);
    } finally {
      setActionLoading(false);
    }
  };

  const deleteNotification = async (notificationId, wasUnread) => {
    try {
      if (!getToken()) return;

      const response = await fetch(
        `${API_BASE_URL}/api/admin-notifications/${notificationId}`,
        { method: "DELETE", headers: getHeaders() }
      );

      const data = await response.json();

      if (!response.ok) {
        throw new Error(data.message || "Failed to delete notification");
      }

      setNotifications((prev) => prev.filter((n) => n.id !== notificationId));

      if (wasUnread) {
        setUnreadCount((prev) => Math.max(0, prev - 1));
      }
    } catch (err) {
      console.error("Delete notification error:", err);
    }
  };

  const clearAll = async () => {
    try {
      if (!getToken()) return;

      setActionLoading(true);

      const response = await fetch(`${API_BASE_URL}/api/admin-notifications`, {
        method: "DELETE",
        headers: getHeaders(),
      });

      const data = await response.json();

      if (!response.ok) {
        throw new Error(data.message || "Failed to clear notifications");
      }

      setNotifications([]);
      setUnreadCount(0);
    } catch (err) {
      console.error("Clear notifications error:", err);
    } finally {
      setActionLoading(false);
    }
  };

  // ==========================================================
  // RENDER
  // Rendered through a portal into document.body so the sidebar,
  // header transforms, overflow and z-index can never clip or
  // cover it.
  //
  // data-admin-notification-panel lets Topbar know that clicks
  // inside this portal are NOT "outside" clicks.
  //
  // Mobile : fixed, full width with 12px side margins.
  // Desktop: fixed, top-right, 380px wide.
  // ==========================================================

  return createPortal(
    <div
      ref={dropdownRef}
      data-admin-notification-panel
      className="
        fixed z-[99999]
        top-[64px] left-3 right-3
        overflow-hidden rounded-2xl
        border border-[#E1E7E3] bg-white
        shadow-[0_18px_45px_rgba(16,24,40,0.18)]
        sm:left-auto sm:right-6 sm:top-[64px] sm:w-[380px]
      "
    >
      {/* HEADER */}
      <div className="flex items-center justify-between gap-3 border-b border-[#EDF1EE] px-4 py-3 sm:px-5 sm:py-4">
        <div className="min-w-0">
          <div className="flex items-center gap-2">
            <h3 className="text-[14px] font-bold text-[#17211C] sm:text-[13px]">
              Notifications
            </h3>

            {unreadCount > 0 && (
              <span className="shrink-0 rounded-full bg-[#E8F3EB] px-2 py-0.5 text-[10px] font-bold text-[#0B6B2D] sm:text-[8px]">
                {unreadCount} new
              </span>
            )}
          </div>

          <p className="mt-1 truncate text-[10px] text-[#98A2B3] sm:text-[8px]">
            Stay updated with system activities
          </p>
        </div>

        <div className="flex shrink-0 items-center gap-1">
          <button
            type="button"
            onClick={loadNotifications}
            disabled={loading}
            className="flex h-9 w-9 items-center justify-center rounded-lg text-[#98A2B3] transition hover:bg-[#F4F7F5] hover:text-[#0B6B2D] disabled:cursor-not-allowed disabled:opacity-50 sm:h-7 sm:w-7"
            title="Refresh"
            aria-label="Refresh notifications"
          >
            <RefreshCw size={14} className={loading ? "animate-spin" : ""} />
          </button>

          <button
            type="button"
            onClick={onClose}
            className="flex h-9 w-9 items-center justify-center rounded-lg text-[#98A2B3] transition hover:bg-[#F4F7F5] hover:text-[#344054] sm:h-7 sm:w-7"
            aria-label="Close notifications"
          >
            <X size={16} />
          </button>
        </div>
      </div>

      {/* ERROR */}
      {error && (
        <div className="border-b border-[#F1CACA] bg-[#FFF7F7] px-4 py-3 sm:px-5">
          <div className="flex items-start gap-2">
            <AlertCircle size={15} className="mt-0.5 shrink-0 text-[#D92D20]" />

            <div className="min-w-0">
              <p className="text-[11px] font-semibold text-[#B42318] sm:text-[9px]">
                Could not load notifications
              </p>

              <p className="mt-0.5 break-words text-[10px] leading-4 text-[#667085] sm:text-[8px]">
                {error}
              </p>
            </div>
          </div>
        </div>
      )}

      {/* ACTION BAR */}
      {notifications.length > 0 && (
        <div className="flex items-center justify-between gap-3 border-b border-[#F0F2F1] bg-[#FAFCFB] px-4 py-2.5 sm:px-5">
          <button
            type="button"
            onClick={markAllAsRead}
            disabled={actionLoading || unreadCount === 0}
            className="flex min-h-[32px] items-center gap-1.5 whitespace-nowrap text-[11px] font-semibold text-[#0B6B2D] transition hover:text-[#075523] disabled:cursor-not-allowed disabled:opacity-40 sm:min-h-[30px] sm:text-[8px]"
          >
            <CheckCheck size={14} />
            Mark all as read
          </button>

          <button
            type="button"
            onClick={clearAll}
            disabled={actionLoading}
            className="flex min-h-[32px] items-center gap-1.5 whitespace-nowrap text-[11px] font-semibold text-[#98A2B3] transition hover:text-[#D92D20] disabled:cursor-not-allowed disabled:opacity-40 sm:min-h-[30px] sm:text-[8px]"
          >
            <Trash2 size={13} />
            Clear all
          </button>
        </div>
      )}

      {/* LIST (dvh = visible height on mobile browsers) */}
      <div className="max-h-[calc(100dvh-150px)] overflow-y-auto overscroll-contain sm:max-h-[420px]">
        {loading ? (
          <div className="flex min-h-[180px] items-center justify-center">
            <div className="h-6 w-6 animate-spin rounded-full border-2 border-[#D9E8DE] border-t-[#0B6B2D]" />
          </div>
        ) : notifications.length === 0 ? (
          <div className="flex min-h-[220px] flex-col items-center justify-center px-5 text-center">
            <div className="flex h-14 w-14 items-center justify-center rounded-full bg-[#F0F6F2] text-[#0B6B2D]">
              <Bell size={24} strokeWidth={1.7} />
            </div>

            <p className="mt-4 text-[13px] font-semibold text-[#344054] sm:text-[11px]">
              No notifications
            </p>

            <p className="mt-1 max-w-[230px] text-[10px] leading-4 text-[#98A2B3] sm:text-[8px]">
              You're all caught up. New system activities will appear here.
            </p>
          </div>
        ) : (
          notifications.map((notification) => {
            const isUnread = Number(notification.is_read) === 0;

            return (
              <div
                key={notification.id}
                className={`group relative flex gap-2.5 border-b border-[#F0F2F1] px-4 py-3.5 transition hover:bg-[#F8FBF9] sm:gap-3 sm:px-5 sm:py-4 ${
                  isUnread ? "bg-[#F5FAF6]" : "bg-white"
                }`}
              >
                {/* ICON */}
                <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-[#E8F3EB]">
                  {getNotificationIcon(notification.type)}
                </div>

                {/* CONTENT */}
                <button
                  type="button"
                  onClick={() => {
                    if (isUnread) markAsRead(notification.id);
                  }}
                  className="min-w-0 flex-1 text-left focus:outline-none"
                >
                  <div className="flex items-start gap-2 pr-6">
                    <p
                      className={`min-w-0 break-words text-[12px] leading-4 sm:text-[10px] ${
                        isUnread
                          ? "font-bold text-[#17211C]"
                          : "font-medium text-[#475467]"
                      }`}
                    >
                      {notification.title || "Notification"}
                    </p>

                    {isUnread && (
                      <span className="mt-1 h-1.5 w-1.5 shrink-0 rounded-full bg-[#0B6B2D]" />
                    )}
                  </div>

                  <p className="mt-1 break-words pr-4 text-[11px] leading-4 text-[#667085] sm:text-[8px]">
                    {notification.message}
                  </p>

                  <div className="mt-2 flex items-center gap-1.5 text-[10px] text-[#98A2B3] sm:text-[7px]">
                    <Clock3 size={10} />
                    {formatDate(notification.created_at)}
                  </div>
                </button>

                {/* DELETE */}
                <button
                  type="button"
                  onClick={() => deleteNotification(notification.id, isUnread)}
                  className="absolute right-3 top-3 flex h-8 w-8 items-center justify-center rounded-lg text-[#B5BDB8] opacity-100 transition hover:bg-[#FFF3F2] hover:text-[#D92D20] sm:right-4 sm:top-4 sm:h-6 sm:w-6 sm:opacity-0 sm:group-hover:opacity-100"
                  title="Delete"
                  aria-label="Delete notification"
                >
                  <Trash2 size={13} />
                </button>
              </div>
            );
          })
        )}
      </div>
    </div>,
    document.body
  );
};

export default AdminNotifications;