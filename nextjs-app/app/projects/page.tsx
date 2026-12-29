import React from 'react';
import type { Metadata } from 'next';
import ProjectsCatalogClient from '@/components/ProjectsCatalogClient';

export const metadata: Metadata = {
  title: 'Eksplorasi Lowongan Riset & Proyek Industri | ProjectMatch AI',
  description:
    'Gunakan filter multi-kategori dan skor kemiripan AI untuk meninjau kualifikasi teknismu terhadap kebutuhan mitra.',
};

export default function ProjectsPage() {
  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 space-y-8 relative">
      {/* Header Info */}
      <div className="flex flex-col md:flex-row md:items-end justify-between gap-4 relative z-10">
        <div className="space-y-3">
          <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-[#EFF6FF] border border-[#BFDBFE] text-[#0B57D0] text-xs font-bold">
            <span className="w-2 h-2 rounded-full bg-[#0B57D0]" />
            <span>Katalog Proyek &amp; Riset</span>
          </div>
          <h1 className="text-3xl sm:text-4xl font-extrabold text-[#0F172A] font-display tracking-tight">
            Eksplorasi Lowongan Riset &amp; Proyek Industri
          </h1>
          <p className="text-sm sm:text-base text-[#64748B] max-w-2xl leading-relaxed">
            Gunakan filter multi-kategori dan batas skor kemiripan AI untuk menemukan proyek paling sesuai dengan keahlianmu.
          </p>
        </div>
      </div>

      {/* Interactive Client Leaf Component */}
      <ProjectsCatalogClient />
    </div>
  );
}
