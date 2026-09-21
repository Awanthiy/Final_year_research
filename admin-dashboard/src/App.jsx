import {
  BrowserRouter,
  Routes,
  Route,
  Navigate,
} from "react-router-dom";

// ==========================================================
// LAYOUT
// ==========================================================

import AdminLayout from "./layouts/AdminLayout";

// ==========================================================
// ADMIN PAGES
// ==========================================================

import Dashboard from "./pages/Dashboard";

import Farmers from "./pages/Farmers";
import FarmerRegistrationDetails from "./pages/farmer_registration_details";

import Collectors from "./pages/Collectors";
import CollectorDetails from "./pages/collector_details";
import AddCollector from "./pages/add_collector";

import Collections from "./pages/Collections";
import CollectionDetails from "./pages/CollectionDetails";

import Verifications from "./pages/Verifications";
import VerificationDetails from "./pages/VerificationDetails";

import Reports from "./pages/Reports";
import Settings from "./pages/Settings";
import Notifications from "./pages/Notifications";

// ==========================================================
// AUTH PAGES
// ==========================================================

import AdminLogin from "./pages/AdminLogin";
import ForgotPassword from "./pages/ForgotPassword";
import ResetPassword from "./pages/ResetPassword";

// ==========================================================
// PROTECTED ROUTE
// ==========================================================

function ProtectedRoute({ children }) {
  // --------------------------------------------------------
  // Check localStorage
  // Remember Me = ON
  // --------------------------------------------------------

  const localToken = localStorage.getItem("adminToken");

  // --------------------------------------------------------
  // Check sessionStorage
  // Remember Me = OFF
  // --------------------------------------------------------

  const sessionToken = sessionStorage.getItem("adminToken");

  // --------------------------------------------------------
  // Use either token
  // --------------------------------------------------------

  const token = localToken || sessionToken;

  // --------------------------------------------------------
  // Not logged in
  // --------------------------------------------------------

  if (!token) {
    return (
      <Navigate
        to="/login"
        replace
      />
    );
  }

  // --------------------------------------------------------
  // Logged in
  // --------------------------------------------------------

  return children;
}

// ==========================================================
// APP
// ==========================================================

function App() {
  return (
    <BrowserRouter>
      <Routes>

        {/* ==================================================
            ADMIN LOGIN
            ================================================== */}

        <Route
          path="/login"
          element={<AdminLogin />}
        />

        {/* ==================================================
            FORGOT PASSWORD
            ================================================== */}

        <Route
          path="/admin/forgot-password"
          element={<ForgotPassword />}
        />

        {/* ==================================================
            RESET PASSWORD
            ================================================== */}

        <Route
          path="/admin/reset-password"
          element={<ResetPassword />}
        />

        {/* ==================================================
            PROTECTED ADMIN AREA
            Sidebar + Topbar
            ================================================== */}

        <Route
          element={
            <ProtectedRoute>
              <AdminLayout />
            </ProtectedRoute>
          }
        >

          {/* ==================================================
              DASHBOARD
              ================================================== */}

          <Route
            path="/"
            element={<Dashboard />}
          />

          {/* ==================================================
              FARMERS
              ================================================== */}

          <Route
            path="/farmers"
            element={<Farmers />}
          />

          <Route
            path="/farmers/:farmerId"
            element={<FarmerRegistrationDetails />}
          />

          {/* ==================================================
              COLLECTORS
              ================================================== */}

          <Route
            path="/collectors"
            element={<Collectors />}
          />

          <Route
            path="/collectors/add"
            element={<AddCollector />}
          />

          <Route
            path="/collectors/:collectorId"
            element={<CollectorDetails />}
          />

          {/* ==================================================
              COLLECTIONS
              ================================================== */}

          <Route
            path="/collections"
            element={<Collections />}
          />

          <Route
            path="/collections/:id"
            element={<CollectionDetails />}
          />

          {/* ==================================================
              VERIFICATIONS
              ================================================== */}

          <Route
            path="/verifications"
            element={<Verifications />}
          />

          <Route
            path="/verifications/:id"
            element={<VerificationDetails />}
          />

          {/* ==================================================
              NOTIFICATIONS
              ================================================== */}

          <Route
            path="/notifications"
            element={<Notifications />}
          />

          {/* ==================================================
              REPORTS
              ================================================== */}

          <Route
            path="/reports"
            element={<Reports />}
          />

          {/* ==================================================
              SETTINGS
              ================================================== */}

          <Route
            path="/settings"
            element={<Settings />}
          />

        </Route>

        {/* ==================================================
            UNKNOWN ROUTE
            ================================================== */}

        <Route
          path="*"
          element={
            <Navigate
              to="/login"
              replace
            />
          }
        />

      </Routes>
    </BrowserRouter>
  );
}

export default App; 