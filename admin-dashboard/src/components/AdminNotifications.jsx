import { useEffect, useRef, useState } from "react";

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

  const [actionLoading, setActionLoading] =
    useState(false);

  const dropdownRef = useRef(null);

  // ==========================================================
  // GET ADMIN TOKEN
  // ==========================================================

  const getToken = () => {
    return (
      localStorage.getItem("adminToken") ||
      sessionStorage.getItem("adminToken") ||
      localStorage.getItem("token") ||
      sessionStorage.getItem("token")
    );
  };

  // ==========================================================
  // API HEADERS
  // ==========================================================

  const getHeaders = () => {
    const token = getToken();

    return {
      Authorization: `Bearer ${token}`,
      "Content-Type": "application/json",
    };
  };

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

        setError(
          "Admin login token not found. Please login again."
        );

        return;
      }

      const response = await fetch(
        `${API_BASE_URL}/api/admin-notifications`,
        {
          method: "GET",
          headers: getHeaders(),
        }
      );

      const data = await response.json();

      if (!response.ok) {
        throw new Error(
          data.message ||
            "Failed to load notifications"
        );
      }

      if (data.success) {
        setNotifications(
          data.notifications || []
        );

        setUnreadCount(
          Number(data.unread_count || 0)
        );
      } else {
        setNotifications([]);
        setUnreadCount(0);
      }
    } catch (err) {
      console.error(
        "Notification loading error:",
        err
      );

      setNotifications([]);
      setUnreadCount(0);

      setError(
        err.message ||
          "Could not load notifications"
      );
    } finally {
      setLoading(false);
    }
  };

  // ==========================================================
  // INITIAL LOAD
  // ==========================================================

  useEffect(() => {
    loadNotifications();
  }, []);

  // ==========================================================
  // CLOSE OUTSIDE
  // ==========================================================

  useEffect(() => {
    const handleClickOutside = (event) => {
      if (
        dropdownRef.current &&
        !dropdownRef.current.contains(
          event.target
        )
      ) {
        onClose();
      }
    };

    document.addEventListener(
      "mousedown",
      handleClickOutside
    );

    return () => {
      document.removeEventListener(
        "mousedown",
        handleClickOutside
      );
    };
  }, [onClose]);

  // ==========================================================
  // FORMAT DATE
  // ==========================================================

  const formatDate = (dateValue) => {
    if (!dateValue) {
      return "";
    }

    const date = new Date(dateValue);

    if (Number.isNaN(date.getTime())) {
      return "";
    }

    return date.toLocaleString("en-US", {
      month: "short",
      day: "numeric",
      hour: "numeric",
      minute: "2-digit",
    });
  };

  // ==========================================================
  // ICON
  // ==========================================================

  const getNotificationIcon = (type) => {
    switch (type) {
      case "new_farmer":
        return (
          <UserPlus
            size={17}
            className="text-[#2563EB]"
          />
        );

      case "new_collection":
        return (
          <PackagePlus
            size={17}
            className="text-[#0B6B2D]"
          />
        );

      case "success":
        return (
          <CheckCircle2
            size={17}
            className="text-[#0B6B2D]"
          />
        );

      case "warning":
        return (
          <AlertCircle
            size={17}
            className="text-[#D97706]"
          />
        );

      case "info":
        return (
          <Info
            size={17}
            className="text-[#2563EB]"
          />
        );

      default:
        return (
          <Bell
            size={17}
            className="text-[#0B6B2D]"
          />
        );
    }
  };

  // ==========================================================
  // MARK SINGLE AS READ
  // ==========================================================

  const markAsRead = async (notificationId) => {
    try {
      const token = getToken();

      if (!token) {
        return;
      }

      const response = await fetch(
        `${API_BASE_URL}/api/admin-notifications/${notificationId}/read`,
        {
          method: "PATCH",
          headers: getHeaders(),
        }
      );

      const data = await response.json();

      if (!response.ok) {
        throw new Error(
          data.message ||
            "Failed to mark notification as read"
        );
      }

      setNotifications((prev) =>
        prev.map((notification) =>
          notification.id === notificationId
            ? {
                ...notification,
                is_read: 1,
              }
            : notification
        )
      );

      setUnreadCount((prev) =>
        Math.max(0, prev - 1)
      );
    } catch (err) {
      console.error(
        "Mark notification read error:",
        err
      );
    }
  };

  // ==========================================================
  // MARK ALL AS READ
  // ==========================================================

  const markAllAsRead = async () => {
    try {
      const token = getToken();

      if (!token) {
        return;
      }

      setActionLoading(true);

      const response = await fetch(
        `${API_BASE_URL}/api/admin-notifications/read-all`,
        {
          method: "PATCH",
          headers: getHeaders(),
        }
      );

      const data = await response.json();

      if (!response.ok) {
        throw new Error(
          data.message ||
            "Failed to mark all notifications as read"
        );
      }

      setNotifications((prev) =>
        prev.map((notification) => ({
          ...notification,
          is_read: 1,
        }))
      );

      setUnreadCount(0);
    } catch (err) {
      console.error(
        "Mark all notifications read error:",
        err
      );
    } finally {
      setActionLoading(false);
    }
  };

  // ==========================================================
  // DELETE ONE
  // ==========================================================

  const deleteNotification = async (
    notificationId,
    wasUnread
  ) => {
    try {
      const token = getToken();

      if (!token) {
        return;
      }

      const response = await fetch(
        `${API_BASE_URL}/api/admin-notifications/${notificationId}`,
        {
          method: "DELETE",
          headers: getHeaders(),
        }
      );

      const data = await response.json();

      if (!response.ok) {
        throw new Error(
          data.message ||
            "Failed to delete notification"
        );
      }

      setNotifications((prev) =>
        prev.filter(
          (notification) =>
            notification.id !== notificationId
        )
      );

      if (wasUnread) {
        setUnreadCount((prev) =>
          Math.max(0, prev - 1)
        );
      }
    } catch (err) {
      console.error(
        "Delete notification error:",
        err
      );
    }
  };

  // ==========================================================
  // CLEAR ALL
  // ==========================================================

  const clearAll = async () => {
    try {
      const token = getToken();

      if (!token) {
        return;
      }

      setActionLoading(true);

      const response = await fetch(
        `${API_BASE_URL}/api/admin-notifications`,
        {
          method: "DELETE",
          headers: getHeaders(),
        }
      );

      const data = await response.json();

      if (!response.ok) {
        throw new Error(
          data.message ||
            "Failed to clear notifications"
        );
      }

      setNotifications([]);
      setUnreadCount(0);
    } catch (err) {
      console.error(
        "Clear notifications error:",
        err
      );
    } finally {
      setActionLoading(false);
    }
  };

  // ==========================================================
  // REFRESH
  // ==========================================================

  const refreshNotifications = () => {
    loadNotifications();
  };

  // ==========================================================
  // RENDER
  // ==========================================================

  return (
    <div
      ref={dropdownRef}
      className="
        absolute
        right-0
        top-[52px]
        z-50
        w-[380px]
        max-w-[calc(100vw-32px)]
        overflow-hidden
        rounded-2xl
        border
        border-[#E1E7E3]
        bg-white
        shadow-[0_18px_45px_rgba(16,24,40,0.15)]
      "
    >
      {/* HEADER */}

      <div
        className="
          flex items-center justify-between
          border-b border-[#EDF1EE]
          px-5 py-4
        "
      >
        <div>
          <div className="flex items-center gap-2">
            <h3
              className="
                text-[13px]
                font-bold
                text-[#17211C]
              "
            >
              Notifications
            </h3>

            {unreadCount > 0 && (
              <span
                className="
                  rounded-full
                  bg-[#E8F3EB]
                  px-2 py-0.5
                  text-[8px]
                  font-bold
                  text-[#0B6B2D]
                "
              >
                {unreadCount} new
              </span>
            )}
          </div>

          <p
            className="
              mt-1
              text-[8px]
              text-[#98A2B3]
            "
          >
            Stay updated with system activities
          </p>
        </div>

        <div className="flex items-center gap-1">
          <button
            type="button"
            onClick={refreshNotifications}
            disabled={loading}
            className="
              flex h-7 w-7
              items-center justify-center
              rounded-lg
              text-[#98A2B3]
              hover:bg-[#F4F7F5]
              hover:text-[#0B6B2D]
            "
            title="Refresh"
          >
            <RefreshCw
              size={13}
              className={
                loading
                  ? "animate-spin"
                  : ""
              }
            />
          </button>

          <button
            type="button"
            onClick={onClose}
            className="
              flex h-7 w-7
              items-center justify-center
              rounded-lg
              text-[#98A2B3]
              hover:bg-[#F4F7F5]
              hover:text-[#344054]
            "
          >
            <X size={15} />
          </button>
        </div>
      </div>

      {/* ERROR */}

      {error && (
        <div
          className="
            border-b
            border-[#F1CACA]
            bg-[#FFF7F7]
            px-5 py-3
          "
        >
          <div className="flex items-start gap-2">
            <AlertCircle
              size={15}
              className="
                mt-0.5
                shrink-0
                text-[#D92D20]
              "
            />

            <div>
              <p
                className="
                  text-[9px]
                  font-semibold
                  text-[#B42318]
                "
              >
                Could not load notifications
              </p>

              <p
                className="
                  mt-0.5
                  text-[8px]
                  leading-4
                  text-[#667085]
                "
              >
                {error}
              </p>
            </div>
          </div>
        </div>
      )}

      {/* ACTION BAR */}

      {notifications.length > 0 && (
        <div
          className="
            flex items-center justify-between
            border-b border-[#F0F2F1]
            bg-[#FAFCFB]
            px-5 py-2.5
          "
        >
          <button
            type="button"
            onClick={markAllAsRead}
            disabled={
              actionLoading ||
              unreadCount === 0
            }
            className="
              flex items-center gap-1.5
              text-[8px]
              font-semibold
              text-[#0B6B2D]
              transition
              hover:text-[#075523]
              disabled:cursor-not-allowed
              disabled:opacity-40
            "
          >
            <CheckCheck size={13} />
            Mark all as read
          </button>

          <button
            type="button"
            onClick={clearAll}
            disabled={actionLoading}
            className="
              flex items-center gap-1.5
              text-[8px]
              font-semibold
              text-[#98A2B3]
              transition
              hover:text-[#D92D20]
              disabled:opacity-40
            "
          >
            <Trash2 size={12} />
            Clear all
          </button>
        </div>
      )}

      {/* NOTIFICATIONS */}

      <div className="max-h-[420px] overflow-y-auto">
        {loading ? (
          <div
            className="
              flex min-h-[180px]
              items-center justify-center
            "
          >
            <div
              className="
                h-6 w-6
                animate-spin
                rounded-full
                border-2
                border-[#D9E8DE]
                border-t-[#0B6B2D]
              "
            />
          </div>
        ) : notifications.length === 0 ? (
          <div
            className="
              flex min-h-[220px]
              flex-col
              items-center
              justify-center
              px-6
              text-center
            "
          >
            <div
              className="
                flex h-14 w-14
                items-center justify-center
                rounded-full
                bg-[#F0F6F2]
                text-[#0B6B2D]
              "
            >
              <Bell
                size={24}
                strokeWidth={1.7}
              />
            </div>

            <p
              className="
                mt-4
                text-[11px]
                font-semibold
                text-[#344054]
              "
            >
              No notifications
            </p>

            <p
              className="
                mt-1
                max-w-[230px]
                text-[8px]
                leading-4
                text-[#98A2B3]
              "
            >
              You're all caught up. New system
              activities will appear here.
            </p>
          </div>
        ) : (
          notifications.map((notification) => {
            const isUnread =
              Number(notification.is_read) === 0;

            return (
              <div
                key={notification.id}
                className={`
                  group
                  relative
                  flex
                  gap-3
                  border-b
                  border-[#F0F2F1]
                  px-5
                  py-4
                  transition

                  ${
                    isUnread
                      ? "bg-[#F5FAF6]"
                      : "bg-white"
                  }

                  hover:bg-[#F8FBF9]
                `}
              >
                {/* ICON */}

                <div
                  className="
                    flex h-9 w-9
                    shrink-0
                    items-center
                    justify-center
                    rounded-xl
                    bg-[#E8F3EB]
                  "
                >
                  {getNotificationIcon(
                    notification.type
                  )}
                </div>

                {/* CONTENT */}

                <button
                  type="button"
                  onClick={() => {
                    if (isUnread) {
                      markAsRead(
                        notification.id
                      );
                    }
                  }}
                  className="
                    min-w-0
                    flex-1
                    text-left
                  "
                >
                  <div className="flex items-start gap-2 pr-5">
                    <p
                      className={`
                        text-[10px]
                        leading-4

                        ${
                          isUnread
                            ? "font-bold text-[#17211C]"
                            : "font-medium text-[#475467]"
                        }
                      `}
                    >
                      {notification.title ||
                        "Notification"}
                    </p>

                    {isUnread && (
                      <span
                        className="
                          mt-1
                          h-1.5
                          w-1.5
                          shrink-0
                          rounded-full
                          bg-[#0B6B2D]
                        "
                      />
                    )}
                  </div>

                  <p
                    className="
                      mt-1
                      pr-4
                      text-[8px]
                      leading-4
                      text-[#667085]
                    "
                  >
                    {notification.message}
                  </p>

                  <div
                    className="
                      mt-2
                      flex
                      items-center
                      gap-1.5
                      text-[7px]
                      text-[#98A2B3]
                    "
                  >
                    <Clock3 size={10} />

                    {formatDate(
                      notification.created_at
                    )}
                  </div>
                </button>

                {/* DELETE */}

                <button
                  type="button"
                  onClick={() =>
                    deleteNotification(
                      notification.id,
                      isUnread
                    )
                  }
                  className="
                    absolute
                    right-4
                    top-4

                    hidden
                    h-6
                    w-6

                    items-center
                    justify-center

                    rounded-lg

                    text-[#B5BDB8]

                    transition

                    group-hover:flex

                    hover:bg-[#FFF3F2]
                    hover:text-[#D92D20]
                  "
                  title="Delete"
                >
                  <Trash2 size={12} />
                </button>
              </div>
            );
          })
        )}
      </div>
    </div>
  );
};

export default AdminNotifications;