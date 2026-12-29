'use client';

import React, { useState, Suspense } from 'react';
import AdminSidebar, { AdminTab } from './AdminSidebar';
import AdminOverviewView from './AdminOverviewView';
import AdminUsersView from './AdminUsersView';
import NotificationBell from '@/components/NotificationBell';
import { ThemeSwitcher } from '@/components/ui/apple-liquid-glass-switcher';
import { useTheme } from '@/lib/theme-context';
import { useAuth } from '@/lib/auth-context';
import { Menu } from 'lucide-react';

function AdminDashboardContent() {
  const [activeTab, setActiveTab] = useState<AdminTab>('overview');
  const [mobileSidebarOpen, setMobileSidebarOpen] = useState(false);
  const { user } = useAuth();
  const { theme, setTheme } = useTheme();
  const isLight = theme === 'light';
  const isDark = theme === 'dark';

  const getTabTitle = () => {
    switch (activeTab) {
      case 'users':
        return 'Manajemen Akun Pengguna & Hak Akses';
      case 'overview':
      default:
        return 'Monitoring & Statistik Agregasi Lowongan';
    }
  };

  return (
    <div
      data-theme={theme}
      className={`min-h-screen relative overflow-hidden flex transition-colors duration-300 ${
        isLight ? 'bg-[#F8FAFC] text-[#0F172A]' : isDark ? 'bg-[#090E1A] text-white' : 'bg-[#0D172E] text-slate-100'
      }`}
    >
      <AdminSidebar
        activeTab={activeTab}
        onSelectTab={setActiveTab}
        mobileOpen={mobileSidebarOpen}
        onCloseMobile={() => setMobileSidebarOpen(false)}
      />

      <div className="flex-1 lg:pl-64 flex flex-col min-w-0">
        <header
          className={`h-20 sticky top-0 z-30 backdrop-blur-xl border-b px-4 sm:px-8 flex items-center justify-between transition-colors duration-300 ${
            isLight
              ? 'bg-white/75 border-slate-200/80 text-[#0F172A]'
              : isDark
              ? 'bg-[#0F172A]/80 border-white/10 text-white'
              : 'bg-[#12203F]/80 border-blue-400/20 text-slate-50'
          }`}
        >
          <div className="flex items-center gap-3 min-w-0">
            <button
              type="button"
              onClick={() => setMobileSidebarOpen(true)}
              className="lg:hidden p-2.5 text-slate-600 hover:bg-slate-100 rounded-full cursor-pointer"
              aria-label="Buka menu navigasi"
            >
              <Menu className="w-5 h-5" />
            </button>
            <h2 className="text-sm sm:text-base font-extrabold tracking-tight truncate">
              {getTabTitle()}
            </h2>
          </div>

          <div className="flex items-center gap-2.5 sm:gap-4">
            <ThemeSwitcher value={theme} onValueChange={setTheme} />
            <NotificationBell />
            <div className={`h-6 w-px hidden sm:block ${isLight ? 'bg-slate-200' : 'bg-white/15'}`} />

            <div className="flex items-center gap-2.5">
              <span className="text-xs font-bold hidden sm:inline">
                {user?.name || user?.full_name || 'Administrator ProjectMatch AI'}
              </span>
              <div className="w-9 h-9 rounded-full bg-[#0B57D0] text-white flex items-center justify-center font-extrabold text-xs shadow-sm">
                ADM
              </div>
            </div>
          </div>
        </header>

        <main className="flex-1 p-4 sm:p-8 max-w-6xl w-full mx-auto space-y-6">
          {activeTab === 'overview' && <AdminOverviewView />}
          {activeTab === 'users' && <AdminUsersView />}
        </main>
      </div>
    </div>
  );
}

export default function AdminDashboardContainer() {
  return (
    <Suspense
      fallback={
        <div className="min-h-screen flex items-center justify-center text-xs text-slate-500">
          Memuat Portal Administrator...
        </div>
      }
    >
      <AdminDashboardContent />
    </Suspense>
  );
}
