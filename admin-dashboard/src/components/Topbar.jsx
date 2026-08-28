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

const Topbar = () => {
  const navigate = useNavigate();
  const location = useLocation();

  const [profileOpen, setProfileOpen] =
    useState(false);

  const [notificationOpen, setNotificationOpen] =
    useState(false);

  const dropdownRef = useRef(null);
  const notificationRef = useRef(null);

  /* =========================================================
     CURRENT PAGE TITLE
  ========================================================= */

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

  /* =========================================================
     CLOSE DROPDOWNS WHEN CLICKING OUTSIDE
  ========================================================= */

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

  /* =========================================================
     SETTINGS
  ========================================================= */

  const handleSettings = () => {
    setProfileOpen(false);

    navigate("/settings");
  };

  /* =========================================================
     LOGOUT
  ========================================================= */

  const handleLogout = () => {
    setProfileOpen(false);

    // ======================================================
    // REMOVE ADMIN AUTHENTICATION
    // ======================================================

    localStorage.removeItem("adminToken");
    localStorage.removeItem("admin");
    localStorage.removeItem("token");

    navigate("/login");
  };

  /* =========================================================
     NOTIFICATION TOGGLE
  ========================================================= */

  const handleNotificationToggle = () => {
    setNotificationOpen(
      (prev) => !prev
    );

    setProfileOpen(false);
  };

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
      {/* =====================================================
          LEFT - CURRENT PAGE NAME
      ===================================================== */}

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

      {/* =====================================================
          RIGHT
      ===================================================== */}

      <div className="flex items-center gap-3">

        {/* ===================================================
            SEARCH
        =================================================== */}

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
            className="
              shrink-0
              text-[#98A2B3]
            "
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

        {/* ===================================================
            NOTIFICATIONS
        =================================================== */}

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

              flex
              h-[42px]
              w-[42px]

              items-center
              justify-center

              rounded-xl
              border

              transition-all
              duration-200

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

            {/* UNREAD INDICATOR */}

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
          </button>

          {/* =================================================
              NOTIFICATION DROPDOWN
          ================================================= */}

          {notificationOpen && (
            <AdminNotifications
              onClose={() =>
                setNotificationOpen(false)
              }
            />
          )}
        </div>

        {/* ===================================================
            DIVIDER
        =================================================== */}

        <div
          className="
            mx-1
            h-8
            w-px
            bg-[#E5EAE7]
          "
        />

        {/* =====================================================
            ADMIN PROFILE
        ===================================================== */}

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

              transition-all
              duration-200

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

                rounded-full

                bg-[#0B6B2D]

                text-[11px]
                font-bold
                text-white
              "
            >
              A
            </div>

            {/* ADMIN DETAILS */}

            <div
              className="
                hidden
                text-left
                sm:block
              "
            >
              <p
                className="
                  text-[11px]
                  font-bold
                  leading-tight
                  text-[#17211C]
                "
              >
                Admin
              </p>

              <p
                className="
                  mt-1
                  text-[8px]
                  font-medium
                  text-[#98A2B3]
                "
              >
                Administrator
              </p>
            </div>

            <ChevronDown
              size={15}
              className={`
                hidden
                text-[#98A2B3]

                transition-transform
                duration-200

                sm:block

                ${
                  profileOpen
                    ? "rotate-180 text-[#0B6B2D]"
                    : ""
                }
              `}
            />
          </button>

          {/* =================================================
              PROFILE DROPDOWN
          ================================================= */}

          {profileOpen && (
            <div
              className="
                absolute
                right-0
                top-[54px]

                w-[225px]

                overflow-hidden

                rounded-2xl

                border
                border-[#E1E7E3]

                bg-white

                shadow-[0_15px_40px_rgba(16,24,40,0.12)]
              "
            >
              {/* PROFILE HEADER */}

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

                      items-center
                      justify-center

                      rounded-full

                      bg-[#E5F2E9]

                      text-[#0B6B2D]
                    "
                  >
                    <UserRound size={18} />
                  </div>

                  <div>
                    <p
                      className="
                        text-[11px]
                        font-bold
                        text-[#17211C]
                      "
                    >
                      Administrator
                    </p>

                    <p
                      className="
                        mt-0.5
                        text-[8px]
                        text-[#98A2B3]
                      "
                    >
                      System Administrator
                    </p>
                  </div>
                </div>
              </div>

              {/* OPTIONS */}

              <div className="p-2">

                {/* SETTINGS */}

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

                    transition

                    hover:bg-[#F2F8F4]
                    hover:text-[#0B6B2D]
                  "
                >
                  <Settings size={16} />

                  Settings
                </button>

                {/* LOGOUT */}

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

                    transition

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