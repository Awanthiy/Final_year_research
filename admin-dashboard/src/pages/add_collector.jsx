import {
  ArrowLeft,
  UserRound,
  CreditCard,
  Phone,
  LockKeyhole,
  Save,
  CheckCircle2,
  Eye,
  EyeOff,
} from "lucide-react";

import { useState } from "react";
import { useNavigate } from "react-router-dom";

const API_URL =
  "https://final-year-research-rust.vercel.app/api/admin/collectors";

const AddCollector = () => {
  const navigate = useNavigate();

  const [formData, setFormData] = useState({
    full_name: "",
    nic_number: "",
    phone_number: "",
    password: "",
  });

  const [showPassword, setShowPassword] =
    useState(false);

  const [isSaving, setIsSaving] =
    useState(false);

  const [error, setError] =
    useState("");

  const [success, setSuccess] =
    useState("");

  // =========================================================
  // INPUT CHANGE
  // =========================================================

  const handleChange = (event) => {
    const { name, value } = event.target;

    setFormData((previous) => ({
      ...previous,
      [name]: value,
    }));

    setError("");
  };

  // =========================================================
  // SUBMIT
  // =========================================================

  const handleSubmit = async (event) => {
    event.preventDefault();

    setError("");
    setSuccess("");

    if (
      !formData.full_name.trim() ||
      !formData.nic_number.trim() ||
      !formData.phone_number.trim() ||
      !formData.password
    ) {
      setError(
        "Please fill in all required fields."
      );

      return;
    }

    if (formData.password.length < 6) {
      setError(
        "Temporary password must contain at least 6 characters."
      );

      return;
    }

    try {
      setIsSaving(true);

      const response = await fetch(
        API_URL,
        {
          method: "POST",

          headers: {
            "Content-Type":
              "application/json",
          },

          body: JSON.stringify({
            full_name:
              formData.full_name.trim(),

            nic_number:
              formData.nic_number.trim(),

            phone_number:
              formData.phone_number.trim(),

            password:
              formData.password,
          }),
        }
      );

      const data = await response.json();

      if (
        !response.ok ||
        !data.success
      ) {
        throw new Error(
          data.message ||
            "Failed to create collector."
        );
      }

      setSuccess(
        `${data.collector.collector_id} created successfully.`
      );

      // Go directly to the new collector details page
      setTimeout(() => {
        navigate(
          `/collectors/${data.collector.collector_id}`
        );
      }, 1000);
    } catch (err) {
      console.error(
        "Create collector error:",
        err
      );

      setError(
        err.message ||
          "Could not create collector."
      );
    } finally {
      setIsSaving(false);
    }
  };

  return (
    <div className="w-full">

      {/* =====================================================
          PAGE HEADER
      ===================================================== */}

      <div className="mb-5 flex items-center gap-3">

        <button
          type="button"
          onClick={() =>
            navigate("/collectors")
          }
          className="
            flex h-10 w-10
            items-center justify-center
            rounded-xl
            border border-[#E7ECE9]
            bg-white
            text-[#667085]
            transition
            hover:bg-[#F8FAF9]
            hover:text-[#0B6B2D]
          "
        >
          <ArrowLeft size={17} />
        </button>

        <div>
          <h1 className="text-[17px] font-bold text-[#18211D]">
            Add New Collector
          </h1>

          <p className="mt-1 text-[10px] text-[#667085]">
            Create a collector account for tea
            collection operations.
          </p>
        </div>

      </div>

      {/* =====================================================
          SUCCESS
      ===================================================== */}

      {success && (
        <div className="mb-5 flex items-center gap-2 rounded-xl border border-[#B7DFC2] bg-[#F0F9F2] px-4 py-3">

          <CheckCircle2
            size={15}
            className="text-[#0B6B2D]"
          />

          <p className="text-[10px] font-semibold text-[#0B6B2D]">
            {success}
          </p>

        </div>
      )}

      {/* =====================================================
          ERROR
      ===================================================== */}

      {error && (
        <div className="mb-5 rounded-xl border border-[#F7C5C1] bg-[#FFF4F3] px-4 py-3">

          <p className="text-[10px] font-semibold text-[#B42318]">
            {error}
          </p>

        </div>
      )}

      {/* =====================================================
          FORM
      ===================================================== */}

      <form
        onSubmit={handleSubmit}
        className="
          overflow-hidden
          rounded-2xl
          border border-[#E7ECE9]
          bg-white
          shadow-[0_1px_3px_rgba(16,24,40,0.03)]
        "
      >

        {/* FORM HEADER */}

        <div className="border-b border-[#EEF1EF] px-6 py-5">

          <div className="flex items-center gap-3">

            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
              <UserRound size={20} />
            </div>

            <div>
              <h2 className="text-[14px] font-bold text-[#18211D]">
                Collector Information
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Enter the collector's account
                information.
              </p>
            </div>

          </div>

        </div>

        {/* FORM FIELDS */}

        <div className="grid grid-cols-1 gap-5 p-6 md:grid-cols-2">

          {/* FULL NAME */}

          <InputField
            icon={UserRound}
            label="Full Name"
            name="full_name"
            value={formData.full_name}
            onChange={handleChange}
            placeholder="Enter collector full name"
          />

          {/* NIC */}

          <InputField
            icon={CreditCard}
            label="NIC Number"
            name="nic_number"
            value={formData.nic_number}
            onChange={handleChange}
            placeholder="Enter NIC number"
          />

          {/* PHONE */}

          <InputField
            icon={Phone}
            label="Phone Number"
            name="phone_number"
            value={formData.phone_number}
            onChange={handleChange}
            placeholder="07XXXXXXXX"
          />

          {/* PASSWORD */}

          <div>
            <label className="mb-2 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]">
              Temporary Password
              <span className="ml-1 text-[#D92D20]">
                *
              </span>
            </label>

            <div className="flex h-11 items-center rounded-xl border border-[#DDE5E0] bg-white transition focus-within:border-[#0B6B2D]">

              <div className="flex h-full w-11 shrink-0 items-center justify-center text-[#98A2B3]">
                <LockKeyhole size={15} />
              </div>

              <input
                type={
                  showPassword
                    ? "text"
                    : "password"
                }
                name="password"
                value={
                  formData.password
                }
                onChange={handleChange}
                placeholder="Minimum 6 characters"
                className="h-full min-w-0 flex-1 border-none bg-transparent text-[11px] text-[#18211D] outline-none placeholder:text-[#98A2B3]"
              />

              <button
                type="button"
                onClick={() =>
                  setShowPassword(
                    (previous) =>
                      !previous
                  )
                }
                className="flex h-full w-11 items-center justify-center text-[#98A2B3] transition hover:text-[#0B6B2D]"
              >
                {showPassword ? (
                  <EyeOff size={15} />
                ) : (
                  <Eye size={15} />
                )}
              </button>

            </div>

            <p className="mt-1.5 text-[8px] text-[#98A2B3]">
              The collector can use this
              temporary password to access
              their account.
            </p>
          </div>

        </div>

        {/* =================================================
            ROUTE NOTE
        ================================================= */}

        <div className="mx-6 mb-6 rounded-xl border border-[#DDE8E0] bg-[#F8FBF9] px-4 py-3">

          <p className="text-[10px] font-semibold text-[#18211D]">
            Route Assignment
          </p>

          <p className="mt-1 text-[9px] leading-4 text-[#667085]">
            The collection route will be
            assigned after creating the
            collector account. You can assign
            or change the route from the
            collector details page.
          </p>

        </div>

        {/* =================================================
            BUTTONS
        ================================================= */}

        <div className="flex items-center justify-end gap-2 border-t border-[#EEF1EF] bg-[#FAFBFA] px-6 py-4">

          <button
            type="button"
            onClick={() =>
              navigate("/collectors")
            }
            disabled={isSaving}
            className="
              h-10 rounded-xl
              border border-[#E7ECE9]
              bg-white px-4
              text-[10px] font-semibold
              text-[#667085]
              transition
              hover:bg-[#F8FAF9]
              disabled:opacity-50
            "
          >
            Cancel
          </button>

          <button
            type="submit"
            disabled={isSaving}
            className="
              flex h-10 items-center gap-2
              rounded-xl
              bg-[#0B6B2D]
              px-4
              text-[10px] font-semibold
              text-white
              transition
              hover:bg-[#095A26]
              disabled:cursor-not-allowed
              disabled:opacity-60
            "
          >

            {isSaving ? (
              <div className="h-4 w-4 animate-spin rounded-full border-2 border-white/40 border-t-white" />
            ) : (
              <Save size={14} />
            )}

            {isSaving
              ? "Creating..."
              : "Create Collector"}

          </button>

        </div>

      </form>

    </div>
  );
};

/* =========================================================
   INPUT FIELD
========================================================= */

const InputField = ({
  icon: Icon,
  label,
  name,
  value,
  onChange,
  placeholder,
}) => {
  return (
    <div>

      <label className="mb-2 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]">
        {label}

        <span className="ml-1 text-[#D92D20]">
          *
        </span>
      </label>

      <div className="flex h-11 items-center rounded-xl border border-[#DDE5E0] bg-white transition focus-within:border-[#0B6B2D]">

        <div className="flex h-full w-11 shrink-0 items-center justify-center text-[#98A2B3]">
          <Icon size={15} />
        </div>

        <input
          type="text"
          name={name}
          value={value}
          onChange={onChange}
          placeholder={placeholder}
          className="h-full min-w-0 flex-1 border-none bg-transparent pr-3 text-[11px] text-[#18211D] outline-none placeholder:text-[#98A2B3]"
        />

      </div>

    </div>
  );
};

export default AddCollector;