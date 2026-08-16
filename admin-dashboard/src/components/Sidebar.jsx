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
    <aside
      className="
        fixed left-0 top-0 z-50
        flex h-screen w-[230px] flex-col
        border-r border-[#E7ECE9]
        bg-white
        px-4 py-6
      "
    >
      {/* Brand */}
      <div className="flex items-center gap-3 px-2 pb-7">
        <div
          className="
            flex h-10 w-10 items-center justify-center
            rounded-xl
            bg-[#0B6B2D]
            text-white
          "
        >
          <Leaf size={21} strokeWidth={2} />
        </div>

        <div className="min-w-0">
          <h2 className="text-[15px] font-bold leading-tight text-[#18211D]">
            Tea Collection
          </h2>

          <p className="mt-0.5 text-[10px] font-medium text-[#667085]">
            Management System
          </p>
        </div>
      </div>

      {/* Navigation */}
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
                      ? "bg-[#EDF6F0] text-[#0B6B2D]"
                      : "text-[#667085] hover:bg-[#F5F7F6] hover:text-[#18211D]"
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
                          ? "bg-white text-[#0B6B2D] shadow-sm"
                          : "text-[#667085] group-hover:text-[#18211D]"
                      }
                    `}
                  >
                    <Icon size={18} strokeWidth={2} />
                  </div>

                  <span className="flex-1">{item.name}</span>

                  {isActive && (
                    <span className="h-1.5 w-1.5 rounded-full bg-[#0B6B2D]" />
                  )}
                </>
              )}
            </NavLink>
          );
        })}
      </nav>

      {/* Bottom Section */}
      <div className="mt-auto border-t border-[#EDF0EE] pt-4">
        {/* Admin Profile */}
        <div className="flex items-center gap-3 rounded-xl px-2 py-2">
          <div
            className="
              flex h-10 w-10 shrink-0 items-center justify-center
              rounded-full
              bg-[#EDF6F0]
              text-sm font-bold text-[#0B6B2D]
            "
          >
            A
          </div>

          <div className="min-w-0 flex-1">
            <p className="truncate text-[12px] font-bold text-[#18211D]">
              Admin
            </p>

            <p className="mt-0.5 truncate text-[9px] font-medium text-[#667085]">
              Super Administrator
            </p>
          </div>
        </div>

        {/* Logout */}
        <button
          type="button"
          onClick={() => {
            // TODO:
            // Clear admin authentication
            // Navigate to admin login page
          }}
          className="
            mt-2 flex w-full items-center gap-3
            rounded-xl px-3 py-2.5
            text-[12px] font-semibold text-[#D92D20]
            transition-colors duration-200
            hover:bg-[#FFF3F2]
          "
        >
          <div
            className="
              flex h-8 w-8 items-center justify-center
              rounded-lg bg-[#FFF3F2]
            "
          >
            <LogOut size={17} />
          </div>

          <span>Logout</span>
        </button>
      </div>
    </aside>
  );
};

export default Sidebar;