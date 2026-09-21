import { useState } from "react";
import { useNavigate } from "react-router-dom";

import {
  MessageSquareLock,
  UserRound,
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
// ADMIN FORGOT PASSWORD
// ==========================================================

const ForgotPassword = () => {
  const navigate = useNavigate();

  const [email, setEmail] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  // ========================================================
  // HANDLE SUBMIT
  // ========================================================

  const handleSubmit = async (e) => {
    e.preventDefault();

    setError("");

    const cleanEmail = email.trim();

    if (!cleanEmail) {
      setError("Please enter your admin email address.");
      return;
    }

    setLoading(true);

    try {
      const response = await fetch(
        `${API_BASE_URL}/api/admin-auth/forgot-password`,
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            email: cleanEmail,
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
            "Unable to send OTP. Please try again."
        );
        return;
      }

      // ====================================================
      // OTP SENT
      // ====================================================

      navigate("/admin/reset-password", {
        state: {
          email: cleanEmail,
        },
      });
    } catch (err) {
      console.error(
        "Forgot password error:",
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
        {/* BACK TO LOGIN */}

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
          <MessageSquareLock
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
            Forgot Password?
          </h1>

          <p
            className="
              mt-2
              text-[11px]
              text-[#667085]
            "
          >
            Enter your admin email and we'll send a one-time
            <br />
            password (OTP) to your registered phone number.
          </p>
        </div>

        {/* FORM */}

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

            <div className="relative">
              <UserRound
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
                id="email"
                type="email"
                name="email"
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
                  pl-11
                  pr-4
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

          {/* SEND OTP */}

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
                Sending OTP...
              </>
            ) : (
              <>
                <MessageSquareLock size={16} />
                Send OTP
              </>
            )}
          </button>
        </form>
      </div>
    </div>
  );
};

export default ForgotPassword;