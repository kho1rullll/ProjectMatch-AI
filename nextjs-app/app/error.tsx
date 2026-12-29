'use client';

import React, { useEffect } from 'react';
import { AlertTriangle, RefreshCw } from 'lucide-react';
import { Button } from '@/components/ui/button';

export default function GlobalError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  useEffect(() => {
    console.error('ProjectMatch AI Global Error:', error);
  }, [error]);

  return (
    <div className="min-h-[70vh] flex items-center justify-center px-4 py-16 relative">
      <div className="max-w-md w-full bg-white rounded-3xl p-8 border border-slate-200 shadow-[0_18px_48px_-16px_rgba(11,87,208,0.14)] text-center space-y-5 relative z-10">
        <div className="w-14 h-14 rounded-2xl bg-rose-50 text-rose-600 border border-rose-200 flex items-center justify-center mx-auto">
          <AlertTriangle className="w-7 h-7" />
        </div>
        <h2 className="text-xl font-extrabold text-[#0F172A] tracking-tight">
          Terjadi Gangguan pada Sistem
        </h2>
        <p className="text-xs sm:text-sm text-[#64748B] leading-relaxed">
          {error.message || 'Aplikasi mengalami kesalahan tak terduga. Silakan coba muat ulang halaman.'}
        </p>
        <Button type="button" variant="primary" size="md" onClick={() => reset()}>
          <RefreshCw className="w-4 h-4" />
          <span>Coba Muat Ulang</span>
        </Button>
      </div>
    </div>
  );
}
