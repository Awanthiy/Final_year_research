import { BrowserRouter, Routes, Route } from "react-router-dom";

import AdminLayout from "./layouts/AdminLayout";
import Dashboard from "./pages/Dashboard";
import Farmers from "./pages/Farmers";
import FarmerRegistrationDetails from "./pages/farmer_registration_details";

import Collectors from "./pages/Collectors";
import CollectorDetails from "./pages/collector_details";
import AddCollector from "./pages/add_collector";

import Collections from "./pages/Collections";
import Verifications from "./pages/Verifications";
import Reports from "./pages/Reports";
import Settings from "./pages/Settings";
import AdminLogin from "./pages/AdminLogin";

function App() {
  return (
    <BrowserRouter>
      <Routes>

        {/* LOGIN PAGE - NO SIDEBAR / TOPBAR */}
        <Route
          path="/login"
          element={<AdminLogin />}
        />

        {/* ADMIN PAGES */}
        <Route element={<AdminLayout />}>

          <Route
            path="/"
            element={<Dashboard />}
          />

          {/* ================================
              FARMERS
          ================================= */}

          <Route
            path="/farmers"
            element={<Farmers />}
          />

          <Route
            path="/farmers/:farmerId"
            element={<FarmerRegistrationDetails />}
          />

          {/* ================================
              COLLECTORS
          ================================= */}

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

          {/* ================================
              OTHER ADMIN PAGES
          ================================= */}

          <Route
            path="/collections"
            element={<Collections />}
          />

          <Route
            path="/verifications"
            element={<Verifications />}
          />

          <Route
            path="/reports"
            element={<Reports />}
          />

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