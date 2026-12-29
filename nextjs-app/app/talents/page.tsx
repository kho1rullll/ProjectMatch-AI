'use client';

import React, { useState, useMemo } from 'react';
import Link from 'next/link';
import { useAuth } from '@/lib/auth-context';
import { motion, AnimatePresence } from 'framer-motion';
import {
  ArrowLeft,
  Lock,
  LockOpen,
  Search,
  Eye,
  X,
  CheckCircle2,
  Send,
  Terminal,
  Sparkles,
  UserX,
  LogIn,
} from 'lucide-react';

export interface TalentItem {
  id: string;
  name: string;
  nim: string;
  role: string;
  category: 'AI & Machine Learning' | 'Fullstack Web' | 'Cloud & Backend' | 'UI/UX & Design' | 'Mobile & IoT';
  university: string;
  semester: string;
  gpa: string;
  matchScore: number;
  skills: string[];
  bio: string;
  github: {
    username: string;
    repoCount: number;
    commitCount: number;
    topLanguage: string;
  };
  radarStats: {
    aiml: number;
    frontend: number;
    backend: number;
    uiux: number;
    architecture: number;
  };
  badges: string[];
  verified: boolean;
}

const TALENTS_DATA: TalentItem[] = [
  {
    id: 'talent-001',
    name: 'Raden Satria',
    nim: 'V3925028',
    role: 'Fullstack ML & Systems Fellow',
    category: 'AI & Machine Learning',
    university: 'Institut Teknologi Bandung (ITB)',
    semester: 'Semester 6',
    gpa: '3.88 / 4.00',
    matchScore: 98,
    skills: ['Python', 'PyTorch', 'FastAPI', 'Next.js', 'Docker', 'pgvector'],
    bio: 'Fokus pada fine-tuning model LLM lokal dan arsitektur backend asynchronous berkinerja tinggi. Berpengalaman membangun pipeline ekstraksi data rekam medis terenkripsi.',
    github: {
      username: 'radensatria',
      repoCount: 22,
      commitCount: 540,
      topLanguage: 'Python / TypeScript',
    },
    radarStats: { aiml: 94, frontend: 88, backend: 92, uiux: 78, architecture: 86 },
    badges: ['Top 2% Match', 'Verified Coder', 'Open Source Contributor'],
    verified: true,
  },
  {
    id: 'talent-002',
    name: 'Sarah Althea',
    nim: '13521045',
    role: 'Computer Vision & Deep Learning Specialist',
    category: 'AI & Machine Learning',
    university: 'Institut Teknologi Bandung (ITB)',
    semester: 'Semester 8',
    gpa: '3.92 / 4.00',
    matchScore: 96,
    skills: ['PyTorch', 'YOLOv8', 'OpenCV', 'TensorRT', 'Python', 'CUDA'],
    bio: 'Peneliti pemrosesan citra medis dan edge AI inspection. Menulis implementasi deteksi cacat mutu mikro pada perakitan manufaktur dengan latensi sub-15ms.',
    github: {
      username: 'sarahalthea',
      repoCount: 19,
      commitCount: 620,
      topLanguage: 'Python / C++',
    },
    radarStats: { aiml: 98, frontend: 62, backend: 80, uiux: 60, architecture: 84 },
    badges: ['Dean’s Honor List', 'AI Hackathon Finalist', 'Research Fellow'],
    verified: true,
  },
  {
    id: 'talent-003',
    name: 'Budi Pratama',
    nim: '2106721900',
    role: 'Distributed Systems & Cloud Architect',
    category: 'Cloud & Backend',
    university: 'Universitas Indonesia (UI)',
    semester: 'Semester 6',
    gpa: '3.84 / 4.00',
    matchScore: 95,
    skills: ['Go / Golang', 'Kafka', 'Kubernetes', 'PostgreSQL', 'gRPC', 'Redis'],
    bio: 'Mengembangkan arsitektur financial ledger dengan idempotency key, streaming event Kafka berkekuatan 12,000 QPS, dan fault-tolerant replication database.',
    github: {
      username: 'budipratama-dev',
      repoCount: 31,
      commitCount: 890,
      topLanguage: 'Go',
    },
    radarStats: { aiml: 55, frontend: 60, backend: 96, uiux: 45, architecture: 98 },
    badges: ['CKA Certified', 'High-Throughput Expert', 'Backend Core'],
    verified: true,
  },
  {
    id: 'talent-004',
    name: 'Nabila Putri Azzahra',
    nim: 'V3925044',
    role: 'Modern Frontend & Web Interaction Lead',
    category: 'Fullstack Web',
    university: 'Universitas Sebelas Maret (UNS)',
    semester: 'Semester 6',
    gpa: '3.82 / 4.00',
    matchScore: 94,
    skills: ['Next.js 16', 'TypeScript', 'Tailwind CSS', 'Framer Motion', 'Prisma', 'REST/GraphQL'],
    bio: 'Membangun antarmuka web performan tinggi dengan transisi kinetik 60fps, server components Next.js, dan arsitektur design tokens terstandarisasi.',
    github: {
      username: 'nabilaputri',
      repoCount: 26,
      commitCount: 670,
      topLanguage: 'TypeScript',
    },
    radarStats: { aiml: 65, frontend: 96, backend: 84, uiux: 90, architecture: 78 },
    badges: ['UI Engineering Lead', 'WCAG Specialist', 'Hackathon Winner'],
    verified: true,
  },
  {
    id: 'talent-005',
    name: 'Dewi Anggraini',
    nim: '17520032',
    role: 'Product Designer & HCI Researcher',
    category: 'UI/UX & Design',
    university: 'Institut Teknologi Bandung (ITB)',
    semester: 'Semester 8',
    gpa: '3.89 / 4.00',
    matchScore: 92,
    skills: ['Figma', 'UI/UX Design', 'Design Systems', 'Interactive Prototyping', 'User Research'],
    bio: 'Menciptakan alur pengguna intuitif untuk platform SaaS enterprise dan dashboard telemetri IoT. Berfokus pada cognitive load reduction dan micro-interactions.',
    github: {
      username: 'dewi-design',
      repoCount: 14,
      commitCount: 310,
      topLanguage: 'Design / HTML/CSS',
    },
    radarStats: { aiml: 40, frontend: 82, backend: 52, uiux: 98, architecture: 70 },
    badges: ['Figma Community Creator', 'UX Benchmark Specialist', 'Design Sprint Lead'],
    verified: true,
  },
  {
    id: 'talent-006',
    name: 'Kevin Sanjaya',
    nim: '20/463200/TK/51200',
    role: 'Smart IoT & Embedded Telemetry Engineer',
    category: 'Mobile & IoT',
    university: 'Universitas Gadjah Mada (UGM)',
    semester: 'Semester 6',
    gpa: '3.76 / 4.00',
    matchScore: 91,
    skills: ['C/C++', 'ESP32', 'FreeRTOS', 'MQTT', 'Python', 'PCB Design', 'Edge AI'],
    bio: 'Merancang kiosk cerdas kampus dan modul akuisisi sensor lingkungan berdaya rendah dengan enkripsi hardware dan sinkronisasi cloud real-time.',
    github: {
      username: 'kevinsanjaya-iot',
      repoCount: 18,
      commitCount: 440,
      topLanguage: 'C++ / C',
    },
    radarStats: { aiml: 72, frontend: 52, backend: 82, uiux: 44, architecture: 88 },
    badges: ['Hardware Hacker', 'RFID Kiosk Lead', 'Robotics Champion'],
    verified: true,
  },
];

const CATEGORIES = [
  'Semua Bidang',
  'AI & Machine Learning',
  'Fullstack Web',
  'Cloud & Backend',
  'UI/UX & Design',
  'Mobile & IoT',
] as const;

export default function TalentsDirectoryPage() {
  const { user } = useAuth();

  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState<string>('Semua Bidang');
  const [selectedTalent, setSelectedTalent] = useState<TalentItem | null>(null);
  const [showAuthGateModal, setShowAuthGateModal] = useState(false);
  const [collaborateSuccess, setCollaborateSuccess] = useState<string | null>(null);

  const filteredTalents = useMemo(() => {
    return TALENTS_DATA.filter((talent) => {
      const matchesCategory =
        selectedCategory === 'Semua Bidang' || talent.category === selectedCategory;
      const q = searchQuery.toLowerCase().trim();
      const matchesQuery =
        !q ||
        talent.name.toLowerCase().includes(q) ||
        talent.university.toLowerCase().includes(q) ||
        talent.role.toLowerCase().includes(q) ||
        talent.skills.some((s) => s.toLowerCase().includes(q));

      return matchesCategory && matchesQuery;
    });
  }, [searchQuery, selectedCategory]);

  const handleOpenTalentDetail = (talent: TalentItem) => {
    setSelectedTalent(talent);
    if (!user) {
      setShowAuthGateModal(true);
    }
  };

  const handleSendCollaboration = () => {
    if (!selectedTalent) return;
    setCollaborateSuccess(`Undangan kolaborasi resmi berhasil dikirim ke ${selectedTalent.name}.`);
    setTimeout(() => {
      setCollaborateSuccess(null);
    }, 3500);
  };

  return (
    <div className="min-h-screen pb-24 relative overflow-x-hidden">
      {/* Header Section */}
      <section className="relative z-10 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-10 pb-8">
        <div className="flex items-center justify-between gap-4 mb-6">
          <Link
            href="/"
            className="inline-flex items-center gap-2 text-xs font-bold text-slate-500 hover:text-[#0B57D0] transition-colors"
          >
            <ArrowLeft className="w-4 h-4" />
            <span>Kembali ke Beranda</span>
          </Link>

          {user ? (
            <div className="flex items-center gap-2 text-xs text-slate-600 bg-white border border-slate-200 px-3.5 py-1.5 rounded-full shadow-2xs">
              <span className="w-2 h-2 rounded-full bg-emerald-500" />
              <span>
                Masuk sebagai: <strong className="text-[#0F172A]">{user.name || user.email}</strong>
              </span>
            </div>
          ) : (
            <Link
              href="/auth"
              className="inline-flex items-center gap-1.5 text-xs font-bold text-[#0B57D0] bg-[#EFF6FF] hover:bg-[#DBEAFE] border border-[#BFDBFE] px-3.5 py-1.5 rounded-full transition-all"
            >
              <LockOpen className="w-3.5 h-3.5" />
              <span>Masuk untuk Akses Penuh</span>
            </Link>
          )}
        </div>

        <div className="space-y-4 max-w-3xl">
          <span className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-[#EFF6FF] border border-[#BFDBFE] text-[#0B57D0] text-xs font-bold">
            <Sparkles className="w-3.5 h-3.5" />
            <span>Direktori Talenta Kampus Terverifikasi</span>
          </span>

          <h1 className="text-3xl sm:text-4xl lg:text-5xl font-extrabold text-[#0F172A] tracking-tight leading-tight font-display">
            Temukan Talenta Kampus &amp;{' '}
            <span className="text-[#0B57D0]">Inovator Digital</span>
          </h1>

          <p className="text-sm sm:text-base text-[#64748B] leading-relaxed">
            Eksplorasi profil mahasiswa dan kandidat peneliti teknologi dari berbagai perguruan tinggi unggulan. Masuk ke akun Anda untuk melihat audit repositori GitHub, radar kompetensi 5D, dan mengirim undangan kolaborasi.
          </p>
        </div>

        {/* Liquid Glass Search & Filter Controls */}
        <div className="mt-8 space-y-4 bg-white/80 backdrop-blur-xl border border-white/90 ring-1 ring-slate-200/80 rounded-3xl p-4 sm:p-6 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.1)]">
          <div className="relative">
            <Search className="w-4 h-4 absolute left-4 top-1/2 -translate-y-1/2 text-[#0B57D0]" />
            <input
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Cari talenta berdasarkan nama, kampus (ITB, UI, UNS), atau keahlian (Python, Next.js, PyTorch)..."
              className="w-full pl-11 pr-16 py-3.5 bg-[#F8FAFC] border border-slate-200 rounded-full text-xs sm:text-sm text-[#0F172A] placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0] focus:bg-white transition-all"
            />
            {searchQuery && (
              <button
                type="button"
                onClick={() => setSearchQuery('')}
                className="absolute right-4 top-1/2 -translate-y-1/2 text-xs font-bold text-slate-400 hover:text-slate-700 cursor-pointer"
              >
                Hapus
              </button>
            )}
          </div>

          <div className="flex items-center gap-2 overflow-x-auto pb-1 no-scrollbar">
            {CATEGORIES.map((cat) => {
              const isSelected = selectedCategory === cat;
              return (
                <button
                  key={cat}
                  type="button"
                  onClick={() => setSelectedCategory(cat)}
                  className={`px-4 py-2 rounded-full text-xs font-bold whitespace-nowrap transition-all cursor-pointer ${
                    isSelected
                      ? 'bg-[#0B57D0] text-white shadow-xs'
                      : 'bg-[#F8FAFC] text-slate-600 border border-slate-200 hover:border-[#93C5FD] hover:text-[#0B57D0]'
                  }`}
                >
                  {cat}
                </button>
              );
            })}
          </div>

          <div className="flex items-center justify-between text-xs text-slate-500 pt-2 border-t border-slate-100">
            <span>
              Menampilkan <strong className="text-[#0F172A]">{filteredTalents.length} talenta mahasiswa</strong> terverifikasi
            </span>
            <span className="font-mono text-[#0B57D0] font-bold text-[11px]">
              Status: 100% Terverifikasi Akademik
            </span>
          </div>
        </div>
      </section>

      {/* Talents Grid */}
      <section className="relative z-10 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 mt-2">
        {filteredTalents.length === 0 ? (
          <div className="bg-white rounded-3xl p-12 text-center border border-slate-200 max-w-lg mx-auto space-y-3">
            <UserX className="w-10 h-10 text-slate-300 mx-auto" />
            <h3 className="text-base font-extrabold text-[#0F172A]">Tidak Ada Talenta Ditemukan</h3>
            <p className="text-xs text-[#64748B]">Coba ubah kata kunci pencarian atau kategori bidang Anda.</p>
            <button
              type="button"
              onClick={() => {
                setSearchQuery('');
                setSelectedCategory('Semua Bidang');
              }}
              className="mt-2 px-5 py-2.5 rounded-full bg-[#111827] text-white text-xs font-bold hover:bg-[#1F2937] cursor-pointer"
            >
              Reset Filter
            </button>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {filteredTalents.map((talent) => (
              <motion.div
                key={talent.id}
                whileHover={{ y: -4 }}
                transition={{ duration: 0.2 }}
                className="bg-white rounded-3xl p-6 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] hover:shadow-[0_18px_36px_-12px_rgba(11,87,208,0.16)] hover:border-[#93C5FD] transition-all flex flex-col justify-between space-y-5 group"
              >
                <div className="space-y-4">
                  <div className="flex items-start justify-between gap-3">
                    <div className="flex items-center gap-3">
                      <div className="w-12 h-12 rounded-2xl bg-[#0B57D0] text-white font-extrabold text-sm flex items-center justify-center shrink-0 shadow-xs">
                        {talent.name.split(' ').map((n) => n[0]).join('').slice(0, 2).toUpperCase()}
                      </div>
                      <div>
                        <h3 className="font-extrabold text-[#0F172A] text-sm group-hover:text-[#0B57D0] transition-colors">
                          {talent.name}
                        </h3>
                        <p className="text-[11px] font-semibold text-slate-500 line-clamp-1">
                          {talent.university}
                        </p>
                      </div>
                    </div>

                    <span className="text-[10px] font-extrabold px-2.5 py-1 rounded-full bg-[#EFF6FF] text-[#0B57D0] border border-[#BFDBFE] font-mono shrink-0">
                      {talent.matchScore}% Match
                    </span>
                  </div>

                  <div className="p-3.5 bg-[#F8FAFC] rounded-2xl border border-slate-100 text-xs">
                    <p className="font-bold text-[#0F172A]">{talent.role}</p>
                    <p className="text-[11px] text-[#64748B] mt-1 line-clamp-2 leading-relaxed">
                      {talent.bio}
                    </p>
                  </div>

                  <div className="space-y-1.5">
                    <p className="text-[10px] font-bold text-slate-400 uppercase tracking-wider">Keahlian Utama</p>
                    <div className="flex flex-wrap gap-1.5">
                      {talent.skills.slice(0, 4).map((skill) => (
                        <span
                          key={skill}
                          className="px-2.5 py-1 rounded-full bg-[#F8FAFC] text-slate-700 text-[11px] font-semibold border border-slate-200"
                        >
                          {skill}
                        </span>
                      ))}
                      {talent.skills.length > 4 && (
                        <span className="px-2.5 py-1 rounded-full bg-[#EFF6FF] text-[#0B57D0] text-[11px] font-bold">
                          +{talent.skills.length - 4}
                        </span>
                      )}
                    </div>
                  </div>

                  <div className="grid grid-cols-2 gap-2.5 pt-2 border-t border-slate-100 text-[11px]">
                    <div className="p-2.5 rounded-2xl bg-[#F8FAFC] text-slate-600">
                      <span className="text-slate-400 block text-[10px]">Indeks Prestasi</span>
                      <strong className="text-[#0F172A] font-mono">{talent.gpa}</strong>
                    </div>
                    <div className="p-2.5 rounded-2xl bg-[#F8FAFC] text-slate-600">
                      <span className="text-slate-400 block text-[10px]">Aktivitas GitHub</span>
                      <strong className="text-[#0F172A] font-mono">{talent.github.repoCount} Repos</strong>
                    </div>
                  </div>
                </div>

                <button
                  type="button"
                  onClick={() => handleOpenTalentDetail(talent)}
                  className={`w-full py-3 px-4 rounded-full text-xs font-bold flex items-center justify-center gap-2 transition-all cursor-pointer ${
                    user
                      ? 'bg-[#111827] hover:bg-[#1F2937] text-white'
                      : 'bg-[#EFF6FF] hover:bg-[#0B57D0] text-[#0B57D0] hover:text-white border border-[#BFDBFE]'
                  }`}
                >
                  {user ? <Eye className="w-4 h-4" /> : <Lock className="w-4 h-4" />}
                  <span>{user ? 'Lihat Profil Lengkap & Kontak' : 'Lihat Detail (Perlu Masuk)'}</span>
                </button>
              </motion.div>
            ))}
          </div>
        )}
      </section>

      {/* AUTH GATE MODAL */}
      <AnimatePresence>
        {showAuthGateModal && selectedTalent && (
          <div className="fixed inset-0 z-50 flex items-center justify-center px-4 overflow-y-auto">
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              onClick={() => setShowAuthGateModal(false)}
              className="fixed inset-0 bg-slate-950/50 backdrop-blur-md"
            />

            <motion.div
              initial={{ opacity: 0, scale: 0.96, y: 16 }}
              animate={{ opacity: 1, scale: 1, y: 0 }}
              exit={{ opacity: 0, scale: 0.96, y: 16 }}
              className="relative w-full max-w-lg bg-white/95 backdrop-blur-xl rounded-[2rem] p-6 sm:p-8 shadow-2xl border border-white/90 ring-1 ring-slate-200 z-10 space-y-6"
            >
              <button
                type="button"
                onClick={() => setShowAuthGateModal(false)}
                className="absolute top-5 right-5 w-8 h-8 rounded-full bg-slate-100 hover:bg-slate-200 text-slate-500 flex items-center justify-center cursor-pointer"
                aria-label="Tutup"
              >
                <X className="w-4 h-4" />
              </button>

              <div className="w-14 h-14 rounded-2xl bg-[#EFF6FF] border border-[#BFDBFE] text-[#0B57D0] flex items-center justify-center">
                <Lock className="w-6 h-6" />
              </div>

              <div className="space-y-2">
                <span className="inline-block text-[11px] font-bold text-white bg-[#0B57D0] px-3 py-1 rounded-full">
                  Akses Terproteksi Akademik
                </span>
                <h3 className="text-xl sm:text-2xl font-extrabold text-[#0F172A] tracking-tight">
                  Masuk untuk Mengakses Profil Lengkap
                </h3>
                <p className="text-xs sm:text-sm text-[#64748B] leading-relaxed">
                  Untuk melindungi privasi data mahasiswa, audit commit GitHub, dan kontak langsung{' '}
                  <strong className="text-[#0F172A]">{selectedTalent.name}</strong>, silakan masuk ke akun Anda.
                </p>
              </div>

              <div className="bg-[#F8FAFC] rounded-2xl p-4 border border-slate-200/80 space-y-2.5 text-xs text-slate-700">
                <div className="flex items-center gap-2">
                  <CheckCircle2 className="w-4 h-4 text-[#0B57D0] shrink-0" />
                  <span><strong>Matriks Radar 5D:</strong> Analisis AI/ML, Backend, UI/UX, &amp; Arsitektur.</span>
                </div>
                <div className="flex items-center gap-2">
                  <CheckCircle2 className="w-4 h-4 text-[#0B57D0] shrink-0" />
                  <span><strong>Audit Repositori:</strong> Rincian {selectedTalent.github.repoCount} repositori &amp; {selectedTalent.github.commitCount} komit GitHub.</span>
                </div>
                <div className="flex items-center gap-2">
                  <CheckCircle2 className="w-4 h-4 text-[#0B57D0] shrink-0" />
                  <span><strong>Tawaran Proyek:</strong> Saluran langsung mengirim undangan kolaborasi riset.</span>
                </div>
              </div>

              <div className="space-y-2.5 pt-1">
                <Link
                  href="/auth?redirect=/talents"
                  className="w-full py-3.5 rounded-full bg-[#111827] hover:bg-[#1F2937] text-white text-xs sm:text-sm font-bold flex items-center justify-center gap-2 transition-all"
                >
                  <LogIn className="w-4 h-4" />
                  <span>Masuk ke Akun Anda</span>
                </Link>

                <Link
                  href="/auth?register=true&redirect=/talents"
                  className="w-full py-3 rounded-full bg-white hover:bg-[#F8FAFC] text-[#0F172A] text-xs sm:text-sm font-bold border border-slate-200 flex items-center justify-center transition-all"
                >
                  Daftar Akun Baru (Gratis)
                </Link>

                <button
                  type="button"
                  onClick={() => setShowAuthGateModal(false)}
                  className="w-full py-2 text-xs font-semibold text-slate-400 hover:text-slate-600 cursor-pointer"
                >
                  Tetap di Pratinjau Publik
                </button>
              </div>
            </motion.div>
          </div>
        )}
      </AnimatePresence>

      {/* FULL TALENT PROFILE MODAL */}
      <AnimatePresence>
        {user && selectedTalent && !showAuthGateModal && (
          <div className="fixed inset-0 z-50 flex items-center justify-center px-4 overflow-y-auto">
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              onClick={() => setSelectedTalent(null)}
              className="fixed inset-0 bg-slate-950/50 backdrop-blur-md"
            />

            <motion.div
              initial={{ opacity: 0, scale: 0.96, y: 16 }}
              animate={{ opacity: 1, scale: 1, y: 0 }}
              exit={{ opacity: 0, scale: 0.96, y: 16 }}
              className="relative w-full max-w-2xl bg-white/95 backdrop-blur-xl rounded-[2rem] p-6 sm:p-8 shadow-2xl border border-white/90 ring-1 ring-slate-200 z-10 space-y-6 max-h-[90vh] overflow-y-auto"
            >
              <button
                type="button"
                onClick={() => setSelectedTalent(null)}
                className="absolute top-5 right-5 w-8 h-8 rounded-full bg-slate-100 hover:bg-slate-200 text-slate-500 flex items-center justify-center cursor-pointer"
                aria-label="Tutup"
              >
                <X className="w-4 h-4" />
              </button>

              <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 pb-4 border-b border-slate-100 pr-8">
                <div className="flex items-center gap-4">
                  <div className="w-14 h-14 rounded-2xl bg-[#0B57D0] text-white font-extrabold text-base flex items-center justify-center shrink-0">
                    {selectedTalent.name.split(' ').map((n) => n[0]).join('').slice(0, 2).toUpperCase()}
                  </div>
                  <div>
                    <div className="flex items-center gap-2 flex-wrap">
                      <h3 className="text-xl font-extrabold text-[#0F172A]">{selectedTalent.name}</h3>
                      <span className="text-[10px] font-bold text-emerald-700 bg-emerald-50 px-2.5 py-0.5 rounded-full border border-emerald-200 inline-flex items-center gap-1">
                        <CheckCircle2 className="w-3 h-3" /> Terverifikasi
                      </span>
                    </div>
                    <p className="text-xs text-slate-600 font-medium">{selectedTalent.role}</p>
                    <p className="text-[11px] text-[#0B57D0] font-semibold">
                      {selectedTalent.university} • {selectedTalent.semester}
                    </p>
                  </div>
                </div>

                <span className="text-xs font-mono font-extrabold px-3.5 py-1.5 rounded-full bg-[#EFF6FF] text-[#0B57D0] border border-[#BFDBFE]">
                  Skor Match: {selectedTalent.matchScore}%
                </span>
              </div>

              {collaborateSuccess && (
                <div className="p-3.5 bg-emerald-50 border border-emerald-200 text-emerald-800 text-xs font-bold rounded-2xl flex items-center gap-2">
                  <CheckCircle2 className="w-4 h-4 text-emerald-600 shrink-0" />
                  <span>{collaborateSuccess}</span>
                </div>
              )}

              <div className="space-y-2">
                <h4 className="text-xs font-extrabold text-[#0F172A] uppercase tracking-wider">Ringkasan Profil &amp; Riset</h4>
                <p className="text-xs sm:text-sm text-[#64748B] leading-relaxed bg-[#F8FAFC] p-4 rounded-2xl border border-slate-100">
                  {selectedTalent.bio}
                </p>
              </div>

              <div className="space-y-3">
                <h4 className="text-xs font-extrabold text-[#0F172A] uppercase tracking-wider">
                  Matriks Radar Kompetensi 5D (Inferensi AI)
                </h4>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  {[
                    { label: 'AI & Machine Learning', value: selectedTalent.radarStats.aiml, color: 'bg-[#0B57D0]', text: 'text-[#0B57D0]' },
                    { label: 'Backend & Distributed', value: selectedTalent.radarStats.backend, color: 'bg-[#0284C7]', text: 'text-[#0284C7]' },
                    { label: 'Frontend & Web Interaktif', value: selectedTalent.radarStats.frontend, color: 'bg-[#38BDF8]', text: 'text-sky-600' },
                    { label: 'Arsitektur Sistem', value: selectedTalent.radarStats.architecture, color: 'bg-[#F97316]', text: 'text-[#F97316]' },
                  ].map((metric) => (
                    <div key={metric.label} className="p-3.5 bg-[#F8FAFC] rounded-2xl space-y-1.5 border border-slate-100">
                      <div className="flex justify-between text-xs font-bold text-slate-700">
                        <span>{metric.label}</span>
                        <span className={`font-mono ${metric.text}`}>{metric.value}%</span>
                      </div>
                      <div className="w-full h-2 bg-slate-200/80 rounded-full overflow-hidden">
                        <div className={`h-full ${metric.color} rounded-full`} style={{ width: `${metric.value}%` }} />
                      </div>
                    </div>
                  ))}
                </div>
              </div>

              <div className="bg-[#111827] text-white p-5 rounded-3xl space-y-3">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <Terminal className="w-4 h-4 text-sky-400" />
                    <span className="text-xs font-bold font-mono">github.com/{selectedTalent.github.username}</span>
                  </div>
                  <span className="text-[10px] font-mono text-slate-400">Repo Vektor Terhubung</span>
                </div>
                <div className="grid grid-cols-3 gap-3 text-center border-t border-white/10 pt-3">
                  <div>
                    <div className="text-lg font-mono font-extrabold text-white">{selectedTalent.github.repoCount}</div>
                    <span className="text-[10px] text-slate-400">Total Repositori</span>
                  </div>
                  <div>
                    <div className="text-lg font-mono font-extrabold text-sky-400">{selectedTalent.github.commitCount}+</div>
                    <span className="text-[10px] text-slate-400">Komit Terverifikasi</span>
                  </div>
                  <div>
                    <div className="text-xs font-mono font-extrabold text-white mt-1.5">{selectedTalent.github.topLanguage}</div>
                    <span className="text-[10px] text-slate-400">Bahasa Dominan</span>
                  </div>
                </div>
              </div>

              <div className="flex flex-wrap items-center justify-between gap-3 pt-3 border-t border-slate-100">
                <span className="text-xs text-slate-500">
                  NIM: <strong className="text-[#0F172A]">{selectedTalent.nim}</strong> • IPK: <strong className="text-[#0F172A]">{selectedTalent.gpa}</strong>
                </span>

                <button
                  type="button"
                  onClick={handleSendCollaboration}
                  className="px-6 py-3 rounded-full bg-[#111827] hover:bg-[#1F2937] text-white text-xs font-bold shadow-sm transition-all cursor-pointer inline-flex items-center gap-2"
                >
                  <Send className="w-3.5 h-3.5" />
                  <span>Ajak Kolaborasi Proyek</span>
                </button>
              </div>
            </motion.div>
          </div>
        )}
      </AnimatePresence>
    </div>
  );
}
