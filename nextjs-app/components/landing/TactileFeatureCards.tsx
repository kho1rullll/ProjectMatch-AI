'use client';

import React, { useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import {
  FileCode2,
  Cpu,
  ShieldCheck,
  Users,
  ChevronDown,
  ChevronUp,
  CheckCircle2,
} from 'lucide-react';
import { type Theme } from '@/components/ui/apple-liquid-glass-switcher';

interface FeatureCardData {
  id: string;
  icon: React.ReactNode;
  iconBg: string;
  title: string;
  subtitle: string;
  badge: string;
  previewComponent: (isLight: boolean) => React.ReactNode;
}

const CARDS_DATA: FeatureCardData[] = [
  {
    id: 'card-1',
    icon: <FileCode2 className="w-6 h-6 text-white" />,
    iconBg: 'bg-gradient-to-br from-[#0B57D0] to-[#3B82F6]',
    title: 'Smart Resume & Repo Parser',
    subtitle: 'Ekstraksi otomatis repositori GitHub dan portofolio coding tanpa bias kata kunci manual.',
    badge: '01 • Analisis Repo',
    previewComponent: (isLight: boolean) => (
      <div className="space-y-2.5 pt-3">
        <div className="flex items-center justify-between text-[11px] font-bold">
          <span className={isLight ? 'text-slate-600' : 'text-slate-300'}>Progres Pemindaian:</span>
          <span className="text-[#0B57D0] font-mono">100% Selesai</span>
        </div>
        <div className={`w-full h-2 rounded-full overflow-hidden ${isLight ? 'bg-slate-100' : 'bg-white/10'}`}>
          <motion.div
            initial={{ width: 0 }}
            animate={{ width: '100%' }}
            transition={{ duration: 0.7 }}
            className="h-full bg-[#0B57D0] rounded-full"
          />
        </div>
        <div className="flex flex-wrap gap-1.5 pt-1">
          {['TypeScript 98%', 'FastAPI 94%', 'PyTorch 92%'].map((tag) => (
            <span
              key={tag}
              className={`inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[10px] font-bold border ${
                isLight
                  ? 'bg-[#EFF6FF] text-[#0B57D0] border-[#BFDBFE]'
                  : 'bg-blue-950/60 text-sky-300 border-blue-400/30'
              }`}
            >
              <CheckCircle2 className="w-3 h-3" />
              {tag}
            </span>
          ))}
        </div>
      </div>
    ),
  },
  {
    id: 'card-2',
    icon: <Cpu className="w-6 h-6 text-white" />,
    iconBg: 'bg-gradient-to-br from-[#0284C7] to-[#38BDF8]',
    title: 'Vector Semantic Matching',
    subtitle: 'Kalkulasi jarak matematis multi-vektor antara kompetensi mahasiswa dan kebutuhan proyek.',
    badge: '02 • Match Engine',
    previewComponent: (isLight: boolean) => (
      <div className="space-y-2.5 pt-3">
        <div className="flex items-center justify-between text-[11px] font-bold">
          <span className={isLight ? 'text-slate-600' : 'text-slate-300'}>Skor Cosine Similarity:</span>
          <span className="text-[#0B57D0] font-mono font-extrabold">0.9841 / 1.0</span>
        </div>
        <div className={`w-full h-2 rounded-full overflow-hidden ${isLight ? 'bg-slate-100' : 'bg-white/10'}`}>
          <motion.div
            initial={{ width: 0 }}
            animate={{ width: '98%' }}
            transition={{ duration: 0.7 }}
            className="h-full bg-[#0284C7] rounded-full"
          />
        </div>
        <p className={`text-[11px] ${isLight ? 'text-slate-500' : 'text-slate-400'}`}>
          Presisi tinggi pada 5 dimensi keahlian teknis mahasiswa.
        </p>
      </div>
    ),
  },
  {
    id: 'card-3',
    icon: <ShieldCheck className="w-6 h-6 text-white" />,
    iconBg: 'bg-gradient-to-br from-[#F97316] to-[#FB923C]',
    title: 'Verified Industry Capstones',
    subtitle: 'Proyek industri riil bersertifikat langsung dari tim teknik korporat dan laboratorium riset.',
    badge: '03 • Terverifikasi',
    previewComponent: (isLight: boolean) => (
      <div className="space-y-2 pt-3">
        <div
          className={`p-2.5 rounded-2xl border flex items-center justify-between ${
            isLight
              ? 'bg-[#F8FAFC] border-slate-200/80'
              : 'bg-white/5 border-white/10'
          }`}
        >
          <div className="flex items-center gap-2">
            <span className="w-6 h-6 rounded-full bg-emerald-100 text-emerald-700 text-xs font-bold flex items-center justify-center">
              <CheckCircle2 className="w-3.5 h-3.5" />
            </span>
            <span className={`text-[11px] font-bold ${isLight ? 'text-slate-900' : 'text-white'}`}>
              Bank Mandiri &amp; BioFarma
            </span>
          </div>
          <span className="text-[10px] font-bold text-emerald-600">Mitra Resmi</span>
        </div>
        <p className={`text-[11px] ${isLight ? 'text-slate-500' : 'text-slate-400'}`}>
          Didampingi mentor industri senior sepanjang sprint proyek.
        </p>
      </div>
    ),
  },
  {
    id: 'card-4',
    icon: <Users className="w-6 h-6 text-white" />,
    iconBg: 'bg-gradient-to-br from-[#111827] to-[#334155]',
    title: 'Autonomous Squad Assembly',
    subtitle: 'Pembentukan tim lintas disiplin (Frontend, Backend, AI, UI/UX) secara seimbang dan siap bangun.',
    badge: '04 • Formasi Tim',
    previewComponent: (isLight: boolean) => (
      <div className="space-y-2 pt-3">
        <div className="grid grid-cols-4 gap-1.5 text-center">
          {['FE', 'BE', 'AI', 'UI'].map((role) => (
            <div
              key={role}
              className={`py-1.5 rounded-xl text-[10px] font-extrabold border ${
                isLight
                  ? 'bg-[#EFF6FF] border-[#BFDBFE] text-[#0B57D0]'
                  : 'bg-blue-950/50 border-blue-400/30 text-sky-300'
              }`}
            >
              {role} 100%
            </div>
          ))}
        </div>
        <p className={`text-[11px] ${isLight ? 'text-slate-500' : 'text-slate-400'}`}>
          Komposisi peran optimal tanpa tumpang tindih keahlian.
        </p>
      </div>
    ),
  },
];

interface TactileFeatureCardsProps {
  theme?: Theme;
}

export default function TactileFeatureCards({ theme = 'light' }: TactileFeatureCardsProps) {
  const [activeCardId, setActiveCardId] = useState<string | null>('card-1');
  const isLight = theme === 'light';

  return (
    <section
      id="ai-matching"
      className="relative z-10 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-20 lg:py-24 scroll-mt-24"
    >
      {/* Campty-inspired Clean Header Layout: Headline on Left, Grid Below/Beside */}
      <div className="flex flex-col lg:flex-row lg:items-end justify-between gap-6 mb-14">
        <motion.div
          initial={{ opacity: 0, y: 24 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 0.15 }}
          transition={{ duration: 0.6, ease: [0.16, 1, 0.3, 1] }}
          className="max-w-xl space-y-3 relative"
        >
          <span className="inline-flex items-center gap-1.5 px-3.5 py-1 rounded-full bg-[#EFF6FF] border border-[#BFDBFE] text-[#0B57D0] text-xs font-bold">
            Keunggulan Platform
          </span>
          <h2
            className={`text-3xl sm:text-4xl font-extrabold tracking-tight leading-tight font-display ${
              isLight ? 'text-[#0F172A]' : 'text-white'
            }`}
          >
            Cara Cerdas Menemukan{' '}
            <span className="relative inline-block">
              Proyek Terbaikmu!
              <svg
                className="absolute -bottom-1.5 left-0 w-full h-2.5 text-[#0B57D0]"
                viewBox="0 0 180 10"
                fill="none"
                preserveAspectRatio="none"
                aria-hidden="true"
              >
                <motion.path
                  d="M2 7 C55 2, 125 2, 178 7"
                  stroke="currentColor"
                  strokeWidth="2.8"
                  strokeLinecap="round"
                  initial={{ pathLength: 0 }}
                  whileInView={{ pathLength: 1 }}
                  viewport={{ once: true, amount: 0.2 }}
                  transition={{ duration: 0.85, ease: [0.16, 1, 0.3, 1] }}
                />
              </svg>
            </span>
          </h2>
        </motion.div>

        <motion.p
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 0.15 }}
          transition={{ duration: 0.6, delay: 0.1, ease: [0.16, 1, 0.3, 1] }}
          className={`text-sm sm:text-base max-w-md leading-relaxed ${
            isLight ? 'text-[#64748B]' : 'text-slate-300'
          }`}
        >
          Nikmati berbagai fitur pencocokan semantik yang mempercepat perjalananmu dari repositori kampus ke proyek industri nyata.
        </motion.p>
      </div>

      {/* 4 Clean Spacious Cards with Playful 3D-style Icons & Interactive Expand */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        {CARDS_DATA.map((card, index) => {
          const isExpanded = activeCardId === card.id;

          return (
            <motion.div
              key={card.id}
              initial={{ opacity: 0, y: 28 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true, amount: 0.15 }}
              transition={{
                duration: 0.55,
                delay: index * 0.08,
                ease: [0.16, 1, 0.3, 1],
              }}
              whileHover={{ y: -4 }}
              onClick={() => setActiveCardId(isExpanded ? null : card.id)}
              className={`rounded-3xl p-6 border transition-all duration-300 cursor-pointer select-none flex flex-col justify-between ${
                isExpanded
                  ? isLight
                    ? 'bg-white border-[#0B57D0]/40 shadow-[0_18px_40px_-14px_rgba(11,87,208,0.18)] ring-1 ring-[#0B57D0]/15'
                    : 'bg-[#12203F] border-sky-400/40 shadow-xl'
                  : isLight
                  ? 'bg-white border-slate-200/90 hover:border-[#93C5FD] shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] hover:shadow-[0_16px_36px_-12px_rgba(11,87,208,0.16)]'
                  : 'bg-[#0F172A]/90 border-white/10 hover:border-blue-400/30'
              }`}
            >
              <div>
                {/* Playful 3D-feel Icon Badge */}
                <div className="flex items-center justify-between mb-6">
                  <div
                    className={`w-14 h-14 rounded-2xl ${card.iconBg} flex items-center justify-center shadow-[0_10px_22px_-6px_rgba(11,87,208,0.35)] ring-4 ring-slate-50`}
                  >
                    {card.icon}
                  </div>

                  <span
                    className={`text-[10px] font-bold uppercase tracking-wider px-2.5 py-1 rounded-full ${
                      isLight ? 'bg-[#F8FAFC] text-slate-500 border border-slate-200/80' : 'bg-white/10 text-slate-300'
                    }`}
                  >
                    {card.badge}
                  </span>
                </div>

                <h3
                  className={`text-base sm:text-lg font-extrabold tracking-tight leading-snug ${
                    isLight ? 'text-[#0F172A]' : 'text-white'
                  }`}
                >
                  {card.title}
                </h3>

                <p
                  className={`text-xs sm:text-sm mt-2 leading-relaxed ${
                    isLight ? 'text-[#64748B]' : 'text-slate-300'
                  }`}
                >
                  {card.subtitle}
                </p>

                <AnimatePresence initial={false}>
                  {isExpanded && (
                    <motion.div
                      initial={{ opacity: 0, height: 0 }}
                      animate={{ opacity: 1, height: 'auto' }}
                      exit={{ opacity: 0, height: 0 }}
                      transition={{ duration: 0.28, ease: [0.16, 1, 0.3, 1] }}
                      className="overflow-hidden mt-2"
                    >
                      {card.previewComponent(isLight)}
                    </motion.div>
                  )}
                </AnimatePresence>
              </div>

              <div
                className={`mt-6 pt-3.5 border-t flex items-center justify-between text-xs font-bold ${
                  isLight ? 'border-slate-100 text-[#0B57D0]' : 'border-white/10 text-sky-400'
                }`}
              >
                <span>{isExpanded ? 'Sembunyikan Rincian' : 'Lihat Simulasi'}</span>
                {isExpanded ? <ChevronUp className="w-4 h-4" /> : <ChevronDown className="w-4 h-4" />}
              </div>
            </motion.div>
          );
        })}
      </div>
    </section>
  );
}
