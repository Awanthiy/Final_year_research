import {
  Bell,
  Search,
  ChevronDown,
  CalendarDays,
} from "lucide-react";

const Topbar = () => {
  return (
    <header className="sticky top-0 z-40 flex h-[76px] w-full items-center justify-between border-b border-[#E7ECE9] bg-white px-7">
      {/* Left */}
      <div>
        <h1 className="text-[18px] font-bold tracking-[-0.02em] text-[#18211D]">
          Dashboard
        </h1>

        <p className="mt-1 text-[11px] text-[#667085]">
          Overview of tea collection operations
        </p>
      </div>

      {/* Right */}
      <div className="flex items-center gap-3">
        {/* Search */}
        <div className="hidden h-10 w-[260px] items-center gap-2 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-3 lg:flex">
          <Search
            size={17}
            className="shrink-0 text-[#98A2B3]"
          />

          <input
            type="text"
            placeholder="Search anything..."
            className="w-full border-none bg-transparent text-[12px] text-[#18211D] outline-none placeholder:text-[#98A2B3]"
          />
        </div>

        {/* Date */}
        <button
          type="button"
          className="hidden h-10 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] font-medium text-[#475467] xl:flex"
        >
          <CalendarDays
            size={16}
            className="text-[#667085]"
          />

          23 May 2026
        </button>

        {/* Notification */}
        <button
          type="button"
          className="relative flex h-10 w-10 items-center justify-center rounded-xl border border-[#E7ECE9] bg-white text-[#475467] transition hover:bg-[#F8FAF9]"
        >
          <Bell size={18} />

          <span className="absolute right-[8px] top-[7px] h-2 w-2 rounded-full border-2 border-white bg-red-500" />
        </button>

        {/* Divider */}
        <div className="hidden h-8 w-px bg-[#E7ECE9] md:block" />

        {/* Admin */}
        <button
          type="button"
          className="flex items-center gap-2.5 rounded-xl px-2 py-1.5 transition hover:bg-[#F8FAF9]"
        >
          <div className="flex h-9 w-9 items-center justify-center rounded-full bg-[#EDF6F0] text-[13px] font-bold text-[#0B6B2D]">
            A
          </div>

          <div className="hidden text-left md:block">
            <p className="text-[11px] font-bold text-[#18211D]">
              Admin
            </p>

            <p className="mt-0.5 text-[9px] text-[#667085]">
              Super Administrator
            </p>
          </div>

          <ChevronDown
            size={15}
            className="hidden text-[#667085] md:block"
          />
        </button>
      </div>
    </header>
  );
};

export default Topbar;