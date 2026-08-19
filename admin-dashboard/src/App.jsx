import { BrowserRouter, Routes, Route } from "react-router-dom";

import AdminLayout from "./layouts/AdminLayout";
import Dashboard from "./pages/Dashboard";
import Farmers from "./pages/Farmers";
import Collectors from "./pages/Collectors";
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
        <Route path="/login" element={<AdminLogin />} />

        {/* ADMIN PAGES */}
        <Route element={<AdminLayout />}>
          <Route path="/" element={<Dashboard />} />
          <Route path="/farmers" element={<Farmers />} />
          <Route path="/collectors" element={<Collectors />} />
          <Route path="/collections" element={<Collections />} />
          <Route path="/verifications" element={<Verifications />} />
          <Route path="/reports" element={<Reports />} />
          <Route path="/settings" element={<Settings />} />
        </Route>
      </Routes>
    </BrowserRouter>
  );
}

export default App;