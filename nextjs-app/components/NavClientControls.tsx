'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import { useAuth } from '@/lib/auth-context';
import NotificationBell from './NotificationBell';
import { useTheme } from '@/lib/theme-context';
import { ThemeSwitcher } from '@/components/ui/apple-liquid-glass-switcher';
import { ArrowLeft, Menu, X, LayoutDashboard, LogOut } from 'lucide-react';

export default function NavClientControls() {
  const pathname = usePathname();
  const router = useRouter();
  const { user, logout } = useAuth();
  const { theme, setTheme } = useTheme();

  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [profileDropdownOpen, setProfileDropdownOpen] = useState(false);

  const isLandingPage = pathname === '/';
  const isAuthPage = pathname === '/auth';

  const navLinks = [
    { name: 'Dasbor Mahasiswa', href: '/dashboard', role: 'mahasiswa' },
    { name: 'Eksplorasi Lowongan', href: '/dashboard?tab=jobs' },
    { name: 'Tautkan GitHub', href: '/dashboard?tab=github' },
    { name: 'Tersimpan', href: '/dashboard?tab=bookmarks' },
    { name: 'Panel Admin', href: '/admin', role: 'admin' },
  ];

  const getInitials = (name?: string) => {
    if (!name) return 'PM';
    const parts = name.trim().split(' ').filter(Boolean);
    const first = parts[0];
    const second = parts[1];
    if (first && second && first[0] && second[0]) {
      return `${first[0]}${second[0]}`.toUpperCase();
    }
    return name.slice(0, 2).toUpperCase();
  };

  const handleLogout = () => {
    logout();
    setProfileDropdownOpen(false);
    router.push('/');
  };

  const isMahasiswa = user?.role === 'mahasiswa' || String(user?.role || '').toUpperCase() === 'MAHASISWA';

  const landingNavItems = [
    { name: 'Beranda', href: '#hero' },
    { name: 'Fitur', href: '#ai-matching' },
    { name: 'Proyek', href: '/projects' },
    { name: 'Komunitas', href: '#community' },
    { name: 'FAQ', href: '#faq' },
  ];

  return (
    <>
      {/* Desktop Navigation: Landing Page */}
      {isLandingPage && (
        <nav className="hidden lg:flex items-center gap-1">
          {landingNavItems.map((item) => (
            <a
              key={item.name}
              href={item.href}
              className="px-4 py-2 rounded-full text-xs font-semibold text-slate-600 hover:text-[#0B57D0] hover:bg-[#EFF6FF] transition-all"
            >
              {item.name}
            </a>
          ))}
          {user && (
            <Link
              href={isMahasiswa ? '/dashboard' : '/admin'}
              className="px-4 py-2 rounded-full text-xs font-bold text-[#0B57D0] bg-[#EFF6FF] hover:bg-[#DBEAFE] transition-all ml-1"
            >
              Dasbor Saya →
            </Link>
          )}
        </nav>
      )}

      {/* Desktop Navigation: Internal Public Pages */}
      {!isLandingPage && !isAuthPage && (
        <nav className="hidden md:flex items-center gap-1 p-1 rounded-full">
          {user ? (
            navLinks.map((link) => {
              const isActive = pathname === link.href;
              if (link.role === 'admin' && isMahasiswa) return null;
              if (link.role === 'mahasiswa' && !isMahasiswa) return null;

              return (
                <Link
                  key={link.href}
                  href={link.href}
                  className={`px-4 py-2 rounded-full text-xs font-bold transition-all ${
                    isActive
                      ? 'text-white bg-[#0B57D0] shadow-xs'
                      : theme === 'light'
                      ? 'text-slate-600 hover:text-[#0B57D0] hover:bg-[#EFF6FF]'
                      : 'text-slate-300 hover:text-white hover:bg-white/10'
                  }`}
                >
                  {link.name}
                </Link>
              );
            })
          ) : (
            <>
              <Link
                href="/"
                className={`px-4 py-2 rounded-full text-xs font-semibold transition-all ${
                  theme === 'light'
                    ? 'text-slate-600 hover:text-[#0B57D0] hover:bg-[#EFF6FF]'
                    : 'text-slate-300 hover:text-white hover:bg-white/10'
                }`}
              >
                Beranda
              </Link>
              <Link
                href="/projects"
                className={`px-4 py-2 rounded-full text-xs font-bold transition-all ${
                  pathname.startsWith('/projects')
                    ? 'text-white bg-[#0B57D0] shadow-xs'
                    : theme === 'light'
                    ? 'text-slate-600 hover:text-[#0B57D0] hover:bg-[#EFF6FF]'
                    : 'text-slate-300 hover:text-white hover:bg-white/10'
                }`}
              >
                Proyek
              </Link>
              <Link
                href="/talents"
                className={`px-4 py-2 rounded-full text-xs font-bold transition-all ${
                  pathname === '/talents'
                    ? 'text-white bg-[#0B57D0] shadow-xs'
                    : theme === 'light'
                    ? 'text-slate-600 hover:text-[#0B57D0] hover:bg-[#EFF6FF]'
                    : 'text-slate-300 hover:text-white hover:bg-white/10'
                }`}
              >
                Direktori Talenta
              </Link>
            </>
          )}
        </nav>
      )}

      {/* Right Header Actions */}
      <div className="flex items-center gap-2 sm:gap-2.5">
        <div className="hidden sm:flex items-center">
          <ThemeSwitcher value={theme} onValueChange={setTheme} />
        </div>

        {isLandingPage && (
          <button
            type="button"
            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
            className="lg:hidden p-2 rounded-full text-slate-700 hover:bg-slate-100 transition-colors cursor-pointer"
            aria-label="Toggle menu navigasi"
          >
            {mobileMenuOpen ? <X className="w-5 h-5" /> : <Menu className="w-5 h-5" />}
          </button>
        )}

        {!user ? (
          !isAuthPage ? (
            <div className="flex items-center gap-2">
              <Link
                href="/auth"
                className="px-5 py-2.5 rounded-full text-xs font-bold text-white bg-[#111827] hover:bg-[#1F2937] shadow-xs transition-all cursor-pointer"
              >
                Masuk
              </Link>
              <Link
                href="/auth?register=true"
                className={`hidden sm:inline-flex px-5 py-2.5 rounded-full text-xs font-bold border transition-all cursor-pointer ${
                  theme === 'light'
                    ? 'text-slate-900 bg-white border-slate-200 hover:border-[#0B57D0] hover:text-[#0B57D0]'
                    : 'text-white bg-white/10 border-white/20 hover:bg-white/20'
                }`}
              >
                Daftar
              </Link>
            </div>
          ) : null
        ) : (
          <>
            <NotificationBell />

            {/* Profile Dropdown */}
            <div className="relative">
              <button
                type="button"
                onClick={() => setProfileDropdownOpen(!profileDropdownOpen)}
                className="flex items-center gap-2.5 pl-2 border-l border-slate-200 hover:opacity-90 transition-all text-left cursor-pointer"
                aria-label="Menu akun pengguna"
              >
                <div className="w-9 h-9 rounded-full bg-[#0B57D0] text-white flex items-center justify-center font-bold text-xs shadow-sm">
                  {getInitials(user.name || user.full_name)}
                </div>
                <div className="hidden sm:block text-left">
                  <span className={`block text-xs font-bold leading-none max-w-[130px] truncate ${theme === 'light' ? 'text-slate-900' : 'text-white'}`}>
                    {user.name || user.full_name}
                  </span>
                  <span className="inline-flex items-center text-[9px] font-bold text-[#0B57D0] bg-[#EFF6FF] px-2 py-0.5 rounded-full mt-1 border border-[#BFDBFE] uppercase">
                    {user.role}
                  </span>
                </div>
              </button>

              {profileDropdownOpen && (
                <div
                  className={`absolute right-0 mt-3 w-72 rounded-3xl p-4 border z-50 space-y-3 backdrop-blur-xl shadow-[0_20px_50px_rgba(11,87,208,0.14)] ${
                    theme === 'light'
                      ? 'bg-white/90 border-white/85 ring-1 ring-slate-200/70 text-slate-900'
                      : 'bg-[#0F172A]/95 border-white/15 text-white'
                  }`}
                >
                  <div className="pb-3 border-b border-slate-200/70">
                    <p className="text-xs font-extrabold">{user.name || user.full_name}</p>
                    <p className="text-[11px] text-slate-500 truncate">{user.email}</p>
                    {user.nim && (
                      <p className="text-[10px] text-[#0B57D0] font-mono font-bold mt-1">NIM: {user.nim}</p>
                    )}
                  </div>

                  <div className="flex items-center justify-between gap-2">
                    <Link
                      href={isMahasiswa ? '/dashboard' : '/admin'}
                      onClick={() => setProfileDropdownOpen(false)}
                      className="inline-flex items-center gap-1.5 text-xs text-[#0B57D0] font-bold hover:underline"
                    >
                      <LayoutDashboard className="w-3.5 h-3.5" />
                      <span>Buka Dasbor</span>
                    </Link>
                    <button
                      type="button"
                      onClick={handleLogout}
                      className="inline-flex items-center gap-1.5 text-xs text-rose-600 font-bold hover:underline cursor-pointer"
                    >
                      <LogOut className="w-3.5 h-3.5" />
                      <span>Keluar</span>
                    </button>
                  </div>
                </div>
              )}
            </div>
          </>
        )}

        {isAuthPage && (
          <Link
            href="/"
            className={`inline-flex items-center gap-1.5 px-4 py-2 rounded-full text-xs font-bold border transition-all ${
              theme === 'light'
                ? 'text-slate-800 bg-white border-slate-200 hover:border-[#0B57D0] hover:text-[#0B57D0]'
                : 'text-white bg-white/10 border-white/20 hover:bg-white/20'
            }`}
          >
            <ArrowLeft className="w-3.5 h-3.5" />
            <span>Beranda</span>
          </Link>
        )}
      </div>

      {/* Mobile Drawer for Landing Page */}
      {isLandingPage && mobileMenuOpen && (
        <div className="lg:hidden absolute top-full left-3 right-3 mt-2 bg-white/95 backdrop-blur-xl rounded-3xl border border-slate-200 shadow-xl p-4 space-y-2 z-50">
          <div className="flex flex-col space-y-1">
            {landingNavItems.map((item) => (
              <a
                key={item.name}
                href={item.href}
                onClick={() => setMobileMenuOpen(false)}
                className="px-4 py-2.5 rounded-2xl text-xs font-bold text-slate-700 hover:bg-[#EFF6FF] hover:text-[#0B57D0] transition-colors"
              >
                {item.name}
              </a>
            ))}
            {user && (
              <Link
                href={isMahasiswa ? '/dashboard' : '/admin'}
                onClick={() => setMobileMenuOpen(false)}
                className="px-4 py-2.5 rounded-2xl text-xs font-bold text-[#0B57D0] bg-[#EFF6FF] hover:bg-[#DBEAFE] transition-colors"
              >
                Buka Dasbor Saya →
              </Link>
            )}
          </div>
        </div>
      )}
    </>
  );
}
