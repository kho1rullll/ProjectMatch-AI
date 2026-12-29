'use client';

import React from 'react';
import ProjectFormClient from '@/components/ProjectFormClient';

interface MitraPostProjectViewProps {
  onSuccessPost?: () => void;
}

export default function MitraPostProjectView({ onSuccessPost }: MitraPostProjectViewProps) {
  return (
    <div className="space-y-6">
      <div className="bg-white rounded-3xl p-6 sm:p-8 border border-slate-200 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.1)]">
        <div className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full bg-[#EFF6FF] border border-[#BFDBFE] text-[#0B57D0] text-xs font-bold mb-2">
          <span>Portal Rekrutmen Mitra Industri &amp; Laboratorium Riset</span>
        </div>
        <h2 className="text-xl sm:text-2xl font-extrabold text-[#0F172A] tracking-tight">
          Pasang Lowongan Riset &amp; Proyek Industri Baru
        </h2>
        <p className="text-xs sm:text-sm text-[#64748B] mt-1 max-w-3xl leading-relaxed">
          Publikasikan kebutuhan proyek industri, magang bersertifikat, atau capstone riset Anda. Kualifikasi keahlian akan dicocokkan otomatis dengan mahasiswa kampus.
        </p>
      </div>

      <ProjectFormClient onSuccess={onSuccessPost} />
    </div>
  );
}
