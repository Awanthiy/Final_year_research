import { useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import {
  ArrowLeft,
  CheckCircle2,
  XCircle,
  User,
  Truck,
  CalendarDays,
  Clock3,
  Scale,
  Package,
  MinusCircle,
  Banknote,
  FileText,
  ShieldCheck,
  AlertTriangle,
} from "lucide-react";

const VerificationDetails = () => {
  const navigate = useNavigate();
  const { id } = useParams();

  const [status, setStatus] = useState("Pending");
  const [showRejectModal, setShowRejectModal] = useState(false);
  const [rejectReason, setRejectReason] = useState("");

  // Temporary dummy data.
  // Later this comes from Node.js API using the route ID.
  const record = {
    id: id || "COL-2026-0523-045",

    farmer: {
      id: "FRM00125",
      name: "Kamal Perera",
      phone: "+94 77 123 4567",
      area: "Bogawantalawa",
    },

    collector: {
      id: "COL00125",
      name: "Nimal Silva",
      route: "Bogawantalawa - Route 02",
    },

    grossWeight: 26.0,
    bagCount: 1,
    bagDeduction: 1.0,
    otherDeduction: 0.5,
    netWeight: 24.5,

    rate: 116.0,
    estimatedValue: 2842.0,

    date: "23 May 2026",
    time: "08:45 AM",

    remarks: "Good quality tea leaves. No visible quality issues.",

    submittedAt: "23 May 2026, 08:47 AM",
  };

  const handleVerify = () => {
    setStatus("Verified");

    // TODO:
    // PUT /api/verifications/:id
    // status: Verified
  };

  const handleReject = () => {
    if (!rejectReason) return;

    setStatus("Rejected");
    setShowRejectModal(false);

    // TODO:
    // PUT /api/verifications/:id
    // status: Rejected
    // reason: rejectReason
  };

  const statusStyle = {
    Pending: "bg-[#FFF7E8] text-[#B76E00]",
    Verified: "bg-[#EDF8F0] text-[#0B6B2D]",
    Rejected: "bg-[#FFF1F0] text-[#D92D20]",
  };

  return (
    <div className="w-full">
      {/* =====================================================
          TOP HEADER
      ===================================================== */}

      <div className="mb-5 flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <button
            type="button"
            onClick={() => navigate(-1)}
            className="flex h-9 w-9 items-center justify-center rounded-xl border border-[#E7ECE9] bg-white text-[#667085] transition hover:bg-[#F8FAF9] hover:text-[#0B6B2D]"
          >
            <ArrowLeft size={17} />
          </button>

          <div>
            <div className="flex items-center gap-2">
              <h1 className="text-[21px] font-bold tracking-[-0.03em] text-[#18211D]">
                Verification Details
              </h1>

              <span
                className={`rounded-full px-2.5 py-1 text-[10px] font-semibold ${statusStyle[status]}`}
              >
                {status}
              </span>
            </div>

            <p className="mt-1 text-[10px] text-[#667085]">
              {record.id}
            </p>
          </div>
        </div>

        {status === "Pending" && (
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => setShowRejectModal(true)}
              className="flex items-center gap-2 rounded-xl border border-[#F4C7C3] bg-white px-4 py-2.5 text-[11px] font-semibold text-[#D92D20] transition hover:bg-[#FFF1F0]"
            >
              <XCircle size={15} />
              Reject
            </button>

            <button
              type="button"
              onClick={handleVerify}
              className="flex items-center gap-2 rounded-xl bg-[#0B6B2D] px-4 py-2.5 text-[11px] font-semibold text-white transition hover:bg-[#095A26]"
            >
              <CheckCircle2 size={15} />
              Verify Collection
            </button>
          </div>
        )}
      </div>

      {/* =====================================================
          INFORMATION CARDS
      ===================================================== */}

      <section className="grid grid-cols-1 gap-4 xl:grid-cols-2">
        {/* FARMER */}

        <div className="rounded-2xl border border-[#E7ECE9] bg-white p-5">
          <div className="mb-4 flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
              <User size={18} />
            </div>

            <div>
              <h2 className="text-[13px] font-bold text-[#18211D]">
                Farmer Information
              </h2>

              <p className="mt-0.5 text-[9px] text-[#667085]">
                Registered farmer details
              </p>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <InfoItem label="Farmer Name" value={record.farmer.name} />
            <InfoItem label="Farmer ID" value={record.farmer.id} />
            <InfoItem label="Phone" value={record.farmer.phone} />
            <InfoItem label="Area" value={record.farmer.area} />
          </div>
        </div>

        {/* COLLECTOR */}

        <div className="rounded-2xl border border-[#E7ECE9] bg-white p-5">
          <div className="mb-4 flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#EDF6F0] text-[#0B6B2D]">
              <Truck size={18} />
            </div>

            <div>
              <h2 className="text-[13px] font-bold text-[#18211D]">
                Collector Information
              </h2>

              <p className="mt-0.5 text-[9px] text-[#667085]">
                Submitted by collector
              </p>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <InfoItem label="Collector Name" value={record.collector.name} />
            <InfoItem label="Collector ID" value={record.collector.id} />
            <InfoItem
              label="Assigned Route"
              value={record.collector.route}
              full
            />
          </div>
        </div>
      </section>

      {/* =====================================================
          COLLECTION DETAILS
      ===================================================== */}

      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white">
        <div className="border-b border-[#EEF1EF] px-5 py-4">
          <h2 className="text-[14px] font-bold text-[#18211D]">
            Collection Information
          </h2>

          <p className="mt-1 text-[9px] text-[#667085]">
            Review the submitted weight and deduction information.
          </p>
        </div>

        <div className="grid grid-cols-1 gap-4 p-5 md:grid-cols-2 xl:grid-cols-4">
          <MetricCard
            icon={Scale}
            title="Gross Weight"
            value={`${record.grossWeight.toFixed(1)} kg`}
          />

          <MetricCard
            icon={Package}
            title="Bag Count"
            value={record.bagCount}
          />

          <MetricCard
            icon={MinusCircle}
            title="Bag Deduction"
            value={`- ${record.bagDeduction.toFixed(1)} kg`}
            danger
          />

          <MetricCard
            icon={MinusCircle}
            title="Other Deduction"
            value={`- ${record.otherDeduction.toFixed(1)} kg`}
            danger
          />
        </div>

        {/* Net Weight */}

        <div className="mx-5 mb-5 rounded-xl border border-[#D7E9DC] bg-[#F4FAF6] p-5">
          <div className="flex flex-wrap items-center justify-between gap-4">
            <div>
              <p className="text-[10px] font-medium text-[#667085]">
                Final Net Weight
              </p>

              <p className="mt-1 text-[26px] font-bold text-[#0B6B2D]">
                {record.netWeight.toFixed(1)} kg
              </p>
            </div>

            <div className="text-right">
              <p className="text-[9px] text-[#667085]">
                Calculation
              </p>

              <p className="mt-1 text-[10px] font-medium text-[#475467]">
                {record.grossWeight.toFixed(1)} -{" "}
                {record.bagDeduction.toFixed(1)} -{" "}
                {record.otherDeduction.toFixed(1)}
              </p>
            </div>
          </div>
        </div>
      </section>

      {/* =====================================================
          VALUE + SUBMISSION
      ===================================================== */}

      <section className="mt-5 grid grid-cols-1 gap-5 xl:grid-cols-[1fr_1fr]">
        <div className="rounded-2xl border border-[#E7ECE9] bg-white p-5">
          <div className="mb-4 flex items-center gap-2">
            <Banknote size={17} className="text-[#0B6B2D]" />

            <h2 className="text-[13px] font-bold text-[#18211D]">
              Collection Value
            </h2>
          </div>

          <div className="space-y-4">
            <DetailRow
              label="Rate per kg"
              value={`LKR ${record.rate.toFixed(2)}`}
            />

            <div className="h-px bg-[#EEF1EF]" />

            <DetailRow
              label="Estimated Value"
              value={`LKR ${record.estimatedValue.toLocaleString(undefined, {
                minimumFractionDigits: 2,
              })}`}
              highlight
            />
          </div>
        </div>

        <div className="rounded-2xl border border-[#E7ECE9] bg-white p-5">
          <div className="mb-4 flex items-center gap-2">
            <CalendarDays size={17} className="text-[#0B6B2D]" />

            <h2 className="text-[13px] font-bold text-[#18211D]">
              Submission Details
            </h2>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <InfoItem label="Collection Date" value={record.date} />
            <InfoItem label="Collection Time" value={record.time} />

            <div className="col-span-2">
              <p className="text-[9px] font-medium uppercase tracking-wide text-[#98A2B3]">
                Submitted At
              </p>

              <div className="mt-2 flex items-center gap-2 text-[11px] font-medium text-[#475467]">
                <Clock3 size={14} className="text-[#0B6B2D]" />
                {record.submittedAt}
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* =====================================================
          REMARKS
      ===================================================== */}

      <section className="mt-5 rounded-2xl border border-[#E7ECE9] bg-white p-5">
        <div className="flex items-center gap-2">
          <FileText size={16} className="text-[#0B6B2D]" />

          <h2 className="text-[13px] font-bold text-[#18211D]">
            Collector Remarks
          </h2>
        </div>

        <p className="mt-3 rounded-xl bg-[#F8FAF9] p-4 text-[11px] leading-5 text-[#667085]">
          {record.remarks}
        </p>
      </section>

      {/* =====================================================
          VERIFICATION NOTE
      ===================================================== */}

      <section className="mt-5 rounded-2xl border border-[#D8E8DD] bg-[#F7FBF8] p-4">
        <div className="flex items-start gap-3">
          <ShieldCheck
            size={18}
            className="mt-0.5 shrink-0 text-[#0B6B2D]"
          />

          <div>
            <p className="text-[11px] font-semibold text-[#18211D]">
              Verification Control
            </p>

            <p className="mt-1 max-w-4xl text-[10px] leading-5 text-[#667085]">
              Once a collection is verified, it becomes a controlled record.
              Any later correction should be handled through an authorised
              correction process rather than directly editing the verified
              collection.
            </p>
          </div>
        </div>
      </section>

      {/* =====================================================
          REJECT MODAL
      ===================================================== */}

      {showRejectModal && (
        <div className="fixed inset-0 z-[100] flex items-center justify-center bg-black/35 p-4 backdrop-blur-[2px]">
          <div className="w-full max-w-[430px] rounded-2xl bg-white p-6 shadow-2xl">
            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#FFF1F0] text-[#D92D20]">
              <AlertTriangle size={20} />
            </div>

            <h2 className="mt-4 text-[16px] font-bold text-[#18211D]">
              Reject Collection
            </h2>

            <p className="mt-1 text-[10px] leading-5 text-[#667085]">
              Select the reason why this collection cannot be verified.
            </p>

            <select
              value={rejectReason}
              onChange={(e) => setRejectReason(e.target.value)}
              className="mt-5 h-11 w-full rounded-xl border border-[#E7ECE9] bg-white px-3 text-[11px] text-[#475467] outline-none focus:border-[#0B6B2D]"
            >
              <option value="">Select reason</option>
              <option value="Incorrect weight">Incorrect weight</option>
              <option value="Incorrect deduction">Incorrect deduction</option>
              <option value="Invalid farmer">Invalid farmer</option>
              <option value="Duplicate collection">
                Duplicate collection
              </option>
              <option value="Incomplete information">
                Incomplete information
              </option>
              <option value="Other">Other</option>
            </select>

            <div className="mt-6 flex justify-end gap-2">
              <button
                type="button"
                onClick={() => {
                  setShowRejectModal(false);
                  setRejectReason("");
                }}
                className="rounded-xl border border-[#E7ECE9] bg-white px-4 py-2.5 text-[11px] font-semibold text-[#475467] hover:bg-[#F8FAF9]"
              >
                Cancel
              </button>

              <button
                type="button"
                disabled={!rejectReason}
                onClick={handleReject}
                className="rounded-xl bg-[#D92D20] px-4 py-2.5 text-[11px] font-semibold text-white transition hover:bg-[#B42318] disabled:cursor-not-allowed disabled:opacity-40"
              >
                Reject Collection
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

const InfoItem = ({ label, value, full = false }) => (
  <div className={full ? "col-span-2" : ""}>
    <p className="text-[9px] font-medium uppercase tracking-wide text-[#98A2B3]">
      {label}
    </p>

    <p className="mt-1.5 text-[11px] font-semibold text-[#18211D]">
      {value}
    </p>
  </div>
);

const MetricCard = ({
  icon: Icon,
  title,
  value,
  danger = false,
}) => (
  <div className="rounded-xl border border-[#E7ECE9] bg-[#FAFBFA] p-4">
    <div
      className={`flex h-9 w-9 items-center justify-center rounded-lg ${
        danger
          ? "bg-[#FFF1F0] text-[#D92D20]"
          : "bg-[#EDF6F0] text-[#0B6B2D]"
      }`}
    >
      <Icon size={16} />
    </div>

    <p className="mt-3 text-[9px] font-medium text-[#667085]">
      {title}
    </p>

    <p
      className={`mt-1 text-[15px] font-bold ${
        danger ? "text-[#D92D20]" : "text-[#18211D]"
      }`}
    >
      {value}
    </p>
  </div>
);

const DetailRow = ({ label, value, highlight = false }) => (
  <div className="flex items-center justify-between gap-4">
    <span className="text-[10px] text-[#667085]">{label}</span>

    <span
      className={`font-bold ${
        highlight
          ? "text-[17px] text-[#0B6B2D]"
          : "text-[12px] text-[#18211D]"
      }`}
    >
      {value}
    </span>
  </div>
);

export default VerificationDetails;