export default function DashboardLoading() {
  return (
    <div className="min-h-screen bg-[#F8FAFC] p-6 lg:p-10 space-y-8 animate-pulse">
      <div className="h-20 bg-white rounded-3xl border border-slate-200 flex items-center justify-between px-6">
        <div className="h-6 w-48 bg-slate-200 rounded-full" />
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-full bg-slate-200" />
          <div className="w-10 h-10 rounded-full bg-slate-200" />
        </div>
      </div>

      <div className="h-56 bg-[#EFF6FF] rounded-3xl border border-[#BFDBFE]/60 p-8 space-y-4">
        <div className="h-6 w-32 bg-blue-200/70 rounded-full" />
        <div className="h-8 w-80 bg-blue-200/80 rounded-2xl" />
        <div className="h-4 w-96 bg-blue-100 rounded-xl" />
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        {[1, 2, 3].map((i) => (
          <div key={i} className="h-64 bg-white rounded-3xl border border-slate-200 p-6 space-y-3">
            <div className="h-5 w-24 bg-slate-200 rounded-full" />
            <div className="h-4 w-full bg-slate-100 rounded-lg" />
            <div className="h-4 w-3/4 bg-slate-100 rounded-lg" />
          </div>
        ))}
      </div>
    </div>
  );
}
