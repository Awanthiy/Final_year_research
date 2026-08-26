import {
  ArrowLeft,
  UserRound,
  CreditCard,
  Phone,
  MapPin,
  CheckCircle2,
  XCircle,
  Route,
  Building2,
} from "lucide-react";

import {
  useEffect,
  useState,
} from "react";

import {
  useNavigate,
  useParams,
} from "react-router-dom";

const FARMER_API =
  "http://localhost:5000/api/admin/farmers";

const ROUTES_API =
  "http://localhost:5000/api/admin/collectors/routes";

const FarmerRegistrationDetails = () => {
  const navigate = useNavigate();

  const { farmerId } = useParams();

  const [farmer, setFarmer] =
    useState(null);

  const [routes, setRoutes] =
    useState([]);

  const [selectedRouteId, setSelectedRouteId] =
    useState("");

  const [isLoading, setIsLoading] =
    useState(true);

  const [isActionLoading, setIsActionLoading] =
    useState(false);

  const [error, setError] =
    useState("");

  const [message, setMessage] =
    useState("");

  // =========================================================
  // LOAD FARMER
  // =========================================================

  const loadFarmer = async () => {
    const response = await fetch(
      `${FARMER_API}/${farmerId}`
    );

    const data = await response.json();

    if (!response.ok || !data.success) {
      throw new Error(
        data.message ||
          "Failed to load farmer details"
      );
    }

    setFarmer(data.farmer);

    setSelectedRouteId(
      data.farmer.route_id
        ? String(data.farmer.route_id)
        : ""
    );
  };

  // =========================================================
  // LOAD ROUTES
  // =========================================================

  const loadRoutes = async () => {
    const response = await fetch(
      ROUTES_API
    );

    const data = await response.json();

    if (!response.ok || !data.success) {
      throw new Error(
        data.message ||
          "Failed to load routes"
      );
    }

    setRoutes(
      data.routes || []
    );
  };

  // =========================================================
  // INITIAL LOAD
  // =========================================================

  useEffect(() => {
    const loadPage = async () => {
      try {
        setIsLoading(true);
        setError("");

        await Promise.all([
          loadFarmer(),
          loadRoutes(),
        ]);
      } catch (err) {
        console.error(
          "Farmer details error:",
          err
        );

        setError(
          err.message ||
            "Could not load farmer details."
        );
      } finally {
        setIsLoading(false);
      }
    };

    if (farmerId) {
      loadPage();
    }
  }, [farmerId]);

  // =========================================================
  // APPROVE
  // =========================================================

  const handleApprove = async () => {
    if (!selectedRouteId) {
      setError(
        "Please select a collection route before approving this farmer."
      );

      return;
    }

    const confirmed = window.confirm(
      `Approve ${farmer.full_name} and assign the selected route?`
    );

    if (!confirmed) {
      return;
    }

    try {
      setIsActionLoading(true);
      setError("");
      setMessage("");

      const response = await fetch(
        `${FARMER_API}/${farmerId}/approve`,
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

      if (!response.ok || !data.success) {
        throw new Error(
          data.message ||
            "Failed to approve farmer"
        );
      }

      await loadFarmer();

      setMessage(
        data.message ||
          "Farmer approved successfully."
      );
    } catch (err) {
      console.error(
        "Approve farmer error:",
        err
      );

      setError(
        err.message ||
          "Could not approve farmer."
      );
    } finally {
      setIsActionLoading(false);
    }
  };

  // =========================================================
  // REJECT
  // =========================================================

  const handleReject = async () => {
    const confirmed = window.confirm(
      `Are you sure you want to reject ${farmer.full_name}?`
    );

    if (!confirmed) {
      return;
    }

    try {
      setIsActionLoading(true);
      setError("");
      setMessage("");

      const response = await fetch(
        `${FARMER_API}/${farmerId}/reject`,
        {
          method: "PATCH",

          headers: {
            "Content-Type":
              "application/json",
          },
        }
      );

      const data =
        await response.json();

      if (!response.ok || !data.success) {
        throw new Error(
          data.message ||
            "Failed to reject farmer"
        );
      }

      await loadFarmer();

      setMessage(
        data.message ||
          "Farmer registration rejected."
      );
    } catch (err) {
      console.error(
        "Reject farmer error:",
        err
      );

      setError(
        err.message ||
          "Could not reject farmer."
      );
    } finally {
      setIsActionLoading(false);
    }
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
            Loading farmer details...
          </p>

        </div>

      </div>
    );
  }

  // =========================================================
  // NOT FOUND
  // =========================================================

  if (!farmer) {
    return (
      <div className="w-full">

        <button
          type="button"
          onClick={() =>
            navigate("/farmers")
          }
          className="flex h-10 items-center gap-2 rounded-xl border border-[#E7ECE9] bg-white px-4 text-[10px] font-semibold text-[#667085]"
        >
          <ArrowLeft size={15} />

          Back to Farmers
        </button>

        <div className="mt-5 rounded-xl border border-[#F7C5C1] bg-[#FFF4F3] p-5">

          <p className="text-[10px] font-semibold text-[#B42318]">
            {error ||
              "Farmer not found."}
          </p>

        </div>

      </div>
    );
  }

  const normalizedStatus =
    String(
      farmer.status || ""
    ).toLowerCase();

  const isPending =
    normalizedStatus === "pending";

  const selectedRoute =
    routes.find(
      (route) =>
        String(route.id) ===
        String(selectedRouteId)
    );

  return (
    <div className="w-full">

      {/* =====================================================
          TOP
      ===================================================== */}

      <div className="mb-5 flex flex-wrap items-center justify-between gap-4">

        <div className="flex items-center gap-3">

          <button
            type="button"
            onClick={() =>
              navigate("/farmers")
            }
            className="flex h-10 w-10 items-center justify-center rounded-xl border border-[#E7ECE9] bg-white text-[#667085] transition hover:bg-[#F8FAF9] hover:text-[#0B6B2D]"
          >
            <ArrowLeft size={17} />
          </button>

          <div>

            <div className="flex items-center gap-2">

              <h1 className="text-[17px] font-bold text-[#18211D]">
                Farmer Registration Details
              </h1>

              <StatusBadge
                status={farmer.status}
              />

            </div>

            <p className="mt-1 text-[10px] text-[#667085]">
              {farmer.farmer_id}
            </p>

          </div>

        </div>

        {/* ACTIONS */}

        {isPending && (
          <div className="flex items-center gap-2">

            <button
              type="button"
              onClick={handleReject}
              disabled={isActionLoading}
              className="flex h-10 items-center gap-2 rounded-xl border border-[#F2B8B5] bg-white px-4 text-[10px] font-semibold text-[#D92D20] transition hover:bg-[#FFF4F3] disabled:opacity-50"
            >
              <XCircle size={15} />

              Reject
            </button>

            <button
              type="button"
              onClick={handleApprove}
              disabled={
                isActionLoading ||
                !selectedRouteId
              }
              className="flex h-10 items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 text-[10px] font-semibold text-white transition hover:bg-[#095A26] disabled:cursor-not-allowed disabled:opacity-50"
            >

              {isActionLoading ? (
                <div className="h-4 w-4 animate-spin rounded-full border-2 border-white/40 border-t-white" />
              ) : (
                <CheckCircle2
                  size={15}
                />
              )}

              Approve Farmer
            </button>

          </div>
        )}

      </div>

      {/* =====================================================
          SUCCESS
      ===================================================== */}

      {message && (
        <div className="mb-5 flex items-center gap-2 rounded-xl border border-[#B7DFC2] bg-[#F0F9F2] px-4 py-3">

          <CheckCircle2
            size={15}
            className="text-[#0B6B2D]"
          />

          <p className="text-[10px] font-semibold text-[#0B6B2D]">
            {message}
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
          FARMER INFO
      ===================================================== */}

      <section className="overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="border-b border-[#EEF1EF] px-6 py-5">

          <div className="flex items-center gap-3">

            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
              <UserRound size={20} />
            </div>

            <div>

              <h2 className="text-[14px] font-bold text-[#18211D]">
                Farmer Information
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Information submitted during farmer registration.
              </p>

            </div>

          </div>

        </div>

        <div className="grid grid-cols-1 gap-x-10 gap-y-6 p-6 md:grid-cols-2">

          <DetailItem
            icon={UserRound}
            label="Full Name"
            value={
              farmer.full_name ||
              "Not provided"
            }
          />

          <DetailItem
            icon={CreditCard}
            label="NIC Number"
            value={
              farmer.nic_number ||
              "Not provided"
            }
          />

          <DetailItem
            icon={Phone}
            label="Phone Number"
            value={
              farmer.phone_number ||
              "Not provided"
            }
          />

          <DetailItem
            icon={MapPin}
            label="District"
            value={
              farmer.district ||
              "Not provided"
            }
          />

        </div>

      </section>

      {/* =====================================================
          ROUTE ASSIGNMENT
      ===================================================== */}

      <section className="mt-5 overflow-hidden rounded-2xl border border-[#E7ECE9] bg-white shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <div className="border-b border-[#EEF1EF] px-6 py-5">

          <div className="flex items-center gap-3">

            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
              <Route size={20} />
            </div>

            <div>

              <h2 className="text-[14px] font-bold text-[#18211D]">
                Collection Route Assignment
              </h2>

              <p className="mt-1 text-[9px] text-[#667085]">
                Assign the farmer to the appropriate tea collection route.
              </p>

            </div>

          </div>

        </div>

        {isPending ? (
          <div className="p-6">

            <label className="mb-2 block text-[9px] font-semibold uppercase tracking-[0.04em] text-[#667085]">
              Collection Route
              <span className="ml-1 text-[#D92D20]">
                *
              </span>
            </label>

            <select
              value={selectedRouteId}
              onChange={(event) => {
                setSelectedRouteId(
                  event.target.value
                );

                setError("");
              }}
              className="h-11 w-full rounded-xl border border-[#DDE5E0] bg-white px-3 text-[11px] font-medium text-[#18211D] outline-none transition focus:border-[#0B6B2D]"
            >
              <option value="">
                Select farmer route
              </option>

              {routes.map(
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

            {selectedRoute && (
              <div className="mt-4 grid grid-cols-1 gap-3 md:grid-cols-2">

                <AssignmentCard
                  icon={Route}
                  label="Selected Route"
                  value={
                    selectedRoute.route_name
                  }
                />

                <AssignmentCard
                  icon={Building2}
                  label="Collection Center"
                  value={
                    selectedRoute.collection_center ||
                    "Not provided"
                  }
                />

              </div>
            )}

            <p className="mt-3 text-[9px] leading-4 text-[#667085]">
              The farmer will automatically belong to the collector assigned to this route.
            </p>

          </div>
        ) : (
          <div className="grid grid-cols-1 gap-4 p-6 md:grid-cols-2">

            <AssignmentCard
              icon={Route}
              label="Assigned Route"
              value={
                farmer.route_name ||
                "Not Assigned"
              }
            />

            <AssignmentCard
              icon={Building2}
              label="Collection Center"
              value={
                farmer.collection_center ||
                "Not Assigned"
              }
            />

          </div>
        )}

      </section>

      {/* =====================================================
          STATUS
      ===================================================== */}

      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white p-6 shadow-[0_1px_3px_rgba(16,24,40,0.03)]">

        <p className="text-[10px] font-medium text-[#667085]">
          Registration Status
        </p>

        <div className="mt-3">

          <StatusBadge
            status={farmer.status}
          />

          {normalizedStatus ===
            "pending" && (
            <p className="mt-2 text-[10px] text-[#667085]">
              Select the farmer's route and approve this registration.
            </p>
          )}

          {normalizedStatus ===
            "active" && (
            <p className="mt-2 text-[10px] text-[#667085]">
              This farmer is approved and assigned to a collection route.
            </p>
          )}

          {normalizedStatus ===
            "rejected" && (
            <p className="mt-2 text-[10px] text-[#667085]">
              This farmer registration has been rejected.
            </p>
          )}

        </div>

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
}) => {
  return (
    <div className="rounded-xl border border-[#DDE8E0] bg-[#F8FBF9] p-4">

      <div className="flex items-start gap-3">

        <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[#EAF5ED] text-[#0B6B2D]">
          <Icon size={15} />
        </div>

        <div>

          <p className="text-[9px] text-[#667085]">
            {label}
          </p>

          <p className="mt-1 text-[10px] font-semibold text-[#18211D]">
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
    pending:
      "bg-[#FFF4E5] text-[#B76E00]",

    active:
      "bg-[#EDF8F0] text-[#0B6B2D]",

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

export default FarmerRegistrationDetails;