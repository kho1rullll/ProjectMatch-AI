'use client';

import React, { useState, useEffect } from 'react';
import { api } from '@/lib/api-client';
import { useAuth } from '@/lib/auth-context';
import { RecommendationItem } from '@/types/matching';
import { JobVacancy } from '@/types/job';
import { getPlatformDisplayName, getPlatformBadgeStyle } from '@/lib/job-utils';
import CompetencyRadarChart from './CompetencyRadarChart';
import JobDetailModal from './JobDetailModal';
import { Sparkles, ExternalLink, ArrowRight, Briefcase } from 'lucide-react';
import { Github } from '@/components/icons/GithubIcon';

interface StudentOverviewViewProps {
  onNavigateTab: (tab: any) => void;
}

export default function StudentOverviewView({ onNavigateTab }: StudentOverviewViewProps) {
  const { user } = useAuth();
  const [recommendations, setRecommendations] = useState<RecommendationItem[]>([]);
  const [profile, setProfile] = useState<any>(null);
  const [activeModalJob, setActiveModalJob] = useState<JobVacancy | null>(null);

  useEffect(() => {
    api.matching.getMyRecommendations()
      .then((data) => setRecommendations(data))
      .catch(() => {});

    api.profile.getMyProfile()
      .then((data) => setProfile(data))
      .catch(() => {});
  }, []);

  const studentName = profile?.full_name || user?.name || user?.full_name || 'Mahasiswa';
  const nim = profile?.nim || user?.nim || '-';
  const githubUser = profile?.github_username || user?.github_username || '-';

  return (
    <div className="space-y-8">
      {/* Royal Blue Hero Welcome Strip */}
      <div className="bg-[#0B57D0] rounded-[2rem] p-6 sm:p-8 text-white shadow-[0_18px_48px_-16px_rgba(11,87,208,0.45)] relative overflow-hidden">
        <div className="pointer-events-none absolute -top-24 -right-24 w-80 h-80 bg-sky-400/25 rounded-full blur-3xl" />
        <div className="pointer-events-none absolute -bottom-24 right-1/3 w-64 h-64 bg-white/10 rounded-full blur-2xl" />

        <div className="max-w-2xl relative z-10 space-y-3">
          <div className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full bg-white/15 backdrop-blur-md text-xs font-bold text-white border border-white/25">
            <Sparkles className="w-3.5 h-3.5 text-amber-300" />
            <span>Platform Pencocokan Karier AI</span>
          </div>
          <h1 className="text-2xl sm:text-3xl font-extrabold tracking-tight text-white font-display">
            Selamat Datang, {studentName}
          </h1>
          <p className="text-xs sm:text-sm text-blue-100 leading-relaxed">
            NIM: <span className="font-mono font-bold text-white">{nim}</span> • Akun GitHub:{' '}
            <span className="font-mono font-bold text-white">@{githubUser}</span>
            <br />
            Keahlian coding Anda disintesis otomatis dari repositori publik GitHub dan dicocokkan secara semantik dengan lowongan freelance dan part-time.
          </p>

          <div className="flex flex-wrap items-center gap-3 pt-3">
            <button
              type="button"
              onClick={() => onNavigateTab('github')}
              className="px-5 py-2.5 rounded-full bg-white text-[#0F172A] font-extrabold text-xs hover:bg-blue-50 transition-all flex items-center gap-2 shadow-sm cursor-pointer"
            >
              <Github className="w-3.5 h-3.5 text-[#0B57D0]" />
              <span>Kelola Akun GitHub</span>
            </button>
            <button
              type="button"
              onClick={() => onNavigateTab('jobs')}
              className="px-5 py-2.5 rounded-full bg-[#111827] hover:bg-[#1F2937] text-white font-bold text-xs transition-all flex items-center gap-2 shadow-sm cursor-pointer"
            >
              <span>Jelajahi Lowongan</span>
              <ArrowRight className="w-3.5 h-3.5" />
            </button>
          </div>
        </div>
      </div>

      {/* Radar Chart */}
      <div className="space-y-4">
        <CompetencyRadarChart studentData={profile?.extracted_skills?.radar_competencies} />
      </div>

      {/* Top Recommendations */}
      <div className="space-y-4">
        <div className="flex items-center justify-between gap-4">
          <div>
            <h3 className="text-base sm:text-lg font-extrabold text-[#0F172A] tracking-tight">
              Rekomendasi Lowongan Tertinggi
            </h3>
            <p className="text-xs text-[#64748B]">
              Rekomendasi presisi berdasarkan sintesis portofolio GitHub dan kualifikasi lowongan
            </p>
          </div>
          <button
            type="button"
            onClick={() => onNavigateTab('jobs')}
            className="text-xs font-bold text-[#0B57D0] hover:underline flex items-center gap-1 cursor-pointer shrink-0"
          >
            <span>Lihat Semua</span>
            <ArrowRight className="w-3.5 h-3.5" />
          </button>
        </div>

        {recommendations.length === 0 ? (
          <div className="bg-white rounded-3xl p-8 text-center border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.08)] space-y-3">
            <Briefcase className="w-8 h-8 text-[#0B57D0] mx-auto" />
            <h4 className="font-extrabold text-sm text-[#0F172A]">Belum Ada Rekomendasi Lowongan Terhitung</h4>
            <p className="text-xs text-[#64748B] max-w-md mx-auto">
              Sinkronkan akun GitHub Anda atau buka tab Eksplorasi Lowongan untuk mengambil data lowongan riil terbaru dan menghitung skor kecocokan AI.
            </p>
            <div className="pt-1 flex justify-center">
              <button
                type="button"
                onClick={() => onNavigateTab('jobs')}
                className="px-6 py-2.5 rounded-full bg-[#111827] hover:bg-[#1F2937] text-white font-bold text-xs transition-all cursor-pointer"
              >
                Jelajahi Lowongan Riil
              </button>
            </div>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
            {recommendations.slice(0, 3).map((item: any) => (
              <div
                key={item.job.id}
                onClick={() => setActiveModalJob(item.job)}
                className="bg-white rounded-3xl p-6 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] hover:shadow-[0_18px_36px_-12px_rgba(11,87,208,0.16)] hover:border-[#93C5FD] hover:-translate-y-1 transition-all cursor-pointer flex flex-col justify-between space-y-4 group"
              >
                <div>
                  <div className="flex items-center justify-between gap-2 mb-3">
                    <span className={`px-3 py-1 rounded-full text-[10px] font-bold uppercase tracking-wider border ${getPlatformBadgeStyle(item.job.platform_source)}`}>
                      {getPlatformDisplayName(item.job.platform_source)}
                    </span>
                    <span className="flex items-center gap-1 text-xs font-extrabold text-[#0B57D0] bg-[#EFF6FF] border border-[#BFDBFE] px-3 py-1 rounded-full">
                      <Sparkles className="w-3.5 h-3.5" />
                      {item.match_percentage || Math.round(item.similarity_score * 100)}% Match
                    </span>
                  </div>
                  <h4 className="font-extrabold text-sm text-[#0F172A] group-hover:text-[#0B57D0] transition-colors line-clamp-2">
                    {item.job.title}
                  </h4>
                  <p className="text-xs text-[#64748B] font-medium mt-1">
                    {item.job.company_or_client || 'Mitra Industri'}
                  </p>
                </div>

                <div className="pt-3 border-t border-slate-100 flex items-center justify-between text-xs">
                  <span className="font-extrabold text-[#0F172A]">
                    {item.job.budget_or_salary || 'Kompetitif'}
                  </span>
                  <span className="text-[#0B57D0] font-bold flex items-center gap-1 group-hover:translate-x-0.5 transition-transform">
                    Detail <ExternalLink className="w-3.5 h-3.5" />
                  </span>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {activeModalJob && (
        <JobDetailModal job={activeModalJob} onClose={() => setActiveModalJob(null)} />
      )}
    </div>
  );
}
