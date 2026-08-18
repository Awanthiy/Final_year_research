import { NavLink } from "react-router-dom";
import {
  LayoutDashboard,
  Users,
  UserRound,
  ClipboardList,
  BadgeCheck,
  FileBarChart,
  Settings,
  LogOut,
  Leaf,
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
  return (
    <aside className="fixed left-0 top-0 z-50 flex h-screen w-[230px] flex-col bg-[#064E2B] px-4 py-6 shadow-[8px_0_30px_rgba(0,0,0,0.06)]">
      {/* =====================================================
          BRAND
      ===================================================== */}

      <div className="flex items-center gap-3 px-2 pb-7">
        <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-white/12 text-white ring-1 ring-white/10">
          <Leaf size={21} strokeWidth={2} />
        </div>

        <div className="min-w-0">
          <h2 className="text-[15px] font-bold leading-tight text-white">
            Tea Collection
          </h2>

          <p className="mt-0.5 text-[10px] font-medium text-white/60">
            Management System
          </p>
        </div>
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
                      ? "bg-white/14 text-white shadow-[0_4px_14px_rgba(0,0,0,0.08)]"
                      : "text-white/68 hover:bg-white/8 hover:text-white"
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
                          ? "bg-white text-[#064E2B]"
                          : "text-white/70 group-hover:bg-white/8 group-hover:text-white"
                      }
                    `}
                  >
                    <Icon size={18} strokeWidth={2} />
                  </div>

                  <span className="flex-1">
                    {item.name}
                  </span>

                  {isActive && (
                    <span className="h-1.5 w-1.5 rounded-full bg-[#8BD17C]" />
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

      <div className="mt-auto border-t border-white/10 pt-4">
        {/* ADMIN PROFILE */}

        <div className="rounded-2xl bg-[#053F24] p-3 ring-1 ring-white/5">
          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-white text-[12px] font-bold text-[#064E2B]">
              A
            </div>

            <div className="min-w-0 flex-1">
              <p className="truncate text-[11px] font-bold text-white">
                Admin
              </p>

              <p className="mt-0.5 truncate text-[9px] font-medium text-white/55">
                Super Administrator
              </p>
            </div>
          </div>
        </div>

        {/* LOGOUT */}

        <button
          type="button"
          onClick={() => {
            // TODO:
            // Clear authentication token/session
            // Navigate to Admin Login
          }}
          className="
            mt-3 flex w-full items-center gap-3
            rounded-xl px-3 py-2.5
            text-[11px] font-semibold text-[#FFB4AE]
            transition-all duration-200
            hover:bg-[#7A271A]/30
            hover:text-[#FFD0CC]
          "
        >
          <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-[#7A271A]/30">
            <LogOut size={16} />
          </div>

          <span>Logout</span>
        </button>
      </div>
    </aside>
  );
};

export default Sidebar;