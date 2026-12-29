'use client';

import React from 'react';
import type { ProjectItem } from '@/lib/data';
import type { MitraApplication, MitraStats } from '@/services/mitraApi';
import type { Student } from '@/services/adminApi';
import type { MitraTab } from './MitraSidebar';
import {
  Briefcase,
  CheckCircle2,
  Users,
  Plus,
  Sparkles,
  Target,
  ArrowRight,
  Radio,
} from 'lucide-react';

interface MitraOverviewViewProps {
  stats: MitraStats;
  projects: ProjectItem[];
  applications: MitraApplication[];
  students: Student[];
  onNavigateTab: (tab: MitraTab) => void;
}

export default function MitraOverviewView({
  stats,
  projects,
  applications,
  students,
  onNavigateTab,
}: MitraOverviewViewProps) {
  const pendingApps = applications.filter((a) => !a.status || a.status === 'REVIEW');
  const acceptedApps = applications.filter((a) => a.status === 'ACCEPTED');

  return (
    <div className="space-y-6">
      {/* Royal Blue Welcome Banner */}
      <div className="bg-[#0B57D0] rounded-[2rem] p-6 sm:p-8 text-white shadow-[0_18px_48px_-16px_rgba(11,87,208,0.45)] relative overflow-hidden flex flex-col md:flex-row md:items-center justify-between gap-6">
        <div className="pointer-events-none absolute -top-24 -right-24 w-80 h-80 bg-sky-400/25 rounded-full blur-3xl" />

        <div className="space-y-2 relative z-10">
          <div className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full bg-white/15 backdrop-blur-md border border-white/25 text-white text-xs font-bold">
            <Sparkles className="w-3.5 h-3.5 text-amber-300" />
            <span>Portal Kemitraan Industri &amp; Riset Terverifikasi</span>
          </div>
          <h2 className="text-xl sm:text-2xl font-extrabold text-white tracking-tight font-display">
            Selamat Datang di Dasbor Rekrutmen Mitra
          </h2>
          <p className="text-xs sm:text-sm text-blue-100 max-w-2xl leading-relaxed">
            Kelola lowongan proyek, tinjau skor kecocokan mahasiswa berbasis AI, dan pilih kandidat terbaik untuk tim Anda.
          </p>
        </div>

        <div className="flex flex-wrap sm:flex-nowrap gap-3 shrink-0 relative z-10">
          <button
            type="button"
            onClick={() => onNavigateTab('post-project')}
            className="px-5 py-2.5 rounded-full bg-white hover:bg-blue-50 text-xs font-extrabold text-[#0F172A] shadow-sm transition-all flex items-center gap-2 cursor-pointer"
          >
            <Plus className="w-4 h-4 text-[#0B57D0]" />
            <span>Pasang Lowongan</span>
          </button>
          <button
            type="button"
            onClick={() => onNavigateTab('applicants')}
            className="px-5 py-2.5 rounded-full bg-[#111827] hover:bg-[#1F2937] text-xs font-bold text-white shadow-sm transition-all flex items-center gap-2 cursor-pointer"
          >
            <Users className="w-4 h-4" />
            <span>Tinjau Pelamar ({pendingApps.length})</span>
          </button>
        </div>
      </div>

      {/* 4 Clean Metric Cards */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-5">
        <div className="bg-white p-5 sm:p-6 rounded-3xl border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)]">
          <div className="flex items-center justify-between">
            <span className="text-xs font-bold text-slate-500">Total Lowongan</span>
            <span className="p-2 bg-[#EFF6FF] text-[#0B57D0] rounded-2xl">
              <Briefcase className="w-4 h-4" />
            </span>
          </div>
          <p className="text-2xl sm:text-3xl font-extrabold text-[#0F172A] mt-2">{stats.totalProjects}</p>
          <p className="text-[11px] text-slate-400 mt-0.5">Lowongan terdaftar</p>
        </div>

        <div className="bg-white p-5 sm:p-6 rounded-3xl border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)]">
          <div className="flex items-center justify-between">
            <span className="text-xs font-bold text-slate-500">Lowongan Aktif</span>
            <span className="p-2 bg-emerald-50 text-emerald-600 rounded-2xl">
              <Radio className="w-4 h-4" />
            </span>
          </div>
          <p className="text-2xl sm:text-3xl font-extrabold text-emerald-600 mt-2">{stats.activeProjects}</p>
          <p className="text-[11px] text-slate-400 mt-0.5">Membuka pendaftaran</p>
        </div>

        <div className="bg-white p-5 sm:p-6 rounded-3xl border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)]">
          <div className="flex items-center justify-between">
            <span className="text-xs font-bold text-slate-500">Pelamar Masuk</span>
            <span className="p-2 bg-amber-50 text-amber-600 rounded-2xl">
              <Users className="w-4 h-4" />
            </span>
          </div>
          <p className="text-2xl sm:text-3xl font-extrabold text-[#F97316] mt-2">{stats.totalApplicants}</p>
          <p className="text-[11px] text-slate-400 mt-0.5">{pendingApps.length} perlu ditinjau</p>
        </div>

        <div className="bg-white p-5 sm:p-6 rounded-3xl border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)]">
          <div className="flex items-center justify-between">
            <span className="text-xs font-bold text-slate-500">Lamaran Diterima</span>
            <span className="p-2 bg-[#EFF6FF] text-[#0B57D0] rounded-2xl">
              <CheckCircle2 className="w-4 h-4" />
            </span>
          </div>
          <p className="text-2xl sm:text-3xl font-extrabold text-[#0B57D0] mt-2">{acceptedApps.length}</p>
          <p className="text-[11px] text-slate-400 mt-0.5">Kandidat lolos seleksi</p>
        </div>
      </div>

      {/* Side-by-Side Lists */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.08)] space-y-4">
          <div className="flex items-center justify-between">
            <div>
              <h3 className="text-sm font-extrabold text-[#0F172A] flex items-center gap-2">
                <Users className="w-4 h-4 text-[#0B57D0]" />
                <span>Pelamar Masuk Terbaru</span>
              </h3>
              <p className="text-xs text-[#64748B]">Kandidat mahasiswa yang baru melamar</p>
            </div>
            <button
              type="button"
              onClick={() => onNavigateTab('applicants')}
              className="text-xs font-bold text-[#0B57D0] hover:underline cursor-pointer inline-flex items-center gap-1"
            >
              <span>Lihat Semua</span>
              <ArrowRight className="w-3.5 h-3.5" />
            </button>
          </div>

          <div className="space-y-2.5">
            {applications.slice(0, 3).map((app) => (
              <div
                key={app.id}
                className="p-4 rounded-2xl bg-[#F8FAFC] border border-slate-100 flex items-center justify-between gap-3 hover:bg-white hover:border-[#93C5FD] transition-all"
              >
                <div className="flex items-center gap-3 min-w-0">
                  <div className="w-10 h-10 rounded-full bg-[#EFF6FF] text-[#0B57D0] font-extrabold text-xs flex items-center justify-center shrink-0 border border-[#BFDBFE]">
                    {(app.studentName || 'RS').split(' ').map((n) => n[0]).join('').slice(0, 2).toUpperCase()}
                  </div>
                  <div className="min-w-0">
                    <p className="text-xs font-bold text-[#0F172A] truncate">{app.studentName || 'Raden Satria'}</p>
                    <p className="text-[11px] text-slate-500 truncate">Melamar: {app.projectTitle}</p>
                  </div>
                </div>
                <span className="text-[11px] font-extrabold text-[#0B57D0] bg-[#EFF6FF] px-3 py-1 rounded-full border border-[#BFDBFE] shrink-0">
                  {app.matchScore}% Match
                </span>
              </div>
            ))}
          </div>
        </div>

        <div className="bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.08)] space-y-4">
          <div className="flex items-center justify-between">
            <div>
              <h3 className="text-sm font-extrabold text-[#0F172A] flex items-center gap-2">
                <Briefcase className="w-4 h-4 text-[#0B57D0]" />
                <span>Lowongan Proyek Anda</span>
              </h3>
              <p className="text-xs text-[#64748B]">Daftar lowongan yang aktif dipublikasikan</p>
            </div>
            <button
              type="button"
              onClick={() => onNavigateTab('my-projects')}
              className="text-xs font-bold text-[#0B57D0] hover:underline cursor-pointer inline-flex items-center gap-1"
            >
              <span>Kelola</span>
              <ArrowRight className="w-3.5 h-3.5" />
            </button>
          </div>

          <div className="space-y-2.5">
            {projects.slice(0, 3).map((proj) => (
              <div
                key={proj.id}
                className="p-4 rounded-2xl bg-[#F8FAFC] border border-slate-100 flex items-center justify-between gap-3 hover:bg-white hover:border-[#93C5FD] transition-all"
              >
                <div className="min-w-0">
                  <p className="text-xs font-bold text-[#0F172A] truncate">{proj.title}</p>
                  <p className="text-[11px] text-slate-500 truncate">
                    {proj.category} • {proj.stipend || 'Rp 4.000.000 / bln'}
                  </p>
                </div>
                <span className="text-[10px] font-bold text-emerald-700 bg-emerald-50 px-2.5 py-1 rounded-full border border-emerald-200 shrink-0">
                  Aktif
                </span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Talents Preview */}
      <div className="bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.08)] space-y-4">
        <div className="flex items-center justify-between">
          <div>
            <h3 className="text-sm font-extrabold text-[#0F172A] flex items-center gap-2">
              <Target className="w-4 h-4 text-[#0B57D0]" />
              <span>Talenta Mahasiswa Unggulan</span>
            </h3>
            <p className="text-xs text-[#64748B]">Eksplorasi mahasiswa terverifikasi yang siap direkrut</p>
          </div>
          <button
            type="button"
            onClick={() => onNavigateTab('talents')}
            className="text-xs font-bold text-[#0B57D0] hover:underline cursor-pointer inline-flex items-center gap-1"
          >
            <span>Lihat Semua</span>
            <ArrowRight className="w-3.5 h-3.5" />
          </button>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
          {students.slice(0, 3).map((stud) => (
            <div
              key={stud.id}
              className="p-4 rounded-2xl bg-[#F8FAFC] border border-slate-100 space-y-2.5 hover:border-[#93C5FD] transition-colors"
            >
              <div className="flex items-center gap-2.5">
                <div className="w-9 h-9 rounded-full bg-[#0B57D0] text-white font-extrabold text-xs flex items-center justify-center shrink-0">
                  {stud.name.split(' ').map((n) => n[0]).join('').slice(0, 2).toUpperCase()}
                </div>
                <div className="min-w-0">
                  <p className="text-xs font-bold text-[#0F172A] truncate">{stud.name}</p>
                  <p className="text-[10px] text-slate-500 truncate">{stud.university}</p>
                </div>
              </div>

              <div className="flex items-center justify-between text-[11px] pt-2 text-slate-600 border-t border-slate-200/70">
                <span>
                  IPK: <strong className="text-[#0F172A]">{stud.gpa || '3.88'}</strong>
                </span>
                <span className="text-emerald-700 font-bold text-[10px] inline-flex items-center gap-1">
                  <CheckCircle2 className="w-3 h-3" /> Terverifikasi
                </span>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
