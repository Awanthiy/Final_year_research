import { useState } from "react";
import { useNavigate } from "react-router-dom";
import {
  Leaf,
  Mail,
  LockKeyhole,
  Eye,
  EyeOff,
  ShieldCheck,
  ArrowRight,
  UserRound,
} from "lucide-react";

import adminLoginImage from "../assets/images/adminlogin.jpg";

const AdminLogin = () => {
  const navigate = useNavigate();

  const [showPassword, setShowPassword] = useState(false);

  const [formData, setFormData] = useState({
    email: "",
    password: "",
    remember: false,
  });

  const handleChange = (e) => {
    const { name, value, type, checked } = e.target;

    setFormData((prev) => ({
      ...prev,
      [name]: type === "checkbox" ? checked : value,
    }));
  };

  const handleSubmit = (e) => {
    e.preventDefault();

    // Temporary frontend login
    console.log("Admin Login:", formData);

    // Later backend auth connect karama
    // successful login ekakin passe meka call karanna
    navigate("/");
  };

  return (
    <div className="flex min-h-screen items-center justify-center bg-[#F4F7F5] px-6 py-8">
      {/* MAIN CARD */}
      <div
        className="
          grid
          h-[680px]
          w-full
          max-w-[1180px]
          overflow-hidden
          rounded-[24px]
          border border-[#E3EAE5]
          bg-white
          shadow-[0_20px_55px_rgba(18,40,28,0.12)]
          lg:grid-cols-[1fr_0.92fr]
        "
      >
        {/* =====================================================
            LEFT SIDE - IMAGE / BRANDING
        ===================================================== */}
        <section className="relative hidden overflow-hidden lg:block">
          {/* Background Image */}
          <img
            src={adminLoginImage}
            alt="Tea Collection Management Platform"
            className="absolute inset-0 h-full w-full object-cover"
          />

          {/* Overlay */}
          <div className="absolute inset-0 bg-[#052F1B]/55" />

          <div className="absolute inset-0 bg-gradient-to-t from-[#041F13]/88 via-[#052F1B]/22 to-[#041F13]/16" />

          {/* Content */}
          <div className="relative z-10 flex h-full flex-col px-10 py-9">
            {/* Brand */}
            <div className="flex items-center gap-3">
              <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-white text-[#0B6B2D] shadow-md">
                <Leaf size={23} strokeWidth={2.2} />
              </div>

              <div>
                <h2 className="text-[15px] font-bold leading-tight text-white">
                  Tea Collection
                </h2>

                <p className="mt-1 text-[9px] font-semibold text-[#79DA3D]">
                  Management Platform
                </p>
              </div>
            </div>

            {/* Hero */}
            <div className="my-auto max-w-[440px]">
              <h1 className="text-[40px] font-bold leading-[1.05] tracking-[-0.04em] text-white">
                Tea Collection
              </h1>

              <h2 className="mt-3 text-[27px] font-bold tracking-[-0.03em] text-[#72D93A]">
                Management Platform
              </h2>

              {/* Divider */}
              <div className="mt-8 flex items-center gap-4">
                <div className="h-px w-24 bg-[#72D93A]/80" />

                <Leaf
                  size={19}
                  className="text-[#72D93A]"
                  fill="#72D93A"
                />

                <div className="h-px w-24 bg-[#72D93A]/80" />
              </div>

              <p className="mt-7 max-w-[390px] text-[13px] leading-6 text-white/80">
                Efficient tea collection system for farmers and tea collectors.
              </p>
            </div>

            {/* Bottom Security */}
            <div className="flex items-center justify-between border-t border-white/10 pt-4">
              <div className="flex items-center gap-2 text-white/60">
                <ShieldCheck size={14} />

                <span className="text-[9px]">
                  Secure Administration Access
                </span>
              </div>

              <span className="text-[9px] text-white/45">
                Version 1.0
              </span>
            </div>
          </div>
        </section>

        {/* =====================================================
            RIGHT SIDE - LOGIN FORM
        ===================================================== */}
        <section className="flex items-center justify-center px-8 py-8 sm:px-12 lg:px-14">
          <div className="w-full max-w-[390px]">
            {/* Mobile Brand */}
            <div className="mb-8 flex items-center gap-3 lg:hidden">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#0B6B2D] text-white">
                <Leaf size={21} />
              </div>

              <div>
                <p className="text-[14px] font-bold text-[#17211C]">
                  Tea Collection
                </p>

                <p className="text-[9px] text-[#667085]">
                  Management Platform
                </p>
              </div>
            </div>

            {/* Admin Icon */}
            <div className="mx-auto flex h-[58px] w-[58px] items-center justify-center rounded-full bg-[#E8F3EB] text-[#0B6B2D]">
              <UserRound size={27} strokeWidth={1.8} />
            </div>

            {/* Heading */}
            <div className="mt-4 text-center">
              <h1 className="text-[28px] font-bold tracking-[-0.04em] text-[#123D24]">
                Admin Login
              </h1>

              <p className="mt-2 text-[11px] text-[#667085]">
                Sign in to access the management dashboard
              </p>
            </div>

            {/* Form */}
            <form
              onSubmit={handleSubmit}
              className="mt-7 space-y-4"
            >
              {/* EMAIL */}
              <div>
                <label
                  htmlFor="email"
                  className="mb-2 block text-[11px] font-semibold text-[#27352D]"
                >
                  Email Address
                </label>

                <div className="relative">
                  <Mail
                    size={16}
                    className="absolute left-4 top-1/2 -translate-y-1/2 text-[#98A2B3]"
                  />

                  <input
                    id="email"
                    type="email"
                    name="email"
                    value={formData.email}
                    onChange={handleChange}
                    placeholder="Enter your email"
                    required
                    className="
                      h-[50px]
                      w-full
                      rounded-xl
                      border border-[#D8E1DB]
                      bg-[#FAFCFB]
                      pl-11 pr-4
                      text-[11px]
                      text-[#17211C]
                      outline-none
                      transition
                      placeholder:text-[#A4ADA7]
                      focus:border-[#0B6B2D]
                      focus:bg-white
                      focus:ring-4
                      focus:ring-[#0B6B2D]/10
                    "
                  />
                </div>
              </div>

              {/* PASSWORD */}
              <div>
                <label
                  htmlFor="password"
                  className="mb-2 block text-[11px] font-semibold text-[#27352D]"
                >
                  Password
                </label>

                <div className="relative">
                  <LockKeyhole
                    size={16}
                    className="absolute left-4 top-1/2 -translate-y-1/2 text-[#98A2B3]"
                  />

                  <input
                    id="password"
                    type={showPassword ? "text" : "password"}
                    name="password"
                    value={formData.password}
                    onChange={handleChange}
                    placeholder="Enter your password"
                    required
                    className="
                      h-[50px]
                      w-full
                      rounded-xl
                      border border-[#D8E1DB]
                      bg-[#FAFCFB]
                      pl-11 pr-11
                      text-[11px]
                      text-[#17211C]
                      outline-none
                      transition
                      placeholder:text-[#A4ADA7]
                      focus:border-[#0B6B2D]
                      focus:bg-white
                      focus:ring-4
                      focus:ring-[#0B6B2D]/10
                    "
                  />

                  <button
                    type="button"
                    onClick={() =>
                      setShowPassword((prev) => !prev)
                    }
                    className="absolute right-4 top-1/2 -translate-y-1/2 text-[#98A2B3] transition hover:text-[#0B6B2D]"
                  >
                    {showPassword ? (
                      <EyeOff size={16} />
                    ) : (
                      <Eye size={16} />
                    )}
                  </button>
                </div>
              </div>

              {/* REMEMBER / FORGOT */}
              <div className="flex items-center justify-between gap-4">
                <label className="flex cursor-pointer items-center gap-2">
                  <input
                    type="checkbox"
                    name="remember"
                    checked={formData.remember}
                    onChange={handleChange}
                    className="h-3.5 w-3.5 accent-[#0B6B2D]"
                  />

                  <span className="text-[10px] text-[#667085]">
                    Remember me
                  </span>
                </label>

                <button
                  type="button"
                  className="text-[10px] font-semibold text-[#0B6B2D] transition hover:text-[#075523]"
                >
                  Forgot password?
                </button>
              </div>

              {/* LOGIN BUTTON */}
              <button
                type="submit"
                className="
                  group
                  flex h-[50px]
                  w-full
                  items-center
                  justify-center
                  gap-2
                  rounded-xl
                  bg-[#0B6B2D]
                  text-[11px]
                  font-semibold
                  text-white
                  shadow-[0_8px_20px_rgba(11,107,45,0.18)]
                  transition-all duration-200
                  hover:bg-[#075523]
                  hover:shadow-[0_10px_24px_rgba(11,107,45,0.24)]
                "
              >
                Login

                <ArrowRight
                  size={15}
                  className="transition-transform group-hover:translate-x-1"
                />
              </button>
            </form>

            {/* LEAF DIVIDER */}
            <div className="my-5 flex items-center gap-3">
              <div className="h-px flex-1 bg-[#E5EAE7]" />

              <Leaf
                size={15}
                className="text-[#67C932]"
                fill="#67C932"
              />

              <div className="h-px flex-1 bg-[#E5EAE7]" />
            </div>

            {/* AUTHORIZED ACCESS */}
            <div className="rounded-xl border border-[#D9E8DE] bg-[#F2F8F4] px-4 py-3">
              <div className="flex items-center gap-3">
                <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[#E1F1E6] text-[#0B6B2D]">
                  <ShieldCheck size={17} />
                </div>

                <div>
                  <p className="text-[10px] font-bold text-[#23402E]">
                    Authorized Access Only
                  </p>

                  <p className="mt-0.5 text-[8px] leading-4 text-[#667085]">
                    This system is restricted to authorized administrators.
                  </p>
                </div>
              </div>
            </div>

            {/* FOOTER */}
            <p className="mt-5 text-center text-[8px] text-[#98A2B3]">
              Tea Collection Management Platform · Version 1.0
            </p>
          </div>
        </section>
      </div>
    </div>
  );
};

export default AdminLogin;