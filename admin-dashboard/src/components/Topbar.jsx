import {
  useEffect,
  useRef,
  useState,
} from "react";

import {
  useLocation,
  useNavigate,
} from "react-router-dom";

import {
  Search,
  Bell,
  ChevronDown,
  Settings,
  LogOut,
  UserRound,
  Users,
  Truck,
  Leaf,
  Loader2,
  X,
} from "lucide-react";

import AdminNotifications from "./AdminNotifications";

const API_BASE_URL =
  "https://final-year-research-rust.vercel.app";

const Topbar = () => {
  const navigate = useNavigate();
  const location = useLocation();

  // ==========================================================
  // PROFILE
  // ==========================================================

  const [profileOpen, setProfileOpen] =
    useState(false);

  const [admin, setAdmin] =
    useState(null);

  const [profileImageError, setProfileImageError] =
    useState(false);

  // ==========================================================
  // NOTIFICATIONS
  // ==========================================================

  const [notificationOpen, setNotificationOpen] =
    useState(false);

  const [unreadCount, setUnreadCount] =
    useState(0);

  // ==========================================================
  // SEARCH
  // ==========================================================

  const [searchQuery, setSearchQuery] =
    useState("");

  const [searchResults, setSearchResults] =
    useState([]);

  const [searchLoading, setSearchLoading] =
    useState(false);

  const [searchOpen, setSearchOpen] =
    useState(false);

  const [searchError, setSearchError] =
    useState("");

  // ==========================================================
  // REFS
  // ==========================================================

  const dropdownRef =
    useRef(null);

  const notificationRef =
    useRef(null);

  const searchRef =
    useRef(null);

  const searchRequestRef =
    useRef(0);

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
  // LOAD + LISTEN ADMIN DATA
  // ==========================================================

  useEffect(() => {
    const loadStoredAdmin = () => {
      try {
        const storedAdmin =
          localStorage.getItem(
            "adminData"
          ) ||
          sessionStorage.getItem(
            "adminData"
          );

        if (storedAdmin) {
          setAdmin(
            JSON.parse(storedAdmin)
          );
        }
      } catch (error) {
        console.error(
          "Admin data loading error:",
          error
        );
      }
    };

    loadStoredAdmin();

    const handleAdminDataUpdated = (
      event
    ) => {
      if (event.detail) {
        setAdmin((prev) => ({
          ...prev,
          ...event.detail,
        }));

        setProfileImageError(false);
      } else {
        loadStoredAdmin();
      }
    };

    const handleStorage = (
      event
    ) => {
      if (
        event.key === "adminData"
      ) {
        setProfileImageError(false);
        loadStoredAdmin();
      }
    };

    window.addEventListener(
      "adminDataUpdated",
      handleAdminDataUpdated
    );

    window.addEventListener(
      "storage",
      handleStorage
    );

    return () => {
      window.removeEventListener(
        "adminDataUpdated",
        handleAdminDataUpdated
      );

      window.removeEventListener(
        "storage",
        handleStorage
      );
    };
  }, []);

  // ==========================================================
  // LOAD UNREAD COUNT
  // ==========================================================

  const loadUnreadCount =
    async () => {
      try {
        const token =
          getToken();

        if (!token) {
          setUnreadCount(0);
          return;
        }

        const response =
          await fetch(
            `${API_BASE_URL}/api/admin-notifications`,
            {
              method: "GET",
              headers: {
                Authorization:
                  `Bearer ${token}`,
                "Content-Type":
                  "application/json",
              },
            }
          );

        if (!response.ok) {
          return;
        }

        const data =
          await response.json();

        if (data.success) {
          setUnreadCount(
            Number(
              data.unread_count || 0
            )
          );
        }
      } catch (error) {
        console.error(
          "Unread count error:",
          error
        );
      }
    };

  useEffect(() => {
    loadUnreadCount();

    const interval =
      setInterval(
        loadUnreadCount,
        30000
      );

    return () => {
      clearInterval(
        interval
      );
    };
  }, []);

  // ==========================================================
  // GLOBAL SEARCH
  // ==========================================================

  useEffect(() => {
    const query =
      searchQuery.trim();

    if (!query) {
      setSearchResults([]);
      setSearchLoading(false);
      setSearchOpen(false);
      setSearchError("");
      return;
    }

    setSearchOpen(true);
    setSearchLoading(true);
    setSearchError("");

    const requestId =
      ++searchRequestRef.current;

    const timer =
      setTimeout(
        async () => {
          try {
            const token =
              getToken();

            const url =
              `${API_BASE_URL}/api/admin/search?q=${encodeURIComponent(
                query
              )}`;

            console.log(
              "Global search request:",
              url
            );

            const response =
              await fetch(
                url,
                {
                  method: "GET",
                  headers: {
                    Accept:
                      "application/json",
                    "Content-Type":
                      "application/json",
                    ...(token
                      ? {
                          Authorization:
                            `Bearer ${token}`,
                        }
                      : {}),
                  },
                }
              );

            const data =
              await response.json();

            console.log(
              "Global search response:",
              data
            );

            /*
              Ignore old requests.

              Example:
              User types "Amal"
              then quickly types "Amila"

              If the "Amal" request finishes
              after "Amila", it should not
              overwrite the newer result.
            */
            if (
              requestId !==
              searchRequestRef.current
            ) {
              return;
            }

            if (
              response.ok &&
              data?.success
            ) {
              setSearchResults(
                Array.isArray(
                  data.results
                )
                  ? data.results
                  : []
              );

              setSearchError("");
            } else {
              setSearchResults([]);

              setSearchError(
                data?.message ||
                  "Search failed."
              );
            }
          } catch (error) {
            console.error(
              "Global search error:",
              error
            );

            if (
              requestId !==
              searchRequestRef.current
            ) {
              return;
            }

            setSearchResults([]);

            setSearchError(
              "Unable to connect to the search service."
            );
          } finally {
            if (
              requestId ===
              searchRequestRef.current
            ) {
              setSearchLoading(
                false
              );
            }
          }
        },
        250
      );

    return () => {
      clearTimeout(timer);
    };
  }, [searchQuery]);

  // ==========================================================
  // CLEAR SEARCH
  // ==========================================================

  const clearSearch = () => {
    searchRequestRef.current += 1;

    setSearchQuery("");
    setSearchResults([]);
    setSearchOpen(false);
    setSearchLoading(false);
    setSearchError("");
  };

  // ==========================================================
  // SEARCH RESULT NAVIGATION
  // ==========================================================

  const handleSearchResultClick =
    (result) => {
      if (!result) {
        return;
      }

      /*
        Close search first.
      */
      setSearchOpen(false);
      setSearchQuery("");
      setSearchResults([]);
      setSearchError("");

      /*
        IMPORTANT:
        Use the main management pages instead
        of assuming /farmers/:id or
        /collectors/:id detail routes exist.
      */

      if (
        result.type ===
        "farmer"
      ) {
        navigate(
          "/farmers",
          {
            state: {
              searchQuery:
                result.code,
              searchResult:
                result,
            },
          }
        );

        return;
      }

      if (
        result.type ===
        "collector"
      ) {
        navigate(
          "/collectors",
          {
            state: {
              searchQuery:
                result.code,
              searchResult:
                result,
            },
          }
        );

        return;
      }

      if (
        result.type ===
        "collection"
      ) {
        navigate(
          "/collections",
          {
            state: {
              searchQuery:
                result.code,
              searchResult:
                result,
            },
          }
        );

        return;
      }
    };

  // ==========================================================
  // ENTER SEARCH
  // ==========================================================

  const handleSearchKeyDown =
    (event) => {
      if (
        event.key !==
        "Enter"
      ) {
        return;
      }

      event.preventDefault();

      if (
        searchResults.length >
        0
      ) {
        handleSearchResultClick(
          searchResults[0]
        );
      }
    };

  // ==========================================================
  // PAGE DETAILS
  // ==========================================================

  const pageDetails = {
    "/": {
      title: "Dashboard",
      subtitle:
        "Management System",
    },

    "/farmers": {
      title: "Farmers",
      subtitle:
        "Management System",
    },

    "/collectors": {
      title: "Collectors",
      subtitle:
        "Management System",
    },

    "/collections": {
      title: "Collections",
      subtitle:
        "Management System",
    },

    "/verifications": {
      title: "Verifications",
      subtitle:
        "Management System",
    },

    "/notifications": {
      title: "Notifications",
      subtitle:
        "Management System",
    },

    "/reports": {
      title: "Reports",
      subtitle:
        "Management System",
    },

    "/settings": {
      title: "Settings",
      subtitle:
        "Management System",
    },
  };

  const currentPage =
    pageDetails[
      location.pathname
    ] || {
      title:
        "Tea Collection",
      subtitle:
        "Management System",
    };

  // ==========================================================
  // CLOSE OUTSIDE
  // ==========================================================

  useEffect(() => {
    const handleOutsideClick = (
      event
    ) => {
      if (
        dropdownRef.current &&
        !dropdownRef.current.contains(
          event.target
        )
      ) {
        setProfileOpen(false);
      }

      if (
        notificationRef.current &&
        !notificationRef.current.contains(
          event.target
        )
      ) {
        setNotificationOpen(
          false
        );
      }

      if (
        searchRef.current &&
        !searchRef.current.contains(
          event.target
        )
      ) {
        setSearchOpen(false);
      }
    };

    const handleEscape = (
      event
    ) => {
      if (
        event.key ===
        "Escape"
      ) {
        setSearchOpen(false);
      }
    };

    document.addEventListener(
      "mousedown",
      handleOutsideClick
    );

    document.addEventListener(
      "keydown",
      handleEscape
    );

    return () => {
      document.removeEventListener(
        "mousedown",
        handleOutsideClick
      );

      document.removeEventListener(
        "keydown",
        handleEscape
      );
    };
  }, []);

  // ==========================================================
  // SETTINGS
  // ==========================================================

  const handleSettings =
    () => {
      setProfileOpen(false);
      navigate("/settings");
    };

  // ==========================================================
  // LOGOUT
  // ==========================================================

  const handleLogout =
    () => {
      setProfileOpen(false);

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

      setAdmin(null);
      setUnreadCount(0);

      navigate("/login");
    };

  // ==========================================================
  // NOTIFICATION TOGGLE
  // ==========================================================

  const handleNotificationToggle =
    () => {
      setNotificationOpen(
        (prev) => !prev
      );

      setProfileOpen(false);
      setSearchOpen(false);
    };

  // ==========================================================
  // NOTIFICATION CLOSE
  // ==========================================================

  const handleNotificationClose =
    () => {
      setNotificationOpen(
        false
      );

      loadUnreadCount();
    };

  // ==========================================================
  // ADMIN DETAILS
  // ==========================================================

  const adminName =
    admin?.full_name ||
    "Administrator";

  const adminRole =
    admin?.role ||
    "Administrator";

  const adminEmail =
    admin?.email || "";

  const avatarLetter =
    adminName
      ?.trim()
      ?.charAt(0)
      ?.toUpperCase() ||
    "A";

  // ==========================================================
  // PROFILE IMAGE URL
  // ==========================================================

  const getProfileImageUrl =
    (image) => {
      if (!image) {
        return "";
      }

      if (
        image.startsWith(
          "http://"
        ) ||
        image.startsWith(
          "https://"
        )
      ) {
        return image;
      }

      return `${API_BASE_URL}${
        image.startsWith("/")
          ? ""
          : "/"
      }${image}`;
    };

  const profileImage =
    getProfileImageUrl(
      admin?.profile_image
    );

  // ==========================================================
  // SEARCH ICON
  // ==========================================================

  const getSearchIcon =
    (type) => {
      if (
        type === "farmer"
      ) {
        return (
          <Users
            size={17}
            strokeWidth={1.8}
          />
        );
      }

      if (
        type === "collector"
      ) {
        return (
          <Truck
            size={17}
            strokeWidth={1.8}
          />
        );
      }

      return (
        <Leaf
          size={17}
          strokeWidth={1.8}
        />
      );
    };

  // ==========================================================
  // SEARCH TYPE LABEL
  // ==========================================================

  const getSearchTypeLabel =
    (type) => {
      if (
        type === "farmer"
      ) {
        return "Farmer";
      }

      if (
        type === "collector"
      ) {
        return "Collector";
      }

      return "Collection";
    };

  // ==========================================================
  // STATUS
  // ==========================================================

  const getStatusClass =
    (status) => {
      const normalized =
        String(
          status || ""
        ).toLowerCase();

      if (
        normalized ===
        "active"
      ) {
        return "bg-[#E8F6ED] text-[#087443]";
      }

      if (
        normalized ===
        "verified"
      ) {
        return "bg-[#E8F6ED] text-[#087443]";
      }

      if (
        normalized ===
        "approved"
      ) {
        return "bg-[#E8F6ED] text-[#087443]";
      }

      if (
        normalized ===
        "pending"
      ) {
        return "bg-[#FFF7E6] text-[#B54708]";
      }

      if (
        normalized ===
        "rejected"
      ) {
        return "bg-[#FFF1F0] text-[#D92D20]";
      }

      return "bg-[#F2F4F7] text-[#667085]";
    };

  // ==========================================================
  // UI
  // ==========================================================

  return (
    <header
      className="
        fixed
        left-[230px]
        right-0
        top-0
        z-40
        flex
        h-[82px]
        items-center
        justify-between
        border-b
        border-[#E5EAE7]
        bg-white
        px-7
      "
    >
      {/* ====================================================
          LEFT
      ==================================================== */}

      <div>
        <h1
          className="
            text-[18px]
            font-bold
            tracking-[-0.03em]
            text-[#17211C]
          "
        >
          {currentPage.title}
        </h1>

        <p
          className="
            mt-1
            text-[9px]
            font-medium
            text-[#98A2B3]
          "
        >
          {currentPage.subtitle}
        </p>
      </div>

      {/* ====================================================
          RIGHT
      ==================================================== */}

      <div className="flex items-center gap-3">

        {/* ==================================================
            SEARCH
        ================================================== */}

        <div
          ref={searchRef}
          className="
            relative
            hidden
            lg:block
          "
        >
          <div
            className={`
              flex
              h-[42px]
              w-[260px]
              items-center
              gap-2.5
              rounded-xl
              border
              bg-[#F9FBFA]
              px-3.5
              transition-all

              ${
                searchOpen
                  ? "border-[#BFD8C6] bg-white shadow-[0_6px_20px_rgba(16,24,40,0.06)]"
                  : "border-[#E1E7E3]"
              }
            `}
          >
            {searchLoading ? (
              <Loader2
                size={16}
                className="
                  shrink-0
                  animate-spin
                  text-[#0B6B2D]
                "
              />
            ) : (
              <Search
                size={16}
                className="
                  shrink-0
                  text-[#98A2B3]
                "
              />
            )}

            <input
              type="text"
              value={searchQuery}
              onChange={(event) => {
                const value =
                  event.target.value;

                setSearchQuery(
                  value
                );

                setSearchError("");

                setSearchOpen(
                  value.trim()
                    .length > 0
                );
              }}
              onFocus={() => {
                if (
                  searchQuery.trim()
                ) {
                  setSearchOpen(
                    true
                  );
                }
              }}
              onKeyDown={
                handleSearchKeyDown
              }
              placeholder="Search farmers, collectors..."
              className="
                w-full
                bg-transparent
                text-[10px]
                text-[#344054]
                outline-none
                placeholder:text-[#98A2B3]
              "
            />

            {searchQuery && (
              <button
                type="button"
                onClick={
                  clearSearch
                }
                className="
                  flex
                  h-5
                  w-5
                  shrink-0
                  items-center
                  justify-center
                  rounded-full
                  text-[#98A2B3]
                  hover:bg-[#EAF1EC]
                  hover:text-[#344054]
                "
              >
                <X size={12} />
              </button>
            )}
          </div>

          {/* ================================================
              SEARCH DROPDOWN
          ================================================ */}

          {searchOpen && (
            <div
              className="
                absolute
                right-0
                top-[50px]
                z-[100]
                w-[390px]
                overflow-hidden
                rounded-2xl
                border
                border-[#E1E7E3]
                bg-white
                shadow-[0_18px_45px_rgba(16,24,40,0.14)]
              "
            >
              {/* SEARCH HEADER */}

              <div
                className="
                  border-b
                  border-[#EDF1EE]
                  px-4
                  py-3
                "
              >
                <p
                  className="
                    text-[9px]
                    font-bold
                    uppercase
                    tracking-[0.08em]
                    text-[#98A2B3]
                  "
                >
                  Search results
                </p>

                {searchQuery && (
                  <p
                    className="
                      mt-1
                      truncate
                      text-[11px]
                      font-semibold
                      text-[#17211C]
                    "
                  >
                    “{searchQuery}”
                  </p>
                )}
              </div>

              {/* LOADING */}

              {searchLoading && (
                <div
                  className="
                    flex
                    items-center
                    justify-center
                    gap-2
                    px-4
                    py-8
                    text-[10px]
                    text-[#98A2B3]
                  "
                >
                  <Loader2
                    size={15}
                    className="
                      animate-spin
                      text-[#0B6B2D]
                    "
                  />

                  Searching...
                </div>
              )}

              {/* SEARCH ERROR */}

              {!searchLoading &&
                searchError && (
                  <div
                    className="
                      px-5
                      py-8
                      text-center
                    "
                  >
                    <div
                      className="
                        mx-auto
                        flex
                        h-10
                        w-10
                        items-center
                        justify-center
                        rounded-full
                        bg-[#FFF1F0]
                        text-[#D92D20]
                      "
                    >
                      <X
                        size={17}
                      />
                    </div>

                    <p
                      className="
                        mt-3
                        text-[11px]
                        font-bold
                        text-[#344054]
                      "
                    >
                      Search unavailable
                    </p>

                    <p
                      className="
                        mt-1
                        text-[9px]
                        text-[#98A2B3]
                      "
                    >
                      {searchError}
                    </p>
                  </div>
                )}

              {/* NO RESULTS */}

              {!searchLoading &&
                !searchError &&
                searchQuery.trim() &&
                searchResults.length ===
                  0 && (
                  <div
                    className="
                      px-5
                      py-9
                      text-center
                    "
                  >
                    <div
                      className="
                        mx-auto
                        flex
                        h-10
                        w-10
                        items-center
                        justify-center
                        rounded-full
                        bg-[#F2F6F3]
                        text-[#98A2B3]
                      "
                    >
                      <Search
                        size={17}
                      />
                    </div>

                    <p
                      className="
                        mt-3
                        text-[11px]
                        font-bold
                        text-[#344054]
                      "
                    >
                      No results found
                    </p>

                    <p
                      className="
                        mt-1
                        text-[9px]
                        text-[#98A2B3]
                      "
                    >
                      Try a farmer ID,
                      collector ID,
                      name or phone number.
                    </p>
                  </div>
                )}

              {/* RESULTS */}

              {!searchLoading &&
                !searchError &&
                searchResults.length >
                  0 && (
                  <div
                    className="
                      max-h-[420px]
                      overflow-y-auto
                      p-2
                    "
                  >
                    {searchResults.map(
                      (
                        result,
                        index
                      ) => (
                        <button
                          key={`${result.type}-${result.id}-${index}`}
                          type="button"
                          onClick={() =>
                            handleSearchResultClick(
                              result
                            )
                          }
                          className="
                            flex
                            w-full
                            items-center
                            gap-3
                            rounded-xl
                            px-3
                            py-3
                            text-left
                            transition-colors
                            hover:bg-[#F3F8F4]
                          "
                        >
                          {/* ICON */}

                          <div
                            className="
                              flex
                              h-9
                              w-9
                              shrink-0
                              items-center
                              justify-center
                              rounded-xl
                              bg-[#EAF5ED]
                              text-[#0B6B2D]
                            "
                          >
                            {getSearchIcon(
                              result.type
                            )}
                          </div>

                          {/* DETAILS */}

                          <div
                            className="
                              min-w-0
                              flex-1
                            "
                          >
                            <div
                              className="
                                flex
                                items-center
                                gap-2
                              "
                            >
                              <p
                                className="
                                  truncate
                                  text-[10px]
                                  font-bold
                                  text-[#17211C]
                                "
                              >
                                {result.name}
                              </p>

                              <span
                                className="
                                  shrink-0
                                  text-[7px]
                                  font-semibold
                                  text-[#98A2B3]
                                "
                              >
                                {getSearchTypeLabel(
                                  result.type
                                )}
                              </span>
                            </div>

                            <p
                              className="
                                mt-1
                                truncate
                                text-[8px]
                                text-[#667085]
                              "
                            >
                              {result.code}

                              {result.subtitle &&
                                ` • ${result.subtitle}`}
                            </p>

                            {result.route_name && (
                              <p
                                className="
                                  mt-1
                                  truncate
                                  text-[7px]
                                  font-medium
                                  text-[#98A2B3]
                                "
                              >
                                Route:{" "}
                                {
                                  result.route_name
                                }
                              </p>
                            )}
                          </div>

                          {/* STATUS */}

                          {result.status && (
                            <span
                              className={`
                                shrink-0
                                rounded-full
                                px-2
                                py-1
                                text-[7px]
                                font-bold
                                capitalize
                                ${getStatusClass(
                                  result.status
                                )}
                              `}
                            >
                              {
                                result.status
                              }
                            </span>
                          )}
                        </button>
                      )
                    )}
                  </div>
                )}

              {/* FOOTER */}

              {!searchLoading &&
                !searchError &&
                searchResults.length >
                  0 && (
                  <div
                    className="
                      border-t
                      border-[#EDF1EE]
                      px-4
                      py-2.5
                    "
                  >
                    <p
                      className="
                        text-center
                        text-[7px]
                        font-medium
                        text-[#98A2B3]
                      "
                    >
                      Click a result to
                      open it
                    </p>
                  </div>
                )}
            </div>
          )}
        </div>

        {/* ==================================================
            NOTIFICATIONS
        ================================================== */}

        <div
          ref={
            notificationRef
          }
          className="relative"
        >
          <button
            type="button"
            onClick={
              handleNotificationToggle
            }
            className={`
              relative
              flex
              h-[42px]
              w-[42px]
              items-center
              justify-center
              rounded-xl
              border
              transition-all

              ${
                notificationOpen
                  ? "border-[#BFD8C6] bg-[#F2F8F4] text-[#0B6B2D]"
                  : "border-[#E1E7E3] bg-white text-[#667085]"
              }

              hover:border-[#BFD8C6]
              hover:bg-[#F4F9F5]
              hover:text-[#0B6B2D]
            `}
          >
            <Bell
              size={17}
              strokeWidth={1.9}
            />

            {unreadCount > 0 && (
              <>
                <span
                  className="
                    absolute
                    right-[9px]
                    top-[8px]
                    h-[6px]
                    w-[6px]
                    rounded-full
                    border
                    border-white
                    bg-[#E05252]
                  "
                />

                {unreadCount > 9 && (
                  <span
                    className="
                      absolute
                      -right-1
                      -top-1
                      flex
                      h-4
                      min-w-4
                      items-center
                      justify-center
                      rounded-full
                      bg-[#E05252]
                      px-1
                      text-[7px]
                      font-bold
                      text-white
                    "
                  >
                    {unreadCount >
                    99
                      ? "99+"
                      : unreadCount}
                  </span>
                )}
              </>
            )}
          </button>

          {notificationOpen && (
            <AdminNotifications
              onClose={
                handleNotificationClose
              }
            />
          )}
        </div>

        {/* ==================================================
            DIVIDER
        ================================================== */}

        <div
          className="
            mx-1
            h-8
            w-px
            bg-[#E5EAE7]
          "
        />

        {/* ==================================================
            PROFILE
        ================================================== */}

        <div
          ref={dropdownRef}
          className="relative"
        >
          <button
            type="button"
            onClick={() => {
              setProfileOpen(
                (prev) => !prev
              );

              setNotificationOpen(
                false
              );

              setSearchOpen(
                false
              );
            }}
            className={`
              flex
              items-center
              gap-3
              rounded-xl
              px-2
              py-1.5

              ${
                profileOpen
                  ? "bg-[#F2F8F4]"
                  : "hover:bg-[#F7FAF8]"
              }
            `}
          >
            {/* AVATAR */}

            <div
              className="
                flex
                h-[38px]
                w-[38px]
                shrink-0
                items-center
                justify-center
                overflow-hidden
                rounded-full
                bg-[#0B6B2D]
                text-[11px]
                font-bold
                text-white
              "
            >
              {profileImage &&
              !profileImageError ? (
                <img
                  key={
                    profileImage
                  }
                  src={
                    profileImage
                  }
                  alt={
                    adminName
                  }
                  className="
                    h-full
                    w-full
                    object-cover
                  "
                  onError={() =>
                    setProfileImageError(
                      true
                    )
                  }
                />
              ) : (
                avatarLetter
              )}
            </div>

            {/* DETAILS */}

            <div
              className="
                hidden
                text-left
                sm:block
              "
            >
              <p
                className="
                  max-w-[140px]
                  truncate
                  text-[11px]
                  font-bold
                  leading-tight
                  text-[#17211C]
                "
              >
                {adminName}
              </p>

              <p
                className="
                  mt-1
                  max-w-[140px]
                  truncate
                  text-[8px]
                  font-medium
                  text-[#98A2B3]
                "
              >
                {adminRole}
              </p>
            </div>

            <ChevronDown
              size={15}
              className={`
                hidden
                text-[#98A2B3]
                transition-transform
                sm:block

                ${
                  profileOpen
                    ? "rotate-180 text-[#0B6B2D]"
                    : ""
                }
              `}
            />
          </button>

          {/* PROFILE DROPDOWN */}

          {profileOpen && (
            <div
              className="
                absolute
                right-0
                top-[54px]
                w-[250px]
                overflow-hidden
                rounded-2xl
                border
                border-[#E1E7E3]
                bg-white
                shadow-[0_15px_40px_rgba(16,24,40,0.12)]
              "
            >
              {/* HEADER */}

              <div
                className="
                  border-b
                  border-[#EDF1EE]
                  p-4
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
                      h-10
                      w-10
                      shrink-0
                      items-center
                      justify-center
                      overflow-hidden
                      rounded-full
                      bg-[#E5F2E9]
                      text-[#0B6B2D]
                    "
                  >
                    {profileImage &&
                    !profileImageError ? (
                      <img
                        key={`dropdown-${profileImage}`}
                        src={
                          profileImage
                        }
                        alt={
                          adminName
                        }
                        className="
                          h-full
                          w-full
                          object-cover
                        "
                        onError={() =>
                          setProfileImageError(
                            true
                          )
                        }
                      />
                    ) : (
                      <UserRound
                        size={18}
                      />
                    )}
                  </div>

                  <div
                    className="
                      min-w-0
                    "
                  >
                    <p
                      className="
                        truncate
                        text-[11px]
                        font-bold
                        text-[#17211C]
                      "
                    >
                      {adminName}
                    </p>

                    <p
                      className="
                        mt-0.5
                        truncate
                        text-[8px]
                        text-[#98A2B3]
                      "
                    >
                      {adminEmail ||
                        "System Administrator"}
                    </p>
                  </div>
                </div>
              </div>

              {/* OPTIONS */}

              <div className="p-2">
                <button
                  type="button"
                  onClick={
                    handleSettings
                  }
                  className="
                    flex
                    w-full
                    items-center
                    gap-3
                    rounded-xl
                    px-3
                    py-2.5
                    text-left
                    text-[10px]
                    font-medium
                    text-[#475467]
                    hover:bg-[#F2F8F4]
                    hover:text-[#0B6B2D]
                  "
                >
                  <Settings
                    size={16}
                  />

                  Settings
                </button>

                <button
                  type="button"
                  onClick={
                    handleLogout
                  }
                  className="
                    mt-1
                    flex
                    w-full
                    items-center
                    gap-3
                    rounded-xl
                    px-3
                    py-2.5
                    text-left
                    text-[10px]
                    font-medium
                    text-[#D92D20]
                    hover:bg-[#FFF3F2]
                  "
                >
                  <LogOut
                    size={16}
                  />

                  Logout
                </button>
              </div>
            </div>
          )}
        </div>
      </div>
    </header>
  );
};

export default Topbar;