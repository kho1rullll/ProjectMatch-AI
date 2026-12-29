'use client';

import React, { useState, Suspense } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import { useAuth } from '@/lib/auth-context';
import { api } from '@/lib/api-client';
import {
  Lock,
  Mail,
  User,
  BookOpen,
  AlertCircle,
  CheckCircle2,
  Eye,
  EyeOff,
  Sparkles,
  ShieldCheck,
  ArrowRight,
} from 'lucide-react';
import { Github } from '@/components/icons/GithubIcon';
import Link from 'next/link';
import { BrandLogo, BrandTitle } from '@/components/BrandLogo';
import { useTheme } from '@/lib/theme-context';
import { motion } from 'framer-motion';

function AuthForm() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const { login } = useAuth();
  const { theme } = useTheme();
  const isLight = theme === 'light';
  const isDark = theme === 'dark';

  const isRegister = searchParams.get('register') === 'true';
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);
  const [fullName, setFullName] = useState('');
  const [nim, setNim] = useState('');
  const [githubUsername, setGithubUsername] = useState('');
  const [loading, setLoading] = useState(false);
  const [feedback, setFeedback] = useState<{ message: string; isError: boolean; suggestLogin?: boolean } | null>(null);

  const switchAuthMode = (registerMode: boolean) => {
    setPassword('');
    setConfirmPassword('');
    setShowPassword(false);
    setShowConfirmPassword(false);
    setFeedback(null);
    router.push(registerMode ? '/auth?register=true' : '/auth');
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setFeedback(null);

    if (isRegister) {
      if (password.length < 6) {
        setFeedback({ message: 'Kata sandi minimal terdiri dari 6 karakter.', isError: true });
        return;
      }
      if (password !== confirmPassword) {
        setFeedback({ message: 'Konfirmasi kata sandi tidak sama dengan kata sandi.', isError: true });
        return;
      }
    }

    setLoading(true);

    try {
      if (isRegister) {
        const res = await api.auth.register({
          email: email.trim().toLowerCase(),
          password,
          full_name: fullName.trim(),
          nim: nim.trim().toUpperCase(),
          github_username: githubUsername.trim(),
        });

        await login(res.user.email, password);
        setFeedback({
          message: 'Akun Mahasiswa berhasil dibuat! Mengalihkan ke dasbor...',
          isError: false,
        });
        setTimeout(() => router.push('/dashboard'), 600);
      } else {
        const loggedUser = await login(email.trim().toLowerCase(), password);
        setFeedback({
          message: 'Login berhasil! Mengalihkan...',
          isError: false,
        });

        const isUserAdmin = loggedUser?.role?.toLowerCase() === 'admin';
        setTimeout(() => {
          if (isUserAdmin) {
            router.push('/admin');
          } else {
            router.push('/dashboard');
          }
        }, 500);
      }
    } catch (err: any) {
      let rawMsg =
        err.message ||
        (isRegister
          ? 'Registrasi gagal. Pastikan email/NIM belum terdaftar.'
          : 'Email atau kata sandi tidak valid.');
      let suggestLogin = false;
      if (rawMsg === 'Failed to fetch' || rawMsg.includes('Failed to fetch')) {
        rawMsg = 'Gagal terhubung ke server backend FastAPI (Port 8000). Pastikan backend aktif.';
      } else if (isRegister && rawMsg.toLowerCase().includes('sudah terdaftar')) {
        suggestLogin = true;
      } else if (!isRegister && (err?.status === 401 || rawMsg.toLowerCase().includes('tidak valid'))) {
        rawMsg =
          'Email atau kata sandi tidak valid. Periksa kembali ejaan sandi lewat ikon mata, atau hubungi Administrator untuk reset sandi jika lupa.';
      }
      setFeedback({
        message: rawMsg,
        isError: true,
        suggestLogin,
      });
    } finally {
      setLoading(false);
    }
  };

  const inputClasses = `w-full pl-11 pr-4 py-3 rounded-2xl border text-xs sm:text-sm transition-all focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/25 ${
    isLight
      ? 'bg-[#F8FAFC] border-slate-200 text-slate-900 placeholder:text-slate-400 focus:bg-white focus:border-[#0B57D0]'
      : isDark
      ? 'bg-slate-800/80 border-slate-700 text-white placeholder:text-slate-500 focus:border-sky-400'
      : 'bg-[#15274D]/80 border-blue-400/25 text-white placeholder:text-blue-200/50 focus:border-sky-400'
  }`;

  return (
    <div
      className={`min-h-[86vh] flex items-center justify-center px-4 sm:px-6 lg:px-8 py-10 relative overflow-hidden ${
        isLight ? 'bg-[#F8FAFC]' : isDark ? 'bg-[#090E1A]' : 'bg-[#0D172E]'
      }`}
    >
      <div className="max-w-5xl w-full grid grid-cols-1 lg:grid-cols-12 rounded-[2.5rem] overflow-hidden border shadow-[0_24px_64px_-20px_rgba(11,87,208,0.16)] bg-white border-slate-200/90">
        {/* Left Royal Blue Showcase Panel */}
        <div className="lg:col-span-5 bg-[#0B57D0] text-white p-8 sm:p-10 flex flex-col justify-between relative overflow-hidden">
          <div className="pointer-events-none absolute -top-20 -right-20 w-72 h-72 bg-sky-400/25 rounded-full blur-3xl" />
          <div className="pointer-events-none absolute -bottom-24 -left-16 w-64 h-64 bg-white/10 rounded-full blur-3xl" />

          <div className="relative z-10 space-y-6">
            <Link href="/" className="inline-flex items-center gap-2.5 group">
              <BrandLogo size="md" variant="blue" />
              <BrandTitle variant="blue" size="lg" />
            </Link>

            <div className="space-y-3 pt-2">
              <div className="relative inline-block">
                <h2 className="text-2xl sm:text-3xl font-extrabold tracking-tight leading-tight font-display">
                  Hubungkan Repositori, Raih Proyek Impianmu!
                </h2>
                <svg
                  className="w-28 h-3 text-[#FB923C] mt-1"
                  viewBox="0 0 120 12"
                  fill="none"
                  aria-hidden="true"
                >
                  <path
                    d="M2 8 C35 2, 85 2, 118 8"
                    stroke="currentColor"
                    strokeWidth="3"
                    strokeLinecap="round"
                  />
                </svg>
              </div>
              <p className="text-xs sm:text-sm text-blue-100 leading-relaxed">
                Satu akun untuk menyinkronkan profil GitHub, melihat radar kompetensi 5D, dan melamar proyek industri terverifikasi.
              </p>
            </div>

            {/* Floating Liquid Glass Match Preview Card */}
            <motion.div
              animate={{ y: [0, -6, 0] }}
              transition={{ duration: 5.5, repeat: Infinity, ease: 'easeInOut' }}
              className="rounded-3xl p-5 bg-white/14 backdrop-blur-md border border-white/25 space-y-3 shadow-lg"
            >
              <div className="flex items-center justify-between">
                <span className="inline-flex items-center gap-1.5 text-[11px] font-bold text-blue-50">
                  <Sparkles className="w-3.5 h-3.5 text-amber-300" />
                  <span>Pratinjau Match AI</span>
                </span>
                <span className="px-2.5 py-0.5 rounded-full bg-white text-[#0B57D0] text-[11px] font-extrabold">
                  96.4% Cocok
                </span>
              </div>
              <div>
                <p className="text-sm font-extrabold text-white">AI &amp; Backend Capstone</p>
                <p className="text-[11px] text-blue-100 mt-0.5">
                  BioInformatika Nusantara • Remote / Hybrid
                </p>
              </div>
              <div className="flex flex-wrap gap-1.5 pt-1">
                {['Python', 'FastAPI', 'Next.js'].map((skill) => (
                  <span
                    key={skill}
                    className="px-2.5 py-0.5 rounded-full bg-white/15 border border-white/20 text-[10px] font-bold"
                  >
                    {skill}
                  </span>
                ))}
              </div>
            </motion.div>
          </div>

          {/* Mini Stats Strip */}
          <div className="relative z-10 grid grid-cols-3 gap-3 pt-8 mt-8 border-t border-white/20 text-center">
            <div>
              <p className="text-lg font-extrabold">15.4k+</p>
              <p className="text-[10px] text-blue-100">Mahasiswa</p>
            </div>
            <div>
              <p className="text-lg font-extrabold">98.4%</p>
              <p className="text-[10px] text-blue-100">Akurasi AI</p>
            </div>
            <div>
              <p className="text-lg font-extrabold">140+</p>
              <p className="text-[10px] text-blue-100">Proyek Aktif</p>
            </div>
          </div>
        </div>

        {/* Right Form Panel */}
        <div
          className={`lg:col-span-7 p-6 sm:p-10 lg:p-12 flex flex-col justify-center space-y-6 ${
            isLight
              ? 'bg-white text-slate-900'
              : isDark
              ? 'bg-[#0F172A] text-white'
              : 'bg-[#12203F] text-slate-50'
          }`}
        >
          {/* Animated Pill Tab Switcher (Masuk / Daftar) */}
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
            <div>
              <h1 className="text-2xl font-extrabold tracking-tight font-display">
                {isRegister ? 'Registrasi Mahasiswa' : 'Masuk ke Akun'}
              </h1>
              <p className={`text-xs mt-1 ${isLight ? 'text-slate-500' : 'text-slate-400'}`}>
                {isRegister
                  ? 'Daftar dengan username GitHub publik untuk analisis kompetensi otomatis.'
                  : 'Lanjutkan perjalanan karier dan pantau rekomendasi proyek terbaikmu.'}
              </p>
            </div>

            <div
              className={`inline-flex p-1 rounded-full border shrink-0 self-start sm:self-auto ${
                isLight ? 'bg-[#F4F7FC] border-slate-200' : 'bg-white/5 border-white/15'
              }`}
            >
              {[
                { label: 'Masuk', register: false },
                { label: 'Daftar', register: true },
              ].map((tab) => {
                const active = isRegister === tab.register;
                return (
                  <button
                    key={tab.label}
                    type="button"
                    onClick={() => switchAuthMode(tab.register)}
                    className={`relative px-5 py-2 rounded-full text-xs font-bold transition-colors cursor-pointer ${
                      active ? 'text-white' : isLight ? 'text-slate-600 hover:text-[#0B57D0]' : 'text-slate-300'
                    }`}
                  >
                    {active && (
                      <motion.span
                        layoutId="auth-tab-pill"
                        transition={{ type: 'spring', stiffness: 420, damping: 32 }}
                        className="absolute inset-0 rounded-full bg-[#0B57D0] shadow-xs"
                      />
                    )}
                    <span className="relative z-10">{tab.label}</span>
                  </button>
                );
              })}
            </div>
          </div>

          {/* Feedback Alert */}
          {feedback && (
            <div
              className={`p-4 rounded-2xl text-xs font-semibold flex flex-col gap-2 border ${
                feedback.isError
                  ? 'bg-rose-50 border-rose-200 text-rose-700'
                  : 'bg-emerald-50 border-emerald-200 text-emerald-700'
              }`}
            >
              <div className="flex items-start gap-2.5">
                {feedback.isError ? (
                  <AlertCircle className="w-4 h-4 shrink-0 mt-0.5" />
                ) : (
                  <CheckCircle2 className="w-4 h-4 shrink-0 mt-0.5" />
                )}
                <span>{feedback.message}</span>
              </div>
              {feedback.suggestLogin && (
                <button
                  type="button"
                  onClick={() => switchAuthMode(false)}
                  className="self-start ml-6 text-xs font-bold text-[#0B57D0] hover:underline cursor-pointer"
                >
                  Lanjut ke halaman Masuk ke Akun →
                </button>
              )}
            </div>
          )}

          {/* Form */}
          <form key={isRegister ? 'register-form' : 'login-form'} onSubmit={handleSubmit} className="space-y-4 text-xs">
            {isRegister && (
              <>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                  <div className="space-y-1.5">
                    <label className="font-bold block">Nama Lengkap Mahasiswa</label>
                    <div className="relative">
                      <User className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                      <input
                        type="text"
                        required
                        value={fullName}
                        onChange={(e) => setFullName(e.target.value)}
                        placeholder="Nama lengkap Anda"
                        className={inputClasses}
                      />
                    </div>
                  </div>

                  <div className="space-y-1.5">
                    <label className="font-bold block">Nomor Induk Mahasiswa (NIM)</label>
                    <div className="relative">
                      <BookOpen className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                      <input
                        type="text"
                        required
                        value={nim}
                        onChange={(e) => setNim(e.target.value)}
                        placeholder="Contoh: V3925001"
                        className={`${inputClasses} font-mono uppercase`}
                      />
                    </div>
                  </div>
                </div>

                <div className="space-y-1.5">
                  <label className="font-bold block">Username GitHub Publik (Portofolio)</label>
                  <div className="relative">
                    <Github className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                    <input
                      type="text"
                      required
                      value={githubUsername}
                      onChange={(e) => setGithubUsername(e.target.value)}
                      placeholder="Contoh: username-github"
                      className={`${inputClasses} font-mono`}
                    />
                  </div>
                  <p className="text-[11px] text-slate-500">
                    Sistem membaca repositori publik GitHub untuk sintesis keahlian otomatis.
                  </p>
                </div>
              </>
            )}

            <div className="space-y-1.5">
              <label htmlFor="auth-email" className="font-bold block">
                Alamat Email
              </label>
              <div className="relative">
                <Mail className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  id="auth-email"
                  name="email"
                  type="email"
                  autoComplete="email"
                  required
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="nama@student.ac.id"
                  className={inputClasses}
                />
              </div>
            </div>

            <div className={`grid grid-cols-1 ${isRegister ? 'sm:grid-cols-2' : ''} gap-4`}>
              <div className="space-y-1.5">
                <label htmlFor={isRegister ? 'register-password' : 'login-password'} className="font-bold block">
                  Kata Sandi
                </label>
                <div className="relative">
                  <Lock className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                  <input
                    id={isRegister ? 'register-password' : 'login-password'}
                    name={isRegister ? 'new-password' : 'password'}
                    type={showPassword ? 'text' : 'password'}
                    autoComplete={isRegister ? 'new-password' : 'current-password'}
                    minLength={isRegister ? 6 : undefined}
                    required
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="••••••••"
                    className={`${inputClasses} pr-11`}
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword((prev) => !prev)}
                    className="absolute right-3.5 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 cursor-pointer"
                    aria-label={showPassword ? 'Sembunyikan kata sandi' : 'Lihat kata sandi'}
                  >
                    {showPassword ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                  </button>
                </div>
              </div>

              {isRegister && (
                <div className="space-y-1.5">
                  <label htmlFor="register-confirm-password" className="font-bold block">
                    Konfirmasi Kata Sandi
                  </label>
                  <div className="relative">
                    <Lock className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                    <input
                      id="register-confirm-password"
                      name="confirm-password"
                      type={showConfirmPassword ? 'text' : 'password'}
                      autoComplete="new-password"
                      minLength={6}
                      required
                      value={confirmPassword}
                      onChange={(e) => setConfirmPassword(e.target.value)}
                      placeholder="••••••••"
                      className={`${inputClasses} pr-11`}
                    />
                    <button
                      type="button"
                      onClick={() => setShowConfirmPassword((prev) => !prev)}
                      className="absolute right-3.5 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 cursor-pointer"
                      aria-label={showConfirmPassword ? 'Sembunyikan konfirmasi kata sandi' : 'Lihat konfirmasi kata sandi'}
                    >
                      {showConfirmPassword ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                    </button>
                  </div>
                </div>
              )}
            </div>

            <button
              type="submit"
              disabled={loading}
              className="w-full py-3.5 rounded-full font-bold text-sm text-white bg-[#111827] hover:bg-[#1F2937] shadow-md transition-all mt-2 cursor-pointer flex items-center justify-center gap-2 disabled:opacity-50 active:scale-[0.99]"
            >
              {loading ? (
                <span className="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin" />
              ) : (
                <>
                  <span>{isRegister ? 'Daftar Akun Mahasiswa' : 'Masuk ke Akun'}</span>
                  <ArrowRight className="w-4 h-4" />
                </>
              )}
            </button>
          </form>

          <div className="flex items-center justify-between pt-2 border-t border-slate-200/70 text-xs">
            <span className="inline-flex items-center gap-1.5 text-slate-500">
              <ShieldCheck className="w-4 h-4 text-[#0B57D0]" />
              <span>Enkripsi Argon2id &amp; JWT</span>
            </span>

            {isRegister ? (
              <button
                type="button"
                onClick={() => switchAuthMode(false)}
                className="font-bold text-[#0B57D0] hover:underline cursor-pointer"
              >
                Sudah punya akun? Masuk
              </button>
            ) : (
              <button
                type="button"
                onClick={() => switchAuthMode(true)}
                className="font-bold text-[#0B57D0] hover:underline cursor-pointer"
              >
                Belum punya akun? Daftar
              </button>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}

export default function AuthPage() {
  return (
    <Suspense
      fallback={
        <div className="min-h-[85vh] flex items-center justify-center">
          <div className="w-8 h-8 border-2 border-[#0B57D0] border-t-transparent rounded-full animate-spin" />
        </div>
      }
    >
      <AuthForm />
    </Suspense>
  );
}
