'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/lib/auth-context';
import BrandHeaderLink from '@/components/BrandLogo';
import InteractiveBackground from '@/components/landing/InteractiveBackground';
import DraggableHeroSection from '@/components/landing/DraggableHeroSection';
import TactileFeatureCards from '@/components/landing/TactileFeatureCards';
import ComparisonSliderSection from '@/components/landing/ComparisonSliderSection';
import { ThemeSwitcher } from '@/components/ui/apple-liquid-glass-switcher';
import { useTheme } from '@/lib/theme-context';
import { GithubIcon } from '@/components/icons/GithubIcon';
import { motion, AnimatePresence, useReducedMotion } from 'framer-motion';
import {
  ArrowLeft,
  ArrowRight,
  ChevronDown,
  Search,
  Star,
  Menu,
  X,
  LayoutDashboard,
  LogOut,
  Users,
  Code2,
  Cpu,
  Briefcase,
  Sparkles,
  CheckCircle2,
  MapPin,
  Clock,
  Layers,
} from 'lucide-react';

interface ScrollRevealProps {
  children: React.ReactNode;
  className?: string;
  delay?: number;
  duration?: number;
  direction?: 'up' | 'down' | 'left' | 'right' | 'none';
  distance?: number;
  amount?: number;
}

export function ScrollReveal({
  children,
  className = '',
  delay = 0,
  duration = 0.6,
  direction = 'up',
  distance = 28,
  amount = 0.15,
}: ScrollRevealProps) {
  const prefersReduced = useReducedMotion();

  if (prefersReduced) {
    return <div className={className}>{children}</div>;
  }

  const offset =
    direction === 'up'
      ? { y: distance, x: 0 }
      : direction === 'down'
      ? { y: -distance, x: 0 }
      : direction === 'left'
      ? { x: distance, y: 0 }
      : direction === 'right'
      ? { x: -distance, y: 0 }
      : { x: 0, y: 0 };

  return (
    <motion.div
      initial={{ opacity: 0, x: offset.x, y: offset.y }}
      whileInView={{ opacity: 1, x: 0, y: 0 }}
      viewport={{ once: true, amount }}
      transition={{ duration, delay, ease: [0.16, 1, 0.3, 1] }}
      className={className}
    >
      {children}
    </motion.div>
  );
}

const TESTIMONIALS = [
  {
    id: 1,
    quote:
      'ProjectMatch AI mempertemukan tim kami dengan proyek pipeline machine learning fintech dalam 18 jam. Pengalaman produksi dan bimbingan mentornya luar biasa.',
    name: 'Sarah Althea',
    role: 'Fullstack ML Fellow • ITB',
    initials: 'SA',
    accent: 'bg-[#0B57D0]',
    rating: 5,
  },
  {
    id: 2,
    quote:
      'Sebagai sponsor laboratorium industri, sebelumnya kami menghabiskan berminggu-minggu menyaring CV. Kini repositori kandidat langsung terverifikasi presisi.',
    name: 'Dr. Hendra Gunawan',
    role: 'VP Riset AI • BioInformatika Nusantara',
    initials: 'HG',
    accent: 'bg-[#111827]',
    rating: 5,
  },
  {
    id: 3,
    quote:
      'Fitur formasi tim memasangkan saya dengan rekan backend dan desainer yang melengkapi keahlian PyTorch saya hingga sistem berhasil rilis ke produksi.',
    name: 'Raden Satria',
    role: 'Spesialis Sistem AI • UNS',
    initials: 'RS',
    accent: 'bg-[#0284C7]',
    rating: 5,
  },
  {
    id: 4,
    quote:
      'Radar kompetensi 5 dimensi sangat membantu saya melihat celah skill yang perlu ditingkatkan sebelum melamar proyek capstone bersama mitra industri.',
    name: 'Nabila Putri Azzahra',
    role: 'Frontend Engineer • UNS',
    initials: 'NP',
    accent: 'bg-[#F97316]',
    rating: 5,
  },
];

const ACTIVE_MATCH_STREAMS = [
  {
    id: 'ms-1',
    code: 'BM',
    title: 'Fintech AI Risk Engine',
    meta: 'Bank Mandiri Digital Lab • Tahap: Code Review',
    score: '98.4% Cocok',
    highlight: true,
  },
  {
    id: 'ms-2',
    code: 'BF',
    title: 'Deep Bio-Informatics Pipeline',
    meta: 'BioFarma Riset • Tahap: Jadwal Wawancara',
    score: '94.2% Cocok',
    highlight: false,
  },
  {
    id: 'ms-3',
    code: 'TL',
    title: 'Smart Campus IoT Telemetry Hub',
    meta: 'Telkom Digital Lab • Tahap: Verifikasi Repositori',
    score: '91.6% Cocok',
    highlight: false,
  },
];

const FAQ_ITEMS = [
  {
    question: 'Apa itu ProjectMatch AI?',
    answer:
      'ProjectMatch AI adalah platform pencocokan semantik berbasis kecerdasan buatan yang menghubungkan mahasiswa bertalenta dengan proyek riset dan lowongan industri terverifikasi berdasarkan rekam jejak kode nyata di GitHub.',
  },
  {
    question: 'Bagaimana cara kerja AI Matching?',
    answer:
      'Mesin AI membaca repositori publik GitHub Anda, mengekstrak kompetensi teknis ke dalam profil vektor 5 dimensi, lalu menghitung skor kemiripan matematis (cosine similarity) terhadap persyaratan proyek mitra secara transparan.',
  },
  {
    question: 'Bagaimana cara sinkronisasi GitHub?',
    answer:
      'Cukup daftar akun mahasiswa dengan username GitHub publik Anda, lalu buka tab Tautkan Akun GitHub di dasbor. Sistem akan menarik daftar repositori dan memperbarui radar kompetensi secara otomatis.',
  },
  {
    question: 'Apakah gratis untuk mahasiswa?',
    answer:
      'Ya, 100% gratis untuk seluruh mahasiswa kampus terverifikasi tanpa biaya langganan ataupun kartu kredit.',
  },
];

export default function RootHomePage() {
  const router = useRouter();
  const prefersReduced = useReducedMotion();
  const { user, logout } = useAuth();
  const { theme, setTheme } = useTheme();

  const [testimonialOffset, setTestimonialOffset] = useState(0);
  const [squadSize, setSquadSize] = useState(4);
  const [newsletterEmail, setNewsletterEmail] = useState('');
  const [newsletterSubscribed, setNewsletterSubscribed] = useState(false);
  const [userDropdownOpen, setUserDropdownOpen] = useState(false);
  const [mobileNavOpen, setMobileNavOpen] = useState(false);
  const [openFaqIndex, setOpenFaqIndex] = useState<number | null>(0);
  const [discoveryCategory, setDiscoveryCategory] = useState('AI & Machine Learning');
  const [discoveryTimeline, setDiscoveryTimeline] = useState('1–3 Bulan Sprint');

  const isLight = theme === 'light';

  const handleNewsletterSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (newsletterEmail.trim()) {
      setNewsletterSubscribed(true);
      setTimeout(() => {
        setNewsletterSubscribed(false);
        setNewsletterEmail('');
      }, 4000);
    }
  };

  const handleDiscoverySearch = (e: React.FormEvent) => {
    e.preventDefault();
    const params = new URLSearchParams();
    if (discoveryCategory) params.set('category', discoveryCategory);
    router.push(`/projects?${params.toString()}`);
  };

  const visibleTestimonials = [0, 1, 2].map(
    (step) => TESTIMONIALS[(testimonialOffset + step) % TESTIMONIALS.length]!
  );

  const displayName = user?.name || user?.full_name || user?.email?.split('@')[0] || 'Pengguna';
  const dashboardUrl = user?.role === 'admin' ? '/admin' : '/dashboard';

  const navItems = [
    { label: 'Beranda', href: '#hero' },
    { label: 'Fitur', href: '#ai-matching' },
    { label: 'Proyek', href: '/projects', isRoute: true },
    { label: 'Komunitas', href: '#community' },
    { label: 'FAQ', href: '#faq' },
  ];

  return (
    <div
      data-theme={theme}
      className={`min-h-screen antialiased relative overflow-x-hidden transition-colors duration-300 ${
        isLight
          ? 'bg-white text-[#0F172A] selection:bg-[#DBEAFE] selection:text-[#0B57D0]'
          : theme === 'dark'
          ? 'bg-[#090E1A] text-white selection:bg-[#0B57D0] selection:text-white'
          : 'bg-[#0D172E] text-slate-100 selection:bg-[#0B57D0] selection:text-white'
      }`}
    >
      {/* 1. Subtle Ambient Background */}
      <InteractiveBackground />

      {/* 2. Floating Pill Navbar — Crystal-Clear Liquid Glass */}
      <header className="fixed top-0 left-0 right-0 z-50 px-4 sm:px-6 lg:px-8 pt-4 pointer-events-none">
        <div
          className={`max-w-7xl mx-auto h-16 rounded-full px-4 sm:px-6 flex items-center justify-between border pointer-events-auto backdrop-blur-xl transition-all duration-300 ${
            isLight
              ? 'bg-white/75 border-white/85 ring-1 ring-inset ring-white/80 shadow-[0_8px_32px_rgba(11,87,208,0.08)] text-[#0F172A]'
              : theme === 'dark'
              ? 'bg-[#0F172A]/80 border-white/15 shadow-[0_12px_32px_rgba(2,6,23,0.45)] text-white'
              : 'bg-[#12203F]/80 border-blue-400/25 shadow-[0_12px_32px_rgba(6,14,36,0.45)] text-slate-50'
          }`}
        >
          {/* Brand Logo */}
          <BrandHeaderLink href="/" variant={isLight ? 'light' : 'dark'} size="md" />

          {/* Center Navigation */}
          <nav className="hidden lg:flex items-center gap-1">
            {navItems.map((item) =>
              item.isRoute ? (
                <Link
                  key={item.label}
                  href={item.href}
                  className={`px-4 py-2 rounded-full text-xs font-semibold transition-colors ${
                    isLight
                      ? 'text-slate-600 hover:text-[#0B57D0] hover:bg-[#EFF6FF]'
                      : 'text-slate-300 hover:text-white hover:bg-white/10'
                  }`}
                >
                  {item.label}
                </Link>
              ) : (
                <a
                  key={item.label}
                  href={item.href}
                  className={`px-4 py-2 rounded-full text-xs font-semibold transition-colors ${
                    isLight
                      ? 'text-slate-600 hover:text-[#0B57D0] hover:bg-[#EFF6FF]'
                      : 'text-slate-300 hover:text-white hover:bg-white/10'
                  }`}
                >
                  {item.label}
                </a>
              )
            )}
          </nav>

          {/* Right Actions: Theme Switcher + Solid Black Masuk & Outline Daftar */}
          <div className="flex items-center gap-2 sm:gap-2.5">
            <div className="hidden sm:flex items-center">
              <ThemeSwitcher value={theme} onValueChange={setTheme} />
            </div>

            {user ? (
              <div className="relative flex items-center gap-2">
                <Link
                  href={dashboardUrl}
                  className={`hidden sm:inline-flex items-center gap-1.5 px-4 py-2 rounded-full text-xs font-bold transition-colors ${
                    isLight
                      ? 'text-[#0B57D0] bg-[#EFF6FF] hover:bg-[#DBEAFE]'
                      : 'text-sky-300 bg-white/10 hover:bg-white/15'
                  }`}
                >
                  <LayoutDashboard className="w-3.5 h-3.5" />
                  <span>Dasbor</span>
                </Link>

                <button
                  type="button"
                  onClick={() => setUserDropdownOpen(!userDropdownOpen)}
                  className={`inline-flex items-center gap-2 px-4 py-2 rounded-full text-xs font-bold shadow-xs transition-all cursor-pointer ${
                    isLight
                      ? 'bg-[#111827] hover:bg-[#1F2937] text-white'
                      : 'bg-[#2563EB] hover:bg-[#3B82F6] text-white shadow-[0_6px_16px_-4px_rgba(37,99,235,0.5)]'
                  }`}
                  aria-label="Menu Akun Pengguna"
                >
                  <span>{displayName.split(' ')[0]}</span>
                  <ChevronDown className="w-3.5 h-3.5 opacity-80" />
                </button>

                {userDropdownOpen && (
                  <div
                    className={`absolute right-0 top-12 w-64 rounded-3xl p-4 border z-50 backdrop-blur-xl shadow-[0_20px_50px_rgba(11,87,208,0.14)] ${
                      isLight
                        ? 'bg-white/95 border-slate-200 text-slate-900'
                        : 'bg-[#0F172A]/95 border-white/15 text-white'
                    }`}
                  >
                    <div className={`pb-3 mb-2 border-b ${isLight ? 'border-slate-100' : 'border-white/10'}`}>
                      <p className="text-xs font-extrabold truncate">{displayName}</p>
                      <p className="text-[11px] text-slate-500 truncate">{user.email}</p>
                      <span className="inline-block mt-1.5 text-[10px] uppercase tracking-wider font-bold px-2.5 py-0.5 rounded-full bg-[#EFF6FF] text-[#0B57D0]">
                        {user.role}
                      </span>
                    </div>
                    <Link
                      href={dashboardUrl}
                      onClick={() => setUserDropdownOpen(false)}
                      className={`flex items-center gap-2 px-3 py-2 rounded-xl text-xs font-bold transition-colors ${
                        isLight ? 'hover:bg-[#EFF6FF] text-slate-800' : 'hover:bg-white/10 text-white'
                      }`}
                    >
                      <LayoutDashboard className="w-3.5 h-3.5 text-[#0B57D0]" />
                      <span>Buka Dasbor</span>
                    </Link>
                    <button
                      type="button"
                      onClick={() => {
                        logout();
                        setUserDropdownOpen(false);
                      }}
                      className="w-full flex items-center gap-2 px-3 py-2 rounded-xl text-xs font-bold text-rose-600 hover:bg-rose-50 transition-colors mt-1 cursor-pointer"
                    >
                      <LogOut className="w-3.5 h-3.5" />
                      <span>Keluar</span>
                    </button>
                  </div>
                )}
              </div>
            ) : (
              <div className="flex items-center gap-2">
                <Link
                  href="/auth"
                  className={`px-5 py-2.5 rounded-full text-xs font-bold shadow-xs transition-all ${
                    isLight
                      ? 'bg-[#111827] hover:bg-[#1F2937] text-white'
                      : 'bg-[#2563EB] hover:bg-[#3B82F6] text-white shadow-[0_6px_18px_-4px_rgba(37,99,235,0.5)]'
                  }`}
                >
                  Masuk
                </Link>
                <Link
                  href="/auth?register=true"
                  className={`hidden sm:inline-flex px-5 py-2.5 rounded-full text-xs font-bold border transition-all ${
                    isLight
                      ? 'bg-white text-[#0F172A] border-slate-200 hover:border-[#0B57D0] hover:text-[#0B57D0]'
                      : 'bg-white/10 text-white border-white/20 hover:bg-white/15'
                  }`}
                >
                  Daftar
                </Link>
              </div>
            )}

            {/* Mobile Hamburger */}
            <button
              type="button"
              onClick={() => setMobileNavOpen(!mobileNavOpen)}
              className={`lg:hidden p-2 rounded-full transition-colors cursor-pointer ${
                isLight ? 'text-slate-700 hover:bg-slate-100' : 'text-white hover:bg-white/10'
              }`}
              aria-label="Toggle Menu"
            >
              {mobileNavOpen ? <X className="w-5 h-5" /> : <Menu className="w-5 h-5" />}
            </button>
          </div>
        </div>

        {/* Mobile Dropdown Menu */}
        <AnimatePresence>
          {mobileNavOpen && (
            <motion.div
              initial={{ opacity: 0, y: -10 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -10 }}
              className={`lg:hidden max-w-7xl mx-auto mt-2 rounded-3xl p-4 border pointer-events-auto backdrop-blur-xl shadow-xl space-y-2 ${
                isLight ? 'bg-white/95 border-slate-200 text-slate-900' : 'bg-[#0F172A]/95 border-white/15 text-white'
              }`}
            >
              {navItems.map((item) =>
                item.isRoute ? (
                  <Link
                    key={item.label}
                    href={item.href}
                    onClick={() => setMobileNavOpen(false)}
                    className="block px-4 py-2.5 rounded-2xl text-xs font-bold hover:bg-[#EFF6FF] hover:text-[#0B57D0]"
                  >
                    {item.label}
                  </Link>
                ) : (
                  <a
                    key={item.label}
                    href={item.href}
                    onClick={() => setMobileNavOpen(false)}
                    className="block px-4 py-2.5 rounded-2xl text-xs font-bold hover:bg-[#EFF6FF] hover:text-[#0B57D0]"
                  >
                    {item.label}
                  </a>
                )
              )}
              <div className="pt-2 border-t border-slate-200/60 flex items-center justify-between px-2">
                <span className="text-xs font-semibold text-slate-500">Tema Tampilan</span>
                <ThemeSwitcher value={theme} onValueChange={setTheme} />
              </div>
            </motion.div>
          )}
        </AnimatePresence>
      </header>

      {/* MAIN CONTENT */}
      <main className="relative z-10 w-full pt-24">
        {/* SECTION 1: HERO SECTION */}
        <DraggableHeroSection theme={theme} />

        {/* SECTION 2: FULL ROYAL BLUE STATS STRIP (Campty Signature Blue Band) */}
        <section className="w-full bg-[#0B57D0] text-white py-10 sm:py-12 relative overflow-hidden">
          <div
            className="pointer-events-none absolute -top-24 left-1/4 w-96 h-96 bg-sky-400/20 rounded-full blur-3xl"
            aria-hidden="true"
          />
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
            <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6">
              {[
                { value: '15,400+', label: 'Mahasiswa Terdaftar', sub: 'Dari 42 kampus & politeknik' },
                { value: '98.4%', label: 'Akurasi Match AI', sub: 'Presisi vektor semantik' },
                { value: '140+', label: 'Proyek Industri Aktif', sub: 'Mitra & lab riset resmi' },
                { value: '4.9 / <24h', label: 'Kecepatan Matching', sub: 'Dari repo ke rekomendasi' },
              ].map((stat, idx) => (
                <ScrollReveal key={stat.label} delay={idx * 0.08} distance={20}>
                  <div className="rounded-2xl p-5 bg-white/12 backdrop-blur-md border border-white/25 text-white flex flex-col justify-between h-full transition-transform hover:-translate-y-0.5">
                    <div className="flex flex-col sm:flex-row sm:items-baseline gap-1 sm:gap-3">
                      <span className="text-2xl sm:text-3xl font-extrabold tracking-tight font-display">
                        {stat.value}
                      </span>
                      <span className="text-xs font-bold text-blue-100 leading-tight">{stat.label}</span>
                    </div>
                    <p className="text-[11px] text-blue-100/80 mt-2">{stat.sub}</p>
                  </div>
                </ScrollReveal>
              ))}
            </div>
          </div>
        </section>

        {/* SECTION 3: BENEFITS / FEATURES SECTION */}
        <TactileFeatureCards theme={theme} />

        {/* SECTION 4: DISCOVERY MAP / NETWORK + LIQUID GLASS PILL SEARCH BAR */}
        <section className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 lg:py-24">
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-12 items-center">
            {/* Left: Interactive Campus & Partner Network Pin Map */}
            <ScrollReveal direction="right" className="lg:col-span-6">
              <div
                className={`relative h-[380px] sm:h-[420px] rounded-[2.5rem] border overflow-hidden p-6 ${
                  isLight
                    ? 'bg-[#F4F7FC] border-slate-200/80'
                    : 'bg-[#0F172A] border-white/10'
                }`}
              >
                {/* Dotted World/Archipelago Map Grid Pattern */}
                <svg
                  className="absolute inset-0 w-full h-full opacity-35 pointer-events-none"
                  viewBox="0 0 600 420"
                  fill="none"
                  aria-hidden="true"
                >
                  <defs>
                    <pattern id="map-dots" width="18" height="18" patternUnits="userSpaceOnUse">
                      <circle cx="2" cy="2" r="1.4" fill="#0B57D0" fillOpacity="0.35" />
                    </pattern>
                  </defs>
                  <rect width="600" height="420" fill="url(#map-dots)" />
                  <path
                    d="M110 210 Q 250 110 340 200 T 500 175"
                    stroke="#0B57D0"
                    strokeWidth="1.5"
                    strokeDasharray="6 6"
                    opacity="0.35"
                  />
                  <path
                    d="M140 280 Q 280 260 410 310"
                    stroke="#38BDF8"
                    strokeWidth="1.5"
                    strokeDasharray="5 6"
                    opacity="0.4"
                  />
                </svg>

                {/* Pin 1 (Top Left) */}
                <motion.div
                  animate={prefersReduced ? undefined : { y: [0, -7, 0] }}
                  transition={{ duration: 4.5, repeat: Infinity, ease: 'easeInOut' }}
                  className="absolute left-8 sm:left-12 top-12 flex flex-col items-center"
                >
                  <div className="w-16 h-16 rounded-full bg-white p-1.5 shadow-[0_12px_28px_rgba(11,87,208,0.16)] border-2 border-white flex items-center justify-center">
                    <div className="w-full h-full rounded-full bg-gradient-to-br from-sky-400 to-[#0B57D0] text-white font-extrabold text-xs flex items-center justify-center">
                      ITB
                    </div>
                  </div>
                  <span className="mt-1.5 px-2.5 py-0.5 rounded-full bg-white/90 backdrop-blur-md text-[10px] font-bold text-slate-700 shadow-xs border border-slate-200/80">
                    Bandung Lab
                  </span>
                </motion.div>

                {/* Pin 2 (Center Focal Larger Pin — Campty style) */}
                <motion.div
                  animate={prefersReduced ? undefined : { y: [0, -10, 0] }}
                  transition={{ duration: 5.5, repeat: Infinity, ease: 'easeInOut' }}
                  className="absolute left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2 flex flex-col items-center z-20"
                >
                  <div className="w-28 h-28 rounded-full bg-white/85 backdrop-blur-xl p-2 shadow-[0_20px_48px_rgba(11,87,208,0.22)] border-4 border-white flex items-center justify-center relative">
                    <div className="w-full h-full rounded-full bg-[#0B57D0] text-white flex flex-col items-center justify-center">
                      <Briefcase className="w-6 h-6 mb-0.5" />
                      <span className="text-[11px] font-extrabold">UNS Hub</span>
                    </div>
                    <span className="absolute -bottom-1.5 w-4 h-4 rotate-45 bg-white border-r border-b border-slate-100" />
                  </div>
                  <div className="mt-3 px-3.5 py-1.5 rounded-full bg-white/90 backdrop-blur-xl border border-white shadow-md flex items-center gap-1.5 text-[11px] font-extrabold text-[#0F172A]">
                    <MapPin className="w-3.5 h-3.5 text-[#F97316]" />
                    <span>42 Kampus &amp; 140+ Proyek</span>
                  </div>
                </motion.div>

                {/* Pin 3 (Top Right) */}
                <motion.div
                  animate={prefersReduced ? undefined : { y: [0, 6, 0] }}
                  transition={{ duration: 5.1, repeat: Infinity, ease: 'easeInOut' }}
                  className="absolute right-8 sm:right-14 top-14 flex flex-col items-center"
                >
                  <div className="w-16 h-16 rounded-full bg-white p-1.5 shadow-[0_12px_28px_rgba(11,87,208,0.16)] border-2 border-white flex items-center justify-center">
                    <div className="w-full h-full rounded-full bg-[#111827] text-white font-extrabold text-xs flex items-center justify-center">
                      UI
                    </div>
                  </div>
                  <span className="mt-1.5 px-2.5 py-0.5 rounded-full bg-white/90 backdrop-blur-md text-[10px] font-bold text-slate-700 shadow-xs border border-slate-200/80">
                    Jakarta Fintech
                  </span>
                </motion.div>

                {/* Pin 4 (Bottom Right) */}
                <motion.div
                  animate={prefersReduced ? undefined : { y: [0, -6, 0] }}
                  transition={{ duration: 4.8, repeat: Infinity, ease: 'easeInOut' }}
                  className="absolute right-12 bottom-10 flex flex-col items-center"
                >
                  <div className="w-14 h-14 rounded-full bg-white p-1.5 shadow-[0_12px_28px_rgba(11,87,208,0.16)] border-2 border-white flex items-center justify-center">
                    <div className="w-full h-full rounded-full bg-[#F97316] text-white font-extrabold text-xs flex items-center justify-center">
                      UGM
                    </div>
                  </div>
                  <span className="mt-1.5 px-2.5 py-0.5 rounded-full bg-white/90 backdrop-blur-md text-[10px] font-bold text-slate-700 shadow-xs border border-slate-200/80">
                    Yogyakarta AI
                  </span>
                </motion.div>
              </div>
            </ScrollReveal>

            {/* Right: Headline + Liquid Glass Pill Search Bar */}
            <ScrollReveal direction="left" delay={0.1} className="lg:col-span-6 space-y-6">
              <div className="space-y-3">
                <span className="inline-flex items-center gap-1.5 px-3.5 py-1 rounded-full bg-[#EFF6FF] border border-[#BFDBFE] text-[#0B57D0] text-xs font-bold">
                  Eksplorasi Ekosistem
                </span>
                <h2
                  className={`text-3xl sm:text-4xl font-extrabold tracking-tight leading-tight font-display ${
                    isLight ? 'text-[#0F172A]' : 'text-white'
                  }`}
                >
                  Proyek Nyata, Mentor Industri, Portofolio Kredibel — Apa Lagi yang Kamu Butuhkan?
                </h2>
                <p className={`text-sm sm:text-base leading-relaxed ${isLight ? 'text-[#64748B]' : 'text-slate-300'}`}>
                  Jelajahi lebih dari 140 proyek riset dan kolaborasi industri dari berbagai kota dan bidang teknologi. Temukan proyek paling cocok dan mulai bangun sekarang.
                </p>
              </div>

              {/* Campty-Style Pill Search Bar with Liquid Glass */}
              <form
                onSubmit={handleDiscoverySearch}
                className={`rounded-3xl sm:rounded-full p-2.5 sm:pl-6 border backdrop-blur-xl flex flex-col sm:flex-row items-stretch sm:items-center gap-3 transition-all ${
                  isLight
                    ? 'bg-white/75 border-white/90 ring-1 ring-slate-200/80 shadow-[0_14px_36px_-12px_rgba(11,87,208,0.14)]'
                    : 'bg-[#0F172A]/80 border-white/15 shadow-xl'
                }`}
              >
                <div className="flex-1 flex items-center gap-3 px-2 py-1">
                  <Layers className="w-4 h-4 text-[#0B57D0] shrink-0" />
                  <div className="flex-1 min-w-0">
                    <label htmlFor="discovery-category" className="block text-[10px] font-bold uppercase tracking-wider text-slate-400">
                      Kategori Proyek
                    </label>
                    <select
                      id="discovery-category"
                      value={discoveryCategory}
                      onChange={(e) => setDiscoveryCategory(e.target.value)}
                      className={`w-full bg-transparent text-xs sm:text-sm font-bold focus:outline-none cursor-pointer ${
                        isLight ? 'text-[#0F172A]' : 'text-white'
                      }`}
                    >
                      <option value="AI & Machine Learning">AI &amp; Machine Learning</option>
                      <option value="Fullstack Web">Fullstack Web</option>
                      <option value="Cloud & Backend">Cloud &amp; Backend</option>
                      <option value="Mobile & IoT">Mobile &amp; IoT</option>
                      <option value="UI/UX & Design">Desain UI/UX</option>
                    </select>
                  </div>
                </div>

                <div className={`hidden sm:block w-px h-9 ${isLight ? 'bg-slate-200' : 'bg-white/15'}`} />

                <div className="flex-1 flex items-center gap-3 px-2 py-1">
                  <Clock className="w-4 h-4 text-[#F97316] shrink-0" />
                  <div className="flex-1 min-w-0">
                    <label htmlFor="discovery-timeline" className="block text-[10px] font-bold uppercase tracking-wider text-slate-400">
                      Durasi / Skill
                    </label>
                    <select
                      id="discovery-timeline"
                      value={discoveryTimeline}
                      onChange={(e) => setDiscoveryTimeline(e.target.value)}
                      className={`w-full bg-transparent text-xs sm:text-sm font-bold focus:outline-none cursor-pointer ${
                        isLight ? 'text-[#0F172A]' : 'text-white'
                      }`}
                    >
                      <option value="1–3 Bulan Sprint">1–3 Bulan Sprint</option>
                      <option value="Capstone Semester">Capstone Semester</option>
                      <option value="Part-Time Remote">Part-Time Remote</option>
                    </select>
                  </div>
                </div>

                <button
                  type="submit"
                  aria-label="Cari Proyek"
                  className={`h-12 sm:w-12 rounded-full flex items-center justify-center gap-2 px-5 sm:px-0 shrink-0 shadow-md transition-all hover:scale-105 active:scale-95 cursor-pointer ${
                    isLight
                      ? 'bg-[#111827] hover:bg-[#1F2937] text-white'
                      : 'bg-[#2563EB] hover:bg-[#3B82F6] text-white shadow-[0_8px_20px_-4px_rgba(37,99,235,0.55)]'
                  }`}
                >
                  <Search className="w-4 h-4" />
                  <span className="sm:hidden text-xs font-bold">Cari Proyek</span>
                </button>
              </form>
            </ScrollReveal>
          </div>
        </section>

        {/* SECTION 5: COMPARISON SLIDER */}
        <div id="comparison" className="scroll-mt-24">
          <ScrollReveal direction="up" delay={0.05}>
            <ComparisonSliderSection theme={theme} />
          </ScrollReveal>
        </div>

        {/* SECTION 7: REAL-TIME MATCH STREAMS & COMMUNITY + DYNAMIC SQUAD BUILDER */}
        <section id="community" className="scroll-mt-24 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 lg:py-24 space-y-24">
          {/* Row A: Real-Time Match Tracking (Synced 3 Active Streams Badge!) */}
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 items-center">
            <ScrollReveal direction="right" className="lg:col-span-5 space-y-4">
              <span className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-full bg-[#EFF6FF] border border-[#BFDBFE] text-[#0B57D0] text-xs font-bold">
                Dasbor Talenta &amp; Proyek
              </span>
              <h3 className="text-2xl sm:text-3xl font-extrabold tracking-tight leading-tight font-display">
                Pantau progres lamaran dan tawaran proyek secara real-time
              </h3>
              <p className={`text-sm sm:text-base leading-relaxed ${isLight ? 'text-[#64748B]' : 'text-slate-300'}`}>
                Terima umpan balik transparan, pantau validasi milestone tugas, dan buka saluran komunikasi langsung bersama lead engineer mitra.
              </p>
              <div className="pt-2">
                <Link
                  href={user ? dashboardUrl : '/auth'}
                  className={`inline-flex items-center gap-2 px-7 py-3.5 rounded-full text-xs font-bold transition-all hover:-translate-y-0.5 ${
                    isLight
                      ? 'bg-[#111827] hover:bg-[#1F2937] text-white shadow-sm'
                      : 'bg-[#2563EB] hover:bg-[#3B82F6] text-white shadow-[0_12px_28px_-8px_rgba(37,99,235,0.55)] ring-1 ring-inset ring-white/20'
                  }`}
                >
                  <span>Jelajahi Dasbor Talenta</span>
                  <ArrowRight className="w-4 h-4" />
                </Link>
              </div>
            </ScrollReveal>

            <ScrollReveal direction="left" delay={0.1} className="lg:col-span-7">
              <div
                className={`rounded-[2rem] p-6 sm:p-8 border space-y-4 ${
                  isLight
                    ? 'bg-white border-slate-200/90 shadow-[0_16px_40px_-16px_rgba(11,87,208,0.12)]'
                    : 'bg-[#0F172A] border-white/10 shadow-xl'
                }`}
              >
                <div className={`flex items-center justify-between pb-4 border-b ${isLight ? 'border-slate-100' : 'border-white/10'}`}>
                  <span className={`text-xs font-bold ${isLight ? 'text-slate-500' : 'text-slate-400'}`}>
                    Aliran Kecocokan Aktif
                  </span>
                  <span className="inline-flex items-center gap-1.5 text-xs font-extrabold text-emerald-700 bg-emerald-50 px-3 py-1 rounded-full border border-emerald-200">
                    <span className="w-2 h-2 rounded-full bg-emerald-500" />
                    <span>{ACTIVE_MATCH_STREAMS.length} Sesi Aktif</span>
                  </span>
                </div>

                <div className="space-y-3">
                  {ACTIVE_MATCH_STREAMS.map((stream) => (
                    <div
                      key={stream.id}
                      className={`p-4 rounded-2xl border flex items-center justify-between gap-3 transition-colors ${
                        stream.highlight
                          ? isLight
                            ? 'bg-[#EFF6FF]/80 border-[#BFDBFE]'
                            : 'bg-[#0B57D0]/20 border-blue-400/30'
                          : isLight
                          ? 'bg-[#F8FAFC] border-slate-200/70'
                          : 'bg-white/5 border-white/10'
                      }`}
                    >
                      <div className="flex items-center gap-3 min-w-0">
                        <div
                          className={`w-10 h-10 rounded-xl font-extrabold flex items-center justify-center text-xs shrink-0 ${
                            stream.highlight
                              ? 'bg-[#0B57D0] text-white'
                              : 'bg-[#111827] text-white'
                          }`}
                        >
                          {stream.code}
                        </div>
                        <div className="min-w-0">
                          <p className="font-extrabold text-xs sm:text-sm truncate">{stream.title}</p>
                          <p className={`text-[11px] truncate ${isLight ? 'text-slate-500' : 'text-slate-400'}`}>
                            {stream.meta}
                          </p>
                        </div>
                      </div>
                      <span className="text-xs font-extrabold text-[#0B57D0] shrink-0">
                        {stream.score}
                      </span>
                    </div>
                  ))}
                </div>
              </div>
            </ScrollReveal>
          </div>

          {/* Row B: Community Cluster Illustration + Dynamic Squad Assembler (Clean, No White Strip Gap) */}
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-12 items-center">
            {/* Left: Campty-Style Community Headline & Solid Black CTA */}
            <ScrollReveal direction="right" className="lg:col-span-5 space-y-5">
              <div className="relative inline-block">
                <h2 className="text-3xl sm:text-4xl font-extrabold tracking-tight leading-tight font-display">
                  Komunitas Talenta Memanggil, Saatnya Berkolaborasi!
                </h2>
                <svg
                  className="hidden sm:block absolute -top-4 -right-6 w-10 h-10 text-[#0B57D0]"
                  viewBox="0 0 40 40"
                  fill="none"
                  aria-hidden="true"
                >
                  <path d="M8 26 L22 10" stroke="currentColor" strokeWidth="2.4" strokeLinecap="round" />
                  <path d="M18 30 L32 22" stroke="#F97316" strokeWidth="2.4" strokeLinecap="round" />
                </svg>
              </div>

              <p className={`text-sm sm:text-base leading-relaxed ${isLight ? 'text-[#64748B]' : 'text-slate-300'}`}>
                Ingin membangun proyek berdampak bersama rekan lintas jurusan? Bergabunglah dengan komunitas ProjectMatch AI dan bentuk squad multidisiplin otomatis tanpa kesenjangan peran.
              </p>

              <div className="pt-1 flex flex-wrap items-center gap-3">
                <Link
                  href="/talents"
                  className={`inline-flex items-center gap-2 px-7 py-3.5 rounded-full text-xs sm:text-sm font-bold transition-all hover:-translate-y-0.5 ${
                    isLight
                      ? 'bg-[#111827] hover:bg-[#1F2937] text-white shadow-sm'
                      : 'bg-[#2563EB] hover:bg-[#3B82F6] text-white shadow-[0_12px_28px_-8px_rgba(37,99,235,0.55)] ring-1 ring-inset ring-white/20'
                  }`}
                >
                  <span>Gabung Komunitas</span>
                  <ArrowRight className="w-4 h-4" />
                </Link>
              </div>
            </ScrollReveal>

            {/* Right: Floating Avatar Cluster + Integrated Dynamic Squad Assembler */}
            <ScrollReveal direction="left" delay={0.1} className="lg:col-span-7 space-y-6">
              {/* Playful Community Cluster Card */}
              <div
                className={`relative rounded-[2.25rem] p-6 sm:p-8 border overflow-hidden ${
                  isLight
                    ? 'bg-[#F4F7FC] border-slate-200/80'
                    : 'bg-[#0F172A] border-white/10'
                }`}
              >
                <div className="relative h-48 sm:h-52 flex items-center justify-center">
                  {/* Center Main Avatar */}
                  <div className="relative z-20 flex flex-col items-center">
                    <div className="w-20 h-20 rounded-full bg-[#0B57D0] text-white border-4 border-white shadow-[0_14px_32px_rgba(11,87,208,0.28)] flex items-center justify-center font-extrabold text-xl">
                      RS
                    </div>
                    <span className="mt-2 px-3 py-0.5 rounded-full bg-white text-[#0F172A] text-[10px] font-extrabold shadow-xs border border-slate-200">
                      AI Lead • UNS
                    </span>
                  </div>

                  {/* Speech Bubble Top Left */}
                  <motion.div
                    animate={prefersReduced ? undefined : { y: [0, -5, 0] }}
                    transition={{ duration: 4.2, repeat: Infinity, ease: 'easeInOut' }}
                    className="absolute left-2 sm:left-10 top-2 px-3.5 py-1.5 rounded-full bg-[#111827] text-white text-[11px] font-bold shadow-md"
                  >
                    Siap Sprint!
                  </motion.div>

                  {/* Speech Bubble Top Right */}
                  <motion.div
                    animate={prefersReduced ? undefined : { y: [0, 5, 0] }}
                    transition={{ duration: 4.9, repeat: Infinity, ease: 'easeInOut' }}
                    className="absolute right-2 sm:right-10 top-4 px-3.5 py-1.5 rounded-full bg-[#0B57D0] text-white text-[11px] font-bold shadow-md"
                  >
                    Match 98%!
                  </motion.div>

                  {/* Orbiting Community Member Avatars */}
                  <motion.div
                    animate={prefersReduced ? undefined : { y: [0, 6, 0] }}
                    transition={{ duration: 5.2, repeat: Infinity, ease: 'easeInOut' }}
                    className="absolute left-6 sm:left-16 bottom-4 w-13 h-13 rounded-full bg-sky-500 text-white border-4 border-white shadow-md flex items-center justify-center font-extrabold text-xs"
                  >
                    SA
                  </motion.div>
                  <motion.div
                    animate={prefersReduced ? undefined : { y: [0, -6, 0] }}
                    transition={{ duration: 4.6, repeat: Infinity, ease: 'easeInOut' }}
                    className="absolute right-6 sm:right-16 bottom-3 w-13 h-13 rounded-full bg-[#F97316] text-white border-4 border-white shadow-md flex items-center justify-center font-extrabold text-xs"
                  >
                    NP
                  </motion.div>

                  {/* Floating Tech Icons */}
                  <div className="hidden sm:flex absolute left-1/4 top-10 w-9 h-9 rounded-full bg-white text-[#0B57D0] shadow-md items-center justify-center">
                    <Code2 className="w-4 h-4" />
                  </div>
                  <div className="hidden sm:flex absolute right-1/4 bottom-12 w-9 h-9 rounded-full bg-white text-[#111827] shadow-md items-center justify-center">
                    <Cpu className="w-4 h-4" />
                  </div>
                </div>

                {/* Integrated Dynamic Squad Assembler (Zero Gap, Crisp Contrast) */}
                <div className="mt-4 rounded-3xl p-5 sm:p-6 bg-[#111827] text-white space-y-5 shadow-lg">
                  <div className="flex flex-wrap items-center justify-between gap-2 pb-3 border-b border-white/10">
                    <span className="inline-flex items-center gap-2 text-xs font-extrabold text-sky-300">
                      <Users className="w-4 h-4" />
                      <span>Dynamic Squad Assembler</span>
                    </span>
                    <span className="text-xs font-mono text-slate-300">
                      Target Tim: {squadSize} Engineer
                    </span>
                  </div>

                  <div className="space-y-2">
                    <div className="flex items-center justify-between text-xs font-bold">
                      <span className="text-slate-300">Atur Jumlah Anggota Squad:</span>
                      <span className="text-sky-300 font-mono">{squadSize} Orang</span>
                    </div>
                    <input
                      type="range"
                      min="2"
                      max="6"
                      step="1"
                      value={squadSize}
                      onChange={(e) => setSquadSize(Number(e.target.value))}
                      className="w-full accent-[#38BDF8] cursor-pointer h-2 bg-white/15 rounded-lg appearance-none"
                    />
                  </div>

                  <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
                    <div className="p-3 rounded-2xl bg-white/8 border border-white/10 text-center">
                      <p className="text-lg font-extrabold text-white">{Math.round(42 * (squadSize / 4))}</p>
                      <p className="text-[10px] text-slate-300 font-semibold mt-0.5">Kandidat Siap</p>
                    </div>
                    <div className="p-3 rounded-2xl bg-white/8 border border-white/10 text-center">
                      <p className="text-lg font-extrabold text-sky-300">&lt; {Math.max(2, Math.round(squadSize * 1.5))}j</p>
                      <p className="text-[10px] text-slate-300 font-semibold mt-0.5">Formasi Tim</p>
                    </div>
                    <div className="p-3 rounded-2xl bg-white/8 border border-white/10 text-center">
                      <p className="text-lg font-extrabold text-white">100%</p>
                      <p className="text-[10px] text-slate-300 font-semibold mt-0.5">Kelengkapan Peran</p>
                    </div>
                    <div className="p-3 rounded-2xl bg-white/8 border border-white/10 text-center">
                      <p className="text-lg font-extrabold text-amber-300">0.98</p>
                      <p className="text-[10px] text-slate-300 font-semibold mt-0.5">Sinergi Vektor</p>
                    </div>
                  </div>
                </div>
              </div>
            </ScrollReveal>
          </div>
        </section>

        {/* SECTION 8: TESTIMONIALS SLIDER (3 Horizontal Cards — Campty Signature Style) */}
        <section id="testimonials" className="scroll-mt-24 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 lg:py-24">
          <ScrollReveal direction="up">
            <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-6 mb-12">
              <div className="relative">
                {/* Playful Blue Sparks Left of Heading */}
                <svg
                  className="hidden sm:block absolute -left-8 -top-3 w-7 h-10 text-[#0B57D0]"
                  viewBox="0 0 28 40"
                  fill="none"
                  aria-hidden="true"
                >
                  <path d="M6 10 L18 14" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" />
                  <path d="M4 22 L16 22" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" />
                  <path d="M8 32 L18 28" stroke="#F97316" strokeWidth="2.2" strokeLinecap="round" />
                </svg>

                <h2
                  className={`text-3xl sm:text-4xl font-extrabold tracking-tight leading-tight font-display max-w-md ${
                    isLight ? 'text-[#0F172A]' : 'text-white'
                  }`}
                >
                  Apa Kata Mereka Tentang ProjectMatch AI.
                </h2>
              </div>

              {/* Sleek Left / Right Slider Arrows */}
              <div className="flex items-center gap-3">
                <button
                  type="button"
                  onClick={() =>
                    setTestimonialOffset((prev) => (prev - 1 + TESTIMONIALS.length) % TESTIMONIALS.length)
                  }
                  aria-label="Testimoni sebelumnya"
                  className={`w-11 h-11 rounded-full border flex items-center justify-center transition-all cursor-pointer ${
                    isLight
                      ? 'bg-white border-slate-200 text-slate-700 hover:border-[#0B57D0] hover:text-[#0B57D0]'
                      : 'bg-white/10 border-white/15 text-white hover:bg-white/20'
                  }`}
                >
                  <ArrowLeft className="w-4 h-4" />
                </button>
                <button
                  type="button"
                  onClick={() => setTestimonialOffset((prev) => (prev + 1) % TESTIMONIALS.length)}
                  aria-label="Testimoni selanjutnya"
                  className={`w-11 h-11 rounded-full border flex items-center justify-center transition-all cursor-pointer ${
                    isLight
                      ? 'bg-white border-slate-200 text-slate-700 hover:border-[#0B57D0] hover:text-[#0B57D0]'
                      : 'bg-white/10 border-white/15 text-white hover:bg-white/20'
                  }`}
                >
                  <ArrowRight className="w-4 h-4" />
                </button>
              </div>
            </div>

            {/* 3 Horizontal Testimonial Cards */}
            <AnimatePresence mode="wait">
              <motion.div
                key={testimonialOffset}
                initial={{ opacity: 0, x: 24 }}
                animate={{ opacity: 1, x: 0 }}
                exit={{ opacity: 0, x: -24 }}
                transition={{ duration: 0.35, ease: [0.16, 1, 0.3, 1] }}
                className="grid grid-cols-1 md:grid-cols-3 gap-6"
              >
                {visibleTestimonials.map((item) => (
                  <div
                    key={item.id}
                    className={`rounded-3xl p-7 border flex flex-col justify-between space-y-6 transition-all ${
                      isLight
                        ? 'bg-white border-slate-200/90 shadow-[0_12px_32px_-14px_rgba(11,87,208,0.1)]'
                        : 'bg-[#0F172A] border-white/10'
                    }`}
                  >
                    <div className="space-y-4">
                      {/* Royal Blue Quote Mark */}
                      <span className="block text-4xl font-black leading-none text-[#0B57D0] select-none">
                        “
                      </span>
                      <p
                        className={`text-sm leading-relaxed font-medium ${
                          isLight ? 'text-slate-700' : 'text-slate-200'
                        }`}
                      >
                        &ldquo;{item.quote}&rdquo;
                      </p>
                    </div>

                    <div className="flex items-center gap-3.5 pt-2">
                      <div
                        className={`w-11 h-11 rounded-full ${item.accent} text-white font-extrabold text-xs flex items-center justify-center shrink-0`}
                      >
                        {item.initials}
                      </div>
                      <div className="min-w-0">
                        <h4 className="font-extrabold text-sm truncate">{item.name}</h4>
                        <p className={`text-[11px] truncate ${isLight ? 'text-slate-500' : 'text-slate-400'}`}>
                          {item.role}
                        </p>
                        <div className="flex items-center gap-0.5 mt-1">
                          {Array.from({ length: item.rating }).map((_, starIdx) => (
                            <Star
                              key={starIdx}
                              className="w-3.5 h-3.5 fill-[#FBBF24] text-[#F59E0B]"
                            />
                          ))}
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </motion.div>
            </AnimatePresence>
          </ScrollReveal>
        </section>

        {/* SECTION 9: FAQ & EMAIL PILL FORM (Campty Signature Split) */}
        <section id="faq" className="scroll-mt-24 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 lg:py-24">
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-12 items-start">
            {/* Left: Punya Pertanyaan? + Pill Email Form */}
            <ScrollReveal direction="right" className="lg:col-span-5 space-y-5">
              <div className="relative inline-block">
                <h2
                  className={`text-3xl sm:text-4xl font-extrabold tracking-tight leading-tight font-display ${
                    isLight ? 'text-[#0F172A]' : 'text-white'
                  }`}
                >
                  Punya Pertanyaan?
                </h2>
                <svg
                  className="hidden sm:block absolute -top-4 -right-8 w-8 h-8 text-[#F97316]"
                  viewBox="0 0 36 36"
                  fill="none"
                  aria-hidden="true"
                >
                  <path d="M6 24 L16 8" stroke="currentColor" strokeWidth="2.4" strokeLinecap="round" />
                  <path d="M16 28 L30 16" stroke="currentColor" strokeWidth="2.4" strokeLinecap="round" />
                </svg>
              </div>

              <p className={`text-sm sm:text-base leading-relaxed max-w-sm ${isLight ? 'text-[#64748B]' : 'text-slate-300'}`}>
                Ada pertanyaan seputar pendaftaran mahasiswa atau proyek mitra? Masukkan email kampusmu untuk mendapatkan info rilis terbaru.
              </p>

              <form onSubmit={handleNewsletterSubmit} className="pt-2 max-w-md">
                <div
                  className={`theme-preserve flex items-center p-1.5 pl-5 rounded-full border transition-all ${
                    isLight
                      ? 'bg-white border-slate-200/90 shadow-[0_10px_28px_-10px_rgba(11,87,208,0.16)] focus-within:border-[#0B57D0] focus-within:ring-2 focus-within:ring-[#0B57D0]/15'
                      : 'bg-[#111C33] border-white/15 shadow-[0_12px_30px_-10px_rgba(2,6,23,0.65)] focus-within:border-sky-400/70 focus-within:ring-2 focus-within:ring-sky-400/20'
                  }`}
                >
                  <input
                    type="email"
                    value={newsletterEmail}
                    onChange={(e) => setNewsletterEmail(e.target.value)}
                    placeholder="Masukkan Email Kampus"
                    required
                    className={`theme-preserve flex-1 bg-transparent text-xs sm:text-sm focus:outline-none min-w-0 pr-3 ${
                      isLight ? 'text-[#0F172A] placeholder:text-slate-400' : 'text-white placeholder:text-slate-400'
                    }`}
                  />
                  <button
                    type="submit"
                    className={`px-6 py-3 rounded-full text-xs font-bold shrink-0 transition-all cursor-pointer active:scale-[0.98] ${
                      isLight
                        ? 'bg-[#0B57D0] hover:bg-[#0846AD] text-white shadow-[0_6px_16px_-4px_rgba(11,87,208,0.45)]'
                        : 'bg-[#2563EB] hover:bg-[#3B82F6] text-white shadow-[0_6px_18px_-4px_rgba(37,99,235,0.55)] ring-1 ring-inset ring-white/15'
                    }`}
                  >
                    {newsletterSubscribed ? 'Terkirim' : 'Submit'}
                  </button>
                </div>

                {newsletterSubscribed && (
                  <p className="mt-2.5 text-xs font-bold text-emerald-600 flex items-center gap-1.5 pl-2">
                    <CheckCircle2 className="w-4 h-4" />
                    <span>Terima kasih! Info terbaru telah kami kirim ke email kampus Anda.</span>
                  </p>
                )}
              </form>
            </ScrollReveal>

            {/* Right: Accordion FAQ */}
            <ScrollReveal direction="left" delay={0.08} className="lg:col-span-7 space-y-4">
              <p className={`text-sm font-semibold ${isLight ? 'text-[#64748B]' : 'text-slate-300'}`}>
                Mungkin pertanyaanmu sudah terjawab di bawah ini:
              </p>

              <div className="divide-y divide-slate-200/80 border-t border-b border-slate-200/80">
                {FAQ_ITEMS.map((faq, idx) => {
                  const isOpen = openFaqIndex === idx;
                  return (
                    <div key={faq.question} className="py-4">
                      <button
                        type="button"
                        onClick={() => setOpenFaqIndex(isOpen ? null : idx)}
                        className="w-full flex items-center justify-between gap-4 text-left cursor-pointer group"
                      >
                        <span
                          className={`text-sm sm:text-base font-extrabold transition-colors ${
                            isOpen
                              ? 'text-[#0B57D0]'
                              : isLight
                              ? 'text-[#0F172A] group-hover:text-[#0B57D0]'
                              : 'text-white group-hover:text-sky-300'
                          }`}
                        >
                          {faq.question}
                        </span>
                        <motion.span
                          animate={{ rotate: isOpen ? 90 : 0 }}
                          transition={{ duration: 0.2 }}
                          className={`w-8 h-8 rounded-full flex items-center justify-center shrink-0 transition-colors ${
                            isOpen
                              ? 'bg-[#0B57D0] text-white'
                              : isLight
                              ? 'bg-[#F8FAFC] text-slate-600 group-hover:bg-[#EFF6FF] group-hover:text-[#0B57D0]'
                              : 'bg-white/10 text-slate-200'
                          }`}
                        >
                          <ArrowRight className="w-4 h-4" />
                        </motion.span>
                      </button>

                      <AnimatePresence initial={false}>
                        {isOpen && (
                          <motion.div
                            initial={{ opacity: 0, height: 0 }}
                            animate={{ opacity: 1, height: 'auto' }}
                            exit={{ opacity: 0, height: 0 }}
                            transition={{ duration: 0.25, ease: [0.16, 1, 0.3, 1] }}
                            className="overflow-hidden"
                          >
                            <p
                              className={`pt-3 pr-10 text-xs sm:text-sm leading-relaxed ${
                                isLight ? 'text-[#64748B]' : 'text-slate-300'
                              }`}
                            >
                              {faq.answer}
                            </p>
                          </motion.div>
                        )}
                      </AnimatePresence>
                    </div>
                  );
                })}
              </div>
            </ScrollReveal>
          </div>
        </section>

        {/* SECTION 10: CLEAN CTA BANNER (High Contrast — No Muddy Overlay) */}
        <section className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 mb-20">
          <ScrollReveal direction="up">
            <div className="bg-[#0B57D0] text-white rounded-[2.5rem] p-8 sm:p-12 lg:p-16 shadow-[0_24px_60px_-20px_rgba(11,87,208,0.45)] relative overflow-hidden text-center space-y-6">
              <div className="pointer-events-none absolute -top-24 -right-24 w-80 h-80 bg-sky-400/25 rounded-full blur-3xl" />
              <div className="pointer-events-none absolute -bottom-24 -left-24 w-80 h-80 bg-white/10 rounded-full blur-3xl" />

              <div className="relative z-10 max-w-2xl mx-auto space-y-4">
                <span className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-full bg-white/15 backdrop-blur-md border border-white/25 text-white text-xs font-bold">
                  <Sparkles className="w-3.5 h-3.5 text-amber-300" />
                  <span>Tahun Akademik 2026 • Cohort Match Dibuka</span>
                </span>
                <h2 className="text-3xl sm:text-4xl lg:text-5xl font-extrabold tracking-tight font-display">
                  Siap Membangun Portofolio &amp; Karier Nyata?
                </h2>
                <p className="text-sm sm:text-base text-blue-100 leading-relaxed">
                  Bergabunglah bersama ribuan mahasiswa dan talenta teknologi yang telah terhubung dengan proyek industri terverifikasi hari ini.
                </p>

                <div className="pt-3 flex flex-wrap items-center justify-center gap-3.5">
                  <Link
                    href="/auth?register=true"
                    className="theme-preserve inline-flex items-center gap-2 px-8 py-4 rounded-full bg-white hover:bg-[#EFF6FF] text-[#0B57D0] font-extrabold text-sm shadow-[0_12px_28px_-8px_rgba(2,24,68,0.35)] transition-all hover:-translate-y-0.5"
                  >
                    <span>Mulai Sekarang Gratis</span>
                    <ArrowRight className="w-4 h-4" />
                  </Link>

                  <Link
                    href="/projects"
                    className="inline-flex items-center gap-2 px-8 py-4 rounded-full bg-[#0F172A]/90 hover:bg-[#1E293B] border border-white/20 text-white font-bold text-sm shadow-md transition-all hover:-translate-y-0.5"
                  >
                    <span>Jelajahi Katalog Proyek</span>
                  </Link>
                </div>

                <p className="text-xs text-blue-100/85 pt-1">
                  Gratis untuk mahasiswa kampus terverifikasi • Tanpa kartu kredit
                </p>
              </div>
            </div>
          </ScrollReveal>
        </section>
      </main>

      {/* SECTION 11: FULL ROYAL BLUE FOOTER (Campty Signature Footer) */}
      <footer className="relative z-10 bg-[#0B57D0] text-white">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-16 pb-10">
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-10 pb-12 border-b border-white/15">
            {/* Brand & Tagline */}
            <div className="lg:col-span-1 space-y-4">
              <BrandHeaderLink href="/" variant="blue" size="md" />
              <p className="text-xs text-blue-100 leading-relaxed">
                Kami membantu mahasiswa dan talenta teknologi menemukan proyek industri terbaik secara cepat, transparan, dan terukur.
              </p>
            </div>

            {/* Platform */}
            <div className="space-y-3.5">
              <h4 className="text-xs font-extrabold text-white tracking-wide">Platform</h4>
              <ul className="space-y-2.5 text-xs text-blue-100/90">
                <li><a href="#hero" className="hover:text-white transition-colors">Beranda</a></li>
                <li><a href="#ai-matching" className="hover:text-white transition-colors">Fitur AI Matching</a></li>
                <li><a href="#comparison" className="hover:text-white transition-colors">Perbandingan Sistem</a></li>
                <li><a href="#faq" className="hover:text-white transition-colors">FAQ</a></li>
              </ul>
            </div>

            {/* Eksplorasi */}
            <div className="space-y-3.5">
              <h4 className="text-xs font-extrabold text-white tracking-wide">Eksplorasi</h4>
              <ul className="space-y-2.5 text-xs text-blue-100/90">
                <li><Link href="/projects" className="hover:text-white transition-colors">Katalog Proyek</Link></li>
                <li><Link href="/talents" className="hover:text-white transition-colors">Direktori Talenta</Link></li>
                <li><Link href="/dashboard" className="hover:text-white transition-colors">Dasbor Mahasiswa</Link></li>
                <li><Link href="/mitra" className="hover:text-white transition-colors">Portal Mitra</Link></li>
              </ul>
            </div>

            {/* Dukungan */}
            <div className="space-y-3.5">
              <h4 className="text-xs font-extrabold text-white tracking-wide">Dukungan</h4>
              <ul className="space-y-2.5 text-xs text-blue-100/90">
                <li><Link href="/auth" className="hover:text-white transition-colors">Masuk Akun</Link></li>
                <li><Link href="/auth?register=true" className="hover:text-white transition-colors">Daftar Mahasiswa</Link></li>
                <li><a href="#community" className="hover:text-white transition-colors">Komunitas</a></li>
                <li><a href="#testimonials" className="hover:text-white transition-colors">Testimoni</a></li>
              </ul>
            </div>

            {/* Kontak Info */}
            <div className="space-y-4">
              <h4 className="text-xs font-extrabold text-white tracking-wide">Kontak Info</h4>
              <p className="text-xs text-blue-100">halo@projectmatch.ai</p>
              <div className="flex items-center gap-2.5">
                <a
                  href="https://github.com"
                  target="_blank"
                  rel="noreferrer"
                  aria-label="GitHub"
                  className="theme-preserve w-9 h-9 rounded-full bg-white text-[#0B57D0] flex items-center justify-center hover:scale-105 transition-transform shadow-sm"
                >
                  <GithubIcon className="w-4 h-4" />
                </a>
                <a
                  href="https://linkedin.com"
                  target="_blank"
                  rel="noreferrer"
                  aria-label="LinkedIn"
                  className="theme-preserve w-9 h-9 rounded-full bg-white text-[#0B57D0] flex items-center justify-center hover:scale-105 transition-transform shadow-sm"
                >
                  <svg className="w-4 h-4 fill-current" viewBox="0 0 24 24">
                    <path d="M19 3a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h14m-.5 15.5v-5.3a3.26 3.26 0 0 0-3.26-3.26c-.85 0-1.84.52-2.28 1.3v-1.11h-2.79v8.37h2.79v-4.93c0-.77.62-1.4 1.39-1.4a1.4 1.4 0 0 1 1.4 1.4v4.93h2.75M6.88 8.56a1.68 1.68 0 0 0 1.68-1.68c0-.93-.75-1.69-1.68-1.69a1.69 1.69 0 0 0-1.69 1.69c0 .93.76 1.68 1.69 1.68m1.39 9.94v-8.37H5.5v8.37h2.77z" />
                  </svg>
                </a>
                <a
                  href="https://twitter.com"
                  target="_blank"
                  rel="noreferrer"
                  aria-label="X / Twitter"
                  className="theme-preserve w-9 h-9 rounded-full bg-white text-[#0B57D0] flex items-center justify-center hover:scale-105 transition-transform shadow-sm"
                >
                  <svg className="w-3.5 h-3.5 fill-current" viewBox="0 0 24 24">
                    <path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z" />
                  </svg>
                </a>
              </div>
            </div>
          </div>

          <div className="pt-7 flex flex-col sm:flex-row items-center justify-between gap-3 text-xs text-blue-100/85">
            <p>© 2026 ProjectMatch AI. Seluruh hak cipta dilindungi.</p>
            <div className="flex items-center gap-6">
              <span>Privasi Data</span>
              <span>Syarat &amp; Ketentuan</span>
              <span>Dokumentasi API</span>
            </div>
          </div>
        </div>
      </footer>
    </div>
  );
}
