'use client';

import React, { useState, useEffect } from 'react';
import { api } from '@/lib/api-client';
import { AdminStatistics } from '@/types/admin';
import { RefreshCw, Users, Briefcase, Sparkles, Bookmark, CheckCircle2 } from 'lucide-react';

export default function AdminOverviewView() {
  const [stats, setStats] = useState<AdminStatistics | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [isSyncing, setIsSyncing] = useState(false);
  const [syncFeedback, setSyncFeedback] = useState<string | null>(null);

  const fetchStats = async () => {
    setIsLoading(true);
    try {
      const data = await api.admin.getStatistics();
      setStats(data);
    } catch {
      setStats(null);
      setSyncFeedback('Gagal memuat statistik langsung dari server backend.');
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => {
    fetchStats();
  }, []);

  const handleManualSync = async () => {
    setIsSyncing(true);
    setSyncFeedback(null);
    try {
      const res = await api.jobs.syncJobs();
      setSyncFeedback(res.message || 'Sinkronisasi lowongan multi-platform berhasil dijalankan.');
      await fetchStats();
    } catch (e: any) {
      setSyncFeedback(e.message || 'Gagal menyinkronkan data lowongan.');
    } finally {
      setIsSyncing(false);
    }
  };

  return (
    <div className="space-y-8">
      {/* Royal Blue Hero Strip */}
      <div className="bg-[#0B57D0] text-white rounded-[2rem] p-6 sm:p-8 shadow-[0_18px_48px_-16px_rgba(11,87,208,0.45)] relative overflow-hidden flex flex-col md:flex-row md:items-center justify-between gap-6">
        <div className="pointer-events-none absolute -top-24 -right-24 w-80 h-80 bg-sky-400/25 rounded-full blur-3xl" />

        <div className="max-w-xl relative z-10 space-y-2">
          <div className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full bg-white/15 backdrop-blur-md border border-white/25 text-white text-xs font-bold">
            <Sparkles className="w-3.5 h-3.5 text-amber-300" />
            <span>Monitoring &amp; Statistik Agregasi</span>
          </div>
          <h2 className="text-xl sm:text-2xl font-extrabold text-white tracking-tight font-display">
            Dasbor Monitoring Agregasi Lowongan &amp; Talenta
          </h2>
          <p className="text-xs sm:text-sm text-blue-100 mt-1 leading-relaxed">
            Pantau sebaran lowongan pekerjaan riil dari platform LinkedIn, Freelancer.com, Kalibrr, dan Remotive serta interaksi rekomendasi semantik mahasiswa.
          </p>
        </div>

        <div className="relative z-10 shrink-0">
          <button
            type="button"
            onClick={handleManualSync}
            disabled={isSyncing || isLoading}
            className="w-full md:w-auto px-6 py-3 rounded-full bg-[#111827] hover:bg-[#1F2937] text-white font-bold text-xs flex items-center justify-center gap-2 transition-all shadow-md cursor-pointer disabled:opacity-50"
          >
            <RefreshCw className={`w-4 h-4 ${isSyncing ? 'animate-spin' : ''}`} />
            <span>{isSyncing ? 'Menyinkronkan API...' : 'Sinkronkan Job Feed'}</span>
          </button>
        </div>
      </div>

      {syncFeedback && (
        <div className="p-4 rounded-2xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-xs font-bold flex items-center gap-2">
          <CheckCircle2 className="w-4 h-4 text-emerald-600 shrink-0" />
          <span>{syncFeedback}</span>
        </div>
      )}

      {/* 4 Clean Metric Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6">
        <div className="bg-white p-6 rounded-3xl border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] space-y-2">
          <div className="flex items-center justify-between text-slate-500">
            <span className="text-xs font-bold uppercase tracking-wider">Total Mahasiswa</span>
            <Users className="w-4 h-4 text-[#0B57D0]" />
          </div>
          <p className="text-2xl sm:text-3xl font-extrabold text-[#0F172A]">
            {stats?.total_mahasiswa ?? 0}
          </p>
          <p className="text-[11px] text-[#0B57D0] font-bold">
            {stats?.active_users ?? 0} Akun Aktif Terdaftar
          </p>
        </div>

        <div className="bg-white p-6 rounded-3xl border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] space-y-2">
          <div className="flex items-center justify-between text-slate-500">
            <span className="text-xs font-bold uppercase tracking-wider">Lowongan Teragregasi</span>
            <Briefcase className="w-4 h-4 text-[#0284C7]" />
          </div>
          <p className="text-2xl sm:text-3xl font-extrabold text-[#0F172A]">
            {stats?.total_jobs ?? 0}
          </p>
          <p className="text-[11px] text-slate-500 font-semibold">Status Terbuka (Open)</p>
        </div>

        <div className="bg-white p-6 rounded-3xl border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] space-y-2">
          <div className="flex items-center justify-between text-slate-500">
            <span className="text-xs font-bold uppercase tracking-wider">Pencocokan Dihitung</span>
            <Sparkles className="w-4 h-4 text-[#0B57D0]" />
          </div>
          <p className="text-2xl sm:text-3xl font-extrabold text-[#0F172A]">
            {stats?.total_matches_computed ?? 0}
          </p>
          <p className="text-[11px] text-[#0B57D0] font-bold">
            Rata-rata Skor: {Math.round((stats?.average_similarity_score ?? 0.8) * 100)}%
          </p>
        </div>

        <div className="bg-white p-6 rounded-3xl border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] space-y-2">
          <div className="flex items-center justify-between text-slate-500">
            <span className="text-xs font-bold uppercase tracking-wider">Lowongan Disimpan</span>
            <Bookmark className="w-4 h-4 text-[#F97316]" />
          </div>
          <p className="text-2xl sm:text-3xl font-extrabold text-[#0F172A]">
            {stats?.total_bookmarks ?? 0}
          </p>
          <p className="text-[11px] text-[#F97316] font-semibold">Interaksi Minat Mahasiswa</p>
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-12 gap-6">
        <div className="md:col-span-7 bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.08)] space-y-4">
          <h3 className="text-sm font-extrabold uppercase tracking-wider text-[#0F172A]">
            Sebaran Lowongan per Platform Eksternal
          </h3>
          <p className="text-xs text-[#64748B]">
            Distribusi jumlah lowongan riil aktif yang berhasil ditarik dari masing-masing platform.
          </p>

          <div className="space-y-4 pt-2">
            {[
              { key: 'linkedin', label: 'LinkedIn Jobs API', dotClass: 'bg-[#0B57D0]', textClass: 'text-[#0B57D0]', barClass: 'bg-[#0B57D0]' },
              { key: 'freelancer', label: 'Freelancer.com API', dotClass: 'bg-[#38BDF8]', textClass: 'text-[#0284C7]', barClass: 'bg-[#38BDF8]' },
              { key: 'kalibrr', label: 'Kalibrr Jobs API', dotClass: 'bg-[#FB923C]', textClass: 'text-[#F97316]', barClass: 'bg-[#FB923C]' },
              { key: 'remotive', label: 'Remotive Remote API', dotClass: 'bg-[#111827]', textClass: 'text-slate-700', barClass: 'bg-[#111827]' },
            ].map(({ key, label, dotClass, textClass, barClass }) => {
              const count = (stats?.jobs_by_platform as Record<string, number> | undefined)?.[key] ?? 0;
              const pct = stats?.total_jobs ? Math.round((count / stats.total_jobs) * 100) : 0;
              return (
                <div key={key} className="space-y-1.5">
                  <div className="flex justify-between text-xs font-bold">
                    <span className="flex items-center gap-2 text-slate-800">
                      <span className={`w-2.5 h-2.5 rounded-full ${dotClass}`} /> {label}
                    </span>
                    <span className={`font-mono font-bold ${textClass}`}>{count} Lowongan</span>
                  </div>
                  <div className="h-2.5 w-full bg-slate-100 rounded-full overflow-hidden">
                    <div className={`h-full rounded-full ${barClass}`} style={{ width: `${pct}%` }} />
                  </div>
                </div>
              );
            })}
          </div>
        </div>

        <div className="md:col-span-5 bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.08)] space-y-4 flex flex-col justify-between">
          <div>
            <h3 className="text-sm font-extrabold uppercase tracking-wider text-[#0F172A]">
              Kategori Tipe Pekerjaan
            </h3>
            <p className="text-xs text-[#64748B] mt-1">
              Distribusi lowongan Freelance dan Part-Time untuk mahasiswa.
            </p>

            <div className="mt-6 space-y-4">
              <div className="p-4 rounded-2xl bg-[#F8FAFC] border border-slate-100 flex items-center justify-between">
                <div>
                  <p className="text-xs font-extrabold text-[#0F172A]">Freelance (Berbasis Proyek)</p>
                  <p className="text-[11px] text-slate-500">Fleksibel berdasarkan milestone</p>
                </div>
                <span className="text-lg font-extrabold text-[#0B57D0] font-mono">
                  {stats?.jobs_by_type.freelance ?? 0}
                </span>
              </div>

              <div className="p-4 rounded-2xl bg-[#F8FAFC] border border-slate-100 flex items-center justify-between">
                <div>
                  <p className="text-xs font-extrabold text-[#0F172A]">Part-Time (Waktu Paruh)</p>
                  <p className="text-[11px] text-slate-500">Jam kerja terstruktur per minggu</p>
                </div>
                <span className="text-lg font-extrabold text-[#0284C7] font-mono">
                  {stats?.jobs_by_type.part_time ?? 0}
                </span>
              </div>
            </div>
          </div>

          <div className="pt-4 border-t border-slate-100 text-center">
            <span className="text-[11px] font-semibold text-slate-400">
              Infrastruktur Cloud &amp; Mesin AI Aktif
            </span>
          </div>
        </div>
      </div>
    </div>
  );
}
