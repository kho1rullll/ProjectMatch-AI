'use client';

import React, { useState } from 'react';
import { motion, animate, useReducedMotion, AnimatePresence } from 'framer-motion';
import Link from 'next/link';
import {
  ArrowRight,
  Check,
  Plus,
  Sparkles,
  Code2,
  Cpu,
  Database,
  Layers,
  Palette,
  Cloud,
  Terminal,
  Calendar,
  Search,
  Home,
  Folder,
  Users,
  User,
  Star,
  CheckCircle2,
} from 'lucide-react';
import { type Theme } from '@/components/ui/apple-liquid-glass-switcher';

interface SkillItem {
  id: string;
  name: string;
  category: string;
  points: number;
  icon: React.ReactNode;
}

const INITIAL_SKILLS: SkillItem[] = [
  { id: 'nextjs', name: 'Next.js 16', category: 'Frontend', points: 14, icon: <Code2 className="w-3.5 h-3.5" /> },
  { id: 'python', name: 'Python & ML', category: 'AI', points: 18, icon: <Cpu className="w-3.5 h-3.5" /> },
  { id: 'pytorch', name: 'PyTorch', category: 'Deep Learning', points: 15, icon: <Sparkles className="w-3.5 h-3.5" /> },
  { id: 'fastapi', name: 'FastAPI', category: 'Backend', points: 12, icon: <Terminal className="w-3.5 h-3.5" /> },
  { id: 'typescript', name: 'TypeScript', category: 'Bahasa', points: 11, icon: <Layers className="w-3.5 h-3.5" /> },
  { id: 'uiux', name: 'Desain UI/UX', category: 'Desain', points: 12, icon: <Palette className="w-3.5 h-3.5" /> },
  { id: 'pgvector', name: 'pgvector', category: 'Basis Data', points: 10, icon: <Database className="w-3.5 h-3.5" /> },
  { id: 'docker', name: 'Docker & Cloud', category: 'DevOps', points: 8, icon: <Cloud className="w-3.5 h-3.5" /> },
];

const TALENT_AVATARS = [
  { id: 'av1', bg: '#DBEAFE', skin: '#E7B99B', hair: '#1E293B', shirt: '#1D4ED8', longHair: false },
  { id: 'av2', bg: '#FCE7F3', skin: '#F0C4A8', hair: '#3B2314', shirt: '#0F172A', longHair: true },
  { id: 'av3', bg: '#E0E7FF', skin: '#D7A384', hair: '#111827', shirt: '#334155', longHair: false },
  { id: 'av4', bg: '#FEF3C7', skin: '#E8BC9E', hair: '#271911', shirt: '#2563EB', longHair: false },
  { id: 'av5', bg: '#DCFCE7', skin: '#F2CBB0', hair: '#1E1B18', shirt: '#1E293B', longHair: true },
];

type MobileNavTab = 'beranda' | 'proyek' | 'komunitas' | 'profil';

interface DraggableHeroSectionProps {
  theme?: Theme;
}

export default function DraggableHeroSection({ theme = 'light' }: DraggableHeroSectionProps) {
  const prefersReduced = useReducedMotion();

  const [activeSkills, setActiveSkills] = useState<string[]>([
    'nextjs',
    'python',
    'pytorch',
    'fastapi',
  ]);
  const [matchScore, setMatchScore] = useState<number>(92.4);
  const [lastAddedSkill, setLastAddedSkill] = useState<string | null>(null);
  const [activeMobileTab, setActiveMobileTab] = useState<MobileNavTab>('beranda');

  const toggleSkill = (skill: SkillItem) => {
    let next: string[];
    if (activeSkills.includes(skill.id)) {
      if (activeSkills.length <= 1) return;
      next = activeSkills.filter((id) => id !== skill.id);
    } else {
      next = [...activeSkills, skill.id];
      setLastAddedSkill(skill.name);
      setTimeout(() => setLastAddedSkill(null), 1400);
    }
    setActiveSkills(next);

    const totalPoints = next.reduce((acc, currId) => {
      const found = INITIAL_SKILLS.find((s) => s.id === currId);
      return acc + (found?.points || 0);
    }, 0);
    const targetScore = Math.min(99.4, Math.max(54.0, 44 + totalPoints * 0.82));

    animate(matchScore, Number(targetScore.toFixed(1)), {
      duration: 0.45,
      ease: [0.16, 1, 0.3, 1],
      onUpdate: (val) => setMatchScore(Number(val.toFixed(1))),
    });
  };

  const isLight = theme === 'light';
  const secondaryMatch = Number(Math.max(60.0, matchScore - 4.8).toFixed(1));

  return (
    <section
      id="hero"
      className="relative z-10 w-full overflow-x-clip overflow-y-hidden"
    >
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-10 lg:pt-12 pb-0">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 lg:gap-4 items-end">
          {/* Left Column: Clean Playful Headline, Doodle Accents, Solid Charcoal CTA & Skill Chips */}
          <div className="lg:col-span-6 flex flex-col items-start space-y-6 pb-4 lg:pb-20 self-center">
            {/* Minimal Pill Tag */}
            <motion.div
              initial={{ opacity: 0, y: 14 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.5, ease: [0.16, 1, 0.3, 1] }}
              className={`inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full text-xs font-bold border ${
                isLight
                  ? 'bg-[#EFF6FF] border-[#BFDBFE] text-[#0B57D0]'
                  : 'bg-[#0B57D0]/20 border-blue-400/30 text-sky-300'
              }`}
            >
              <span className="w-2 h-2 rounded-full bg-[#0B57D0]" />
              <span>Pencocokan Karier &amp; Proyek Berbasis AI</span>
            </motion.div>

            {/* Bold Geometric Headline with Blue Sparks & Orange Underline Doodle */}
            <motion.div
              initial={{ opacity: 0, y: 18 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.6, delay: 0.05, ease: [0.16, 1, 0.3, 1] }}
              className="relative"
            >
              <svg
                className="hidden sm:block absolute -top-5 right-6 lg:right-14 w-12 h-12 text-[#0B57D0] pointer-events-none"
                viewBox="0 0 64 64"
                fill="none"
                aria-hidden="true"
              >
                <motion.path
                  d="M14 44 C18 28, 28 18, 42 14"
                  stroke="currentColor"
                  strokeWidth="2.4"
                  strokeLinecap="round"
                  initial={{ pathLength: 0 }}
                  animate={{ pathLength: 1 }}
                  transition={{ duration: 0.9, delay: 0.3, ease: [0.16, 1, 0.3, 1] }}
                />
                <motion.path
                  d="M26 48 C34 38, 42 32, 54 30"
                  stroke="currentColor"
                  strokeWidth="2.2"
                  strokeLinecap="round"
                  initial={{ pathLength: 0 }}
                  animate={{ pathLength: 1 }}
                  transition={{ duration: 0.85, delay: 0.45, ease: [0.16, 1, 0.3, 1] }}
                />
                <motion.path
                  d="M8 28 C12 20, 16 14, 22 8"
                  stroke="#F97316"
                  strokeWidth="2.2"
                  strokeLinecap="round"
                  initial={{ pathLength: 0 }}
                  animate={{ pathLength: 1 }}
                  transition={{ duration: 0.8, delay: 0.55, ease: [0.16, 1, 0.3, 1] }}
                />
              </svg>

              <h1
                className={`text-4xl sm:text-5xl lg:text-[3.5rem] font-extrabold tracking-tight leading-[1.08] font-display ${
                  isLight ? 'text-[#0F172A]' : 'text-white'
                }`}
              >
                Temukan Proyek Impian Sesuai{' '}
                <span className="relative inline-block text-[#0B57D0]">
                  Skill Nyatamu!
                  <svg
                    className="absolute -bottom-2 left-0 w-full h-3.5 text-[#F97316] pointer-events-none"
                    viewBox="0 0 220 14"
                    fill="none"
                    preserveAspectRatio="none"
                    aria-hidden="true"
                  >
                    <motion.path
                      d="M3 10 C55 2, 145 2, 217 9"
                      stroke="currentColor"
                      strokeWidth="3.5"
                      strokeLinecap="round"
                      initial={{ pathLength: 0 }}
                      animate={{ pathLength: 1 }}
                      transition={{ duration: 0.9, delay: 0.35, ease: [0.16, 1, 0.3, 1] }}
                    />
                  </svg>
                </span>
              </h1>
            </motion.div>

            {/* Clean Light Subtext */}
            <motion.p
              initial={{ opacity: 0, y: 14 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.6, delay: 0.12, ease: [0.16, 1, 0.3, 1] }}
              className={`text-base sm:text-lg max-w-lg leading-relaxed ${
                isLight ? 'text-[#64748B]' : 'text-slate-300'
              }`}
            >
              Kini mahasiswa dapat terhubung langsung dengan proyek riset dan lowongan industri terverifikasi melalui pencocokan AI berbasis repositori GitHub.
            </motion.p>

            {/* Primary CTA + Secondary Outline CTA */}
            <motion.div
              initial={{ opacity: 0, y: 14 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.6, delay: 0.18, ease: [0.16, 1, 0.3, 1] }}
              className="flex flex-wrap items-center gap-3.5 pt-1 w-full sm:w-auto"
            >
              <Link
                href="/auth"
                className={`w-full sm:w-auto inline-flex items-center justify-center gap-2 px-8 py-4 rounded-full font-bold text-sm transition-all hover:-translate-y-0.5 active:scale-[0.98] ${
                  isLight
                    ? 'bg-[#111827] hover:bg-[#1F2937] text-white shadow-[0_12px_28px_-10px_rgba(17,24,39,0.45)]'
                    : 'bg-[#2563EB] hover:bg-[#3B82F6] text-white shadow-[0_12px_30px_-8px_rgba(37,99,235,0.6)] ring-1 ring-inset ring-white/20'
                }`}
              >
                <span>Mulai Sekarang</span>
                <ArrowRight className="w-4 h-4" />
              </Link>

              <a
                href="#ai-matching"
                className={`w-full sm:w-auto inline-flex items-center justify-center gap-2 px-7 py-4 rounded-full font-bold text-sm border transition-all hover:-translate-y-0.5 active:scale-[0.98] ${
                  isLight
                    ? 'bg-white hover:bg-[#F8FAFC] text-[#0F172A] border-slate-200 hover:border-[#0B57D0]/40 shadow-xs'
                    : 'bg-white/10 hover:bg-white/16 text-white border-white/20'
                }`}
              >
                <span>Lihat Cara Kerja</span>
              </a>
            </motion.div>

            {/* Compact Playful Skill Chips Pool */}
            <motion.div
              initial={{ opacity: 0, y: 14 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.6, delay: 0.24, ease: [0.16, 1, 0.3, 1] }}
              className={`w-full pt-5 border-t space-y-3 ${
                isLight ? 'border-slate-200/80' : 'border-white/10'
              }`}
            >
              <div className="flex items-center justify-between text-xs font-semibold">
                <span className={isLight ? 'text-[#64748B]' : 'text-slate-400'}>
                  Uji kecocokan cepat — pilih keahlianmu:
                </span>
                <span
                  className={`font-bold px-2.5 py-0.5 rounded-full ${
                    isLight
                      ? 'text-[#0B57D0] bg-[#EFF6FF]'
                      : 'text-sky-300 bg-[#2563EB]/25 border border-blue-400/30'
                  }`}
                >
                  {activeSkills.length} Dipilih
                </span>
              </div>

              <div className="flex flex-wrap gap-2">
                {INITIAL_SKILLS.map((skill) => {
                  const isSelected = activeSkills.includes(skill.id);
                  return (
                    <motion.button
                      key={skill.id}
                      type="button"
                      whileHover={prefersReduced ? undefined : { y: -2 }}
                      whileTap={prefersReduced ? undefined : { scale: 0.96 }}
                      onClick={() => toggleSkill(skill)}
                      className={`inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-full text-xs font-bold cursor-pointer transition-all border select-none ${
                        isSelected
                          ? 'bg-[#0B57D0] text-white border-[#0B57D0] shadow-[0_6px_16px_-6px_rgba(11,87,208,0.5)]'
                          : isLight
                          ? 'bg-white text-slate-700 border-slate-200 hover:border-[#93C5FD] hover:bg-[#EFF6FF] hover:text-[#0B57D0]'
                          : 'bg-white/5 text-slate-200 border-white/15 hover:bg-white/10'
                      }`}
                    >
                      {skill.icon}
                      <span>{skill.name}</span>
                      {isSelected ? (
                        <Check className="w-3 h-3 opacity-90" />
                      ) : (
                        <Plus className="w-3 h-3 opacity-60" />
                      )}
                    </motion.button>
                  );
                })}
              </div>
            </motion.div>
          </div>

          {/* Right Column: 3-Layer Real Hand-Holding-Phone Mockup + 3 Floating Liquid Glass Badges + 4 Burst Doodles */}
          <div className="lg:col-span-6 relative flex flex-col items-center lg:items-start lg:pl-8 xl:pl-12 pt-4 sm:pt-6">
            {/* Soft Ambient Blue Studio Halo */}
            <div
              className={`pointer-events-none absolute top-[38%] left-[46%] -translate-x-1/2 -translate-y-1/2 w-[360px] h-[400px] sm:w-[440px] sm:h-[460px] rounded-full blur-3xl ${
                isLight
                  ? 'bg-gradient-to-tr from-[#DBEAFE]/70 via-[#EFF6FF]/55 to-sky-100/40'
                  : 'bg-gradient-to-tr from-[#2563EB]/28 via-[#0EA5E9]/16 to-indigo-500/12'
              }`}
              aria-hidden="true"
            />

            {/* Mobile (< 640px) Compact Liquid Glass Badges Row so 0 Badges Clip on 360px Screens */}
            <div className="sm:hidden flex flex-wrap justify-center gap-2 mb-4 z-30 relative">
              <div className="liquid-glass rounded-full px-3.5 py-1.5 text-[11px] whitespace-nowrap">
                <span className={`font-bold ${isLight ? 'text-[#0F172A]' : 'text-white'}`}>{matchScore}%</span>{' '}
                <span className={`font-medium ${isLight ? 'text-[#334155]' : 'text-slate-300'}`}>Match Score</span>
              </div>
              <div className="liquid-glass rounded-full px-3.5 py-1.5 text-[11px] inline-flex items-center gap-1.5 whitespace-nowrap">
                <span className={`font-bold ${isLight ? 'text-[#0F172A]' : 'text-white'}`}>15.400+ Talenta</span>
                <Star className="w-3 h-3 fill-[#F59E0B] text-[#F59E0B]" />
                <span className={`font-bold ${isLight ? 'text-[#0F172A]' : 'text-white'}`}>4.9</span>
              </div>
              <div className="liquid-glass rounded-full px-3.5 py-1.5 text-[11px] whitespace-nowrap">
                <span className={`font-bold ${isLight ? 'text-[#0F172A]' : 'text-white'}`}>18</span>{' '}
                <span className={`font-medium ${isLight ? 'text-[#64748B]' : 'text-slate-300'}`}>Repo GitHub Sync</span>
              </div>
            </div>

            {/* Live Skill Sync Toast */}
            <AnimatePresence>
              {lastAddedSkill && (
                <motion.div
                  initial={{ opacity: 0, y: -10, scale: 0.95 }}
                  animate={{ opacity: 1, y: 0, scale: 1 }}
                  exit={{ opacity: 0, y: -8, scale: 0.95 }}
                  className="absolute -top-1 left-1/2 -translate-x-1/2 z-40 bg-[#111827] text-white px-4 py-1.5 rounded-full text-xs font-bold shadow-lg flex items-center gap-1.5 whitespace-nowrap"
                >
                  <Sparkles className="w-3.5 h-3.5 text-sky-400" />
                  <span>Skill disinkronkan: {lastAddedSkill}</span>
                </motion.div>
              )}
            </AnimatePresence>

            {/*
              3-Layer Sandwich Mockup Stage:
              - Width 498px (lg) / 516px (xl) => physical phone body ~281px–291px (target 280px–310px)
              - Aspect ratio matches trimmed /images/hand-phone-frame.webp (628 x 985)
              - Bottom wrist anchored cleanly below Hero section bottom edge (-mb-10 sm:-mb-12 lg:-mb-14)
                so the hand emerges naturally from behind the Royal Blue stats strip with 0px gap!
              - NO overflow-hidden on this wrapper so all 3 Liquid Glass cards & 4 burst doodles remain 100% unclipped!
            */}
            <motion.div
              initial={prefersReduced ? false : { opacity: 0, y: 24 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.72, delay: 0.12, ease: [0.16, 1, 0.3, 1] }}
              className="relative w-full max-w-[316px] sm:max-w-none sm:w-[455px] lg:w-[498px] xl:w-[516px] shrink-0 -mb-10 sm:-mb-12 lg:-mb-14"
              style={{ aspectRatio: '628 / 985' }}
            >
              {/* Hand + Phone Solid Assembly (calm & grounded on stats strip) */}
              <div className="relative w-full h-full">
                {/* ==================================================================
                    LAYER 1 (z-10): Full-Height Container-Query Scaled Mobile App UI
                    Exact screen hole of trimmed hand-phone-frame.webp (628x985):
                    left: 13.217%, top: 1.726%, width: 53.503%, height: 72.386%
                    Uses container-type: size (cqw/cqh) so the layout fills 100% of
                    the height identically at every breakpoint with ZERO blank gap
                    and ZERO bezel corner clipping on Beranda/Profil!
                ================================================================== */}
                <div
                  className={`theme-preserve absolute z-10 flex flex-col h-full w-full overflow-hidden rounded-[28px] sm:rounded-[35px] lg:rounded-[39px] transition-colors duration-300 ${
                    isLight ? 'bg-white text-[#0F172A]' : 'bg-[#0B1222] text-white'
                  }`}
                  style={{
                    left: '13.217%',
                    top: '1.726%',
                    width: '53.503%',
                    height: '72.386%',
                    backgroundColor: isLight ? '#FFFFFF' : '#0B1222',
                    containerType: 'size',
                  }}
                >
                  {/* Top Soft Blue-Tinted Header Zone (Absolute Symmetric Status Bar + Brand + Search) */}
                  <div
                    className="relative w-full shrink-0 flex flex-col"
                    style={{
                      background: isLight
                        ? 'linear-gradient(180deg, #F3F7FF 0%, #F7FAFF 68%, #F4F7FC 100%)'
                        : 'linear-gradient(180deg, #0F1A33 0%, #0D162B 68%, #0B1222 100%)',
                      paddingTop: '6.3cqh',
                      paddingBottom: '2.1cqh',
                    }}
                  >
                    {/* 1. Absolute Full-Width 3-Column Symmetric iOS Status Bar locked to exact Dynamic Island centerY */}
                    <div
                      className="absolute left-0 right-0 px-0 grid grid-cols-[1fr_auto_1fr] items-center select-none"
                      style={{
                        top: '2.52cqh',
                        height: '3.51cqh',
                      }}
                    >
                      {/* Column 1 (Left Ear): Apple iOS 9:41 centered symmetrically in left ear */}
                      <div
                        className="justify-self-center flex items-center"
                        style={{ paddingLeft: '2.4cqw' }}
                      >
                        <span
                          className={`flex items-center font-semibold leading-none ${
                            isLight ? 'text-[#000000]' : 'text-[#FFFFFF]'
                          }`}
                          style={{
                            fontFamily: 'var(--font-ios), -apple-system, BlinkMacSystemFont, "SF Pro Text", sans-serif',
                            fontSize: '5.1cqw',
                            letterSpacing: '-0.025em',
                            fontFeatureSettings: '"case" 1, "tnum" 1',
                          }}
                        >
                          9:41
                        </span>
                      </div>

                      {/* Column 2 (Center): Exact measured Dynamic Island width (29.17%) */}
                      <div
                        aria-hidden="true"
                        style={{ width: '29.17cqw', height: '100%' }}
                      />

                      {/* Column 3 (Right Ear): iOS Signal, Wi-Fi, Battery matched to exact 9:41 height & centered symmetrically in right ear */}
                      <div
                        className={`justify-self-center flex items-center ${
                          isLight ? 'text-[#000000]' : 'text-[#FFFFFF]'
                        }`}
                        style={{ gap: '1.5cqw', paddingRight: '1.8cqw' }}
                      >
                        {/* Signal: 4 bold stepped rounded vertical bars */}
                        <svg
                          className="block shrink-0"
                          style={{ width: '5.6cqw', height: '3.7cqw' }}
                          viewBox="0 0 17 11"
                          fill="currentColor"
                          aria-hidden="true"
                        >
                          <rect x="0.4" y="7.1" width="2.85" height="3.6" rx="0.85" />
                          <rect x="4.7" y="4.9" width="2.85" height="5.8" rx="0.85" />
                          <rect x="9.0" y="2.6" width="2.85" height="8.1" rx="0.85" />
                          <rect x="13.3" y="0.3" width="2.85" height="10.4" rx="0.85" />
                        </svg>

                        {/* Wi-Fi: Bold Apple iOS 3-arc fan + solid bottom dot */}
                        <svg
                          className="block shrink-0"
                          style={{ width: '5.2cqw', height: '3.7cqw' }}
                          viewBox="0 0 16 11"
                          fill="none"
                          stroke="currentColor"
                          strokeWidth="1.75"
                          strokeLinecap="round"
                          aria-hidden="true"
                        >
                          <path d="M1.2 3.3C4.9 0.1 11.1 0.1 14.8 3.3" />
                          <path d="M3.6 5.8C6.0 3.6 10.0 3.6 12.4 5.8" />
                          <path d="M5.9 8.1C7.1 7.1 8.9 7.1 10.1 8.1" />
                          <circle cx="8" cy="9.9" r="1.15" fill="currentColor" stroke="none" />
                        </svg>

                        {/* Battery: Authentic iOS rounded outline + solid fill + centered right cap */}
                        <svg
                          className="block shrink-0"
                          style={{ width: '8.3cqw', height: '3.7cqw' }}
                          viewBox="0 0 25 11"
                          fill="none"
                          aria-hidden="true"
                        >
                          <rect
                            x="0.7"
                            y="0.7"
                            width="20.6"
                            height="9.6"
                            rx="2.6"
                            stroke={isLight ? '#8E8E93' : '#94A3B8'}
                            strokeWidth="1.25"
                          />
                          <rect
                            x="2.4"
                            y="2.4"
                            width="17.2"
                            height="6.2"
                            rx="1.35"
                            fill={isLight ? '#000000' : '#FFFFFF'}
                          />
                          <path
                            d="M22.8 3.7C23.65 3.85 24.15 4.55 24.15 5.5C24.15 6.45 23.65 7.15 22.8 7.3V3.7Z"
                            fill={isLight ? '#8E8E93' : '#94A3B8'}
                          />
                        </svg>
                      </div>
                    </div>

                    {/* 2. Centered Brand Header (Logo #5 — Liquid Glass Prism) */}
                    <div
                      className="flex items-center justify-center"
                      style={{
                        gap: '2.1cqw',
                        paddingTop: '2.0cqh',
                        paddingBottom: '2.15cqh',
                      }}
                    >
                      {/* eslint-disable-next-line @next/next/no-img-element */}
                      <img
                        src="/images/logos/logo-05-liquid-match.svg"
                        alt="ProjectMatch AI"
                        className="shrink-0 object-contain drop-shadow-[0_3px_8px_rgba(11,87,208,0.28)]"
                        style={{ width: '7.0cqw', height: '7.0cqw' }}
                        draggable={false}
                      />
                      <span
                        className="font-bold tracking-tight leading-none"
                        style={{ fontSize: '5.1cqw' }}
                      >
                        <span className={isLight ? 'text-[#0F172A]' : 'text-white'}>Project</span>
                        <span className={isLight ? 'text-[#2563EB] font-semibold' : 'text-[#60A5FA] font-semibold'}>Match AI</span>
                      </span>
                    </div>

                    {/* 3. Pill Search Bar (100% unobstructed by external badges) */}
                    <div style={{ paddingLeft: '4.8cqw', paddingRight: '4.8cqw' }}>
                      <div
                        className={`theme-preserve flex items-center rounded-full border ${
                          isLight
                            ? 'border-[#E2E8F0] bg-white shadow-[0_2px_6px_rgba(15,23,42,0.03)]'
                            : 'border-white/12 bg-[#142038]'
                        }`}
                        style={{
                          gap: '2.2cqw',
                          paddingLeft: '3.8cqw',
                          paddingRight: '3.8cqw',
                          paddingTop: '1.5cqh',
                          paddingBottom: '1.5cqh',
                        }}
                      >
                        <Search
                          className={isLight ? 'text-[#94A3B8] shrink-0' : 'text-slate-400 shrink-0'}
                          style={{ width: '4.6cqw', height: '4.6cqw' }}
                        />
                        <span
                          className={`truncate font-medium leading-none ${
                            isLight ? 'text-[#64748B]' : 'text-slate-400'
                          }`}
                          style={{ fontSize: '3.7cqw' }}
                        >
                          Cari proyek AI, Web, Mobile...
                        </span>
                      </div>
                    </div>
                  </div>

                  {/* Main Body Filling 100% Remaining Height Cleanly to Bottom Nav */}
                  <div
                    className="flex-1 flex flex-col overflow-hidden"
                    style={{
                      backgroundColor: isLight ? '#F4F7FC' : '#0B1222',
                      paddingLeft: '4.8cqw',
                      paddingRight: '4.8cqw',
                      paddingTop: '1.8cqh',
                      paddingBottom: '0',
                    }}
                  >
                    {activeMobileTab === 'beranda' && (
                      <>
                        {/* 4. Main Recommendation Card (h-fit with balanced padding on all 4 sides) */}
                        <div
                          className={`theme-preserve h-fit rounded-[5.6cqw] border flex flex-col ${
                            isLight
                              ? 'border-[#E5E7EB] bg-white shadow-[0_6px_18px_-10px_rgba(15,23,42,0.10)]'
                              : 'border-white/10 bg-[#131F36] shadow-[0_10px_24px_-12px_rgba(2,6,23,0.65)]'
                          }`}
                          style={{
                            padding: '4.8cqw',
                            gap: '2.5cqh',
                          }}
                        >
                          {/* Top Row: Pill Rekomendasi #1 + Royal Blue Match Score */}
                          <div className="flex items-center justify-between gap-1">
                            <span
                              className={`theme-preserve rounded-full font-semibold leading-none ${
                                isLight
                                  ? 'bg-[#F1F5F9] text-[#334155]'
                                  : 'bg-white/10 text-slate-200'
                              }`}
                              style={{
                                fontSize: '3.35cqw',
                                paddingLeft: '3.2cqw',
                                paddingRight: '3.2cqw',
                                paddingTop: '0.9cqh',
                                paddingBottom: '0.9cqh',
                              }}
                            >
                              Rekomendasi #1
                            </span>
                            <span
                              className="rounded-full bg-[#2563EB] text-white font-bold leading-none shadow-[0_4px_10px_rgba(37,99,235,0.35)]"
                              style={{
                                fontSize: '3.45cqw',
                                paddingLeft: '3.5cqw',
                                paddingRight: '3.5cqw',
                                paddingTop: '0.9cqh',
                                paddingBottom: '0.9cqh',
                              }}
                            >
                              {matchScore}% Cocok
                            </span>
                          </div>

                          {/* Title & Subtitle */}
                          <div style={{ display: 'flex', flexDirection: 'column', gap: '1.05cqh' }}>
                            <h3
                              className={`font-bold tracking-tight ${isLight ? 'text-[#0F172A]' : 'text-white'}`}
                              style={{ fontSize: '7.0cqw', lineHeight: 1.15 }}
                            >
                              Fintech AI Risk &amp;
                              <br />
                              Analytics
                            </h3>
                            <p
                              className={`font-medium truncate leading-tight ${
                                isLight ? 'text-[#64748B]' : 'text-slate-400'
                              }`}
                              style={{ fontSize: '3.7cqw' }}
                            >
                              Bank Mandiri Digital Lab • Capstone
                            </p>
                          </div>

                          {/* Tech Stack Chips (2 clean balanced rows by default) */}
                          <div className="flex flex-wrap" style={{ gap: '1.9cqw' }}>
                            {activeSkills.slice(0, 4).map((sId) => {
                              const item = INITIAL_SKILLS.find((s) => s.id === sId);
                              if (!item) return null;
                              return (
                                <span
                                  key={item.id}
                                  className={`theme-preserve rounded-full border font-medium leading-none ${
                                    isLight
                                      ? 'border-[#E2E8F0] bg-white text-[#1E293B]'
                                      : 'border-white/14 bg-[#0D172B] text-slate-200'
                                  }`}
                                  style={{
                                    fontSize: '3.2cqw',
                                    paddingLeft: '3.0cqw',
                                    paddingRight: '3.0cqw',
                                    paddingTop: '0.95cqh',
                                    paddingBottom: '0.95cqh',
                                  }}
                                >
                                  {item.name}
                                </span>
                              );
                            })}
                            {activeSkills.length > 4 && (
                              <span
                                className={`theme-preserve rounded-full border font-bold leading-none ${
                                  isLight
                                    ? 'border-[#E2E8F0] bg-[#F8FAFC] text-[#475569]'
                                    : 'border-white/14 bg-white/10 text-slate-200'
                                }`}
                                style={{
                                  fontSize: '3.2cqw',
                                  paddingLeft: '2.6cqw',
                                  paddingRight: '2.6cqw',
                                  paddingTop: '0.95cqh',
                                  paddingBottom: '0.95cqh',
                                }}
                              >
                                +{activeSkills.length - 4}
                              </span>
                            )}
                          </div>

                          {/* Solid CTA Pill (flex wrapper prevents inline baseline strut below Buka) */}
                          <div className="flex" style={{ paddingTop: '0.2cqh' }}>
                            <Link
                              href="/projects"
                              className={`inline-flex items-center justify-center rounded-full text-white font-bold leading-none transition-colors ${
                                isLight
                                  ? 'bg-[#111827] hover:bg-[#1F2937] shadow-[0_6px_14px_-6px_rgba(17,24,39,0.5)]'
                                  : 'bg-[#2563EB] hover:bg-[#3B82F6] shadow-[0_6px_14px_-4px_rgba(37,99,235,0.55)]'
                              }`}
                              style={{
                                fontSize: '3.95cqw',
                                paddingLeft: '6.8cqw',
                                paddingRight: '6.8cqw',
                                paddingTop: '1.55cqh',
                                paddingBottom: '1.55cqh',
                              }}
                            >
                              Buka
                            </Link>
                          </div>
                        </div>

                        {/* 5. Section Heading + 6. Two Project Cards Comfortably Spaced & Flush Above Bottom Nav */}
                        <div className="flex flex-col flex-1 justify-end" style={{ gap: '2.05cqh', paddingTop: '2.5cqh' }}>
                          <h4
                            className={`font-bold tracking-tight text-left leading-none ${
                              isLight ? 'text-[#0F172A]' : 'text-white'
                            }`}
                            style={{ fontSize: '4.7cqw', paddingLeft: '0.6cqw' }}
                          >
                            Proyek &amp; Milestone Aktif
                          </h4>

                          {/* Card 1: Bio-Informatics AI */}
                          <div
                            className={`theme-preserve rounded-[4.5cqw] border ${
                              isLight
                                ? 'border-[#E2E8F0] bg-white shadow-[0_2px_8px_-4px_rgba(15,23,42,0.06)]'
                                : 'border-white/10 bg-[#131F36]'
                            }`}
                            style={{
                              paddingLeft: '4.4cqw',
                              paddingRight: '4.4cqw',
                              paddingTop: '2.5cqh',
                              paddingBottom: '2.5cqh',
                            }}
                          >
                            <div className="flex items-center justify-between gap-1">
                              <span
                                className={`font-bold truncate leading-tight ${
                                  isLight ? 'text-[#0F172A]' : 'text-white'
                                }`}
                                style={{ fontSize: '4.35cqw' }}
                              >
                                Bio-Informatics AI
                              </span>
                              <span
                                className={`inline-flex items-center font-semibold shrink-0 leading-none ${
                                  isLight ? 'text-[#334155]' : 'text-slate-300'
                                }`}
                                style={{ gap: '1.2cqw', fontSize: '3.55cqw' }}
                              >
                                <Calendar
                                  className={isLight ? 'text-[#475569]' : 'text-slate-400'}
                                  style={{ width: '3.65cqw', height: '3.65cqw' }}
                                />
                                <span>14 Hari</span>
                              </span>
                            </div>
                            <p
                              className={`truncate leading-tight ${
                                isLight ? 'text-[#64748B]' : 'text-slate-400'
                              }`}
                              style={{ fontSize: '3.5cqw', marginTop: '0.9cqh' }}
                            >
                              Bank Mandiri Digital Lab • Capstone
                            </p>
                          </div>

                          {/* Card 2: Smart Campus Vision (Sits flush right above Bottom Nav border!) */}
                          <div
                            className={`theme-preserve rounded-t-[4.5cqw] border border-b-0 flex items-center justify-between gap-1 ${
                              isLight
                                ? 'border-[#E2E8F0] bg-white shadow-[0_2px_8px_-4px_rgba(15,23,42,0.05)]'
                                : 'border-white/10 bg-[#131F36]'
                            }`}
                            style={{
                              paddingLeft: '4.4cqw',
                              paddingRight: '4.4cqw',
                              paddingTop: '2.35cqh',
                              paddingBottom: '2.35cqh',
                            }}
                          >
                            <span
                              className={`font-bold truncate leading-tight ${
                                isLight ? 'text-[#0F172A]' : 'text-white'
                              }`}
                              style={{ fontSize: '4.25cqw' }}
                            >
                              Smart Campus Vision
                            </span>
                            <span
                              className={`font-semibold shrink-0 leading-tight ${
                                isLight ? 'text-[#2563EB]' : 'text-[#60A5FA]'
                              }`}
                              style={{ fontSize: '3.65cqw' }}
                            >
                              {secondaryMatch}% Cocok
                            </span>
                          </div>
                        </div>
                      </>
                    )}

                    {activeMobileTab === 'proyek' && (
                      <div className="flex flex-col" style={{ gap: '1.8cqh', paddingTop: '0.6cqh' }}>
                        <p className={`font-bold ${isLight ? 'text-[#0F172A]' : 'text-white'}`} style={{ fontSize: '4.5cqw' }}>
                          Katalog Proyek AI
                        </p>
                        {[
                          { title: 'Fintech AI Risk & Analytics', org: 'Bank Mandiri Digital Lab', pct: matchScore },
                          { title: 'Smart Campus Vision', org: 'Telkom Digital Lab', pct: secondaryMatch },
                          { title: 'Autonomous Cloud Ops', org: 'GoTo Engineering', pct: Number(Math.max(58, matchScore - 8.2).toFixed(1)) },
                        ].map((proj) => (
                          <div
                            key={proj.title}
                            className={`theme-preserve rounded-[4.5cqw] border flex items-center justify-between gap-2 ${
                              isLight ? 'border-[#E2E8F0] bg-white' : 'border-white/10 bg-[#131F36]'
                            }`}
                            style={{ padding: '3.8cqw' }}
                          >
                            <div className="min-w-0">
                              <p className={`font-bold truncate ${isLight ? 'text-[#0F172A]' : 'text-white'}`} style={{ fontSize: '4.1cqw' }}>
                                {proj.title}
                              </p>
                              <p className={`truncate ${isLight ? 'text-[#64748B]' : 'text-slate-400'}`} style={{ fontSize: '3.3cqw', marginTop: '0.4cqh' }}>
                                {proj.org}
                              </p>
                            </div>
                            <span
                              className={`rounded-full font-bold shrink-0 ${
                                isLight ? 'bg-[#EFF6FF] text-[#2563EB]' : 'bg-[#2563EB]/25 text-[#60A5FA]'
                              }`}
                              style={{ fontSize: '3.3cqw', padding: '0.7cqh 2.8cqw' }}
                            >
                              {proj.pct}%
                            </span>
                          </div>
                        ))}
                      </div>
                    )}

                    {activeMobileTab === 'komunitas' && (
                      <div className="flex flex-col" style={{ gap: '1.8cqh', paddingTop: '0.6cqh' }}>
                        <p className={`font-bold ${isLight ? 'text-[#0F172A]' : 'text-white'}`} style={{ fontSize: '4.5cqw' }}>
                          Komunitas &amp; Squad Kampus
                        </p>
                        {[
                          { name: 'AI Research Guild', info: '420 Mahasiswa • Aktif' },
                          { name: 'Full-Stack Capstone ID', info: '1.2K Anggota • 18 Tim' },
                          { name: 'Data & Vision Lab', info: '310 Anggota • Open Sprint' },
                        ].map((comm) => (
                          <div
                            key={comm.name}
                            className={`theme-preserve rounded-[4.5cqw] border flex items-center justify-between gap-2 ${
                              isLight ? 'border-[#E2E8F0] bg-white' : 'border-white/10 bg-[#131F36]'
                            }`}
                            style={{ padding: '3.8cqw' }}
                          >
                            <div className="min-w-0">
                              <p className={`font-bold truncate ${isLight ? 'text-[#0F172A]' : 'text-white'}`} style={{ fontSize: '4.1cqw' }}>
                                {comm.name}
                              </p>
                              <p className={`truncate ${isLight ? 'text-[#64748B]' : 'text-slate-400'}`} style={{ fontSize: '3.3cqw', marginTop: '0.4cqh' }}>
                                {comm.info}
                              </p>
                            </div>
                            <span className="rounded-full bg-emerald-500 shrink-0" style={{ width: '2.5cqw', height: '2.5cqw' }} />
                          </div>
                        ))}
                      </div>
                    )}

                    {activeMobileTab === 'profil' && (
                      <div className="flex flex-col" style={{ gap: '2cqh', paddingTop: '0.6cqh' }}>
                        <div
                          className={`theme-preserve rounded-[4.8cqw] border flex flex-col ${
                            isLight ? 'border-[#E2E8F0] bg-white' : 'border-white/10 bg-[#131F36]'
                          }`}
                          style={{ padding: '4.4cqw', gap: '1.4cqh' }}
                        >
                          <div className="flex items-center justify-between gap-1">
                            <span className={`font-bold ${isLight ? 'text-[#0F172A]' : 'text-white'}`} style={{ fontSize: '4.5cqw' }}>
                              Rizky Pratama
                            </span>
                            <span
                              className={`inline-flex items-center gap-1 font-bold rounded-full ${
                                isLight ? 'text-emerald-700 bg-emerald-50' : 'text-emerald-300 bg-emerald-500/20'
                              }`}
                              style={{ fontSize: '3.1cqw', padding: '0.5cqh 2.4cqw' }}
                            >
                              <CheckCircle2 style={{ width: '3.2cqw', height: '3.2cqw' }} />
                              GitHub Sync
                            </span>
                          </div>
                          <p className={isLight ? 'text-[#64748B]' : 'text-slate-400'} style={{ fontSize: '3.5cqw' }}>
                            NIM 23051104 • 18 Repositori Aktif
                          </p>
                          <div className="flex flex-wrap" style={{ gap: '1.6cqw' }}>
                            {activeSkills.slice(0, 4).map((sId) => {
                              const item = INITIAL_SKILLS.find((s) => s.id === sId);
                              if (!item) return null;
                              return (
                                <span
                                  key={item.id}
                                  className={`theme-preserve rounded-full border font-semibold ${
                                    isLight
                                      ? 'border-[#E2E8F0] bg-[#F8FAFC] text-[#1E293B]'
                                      : 'border-white/14 bg-[#0D172B] text-slate-200'
                                  }`}
                                  style={{ fontSize: '3.1cqw', padding: '0.65cqh 2.6cqw' }}
                                >
                                  {item.name}
                                </span>
                              );
                            })}
                          </div>
                        </div>
                        <Link
                          href="/auth"
                          className={`w-full inline-flex items-center justify-center rounded-full text-white font-bold ${
                            isLight ? 'bg-[#111827]' : 'bg-[#2563EB]'
                          }`}
                          style={{ fontSize: '3.9cqw', padding: '1.6cqh 4cqw' }}
                        >
                          Buka Dasbor Lengkap
                        </Link>
                      </div>
                    )}
                  </div>

                  {/* 7. Bottom Navigation Bar (mt-auto + Generous Horizontal & Bottom Safe Padding) */}
                  <nav
                    aria-label="Navigasi Pratinjau Aplikasi Mobile"
                    className={`theme-preserve mt-auto w-full border-t grid grid-cols-4 items-center shrink-0 ${
                      isLight ? 'bg-white border-[#E2E8F0]' : 'bg-[#0D1629] border-white/10'
                    }`}
                    style={{
                      backgroundColor: isLight ? '#FFFFFF' : '#0D1629',
                      paddingLeft: '7.5cqw',
                      paddingRight: '7.5cqw',
                      paddingTop: '1.45cqh',
                      paddingBottom: '3.5cqh',
                    }}
                  >
                    {(
                      [
                        { id: 'beranda', label: 'Beranda', icon: Home },
                        { id: 'proyek', label: 'Proyek', icon: Folder },
                        { id: 'komunitas', label: 'Komunitas', icon: Users },
                        { id: 'profil', label: 'Profil', icon: User },
                      ] as const
                    ).map((tab) => {
                      const Icon = tab.icon;
                      const isActive = activeMobileTab === tab.id;
                      const activeColor = isLight ? '#2563EB' : '#60A5FA';
                      return (
                        <button
                          key={tab.id}
                          type="button"
                          onClick={() => setActiveMobileTab(tab.id)}
                          className={`flex flex-col items-center justify-center cursor-pointer transition-colors ${
                            isActive
                              ? isLight
                                ? 'text-[#2563EB]'
                                : 'text-[#60A5FA]'
                              : isLight
                              ? 'text-[#475569] hover:text-[#0F172A]'
                              : 'text-slate-400 hover:text-white'
                          }`}
                          style={{ gap: '0.55cqh' }}
                        >
                          <Icon
                            style={{ width: '5.5cqw', height: '5.5cqw' }}
                            strokeWidth={isActive ? 2.2 : 1.7}
                            fill={isActive && tab.id === 'beranda' ? activeColor : 'none'}
                          />
                          <span
                            className={`leading-none ${
                              isActive
                                ? isLight
                                  ? 'font-bold text-[#2563EB]'
                                  : 'font-bold text-[#60A5FA]'
                                : isLight
                                ? 'font-medium text-[#334155]'
                                : 'font-medium text-slate-400'
                            }`}
                            style={{ fontSize: '3.05cqw' }}
                          >
                            {tab.label}
                          </span>
                        </button>
                      );
                    })}
                  </nav>
                </div>

                {/* ==================================================================
                    LAYER 2 (z-20): Authentic Real Hand & Black iPhone Frame Overlay
                ================================================================== */}
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img
                  src="/images/hand-phone-frame.webp"
                  alt="Tangan memegang smartphone menampilkan dashboard mobile ProjectMatch AI"
                  className={`relative z-20 w-full h-full object-contain pointer-events-none select-none filter transition-all duration-300 ${
                    isLight
                      ? 'saturate-[0.92] brightness-[1.03] contrast-[0.98] drop-shadow-[0_22px_38px_rgba(15,23,42,0.11)]'
                      : 'saturate-[0.90] brightness-[0.92] contrast-[1.04] drop-shadow-[0_26px_48px_rgba(2,6,23,0.72)]'
                  }`}
                  draggable={false}
                />
              </div>

              {/* ==================================================================
                  LAYER 3 (z-30): 3 Exact Liquid Glass Floating Badges
                                  + 4 Minimalist Burst-Line SVG Doodles
              ================================================================== */}

              {/* Floating Badge 1 — Top-Left Pill: "92.4% Match Score" (Clear of left bezel curve, z-30) */}
              <motion.div
                initial={prefersReduced ? false : { opacity: 0, x: -14 }}
                animate={{ opacity: 1, x: 0 }}
                transition={{ duration: 0.6, delay: 0.28, ease: [0.16, 1, 0.3, 1] }}
                className="hidden sm:block absolute right-[88.0%] top-[14.2%] z-30"
              >
                <div className="liquid-glass animate-hero-badge-a rounded-full px-4 py-2 whitespace-nowrap">
                  <span className={`text-[12.5px] lg:text-[13.5px] font-bold ${isLight ? 'text-[#0F172A]' : 'text-white'}`}>
                    {matchScore}%
                  </span>{' '}
                  <span className={`text-[12.5px] lg:text-[13.5px] font-medium ${isLight ? 'text-[#334155]' : 'text-slate-300'}`}>
                    Match Score
                  </span>
                </div>
              </motion.div>

              {/* Floating Badge 2 — Top-Right Card: "15.400+ Talenta" + 5 Overlapping Avatars + 4.9 + "42 Kampus Indonesia" */}
              <motion.div
                initial={prefersReduced ? false : { opacity: 0, x: 14 }}
                animate={{ opacity: 1, x: 0 }}
                transition={{ duration: 0.6, delay: 0.36, ease: [0.16, 1, 0.3, 1] }}
                className="hidden sm:block absolute left-[64.5%] top-[11.5%] z-30"
              >
                <div className="relative animate-hero-badge-b">
                  {/* Doodle 2: Far Top-Right Outside Card "15.400+ Talenta" (3 Short Burst Lines) */}
                  <svg
                    className="absolute -top-6 -right-5 w-8 h-8 pointer-events-none animate-hero-doodle"
                    style={{ animationDelay: '0.6s' }}
                    viewBox="0 0 36 36"
                    fill="none"
                    aria-hidden="true"
                  >
                    <path d="M8 22 L11 11" stroke={isLight ? '#0F172A' : '#E2E8F0'} strokeWidth="2.5" strokeLinecap="round" />
                    <path d="M14 24 L25 13" stroke={isLight ? '#0F172A' : '#38BDF8'} strokeWidth="2.5" strokeLinecap="round" />
                    <path d="M18 28 L29 24" stroke={isLight ? '#0F172A' : '#E2E8F0'} strokeWidth="2.5" strokeLinecap="round" />
                  </svg>

                  <div className="liquid-glass rounded-2xl px-4 py-3 w-max">
                    {/* Row 1 */}
                    <p className={`text-[14.5px] lg:text-[15.5px] font-bold tracking-tight leading-tight whitespace-nowrap ${isLight ? 'text-[#0F172A]' : 'text-white'}`}>
                      15.400+ Talenta
                    </p>

                    {/* Row 2: 5 Overlapping Avatars + Amber Star + 4.9 */}
                    <div className="flex items-center gap-2.5 mt-1.5">
                      <div className="flex items-center -space-x-2">
                        {TALENT_AVATARS.map((av) => (
                          <span
                            key={av.id}
                            className={`w-7 h-7 rounded-full ring-2 overflow-hidden inline-flex items-center justify-center shrink-0 ${
                              isLight ? 'ring-white' : 'ring-[#1E293B]'
                            }`}
                            style={{ backgroundColor: av.bg }}
                          >
                            <svg viewBox="0 0 28 28" className="w-full h-full" aria-hidden="true">
                              {/* Shoulders */}
                              <ellipse cx="14" cy="27" rx="9" ry="7" fill={av.shirt} />
                              {/* Back Hair for long hair */}
                              {av.longHair && (
                                <path d="M7 12 C7 6, 21 6, 21 12 L22 22 L6 22 Z" fill={av.hair} />
                              )}
                              {/* Neck */}
                              <rect x="11.8" y="16" width="4.4" height="4" rx="2" fill={av.skin} />
                              {/* Head */}
                              <circle cx="14" cy="12.2" r="5.3" fill={av.skin} />
                              {/* Top Hair */}
                              <path
                                d={
                                  av.longHair
                                    ? 'M8.5 11.5 C8.5 6.8, 19.5 6.8, 19.5 11.5 C17.5 9.2, 11.5 9.2, 8.5 11.5 Z'
                                    : 'M8.7 11.2 C8.7 6.5, 19.3 6.5, 19.3 11.2 C17.5 8.8, 10.5 8.8, 8.7 11.2 Z'
                                }
                                fill={av.hair}
                              />
                              {/* Subtle eyes & smile */}
                              <circle cx="12.2" cy="12.2" r="0.6" fill="#1E293B" />
                              <circle cx="15.8" cy="12.2" r="0.6" fill="#1E293B" />
                              <path d="M12.5 14.5 Q14 15.6 15.5 14.5" stroke="#9A614A" strokeWidth="0.7" fill="none" strokeLinecap="round" />
                            </svg>
                          </span>
                        ))}
                      </div>
                      <span className="inline-flex items-center gap-1 whitespace-nowrap">
                        <Star className="w-3.5 h-3.5 fill-[#F59E0B] text-[#F59E0B]" />
                        <span className={`text-[13px] font-bold ${isLight ? 'text-[#0F172A]' : 'text-white'}`}>4.9</span>
                      </span>
                    </div>

                    {/* Row 3 */}
                    <p className={`text-[11px] font-medium mt-1.5 whitespace-nowrap ${isLight ? 'text-[#64748B]' : 'text-slate-300'}`}>
                      42 Kampus Indonesia
                    </p>
                  </div>
                </div>
              </motion.div>

              {/* Floating Badge 3 — Mid-Left Card: "18 / Repo GitHub Sync" (Cleanly outside left fingers!) */}
              <motion.div
                initial={prefersReduced ? false : { opacity: 0, x: -14 }}
                animate={{ opacity: 1, x: 0 }}
                transition={{ duration: 0.6, delay: 0.44, ease: [0.16, 1, 0.3, 1] }}
                className="hidden sm:block absolute right-[98%] top-[44%] z-30"
              >
                <div className="relative animate-hero-badge-c">
                  {/* Doodle 3: Top-Left Outside Card "18 Repo GitHub Sync" (2 Short Diagonal Burst Lines) */}
                  <svg
                    className="absolute -top-6 -left-5 w-7 h-7 pointer-events-none animate-hero-doodle"
                    style={{ animationDelay: '0.3s' }}
                    viewBox="0 0 32 32"
                    fill="none"
                    aria-hidden="true"
                  >
                    <path d="M21 20 L14 10" stroke={isLight ? '#2563EB' : '#38BDF8'} strokeWidth="2.5" strokeLinecap="round" />
                    <path d="M16 24 L7 19" stroke={isLight ? '#2563EB' : '#E2E8F0'} strokeWidth="2.5" strokeLinecap="round" />
                  </svg>

                  <div className="liquid-glass rounded-2xl px-4 py-3">
                    <p className={`text-[15px] lg:text-[16px] font-bold leading-tight ${isLight ? 'text-[#0F172A]' : 'text-white'}`}>
                      18
                    </p>
                    <p className={`text-[11px] font-medium whitespace-nowrap mt-0.5 ${isLight ? 'text-[#64748B]' : 'text-slate-300'}`}>
                      Repo GitHub Sync
                    </p>
                  </div>
                </div>
              </motion.div>

              {/* Doodle 1: Top-Right Near Upper-Right Phone Bezel Corner (3 Short Curved Burst Lines) */}
              <svg
                className="hidden sm:block absolute left-[68.5%] -top-[3.5%] w-10 h-10 z-30 pointer-events-none animate-hero-doodle"
                viewBox="0 0 44 44"
                fill="none"
                aria-hidden="true"
              >
                <path d="M10 24 C10 18, 12 12, 14 7" stroke={isLight ? '#2563EB' : '#38BDF8'} strokeWidth="2.5" strokeLinecap="round" />
                <path d="M16 28 C21 21, 27 16, 35 12" stroke={isLight ? '#0F172A' : '#E2E8F0'} strokeWidth="2.5" strokeLinecap="round" />
                <path d="M20 33 C25 32, 30 31, 35 31" stroke={isLight ? '#2563EB' : '#60A5FA'} strokeWidth="2.5" strokeLinecap="round" />
              </svg>

              {/* Doodle 4: Bottom-Left Outside Lower-Left Corner of Phone (3 Short Curved Burst Lines) */}
              <svg
                className="hidden sm:block absolute left-[1%] top-[71.5%] w-10 h-10 z-30 pointer-events-none animate-hero-doodle"
                style={{ animationDelay: '1.1s' }}
                viewBox="0 0 44 44"
                fill="none"
                aria-hidden="true"
              >
                <path d="M27 10 C22 10, 17 11, 12 12" stroke={isLight ? '#2563EB' : '#38BDF8'} strokeWidth="2.5" strokeLinecap="round" />
                <path d="M29 17 C23 23, 17 28, 9 32" stroke={isLight ? '#0F172A' : '#E2E8F0'} strokeWidth="2.5" strokeLinecap="round" />
                <path d="M34 23 C33 28, 31 33, 29 37" stroke={isLight ? '#2563EB' : '#60A5FA'} strokeWidth="2.5" strokeLinecap="round" />
              </svg>
            </motion.div>
          </div>
        </div>
      </div>
    </section>
  );
}
