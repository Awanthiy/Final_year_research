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

  const [showPassword, setShowPassword] = useState(false);

  const [isSaving, setIsSaving] = useState(false);

  const [error, setError] = useState("");

  const [success, setSuccess] = useState("");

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
      setError("Please fill in all required fields.");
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

      const response = await fetch(API_URL, {
        method: "POST",

        headers: {
          "Content-Type": "application/json",
        },

        body: JSON.stringify({
          full_name: formData.full_name.trim(),

          nic_number: formData.nic_number.trim(),

          phone_number: formData.phone_number.trim(),

          password: formData.password,
        }),
      });

      const data = await response.json();

      if (!response.ok || !data.success) {
        throw new Error(
          data.message || "Failed to create collector."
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
      console.error("Create collector error:", err);

      setError(
        err.message || "Could not create collector."
      );
    } finally {
      setIsSaving(false);
    }
  };

  return (
    <div className="w-full min-w-0">

      {/* =====================================================
          PAGE HEADER
      ===================================================== */}

      <div className="mb-5 flex flex-wrap items-center gap-3">

        <button
          type="button"
          onClick={() => navigate("/collectors")}
          className="
            flex h-10 w-10 shrink-0
            items-center justify-center
            rounded-xl
            border border-[#E7ECE9]
            bg-white
            text-[#667085]
            transition
            hover:bg-[#F8FAF9]
            hover:text-[#0B6B2D]
            active:scale-95
          "
        >
          <ArrowLeft size={17} />
        </button>

        <div className="min-w-0">
          <h1 className="text-[15px] font-bold text-[#18211D] sm:text-[17px]">
            Add New Collector
          </h1>

          <p className="mt-1 text-[9px] leading-4 text-[#667085] sm:text-[10px]">
            Create a collector account for tea
            collection operations.
          </p>
        </div>

      </div>

      {/* =====================================================
          SUCCESS
      ===================================================== */}

      {success && (
        <div className="
          mb-5
          flex items-start gap-2
          rounded-xl
          border border-[#B7DFC2]
          bg-[#F0F9F2]
          px-3 py-3
          sm:px-4
        ">

          <CheckCircle2
            size={15}
            className="mt-0.5 shrink-0 text-[#0B6B2D]"
          />

          <p className="
            break-words
            text-[10px]
            font-semibold
            leading-4
            text-[#0B6B2D]
          ">
            {success}
          </p>

        </div>
      )}

      {/* =====================================================
          ERROR
      ===================================================== */}

      {error && (
        <div className="
          mb-5
          rounded-xl
          border border-[#F7C5C1]
          bg-[#FFF4F3]
          px-3 py-3
          sm:px-4
        ">

          <p className="
            break-words
            text-[10px]
            font-semibold
            leading-4
            text-[#B42318]
          ">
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
          w-full
          overflow-hidden
          rounded-xl
          border border-[#E7ECE9]
          bg-white
          shadow-[0_1px_3px_rgba(16,24,40,0.03)]
          md:rounded-2xl
        "
      >

        {/* ===================================================
            FORM HEADER
        =================================================== */}

        <div className="
          border-b
          border-[#EEF1EF]
          px-4 py-4
          sm:px-6 sm:py-5
        ">

          <div className="flex items-center gap-3">

            <div className="
              flex
              h-10 w-10
              shrink-0
              items-center
              justify-center
              rounded-xl
              bg-[#EDF6F0]
              text-[#0B6B2D]
              sm:h-11 sm:w-11
            ">
              <UserRound size={20} />
            </div>

            <div className="min-w-0">

              <h2 className="
                text-[13px]
                font-bold
                text-[#18211D]
                sm:text-[14px]
              ">
                Collector Information
              </h2>

              <p className="
                mt-1
                text-[9px]
                leading-4
                text-[#667085]
              ">
                Enter the collector's account
                information.
              </p>

            </div>

          </div>

        </div>

        {/* ===================================================
            FORM FIELDS
        =================================================== */}

        <div className="
          grid
          grid-cols-1
          gap-4
          p-4
          sm:gap-5
          sm:p-5
          md:grid-cols-2
          md:p-6
        ">

          {/* =================================================
              FULL NAME
          ================================================= */}

          <InputField
            icon={UserRound}
            label="Full Name"
            name="full_name"
            value={formData.full_name}
            onChange={handleChange}
            placeholder="Enter collector full name"
          />

          {/* =================================================
              NIC
          ================================================= */}

          <InputField
            icon={CreditCard}
            label="NIC Number"
            name="nic_number"
            value={formData.nic_number}
            onChange={handleChange}
            placeholder="Enter NIC number"
          />

          {/* =================================================
              PHONE
          ================================================= */}

          <InputField
            icon={Phone}
            label="Phone Number"
            name="phone_number"
            value={formData.phone_number}
            onChange={handleChange}
            placeholder="07XXXXXXXX"
          />

          {/* =================================================
              PASSWORD
          ================================================= */}

          <div className="min-w-0">

            <label className="
              mb-2
              block
              text-[9px]
              font-semibold
              uppercase
              tracking-[0.04em]
              text-[#667085]
            ">
              Temporary Password

              <span className="ml-1 text-[#D92D20]">
                *
              </span>
            </label>

            <div className="
              flex
              h-12
              w-full
              min-w-0
              items-center
              rounded-xl
              border
              border-[#DDE5E0]
              bg-white
              transition
              focus-within:border-[#0B6B2D]
              focus-within:ring-2
              focus-within:ring-[#0B6B2D]/10
              sm:h-11
            ">

              <div className="
                flex
                h-full
                w-10
                shrink-0
                items-center
                justify-center
                text-[#98A2B3]
                sm:w-11
              ">
                <LockKeyhole size={15} />
              </div>

              <input
                type={
                  showPassword
                    ? "text"
                    : "password"
                }
                name="password"
                value={formData.password}
                onChange={handleChange}
                placeholder="Minimum 6 characters"
                className="
                  h-full
                  min-w-0
                  flex-1
                  border-none
                  bg-transparent
                  px-0
                  text-[11px]
                  text-[#18211D]
                  outline-none
                  placeholder:text-[#98A2B3]
                "
              />

              <button
                type="button"
                onClick={() =>
                  setShowPassword(
                    (previous) => !previous
                  )
                }
                className="
                  flex
                  h-full
                  w-10
                  shrink-0
                  items-center
                  justify-center
                  text-[#98A2B3]
                  transition
                  hover:text-[#0B6B2D]
                  sm:w-11
                "
                aria-label={
                  showPassword
                    ? "Hide password"
                    : "Show password"
                }
              >
                {showPassword ? (
                  <EyeOff size={15} />
                ) : (
                  <Eye size={15} />
                )}
              </button>

            </div>

            <p className="
              mt-1.5
              text-[8px]
              leading-3
              text-[#98A2B3]
            ">
              The collector can use this temporary
              password to access their account.
            </p>

          </div>

        </div>

        {/* =================================================
            ROUTE NOTE
        ================================================= */}

        <div className="
          mx-4
          mb-4
          rounded-xl
          border
          border-[#DDE8E0]
          bg-[#F8FBF9]
          px-3 py-3
          sm:mx-6
          sm:mb-6
          sm:px-4
        ">

          <p className="
            text-[10px]
            font-semibold
            text-[#18211D]
          ">
            Route Assignment
          </p>

          <p className="
            mt-1
            text-[9px]
            leading-4
            text-[#667085]
          ">
            The collection route will be assigned
            after creating the collector account.
            You can assign or change the route from
            the collector details page.
          </p>

        </div>

        {/* =================================================
            BUTTONS
        ================================================= */}

        <div className="
          flex
          flex-col-reverse
          gap-3
          border-t
          border-[#EEF1EF]
          bg-[#FAFBFA]
          px-4 py-4
          sm:flex-row
          sm:items-center
          sm:justify-end
          sm:px-6
        ">

          {/* CANCEL */}

          <button
            type="button"
            onClick={() =>
              navigate("/collectors")
            }
            disabled={isSaving}
            className="
              h-11
              w-full
              rounded-xl
              border
              border-[#E7ECE9]
              bg-white
              px-4
              text-[10px]
              font-semibold
              text-[#667085]
              transition
              hover:bg-[#F8FAF9]
              active:scale-[0.99]
              disabled:opacity-50
              sm:h-10
              sm:w-auto
            "
          >
            Cancel
          </button>

          {/* CREATE */}

          <button
            type="submit"
            disabled={isSaving}
            className="
              flex
              h-11
              w-full
              items-center
              justify-center
              gap-2
              rounded-xl
              bg-[#0B6B2D]
              px-4
              text-[10px]
              font-semibold
              text-white
              transition
              hover:bg-[#095A26]
              active:scale-[0.99]
              disabled:cursor-not-allowed
              disabled:opacity-60
              sm:h-10
              sm:w-auto
            "
          >

            {isSaving ? (
              <div className="
                h-4
                w-4
                animate-spin
                rounded-full
                border-2
                border-white/40
                border-t-white
              " />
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
    <div className="min-w-0">

      <label className="
        mb-2
        block
        text-[9px]
        font-semibold
        uppercase
        tracking-[0.04em]
        text-[#667085]
      ">
        {label}

        <span className="ml-1 text-[#D92D20]">
          *
        </span>
      </label>

      <div className="
        flex
        h-12
        w-full
        min-w-0
        items-center
        rounded-xl
        border
        border-[#DDE5E0]
        bg-white
        transition
        focus-within:border-[#0B6B2D]
        focus-within:ring-2
        focus-within:ring-[#0B6B2D]/10
        sm:h-11
      ">

        <div className="
          flex
          h-full
          w-10
          shrink-0
          items-center
          justify-center
          text-[#98A2B3]
          sm:w-11
        ">
          <Icon size={15} />
        </div>

        <input
          type="text"
          name={name}
          value={value}
          onChange={onChange}
          placeholder={placeholder}
          className="
            h-full
            min-w-0
            flex-1
            border-none
            bg-transparent
            pr-3
            text-[11px]
            text-[#18211D]
            outline-none
            placeholder:text-[#98A2B3]
          "
        />

      </div>

    </div>
  );
};

export default AddCollector; 