import { useEffect, useRef, useState } from "react";
import {
  UserRound,
  ShieldCheck,
  Mail,
  Phone,
  Save,
  Camera,
  LoaderCircle,
  CheckCircle2,
  AlertCircle,
  Lock,
  Eye,
  EyeOff,
  KeyRound,
} from "lucide-react";

// ==========================================================
// API
// ==========================================================

const API_BASE_URL = "https://final-year-research-rust.vercel.app";

// ==========================================================
// TOKEN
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
// SETTINGS
// ==========================================================

const Settings = () => {
  const [admin, setAdmin] = useState({
    full_name: "",
    email: "",
    phone_number: "",
    role: "",
    status: "",
    profile_image: "",
  });

  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [changingPassword, setChangingPassword] =
    useState(false);

  const [success, setSuccess] = useState("");
  const [error, setError] = useState("");

  const [passwordSuccess, setPasswordSuccess] =
    useState("");

  const [passwordError, setPasswordError] =
    useState("");

  const [passwords, setPasswords] = useState({
    current_password: "",
    new_password: "",
    confirm_password: "",
  });

  const [showCurrentPassword, setShowCurrentPassword] =
    useState(false);

  const [showNewPassword, setShowNewPassword] =
    useState(false);

  const [showConfirmPassword, setShowConfirmPassword] =
    useState(false);

  // ========================================================
  // PROFILE IMAGE STATE
  // ========================================================

  const [selectedProfileImage, setSelectedProfileImage] =
    useState(null);

  const [previewImage, setPreviewImage] =
    useState("");

  // IMPORTANT:
  // This tells backend that user wants to permanently
  // remove the currently saved profile image.
  const [removeProfileImage, setRemoveProfileImage] =
    useState(false);

  const fileInputRef = useRef(null);

  // ========================================================
  // LOAD SETTINGS
  // ========================================================

  useEffect(() => {
    loadAdminSettings();
  }, []);

  // ========================================================
  // CLEAN OBJECT URL
  // ========================================================

  useEffect(() => {
    return () => {
      if (previewImage) {
        URL.revokeObjectURL(previewImage);
      }
    };
  }, [previewImage]);

  // ========================================================
  // LOAD ADMIN SETTINGS
  // ========================================================

  const loadAdminSettings = async () => {
    try {
      setLoading(true);
      setError("");
      setSuccess("");

      const token = getToken();

      if (!token) {
        setError(
          "Admin login session not found. Please login again."
        );
        return;
      }

      const response = await fetch(
        `${API_BASE_URL}/api/admin/settings`,
        {
          method: "GET",
          headers: {
            Authorization: `Bearer ${token}`,
          },
        }
      );

      const data = await response.json();

      if (!response.ok || !data.success) {
        throw new Error(
          data.message ||
            "Failed to load admin settings."
        );
      }

      if (!data.admin) {
        throw new Error(
          "Admin details were not returned by the server."
        );
      }

      setAdmin({
        full_name:
          data.admin.full_name || "",

        email:
          data.admin.email || "",

        phone_number:
          data.admin.phone_number || "",

        role:
          data.admin.role || "",

        status:
          data.admin.status || "",

        profile_image:
          data.admin.profile_image || "",
      });

      setRemoveProfileImage(false);
    } catch (err) {
      console.error(
        "Load admin settings error:",
        err
      );

      setError(
        err.message ||
          "Unable to load administrator details."
      );
    } finally {
      setLoading(false);
    }
  };

  // ========================================================
  // HANDLE INPUT
  // ========================================================

  const handleChange = (e) => {
    const { name, value } = e.target;

    setAdmin((prev) => ({
      ...prev,
      [name]: value,
    }));

    setSuccess("");
    setError("");
  };

  // ========================================================
  // PROFILE IMAGE CLICK
  // ========================================================

  const handleProfileImageClick = () => {
    if (saving) {
      return;
    }

    fileInputRef.current?.click();
  };

  // ========================================================
  // PROFILE IMAGE CHANGE
  // ========================================================

  const handleProfileImageChange = (e) => {
    const file = e.target.files?.[0];

    if (!file) {
      return;
    }

    // ======================================================
    // VALIDATE TYPE
    // ======================================================

    const allowedTypes = [
      "image/jpeg",
      "image/jpg",
      "image/png",
      "image/webp",
    ];

    if (!allowedTypes.includes(file.type)) {
      setError(
        "Only JPG, JPEG, PNG and WEBP images are allowed."
      );

      e.target.value = "";
      return;
    }

    // ======================================================
    // VALIDATE SIZE
    // ======================================================

    if (file.size > 5 * 1024 * 1024) {
      setError(
        "Profile image must be smaller than 5MB."
      );

      e.target.value = "";
      return;
    }

    // ======================================================
    // REVOKE OLD PREVIEW
    // ======================================================

    if (previewImage) {
      URL.revokeObjectURL(previewImage);
    }

    // ======================================================
    // CREATE NEW PREVIEW
    // ======================================================

    const imageUrl =
      URL.createObjectURL(file);

    setSelectedProfileImage(file);
    setPreviewImage(imageUrl);

    // Selecting a new image cancels remove request.
    setRemoveProfileImage(false);

    setSuccess("");
    setError("");
  };

  // ========================================================
  // REMOVE PROFILE IMAGE
  // ========================================================

  const handleRemoveImage = () => {
    if (previewImage) {
      URL.revokeObjectURL(previewImage);
    }

    setSelectedProfileImage(null);
    setPreviewImage("");

    // IMPORTANT:
    // Tell backend to remove saved image.
    setRemoveProfileImage(true);

    setAdmin((prev) => ({
      ...prev,
      profile_image: "",
    }));

    if (fileInputRef.current) {
      fileInputRef.current.value = "";
    }

    setSuccess("");
    setError("");

    setSuccess(
      "Profile image removed. Click Save Changes to permanently apply."
    );
  };

  // ========================================================
  // SAVE PROFILE
  // ========================================================

  const handleSave = async (e) => {
    e.preventDefault();

    try {
      setSaving(true);
      setError("");
      setSuccess("");

      const token = getToken();

      if (!token) {
        setError(
          "Admin login session not found. Please login again."
        );
        return;
      }

      // ====================================================
      // VALIDATION
      // ====================================================

      if (!admin.full_name.trim()) {
        setError(
          "Full name is required."
        );
        return;
      }

      if (!admin.email.trim()) {
        setError(
          "Email address is required."
        );
        return;
      }

      // ====================================================
      // FORM DATA
      // ====================================================

      const formData = new FormData();

      formData.append(
        "full_name",
        admin.full_name.trim()
      );

      formData.append(
        "email",
        admin.email.trim()
      );

      formData.append(
        "phone_number",
        admin.phone_number.trim()
      );

      // ====================================================
      // PROFILE IMAGE
      // ====================================================

      if (selectedProfileImage) {
        console.log(
          "Uploading profile image:",
          selectedProfileImage.name
        );

        formData.append(
          "profile_image",
          selectedProfileImage,
          selectedProfileImage.name
        );
      }

      // ====================================================
      // REMOVE IMAGE
      // ====================================================

      if (
        removeProfileImage &&
        !selectedProfileImage
      ) {
        formData.append(
          "remove_profile_image",
          "true"
        );
      }

      // ====================================================
      // DEBUG FORM DATA
      // ====================================================

      console.log(
        "========== PROFILE SAVE =========="
      );

      console.log(
        "Selected image:",
        selectedProfileImage
          ? selectedProfileImage.name
          : "No image"
      );

      console.log(
        "Remove image:",
        removeProfileImage
      );

      // ====================================================
      // REQUEST
      // ====================================================

      const response = await fetch(
        `${API_BASE_URL}/api/admin/settings`,
        {
          method: "PUT",

          headers: {
            // DO NOT add Content-Type here.
            // Browser automatically creates the correct
            // multipart/form-data boundary.
            Authorization: `Bearer ${token}`,
          },

          body: formData,
        }
      );

      // ====================================================
      // RESPONSE
      // ====================================================

      const data =
        await response.json();

      console.log(
        "Profile save response:",
        data
      );

      if (
        !response.ok ||
        !data.success
      ) {
        throw new Error(
          data.message ||
            "Failed to update admin settings."
        );
      }

      // ====================================================
      // UPDATE ADMIN STATE
      // ====================================================

      if (data.admin) {
        setAdmin({
          full_name:
            data.admin.full_name || "",

          email:
            data.admin.email || "",

          phone_number:
            data.admin.phone_number || "",

          role:
            data.admin.role || "",

          status:
            data.admin.status || "",

          profile_image:
            data.admin.profile_image || "",
        });
      }

      // ====================================================
      // RESET IMAGE STATE
      // ====================================================

      setSelectedProfileImage(null);
      setRemoveProfileImage(false);

      if (previewImage) {
        URL.revokeObjectURL(previewImage);
        setPreviewImage("");
      }

      if (fileInputRef.current) {
        fileInputRef.current.value = "";
      }

      // ====================================================
      // UPDATE LOCAL ADMIN DATA
      // ====================================================

      const localAdmin =
        localStorage.getItem(
          "adminData"
        );

      const sessionAdmin =
        sessionStorage.getItem(
          "adminData"
        );

      const existingAdmin =
        localAdmin || sessionAdmin;

      if (
        existingAdmin &&
        data.admin
      ) {
        try {
          const updatedAdmin = {
            ...JSON.parse(
              existingAdmin
            ),
            ...data.admin,
          };

          if (localAdmin) {
            localStorage.setItem(
              "adminData",
              JSON.stringify(
                updatedAdmin
              )
            );
          }

          if (sessionAdmin) {
            sessionStorage.setItem(
              "adminData",
              JSON.stringify(
                updatedAdmin
              )
            );
          }
        } catch (storageError) {
          console.warn(
            "Could not update saved admin data:",
            storageError
          );
        }
      }

      // ====================================================
      // NOTIFY TOPBAR ABOUT UPDATED ADMIN DATA
      // ====================================================
      if (data.admin) {
        window.dispatchEvent(
          new CustomEvent("adminDataUpdated", {
            detail: data.admin,
          })
        );
      }

      // ====================================================
      // SUCCESS
      // ====================================================

      setSuccess(
        "Administrator profile updated successfully."
      );

      console.log(
        "Profile image URL:",
        data.admin?.profile_image
      );
    } catch (err) {
      console.error(
        "Save admin settings error:",
        err
      );

      setError(
        err.message ||
          "Unable to update administrator profile."
      );
    } finally {
      setSaving(false);
    }
  };

  // ========================================================
  // PASSWORD INPUT
  // ========================================================

  const handlePasswordChange = (e) => {
    const {
      name,
      value,
    } = e.target;

    setPasswords((prev) => ({
      ...prev,
      [name]: value,
    }));

    setPasswordSuccess("");
    setPasswordError("");
  };

  // ========================================================
  // CHANGE PASSWORD
  // ========================================================

  const handleChangePassword = async (
    e
  ) => {
    e.preventDefault();

    try {
      setChangingPassword(true);
      setPasswordError("");
      setPasswordSuccess("");

      const token = getToken();

      if (!token) {
        setPasswordError(
          "Admin login session not found. Please login again."
        );
        return;
      }

      if (
        !passwords.current_password
      ) {
        setPasswordError(
          "Please enter your current password."
        );
        return;
      }

      if (
        !passwords.new_password
      ) {
        setPasswordError(
          "Please enter a new password."
        );
        return;
      }

      if (
        passwords.new_password.length <
        8
      ) {
        setPasswordError(
          "New password must contain at least 8 characters."
        );
        return;
      }

      if (
        passwords.new_password !==
        passwords.confirm_password
      ) {
        setPasswordError(
          "New password and confirm password do not match."
        );
        return;
      }

      if (
        passwords.current_password ===
        passwords.new_password
      ) {
        setPasswordError(
          "New password must be different from the current password."
        );
        return;
      }

      const response = await fetch(
        `${API_BASE_URL}/api/admin/settings/password`,
        {
          method: "PUT",

          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type":
              "application/json",
          },

          body: JSON.stringify({
            current_password:
              passwords.current_password,

            new_password:
              passwords.new_password,

            confirm_password:
              passwords.confirm_password,
          }),
        }
      );

      const data =
        await response.json();

      if (
        !response.ok ||
        !data.success
      ) {
        throw new Error(
          data.message ||
            "Failed to change password."
        );
      }

      setPasswords({
        current_password: "",
        new_password: "",
        confirm_password: "",
      });

      setPasswordSuccess(
        "Password changed successfully."
      );
    } catch (err) {
      console.error(
        "Change password error:",
        err
      );

      setPasswordError(
        err.message ||
          "Unable to change password."
      );
    } finally {
      setChangingPassword(false);
    }
  };

  // ========================================================
  // PROFILE INITIALS
  // ========================================================

  const getInitials = () => {
    if (!admin.full_name) {
      return "A";
    }

    const parts =
      admin.full_name
        .trim()
        .split(/\s+/);

    if (parts.length === 1) {
      return parts[0]
        .charAt(0)
        .toUpperCase();
    }

    return (
      parts[0].charAt(0) +
      parts[
        parts.length - 1
      ].charAt(0)
    ).toUpperCase();
  };

  // ========================================================
  // IMAGE URL
  // ========================================================

  const getImageSource = () => {
    if (previewImage) {
      return previewImage;
    }

    if (
      admin.profile_image &&
      admin.profile_image.trim()
    ) {
      return admin.profile_image;
    }

    return "";
  };

  const imageSource =
    getImageSource();

  // ========================================================
  // IMAGE ERROR
  // ========================================================

  const handleImageError = (e) => {
    console.error(
      "Profile image failed to load:",
      e.currentTarget.src
    );

    e.currentTarget.style.display =
      "none";
  };

  // ========================================================
  // LOADING
  // ========================================================

  if (loading) {
    return (
      <div className="flex min-h-[500px] w-full items-center justify-center">
        <div className="flex flex-col items-center">
          <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-[#EDF6F0] text-[#0B6B2D]">
            <LoaderCircle
              size={22}
              className="animate-spin"
            />
          </div>

          <p className="mt-3 text-[10px] font-semibold text-[#475467]">
            Loading administrator profile...
          </p>
        </div>
      </div>
    );
  }

  // ========================================================
  // UI
  // ========================================================

  return (
    <div className="w-full pb-8">

      {/* ====================================================
          PAGE HEADER
      ==================================================== */}

      <div className="mb-6">
        <div className="flex items-center gap-3">
          <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
            <ShieldCheck size={20} />
          </div>

          <div>
            <h1 className="text-[18px] font-bold tracking-[-0.03em] text-[#17211C]">
              Account Settings
            </h1>

            <p className="mt-1 text-[9px] text-[#98A2B3]">
              Manage your administrator account information.
            </p>
          </div>
        </div>
      </div>

      {/* ====================================================
          PROFILE ALERTS
      ==================================================== */}

      {success && (
        <div className="mb-5 flex items-start gap-3 rounded-xl border border-[#CFE5D5] bg-[#F1F9F3] px-4 py-3">
          <CheckCircle2
            size={16}
            className="mt-0.5 shrink-0 text-[#0B6B2D]"
          />

          <p className="text-[10px] leading-4 text-[#246B3A]">
            {success}
          </p>
        </div>
      )}

      {error && (
        <div className="mb-5 flex items-start gap-3 rounded-xl border border-[#F1CACA] bg-[#FFF5F5] px-4 py-3">
          <AlertCircle
            size={16}
            className="mt-0.5 shrink-0 text-[#C0392B]"
          />

          <p className="text-[10px] leading-4 text-[#B42318]">
            {error}
          </p>
        </div>
      )}

      {/* ====================================================
          PROFILE CARD
      ==================================================== */}

      <form onSubmit={handleSave}>
        <section className="overflow-hidden rounded-2xl border border-[#E5EAE7] bg-white shadow-[0_4px_16px_rgba(16,24,40,0.04)]">

          <div className="border-b border-[#EDF1EE] bg-gradient-to-r from-[#F5FAF6] to-white px-6 py-5">
            <div className="flex flex-col gap-5 sm:flex-row sm:items-center sm:justify-between">

              <div>
                <h2 className="text-[14px] font-bold text-[#18211D]">
                  Administrator Profile
                </h2>

                <p className="mt-1 text-[9px] text-[#667085]">
                  Keep your account information up to date.
                </p>
              </div>

              <div className="flex items-center gap-2 rounded-xl border border-[#D9E8DE] bg-white px-3 py-2">
                <ShieldCheck
                  size={14}
                  className="text-[#0B6B2D]"
                />

                <span className="text-[9px] font-semibold capitalize text-[#475467]">
                  {admin.role ||
                    "Administrator"}
                </span>
              </div>

            </div>
          </div>

          <div className="p-6">

            {/* =================================================
                PROFILE PICTURE
            ================================================= */}

            <div className="mb-7 flex flex-col items-center sm:flex-row sm:items-center sm:gap-5">

              <div className="relative">

                <div className="relative flex h-[92px] w-[92px] items-center justify-center overflow-hidden rounded-full border-4 border-[#F0F6F2] bg-[#0B6B2D] text-[26px] font-bold text-white shadow-[0_5px_20px_rgba(11,107,45,0.15)]">

                  {imageSource ? (
                    <img
                      key={imageSource}
                      src={imageSource}
                      alt="Administrator profile"
                      className="h-full w-full object-cover"
                      onError={
                        handleImageError
                      }
                    />
                  ) : (
                    getInitials()
                  )}

                  {/* Fallback initials layer */}
                  {!imageSource && (
                    <span className="absolute inset-0 flex items-center justify-center">
                      {getInitials()}
                    </span>
                  )}

                </div>

                {/* CAMERA BUTTON */}

                <button
                  type="button"
                  onClick={
                    handleProfileImageClick
                  }
                  disabled={saving}
                  className="absolute bottom-0 right-0 flex h-8 w-8 items-center justify-center rounded-full border-2 border-white bg-[#0B6B2D] text-white shadow-md transition hover:bg-[#075523] disabled:cursor-not-allowed disabled:opacity-60"
                  title="Change profile picture"
                >
                  <Camera size={14} />
                </button>

                {/* FILE INPUT */}

                <input
                  ref={fileInputRef}
                  type="file"
                  accept="image/jpeg,image/jpg,image/png,image/webp,.jpg,.jpeg,.png,.webp"
                  onChange={
                    handleProfileImageChange
                  }
                  className="hidden"
                />

              </div>

              <div className="mt-4 text-center sm:mt-0 sm:text-left">

                <p className="text-[13px] font-bold text-[#18211D]">
                  {admin.full_name ||
                    "Administrator"}
                </p>

                <p className="mt-1 text-[9px] text-[#98A2B3]">
                  {admin.role ||
                    "System Administrator"}
                </p>

                <div className="mt-3 flex justify-center gap-2 sm:justify-start">

                  <button
                    type="button"
                    onClick={
                      handleProfileImageClick
                    }
                    disabled={saving}
                    className="rounded-lg border border-[#DDE5DF] bg-white px-3 py-1.5 text-[8px] font-semibold text-[#0B6B2D] transition hover:bg-[#F2F8F4] disabled:cursor-not-allowed disabled:opacity-60"
                  >
                    Change Photo
                  </button>

                  {(admin.profile_image ||
                    previewImage) && (
                    <button
                      type="button"
                      onClick={
                        handleRemoveImage
                      }
                      disabled={saving}
                      className="rounded-lg border border-[#E7E9E8] bg-white px-3 py-1.5 text-[8px] font-semibold text-[#667085] transition hover:border-[#F1CACA] hover:bg-[#FFF5F5] hover:text-[#C0392B] disabled:cursor-not-allowed disabled:opacity-60"
                    >
                      Remove
                    </button>
                  )}

                </div>

                <p className="mt-2 text-[7px] text-[#98A2B3]">
                  JPG, PNG or WEBP · Maximum 5MB
                </p>

              </div>
            </div>

            {/* =================================================
                DETAILS
            ================================================= */}

            <div className="grid grid-cols-1 gap-5 md:grid-cols-2">

              <InputField
                label="Full Name"
                name="full_name"
                value={admin.full_name}
                onChange={handleChange}
                icon={UserRound}
                placeholder="Enter your full name"
                disabled={saving}
              />

              <InputField
                label="Role"
                name="role"
                value={
                  admin.role ||
                  "Administrator"
                }
                icon={ShieldCheck}
                disabled
              />

              <InputField
                label="Email Address"
                name="email"
                value={admin.email}
                onChange={handleChange}
                icon={Mail}
                type="email"
                placeholder="Enter your email address"
                disabled={saving}
              />

              <InputField
                label="Phone Number"
                name="phone_number"
                value={
                  admin.phone_number
                }
                onChange={handleChange}
                icon={Phone}
                type="tel"
                placeholder="Enter your phone number"
                disabled={saving}
              />

            </div>

            {/* =================================================
                ACCOUNT STATUS
            ================================================= */}

            <div className="mt-6 rounded-xl border border-[#E7ECE9] bg-[#FAFCFB] p-4">

              <div className="flex items-center gap-3">

                <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-[#E8F3EB] text-[#0B6B2D]">
                  <ShieldCheck size={16} />
                </div>

                <div className="flex-1">

                  <p className="text-[10px] font-semibold text-[#18211D]">
                    Account Status
                  </p>

                  <p className="mt-1 text-[8px] text-[#98A2B3]">
                    Your current administrator account status.
                  </p>

                </div>

                <span className="rounded-full bg-[#E8F5EC] px-3 py-1 text-[8px] font-bold capitalize text-[#0B6B2D]">
                  {admin.status ||
                    "Active"}
                </span>

              </div>
            </div>

            {/* =================================================
                SAVE
            ================================================= */}

            <div className="mt-6 flex justify-end border-t border-[#EDF1EE] pt-5">

              <button
                type="submit"
                disabled={saving}
                className="flex h-10 items-center gap-2 rounded-xl bg-[#0B6B2D] px-5 text-[10px] font-semibold text-white shadow-[0_7px_18px_rgba(11,107,45,0.16)] transition hover:bg-[#075523] disabled:cursor-not-allowed disabled:opacity-60"
              >

                {saving ? (
                  <>
                    <LoaderCircle
                      size={14}
                      className="animate-spin"
                    />

                    Saving...
                  </>
                ) : (
                  <>
                    <Save size={14} />

                    Save Changes
                  </>
                )}

              </button>

            </div>

          </div>
        </section>
      </form>

      {/* ====================================================
          CHANGE PASSWORD
      ==================================================== */}

      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E5EAE7] bg-white shadow-[0_4px_16px_rgba(16,24,40,0.04)]">

        <div className="border-b border-[#EDF1EE] bg-gradient-to-r from-[#F5FAF6] to-white px-6 py-5">

          <div className="flex items-center gap-3">

            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
              <KeyRound size={19} />
            </div>

            <div>

              <h2 className="text-[14px] font-bold text-[#18211D]">
                Change Password
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Update your administrator account password.
              </p>

            </div>

          </div>
        </div>

        <form
          onSubmit={
            handleChangePassword
          }
          className="p-6"
        >

          {/* PASSWORD SUCCESS */}

          {passwordSuccess && (
            <div className="mb-5 flex items-start gap-3 rounded-xl border border-[#CFE5D5] bg-[#F1F9F3] px-4 py-3">

              <CheckCircle2
                size={16}
                className="mt-0.5 shrink-0 text-[#0B6B2D]"
              />

              <p className="text-[10px] leading-4 text-[#246B3A]">
                {passwordSuccess}
              </p>

            </div>
          )}

          {/* PASSWORD ERROR */}

          {passwordError && (
            <div className="mb-5 flex items-start gap-3 rounded-xl border border-[#F1CACA] bg-[#FFF5F5] px-4 py-3">

              <AlertCircle
                size={16}
                className="mt-0.5 shrink-0 text-[#C0392B]"
              />

              <p className="text-[10px] leading-4 text-[#B42318]">
                {passwordError}
              </p>

            </div>
          )}

          <div className="grid grid-cols-1 gap-5 md:grid-cols-2">

            <PasswordField
              label="Current Password"
              name="current_password"
              value={
                passwords.current_password
              }
              onChange={
                handlePasswordChange
              }
              show={
                showCurrentPassword
              }
              setShow={
                setShowCurrentPassword
              }
              disabled={
                changingPassword
              }
              placeholder="Enter current password"
            />

            <PasswordField
              label="New Password"
              name="new_password"
              value={
                passwords.new_password
              }
              onChange={
                handlePasswordChange
              }
              show={
                showNewPassword
              }
              setShow={
                setShowNewPassword
              }
              disabled={
                changingPassword
              }
              placeholder="Enter new password"
            />

            <div className="md:col-span-2">

              <PasswordField
                label="Confirm New Password"
                name="confirm_password"
                value={
                  passwords.confirm_password
                }
                onChange={
                  handlePasswordChange
                }
                show={
                  showConfirmPassword
                }
                setShow={
                  setShowConfirmPassword
                }
                disabled={
                  changingPassword
                }
                placeholder="Confirm new password"
              />

            </div>

          </div>

          {/* PASSWORD RULE */}

          <div className="mt-5 rounded-xl border border-[#E7ECE9] bg-[#FAFCFB] px-4 py-3">

            <div className="flex items-center gap-3">

              <Lock
                size={15}
                className="shrink-0 text-[#0B6B2D]"
              />

              <p className="text-[9px] leading-4 text-[#667085]">
                New password must contain at least 8 characters and must be different from your current password.
              </p>

            </div>

          </div>

          {/* CHANGE BUTTON */}

          <div className="mt-6 flex justify-end border-t border-[#EDF1EE] pt-5">

            <button
              type="submit"
              disabled={
                changingPassword
              }
              className="flex h-10 items-center gap-2 rounded-xl bg-[#0B6B2D] px-5 text-[10px] font-semibold text-white shadow-[0_7px_18px_rgba(11,107,45,0.16)] transition hover:bg-[#075523] disabled:cursor-not-allowed disabled:opacity-60"
            >

              {changingPassword ? (
                <>
                  <LoaderCircle
                    size={14}
                    className="animate-spin"
                  />

                  Changing Password...
                </>
              ) : (
                <>
                  <KeyRound
                    size={14}
                  />

                  Change Password
                </>
              )}

            </button>

          </div>

        </form>
      </section>

      {/* ====================================================
          SECURITY CARD
      ==================================================== */}

      <section className="mt-5 rounded-2xl border border-[#E5EAE7] bg-white p-5 shadow-[0_4px_16px_rgba(16,24,40,0.04)]">

        <div className="flex items-center gap-3">

          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
            <Lock size={17} />
          </div>

          <div>

            <h2 className="text-[13px] font-bold text-[#18211D]">
              Account Security
            </h2>

            <p className="mt-1 text-[9px] text-[#667085]">
              Your account is protected by administrator authentication.
            </p>

          </div>

        </div>

        <div className="mt-4 rounded-xl border border-[#E7ECE9] bg-[#FAFCFB] px-4 py-3">

          <div className="flex items-center gap-3">

            <ShieldCheck
              size={15}
              className="text-[#0B6B2D]"
            />

            <p className="text-[9px] leading-4 text-[#667085]">
              Administrator access is secured using JWT authentication.
            </p>

          </div>

        </div>
      </section>

    </div>
  );
};

// ==========================================================
// INPUT FIELD
// ==========================================================

const InputField = ({
  label,
  name,
  value,
  onChange,
  icon: Icon,
  type = "text",
  placeholder,
  disabled = false,
}) => {
  return (
    <div>

      <label
        htmlFor={name}
        className="mb-1.5 block text-[9px] font-semibold uppercase tracking-wide text-[#98A2B3]"
      >
        {label}
      </label>

      <div
        className={`flex h-11 items-center gap-2.5 rounded-xl border border-[#E5EAE7] px-3.5 transition ${
          disabled
            ? "bg-[#F5F7F6]"
            : "bg-white hover:border-[#C8D5CC] focus-within:border-[#0B6B2D] focus-within:ring-4 focus-within:ring-[#0B6B2D]/10"
        }`}
      >

        {Icon && (
          <Icon
            size={15}
            className={
              disabled
                ? "text-[#B3BBB6]"
                : "text-[#0B6B2D]"
            }
          />
        )}

        <input
          id={name}
          name={name}
          type={type}
          value={value}
          onChange={onChange}
          placeholder={placeholder}
          disabled={disabled}
          className="w-full bg-transparent text-[10px] text-[#344054] outline-none placeholder:text-[#A1AAA4] disabled:cursor-not-allowed disabled:text-[#98A2B3]"
        />

      </div>
    </div>
  );
};

// ==========================================================
// PASSWORD FIELD
// ==========================================================

const PasswordField = ({
  label,
  name,
  value,
  onChange,
  show,
  setShow,
  disabled,
  placeholder,
}) => {
  return (
    <div>

      <label
        htmlFor={name}
        className="mb-1.5 block text-[9px] font-semibold uppercase tracking-wide text-[#98A2B3]"
      >
        {label}
      </label>

      <div
        className={`flex h-11 items-center gap-2.5 rounded-xl border border-[#E5EAE7] px-3.5 transition ${
          disabled
            ? "bg-[#F5F7F6]"
            : "bg-white hover:border-[#C8D5CC] focus-within:border-[#0B6B2D] focus-within:ring-4 focus-within:ring-[#0B6B2D]/10"
        }`}
      >

        <Lock
          size={15}
          className="shrink-0 text-[#0B6B2D]"
        />

        <input
          id={name}
          name={name}
          type={
            show
              ? "text"
              : "password"
          }
          value={value}
          onChange={onChange}
          placeholder={placeholder}
          disabled={disabled}
          autoComplete="off"
          className="w-full bg-transparent text-[10px] text-[#344054] outline-none placeholder:text-[#A1AAA4] disabled:cursor-not-allowed disabled:text-[#98A2B3]"
        />

        <button
          type="button"
          onClick={() =>
            setShow(
              (prev) => !prev
            )
          }
          disabled={disabled}
          className="flex shrink-0 items-center justify-center text-[#98A2B3] transition hover:text-[#0B6B2D] disabled:cursor-not-allowed"
          title={
            show
              ? "Hide password"
              : "Show password"
          }
        >
          {show ? (
            <EyeOff size={15} />
          ) : (
            <Eye size={15} />
          )}
        </button>

      </div>
    </div>
  );
};

export default Settings;
