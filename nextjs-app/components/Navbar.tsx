'use client';

import React from 'react';
import { usePathname } from 'next/navigation';
import NavClientControls from './NavClientControls';
import BrandHeaderLink from './BrandLogo';
import { useTheme } from '@/lib/theme-context';

export default function Navbar() {
  const pathname = usePathname();
  const { theme } = useTheme();

  // Sembunyikan topbar pada halaman landing page (karena memiliki header sendiri) serta dashboard
  if (pathname === '/' || pathname.startsWith('/dashboard') || pathname.startsWith('/admin') || pathname.startsWith('/mitra')) {
    return null;
  }

  const isDark = theme === 'dark';
  const isDim = theme === 'dim';

  return (
    <header className="sticky top-0 z-50 px-3 sm:px-6 lg:px-8 pt-4 pb-2">
      <div
        className={`max-w-7xl mx-auto h-16 sm:h-[68px] rounded-full px-4 sm:px-6 flex items-center justify-between transition-all duration-300 backdrop-blur-xl border ${
          isDark
            ? 'bg-[#0F172A]/80 border-white/15 shadow-[0_12px_32px_rgba(2,6,23,0.45)] text-white'
            : isDim
            ? 'bg-[#12203F]/80 border-blue-400/25 shadow-[0_12px_32px_rgba(6,14,36,0.45)] text-slate-50'
            : 'bg-white/75 border-white/85 ring-1 ring-inset ring-white/80 shadow-[0_8px_32px_rgba(11,87,208,0.08)] text-slate-900'
        }`}
      >
        <BrandHeaderLink href="/" variant={theme === 'light' ? 'light' : 'dark'} size="md" />

        <React.Suspense fallback={<div className="w-24 h-8" />}>
          <NavClientControls />
        </React.Suspense>
      </div>
    </header>
  );
}
