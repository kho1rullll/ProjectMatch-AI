'use client';

import React, { useState, useEffect } from 'react';
import { JobVacancy } from '@/types/job';
import { api } from '@/lib/api-client';
import { getValidExternalJobUrl, getPlatformDisplayName, getPlatformBadgeStyle } from '@/lib/job-utils';
import CompetencyRadarChart from './CompetencyRadarChart';
import { ExternalLink, Bookmark, X, Building2, Briefcase, Wallet, Sparkles } from 'lucide-react';

interface JobDetailModalProps {
  job: JobVacancy | null;
  onClose: () => void;
  onBookmarkToggle?: (jobId: string, isBookmarked: boolean) => void;
}

export default function JobDetailModal({
  job,
  onClose,
  onBookmarkToggle,
}: JobDetailModalProps) {
  const [matchDetail, setMatchDetail] = useState<any>(null);
  const [isBookmarked, setIsBookmarked] = useState(job?.is_bookmarked ?? false);
  const [isBookmarking, setIsBookmarking] = useState(false);

  useEffect(() => {
    if (job) {
      setIsBookmarked(job.is_bookmarked ?? false);
      api.matching.getMatchDetail(job.id)
        .then((data) => setMatchDetail(data))
        .catch(() => {});
    }
  }, [job]);

  if (!job) return null;

  const handleToggleBookmark = async () => {
    setIsBookmarking(true);
    try {
      if (isBookmarked) {
        await api.jobs.removeBookmark(job.id);
        setIsBookmarked(false);
        onBookmarkToggle?.(job.id, false);
      } else {
        await api.jobs.bookmarkJob(job.id);
        setIsBookmarked(true);
        onBookmarkToggle?.(job.id, true);
      }
    } catch {
      setIsBookmarked(!isBookmarked);
      onBookmarkToggle?.(job.id, !isBookmarked);
    } finally {
      setIsBookmarking(false);
    }
  };

  const platformBadgeColor = getPlatformBadgeStyle(job.platform_source);
  const matchPct = matchDetail?.match_percentage || (job.similarity_score ? Math.round(job.similarity_score * 100) : 85);

  return (
    <div className="fixed inset-0 z-50 bg-slate-950/50 backdrop-blur-md flex items-center justify-center p-4 overflow-y-auto">
      <div className="bg-white/95 backdrop-blur-xl rounded-[2rem] max-w-4xl w-full max-h-[90vh] overflow-y-auto border border-white/90 ring-1 ring-slate-200/80 shadow-[0_25px_64px_rgba(11,87,208,0.2)] relative">
        <button
          type="button"
          onClick={onClose}
          className="absolute top-5 right-5 p-2.5 rounded-full bg-slate-100 hover:bg-slate-200 text-slate-500 hover:text-slate-900 transition-all cursor-pointer z-10"
          aria-label="Tutup modal"
        >
          <X className="w-5 h-5" />
        </button>

        {/* Modal Header */}
        <div className="p-6 sm:p-8 border-b border-slate-100 pr-16">
          <div className="flex flex-wrap items-center gap-2 mb-3">
            <span className={`px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wider border ${platformBadgeColor}`}>
              {getPlatformDisplayName(job.platform_source)}
            </span>
            <span className="px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wider bg-[#F8FAFC] text-slate-700 border border-slate-200">
              {job.job_type.replace('_', ' ')}
            </span>
            <div className="sm:ml-auto flex items-center gap-1.5 px-3.5 py-1 rounded-full bg-[#EFF6FF] border border-[#BFDBFE] text-[#0B57D0] text-xs font-extrabold">
              <Sparkles className="w-3.5 h-3.5" />
              <span>AI Match: {matchPct}%</span>
            </div>
          </div>

          <h2 className="text-xl sm:text-2xl font-extrabold text-[#0F172A] tracking-tight">
            {job.title}
          </h2>

          <div className="flex flex-wrap items-center gap-4 mt-3 text-xs sm:text-sm text-[#64748B] font-medium">
            {job.company_or_client && (
              <span className="flex items-center gap-1.5">
                <Building2 className="w-4 h-4 text-[#0B57D0]" />
                {job.company_or_client}
              </span>
            )}
            {job.budget_or_salary && (
              <span className="flex items-center gap-1.5 text-[#0F172A] font-extrabold">
                <Wallet className="w-4 h-4 text-[#0B57D0]" />
                {job.budget_or_salary}
              </span>
            )}
            <span className="flex items-center gap-1.5">
              <Briefcase className="w-4 h-4 text-slate-400" />
              Status: <span className="font-bold text-[#0F172A] uppercase text-xs">{job.status}</span>
            </span>
          </div>
        </div>

        {/* Body */}
        <div className="p-6 sm:p-8 space-y-8">
          <div className="space-y-3">
            <div className="flex items-center justify-between">
              <h3 className="text-xs font-extrabold uppercase tracking-wider text-[#0F172A]">
                Visualisasi Radar Overlay
              </h3>
              <span className="text-xs text-[#64748B] font-medium">
                Portofolio Anda vs Kualifikasi Lowongan
              </span>
            </div>

            <CompetencyRadarChart
              comparisonTitle={`Syarat ${job.title.slice(0, 20)}...`}
              comparisonData={job.extracted_skills?.radar_requirements}
              scoreBreakdown={matchDetail?.score_breakdown}
            />
          </div>

          <div className="grid grid-cols-1 md:grid-cols-12 gap-6">
            <div className="md:col-span-8 space-y-3">
              <h4 className="text-xs font-extrabold uppercase tracking-wider text-slate-700">
                Deskripsi Lengkap Lowongan
              </h4>
              <p className="text-xs sm:text-sm text-[#64748B] leading-relaxed whitespace-pre-line bg-[#F8FAFC] p-5 rounded-3xl border border-slate-200/80">
                {job.description}
              </p>
            </div>

            <div className="md:col-span-4 space-y-4">
              <div className="p-5 bg-[#EFF6FF] border border-[#BFDBFE] rounded-3xl space-y-3">
                <h4 className="text-xs font-extrabold uppercase tracking-wider text-[#0B57D0] flex items-center gap-1.5">
                  <Sparkles className="w-3.5 h-3.5" />
                  <span>Ringkasan AI Match</span>
                </h4>
                <p className="text-xs text-slate-700 leading-relaxed font-medium">
                  {matchDetail?.summary_reason ||
                    `Kemiripan semantik ${matchPct}% menunjukkan kesesuaian kuat repositori GitHub Anda dengan kebutuhan proyek ini.`}
                </p>
                {job.extracted_skills?.estimated_duration && (
                  <div className="pt-2 border-t border-[#BFDBFE] text-xs">
                    <span className="text-slate-500 block text-[10px]">Estimasi Durasi:</span>
                    <span className="font-bold text-[#0F172A]">{job.extracted_skills.estimated_duration}</span>
                  </div>
                )}
              </div>
            </div>
          </div>
        </div>

        {/* Footer Actions */}
        <div className="p-6 border-t border-slate-100 bg-[#F8FAFC] rounded-b-[2rem] flex flex-col sm:flex-row items-center justify-between gap-4">
          <button
            type="button"
            onClick={handleToggleBookmark}
            disabled={isBookmarking}
            className={`w-full sm:w-auto px-5 py-3 rounded-full text-xs font-bold flex items-center justify-center gap-2 transition-all cursor-pointer border ${
              isBookmarked
                ? 'bg-amber-50 border-amber-300 text-amber-800 hover:bg-amber-100'
                : 'bg-white border-slate-200 text-slate-700 hover:border-[#0B57D0]/40 hover:text-[#0B57D0]'
            }`}
          >
            <Bookmark className={`w-4 h-4 ${isBookmarked ? 'fill-[#F59E0B] text-[#F59E0B]' : ''}`} />
            <span>{isBookmarked ? 'Tersimpan di Bookmark' : 'Simpan ke Bookmark'}</span>
          </button>

          <a
            href={getValidExternalJobUrl(job)}
            target="_blank"
            rel="noopener noreferrer"
            className="w-full sm:w-auto px-7 py-3 rounded-full bg-[#111827] hover:bg-[#1F2937] text-white font-bold text-xs flex items-center justify-center gap-2 transition-all shadow-sm cursor-pointer group"
          >
            <span>Lamar di {getPlatformDisplayName(job.platform_source)}</span>
            <ExternalLink className="w-4 h-4 group-hover:translate-x-0.5 transition-transform" />
          </a>
        </div>
      </div>
    </div>
  );
}
