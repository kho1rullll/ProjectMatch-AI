'use client';

import React, { useEffect, useState, Suspense } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import Link from 'next/link';
import { AlertCircle, CheckCircle2, Loader2 } from 'lucide-react';
import { setStoredToken, removeStoredToken } from '@/lib/api-client';
import { BrandLogo, BrandTitle } from '@/components/BrandLogo';

const BACKEND_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000';

function OAuthCallbackHandler() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const [status, setStatus] = useState<'loading' | 'success' | 'error'>('loading');
  const [message, setMessage] = useState<string>('Memverifikasi sesi login OAuth Anda...');

  useEffect(() => {
    let active = true;

    const handleCallback = async () => {
      const errorParam = searchParams.get('error');
      const accessToken = searchParams.get('access_token');
      const provider = (searchParams.get('provider') || 'OAuth').toUpperCase();
      const needsGithubLink = searchParams.get('needs_github_link') === 'true';

      if (errorParam) {
        if (!active) return;
        setStatus('error');
        setMessage(`Login ${provider} gagal: ${errorParam}`);
        return;
      }

      if (!accessToken) {
        if (!active) return;
        setStatus('error');
        setMessage('Token autentikasi tidak ditemukan pada URL callback OAuth.');
        return;
      }

      try {
        setStoredToken(accessToken);
        const res = await fetch(`${BACKEND_BASE_URL}/api/v1/auth/me`, {
          headers: {
            Authorization: `Bearer ${accessToken}`,
          },
        });

        if (!res.ok) {
          const errData = await res.json().catch(() => ({ detail: 'Token OAuth tidak valid.' }));
          throw new Error(errData.detail || `Gagal memverifikasi akun (${res.status}).`);
        }

        const userData = await res.json();
        const role = String(userData.role || 'mahasiswa').toLowerCase();
        const normalizedUser = {
          ...userData,
          role,
          name: userData.name || userData.full_name || userData.email?.split('@')[0] || 'Pengguna',
          full_name: userData.full_name || userData.name || 'Pengguna',
        };

        sessionStorage.setItem('projectmatch_role', role);
        sessionStorage.setItem('projectmatch_user', JSON.stringify(normalizedUser));

        if (!active) return;
        setStatus('success');
        setMessage(
          needsGithubLink
            ? `Login ${provider} berhasil! Mengalihkan ke dasbor untuk menautkan akun GitHub Anda...`
            : `Login ${provider} berhasil! Mengalihkan ke dasbor...`
        );

        const target = role === 'admin' ? '/admin' : needsGithubLink ? '/dashboard?tab=github' : '/dashboard';
        setTimeout(() => {
          window.location.href = target;
        }, 700);
      } catch (err: unknown) {
        removeStoredToken();
        if (!active) return;
        setStatus('error');
        setMessage(err instanceof Error ? err.message : 'Terjadi kesalahan saat memproses callback OAuth.');
      }
    };

    handleCallback();
    return () => {
      active = false;
    };
  }, [router, searchParams]);

  return (
    <div className="min-h-screen flex items-center justify-center p-6 bg-slate-50 dark:bg-slate-950">
      <div className="w-full max-w-md rounded-3xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-8 shadow-xl text-center space-y-5">
        <div className="flex items-center justify-center gap-3">
          <BrandLogo />
          <BrandTitle />
        </div>

        <div className="flex justify-center pt-2">
          {status === 'loading' && (
            <Loader2 className="h-12 w-12 animate-spin text-blue-600" />
          )}
          {status === 'success' && (
            <CheckCircle2 className="h-12 w-12 text-emerald-500" />
          )}
          {status === 'error' && (
            <AlertCircle className="h-12 w-12 text-rose-500" />
          )}
        </div>

        <div className="space-y-2">
          <h1 className="text-xl font-bold text-slate-900 dark:text-white">
            {status === 'loading' && 'Menyelesaikan Login'}
            {status === 'success' && 'Berhasil Masuk'}
            {status === 'error' && 'Login Gagal'}
          </h1>
          <p className="text-sm text-slate-600 dark:text-slate-300">{message}</p>
        </div>

        {status === 'error' && (
          <Link
            href="/auth"
            className="inline-flex items-center justify-center rounded-xl bg-blue-600 px-5 py-2.5 text-sm font-semibold text-white hover:bg-blue-700 transition"
          >
            Kembali ke Halaman Login
          </Link>
        )}
      </div>
    </div>
  );
}

export default function OAuthCallbackPage() {
  return (
    <Suspense
      fallback={
        <div className="min-h-screen flex items-center justify-center bg-slate-50 dark:bg-slate-950">
          <Loader2 className="h-10 w-10 animate-spin text-blue-600" />
        </div>
      }
    >
      <OAuthCallbackHandler />
    </Suspense>
  );
}
