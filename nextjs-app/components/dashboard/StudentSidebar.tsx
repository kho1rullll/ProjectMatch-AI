'use client';

import React from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/lib/auth-context';
import { Home, Briefcase, Bookmark, LogOut, ArrowLeft, X } from 'lucide-react';
import { Github } from '@/components/icons/GithubIcon';
import BrandHeaderLink from '@/components/BrandLogo';
import { useTheme } from '@/lib/theme-context';

export type DashboardTab = 'overview' | 'github' | 'jobs' | 'bookmarks';

interface StudentSidebarProps {
  activeTab: DashboardTab;
  onSelectTab: (tab: DashboardTab) => void;
  mobileOpen: boolean;
  onCloseMobile: () => void;
}

export default function StudentSidebar({
  activeTab,
  onSelectTab,
  mobileOpen,
  onCloseMobile,
}: StudentSidebarProps) {
  const router = useRouter();
  const { user, logout } = useAuth();
  const { theme } = useTheme();
  const isLight = theme === 'light';
  const isDark = theme === 'dark';

  const studentName = user?.name || user?.full_name || 'Mahasiswa';
  const nim = user?.nim || '-';

  const navItems: Array<{
    id: DashboardTab;
    label: string;
    icon: React.ReactNode;
  }> = [
    { id: 'overview', label: 'Ringkasan & Radar', icon: <Home className="w-4 h-4" /> },
    { id: 'github', label: 'Tautkan Akun GitHub', icon: <Github className="w-4 h-4" /> },
    { id: 'jobs', label: 'Eksplorasi Lowongan', icon: <Briefcase className="w-4 h-4" /> },
    { id: 'bookmarks', label: 'Lowongan Tersimpan', icon: <Bookmark className="w-4 h-4" /> },
  ];

  const handleNavClick = (tab: DashboardTab) => {
    onSelectTab(tab);
    onCloseMobile();
  };

  const handleLogout = () => {
    logout();
    router.push('/');
  };

  return (
    <>
      {mobileOpen && (
        <div
          className="fixed inset-0 bg-slate-950/40 backdrop-blur-xs z-40 lg:hidden"
          onClick={onCloseMobile}
          aria-hidden="true"
        />
      )}

      <aside
        className={`fixed top-0 bottom-0 left-0 z-50 w-64 backdrop-blur-xl border-r flex flex-col justify-between transition-transform duration-200 lg:translate-x-0 ${
          isLight
            ? 'bg-white/90 border-slate-200/80 text-slate-800'
            : isDark
            ? 'bg-[#0F172A]/95 border-white/10 text-white'
            : 'bg-[#12203F]/95 border-blue-400/20 text-slate-50'
        } ${mobileOpen ? 'translate-x-0' : '-translate-x-full'}`}
      >
        <div>
          <div className={`h-20 px-6 border-b flex items-center justify-between ${isLight ? 'border-slate-100' : 'border-white/10'}`}>
            <BrandHeaderLink
              href="/"
              variant={isLight ? 'light' : 'dark'}
              size="md"
              subtitle={<span className="text-[11px] text-[#0B57D0] font-bold block">Portal Mahasiswa</span>}
            />

            <button
              type="button"
              onClick={onCloseMobile}
              className="lg:hidden p-2 text-slate-400 hover:text-slate-700 rounded-full hover:bg-slate-100 cursor-pointer"
              aria-label="Tutup menu"
            >
              <X className="w-4 h-4" />
            </button>
          </div>

          <nav className="p-4 space-y-1.5">
            <p className="px-3 pb-2 text-[10px] font-bold text-slate-400 uppercase tracking-wider">
              Menu Mahasiswa
            </p>

            {navItems.map((item) => {
              const isActive = activeTab === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => handleNavClick(item.id)}
                  className={`w-full flex items-center gap-3 px-4 py-3 rounded-full text-xs font-bold transition-all cursor-pointer text-left ${
                    isActive
                      ? 'bg-[#0B57D0] text-white shadow-[0_8px_20px_-6px_rgba(11,87,208,0.5)]'
                      : isLight
                      ? 'text-slate-600 hover:text-[#0B57D0] hover:bg-[#EFF6FF]'
                      : 'text-slate-300 hover:text-white hover:bg-white/10'
                  }`}
                >
                  <span className="leading-none">{item.icon}</span>
                  <span>{item.label}</span>
                </button>
              );
            })}
          </nav>
        </div>

        <div
          className={`p-4 space-y-3 border-t ${
            isLight
              ? 'border-slate-100 bg-[#F8FAFC] text-slate-900'
              : 'border-white/10 bg-black/20 text-white'
          }`}
        >
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-full bg-[#EFF6FF] text-[#0B57D0] flex items-center justify-center font-extrabold text-xs shrink-0 border border-[#BFDBFE]">
              {studentName
                .split(' ')
                .filter(Boolean)
                .map((n) => n[0])
                .join('')
                .slice(0, 2)
                .toUpperCase()}
            </div>
            <div className="min-w-0 flex-1">
              <p className="text-xs font-extrabold truncate">{studentName}</p>
              <p className="text-[11px] font-mono text-slate-500 truncate">NIM: {nim}</p>
            </div>
          </div>

          <div className={`flex items-center justify-between text-xs pt-2.5 border-t font-bold ${isLight ? 'border-slate-200/70' : 'border-white/10'}`}>
            <Link
              href="/"
              className={`transition-colors flex items-center gap-1.5 ${
                isLight ? 'text-slate-600 hover:text-[#0B57D0]' : 'text-slate-300 hover:text-white'
              }`}
            >
              <ArrowLeft className="w-3.5 h-3.5 text-[#0B57D0]" />
              <span>Beranda</span>
            </Link>
            <button
              type="button"
              onClick={handleLogout}
              className="text-rose-600 hover:text-rose-700 transition-colors cursor-pointer flex items-center gap-1.5"
            >
              <LogOut className="w-3.5 h-3.5" />
              <span>Keluar</span>
            </button>
          </div>
        </div>
      </aside>
    </>
  );
}
