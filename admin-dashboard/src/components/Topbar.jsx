import { useEffect, useRef, useState } from "react";
import {
  useLocation,
  useNavigate,
} from "react-router-dom";

import {
  Search,
  Bell,
  ChevronDown,
  Settings,
  LogOut,
  UserRound,
} from "lucide-react";

import AdminNotifications from "./AdminNotifications";

const API_BASE_URL = "http://localhost:5000";

const Topbar = () => {
  const navigate = useNavigate();
  const location = useLocation();

  const [profileOpen, setProfileOpen] =
    useState(false);

  const [notificationOpen, setNotificationOpen] =
    useState(false);

  const [admin, setAdmin] = useState(null);

  const [profileImageError, setProfileImageError] =
    useState(false);

  const [unreadCount, setUnreadCount] =
    useState(0);

  const dropdownRef = useRef(null);
  const notificationRef = useRef(null);

  // ==========================================================
  // GET TOKEN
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
  // LOAD + LISTEN FOR ADMIN DATA UPDATES
  // ==========================================================

  useEffect(() => {
    const loadStoredAdmin = () => {
      try {
        const storedAdmin =
          localStorage.getItem("adminData") ||
          sessionStorage.getItem("adminData");

        if (storedAdmin) {
          setAdmin(JSON.parse(storedAdmin));
        }
      } catch (error) {
        console.error(
          "Admin data loading error:",
          error
        );
      }
    };

    // Initial load
    loadStoredAdmin();

    // Settings page fires this event after profile changes.
    // This updates the Topbar immediately without a refresh.
    const handleAdminDataUpdated = (event) => {
      if (event.detail) {
        setAdmin((prev) => ({
          ...prev,
          ...event.detail,
        }));

        setProfileImageError(false);
      } else {
        loadStoredAdmin();
      }
    };

    // Also support updates made in another browser tab.
    const handleStorage = (event) => {
      if (event.key === "adminData") {
        setProfileImageError(false);
        loadStoredAdmin();
      }
    };

    window.addEventListener(
      "adminDataUpdated",
      handleAdminDataUpdated
    );

    window.addEventListener(
      "storage",
      handleStorage
    );

    return () => {
      window.removeEventListener(
        "adminDataUpdated",
        handleAdminDataUpdated
      );

      window.removeEventListener(
        "storage",
        handleStorage
      );
    };
  }, []);

  // ==========================================================
  // LOAD UNREAD COUNT
  // ==========================================================

  const loadUnreadCount = async () => {
    try {
      const token = getToken();

      if (!token) {
        setUnreadCount(0);
        return;
      }

      const response = await fetch(
        `${API_BASE_URL}/api/admin-notifications`,
        {
          method: "GET",
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "application/json",
          },
        }
      );

      if (!response.ok) {
        return;
      }

      const data = await response.json();

      if (data.success) {
        setUnreadCount(
          Number(data.unread_count || 0)
        );
      }
    } catch (error) {
      console.error(
        "Unread count error:",
        error
      );
    }
  };

  // ==========================================================
  // LOAD COUNT
  // ==========================================================

  useEffect(() => {
    loadUnreadCount();

    const interval = setInterval(
      loadUnreadCount,
      30000
    );

    return () => {
      clearInterval(interval);
    };
  }, []);

  // ==========================================================
  // PAGE DETAILS
  // ==========================================================

  const pageDetails = {
    "/": {
      title: "Dashboard",
      subtitle: "Management System",
    },

    "/farmers": {
      title: "Farmers",
      subtitle: "Management System",
    },

    "/collectors": {
      title: "Collectors",
      subtitle: "Management System",
    },

    "/collections": {
      title: "Collections",
      subtitle: "Management System",
    },

    "/verifications": {
      title: "Verifications",
      subtitle: "Management System",
    },
     "/notifications": {
    title: "Notifications",
    subtitle: "Management System",
  },

    "/reports": {
      title: "Reports",
      subtitle: "Management System",
    },

    "/settings": {
      title: "Settings",
      subtitle: "Management System",
    },
  };

  const currentPage =
    pageDetails[location.pathname] || {
      title: "Tea Collection",
      subtitle: "Management System",
    };

  // ==========================================================
  // CLOSE OUTSIDE
  // ==========================================================

  useEffect(() => {
    const handleOutsideClick = (event) => {
      if (
        dropdownRef.current &&
        !dropdownRef.current.contains(
          event.target
        )
      ) {
        setProfileOpen(false);
      }

      if (
        notificationRef.current &&
        !notificationRef.current.contains(
          event.target
        )
      ) {
        setNotificationOpen(false);
      }
    };

    document.addEventListener(
      "mousedown",
      handleOutsideClick
    );

    return () => {
      document.removeEventListener(
        "mousedown",
        handleOutsideClick
      );
    };
  }, []);

  // ==========================================================
  // SETTINGS
  // ==========================================================

  const handleSettings = () => {
    setProfileOpen(false);
    navigate("/settings");
  };

  // ==========================================================
  // LOGOUT
  // ==========================================================

  const handleLogout = () => {
    setProfileOpen(false);

    // Local storage
    localStorage.removeItem("adminToken");
    localStorage.removeItem("adminData");
    localStorage.removeItem("admin");
    localStorage.removeItem("token");

    // Session storage
    sessionStorage.removeItem("adminToken");
    sessionStorage.removeItem("adminData");
    sessionStorage.removeItem("admin");
    sessionStorage.removeItem("token");

    setAdmin(null);
    setUnreadCount(0);

    navigate("/login");
  };

  // ==========================================================
  // NOTIFICATION TOGGLE
  // ==========================================================

  const handleNotificationToggle = () => {
    setNotificationOpen(
      (prev) => !prev
    );

    setProfileOpen(false);
  };

  // ==========================================================
  // NOTIFICATION CLOSE
  // ==========================================================

  const handleNotificationClose = () => {
    setNotificationOpen(false);

    // Refresh unread count after closing
    loadUnreadCount();
  };

  // ==========================================================
  // ADMIN NAME
  // ==========================================================

  const adminName =
    admin?.full_name || "Administrator";

  const adminRole =
    admin?.role || "Administrator";

  const adminEmail =
    admin?.email || "";

  const avatarLetter =
    adminName
      ?.trim()
      ?.charAt(0)
      ?.toUpperCase() || "A";

  // ==========================================================
  // PROFILE IMAGE URL
  // ==========================================================

  const getProfileImageUrl = (image) => {
    if (!image) {
      return "";
    }

    if (
      image.startsWith("http://") ||
      image.startsWith("https://")
    ) {
      return image;
    }

    return `${API_BASE_URL}${
      image.startsWith("/") ? "" : "/"
    }${image}`;
  };

  const profileImage =
    getProfileImageUrl(admin?.profile_image);

  // ==========================================================
  // UI
  // ==========================================================

  return (
    <header
      className="
        fixed
        left-[230px]
        right-0
        top-0
        z-40

        flex
        h-[82px]
        items-center
        justify-between

        border-b
        border-[#E5EAE7]

        bg-white
        px-7
      "
    >
      {/* LEFT */}

      <div>
        <h1
          className="
            text-[18px]
            font-bold
            tracking-[-0.03em]
            text-[#17211C]
          "
        >
          {currentPage.title}
        </h1>

        <p
          className="
            mt-1
            text-[9px]
            font-medium
            text-[#98A2B3]
          "
        >
          {currentPage.subtitle}
        </p>
      </div>

      {/* RIGHT */}

      <div className="flex items-center gap-3">
        {/* SEARCH */}

        <div
          className="
            hidden
            h-[42px]
            w-[260px]
            items-center
            gap-2.5
            rounded-xl
            border
            border-[#E1E7E3]
            bg-[#F9FBFA]
            px-3.5
            lg:flex
          "
        >
          <Search
            size={16}
            className="text-[#98A2B3]"
          />

          <input
            type="text"
            placeholder="Search..."
            className="
              w-full
              bg-transparent
              text-[10px]
              text-[#344054]
              outline-none
              placeholder:text-[#98A2B3]
            "
          />
        </div>

        {/* NOTIFICATIONS */}

        <div
          ref={notificationRef}
          className="relative"
        >
          <button
            type="button"
            onClick={
              handleNotificationToggle
            }
            className={`
              relative
              flex h-[42px] w-[42px]
              items-center justify-center
              rounded-xl
              border
              transition-all

              ${
                notificationOpen
                  ? "border-[#BFD8C6] bg-[#F2F8F4] text-[#0B6B2D]"
                  : "border-[#E1E7E3] bg-white text-[#667085]"
              }

              hover:border-[#BFD8C6]
              hover:bg-[#F4F9F5]
              hover:text-[#0B6B2D]
            `}
          >
            <Bell
              size={17}
              strokeWidth={1.9}
            />

            {/* UNREAD DOT */}

            {unreadCount > 0 && (
              <>
                <span
                  className="
                    absolute
                    right-[9px]
                    top-[8px]
                    h-[6px]
                    w-[6px]
                    rounded-full
                    border
                    border-white
                    bg-[#E05252]
                  "
                />

                {/* COUNT */}

                {unreadCount > 9 && (
                  <span
                    className="
                      absolute
                      -right-1
                      -top-1
                      flex
                      h-4
                      min-w-4
                      items-center
                      justify-center
                      rounded-full
                      bg-[#E05252]
                      px-1
                      text-[7px]
                      font-bold
                      text-white
                    "
                  >
                    {unreadCount > 99
                      ? "99+"
                      : unreadCount}
                  </span>
                )}
              </>
            )}
          </button>

          {/* DROPDOWN */}

          {notificationOpen && (
            <AdminNotifications
              onClose={
                handleNotificationClose
              }
            />
          )}
        </div>

        {/* DIVIDER */}

        <div
          className="
            mx-1
            h-8
            w-px
            bg-[#E5EAE7]
          "
        />

        {/* PROFILE */}

        <div
          ref={dropdownRef}
          className="relative"
        >
          <button
            type="button"
            onClick={() => {
              setProfileOpen(
                (prev) => !prev
              );

              setNotificationOpen(false);
            }}
            className={`
              flex
              items-center
              gap-3
              rounded-xl
              px-2
              py-1.5

              ${
                profileOpen
                  ? "bg-[#F2F8F4]"
                  : "hover:bg-[#F7FAF8]"
              }
            `}
          >
            {/* AVATAR */}

            <div
              className="
                flex
                h-[38px]
                w-[38px]
                shrink-0
                items-center
                justify-center
                overflow-hidden
                rounded-full
                bg-[#0B6B2D]
                text-[11px]
                font-bold
                text-white
              "
            >
              {profileImage && !profileImageError ? (
                <img
                  key={profileImage}
                  src={profileImage}
                  alt={adminName}
                  className="h-full w-full object-cover"
                  onError={() =>
                    setProfileImageError(true)
                  }
                />
              ) : (
                avatarLetter
              )}
            </div>

            {/* DETAILS */}

            <div
              className="
                hidden
                text-left
                sm:block
              "
            >
              <p
                className="
                  max-w-[140px]
                  truncate
                  text-[11px]
                  font-bold
                  leading-tight
                  text-[#17211C]
                "
              >
                {adminName}
              </p>

              <p
                className="
                  mt-1
                  max-w-[140px]
                  truncate
                  text-[8px]
                  font-medium
                  text-[#98A2B3]
                "
              >
                {adminRole}
              </p>
            </div>

            <ChevronDown
              size={15}
              className={`
                hidden
                text-[#98A2B3]
                transition-transform
                sm:block

                ${
                  profileOpen
                    ? "rotate-180 text-[#0B6B2D]"
                    : ""
                }
              `}
            />
          </button>

          {/* PROFILE DROPDOWN */}

          {profileOpen && (
            <div
              className="
                absolute
                right-0
                top-[54px]
                w-[250px]
                overflow-hidden
                rounded-2xl
                border
                border-[#E1E7E3]
                bg-white
                shadow-[0_15px_40px_rgba(16,24,40,0.12)]
              "
            >
              {/* HEADER */}

              <div
                className="
                  border-b
                  border-[#EDF1EE]
                  p-4
                "
              >
                <div
                  className="
                    flex
                    items-center
                    gap-3
                  "
                >
                  <div
                    className="
                      flex
                      h-10
                      w-10
                      shrink-0
                      items-center
                      justify-center
                      overflow-hidden
                      rounded-full
                      bg-[#E5F2E9]
                      text-[#0B6B2D]
                    "
                  >
                    {profileImage && !profileImageError ? (
                      <img
                        key={`dropdown-${profileImage}`}
                        src={profileImage}
                        alt={adminName}
                        className="h-full w-full object-cover"
                        onError={() =>
                          setProfileImageError(true)
                        }
                      />
                    ) : (
                      <UserRound size={18} />
                    )}
                  </div>

                  <div className="min-w-0">
                    <p
                      className="
                        truncate
                        text-[11px]
                        font-bold
                        text-[#17211C]
                      "
                    >
                      {adminName}
                    </p>

                    <p
                      className="
                        mt-0.5
                        truncate
                        text-[8px]
                        text-[#98A2B3]
                      "
                    >
                      {adminEmail ||
                        "System Administrator"}
                    </p>
                  </div>
                </div>
              </div>

              {/* OPTIONS */}

              <div className="p-2">
                <button
                  type="button"
                  onClick={
                    handleSettings
                  }
                  className="
                    flex
                    w-full
                    items-center
                    gap-3
                    rounded-xl
                    px-3
                    py-2.5
                    text-left
                    text-[10px]
                    font-medium
                    text-[#475467]
                    hover:bg-[#F2F8F4]
                    hover:text-[#0B6B2D]
                  "
                >
                  <Settings size={16} />
                  Settings
                </button>

                <button
                  type="button"
                  onClick={
                    handleLogout
                  }
                  className="
                    mt-1
                    flex
                    w-full
                    items-center
                    gap-3
                    rounded-xl
                    px-3
                    py-2.5
                    text-left
                    text-[10px]
                    font-medium
                    text-[#D92D20]
                    hover:bg-[#FFF3F2]
                  "
                >
                  <LogOut size={16} />
                  Logout
                </button>
              </div>
            </div>
          )}
        </div>
      </div>
    </header>
  );
};

export default Topbar;