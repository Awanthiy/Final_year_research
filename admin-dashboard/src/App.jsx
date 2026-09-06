import { BrowserRouter, Routes, Route } from "react-router-dom";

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
import Reports from "./pages/Reports";
import Settings from "./pages/Settings";
import Notifications from "./pages/Notifications";

// ==========================================================
// AUTH
// ==========================================================

import AdminLogin from "./pages/AdminLogin";

// ==========================================================
// APP
// ==========================================================

function App() {
  return (
    <BrowserRouter>
      <Routes>

        {/* ==================================================
            LOGIN PAGE
            No Sidebar / No Topbar
        ================================================== */}

        <Route
          path="/login"
          element={<AdminLogin />}
        />

        {/* ==================================================
            ADMIN LAYOUT
            Sidebar + Topbar
        ================================================== */}

        <Route element={<AdminLayout />}>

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

          {/* ADD NEW COLLECTOR */}

          <Route
            path="/collectors/add"
            element={<AddCollector />}
          />

          {/* COLLECTOR DETAILS */}

          <Route
            path="/collectors/:collectorId"
            element={<CollectorDetails />}
          />

          {/* ==================================================
              COLLECTIONS
          ================================================== */}

          {/* ALL COLLECTIONS */}

          <Route
            path="/collections"
            element={<Collections />}
          />

          {/* SINGLE COLLECTION DETAILS */}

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

      </Routes>
    </BrowserRouter>
  );
}

export default App;