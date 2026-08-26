import {
  ArrowLeft,
  UserRound,
  CreditCard,
  Phone,
  MapPin,
  Building2,
  Route,
  Users,
  CheckCircle2,
  Search,
  Save,
  X,
} from "lucide-react";

import {
  useEffect,
  useMemo,
  useState,
} from "react";

import {
  useNavigate,
  useParams,
} from "react-router-dom";

const API_BASE_URL =
  "http://localhost:5000/api/admin/collectors";

const CollectorDetails = () => {
  const navigate = useNavigate();

  const { collectorId } = useParams();

  const [collector, setCollector] =
    useState(null);

  const [availableRoutes, setAvailableRoutes] =
    useState([]);

  const [farmers, setFarmers] =
    useState([]);

  const [selectedRouteId, setSelectedRouteId] =
    useState("");

  const [showRouteEditor, setShowRouteEditor] =
    useState(false);

  const [searchText, setSearchText] =
    useState("");

  const [isLoading, setIsLoading] =
    useState(true);

  const [isSaving, setIsSaving] =
    useState(false);

  const [error, setError] =
    useState("");

  const [successMessage, setSuccessMessage] =
    useState("");

  // =========================================================
  // LOAD COLLECTOR
  // =========================================================

  const loadCollector = async () => {
    const response = await fetch(
      `${API_BASE_URL}/${collectorId}`
    );

    const data = await response.json();

    if (!response.ok || !data.success) {
      throw new Error(
        data.message ||
          "Failed to load collector"
      );
    }

    setCollector(data.collector);

    setSelectedRouteId(
      data.collector.route_id
        ? String(data.collector.route_id)
        : ""
    );
  };

  // =========================================================
  // LOAD ROUTES
  // =========================================================

  const loadRoutes = async () => {
    const response = await fetch(
      `${API_BASE_URL}/routes`
    );

    const data = await response.json();

    if (!response.ok || !data.success) {
      throw new Error(
        data.message ||
          "Failed to load routes"
      );
    }

    setAvailableRoutes(
      data.routes || []
    );
  };

  // =========================================================
  // LOAD COLLECTOR FARMERS
  // =========================================================

  const loadFarmers = async () => {
    const response = await fetch(
      `${API_BASE_URL}/${collectorId}/farmers`
    );

    const data = await response.json();

    if (!response.ok || !data.success) {
      throw new Error(
        data.message ||
          "Failed to load route farmers"
      );
    }

    setFarmers(
      data.farmers || []
    );
  };

  // =========================================================
  // INITIAL LOAD
  // =========================================================

  const loadPageData = async () => {
    try {
      setIsLoading(true);

      setError("");

      await Promise.all([
        loadCollector(),
        loadRoutes(),
        loadFarmers(),
      ]);
    } catch (err) {
      console.error(
        "Collector page error:",
        err
      );

      setError(
        err.message ||
          "Could not load collector details."
      );
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => {
    if (collectorId) {
      loadPageData();
    }
  }, [collectorId]);

  // =========================================================
  // FILTER FARMERS
  // =========================================================

  const filteredFarmers = useMemo(() => {
    const search =
      searchText.trim().toLowerCase();

    if (!search) {
      return farmers;
    }

    return farmers.filter((farmer) => {
      const values = [
        farmer.farmer_id,
        farmer.full_name,
        farmer.phone_number,
        farmer.district,
      ];

      return values
        .filter(Boolean)
        .join(" ")
        .toLowerCase()
        .includes(search);
    });
  }, [
    farmers,
    searchText,
  ]);

  // =========================================================
  // SAVE ROUTE ASSIGNMENT
  // =========================================================

  const handleSaveRoute = async () => {
    if (!selectedRouteId) {
      alert(
        "Please select a route."
      );

      return;
    }

    try {
      setIsSaving(true);

      setError("");

      setSuccessMessage("");

      const response = await fetch(
        `${API_BASE_URL}/${collectorId}/route`,
        {
          method: "PATCH",

          headers: {
            "Content-Type":
              "application/json",
          },

          body: JSON.stringify({
            route_id:
              Number(selectedRouteId),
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
            "Failed to assign route"
        );
      }

      // Reload real DB data
      await loadCollector();

      await loadFarmers();

      setShowRouteEditor(false);

      setSuccessMessage(
        data.message ||
          "Route assigned successfully."
      );

      setTimeout(() => {
        setSuccessMessage("");
      }, 4000);
    } catch (err) {
      console.error(
        "Route assignment error:",
        err
      );

      setError(
        err.message ||
          "Could not assign route."
      );
    } finally {
      setIsSaving(false);
    }
  };

  // =========================================================
  // CANCEL ROUTE EDIT
  // =========================================================

  const handleCancel = () => {
    setSelectedRouteId(
      collector?.route_id
        ? String(collector.route_id)
        : ""
    );

    setShowRouteEditor(false);
  };

  // =========================================================
  // LOADING
  // =========================================================

  if (isLoading) {
    return (
      <div className="flex min-h-[450px] items-center justify-center">

        <div className="flex flex-col items-center gap-3">

          <div className="h-8 w-8 animate-spin rounded-full border-2 border-[#DDE7E0] border-t-[#0B6B2D]" />

          <p className="text-[10px] font-medium text-[#667085]">
            Loading collector details...
          </p>

        </div>

      </div>
    );
  }

  // =========================================================
  // COLLECTOR NOT FOUND
  // =========================================================

  if (!collector) {
    return (
      <div className="w-full">

        <button
          type="button"
          onClick={() =>
            navigate("/collectors")
          }
          className="flex h-10 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-4 text-[10px] font-semibold text-[#667085]"
        >
          <ArrowLeft size={15} />

          Back to Collectors
        </button>

        <div className="mt-5 rounded-xl border border-[#F7C5C1] bg-[#FFF4F3] p-5">

          <p className="text-[10px] font-semibold text-[#B42318]">
            {error ||
              "Collector not found."}
          </p>

        </div>

      </div>
    );
  }

  // =========================================================
  // SELECTED ROUTE
  // =========================================================

  const selectedRoute =
    availableRoutes.find(
      (route) =>
        String(route.id) ===
        String(selectedRouteId)
    );

  return (
    <div className="w-full">

      {/* =====================================================
          TOP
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

          <div className="flex items-center gap-2">

            <h1 className="text-[17px] font-bold text-[#18211D]">
              Collector Details
            </h1>

            <StatusBadge
              status={collector.status}
            />

          </div>

          <p className="mt-1 text-[10px] text-[#667085]">
            {collector.collector_id}
          </p>

        </div>

      </div>

      {/* =====================================================
          SUCCESS
      ===================================================== */}

      {successMessage && (
        <div className="mb-5 flex items-center gap-2 rounded-xl border border-[#B7DFC2] bg-[#F0F9F2] px-4 py-3">

          <CheckCircle2
            size={15}
            className="text-[#0B6B2D]"
          />

          <p className="text-[10px] font-semibold text-[#0B6B2D]">
            {successMessage}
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
          COLLECTOR INFORMATION
      ===================================================== */}

      <section className="overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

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
                Personal and account information.
              </p>

            </div>

          </div>

        </div>

        <div className="grid grid-cols-1 gap-x-10 gap-y-6 p-6 md:grid-cols-2 xl:grid-cols-3">

          <DetailItem
            icon={UserRound}
            label="Full Name"
            value={
              collector.full_name ||
              "Not provided"
            }
          />

          <DetailItem
            icon={CreditCard}
            label="NIC Number"
            value={
              collector.nic_number ||
              "Not provided"
            }
          />

          <DetailItem
            icon={Phone}
            label="Phone Number"
            value={
              collector.phone_number ||
              "Not provided"
            }
          />

        </div>

      </section>

      {/* =====================================================
          OPERATIONAL ASSIGNMENT
      ===================================================== */}

      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="flex flex-wrap items-center justify-between gap-4 border-b border-[#EEF1EF] px-6 py-5">

          <div className="flex items-center gap-3">

            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">

              <Route size={20} />

            </div>

            <div>

              <h2 className="text-[14px] font-bold text-[#18211D]">
                Operational Assignment
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Route and collection center assigned by admin.
              </p>

            </div>

          </div>

          {!showRouteEditor && (
            <button
              type="button"
              onClick={() => {
                setSelectedRouteId(
                  collector.route_id
                    ? String(
                        collector.route_id
                      )
                    : ""
                );

                setShowRouteEditor(
                  true
                );
              }}
              className="rounded-xl border border-[#0B6B2D] bg-white px-4 py-2.5 text-[10px] font-semibold text-[#0B6B2D] transition hover:bg-[#F0F8F2]"
            >
              {collector.route_id
                ? "Change Route Assignment"
                : "Assign Route"}
            </button>
          )}

        </div>

        {/* CURRENT ROUTE */}

        {!showRouteEditor && (
          <div className="grid grid-cols-1 gap-4 p-6 md:grid-cols-2">

            <AssignmentCard
              icon={MapPin}
              label="Assigned Route"
              value={
                collector.route_name ||
                "Not Assigned"
              }
              empty={
                !collector.route_name
              }
            />

            <AssignmentCard
              icon={Building2}
              label="Collection Center"
              value={
                collector.collection_center ||
                "Not Assigned"
              }
              empty={
                !collector.collection_center
              }
            />

          </div>
        )}

        {/* =================================================
            ROUTE EDITOR
        ================================================= */}

        {showRouteEditor && (
          <div className="p-6">

            <div className="rounded-xl border border-[#DDE8E0] bg-[#F8FBF9] p-5">

              <p className="text-[11px] font-bold text-[#18211D]">
                Assign Collection Route
              </p>

              <p className="mt-1 text-[9px] text-[#667085]">
                Select the route this collector will operate.
              </p>

              <div className="mt-4">

                <label className="mb-2 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]">
                  Collection Route
                </label>

                <select
                  value={selectedRouteId}
                  onChange={(event) =>
                    setSelectedRouteId(
                      event.target.value
                    )
                  }
                  className="h-11 w-full rounded-xl border border-[#DDE5E0] bg-white px-3 text-[11px] font-medium text-[#18211D] outline-none transition focus:border-[#0B6B2D]"
                >

                  <option value="">
                    Select a route
                  </option>

                  {availableRoutes.map(
                    (route) => (
                      <option
                        key={route.id}
                        value={route.id}
                      >
                        {route.route_name}
                      </option>
                    )
                  )}

                </select>

              </div>

              {/* COLLECTION CENTER */}

              {selectedRoute && (
                <div className="mt-4 rounded-xl border border-[#E7ECE9] bg-white p-4">

                  <p className="text-[9px] text-[#667085]">
                    Collection Center
                  </p>

                  <div className="mt-2 flex items-center gap-2">

                    <Building2
                      size={14}
                      className="text-[#0B6B2D]"
                    />

                    <p className="text-[10px] font-semibold text-[#18211D]">
                      {selectedRoute.collection_center ||
                        "Not provided"}
                    </p>

                  </div>

                </div>
              )}

              {/* BUTTONS */}

              <div className="mt-5 flex justify-end gap-2">

                <button
                  type="button"
                  onClick={
                    handleCancel
                  }
                  disabled={
                    isSaving
                  }
                  className="flex h-10 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-4 text-[10px] font-semibold text-[#667085] transition hover:bg-[#F8FAF9]"
                >
                  <X size={14} />

                  Cancel
                </button>

                <button
                  type="button"
                  onClick={
                    handleSaveRoute
                  }
                  disabled={
                    isSaving
                  }
                  className="flex h-10 items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 text-[10px] font-semibold text-white transition hover:bg-[#095A26] disabled:cursor-not-allowed disabled:opacity-60"
                >

                  {isSaving ? (
                    <div className="h-4 w-4 animate-spin rounded-full border-2 border-white/40 border-t-white" />
                  ) : (
                    <Save size={14} />
                  )}

                  {isSaving
                    ? "Saving..."
                    : "Save Assignment"}

                </button>

              </div>

            </div>

          </div>
        )}

      </section>

      {/* =====================================================
          ROUTE FARMERS
      ===================================================== */}

      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="flex flex-wrap items-center justify-between gap-4 border-b border-[#EEF1EF] px-6 py-5">

          <div>

            <div className="flex items-center gap-2">

              <Users
                size={17}
                className="text-[#0B6B2D]"
              />

              <h2 className="text-[14px] font-bold text-[#18211D]">
                Route Farmers
              </h2>

            </div>

            <p className="mt-1 text-[9px] text-[#667085]">
              Active farmers belonging to this collector's assigned route.
            </p>

          </div>

          <div className="rounded-full bg-[#EDF6F0] px-3 py-1.5 text-[10px] font-semibold text-[#0B6B2D]">
            {farmers.length} Farmers
          </div>

        </div>

        {!collector.route_id ? (
          <div className="flex min-h-[200px] items-center justify-center p-6">

            <div className="text-center">

              <MapPin
                size={30}
                className="mx-auto text-[#98A2B3]"
              />

              <p className="mt-3 text-[11px] font-semibold text-[#18211D]">
                No route assigned
              </p>

              <p className="mt-1 text-[9px] text-[#667085]">
                Assign a route to view farmers belonging to this collector.
              </p>

            </div>

          </div>
        ) : (
          <>

            <div className="border-b border-[#EEF1EF] p-4">

              <div className="flex h-10 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] px-3">

                <Search
                  size={15}
                  className="text-[#98A2B3]"
                />

                <input
                  type="text"
                  value={searchText}
                  onChange={(event) =>
                    setSearchText(
                      event.target.value
                    )
                  }
                  placeholder="Search farmers in this route..."
                  className="w-full border-none bg-transparent text-[10px] text-[#18211D] outline-none placeholder:text-[#98A2B3]"
                />

              </div>

            </div>

            {filteredFarmers.length >
            0 ? (
              <div className="overflow-x-auto">

                <table className="w-full border-collapse">

                  <thead>

                    <tr className="bg-[#FAFBFA]">

                      {[
                        "Farmer ID",
                        "Farmer",
                        "Phone",
                        "Area",
                        "Status",
                      ].map(
                        (heading) => (
                          <th
                            key={
                              heading
                            }
                            className="border-b border-[#EEF1EF] px-6 py-3 text-left text-[9px] font-semibold uppercase tracking-[0.04em] text-[#98A2B3]"
                          >
                            {heading}
                          </th>
                        )
                      )}

                    </tr>

                  </thead>

                  <tbody>

                    {filteredFarmers.map(
                      (farmer) => (
                        <tr
                          key={
                            farmer.farmer_id
                          }
                          className="transition hover:bg-[#FBFCFB]"
                        >

                          <td className="border-b border-[#F0F2F1] px-6 py-3.5 text-[10px] font-semibold text-[#0B6B2D]">
                            {
                              farmer.farmer_id
                            }
                          </td>

                          <td className="border-b border-[#F0F2F1] px-6 py-3.5">

                            <div className="flex items-center gap-3">

                              <div className="flex h-8 w-8 items-center justify-center rounded-full bg-[#EDF6F0] text-[10px] font-bold text-[#0B6B2D]">

                                {(
                                  farmer.full_name ||
                                  "F"
                                )
                                  .charAt(
                                    0
                                  )
                                  .toUpperCase()}

                              </div>

                              <p className="text-[10px] font-semibold text-[#18211D]">
                                {
                                  farmer.full_name
                                }
                              </p>

                            </div>

                          </td>

                          <td className="border-b border-[#F0F2F1] px-6 py-3.5 text-[10px] text-[#667085]">
                            {farmer.phone_number ||
                              "—"}
                          </td>

                          <td className="border-b border-[#F0F2F1] px-6 py-3.5">

                            <div className="flex items-center gap-2">

                              <MapPin
                                size={12}
                                className="text-[#0B6B2D]"
                              />

                              <span className="text-[10px] text-[#475467]">
                                {farmer.district ||
                                  "—"}
                              </span>

                            </div>

                          </td>

                          <td className="border-b border-[#F0F2F1] px-6 py-3.5">

                            <StatusBadge
                              status={
                                farmer.status
                              }
                            />

                          </td>

                        </tr>
                      )
                    )}

                  </tbody>

                </table>

              </div>
            ) : (
              <div className="flex min-h-[170px] items-center justify-center">

                <p className="text-[10px] text-[#667085]">
                  No active farmers are assigned to this route yet.
                </p>

              </div>
            )}

          </>
        )}

      </section>

    </div>
  );
};

/* =========================================================
   DETAIL ITEM
========================================================= */

const DetailItem = ({
  icon: Icon,
  label,
  value,
}) => {
  return (
    <div className="flex items-start gap-3">

      <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[#F3F8F4] text-[#0B6B2D]">

        <Icon size={15} />

      </div>

      <div>

        <p className="text-[9px] font-medium uppercase tracking-[0.04em] text-[#98A2B3]">
          {label}
        </p>

        <p className="mt-1 text-[11px] font-semibold text-[#18211D]">
          {value}
        </p>

      </div>

    </div>
  );
};

/* =========================================================
   ASSIGNMENT CARD
========================================================= */

const AssignmentCard = ({
  icon: Icon,
  label,
  value,
  empty,
}) => {
  return (
    <div
      className={`rounded-xl border p-5 ${
        empty
          ? "border-[#F1DFC0] bg-[#FFFCF6]"
          : "border-[#DDE8E0] bg-[#F8FBF9]"
      }`}
    >

      <div className="flex items-start gap-3">

        <div
          className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg ${
            empty
              ? "bg-[#FFF4E5] text-[#D97706]"
              : "bg-[#EAF5ED] text-[#0B6B2D]"
          }`}
        >

          <Icon size={15} />

        </div>

        <div>

          <p className="text-[9px] font-medium text-[#667085]">
            {label}
          </p>

          <p
            className={`mt-1 text-[11px] font-semibold ${
              empty
                ? "text-[#B76E00]"
                : "text-[#18211D]"
            }`}
          >
            {value}
          </p>

        </div>

      </div>

    </div>
  );
};

/* =========================================================
   STATUS BADGE
========================================================= */

const StatusBadge = ({
  status,
}) => {
  const normalized =
    String(
      status || ""
    ).toLowerCase();

  const styles = {
    active:
      "bg-[#EDF8F0] text-[#0B6B2D]",

    inactive:
      "bg-[#F2F4F7] text-[#667085]",

    pending:
      "bg-[#FFF4E5] text-[#B76E00]",

    rejected:
      "bg-[#FDECEC] text-[#C83E3E]",
  };

  return (
    <span
      className={`inline-flex rounded-full px-2.5 py-1 text-[9px] font-semibold ${
        styles[normalized] ||
        "bg-[#F2F4F7] text-[#667085]"
      }`}
    >
      {normalized
        ? normalized
            .charAt(0)
            .toUpperCase() +
          normalized.slice(1)
        : "Unknown"}
    </span>
  );
};

export default CollectorDetails;