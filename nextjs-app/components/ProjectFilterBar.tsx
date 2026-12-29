'use client';

import React from 'react';
import { Search, SlidersHorizontal } from 'lucide-react';

interface ProjectFilterBarProps {
  categories: string[];
  selectedCategory: string;
  onSelectCategory: (cat: string) => void;
  searchQuery: string;
  onSearchChange: (q: string) => void;
  minMatchScore: number;
  onMinMatchScoreChange: (score: number) => void;
}

export default function ProjectFilterBar({
  categories,
  selectedCategory,
  onSelectCategory,
  searchQuery,
  onSearchChange,
  minMatchScore,
  onMinMatchScoreChange,
}: ProjectFilterBarProps) {
  return (
    <div className="bg-white/80 backdrop-blur-xl rounded-3xl p-5 sm:p-6 border border-white/90 ring-1 ring-slate-200/80 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.1)] space-y-5">
      <div className="grid grid-cols-1 md:grid-cols-12 gap-4 items-center">
        {/* Liquid Glass Search Input */}
        <div className="md:col-span-7 relative">
          <Search className="w-4 h-4 absolute left-4 top-1/2 -translate-y-1/2 text-[#0B57D0]" />
          <input
            type="text"
            value={searchQuery}
            onChange={(e) => onSearchChange(e.target.value)}
            placeholder="Cari judul proyek, keahlian, atau nama mitra industri..."
            className="w-full px-5 py-3.5 pl-11 rounded-full bg-[#F8FAFC] border border-slate-200 text-xs sm:text-sm font-medium text-[#0F172A] placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0] focus:bg-white transition-all"
          />
        </div>

        {/* Min Match Score Slider */}
        <div className="md:col-span-5 bg-[#EFF6FF]/75 p-3.5 rounded-2xl border border-[#BFDBFE]/80 space-y-2">
          <div className="flex justify-between text-xs font-bold text-[#0F172A]">
            <span className="flex items-center gap-1.5">
              <SlidersHorizontal className="w-3.5 h-3.5 text-[#0B57D0]" />
              <span>Min. Skor Match AI</span>
            </span>
            <span className="text-[#0B57D0] font-extrabold font-mono">{minMatchScore}%</span>
          </div>
          <input
            type="range"
            min="50"
            max="95"
            step="5"
            value={minMatchScore}
            onChange={(e) => onMinMatchScoreChange(Number(e.target.value))}
            className="w-full accent-[#0B57D0] h-1.5 bg-white rounded-lg cursor-pointer"
          />
        </div>
      </div>

      {/* Category Pills */}
      <div className="flex items-center gap-2 overflow-x-auto pb-1 text-xs no-scrollbar">
        <span className="text-slate-500 font-bold mr-1 shrink-0">Kategori:</span>
        {categories.map((cat) => (
          <button
            key={cat}
            type="button"
            onClick={() => onSelectCategory(cat)}
            className={`px-4 py-2 rounded-full font-bold whitespace-nowrap transition-all cursor-pointer ${
              selectedCategory === cat
                ? 'bg-[#0B57D0] text-white shadow-xs'
                : 'bg-[#F8FAFC] text-slate-600 border border-slate-200 hover:border-[#93C5FD] hover:text-[#0B57D0]'
            }`}
          >
            {cat}
          </button>
        ))}
      </div>
    </div>
  );
}
