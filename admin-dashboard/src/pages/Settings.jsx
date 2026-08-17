import { useState } from "react";
import {
  UserRound,
  Bell,
  ShieldCheck,
  Settings2,
  FileText,
  Lock,
  Mail,
  Phone,
  Save,
  Info,
} from "lucide-react";

const Settings = () => {
  const [notifications, setNotifications] = useState({
    pendingVerification: true,
    rejectedCollection: true,
    collectorInactive: false,
    dailySummary: true,
  });

  const [preferences, setPreferences] = useState({
    defaultReportFormat: "PDF",
    language: "English",
  });

  return (
    <div className="w-full">
      {/* HEADER */}
      <div className="mb-5">
        <h1 className="text-[22px] font-bold tracking-[-0.03em] text-[#18211D]">
          Settings
        </h1>

        <p className="mt-1 text-[11px] text-[#667085]">
          Manage administrator preferences and system settings.
        </p>
      </div>

      <div className="grid grid-cols-1 gap-5 xl:grid-cols-[1fr_1fr]">
        {/* =====================================================
            ADMIN PROFILE
        ===================================================== */}

        <section className="rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
          <div className="mb-5 flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
              <UserRound size={18} />
            </div>

            <div>
              <h2 className="text-[14px] font-bold text-[#18211D]">
                Administrator Profile
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Update administrator account information.
              </p>
            </div>
          </div>

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <InputField
              label="Full Name"
              defaultValue="System Administrator"
            />

            <InputField
              label="Role"
              defaultValue="Super Administrator"
              disabled
            />

            <InputField
              label="Email Address"
              defaultValue="admin@teacollection.lk"
              icon={Mail}
            />

            <InputField
              label="Phone Number"
              defaultValue="+94 77 123 4567"
              icon={Phone}
            />
          </div>

          <div className="mt-5 flex justify-end">
            <button className="flex items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 py-2.5 text-[10px] font-semibold text-white transition hover:bg-[#095A26]">
              <Save size={14} />
              Save Changes
            </button>
          </div>
        </section>

        {/* =====================================================
            SYSTEM PREFERENCES
        ===================================================== */}

        <section className="rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
          <div className="mb-5 flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
              <Settings2 size={18} />
            </div>

            <div>
              <h2 className="text-[14px] font-bold text-[#18211D]">
                System Preferences
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Default preferences for the admin panel.
              </p>
            </div>
          </div>

          <div className="space-y-4">
            <SelectField
              label="Language"
              value={preferences.language}
              onChange={(e) =>
                setPreferences({
                  ...preferences,
                  language: e.target.value,
                })
              }
              options={["English", "Sinhala"]}
            />

            <SelectField
              label="Default Report Format"
              value={preferences.defaultReportFormat}
              onChange={(e) =>
                setPreferences({
                  ...preferences,
                  defaultReportFormat: e.target.value,
                })
              }
              options={["PDF", "Excel"]}
            />

            <div>
              <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-wide text-[#98A2B3]">
                Primary System Color
              </label>

              <div className="flex h-11 items-center justify-between rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-3">
                <span className="text-[10px] font-medium text-[#475467]">
                  #0B6B2D
                </span>

                <span className="h-6 w-6 rounded-lg bg-[#0B6B2D]" />
              </div>
            </div>
          </div>
        </section>

        {/* =====================================================
            NOTIFICATIONS
        ===================================================== */}

        <section className="rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
          <div className="mb-5 flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
              <Bell size={18} />
            </div>

            <div>
              <h2 className="text-[14px] font-bold text-[#18211D]">
                Notification Preferences
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Choose which administrative alerts you want to receive.
              </p>
            </div>
          </div>

          <div className="divide-y divide-[#EEF1EF]">
            <ToggleRow
              title="Pending Verification"
              description="Notify when new collection records require verification."
              checked={notifications.pendingVerification}
              onChange={() =>
                setNotifications({
                  ...notifications,
                  pendingVerification:
                    !notifications.pendingVerification,
                })
              }
            />

            <ToggleRow
              title="Rejected Collection"
              description="Notify when a collection record is rejected."
              checked={notifications.rejectedCollection}
              onChange={() =>
                setNotifications({
                  ...notifications,
                  rejectedCollection:
                    !notifications.rejectedCollection,
                })
              }
            />

            <ToggleRow
              title="Collector Inactivity"
              description="Alert when a collector becomes inactive."
              checked={notifications.collectorInactive}
              onChange={() =>
                setNotifications({
                  ...notifications,
                  collectorInactive:
                    !notifications.collectorInactive,
                })
              }
            />

            <ToggleRow
              title="Daily Summary"
              description="Receive a summary of daily tea collection activity."
              checked={notifications.dailySummary}
              onChange={() =>
                setNotifications({
                  ...notifications,
                  dailySummary: !notifications.dailySummary,
                })
              }
            />
          </div>
        </section>

        {/* =====================================================
            SECURITY
        ===================================================== */}

        <section className="rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
          <div className="mb-5 flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
              <ShieldCheck size={18} />
            </div>

            <div>
              <h2 className="text-[14px] font-bold text-[#18211D]">
                Security
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Manage administrator account security.
              </p>
            </div>
          </div>

          <div className="space-y-3">
            <SecurityAction
              icon={Lock}
              title="Change Password"
              description="Update your administrator account password."
              buttonText="Change"
            />

            <SecurityAction
              icon={ShieldCheck}
              title="Two-Factor Authentication"
              description="Add an additional security layer to the admin account."
              buttonText="Configure"
            />
          </div>
        </section>
      </div>

      {/* =====================================================
          ABOUT SYSTEM
      ===================================================== */}

      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white p-5 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">
        <div className="flex items-start gap-3">
          <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
            <Info size={18} />
          </div>

          <div className="flex-1">
            <h2 className="text-[14px] font-bold text-[#18211D]">
              Tea Collection Management System
            </h2>

            <p className="mt-1 text-[10px] leading-5 text-[#667085]">
              Digital management platform for farmer registration, collector
              operations, tea collection records, verification, traceability
              and reporting.
            </p>

            <div className="mt-4 flex flex-wrap gap-6">
              <AboutItem label="Version" value="1.0.0" />
              <AboutItem label="Platform" value="Admin Web Panel" />
              <AboutItem label="Frontend" value="React.js" />
              <AboutItem label="Backend" value="Node.js" />
            </div>
          </div>
        </div>
      </section>
    </div>
  );
};

/* =========================================================
   COMPONENTS
========================================================= */

const InputField = ({
  label,
  defaultValue,
  disabled = false,
  icon: Icon,
}) => {
  return (
    <div>
      <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-wide text-[#98A2B3]">
        {label}
      </label>

      <div
        className={`flex h-11 items-center gap-2 rounded-xl border border-[#E7ECE9] px-3 ${
          disabled ? "bg-[#F5F7F6]" : "bg-white"
        }`}
      >
        {Icon && (
          <Icon size={14} className="text-[#98A2B3]" />
        )}

        <input
          type="text"
          defaultValue={defaultValue}
          disabled={disabled}
          className="w-full bg-transparent text-[10px] text-[#475467] outline-none disabled:text-[#98A2B3]"
        />
      </div>
    </div>
  );
};

const SelectField = ({
  label,
  value,
  onChange,
  options,
}) => {
  return (
    <div>
      <label className="mb-1.5 block text-[9px] font-semibold uppercase tracking-wide text-[#98A2B3]">
        {label}
      </label>

      <select
        value={value}
        onChange={onChange}
        className="h-11 w-full rounded-xl border border-[#E7ECE9] bg-white px-3 text-[10px] text-[#475467] outline-none focus:border-[#0B6B2D]"
      >
        {options.map((option) => (
          <option key={option}>
            {option}
          </option>
        ))}
      </select>
    </div>
  );
};

const ToggleRow = ({
  title,
  description,
  checked,
  onChange,
}) => {
  return (
    <div className="flex items-center justify-between gap-5 py-4 first:pt-0 last:pb-0">
      <div>
        <p className="text-[11px] font-semibold text-[#18211D]">
          {title}
        </p>

        <p className="mt-1 text-[9px] leading-4 text-[#667085]">
          {description}
        </p>
      </div>

      <button
        type="button"
        onClick={onChange}
        className={`relative h-6 w-11 shrink-0 rounded-full transition ${
          checked
            ? "bg-[#0B6B2D]"
            : "bg-[#D0D5DD]"
        }`}
      >
        <span
          className={`absolute top-1 h-4 w-4 rounded-full bg-white shadow-sm transition-all ${
            checked ? "left-6" : "left-1"
          }`}
        />
      </button>
    </div>
  );
};

const SecurityAction = ({
  icon: Icon,
  title,
  description,
  buttonText,
}) => {
  return (
    <div className="flex items-center gap-3 rounded-xl border border-[#E7ECE9] p-4">
      <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[#F5F7F6] text-[#667085]">
        <Icon size={16} />
      </div>

      <div className="flex-1">
        <p className="text-[11px] font-semibold text-[#18211D]">
          {title}
        </p>

        <p className="mt-1 text-[9px] text-[#667085]">
          {description}
        </p>
      </div>

      <button className="rounded-lg border border-[#E7ECE9] bg-white px-3 py-2 text-[9px] font-semibold text-[#0B6B2D] transition hover:bg-[#EDF6F0]">
        {buttonText}
      </button>
    </div>
  );
};

const AboutItem = ({ label, value }) => {
  return (
    <div>
      <p className="text-[8px] font-semibold uppercase tracking-wide text-[#98A2B3]">
        {label}
      </p>

      <p className="mt-1 text-[10px] font-semibold text-[#475467]">
        {value}
      </p>
    </div>
  );
};

export default Settings;