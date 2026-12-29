'use client';

import React, { useState } from 'react';
import { motion } from 'framer-motion';
import { Code2, Brain, Radio, Palette, Sparkles, Cpu } from 'lucide-react';
import { useTheme } from '@/lib/theme-context';

const CATEGORIES = [
  { id: 'web-mobile', name: 'Web & Mobile', icon: <Code2 className="w-4 h-4" />, baseScore: 94 },
  { id: 'ml-ai', name: 'AI & Machine Learning', icon: <Brain className="w-4 h-4" />, baseScore: 98 },
  { id: 'iot', name: 'IoT & Perangkat Pintar', icon: <Radio className="w-4 h-4" />, baseScore: 91 },
  { id: 'design', name: 'Desain UI/UX Produk', icon: <Palette className="w-4 h-4" />, baseScore: 95 },
];

const TALENT_NODES = [
  { id: 't1', label: 'Frontend Lead', skill: 'Next.js 16 • TypeScript', y: 40 },
  { id: 't2', label: 'AI Engineer', skill: 'PyTorch • Transformers', y: 112 },
  { id: 't3', label: 'Backend Architect', skill: 'FastAPI • pgvector', y: 184 },
  { id: 't4', label: 'UI/UX Designer', skill: 'Figma • Design System', y: 256 },
];

const PROJECT_NODES = [
  { id: 'p1', label: 'Mesin AI Semantik', desc: 'Pipeline Pencarian Vektor', y: 62 },
  { id: 'p2', label: 'Infrastruktur Cloud', desc: 'Docker & Microservices', y: 148 },
  { id: 'p3', label: 'Dasbor Klien', desc: 'Telemetri & WebSocket Real-time', y: 234 },
];

export default function LiveMatchingPlayground() {
  const { theme } = useTheme();
  const isLight = theme === 'light';

  const [selectedCategory, setSelectedCategory] = useState<(typeof CATEGORIES)[number]>(CATEGORIES[1]!);
  const [timelineMonths, setTimelineMonths] = useState(3);
  const [complexity, setComplexity] = useState<'Standard' | 'Advanced' | 'Enterprise'>('Enterprise');
  const [hoveredNode, setHoveredNode] = useState<string | null>(null);

  const complexityMultiplier = complexity === 'Enterprise' ? 1.0 : complexity === 'Advanced' ? 0.95 : 0.9;
  const currentConfidence = Math.min(
    99.6,
    Number((selectedCategory.baseScore * complexityMultiplier - (timelineMonths - 3) * 0.8).toFixed(1))
  );

  return (
    <section className="relative z-10 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 lg:py-20">
      <div
        className={`rounded-[2.25rem] p-6 sm:p-10 lg:p-12 border transition-colors duration-300 relative overflow-hidden ${
          isLight
            ? 'bg-white border-slate-200/90 shadow-[0_20px_50px_-20px_rgba(11,87,208,0.14)] text-[#0F172A]'
            : 'bg-[#0F172A] border-white/10 shadow-2xl text-white'
        }`}
      >
        {/* Soft Blue Ambient Sheen */}
        <div
          className="pointer-events-none absolute -top-24 right-1/4 w-96 h-96 bg-[#DBEAFE]/50 rounded-full blur-3xl opacity-50"
          aria-hidden="true"
        />

        {/* Section Header */}
        <div className="relative z-10 max-w-3xl mx-auto text-center space-y-3 mb-10">
          <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-[#EFF6FF] border border-[#BFDBFE] text-[#0B57D0] text-xs font-bold">
            <Sparkles className="w-3.5 h-3.5" />
            <span>Simulasi Interaktif • Live AI Matching Playground</span>
          </div>

          <h2 className="text-2xl sm:text-3xl lg:text-4xl font-extrabold tracking-tight font-display">
            Uji Simulasi Pencocokan AI Secara Langsung
          </h2>

          <p className={`text-xs sm:text-sm leading-relaxed ${isLight ? 'text-[#64748B]' : 'text-slate-300'}`}>
            Pilih domain proyek, atur durasi sprint dan kompleksitas, lalu amati bagaimana simpul talenta terhubung otomatis dengan modul proyek.
          </p>
        </div>

        {/* Controls Bar */}
        <div
          className={`relative z-10 grid grid-cols-1 md:grid-cols-12 gap-6 pb-8 border-b ${
            isLight ? 'border-slate-200/80' : 'border-white/10'
          }`}
        >
          {/* Category Tabs */}
          <div className="md:col-span-7 space-y-2.5">
            <label className={`text-xs font-bold uppercase tracking-wider block ${isLight ? 'text-slate-500' : 'text-slate-400'}`}>
              1. Pilih Kategori Proyek
            </label>
            <div className="grid grid-cols-2 sm:grid-cols-4 gap-2.5">
              {CATEGORIES.map((cat) => {
                const isSelected = selectedCategory.id === cat.id;
                return (
                  <motion.button
                    key={cat.id}
                    type="button"
                    whileTap={{ scale: 0.97 }}
                    onClick={() => setSelectedCategory(cat)}
                    className={`p-3.5 rounded-2xl border text-left transition-all cursor-pointer flex flex-col justify-between gap-2 select-none ${
                      isSelected
                        ? 'bg-[#0B57D0] border-[#0B57D0] text-white shadow-[0_10px_24px_-8px_rgba(11,87,208,0.5)]'
                        : isLight
                        ? 'bg-[#F8FAFC] border-slate-200 text-slate-700 hover:border-[#93C5FD] hover:bg-[#EFF6FF] hover:text-[#0B57D0]'
                        : 'bg-white/5 border-white/10 text-slate-300 hover:bg-white/10 hover:text-white'
                    }`}
                  >
                    <span
                      className={`w-8 h-8 rounded-xl flex items-center justify-center ${
                        isSelected ? 'bg-white/20 text-white' : isLight ? 'bg-white text-[#0B57D0] shadow-2xs' : 'bg-white/10 text-sky-300'
                      }`}
                    >
                      {cat.icon}
                    </span>
                    <span className="text-xs font-bold leading-snug">{cat.name}</span>
                  </motion.button>
                );
              })}
            </div>
          </div>

          {/* Sliders & Complexity */}
          <div className="md:col-span-5 space-y-4">
            <div className="space-y-2">
              <div className="flex items-center justify-between text-xs font-bold">
                <span className={`uppercase tracking-wider ${isLight ? 'text-slate-500' : 'text-slate-400'}`}>
                  2. Target Durasi
                </span>
                <span className="text-[#0B57D0] font-mono font-extrabold bg-[#EFF6FF] px-2.5 py-0.5 rounded-full">
                  {timelineMonths} Bulan Sprint
                </span>
              </div>
              <input
                type="range"
                min="1"
                max="6"
                step="1"
                value={timelineMonths}
                onChange={(e) => setTimelineMonths(Number(e.target.value))}
                className="w-full accent-[#0B57D0] cursor-pointer h-2 bg-slate-200 rounded-lg appearance-none"
              />
            </div>

            <div className="space-y-2">
              <label className={`text-xs font-bold uppercase tracking-wider block ${isLight ? 'text-slate-500' : 'text-slate-400'}`}>
                3. Tingkat Kompleksitas
              </label>
              <div className="grid grid-cols-3 gap-2">
                {(['Standard', 'Advanced', 'Enterprise'] as const).map((lvl) => {
                  const isSelected = complexity === lvl;
                  return (
                    <button
                      key={lvl}
                      type="button"
                      onClick={() => setComplexity(lvl)}
                      className={`py-2.5 rounded-full text-xs font-bold text-center border transition-all cursor-pointer ${
                        isSelected
                          ? 'bg-[#111827] text-white border-[#111827] shadow-sm'
                          : isLight
                          ? 'bg-[#F8FAFC] text-slate-600 border-slate-200 hover:border-[#0B57D0]/40 hover:text-[#0B57D0]'
                          : 'bg-white/5 text-slate-300 border-white/10 hover:bg-white/10'
                      }`}
                    >
                      {lvl}
                    </button>
                  );
                })}
              </div>
            </div>
          </div>
        </div>

        {/* Neural Graph Visualization */}
        <div className="relative z-10 mt-8">
          <div className="flex flex-wrap items-center justify-between gap-2 pb-3">
            <span className={`text-xs font-extrabold uppercase tracking-wider ${isLight ? 'text-slate-600' : 'text-slate-300'}`}>
              Graf Pencocokan Semantik Talenta &amp; Modul Proyek
            </span>
            <span className="text-xs font-extrabold text-white font-mono bg-[#0B57D0] px-3.5 py-1 rounded-full shadow-xs">
              Akurasi AI: {currentConfidence}%
            </span>
          </div>

          <div
            className={`relative w-full h-[330px] rounded-3xl border overflow-hidden p-4 ${
              isLight
                ? 'bg-[#F4F7FC] border-slate-200/90'
                : 'bg-[#090E1A] border-white/10'
            }`}
          >
            {/* High-Contrast SVG Connecting Lines */}
            <svg
              className="absolute inset-0 w-full h-full pointer-events-none"
              viewBox="0 0 800 320"
              preserveAspectRatio="none"
            >
              {TALENT_NODES.map((t) =>
                PROJECT_NODES.map((p) => {
                  const isHighlighted = hoveredNode === t.id || hoveredNode === p.id;
                  return (
                    <line
                      key={`${t.id}-${p.id}`}
                      x1="190"
                      y1={t.y + 15}
                      x2="610"
                      y2={p.y + 15}
                      stroke={
                        isHighlighted
                          ? '#0B57D0'
                          : isLight
                          ? 'rgba(11, 87, 208, 0.24)'
                          : 'rgba(96, 165, 250, 0.3)'
                      }
                      strokeWidth={isHighlighted ? 2.5 : 1.4}
                      strokeDasharray={isHighlighted ? '6 4' : '4 6'}
                    />
                  );
                })
              )}

              {/* Central Neural Hub */}
              <circle
                cx="400"
                cy="160"
                r="34"
                fill={isLight ? '#FFFFFF' : '#0F172A'}
                stroke="#0B57D0"
                strokeWidth="2.5"
              />
              <circle cx="400" cy="160" r="10" fill="#0B57D0" />
            </svg>

            {/* Left Column: Talent Nodes */}
            <div className="absolute left-3 sm:left-6 top-2 bottom-2 flex flex-col justify-around z-20">
              {TALENT_NODES.map((t) => (
                <div
                  key={t.id}
                  onMouseEnter={() => setHoveredNode(t.id)}
                  onMouseLeave={() => setHoveredNode(null)}
                  className={`px-3.5 py-2 rounded-2xl border backdrop-blur-xl transition-all cursor-pointer ${
                    hoveredNode === t.id
                      ? 'bg-[#0B57D0] text-white border-[#0B57D0] scale-105 shadow-md'
                      : isLight
                      ? 'bg-white/90 text-slate-900 border-white/90 ring-1 ring-slate-200/80 shadow-xs'
                      : 'bg-slate-900/90 text-white border-white/15'
                  }`}
                >
                  <p className="text-xs font-extrabold flex items-center gap-1.5">
                    <span
                      className={`w-2 h-2 rounded-full ${
                        hoveredNode === t.id ? 'bg-white' : 'bg-[#0B57D0]'
                      }`}
                    />
                    <span>{t.label}</span>
                  </p>
                  <p
                    className={`text-[10px] font-mono mt-0.5 ${
                      hoveredNode === t.id ? 'text-blue-100' : 'text-slate-500'
                    }`}
                  >
                    {t.skill}
                  </p>
                </div>
              ))}
            </div>

            {/* Center Label */}
            <div className="hidden sm:flex flex-col items-center absolute left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2 pointer-events-none z-30">
              <div className="w-11 h-11 rounded-2xl bg-[#0B57D0] text-white flex items-center justify-center shadow-lg">
                <Cpu className="w-5 h-5" />
              </div>
              <span className="mt-2 px-3 py-0.5 rounded-full bg-[#111827] text-white text-[10px] font-bold shadow-sm">
                HNSW Vector Hub
              </span>
            </div>

            {/* Right Column: Project Nodes */}
            <div className="absolute right-3 sm:right-6 top-2 bottom-2 flex flex-col justify-around z-20">
              {PROJECT_NODES.map((p) => (
                <div
                  key={p.id}
                  onMouseEnter={() => setHoveredNode(p.id)}
                  onMouseLeave={() => setHoveredNode(null)}
                  className={`px-3.5 py-2.5 rounded-2xl border backdrop-blur-xl transition-all cursor-pointer text-right ${
                    hoveredNode === p.id
                      ? 'bg-[#111827] text-white border-[#111827] scale-105 shadow-md'
                      : isLight
                      ? 'bg-white/90 text-slate-900 border-white/90 ring-1 ring-slate-200/80 shadow-xs'
                      : 'bg-slate-900/90 text-white border-white/15'
                  }`}
                >
                  <p className="text-xs font-extrabold flex items-center justify-end gap-1.5">
                    <span>{p.label}</span>
                    <span
                      className={`w-2 h-2 rounded-full ${
                        hoveredNode === p.id ? 'bg-sky-400' : 'bg-[#F97316]'
                      }`}
                    />
                  </p>
                  <p
                    className={`text-[10px] font-mono mt-0.5 ${
                      hoveredNode === p.id ? 'text-slate-300' : 'text-slate-500'
                    }`}
                  >
                    {p.desc}
                  </p>
                </div>
              ))}
            </div>
          </div>

          {/* Caption Footer */}
          <div
            className={`flex flex-wrap items-center justify-between gap-3 mt-4 pt-3 border-t text-xs font-medium ${
              isLight ? 'border-slate-200/80 text-slate-600' : 'border-white/10 text-slate-300'
            }`}
          >
            <span>Algoritma: Multi-Vector Cosine Embedding (384–1536 Dimensi)</span>
            <span className="font-mono font-bold text-[#0B57D0]">
              Status: KONVERGENSI OPTIMAL • 0.9841
            </span>
          </div>
        </div>
      </div>
    </section>
  );
}
