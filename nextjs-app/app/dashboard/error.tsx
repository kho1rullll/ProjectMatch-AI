'use client';

import { AlertTriangle, RefreshCw } from 'lucide-react';

export default function DashboardError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  return (
    <div className="min-h-[50vh] flex items-center justify-center p-6">
      <div className="max-w-md w-full p-8 rounded-3xl bg-white border border-rose-200 shadow-[0_18px_48px_-16px_rgba(11,87,208,0.12)] space-y-4 text-center">
        <div className="w-12 h-12 rounded-2xl bg-rose-50 border border-rose-200 text-rose-600 flex items-center justify-center mx-auto">
          <AlertTriangle className="w-6 h-6" />
        </div>
        <div>
          <h3 className="text-base font-extrabold text-[#0F172A]">Gagal Memuat Data Dasbor</h3>
          <p className="text-xs text-[#64748B] mt-1 leading-relaxed">
            {error.message || 'Terjadi gangguan konektivitas atau sesi telah berakhir.'}
          </p>
        </div>
        <button
          type="button"
          onClick={() => reset()}
          className="px-6 py-2.5 rounded-full text-xs font-bold text-white bg-[#111827] hover:bg-[#1F2937] transition-all cursor-pointer inline-flex items-center gap-2"
        >
          <RefreshCw className="w-3.5 h-3.5" />
          <span>Coba Muat Ulang</span>
        </button>
      </div>
    </div>
  );
}
