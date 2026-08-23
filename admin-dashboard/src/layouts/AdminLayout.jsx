import { Outlet } from "react-router-dom";
import Sidebar from "../components/Sidebar";
import Topbar from "../components/Topbar";

const AdminLayout = () => {
  return (
    <div className="min-h-screen bg-[#F8FAF9]">
      <Sidebar />

      <div className="ml-[230px] min-h-screen min-w-0 bg-[#F8FAF9]">
        <Topbar />

        {/* 
          Topbar is fixed, therefore content needs
          top spacing equal to Topbar height.
        */}
        <main
          className="
            w-full
            bg-[#F8FAF9]
            px-6
            pb-6
            pt-[112px]
          "
        >
          <Outlet />
        </main>
      </div>
    </div>
  );
};

export default AdminLayout;