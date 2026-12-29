'use client';

import React from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/lib/auth-context';
import { useTheme } from '@/lib/theme-context';
import BrandHeaderLink from '@/components/BrandLogo';
import {
  BarChart3,
  Briefcase,
  PlusCircle,
  Users,
  Target,
  ArrowLeft,
  LogOut,
  X,
} from 'lucide-react';

export type MitraTab = 'overview' | 'my-projects' | 'post-project' | 'applicants' | 'talents';

interface MitraSidebarProps {
  activeTab: MitraTab;
  onSelectTab: (tab: MitraTab) => void;
  mobileOpen: boolean;
  onCloseMobile: () => void;
  pendingApplicantsCount?: number;
}

export default function MitraSidebar({
  activeTab,
  onSelectTab,
  mobileOpen,
  onCloseMobile,
  pendingApplicantsCount = 0,
}: MitraSidebarProps) {
  const router = useRouter();
  const { user, logout } = useAuth();
  const { theme } = useTheme();
  const isLight = theme === 'light';
  const isDark = theme === 'dark';

  const partnerName = user?.name || 'Dr. Hendra Gunawan';
  const companyName = user?.organization || 'BioInformatika Nusantara';

  const navItems: Array<{
    id: MitraTab;
    label: string;
    icon: React.ReactNode;
    badge?: number;
  }> = [
    { id: 'overview', label: 'Ringkasan & Metrik', icon: <BarChart3 className="w-4 h-4" /> },
    { id: 'my-projects', label: 'Lowongan Proyek Saya', icon: <Briefcase className="w-4 h-4" /> },
    { id: 'post-project', label: 'Pasang Lowongan Baru', icon: <PlusCircle className="w-4 h-4" /> },
    {
      id: 'applicants',
      label: 'Tinjau Pelamar',
      icon: <Users className="w-4 h-4" />,
      badge: pendingApplicantsCount > 0 ? pendingApplicantsCount : undefined,
    },
    { id: 'talents', label: 'Eksplorasi Talenta 5D', icon: <Target className="w-4 h-4" /> },
  ];

  const handleNavClick = (tab: MitraTab) => {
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
              subtitle={
                <span className="text-[10px] uppercase tracking-wider text-[#0B57D0] font-extrabold block">
                  Portal Mitra Industri
                </span>
              }
            />

            <button
              type="button"
              onClick={onCloseMobile}
              className="lg:hidden p-2 text-slate-400 hover:text-slate-700 hover:bg-slate-100 rounded-full cursor-pointer"
              aria-label="Tutup menu"
            >
              <X className="w-4 h-4" />
            </button>
          </div>

          <nav className="p-4 space-y-1.5">
            <p className="px-3 pb-2 text-[10px] font-bold text-slate-400 uppercase tracking-wider">
              Menu Mitra
            </p>

            {navItems.map((item) => {
              const isActive = activeTab === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => handleNavClick(item.id)}
                  className={`w-full flex items-center justify-between px-4 py-3 rounded-full text-xs font-bold transition-all cursor-pointer text-left ${
                    isActive
                      ? 'bg-[#0B57D0] text-white shadow-[0_8px_20px_-6px_rgba(11,87,208,0.5)]'
                      : isLight
                      ? 'text-slate-600 hover:text-[#0B57D0] hover:bg-[#EFF6FF]'
                      : 'text-slate-300 hover:text-white hover:bg-white/10'
                  }`}
                >
                  <div className="flex items-center gap-3">
                    <span className="leading-none">{item.icon}</span>
                    <span>{item.label}</span>
                  </div>

                  {item.badge !== undefined && (
                    <span
                      className={`text-[10px] font-extrabold px-2 py-0.5 rounded-full ${
                        isActive ? 'bg-white/20 text-white' : 'bg-[#EFF6FF] text-[#0B57D0] border border-[#BFDBFE]'
                      }`}
                    >
                      {item.badge}
                    </span>
                  )}
                </button>
              );
            })}
          </nav>
        </div>

        <div
          className={`p-4 border-t space-y-3 ${
            isLight ? 'border-slate-100 bg-[#F8FAFC] text-slate-900' : 'border-white/10 bg-black/20 text-white'
          }`}
        >
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-full bg-[#0B57D0] text-white flex items-center justify-center font-extrabold text-xs shrink-0">
              {partnerName.split(' ').map((n) => n[0]).join('').slice(0, 2).toUpperCase()}
            </div>
            <div className="min-w-0 flex-1">
              <p className="text-xs font-extrabold truncate">{partnerName}</p>
              <p className="text-[10px] text-[#0B57D0] font-bold truncate">{companyName}</p>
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
