import { NavLink, useNavigate } from "react-router-dom";

import {
  LayoutDashboard,
  Users,
  UserRound,
  ClipboardList,
  BadgeCheck,
  Bell,
  FileBarChart,
  Settings,
  LogOut,
} from "lucide-react";

const navItems = [
  {
    name: "Dashboard",
    path: "/",
    icon: LayoutDashboard,
  },
  {
    name: "Farmers",
    path: "/farmers",
    icon: Users,
  },
  {
    name: "Collectors",
    path: "/collectors",
    icon: UserRound,
  },
  {
    name: "Collections",
    path: "/collections",
    icon: ClipboardList,
  },
  {
    name: "Verifications",
    path: "/verifications",
    icon: BadgeCheck,
  },
  {
    name: "Notifications",
    path: "/notifications",
    icon: Bell,
  },
  {
    name: "Reports",
    path: "/reports",
    icon: FileBarChart,
  },
  {
    name: "Settings",
    path: "/settings",
    icon: Settings,
  },
];

const Sidebar = () => {
  const navigate = useNavigate();

  // ==========================================================
  // LOGOUT
  // ==========================================================

  const handleLogout = () => {
    // Clear admin authentication
    localStorage.removeItem("adminToken");
    localStorage.removeItem("adminData");

    // Remove old/unused auth keys
    localStorage.removeItem("admin");
    localStorage.removeItem("token");

    // Clear session authentication
    sessionStorage.removeItem("adminToken");
    sessionStorage.removeItem("adminData");

    sessionStorage.removeItem("admin");
    sessionStorage.removeItem("token");

    // Go to admin login
    navigate("/login", {
      replace: true,
    });
  };

  return (
    <aside
      className="
        fixed left-0 top-0 z-50
        flex h-screen w-[230px] flex-col
        bg-[#0B6B2D]
        px-4 py-6
        shadow-[8px_0_30px_rgba(0,0,0,0.06)]
      "
    >
      {/* =====================================================
          BRAND
      ===================================================== */}

      <div className="px-3 pb-7 pt-1">
        <h2
          className="
            text-[16px]
            font-bold
            leading-tight
            text-white
          "
        >
          Tea Collection
        </h2>

        <p
          className="
            mt-1
            text-[10px]
            font-medium
            text-white/65
          "
        >
          Management System
        </p>
      </div>

      {/* =====================================================
          NAVIGATION
      ===================================================== */}

      <nav className="flex flex-col gap-1">
        {navItems.map((item) => {
          const Icon = item.icon;

          return (
            <NavLink
              key={item.name}
              to={item.path}
              end={item.path === "/"}
              className={({ isActive }) =>
                `
                  group flex min-h-11 items-center gap-3
                  rounded-xl px-3
                  text-[13px] font-medium
                  transition-all duration-200

                  ${
                    isActive
                      ? "bg-white/15 text-white shadow-[0_4px_14px_rgba(0,0,0,0.08)]"
                      : "text-white/70 hover:bg-white/10 hover:text-white"
                  }
                `
              }
            >
              {({ isActive }) => (
                <>
                  <div
                    className={`
                      flex h-8 w-8 items-center justify-center
                      rounded-lg
                      transition-all duration-200

                      ${
                        isActive
                          ? "bg-white text-[#0B6B2D]"
                          : "text-white/75 group-hover:bg-white/10 group-hover:text-white"
                      }
                    `}
                  >
                    <Icon
                      size={18}
                      strokeWidth={2}
                    />
                  </div>

                  <span className="flex-1">
                    {item.name}
                  </span>

                  {/* Notification badge */}
                  {item.name === "Notifications" && (
                    <span
                      className="
                        flex h-5 min-w-5
                        items-center justify-center
                        rounded-full
                        bg-[#A8E6B5]
                        px-1.5
                        text-[10px]
                        font-bold
                        text-[#0B6B2D]
                      "
                    >
                      3
                    </span>
                  )}

                  {isActive && (
                    <span
                      className="
                        h-1.5
                        w-1.5
                        rounded-full
                        bg-[#A8E6B5]
                      "
                    />
                  )}
                </>
              )}
            </NavLink>
          );
        })}
      </nav>

      {/* =====================================================
          BOTTOM SECTION
      ===================================================== */}

      <div
        className="
          mt-auto
          border-t
          border-white/10
          pt-4
        "
      >
        {/* ===================================================
            LOGOUT
        =================================================== */}

        <button
          type="button"
          onClick={handleLogout}
          className="
            group
            flex
            w-full
            items-center
            gap-3
            rounded-xl
            px-3
            py-2.5
            text-[11px]
            font-semibold
            text-[#FFD2CE]
            transition-all
            duration-200
            hover:bg-[#7A271A]/30
            hover:text-white
          "
        >
          <div
            className="
              flex
              h-8
              w-8
              items-center
              justify-center
              rounded-lg
              bg-[#7A271A]/30
              transition
              group-hover:bg-[#7A271A]/50
            "
          >
            <LogOut
              size={16}
              strokeWidth={2}
            />
          </div>

          <span>
            Logout
          </span>
        </button>
      </div>
    </aside>
  );
};

export default Sidebar;