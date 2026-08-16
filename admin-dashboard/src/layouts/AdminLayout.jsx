import { Outlet } from "react-router-dom";
import Sidebar from "../components/Sidebar";
import Topbar from "../components/Topbar";

const AdminLayout = () => {
  return (
    <div className="min-h-screen bg-[#F8FAF9]">
      <Sidebar />

      <div className="ml-[230px] min-h-screen min-w-0">
        <Topbar />

        <main className="w-full p-6">
          <Outlet />
        </main>
      </div>
    </div>
  );
};

export default AdminLayout;