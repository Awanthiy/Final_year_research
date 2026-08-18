import { useLocation } from "react-router-dom";
import {
  Bell,
  Search,
  ChevronDown,
} from "lucide-react";

const Topbar = () => {
  const location = useLocation();

  // Current route එක අනුව page title
  const getPageTitle = () => {
    const path = location.pathname;

    if (path === "/") return "Dashboard";
    if (path.startsWith("/farmers")) return "Farmers";
    if (path.startsWith("/collectors")) return "Collectors";
    if (path.startsWith("/collections")) return "Collections";

    if (path.startsWith("/verifications")) {
      return "Verifications";
    }

    if (path.startsWith("/reports")) return "Reports";
    if (path.startsWith("/settings")) return "Settings";

    return "Admin Panel";
  };

  return (
    <header className="sticky top-0 z-40 flex h-[68px] w-full items-center justify-between border-b border-[#E7ECE9] bg-white px-6">
      
      {/* =========================
          LEFT SIDE
      ========================== */}
      <div>
        <h1 className="text-[17px] font-bold tracking-[-0.02em] text-[#18211D]">
          {getPageTitle()}
        </h1>

        <p className="mt-0.5 text-[9px] font-medium text-[#98A2B3]">
          Tea Collection Management System
        </p>
      </div>

      {/* =========================
          RIGHT SIDE
      ========================== */}
      <div className="flex items-center gap-3">

        {/* SEARCH */}
        <div className="hidden h-9 w-[230px] items-center gap-2 rounded-xl border border-[#E7ECE9] bg-[#F8FAF9] px-3 lg:flex">
          <Search
            size={14}
            strokeWidth={1.8}
            className="shrink-0 text-[#98A2B3]"
          />

          <input
            type="text"
            placeholder="Search..."
            className="w-full border-none bg-transparent text-[10px] text-[#18211D] outline-none placeholder:text-[#98A2B3]"
          />
        </div>

        {/* NOTIFICATIONS */}
        <button
          type="button"
          title="Notifications"
          className="relative flex h-9 w-9 items-center justify-center rounded-xl border border-[#E7ECE9] bg-white text-[#667085] transition hover:bg-[#F8FAF9] hover:text-[#0B6B2D]"
        >
          <Bell
            size={16}
            strokeWidth={1.8}
          />

          {/* Notification Dot */}
          <span className="absolute right-[8px] top-[7px] h-[5px] w-[5px] rounded-full bg-[#0B6B2D]" />
        </button>

        {/* DIVIDER */}
        <div className="mx-1 hidden h-7 w-px bg-[#E7ECE9] sm:block" />

        {/* ADMIN PROFILE */}
        <button
          type="button"
          className="flex items-center gap-2.5 rounded-xl px-1.5 py-1 transition hover:bg-[#F8FAF9]"
        >
          {/* Avatar */}
          <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-[#0B6B2D] text-[10px] font-bold text-white">
            A
          </div>

          {/* Admin Details */}
          <div className="hidden text-left md:block">
            <p className="text-[10px] font-semibold leading-tight text-[#18211D]">
              Admin
            </p>

            <p className="mt-0.5 text-[8px] leading-tight text-[#98A2B3]">
              Administrator
            </p>
          </div>

          <ChevronDown
            size={13}
            strokeWidth={1.8}
            className="hidden text-[#98A2B3] md:block"
          />
        </button>
      </div>
    </header>
  );
};

export default Topbar;