'use client';

import React, { useState, useRef } from 'react';
import { Check, X, MoveHorizontal } from 'lucide-react';
import { type Theme } from '@/components/ui/apple-liquid-glass-switcher';

interface ComparisonSliderSectionProps {
  theme?: Theme;
}

export default function ComparisonSliderSection({ theme = 'light' }: ComparisonSliderSectionProps) {
  const [sliderPosition, setSliderPosition] = useState(50);
  const containerRef = useRef<HTMLDivElement>(null);
  const [isDragging, setIsDragging] = useState(false);

  const isLight = theme === 'light';

  const handleMove = (clientX: number) => {
    if (!containerRef.current) return;
    const rect = containerRef.current.getBoundingClientRect();
    const x = clientX - rect.left;
    const pct = Math.max(0, Math.min(100, (x / rect.width) * 100));
    setSliderPosition(pct);
  };

  const handleTouchMove = (e: React.TouchEvent) => {
    if (e.touches[0]) handleMove(e.touches[0].clientX);
  };

  const handleMouseMove = (e: React.MouseEvent) => {
    if (isDragging || e.buttons === 1) {
      handleMove(e.clientX);
    }
  };

  return (
    <section
      id="comparison"
      className="relative z-10 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 lg:py-20 scroll-mt-24"
    >
      {/* Header */}
      <div className="max-w-3xl mx-auto text-center space-y-3 mb-12">
        <span className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-full bg-[#EFF6FF] border border-[#BFDBFE] text-[#0B57D0] text-xs font-bold">
          Perbandingan Cara Kerja
        </span>

        <h2
          className={`text-3xl sm:text-4xl font-extrabold tracking-tight font-display ${
            isLight ? 'text-[#0F172A]' : 'text-white'
          }`}
        >
          Rekrutmen Konvensional vs. ProjectMatch AI
        </h2>

        <p
          className={`text-sm sm:text-base leading-relaxed ${
            isLight ? 'text-[#64748B]' : 'text-slate-300'
          }`}
        >
          Geser pembatas di bawah ini untuk membandingkan transparansi, kecepatan, dan presisi pencocokan talenta.
        </p>
      </div>

      {/* Split Comparison Slider */}
      <div
        ref={containerRef}
        onMouseMove={handleMouseMove}
        onMouseDown={() => setIsDragging(true)}
        onMouseUp={() => setIsDragging(false)}
        onMouseLeave={() => setIsDragging(false)}
        onTouchMove={handleTouchMove}
        className={`relative h-[430px] sm:h-[390px] w-full rounded-[2.25rem] overflow-hidden border select-none cursor-ew-resize shadow-[0_20px_50px_-20px_rgba(11,87,208,0.18)] ${
          isLight ? 'border-slate-200' : 'border-white/15'
        }`}
      >
        {/* Left Layer: Cara Lama (Clean Charcoal Dark Surface) */}
        <div className="absolute inset-0 bg-[#111827] text-slate-200 p-6 sm:p-10 flex flex-col justify-between">
          <div className="max-w-md space-y-4">
            <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-rose-500/20 text-rose-300 border border-rose-500/30 text-xs font-bold">
              <X className="w-3.5 h-3.5" />
              <span>Cara Lama: Seleksi Manual</span>
            </span>
            <h3 className="text-xl sm:text-2xl font-extrabold text-white">
              Proses Lambat &amp; Rentan Tanpa Kabar
            </h3>
            <ul className="space-y-2.5 text-xs sm:text-sm text-slate-300">
              <li className="flex items-start gap-2.5">
                <X className="w-4 h-4 text-rose-400 shrink-0 mt-0.5" />
                <span>Penyaringan CV PDF memakan waktu 2 hingga 4 minggu</span>
              </li>
              <li className="flex items-start gap-2.5">
                <X className="w-4 h-4 text-rose-400 shrink-0 mt-0.5" />
                <span>Keahlian tertulis di CV sering tidak sesuai kualitas kode</span>
              </li>
              <li className="flex items-start gap-2.5">
                <X className="w-4 h-4 text-rose-400 shrink-0 mt-0.5" />
                <span>Tingkat lamaran tanpa umpan balik mencapai lebih dari 65%</span>
              </li>
              <li className="flex items-start gap-2.5">
                <X className="w-4 h-4 text-rose-400 shrink-0 mt-0.5" />
                <span>Sulit menyusun tim lintas peran yang saling melengkapi</span>
              </li>
            </ul>
          </div>

          <div className="text-xs text-slate-400 font-medium">
            Rata-rata Waktu Tunggu: <strong className="text-white">14–30 Hari</strong> • Transparansi: Rendah
          </div>
        </div>

        {/* Right Layer: ProjectMatch AI (Solid Crisp Royal Blue) */}
        <div
          className="absolute inset-0 bg-[#0B57D0] text-white p-6 sm:p-10 flex flex-col justify-between pointer-events-none"
          style={{
            clipPath: `polygon(${sliderPosition}% 0, 100% 0, 100% 100%, ${sliderPosition}% 100%)`,
          }}
        >
          <div className="absolute -top-24 -right-24 w-80 h-80 bg-sky-400/25 rounded-full blur-3xl pointer-events-none" />

          <div className="max-w-md ml-auto text-right space-y-4 relative z-10">
            <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-white text-[#0B57D0] text-xs font-extrabold shadow-xs">
              <Check className="w-3.5 h-3.5" />
              <span>Solusi: ProjectMatch AI</span>
            </span>
            <h3 className="text-xl sm:text-2xl font-extrabold text-white">
              Pencocokan Presisi Kurang dari 24 Jam
            </h3>
            <ul className="space-y-2.5 text-xs sm:text-sm text-blue-50">
              <li className="flex items-start justify-end gap-2.5">
                <span>Ekstraksi kompetensi riil langsung dari repositori GitHub</span>
                <Check className="w-4 h-4 text-sky-300 shrink-0 mt-0.5" />
              </li>
              <li className="flex items-start justify-end gap-2.5">
                <span>Skor kecocokan semantik matematis yang transparan</span>
                <Check className="w-4 h-4 text-sky-300 shrink-0 mt-0.5" />
              </li>
              <li className="flex items-start justify-end gap-2.5">
                <span>Rekomendasi proyek industri relevan masuk dalam &lt; 24 jam</span>
                <Check className="w-4 h-4 text-sky-300 shrink-0 mt-0.5" />
              </li>
              <li className="flex items-start justify-end gap-2.5">
                <span>Formasi tim otomatis (Frontend, Backend, AI, UI/UX)</span>
                <Check className="w-4 h-4 text-sky-300 shrink-0 mt-0.5" />
              </li>
            </ul>
          </div>

          <div className="text-xs text-blue-100 font-medium text-right relative z-10">
            Rata-rata Waktu Tunggu: <strong className="text-white">&lt; 24 Jam</strong> • Akurasi: 98.4%
          </div>
        </div>

        {/* Center Draggable Divider & Handle */}
        <div
          className="absolute top-0 bottom-0 z-30 pointer-events-none"
          style={{ left: `${sliderPosition}%`, transform: 'translateX(-50%)' }}
        >
          <div className="w-[3px] h-full bg-white shadow-[0_0_16px_rgba(255,255,255,0.85)]" />
          <div className="absolute top-1/2 -translate-y-1/2 -translate-x-1/2 w-11 h-11 rounded-full bg-white text-[#0B57D0] border-2 border-[#0B57D0] shadow-xl flex items-center justify-center">
            <MoveHorizontal className="w-5 h-5" />
          </div>
        </div>
      </div>

      {/* Quick Jump Buttons */}
      <div className="flex flex-wrap items-center justify-center gap-3 mt-5 text-xs font-bold">
        <button
          type="button"
          onClick={() => setSliderPosition(18)}
          className={`px-4 py-2 rounded-full transition-all cursor-pointer border ${
            isLight
              ? 'bg-white hover:bg-slate-50 text-slate-700 border-slate-200'
              : 'bg-white/10 hover:bg-white/15 text-slate-200 border-white/15'
          }`}
        >
          Lihat Cara Lama
        </button>
        <button
          type="button"
          onClick={() => setSliderPosition(50)}
          className="px-4 py-2 rounded-full bg-[#EFF6FF] hover:bg-[#DBEAFE] text-[#0B57D0] border border-[#BFDBFE] transition-all cursor-pointer"
        >
          Seimbang (50:50)
        </button>
        <button
          type="button"
          onClick={() => setSliderPosition(82)}
          className="px-4 py-2 rounded-full bg-[#111827] hover:bg-[#1F2937] text-white transition-all cursor-pointer"
        >
          Lihat ProjectMatch AI
        </button>
      </div>
    </section>
  );
}
