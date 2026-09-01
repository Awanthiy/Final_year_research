import { useEffect, useState } from "react";
import {
  UserRound,
  Mail,
  Phone,
  ShieldCheck,
  LockKeyhole,
  Camera,
  Save,
  Eye,
  EyeOff,
  CheckCircle2,
  BadgeCheck,
} from "lucide-react";

const API_BASE_URL = "http://localhost:5000";

const Settings = () => {
  const [admin, setAdmin] = useState({
    full_name: "",
    email: "",
    phone_number: "",
    role: "",
    admin_id: "",
  });

  const [profile, setProfile] = useState({
    full_name: "",
    email: "",
    phone_number: "",
  });

  const [showCurrentPassword, setShowCurrentPassword] =
    useState(false);

  const [showNewPassword, setShowNewPassword] =
    useState(false);

  const [showConfirmPassword, setShowConfirmPassword] =
    useState(false);

  const [passwords, setPasswords] = useState({
    current: "",
    newPassword: "",
    confirm: "",
  });

  const [loading, setLoading] = useState(true);
  const [savingProfile, setSavingProfile] = useState(false);
  const [savingPassword, setSavingPassword] = useState(false);

  const [profileMessage, setProfileMessage] = useState("");
  const [passwordMessage, setPasswordMessage] = useState("");
  const [error, setError] = useState("");

  // ==========================================================
  // GET TOKEN
  // ==========================================================

  const getToken = () => {
    return (
      localStorage.getItem("adminToken") ||
      sessionStorage.getItem("adminToken") ||
      localStorage.getItem("token") ||
      sessionStorage.getItem("token")
    );
  };

  // ==========================================================
  // LOAD ADMIN DATA
  // ==========================================================

  useEffect(() => {
    const loadAdmin = () => {
      try {
        const savedAdmin =
          localStorage.getItem("adminData") ||
          sessionStorage.getItem("adminData");

        if (savedAdmin) {
          const data = JSON.parse(savedAdmin);

          setAdmin(data);

          setProfile({
            full_name: data.full_name || "",
            email: data.email || "",
            phone_number: data.phone_number || "",
          });
        }
      } catch (err) {
        console.error("Admin profile loading error:", err);
      } finally {
        setLoading(false);
      }
    };

    loadAdmin();
  }, []);

  // ==========================================================
  // PROFILE CHANGE
  // ==========================================================

  const handleProfileChange = (e) => {
    const { name, value } = e.target;

    setProfile((prev) => ({
      ...prev,
      [name]: value,
    }));

    setProfileMessage("");
    setError("");
  };

  // ==========================================================
  // PASSWORD CHANGE
  // ==========================================================

  const handlePasswordChange = (e) => {
    const { name, value } = e.target;

    setPasswords((prev) => ({
      ...prev,
      [name]: value,
    }));

    setPasswordMessage("");
    setError("");
  };

  // ==========================================================
  // SAVE PROFILE
  // ==========================================================

  const handleSaveProfile = async (e) => {
    e.preventDefault();

    setProfileMessage("");
    setError("");
    setSavingProfile(true);

    try {
      const token = getToken();

      if (!token) {
        setError("Admin login session not found.");
        return;
      }

      /*
       * Backend endpoint:
       * PUT /api/admin/profile
       *
       * If your backend endpoint is different,
       * change only this URL.
       */

      const response = await fetch(
        `${API_BASE_URL}/api/admin/profile`,
        {
          method: "PUT",
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            full_name: profile.full_name.trim(),
            email: profile.email.trim(),
            phone_number: profile.phone_number.trim(),
          }),
        }
      );

      const data = await response.json();

      if (!response.ok || !data.success) {
        throw new Error(
          data.message || "Failed to update profile"
        );
      }

      const updatedAdmin = {
        ...admin,
        ...(data.admin || profile),
      };

      setAdmin(updatedAdmin);

      const storage = localStorage.getItem("adminData")
        ? localStorage
        : sessionStorage;

      storage.setItem(
        "adminData",
        JSON.stringify(updatedAdmin)
      );

      setProfileMessage(
        "Profile updated successfully."
      );
    } catch (err) {
      console.error("Profile update error:", err);

      setError(
        err.message ||
          "Unable to update administrator profile."
      );
    } finally {
      setSavingProfile(false);
    }
  };

  // ==========================================================
  // CHANGE PASSWORD
  // ==========================================================

  const handleChangePassword = async (e) => {
    e.preventDefault();

    setPasswordMessage("");
    setError("");

    if (
      !passwords.current ||
      !passwords.newPassword ||
      !passwords.confirm
    ) {
      setError("Please fill all password fields.");
      return;
    }

    if (passwords.newPassword.length < 6) {
      setError(
        "New password must contain at least 6 characters."
      );
      return;
    }

    if (
      passwords.newPassword !==
      passwords.confirm
    ) {
      setError("New passwords do not match.");
      return;
    }

    try {
      const token = getToken();

      if (!token) {
        setError("Admin login session not found.");
        return;
      }

      setSavingPassword(true);

      /*
       * Backend endpoint:
       * PUT /api/admin/change-password
       */

      const response = await fetch(
        `${API_BASE_URL}/api/admin/change-password`,
        {
          method: "PUT",
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            currentPassword: passwords.current,
            newPassword: passwords.newPassword,
          }),
        }
      );

      const data = await response.json();

      if (!response.ok || !data.success) {
        throw new Error(
          data.message ||
            "Failed to change password"
        );
      }

      setPasswords({
        current: "",
        newPassword: "",
        confirm: "",
      });

      setPasswordMessage(
        "Password changed successfully."
      );
    } catch (err) {
      console.error("Password change error:", err);

      setError(
        err.message ||
          "Unable to change password."
      );
    } finally {
      setSavingPassword(false);
    }
  };

  // ==========================================================
  // AVATAR LETTER
  // ==========================================================

  const avatarLetter =
    admin.full_name?.trim()?.charAt(0)?.toUpperCase() ||
    "A";

  // ==========================================================
  // LOADING
  // ==========================================================

  if (loading) {
    return (
      <div className="flex min-h-[500px] items-center justify-center">
        <div className="h-7 w-7 animate-spin rounded-full border-2 border-[#DDE9E0] border-t-[#0B6B2D]" />
      </div>
    );
  }

  return (
    <div className="w-full pb-8">

      {/* ======================================================
          PAGE INTRO
      ====================================================== */}

      <div className="mb-6">
        <h1 className="text-[20px] font-bold tracking-[-0.03em] text-[#17211C]">
          Account Settings
        </h1>

        <p className="mt-1 text-[9px] text-[#98A2B3]">
          Manage your administrator profile and account security.
        </p>
      </div>

      {/* ======================================================
          GLOBAL ERROR
      ====================================================== */}

      {error && (
        <div className="mb-5 flex items-center gap-2.5 rounded-xl border border-[#F3D0CC] bg-[#FFF7F6] px-4 py-3">
          <ShieldCheck
            size={15}
            className="shrink-0 text-[#C0392B]"
          />

          <p className="text-[9px] font-medium text-[#B42318]">
            {error}
          </p>
        </div>
      )}

      {/* ======================================================
          PROFILE HERO
      ====================================================== */}

      <section className="relative mb-5 overflow-hidden rounded-[22px] border border-[#E3EBE5] bg-white shadow-[0_5px_20px_rgba(16,24,40,0.04)]">

        {/* TOP DECORATION */}

        <div className="absolute inset-x-0 top-0 h-[105px] bg-gradient-to-r from-[#0B6B2D] via-[#147A39] to-[#0B6B2D]" />

        <div className="relative px-6 pb-6 pt-[62px]">

          <div className="flex flex-col gap-5 sm:flex-row sm:items-end sm:justify-between">

            {/* PROFILE */}

            <div className="flex items-end gap-4">

              <div className="relative">

                <div className="flex h-[92px] w-[92px] items-center justify-center rounded-[26px] border-[5px] border-white bg-[#E8F3EB] text-[27px] font-bold text-[#0B6B2D] shadow-[0_7px_20px_rgba(16,24,40,0.12)]">
                  {avatarLetter}
                </div>

                {/* CAMERA BUTTON */}

                <button
                  type="button"
                  className="absolute -bottom-1 -right-1 flex h-8 w-8 items-center justify-center rounded-full border-2 border-white bg-[#0B6B2D] text-white shadow-md transition hover:bg-[#075523]"
                  title="Change profile picture"
                >
                  <Camera size={14} />
                </button>
              </div>

              <div className="pb-1">

                <div className="flex flex-wrap items-center gap-2">

                  <h2 className="text-[17px] font-bold text-[#17211C]">
                    {admin.full_name ||
                      "System Administrator"}
                  </h2>

                  <span className="flex items-center gap-1 rounded-full bg-[#E8F5EC] px-2 py-1 text-[7px] font-bold text-[#0B6B2D]">
                    <BadgeCheck size={10} />
                    ACTIVE
                  </span>
                </div>

                <p className="mt-1 text-[9px] text-[#667085]">
                  {admin.role || "Administrator"}
                </p>

              </div>
            </div>

            {/* ADMIN ID */}

            <div className="rounded-xl border border-[#E7ECE9] bg-[#FAFCFB] px-4 py-3">
              <p className="text-[7px] font-bold uppercase tracking-[0.12em] text-[#98A2B3]">
                Admin ID
              </p>

              <p className="mt-1 text-[10px] font-bold text-[#344054]">
                {admin.admin_id || "—"}
              </p>
            </div>

          </div>
        </div>
      </section>

      {/* ======================================================
          MAIN GRID
      ====================================================== */}

      <div className="grid grid-cols-1 gap-5 xl:grid-cols-[1.15fr_0.85fr]">

        {/* ====================================================
            PERSONAL INFORMATION
        ==================================================== */}

        <section className="rounded-[20px] border border-[#E5EBE7] bg-white p-5 shadow-[0_4px_18px_rgba(16,24,40,0.035)]">

          <div className="mb-5 flex items-center gap-3">

            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#EAF5ED] text-[#0B6B2D]">
              <UserRound size={18} />
            </div>

            <div>
              <h2 className="text-[13px] font-bold text-[#18211D]">
                Personal Information
              </h2>

              <p className="mt-1 text-[8px] text-[#98A2B3]">
                Keep your administrator information up to date.
              </p>
            </div>

          </div>

          <form onSubmit={handleSaveProfile}>

            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">

              <ProfileInput
                label="Full Name"
                name="full_name"
                value={profile.full_name}
                onChange={handleProfileChange}
                icon={UserRound}
              />

              <ProfileInput
                label="Phone Number"
                name="phone_number"
                value={profile.phone_number}
                onChange={handleProfileChange}
                icon={Phone}
              />

              <ProfileInput
                label="Email Address"
                name="email"
                type="email"
                value={profile.email}
                onChange={handleProfileChange}
                icon={Mail}
              />

              <ProfileInput
                label="Administrator Role"
                value={admin.role || "Administrator"}
                icon={ShieldCheck}
                disabled
              />

            </div>

            {profileMessage && (
              <div className="mt-4 flex items-center gap-2 rounded-xl bg-[#F0F8F2] px-3 py-2.5">
                <CheckCircle2
                  size={14}
                  className="text-[#0B6B2D]"
                />

                <p className="text-[8px] font-semibold text-[#0B6B2D]">
                  {profileMessage}
                </p>
              </div>
            )}

            <div className="mt-5 flex justify-end">

              <button
                type="submit"
                disabled={savingProfile}
                className="flex items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 py-2.5 text-[9px] font-semibold text-white shadow-[0_5px_14px_rgba(11,107,45,0.16)] transition hover:bg-[#075523] disabled:cursor-not-allowed disabled:opacity-60"
              >
                <Save size={13} />

                {savingProfile
                  ? "Saving..."
                  : "Save Changes"}
              </button>

            </div>

          </form>
        </section>

        {/* ====================================================
            ACCOUNT SECURITY
        ==================================================== */}

        <section className="rounded-[20px] border border-[#E5EBE7] bg-white p-5 shadow-[0_4px_18px_rgba(16,24,40,0.035)]">

          <div className="mb-5 flex items-center gap-3">

            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#EAF5ED] text-[#0B6B2D]">
              <LockKeyhole size={18} />
            </div>

            <div>
              <h2 className="text-[13px] font-bold text-[#18211D]">
                Account Security
              </h2>

              <p className="mt-1 text-[8px] text-[#98A2B3]">
                Protect your administrator account.
              </p>
            </div>

          </div>

          {/* SECURITY STATUS */}

          <div className="mb-5 flex items-center gap-3 rounded-xl border border-[#DCEADE] bg-[#F4FAF5] p-3">

            <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-[#E1F1E5] text-[#0B6B2D]">
              <ShieldCheck size={15} />
            </div>

            <div>
              <p className="text-[9px] font-bold text-[#23402E]">
                Account Protected
              </p>

              <p className="mt-0.5 text-[7px] text-[#667085]">
                Your administrator account is secured with password authentication.
              </p>
            </div>

          </div>

          <form
            onSubmit={handleChangePassword}
            className="space-y-3.5"
          >

            <PasswordInput
              label="Current Password"
              name="current"
              value={passwords.current}
              onChange={handlePasswordChange}
              visible={showCurrentPassword}
              setVisible={setShowCurrentPassword}
            />

            <PasswordInput
              label="New Password"
              name="newPassword"
              value={passwords.newPassword}
              onChange={handlePasswordChange}
              visible={showNewPassword}
              setVisible={setShowNewPassword}
            />

            <PasswordInput
              label="Confirm New Password"
              name="confirm"
              value={passwords.confirm}
              onChange={handlePasswordChange}
              visible={showConfirmPassword}
              setVisible={setShowConfirmPassword}
            />

            {passwordMessage && (
              <div className="flex items-center gap-2 rounded-xl bg-[#F0F8F2] px-3 py-2.5">
                <CheckCircle2
                  size={14}
                  className="text-[#0B6B2D]"
                />

                <p className="text-[8px] font-semibold text-[#0B6B2D]">
                  {passwordMessage}
                </p>
              </div>
            )}

            <button
              type="submit"
              disabled={savingPassword}
              className="mt-1 flex w-full items-center justify-center gap-2 rounded-xl border border-[#CFE0D3] bg-[#F5FAF6] py-2.5 text-[9px] font-semibold text-[#0B6B2D] transition hover:bg-[#EAF5ED] disabled:cursor-not-allowed disabled:opacity-60"
            >
              <LockKeyhole size={13} />

              {savingPassword
                ? "Updating..."
                : "Update Password"}
            </button>

          </form>
        </section>
      </div>

      {/* ======================================================
          ACCOUNT DETAILS
      ====================================================== */}

      <section className="mt-5 rounded-[20px] border border-[#E5EBE7] bg-white p-5 shadow-[0_4px_18px_rgba(16,24,40,0.035)]">

        <div className="mb-5 flex items-center gap-3">

          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#EAF5ED] text-[#0B6B2D]">
            <ShieldCheck size={18} />
          </div>

          <div>
            <h2 className="text-[13px] font-bold text-[#18211D]">
              Account Information
            </h2>

            <p className="mt-1 text-[8px] text-[#98A2B3]">
              Basic information associated with your administrator account.
            </p>
          </div>

        </div>

        <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">

          <InfoCard
            label="Administrator ID"
            value={admin.admin_id || "—"}
          />

          <InfoCard
            label="Account Status"
            value={admin.status || "Active"}
          />

          <InfoCard
            label="Email"
            value={admin.email || "—"}
          />

        </div>

      </section>
    </div>
  );
};

// ==========================================================
// PROFILE INPUT
// ==========================================================

const ProfileInput = ({
  label,
  name,
  value,
  onChange,
  icon: Icon,
  type = "text",
  disabled = false,
}) => {
  return (
    <div>
      <label className="mb-1.5 block text-[8px] font-bold uppercase tracking-[0.08em] text-[#98A2B3]">
        {label}
      </label>

      <div
        className={`flex h-11 items-center gap-2.5 rounded-xl border border-[#E5EBE7] px-3 transition ${
          disabled
            ? "bg-[#F5F7F6]"
            : "bg-white focus-within:border-[#0B6B2D] focus-within:ring-4 focus-within:ring-[#0B6B2D]/5"
        }`}
      >
        {Icon && (
          <Icon
            size={14}
            className="shrink-0 text-[#98A2B3]"
          />
        )}

        <input
          type={type}
          name={name}
          value={value}
          onChange={onChange}
          disabled={disabled}
          className="w-full bg-transparent text-[10px] font-medium text-[#344054] outline-none placeholder:text-[#B0B8B3] disabled:cursor-not-allowed disabled:text-[#98A2B3]"
        />
      </div>
    </div>
  );
};

// ==========================================================
// PASSWORD INPUT
// ==========================================================

const PasswordInput = ({
  label,
  name,
  value,
  onChange,
  visible,
  setVisible,
}) => {
  return (
    <div>
      <label className="mb-1.5 block text-[8px] font-bold uppercase tracking-[0.08em] text-[#98A2B3]">
        {label}
      </label>

      <div className="relative flex h-11 items-center rounded-xl border border-[#E5EBE7] bg-white transition focus-within:border-[#0B6B2D] focus-within:ring-4 focus-within:ring-[#0B6B2D]/5">

        <LockKeyhole
          size={14}
          className="ml-3 text-[#98A2B3]"
        />

        <input
          type={visible ? "text" : "password"}
          name={name}
          value={value}
          onChange={onChange}
          placeholder="••••••••"
          className="h-full w-full bg-transparent px-2.5 text-[10px] text-[#344054] outline-none"
        />

        <button
          type="button"
          onClick={() =>
            setVisible((prev) => !prev)
          }
          className="mr-3 text-[#98A2B3] transition hover:text-[#0B6B2D]"
        >
          {visible ? (
            <EyeOff size={14} />
          ) : (
            <Eye size={14} />
          )}
        </button>

      </div>
    </div>
  );
};

// ==========================================================
// INFO CARD
// ==========================================================

const InfoCard = ({ label, value }) => {
  return (
    <div className="rounded-xl border border-[#E9EEEB] bg-[#FAFCFB] px-4 py-3.5">

      <p className="text-[7px] font-bold uppercase tracking-[0.08em] text-[#98A2B3]">
        {label}
      </p>

      <p className="mt-1.5 truncate text-[10px] font-semibold text-[#344054]">
        {value}
      </p>

    </div>
  );
};

export default Settings;

