'use client';

import React, { useState, useEffect } from 'react';
import { JobVacancy } from '@/types/job';
import { api } from '@/lib/api-client';
import { getValidExternalJobUrl, getPlatformBadgeStyle, getPlatformDisplayName } from '@/lib/job-utils';
import JobDetailModal from './JobDetailModal';
import { Search, ExternalLink, Bookmark, Sparkles, Building2, Briefcase, RefreshCw } from 'lucide-react';

export default function JobsExploreView() {
  const [jobs, setJobs] = useState<JobVacancy[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [isSyncing, setIsSyncing] = useState(false);
  const [fetchError, setFetchError] = useState<string | null>(null);
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedPlatform, setSelectedPlatform] = useState('semua');
  const [selectedType, setSelectedType] = useState('semua');
  const [activeModalJob, setActiveModalJob] = useState<JobVacancy | null>(null);

  const handleLiveRefresh = async () => {
    setIsSyncing(true);
    setFetchError(null);
    try {
      await api.jobs.refreshLiveJobs();
    } catch {
      // Lanjutkan memuat daftar lowongan terbaru jika sync sementara sibuk
    } finally {
      await fetchJobs();
      setIsSyncing(false);
    }
  };

  const fetchJobs = async () => {
    setIsLoading(true);
    setFetchError(null);
    try {
      const data = await api.jobs.getJobs({
        platform: selectedPlatform !== 'semua' ? selectedPlatform : undefined,
        job_type: selectedType !== 'semua' ? selectedType : undefined,
      });
      setJobs(data);
    } catch (err: any) {
      setJobs([]);
      setFetchError(err?.message || 'Gagal mengambil data lowongan riil dari server backend.');
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => {
    fetchJobs();
  }, [selectedPlatform, selectedType]);

  const handleBookmarkToggle = async (jobId: string, currentStatus: boolean, e: React.MouseEvent) => {
    e.stopPropagation();
    try {
      if (currentStatus) {
        await api.jobs.removeBookmark(jobId);
      } else {
        await api.jobs.bookmarkJob(jobId);
      }
      setJobs((prev) =>
        prev.map((j) => (j.id === jobId ? { ...j, is_bookmarked: !currentStatus } : j))
      );
    } catch {
      setJobs((prev) =>
        prev.map((j) => (j.id === jobId ? { ...j, is_bookmarked: !currentStatus } : j))
      );
    }
  };

  const filteredJobs = jobs.filter((j) => {
    const q = searchQuery.toLowerCase();
    return (
      j.title.toLowerCase().includes(q) ||
      (j.company_or_client || '').toLowerCase().includes(q) ||
      j.description.toLowerCase().includes(q)
    );
  });

  return (
    <div className="space-y-6">
      <div className="bg-white/85 backdrop-blur-xl rounded-3xl p-6 sm:p-8 border border-white/90 ring-1 ring-slate-200/80 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.1)] space-y-4">
        <div>
          <h2 className="text-xl sm:text-2xl font-extrabold text-[#0F172A] tracking-tight">
            Eksplorasi Lowongan Freelance &amp; Part-Time
          </h2>
          <p className="text-xs sm:text-sm text-[#64748B] mt-1">
            Agregasi multi-platform riil terpadu dari LinkedIn, Freelancer.com, Kalibrr, dan Remotive, diurutkan berdasarkan skor kecocokan semantik AI.
          </p>
        </div>

        {/* Liquid Glass Filter Bar */}
        <div className="flex flex-col md:flex-row gap-3 pt-2">
          <div className="relative flex-1">
            <Search className="w-4 h-4 absolute left-4 top-1/2 -translate-y-1/2 text-[#0B57D0]" />
            <input
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Cari posisi, kata kunci teknologi, atau perusahaan..."
              className="w-full pl-11 pr-4 py-3 rounded-full border border-slate-200 bg-[#F8FAFC] text-xs sm:text-sm text-[#0F172A] focus:bg-white focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0] transition-all"
            />
          </div>

          <div className="flex items-center gap-2 flex-wrap">
            <select
              value={selectedPlatform}
              onChange={(e) => setSelectedPlatform(e.target.value)}
              className="px-4 py-3 rounded-full border border-slate-200 bg-[#F8FAFC] text-xs font-bold text-slate-700 focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0]"
            >
              <option value="semua">Semua Platform</option>
              <option value="linkedin">LinkedIn</option>
              <option value="freelancer">Freelancer.com</option>
              <option value="kalibrr">Kalibrr</option>
              <option value="remotive">Remotive</option>
            </select>

            <select
              value={selectedType}
              onChange={(e) => setSelectedType(e.target.value)}
              className="px-4 py-3 rounded-full border border-slate-200 bg-[#F8FAFC] text-xs font-bold text-slate-700 focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0]"
            >
              <option value="semua">Semua Tipe</option>
              <option value="freelance">Freelance</option>
              <option value="part_time">Part-Time</option>
            </select>

            <button
              type="button"
              onClick={handleLiveRefresh}
              disabled={isSyncing}
              className="p-3 rounded-full border border-slate-200 bg-white hover:border-[#0B57D0] text-slate-600 hover:text-[#0B57D0] transition-colors cursor-pointer disabled:opacity-60"
              title="Tarik Lowongan Riil Terbaru"
            >
              <RefreshCw className={`w-4 h-4 ${isSyncing ? 'animate-spin text-[#0B57D0]' : ''}`} />
            </button>
          </div>
        </div>
      </div>

      {fetchError && (
        <div className="bg-rose-50 border border-rose-200 text-rose-700 rounded-2xl px-4 py-3 text-xs font-semibold">
          {fetchError}
        </div>
      )}

      {isLoading ? (
        <div className="text-center py-12 space-y-3">
          <RefreshCw className="w-6 h-6 animate-spin mx-auto text-[#0B57D0]" />
          <p className="text-xs font-semibold text-slate-500">Memuat agregasi lowongan pekerjaan riil...</p>
        </div>
      ) : filteredJobs.length === 0 ? (
        <div className="bg-white rounded-3xl p-12 text-center border border-slate-200 space-y-3">
          <Briefcase className="w-8 h-8 text-[#0B57D0] mx-auto" />
          <h3 className="font-extrabold text-[#0F172A] text-sm">Tidak ada lowongan yang sesuai kriteria</h3>
          <p className="text-xs text-[#64748B]">
            Coba ubah kata kunci pencarian, reset filter platform, atau klik tombol muat ulang untuk menarik data terbaru.
          </p>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-5 sm:gap-6">
          {filteredJobs.map((job) => {
            const matchScore = job.similarity_score ? Math.round(job.similarity_score * 100) : 85;
            const platformColor = getPlatformBadgeStyle(job.platform_source);

            return (
              <div
                key={job.id}
                onClick={() => setActiveModalJob(job)}
                className="bg-white rounded-3xl p-6 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] hover:shadow-[0_18px_36px_-12px_rgba(11,87,208,0.16)] hover:border-[#93C5FD] hover:-translate-y-1 transition-all cursor-pointer flex flex-col justify-between space-y-4 group"
              >
                <div>
                  <div className="flex items-center justify-between gap-2 mb-3">
                    <div className="flex items-center gap-2">
                      <span className={`px-3 py-1 rounded-full text-[10px] font-bold uppercase tracking-wider border ${platformColor}`}>
                        {getPlatformDisplayName(job.platform_source)}
                      </span>
                      <span className="px-3 py-1 rounded-full text-[10px] font-bold uppercase tracking-wider bg-[#F8FAFC] text-slate-600 border border-slate-200">
                        {job.job_type.replace('_', ' ')}
                      </span>
                    </div>

                    <div className="flex items-center gap-1 px-3 py-1 rounded-full bg-[#EFF6FF] text-[#0B57D0] border border-[#BFDBFE] text-xs font-extrabold">
                      <Sparkles className="w-3.5 h-3.5" />
                      <span>{matchScore}% Match</span>
                    </div>
                  </div>

                  <h3 className="font-extrabold text-base text-[#0F172A] group-hover:text-[#0B57D0] transition-colors line-clamp-2">
                    {job.title}
                  </h3>

                  {job.company_or_client && (
                    <p className="text-xs font-semibold text-[#64748B] mt-1.5 flex items-center gap-1.5">
                      <Building2 className="w-3.5 h-3.5 text-[#0B57D0]" />
                      {job.company_or_client}
                    </p>
                  )}

                  <p className="text-xs text-[#64748B] mt-3 line-clamp-3 leading-relaxed">
                    {job.description}
                  </p>
                </div>

                <div className="pt-4 border-t border-slate-100 flex items-center justify-between gap-3">
                  <div className="text-xs font-extrabold text-[#0F172A]">
                    {job.budget_or_salary || 'Kompetitif'}
                  </div>

                  <div className="flex items-center gap-2" onClick={(e) => e.stopPropagation()}>
                    <button
                      type="button"
                      onClick={(e) => handleBookmarkToggle(job.id, Boolean(job.is_bookmarked), e)}
                      className={`p-2.5 rounded-full border transition-all cursor-pointer ${
                        job.is_bookmarked
                          ? 'bg-amber-50 border-amber-300 text-amber-700'
                          : 'bg-[#F8FAFC] border-slate-200 text-slate-500 hover:border-[#0B57D0]/40 hover:text-[#0B57D0]'
                      }`}
                      title={job.is_bookmarked ? 'Hapus dari Bookmark' : 'Simpan ke Bookmark'}
                    >
                      <Bookmark className={`w-4 h-4 ${job.is_bookmarked ? 'fill-[#F59E0B] text-[#F59E0B]' : ''}`} />
                    </button>

                    <a
                      href={getValidExternalJobUrl(job)}
                      target="_blank"
                      rel="noopener noreferrer"
                      onClick={(e) => e.stopPropagation()}
                      className="px-5 py-2.5 rounded-full bg-[#111827] hover:bg-[#1F2937] text-white font-bold text-xs flex items-center gap-1.5 transition-all"
                    >
                      <span>Lamar</span>
                      <ExternalLink className="w-3.5 h-3.5" />
                    </a>
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      )}

      {activeModalJob && (
        <JobDetailModal
          job={activeModalJob}
          onClose={() => setActiveModalJob(null)}
          onBookmarkToggle={(jobId, isBookmarked) => {
            setJobs((prev) =>
              prev.map((j) => (j.id === jobId ? { ...j, is_bookmarked: isBookmarked } : j))
            );
          }}
        />
      )}
    </div>
  );
}
