import { useState } from "react";
import { useLocation, useNavigate } from "react-router-dom";

import {
  ShieldCheck,
  LockKeyhole,
  Eye,
  EyeOff,
  LoaderCircle,
  AlertCircle,
  ArrowLeft,
} from "lucide-react";

// ==========================================================
// API
// ==========================================================

const API_BASE_URL =
  import.meta.env.VITE_API_BASE_URL || "https://final-year-research-rust.vercel.app";

// ==========================================================
// ADMIN RESET PASSWORD
// ==========================================================

const ResetPassword = () => {
  const navigate = useNavigate();
  const location = useLocation();

  const emailFromState =
    location.state?.email || "";

  // ========================================================
  // STATE
  // ========================================================

  const [email, setEmail] =
    useState(emailFromState);

  const [otp, setOtp] =
    useState("");

  const [newPassword, setNewPassword] =
    useState("");

  const [confirmPassword, setConfirmPassword] =
    useState("");

  const [showPassword, setShowPassword] =
    useState(false);

  const [loading, setLoading] =
    useState(false);

  const [error, setError] =
    useState("");

  const [success, setSuccess] =
    useState(false);

  // ========================================================
  // HANDLE SUBMIT
  // ========================================================

  const handleSubmit = async (e) => {
    e.preventDefault();

    setError("");

    const cleanEmail = email.trim();
    const cleanOtp = otp.trim();

    if (!cleanEmail) {
      setError("Please enter your email address.");
      return;
    }

    if (!cleanOtp || cleanOtp.length !== 6) {
      setError("Please enter the 6-digit OTP.");
      return;
    }

    if (!newPassword) {
      setError("Please enter a new password.");
      return;
    }

    if (newPassword.length < 6) {
      setError(
        "Password must be at least 6 characters."
      );
      return;
    }

    if (newPassword !== confirmPassword) {
      setError("Passwords do not match.");
      return;
    }

    setLoading(true);

    try {
      const response = await fetch(
        `${API_BASE_URL}/api/admin-auth/reset-password`,
        {
          method: "POST",

          headers: {
            "Content-Type": "application/json",
          },

          body: JSON.stringify({
            email: cleanEmail,
            otp: cleanOtp,
            newPassword,
          }),
        }
      );

      let data = {};

      try {
        data = await response.json();
      } catch {
        data = {};
      }

      if (!response.ok || !data.success) {
        setError(
          data.message ||
            "Failed to reset password."
        );
        return;
      }

      // ====================================================
      // SUCCESS
      // ====================================================

      setSuccess(true);

      setTimeout(() => {
        // FIXED ROUTE
        navigate("/login", {
          replace: true,
        });
      }, 1800);
    } catch (err) {
      console.error(
        "Reset password error:",
        err
      );

      setError(
        "Unable to connect to the server. Please check your backend connection."
      );
    } finally {
      setLoading(false);
    }
  };

  // ========================================================
  // UI
  // ========================================================

  return (
    <div
      className="
        flex
        min-h-screen
        items-center
        justify-center
        bg-[#E7EEE9]
        px-5
        py-6
      "
    >
      <div
        className="
          w-full
          max-w-[440px]
          rounded-[24px]
          border
          border-[#D5E0D8]
          bg-white
          px-8
          py-9
          shadow-[0_24px_65px_rgba(18,40,28,0.14)]
          sm:px-10
        "
      >
        {/* =================================================
            BACK TO LOGIN
        ================================================= */}

        <button
          type="button"
          onClick={() => navigate("/login")}
          disabled={loading}
          className="
            mb-5
            flex
            items-center
            gap-1.5
            text-[11px]
            font-semibold
            text-[#0B6B2D]
            transition
            hover:text-[#075523]
            disabled:cursor-not-allowed
          "
        >
          <ArrowLeft size={14} />
          Back to login
        </button>

        {/* ICON */}

        <div
          className="
            mx-auto
            flex
            h-[54px]
            w-[54px]
            items-center
            justify-center
            rounded-full
            bg-[#E8F3EB]
            text-[#0B6B2D]
          "
        >
          <ShieldCheck
            size={25}
            strokeWidth={1.8}
          />
        </div>

        {/* HEADING */}

        <div className="mt-4 text-center">
          <h1
            className="
              text-[26px]
              font-bold
              tracking-[-0.04em]
              text-[#0D3320]
            "
          >
            Reset Password
          </h1>

          <p
            className="
              mt-2
              text-[11px]
              text-[#667085]
            "
          >
            Enter the OTP sent to your registered phone
            <br />
            number and choose a new password.
          </p>
        </div>

        {/* =================================================
            SUCCESS
        ================================================= */}

        {success ? (
          <div
            className="
              mt-7
              rounded-[12px]
              border
              border-[#BFE3C9]
              bg-[#F2F8F4]
              px-4
              py-5
              text-center
            "
          >
            <p
              className="
                text-[12px]
                font-semibold
                text-[#0D3320]
              "
            >
              Password reset successful!
            </p>

            <p
              className="
                mt-1
                text-[10px]
                text-[#667085]
              "
            >
              Redirecting you to login...
            </p>
          </div>
        ) : (
          <form
            onSubmit={handleSubmit}
            className="mt-7 space-y-4"
          >
            {/* EMAIL */}

            <div>
              <label
                htmlFor="email"
                className="
                  mb-1.5
                  block
                  text-[10px]
                  font-semibold
                  text-[#27352D]
                "
              >
                Email Address
              </label>

              <input
                id="email"
                type="email"
                value={email}
                onChange={(e) => {
                  setEmail(e.target.value);

                  if (error) {
                    setError("");
                  }
                }}
                placeholder="Enter your admin email"
                required
                disabled={loading}
                autoComplete="email"
                className="
                  h-[52px]
                  w-full
                  rounded-[12px]
                  border
                  border-[#D6DED8]
                  bg-white
                  px-4
                  text-[11px]
                  text-[#17211C]
                  outline-none
                  transition-all
                  placeholder:text-[#939B96]
                  hover:border-[#BCCBC1]
                  focus:border-[#0B6B2D]
                  focus:ring-4
                  focus:ring-[#0B6B2D]/10
                  disabled:cursor-not-allowed
                  disabled:bg-[#F5F7F5]
                "
              />
            </div>

            {/* OTP */}

            <div>
              <label
                htmlFor="otp"
                className="
                  mb-1.5
                  block
                  text-[10px]
                  font-semibold
                  text-[#27352D]
                "
              >
                OTP Code
              </label>

              <input
                id="otp"
                type="text"
                inputMode="numeric"
                maxLength={6}
                value={otp}
                onChange={(e) => {
                  setOtp(
                    e.target.value.replace(
                      /\D/g,
                      ""
                    )
                  );

                  if (error) {
                    setError("");
                  }
                }}
                placeholder="6-digit code"
                required
                disabled={loading}
                className="
                  h-[52px]
                  w-full
                  rounded-[12px]
                  border
                  border-[#D6DED8]
                  bg-white
                  px-4
                  text-center
                  text-[16px]
                  tracking-[0.4em]
                  text-[#17211C]
                  outline-none
                  transition-all
                  placeholder:text-[11px]
                  placeholder:tracking-normal
                  placeholder:text-[#939B96]
                  hover:border-[#BCCBC1]
                  focus:border-[#0B6B2D]
                  focus:ring-4
                  focus:ring-[#0B6B2D]/10
                  disabled:cursor-not-allowed
                  disabled:bg-[#F5F7F5]
                "
              />
            </div>

            {/* NEW PASSWORD */}

            <div>
              <label
                htmlFor="newPassword"
                className="
                  mb-1.5
                  block
                  text-[10px]
                  font-semibold
                  text-[#27352D]
                "
              >
                New Password
              </label>

              <div className="relative">
                <LockKeyhole
                  size={17}
                  className="
                    absolute
                    left-4
                    top-1/2
                    -translate-y-1/2
                    text-[#0B6B2D]
                  "
                />

                <input
                  id="newPassword"
                  type={
                    showPassword
                      ? "text"
                      : "password"
                  }
                  value={newPassword}
                  onChange={(e) => {
                    setNewPassword(
                      e.target.value
                    );

                    if (error) {
                      setError("");
                    }
                  }}
                  placeholder="Enter new password"
                  required
                  disabled={loading}
                  autoComplete="new-password"
                  className="
                    h-[52px]
                    w-full
                    rounded-[12px]
                    border
                    border-[#D6DED8]
                    bg-white
                    pl-11
                    pr-11
                    text-[11px]
                    text-[#17211C]
                    outline-none
                    transition-all
                    placeholder:text-[#939B96]
                    hover:border-[#BCCBC1]
                    focus:border-[#0B6B2D]
                    focus:ring-4
                    focus:ring-[#0B6B2D]/10
                    disabled:cursor-not-allowed
                    disabled:bg-[#F5F7F5]
                  "
                />

                <button
                  type="button"
                  disabled={loading}
                  aria-label={
                    showPassword
                      ? "Hide password"
                      : "Show password"
                  }
                  onClick={() =>
                    setShowPassword(
                      (prev) => !prev
                    )
                  }
                  className="
                    absolute
                    right-4
                    top-1/2
                    -translate-y-1/2
                    text-[#7B857F]
                    transition
                    hover:text-[#0B6B2D]
                    disabled:cursor-not-allowed
                  "
                >
                  {showPassword ? (
                    <EyeOff size={17} />
                  ) : (
                    <Eye size={17} />
                  )}
                </button>
              </div>
            </div>

            {/* CONFIRM PASSWORD */}

            <div>
              <label
                htmlFor="confirmPassword"
                className="
                  mb-1.5
                  block
                  text-[10px]
                  font-semibold
                  text-[#27352D]
                "
              >
                Confirm New Password
              </label>

              <input
                id="confirmPassword"
                type={
                  showPassword
                    ? "text"
                    : "password"
                }
                value={confirmPassword}
                onChange={(e) => {
                  setConfirmPassword(
                    e.target.value
                  );

                  if (error) {
                    setError("");
                  }
                }}
                placeholder="Re-enter new password"
                required
                disabled={loading}
                autoComplete="new-password"
                className="
                  h-[52px]
                  w-full
                  rounded-[12px]
                  border
                  border-[#D6DED8]
                  bg-white
                  px-4
                  text-[11px]
                  text-[#17211C]
                  outline-none
                  transition-all
                  placeholder:text-[#939B96]
                  hover:border-[#BCCBC1]
                  focus:border-[#0B6B2D]
                  focus:ring-4
                  focus:ring-[#0B6B2D]/10
                  disabled:cursor-not-allowed
                  disabled:bg-[#F5F7F5]
                "
              />
            </div>

            {/* ERROR */}

            {error && (
              <div
                className="
                  flex
                  items-start
                  gap-2.5
                  rounded-[10px]
                  border
                  border-[#F1CACA]
                  bg-[#FFF4F4]
                  px-3.5
                  py-3
                "
              >
                <AlertCircle
                  size={16}
                  className="
                    mt-0.5
                    shrink-0
                    text-[#C0392B]
                  "
                />

                <p
                  className="
                    text-[10px]
                    leading-4
                    text-[#B42318]
                  "
                >
                  {error}
                </p>
              </div>
            )}

            {/* SUBMIT */}

            <button
              type="submit"
              disabled={loading}
              className="
                flex
                h-[52px]
                w-full
                items-center
                justify-center
                gap-2.5
                rounded-[12px]
                bg-[#0B6B2D]
                text-[12px]
                font-semibold
                text-white
                shadow-[0_8px_20px_rgba(11,107,45,0.18)]
                transition-all
                duration-200
                hover:bg-[#075523]
                hover:shadow-[0_11px_25px_rgba(11,107,45,0.23)]
                active:scale-[0.995]
                disabled:cursor-not-allowed
                disabled:opacity-70
              "
            >
              {loading ? (
                <>
                  <LoaderCircle
                    size={17}
                    className="animate-spin"
                  />
                  Resetting...
                </>
              ) : (
                <>
                  <LockKeyhole size={16} />
                  Reset Password
                </>
              )}
            </button>
          </form>
        )}
      </div>
    </div>
  );
};

export default ResetPassword;