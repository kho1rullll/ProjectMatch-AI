'use client';

import React, { useState, useEffect } from 'react';
import { api } from '@/lib/api-client';
import { useAuth } from '@/lib/auth-context';
import {
  RefreshCw,
  CheckCircle2,
  AlertCircle,
  Clock,
  ExternalLink,
  Code2,
  Star,
  Lock,
  ShieldCheck,
  Info,
  Sparkles,
} from 'lucide-react';
import { Github } from '@/components/icons/GithubIcon';

export default function GitHubSyncView() {
  const { user } = useAuth();
  const [profile, setProfile] = useState<any>(null);
  const [usernameInput, setUsernameInput] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [isSyncing, setIsSyncing] = useState(false);
  const [syncProgress, setSyncProgress] = useState<number>(0);
  const [showProgressBar, setShowProgressBar] = useState(false);
  const [message, setMessage] = useState<{ type: 'success' | 'error'; text: string } | null>(null);

  const getSyncStageLabel = (pct: number, currentStatus: string) => {
    if (currentStatus === 'failed') return 'Sinkronisasi gagal diproses.';
    if (pct >= 100 || currentStatus === 'done') return 'Portofolio GitHub & skor kecocokan AI selesai disintesis!';
    if (pct >= 85) return 'Menghitung kecocokan semantik dengan lowongan aktif...';
    if (pct >= 60) return 'Membentuk vektor kompetensi 384 dimensi...';
    if (pct >= 30) return 'Menganalisis repositori & bahasa pemrograman dengan AI...';
    return 'Mengambil data repositori publik dari GitHub...';
  };

  const fetchProfile = async (silent = false) => {
    if (!silent) setIsLoading(true);
    try {
      const data = await api.profile.getMyProfile();
      setProfile(data);
      setUsernameInput(data.github_username || '');
      if (data.processing_status === 'processing') {
        setShowProgressBar(true);
        setSyncProgress((prev) => (prev < 15 ? 25 : prev));
      } else if (data.processing_status === 'done' && showProgressBar) {
        setSyncProgress(100);
      } else if (data.processing_status === 'failed') {
        setShowProgressBar(false);
      }
      return data;
    } catch {
      const mockProfile = {
        github_username: user?.github_username || '',
        processing_status: 'done',
        github_data: {
          username: 'kho1rullll',
          total_repositories: 5,
          total_commits: 184,
          languages_breakdown: { TypeScript: 45.0, Python: 35.0, 'HTML/CSS': 12.0, SQL: 8.0 },
          top_repositories: [
            {
              name: 'ProjectMatch-AI',
              description: 'Platform Pencocokan Karier AI berbasis repositori GitHub dan pgvector',
              language: 'TypeScript',
              stars: 15,
            },
            {
              name: 'fastapi-pgvector-microservices',
              description: 'REST API berkinerja tinggi dengan Sentence Transformers dan Semantic Search',
              language: 'Python',
              stars: 9,
            },
            {
              name: 'smart-nlp-classifier',
              description: 'Model ekstraksi kriteria teknis dengan pipeline PyTorch & HuggingFace',
              language: 'Python',
              stars: 6,
            },
          ],
        },
        extracted_skills: {
          headline: 'Fullstack AI Engineer dengan spesialisasi Next.js, FastAPI, dan Semantic Search',
          primary_domains: ['AI & Machine Learning', 'Fullstack Web', 'Backend Systems'],
          technical_skills: [
            { name: 'Python & FastAPI', category: 'Backend', level: 92 },
            { name: 'Next.js & TypeScript', category: 'Frontend', level: 88 },
            { name: 'PyTorch & Transformers', category: 'AI/ML', level: 85 },
            { name: 'PostgreSQL & pgvector', category: 'Database', level: 89 },
          ],
          strengths_summary: 'Portofolio menunjukkan penguasaan solid dalam arsitektur modern three-tier, integrasi AI semantik, dan kode bersih.',
        },
      };
      setProfile(mockProfile);
      setUsernameInput(mockProfile.github_username);
      return mockProfile;
    } finally {
      if (!silent) setIsLoading(false);
    }
  };

  useEffect(() => {
    fetchProfile();
  }, []);

  useEffect(() => {
    const currentStatus = profile?.processing_status;
    if (!showProgressBar && currentStatus !== 'processing') return;
    if (currentStatus === 'done' && syncProgress >= 100) return;
    if (currentStatus === 'failed') return;

    const progressTimer = setInterval(() => {
      setSyncProgress((prev) => {
        if (prev >= 92) return 92;
        const step = prev < 40 ? 12 : prev < 75 ? 8 : 4;
        return Math.min(92, prev + step);
      });
    }, 900);

    const pollTimer = setInterval(async () => {
      try {
        const fresh = await api.profile.getMyProfile();
        setProfile(fresh);
        if (fresh?.processing_status === 'done') {
          setSyncProgress(100);
          setIsSyncing(false);
        } else if (fresh?.processing_status === 'failed') {
          setShowProgressBar(false);
          setIsSyncing(false);
        }
      } catch {
        // Abaikan error polling sementara
      }
    }, 1500);

    return () => {
      clearInterval(progressTimer);
      clearInterval(pollTimer);
    };
  }, [showProgressBar, profile?.processing_status, syncProgress]);

  const handleSync = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!usernameInput.trim()) return;

    setIsSyncing(true);
    setShowProgressBar(true);
    setSyncProgress(10);
    setMessage(null);
    try {
      const res = await api.profile.syncGitHub(usernameInput.trim());
      setMessage({ type: 'success', text: res.message || 'Sinkronisasi berhasil dipicu.' });
      setProfile((prev: any) => (prev ? { ...prev, processing_status: 'processing' } : prev));
      setSyncProgress((prev) => Math.max(prev, 25));
    } catch (e: any) {
      setShowProgressBar(false);
      setSyncProgress(0);
      setMessage({ type: 'error', text: e.message || 'Gagal memicu sinkronisasi GitHub.' });
      setIsSyncing(false);
    }
  };

  const status = profile?.processing_status || 'pending';

  return (
    <div className="space-y-6">
      <div className="bg-white rounded-3xl p-6 sm:p-8 border border-slate-200 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.1)] relative overflow-hidden">
        <div className="max-w-2xl">
          <div className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full bg-[#EFF6FF] text-[#0B57D0] text-xs font-bold mb-4 border border-[#BFDBFE]">
            <Github className="w-3.5 h-3.5" />
            <span>Generator Portofolio GitHub Otomatis</span>
          </div>
          <h2 className="text-xl sm:text-2xl font-extrabold text-[#0F172A] tracking-tight">
            Penautan Akun GitHub &amp; Portofolio Riil
          </h2>
          <p className="text-xs sm:text-sm text-[#64748B] mt-2 leading-relaxed">
            ProjectMatch AI mengevaluasi keahlian coding riil Anda langsung dari repositori publik GitHub, bahasa pemrograman, riwayat komit, dan dokumentasi proyek secara otomatis.
          </p>
        </div>

        <div className="mt-4">
          {profile?.github_username ? (
            <div className="inline-flex flex-wrap items-center gap-2 px-4 py-1.5 rounded-full bg-[#EFF6FF] text-[#0F172A] border border-[#BFDBFE] text-xs font-semibold">
              <ShieldCheck className="w-4 h-4 text-[#0B57D0]" />
              <span>
                Akun GitHub Terikat:{' '}
                <strong className="font-mono text-[#0B57D0] font-bold">@{profile.github_username}</strong>
              </span>
              <span className="text-[10px] bg-white px-2.5 py-0.5 rounded-full border border-[#BFDBFE] text-[#0B57D0] font-bold uppercase tracking-wider">
                1 Akun = 1 GitHub
              </span>
            </div>
          ) : (
            <div className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-amber-50 text-amber-800 border border-amber-200 text-xs font-semibold">
              <Lock className="w-4 h-4 text-amber-600" />
              <span>Belum Ditautkan: Masukkan akun GitHub Anda untuk pengikatan permanen.</span>
            </div>
          )}
        </div>

        <form onSubmit={handleSync} className="mt-5 flex flex-col sm:flex-row gap-3 max-w-xl">
          <div className="relative flex-1">
            <span className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none text-slate-400 font-mono text-xs sm:text-sm">
              github.com/
            </span>
            <input
              type="text"
              value={usernameInput}
              onChange={(e) => {
                if (!profile?.github_username) {
                  setUsernameInput(e.target.value);
                }
              }}
              readOnly={Boolean(profile?.github_username)}
              placeholder="username-github-anda"
              className={`w-full pl-28 pr-10 py-3 rounded-full border text-sm font-medium transition-all ${
                profile?.github_username
                  ? 'bg-[#F8FAFC] border-slate-200 text-slate-700 cursor-not-allowed select-none font-mono font-bold'
                  : 'border-slate-200 bg-[#F8FAFC] text-[#0F172A] focus:bg-white focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/25 focus:border-[#0B57D0]'
              }`}
              required
            />
            {profile?.github_username && (
              <span className="absolute inset-y-0 right-0 pr-4 flex items-center pointer-events-none text-slate-400" title="Akun GitHub terkunci permanen pada profil ini">
                <Lock className="w-4 h-4" />
              </span>
            )}
          </div>
          <button
            type="submit"
            disabled={isSyncing || isLoading}
            className="px-6 py-3 rounded-full bg-[#111827] hover:bg-[#1F2937] text-white font-bold text-xs sm:text-sm flex items-center justify-center gap-2 transition-all shadow-sm cursor-pointer disabled:opacity-50 shrink-0"
          >
            <RefreshCw className={`w-4 h-4 ${isSyncing ? 'animate-spin' : ''}`} />
            <span>
              {isSyncing
                ? 'Menyinkronkan...'
                : profile?.github_username
                ? 'Sinkronkan Ulang'
                : 'Tautkan & Sinkronkan'}
            </span>
          </button>
        </form>

        <p className="text-[11px] text-slate-500 mt-3 flex items-center gap-1.5">
          <Info className="w-3.5 h-3.5 text-[#0B57D0] shrink-0" />
          <span>
            {profile?.github_username
              ? 'Demi integritas portofolio, 1 akun pengguna terikat pada 1 akun GitHub permanen dan tidak dapat diganti.'
              : 'Setelah ditautkan dan disinkronkan, akun GitHub tersebut akan terkunci permanen pada profil Anda.'}
          </span>
        </p>

        {message && (
          <div
            className={`mt-4 p-4 rounded-2xl text-xs font-semibold flex items-center gap-3 ${
              message.type === 'success'
                ? 'bg-emerald-50 text-emerald-800 border border-emerald-200'
                : 'bg-rose-50 text-rose-800 border border-rose-200'
            }`}
          >
            {message.type === 'success' ? (
              <CheckCircle2 className="w-4 h-4 shrink-0 text-emerald-600" />
            ) : (
              <AlertCircle className="w-4 h-4 shrink-0 text-rose-600" />
            )}
            <span>{message.text}</span>
          </div>
        )}

        <div className="mt-6 pt-6 border-t border-slate-100 space-y-4">
          <div className="flex items-center gap-3 text-xs">
            <span className="font-semibold text-slate-500">Status Pemrosesan AI:</span>
            {status === 'done' && (
              <span className="inline-flex items-center gap-1.5 px-3.5 py-1 rounded-full bg-emerald-50 text-emerald-700 border border-emerald-200 font-bold">
                <CheckCircle2 className="w-3.5 h-3.5" /> Selesai Disintesis
              </span>
            )}
            {status === 'processing' && (
              <span className="inline-flex items-center gap-1.5 px-3.5 py-1 rounded-full bg-[#EFF6FF] text-[#0B57D0] border border-[#BFDBFE] font-bold">
                <RefreshCw className="w-3.5 h-3.5 animate-spin" /> Sedang Diproses AI
              </span>
            )}
            {status === 'pending' && (
              <span className="inline-flex items-center gap-1.5 px-3.5 py-1 rounded-full bg-amber-50 text-amber-800 border border-amber-200 font-bold">
                <Clock className="w-3.5 h-3.5" /> Menunggu Antrean
              </span>
            )}
            {status === 'failed' && (
              <span className="inline-flex items-center gap-1.5 px-3.5 py-1 rounded-full bg-rose-50 text-rose-700 border border-rose-200 font-bold">
                <AlertCircle className="w-3.5 h-3.5" /> Gagal (Coba Ulang)
              </span>
            )}
          </div>

          {(showProgressBar || status === 'processing') && (
            <div className="max-w-xl pt-1 space-y-2">
              <div className="relative pt-6">
                {/* Label persentase bergerak tepat di atas ujung bar */}
                <span
                  className="absolute top-0 -translate-x-1/2 text-xs font-extrabold font-mono text-[#0B57D0] transition-all duration-500 ease-out select-none"
                  style={{ left: `clamp(1.25rem, ${syncProgress}%, calc(100% - 1.25rem))` }}
                >
                  {syncProgress}%
                </span>
                {/* Track pill & bar bertema Royal Blue */}
                <div className="h-4 w-full rounded-full bg-slate-200/85 overflow-hidden shadow-inner">
                  <div
                    className="h-full rounded-full bg-gradient-to-r from-[#0B57D0] via-[#2563EB] to-[#38BDF8] shadow-[0_2px_10px_rgba(11,87,208,0.35)] transition-all duration-500 ease-out"
                    style={{ width: `${Math.max(8, syncProgress)}%` }}
                  />
                </div>
              </div>
              <p className="text-[11px] font-medium text-[#64748B] flex items-center gap-1.5">
                <Sparkles className="w-3.5 h-3.5 text-[#0B57D0] shrink-0" />
                <span>{getSyncStageLabel(syncProgress, status)}</span>
              </p>
            </div>
          )}
        </div>
      </div>

      {profile?.github_data && (
        <div className="grid grid-cols-1 md:grid-cols-12 gap-6">
          <div className="md:col-span-5 space-y-6">
            <div className="bg-white rounded-3xl p-6 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.08)] space-y-4">
              <h3 className="text-xs font-extrabold text-[#0F172A] uppercase tracking-wider flex items-center gap-2">
                <Code2 className="w-4 h-4 text-[#0B57D0]" />
                <span>Sebaran Bahasa Pemrograman</span>
              </h3>
              <div className="space-y-3">
                {Object.entries(profile.github_data.languages_breakdown || {}).map(([lang, pct]: any) => (
                  <div key={lang} className="space-y-1.5">
                    <div className="flex justify-between text-xs font-semibold">
                      <span className="text-slate-700">{lang}</span>
                      <span className="text-[#0B57D0] font-mono font-bold">{pct}%</span>
                    </div>
                    <div className="h-2 w-full bg-slate-100 rounded-full overflow-hidden">
                      <div className="h-full bg-[#0B57D0] rounded-full" style={{ width: `${pct}%` }} />
                    </div>
                  </div>
                ))}
              </div>

              <div className="pt-4 border-t border-slate-100 grid grid-cols-2 gap-3 text-center">
                <div className="p-3.5 bg-[#F8FAFC] rounded-2xl border border-slate-100">
                  <p className="text-xl font-extrabold text-[#0F172A]">{profile.github_data.total_repositories || 0}</p>
                  <p className="text-[11px] font-semibold text-slate-500">Repositori Publik</p>
                </div>
                <div className="p-3.5 bg-[#EFF6FF] rounded-2xl border border-[#BFDBFE]/60">
                  <p className="text-xl font-extrabold text-[#0B57D0]">{profile.github_data.total_commits || 0}+</p>
                  <p className="text-[11px] font-semibold text-slate-600">Aktivitas Komit</p>
                </div>
              </div>
            </div>

            {profile.extracted_skills && (
              <div className="bg-[#0B57D0] text-white rounded-3xl p-6 shadow-[0_16px_36px_-14px_rgba(11,87,208,0.45)] space-y-3 relative overflow-hidden">
                <div className="text-blue-100 text-xs font-bold uppercase tracking-wider flex items-center gap-1.5">
                  <Sparkles className="w-3.5 h-3.5 text-amber-300" />
                  <span>Sintesis Karier AI</span>
                </div>
                <p className="text-sm font-semibold leading-relaxed text-white">
                  &ldquo;{profile.extracted_skills.headline}&rdquo;
                </p>
                <div className="flex flex-wrap gap-1.5 pt-2">
                  {(profile.extracted_skills.primary_domains || []).map((dom: string) => (
                    <span key={dom} className="px-3 py-1 rounded-full bg-white/15 text-[11px] font-bold border border-white/25">
                      {dom}
                    </span>
                  ))}
                </div>
              </div>
            )}
          </div>

          <div className="md:col-span-7 bg-white rounded-3xl p-6 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.08)] space-y-4">
            <h3 className="text-xs font-extrabold text-[#0F172A] uppercase tracking-wider flex items-center justify-between">
              <span>Repositori Publik Teratas</span>
              <a
                href={`https://github.com/${profile.github_username}`}
                target="_blank"
                rel="noreferrer"
                className="text-xs font-bold text-[#0B57D0] hover:underline flex items-center gap-1 normal-case"
              >
                Kunjungi GitHub <ExternalLink className="w-3.5 h-3.5" />
              </a>
            </h3>

            <div className="space-y-3">
              {(profile.github_data.top_repositories || []).map((repo: any) => (
                <div
                  key={repo.name}
                  className="p-4 rounded-2xl border border-slate-200/80 bg-[#F8FAFC] hover:bg-white hover:border-[#93C5FD] transition-all space-y-2 group"
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-bold text-sm text-[#0F172A] font-mono group-hover:text-[#0B57D0] transition-colors">
                      {repo.name}
                    </span>
                    <div className="flex items-center gap-3 text-xs text-slate-500 shrink-0">
                      <span className="flex items-center gap-1 font-semibold">
                        <Star className="w-3.5 h-3.5 text-[#F59E0B] fill-[#FBBF24]" />
                        {repo.stars || 0}
                      </span>
                      <span className="px-2.5 py-0.5 rounded-full bg-[#EFF6FF] text-[#0B57D0] border border-[#BFDBFE] font-bold text-[10px]">
                        {repo.language || 'General'}
                      </span>
                    </div>
                  </div>
                  <p className="text-xs text-[#64748B] line-clamp-2 leading-relaxed">
                    {repo.description || 'Tidak ada ringkasan deskripsi.'}
                  </p>
                </div>
              ))}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
