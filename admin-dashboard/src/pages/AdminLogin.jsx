import { useState } from "react";
import { useNavigate } from "react-router-dom";

import {
  Leaf,
  LockKeyhole,
  Eye,
  EyeOff,
  ShieldCheck,
  UserRound,
  LoaderCircle,
  AlertCircle,
} from "lucide-react";

import adminLoginImage from "../assets/images/adminlogin.jpg";

// ==========================================================
// API
// ==========================================================

const API_BASE_URL = "http://localhost:5000";

// ==========================================================
// ADMIN LOGIN
// ==========================================================

const AdminLogin = () => {
  const navigate = useNavigate();

  // ========================================================
  // STATE
  // ========================================================

  const [showPassword, setShowPassword] =
    useState(false);

  const [loading, setLoading] =
    useState(false);

  const [error, setError] =
    useState("");

  const [formData, setFormData] = useState({
    email: "",
    password: "",
    remember: false,
  });

  // ========================================================
  // HANDLE INPUT CHANGE
  // ========================================================

  const handleChange = (e) => {
    const {
      name,
      value,
      type,
      checked,
    } = e.target;

    setFormData((prev) => ({
      ...prev,
      [name]:
        type === "checkbox"
          ? checked
          : value,
    }));

    if (error) {
      setError("");
    }
  };

  // ========================================================
  // HANDLE LOGIN
  // ========================================================

  const handleSubmit = async (e) => {
    e.preventDefault();

    setError("");
    setLoading(true);

    try {
      // ----------------------------------------------------
      // LOGIN REQUEST
      // ----------------------------------------------------

      const response = await fetch(
        `${API_BASE_URL}/api/admin-auth/login`,
        {
          method: "POST",

          headers: {
            "Content-Type": "application/json",
          },

          body: JSON.stringify({
            email:
              formData.email.trim(),

            password:
              formData.password,
          }),
        }
      );

      // ----------------------------------------------------
      // READ RESPONSE
      // ----------------------------------------------------

      const data =
        await response.json();

      // ----------------------------------------------------
      // LOGIN FAILED
      // ----------------------------------------------------

      if (!response.ok) {
        setError(
          data.message ||
            "Invalid email or password"
        );

        return;
      }

      // ----------------------------------------------------
      // VALIDATE LOGIN RESPONSE
      // ----------------------------------------------------

      if (
        !data.success ||
        !data.token ||
        !data.admin
      ) {
        setError(
          "Invalid login response from server"
        );

        return;
      }

      // ----------------------------------------------------
      // CLEAR OLD AUTH DATA
      // ----------------------------------------------------

      localStorage.removeItem(
        "adminToken"
      );

      localStorage.removeItem(
        "adminData"
      );

      localStorage.removeItem(
        "admin"
      );

      localStorage.removeItem(
        "token"
      );

      sessionStorage.removeItem(
        "adminToken"
      );

      sessionStorage.removeItem(
        "adminData"
      );

      sessionStorage.removeItem(
        "admin"
      );

      sessionStorage.removeItem(
        "token"
      );

      // ----------------------------------------------------
      // SAVE NEW AUTH DATA
      // ----------------------------------------------------

      if (formData.remember) {
        // Remember Me ON
        // Save permanently in localStorage

        localStorage.setItem(
          "adminToken",
          data.token
        );

        localStorage.setItem(
          "adminData",
          JSON.stringify(data.admin)
        );
      } else {
        // Remember Me OFF
        // Save only for current browser session

        sessionStorage.setItem(
          "adminToken",
          data.token
        );

        sessionStorage.setItem(
          "adminData",
          JSON.stringify(data.admin)
        );
      }

      // ----------------------------------------------------
      // LOGIN SUCCESS
      // ----------------------------------------------------

      navigate("/", {
        replace: true,
      });
    } catch (err) {
      console.error(
        "Admin login error:",
        err
      );

      setError(
        "Unable to connect to the server. Please make sure the backend is running."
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
      {/* ===================================================
          MAIN LOGIN CARD
      =================================================== */}

      <div
        className="
          grid
          h-[640px]
          w-full
          max-w-[1120px]
          overflow-hidden
          rounded-[24px]
          border
          border-[#D5E0D8]
          bg-white
          shadow-[0_24px_65px_rgba(18,40,28,0.14)]
          lg:grid-cols-2
        "
      >
        {/* =================================================
            LEFT SIDE
        ================================================= */}

        <section
          className="
            relative
            hidden
            overflow-hidden
            lg:block
          "
        >
          {/* BACKGROUND IMAGE */}

          <img
            src={adminLoginImage}
            alt="Tea Collection Management Platform"
            className="
              absolute
              inset-0
              h-full
              w-full
              object-cover
            "
          />

          {/* IMAGE OVERLAY */}

          <div
            className="
              absolute
              inset-0
              bg-[#061C11]/28
            "
          />

          <div
            className="
              absolute
              inset-0
              bg-gradient-to-t
              from-[#03150C]/68
              via-transparent
              to-[#05170E]/10
            "
          />

          {/* LEFT CONTENT */}

          <div
            className="
              relative
              z-10
              flex
              h-full
              flex-col
              items-center
              justify-center
              px-10
              text-center
            "
          >
            <div className="-mt-14">
              <h1
                className="
                  text-[44px]
                  font-bold
                  tracking-[-0.045em]
                  text-white
                  xl:text-[48px]
                "
              >
                Welcome Back!
              </h1>

              <p
                className="
                  mx-auto
                  mt-4
                  max-w-[360px]
                  text-[17px]
                  leading-[1.5]
                  text-white/90
                "
              >
                Login to continue to your
                <br />
                admin account
              </p>
            </div>

            {/* SECURE ACCESS CARD */}

            <div
              className="
                absolute
                bottom-8
                left-1/2
                w-[430px]
                max-w-[calc(100%-60px)]
                -translate-x-1/2
                rounded-[18px]
                border
                border-white/25
                bg-[#082A19]/60
                px-6
                py-5
                text-left
                shadow-[0_16px_38px_rgba(0,0,0,0.18)]
                backdrop-blur-md
              "
            >
              <div
                className="
                  flex
                  items-center
                  gap-4
                "
              >
                <div
                  className="
                    flex
                    h-[58px]
                    w-[58px]
                    shrink-0
                    items-center
                    justify-center
                    rounded-full
                    bg-[#0B6B2D]/70
                    text-white
                  "
                >
                  <ShieldCheck
                    size={32}
                    strokeWidth={1.7}
                  />
                </div>

                <div>
                  <h3
                    className="
                      text-[16px]
                      font-bold
                      text-white
                    "
                  >
                    Secure Admin Access
                  </h3>

                  <p
                    className="
                      mt-1.5
                      text-[12px]
                      leading-5
                      text-white/80
                    "
                  >
                    Your data is protected with
                    <br />
                    advanced security.
                  </p>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* =================================================
            RIGHT SIDE
        ================================================= */}

        <section
          className="
            relative
            flex
            items-center
            justify-center
            bg-[#FCFDFC]
            px-8
            py-8
            sm:px-10
            lg:px-12
          "
        >
          {/* =================================================
              LOGIN CONTENT
          ================================================= */}

          <div
            className="
              w-full
              max-w-[400px]
            "
          >
            {/* ADMIN ICON */}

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
              <UserRound
                size={25}
                strokeWidth={1.8}
              />
            </div>

            {/* HEADING */}

            <div className="mt-4 text-center">
              <h1
                className="
                  text-[30px]
                  font-bold
                  tracking-[-0.04em]
                  text-[#0D3320]
                "
              >
                Admin Login
              </h1>

              <p
                className="
                  mt-2
                  text-[11px]
                  text-[#667085]
                "
              >
                Sign in to access the management dashboard
              </p>
            </div>

            {/* =================================================
                LOGIN FORM
            ================================================= */}

            <form
              onSubmit={handleSubmit}
              className="mt-7 space-y-4"
            >
              {/* =================================================
                  EMAIL
              ================================================= */}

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
                    value={formData.email}
                    onChange={handleChange}
                    placeholder="Enter your email"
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

              {/* =================================================
                  PASSWORD
              ================================================= */}

              <div>
                <label
                  htmlFor="password"
                  className="
                    mb-1.5
                    block
                    text-[10px]
                    font-semibold
                    text-[#27352D]
                  "
                >
                  Password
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
                    id="password"
                    type={
                      showPassword
                        ? "text"
                        : "password"
                    }
                    name="password"
                    value={formData.password}
                    onChange={handleChange}
                    placeholder="Enter your password"
                    required
                    disabled={loading}
                    autoComplete="current-password"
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

                  {/* SHOW / HIDE PASSWORD */}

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

              {/* =================================================
                  ERROR MESSAGE
              ================================================= */}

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

              {/* =================================================
                  REMEMBER ME
              ================================================= */}

              <div
                className="
                  flex
                  items-center
                  justify-between
                "
              >
                <label
                  className="
                    flex
                    cursor-pointer
                    items-center
                    gap-2
                  "
                >
                  <input
                    type="checkbox"
                    name="remember"
                    checked={
                      formData.remember
                    }
                    onChange={handleChange}
                    disabled={loading}
                    className="
                      h-3.5
                      w-3.5
                      accent-[#0B6B2D]
                    "
                  />

                  <span
                    className="
                      text-[10px]
                      text-[#667085]
                    "
                  >
                    Remember me
                  </span>
                </label>

                {/* FORGOT PASSWORD */}

                <button
                  type="button"
                  disabled={loading}
                  onClick={() => {
                    setError(
                      "Please contact the system administrator to reset your password."
                    );
                  }}
                  className="
                    text-[10px]
                    font-semibold
                    text-[#0B6B2D]
                    transition
                    hover:text-[#075523]
                    disabled:cursor-not-allowed
                    disabled:opacity-50
                  "
                >
                  Forgot password?
                </button>
              </div>

              {/* =================================================
                  LOGIN BUTTON
              ================================================= */}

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

                    Signing in...
                  </>
                ) : (
                  <>
                    <LockKeyhole
                      size={16}
                    />

                    Login
                  </>
                )}
              </button>
            </form>

            {/* =================================================
                DIVIDER
            ================================================= */}

            <div
              className="
                my-4
                flex
                items-center
                gap-3
              "
            >
              <div
                className="
                  h-px
                  flex-1
                  bg-[#E5EAE7]
                "
              />

              <Leaf
                size={13}
                className="text-[#67C932]"
                fill="#67C932"
              />

              <div
                className="
                  h-px
                  flex-1
                  bg-[#E5EAE7]
                "
              />
            </div>

            {/* =================================================
                AUTHORIZED ACCESS
            ================================================= */}

            <div
              className="
                rounded-xl
                border
                border-[#D9E8DE]
                bg-[#F2F8F4]
                px-3.5
                py-2.5
              "
            >
              <div
                className="
                  flex
                  items-center
                  gap-3
                "
              >
                <div
                  className="
                    flex
                    h-8
                    w-8
                    shrink-0
                    items-center
                    justify-center
                    rounded-lg
                    bg-[#E1F1E6]
                    text-[#0B6B2D]
                  "
                >
                  <ShieldCheck
                    size={15}
                  />
                </div>

                <div>
                  <p
                    className="
                      text-[9px]
                      font-bold
                      text-[#23402E]
                    "
                  >
                    Authorized Access Only
                  </p>

                  <p
                    className="
                      mt-0.5
                      text-[7px]
                      leading-3
                      text-[#667085]
                    "
                  >
                    This system is restricted to authorized administrators.
                  </p>
                </div>
              </div>
            </div>

            {/* =================================================
                FOOTER
            ================================================= */}

            <p
              className="
                mt-4
                text-center
                text-[7px]
                text-[#98A2B3]
              "
            >
              Tea Collection Management Platform
              {" · "}
              Admin Portal
            </p>
          </div>
        </section>
      </div>
    </div>
  );
};

export default AdminLogin;
