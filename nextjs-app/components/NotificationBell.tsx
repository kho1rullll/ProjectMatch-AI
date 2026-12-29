'use client';

import React, { useState, useEffect, useRef } from 'react';
import { api, getStoredToken } from '@/lib/api-client';
import { Bell, CheckCheck, Sparkles, Info } from 'lucide-react';
import { useTheme } from '@/lib/theme-context';

interface NotificationItem {
  id: string;
  type: string;
  title: string;
  message: string;
  match_id?: string;
  is_read: boolean;
  created_at: string;
}

export default function NotificationBell() {
  const { theme } = useTheme();
  const [notifications, setNotifications] = useState<NotificationItem[]>([]);
  const [isOpen, setIsOpen] = useState(false);
  const [unreadCount, setUnreadCount] = useState(0);
  const dropdownRef = useRef<HTMLDivElement>(null);

  const fetchNotifications = async () => {
    try {
      const data = await api.notifications.getNotifications();
      setNotifications(data);
      setUnreadCount(data.filter((n: NotificationItem) => !n.is_read).length);
    } catch {
      const mockNotifs: NotificationItem[] = [
        {
          id: 'notif-1',
          type: 'match_result',
          title: 'Rekomendasi Lowongan Baru Cocok (92%)',
          message: "Lowongan 'Junior AI & Python Backend Engineer' di BioInformatika Nusantara sangat sesuai dengan repositori GitHub Anda.",
          is_read: false,
          created_at: new Date().toISOString(),
        },
        {
          id: 'notif-2',
          type: 'system',
          title: 'Portofolio GitHub Berhasil Disinkronkan',
          message: 'Sintesis kompetensi repositori GitHub Anda telah selesai diproses oleh mesin AI.',
          is_read: true,
          created_at: new Date(Date.now() - 3600000).toISOString(),
        },
      ];
      setNotifications(mockNotifs);
      setUnreadCount(mockNotifs.filter((n) => !n.is_read).length);
    }
  };

  useEffect(() => {
    fetchNotifications();

    const token = getStoredToken();
    if (token) {
      try {
        const wsUrl = `ws://localhost:8000/ws/notifications?token=${token}`;
        const ws = new WebSocket(wsUrl);

        ws.onmessage = (event) => {
          try {
            const data = JSON.parse(event.data);
            if (data.type === 'match_result' || data.type === 'system') {
              setNotifications((prev) => [data, ...prev]);
              setUnreadCount((c) => c + 1);
            }
          } catch {}
        };

        return () => {
          ws.close();
        };
      } catch {}
    }
  }, []);

  useEffect(() => {
    function handleClickOutside(event: MouseEvent) {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target as Node)) {
        setIsOpen(false);
      }
    }
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  const handleMarkAsRead = async (id: string, e: React.MouseEvent) => {
    e.stopPropagation();
    try {
      await api.notifications.markAsRead(id);
      setNotifications((prev) =>
        prev.map((n) => (n.id === id ? { ...n, is_read: true } : n))
      );
      setUnreadCount((c) => Math.max(0, c - 1));
    } catch {
      setNotifications((prev) =>
        prev.map((n) => (n.id === id ? { ...n, is_read: true } : n))
      );
      setUnreadCount((c) => Math.max(0, c - 1));
    }
  };

  const isLight = theme === 'light';

  return (
    <div className="relative" ref={dropdownRef}>
      <button
        type="button"
        onClick={() => setIsOpen(!isOpen)}
        className={`relative p-2.5 rounded-full transition-colors cursor-pointer ${
          isLight
            ? 'text-slate-600 hover:text-[#0B57D0] hover:bg-[#EFF6FF]'
            : 'text-slate-300 hover:text-white hover:bg-white/10'
        }`}
        aria-label="Notifikasi Real-time"
      >
        <Bell className="w-5 h-5" />
        {unreadCount > 0 && (
          <span className="absolute top-1.5 right-1.5 w-4 h-4 bg-[#0B57D0] text-white text-[10px] font-black rounded-full flex items-center justify-center shadow-sm">
            {unreadCount}
          </span>
        )}
      </button>

      {isOpen && (
        <div
          className={`absolute right-0 mt-2.5 w-80 sm:w-96 rounded-3xl border z-50 overflow-hidden backdrop-blur-xl shadow-[0_20px_50px_rgba(11,87,208,0.14)] ${
            isLight
              ? 'bg-white/92 border-white/85 ring-1 ring-slate-200/80 text-slate-900'
              : 'bg-[#0F172A]/95 border-white/15 text-white'
          }`}
        >
          <div className={`p-4 border-b flex items-center justify-between ${isLight ? 'border-slate-100' : 'border-white/10'}`}>
            <div className="flex items-center gap-2">
              <span className="w-2 h-2 rounded-full bg-[#0B57D0] animate-pulse" />
              <h4 className="font-extrabold text-sm">Notifikasi Real-Time</h4>
            </div>
            <span className="text-[11px] font-bold text-[#0B57D0] bg-[#EFF6FF] px-2.5 py-0.5 rounded-full">
              {unreadCount} Baru
            </span>
          </div>

          <div className={`max-h-80 overflow-y-auto divide-y ${isLight ? 'divide-slate-100' : 'divide-white/10'}`}>
            {notifications.length === 0 ? (
              <div className="p-6 text-center text-xs text-slate-400">
                Belum ada notifikasi yang masuk.
              </div>
            ) : (
              notifications.map((n) => (
                <div
                  key={n.id}
                  className={`p-4 text-xs transition-colors flex items-start justify-between gap-3 ${
                    n.is_read
                      ? isLight
                        ? 'bg-white/60 opacity-80'
                        : 'bg-transparent opacity-75'
                      : isLight
                      ? 'bg-[#EFF6FF]/75 border-l-2 border-[#0B57D0]'
                      : 'bg-[#0B57D0]/15 border-l-2 border-[#38BDF8]'
                  }`}
                >
                  <div className="space-y-1 flex-1">
                    <div className="flex items-center gap-1.5">
                      {n.type === 'match_result' ? (
                        <Sparkles className="w-3.5 h-3.5 text-[#0B57D0] shrink-0" />
                      ) : (
                        <Info className="w-3.5 h-3.5 text-slate-500 shrink-0" />
                      )}
                      <p className="font-bold leading-snug">{n.title}</p>
                    </div>
                    <p className={`leading-relaxed ${isLight ? 'text-slate-600' : 'text-slate-300'}`}>{n.message}</p>
                    <p className="text-[10px] text-slate-400 font-mono">
                      {new Date(n.created_at).toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' })}
                    </p>
                  </div>

                  {!n.is_read && (
                    <button
                      type="button"
                      onClick={(e) => handleMarkAsRead(n.id, e)}
                      className="p-1.5 rounded-full text-[#0B57D0] hover:bg-[#DBEAFE] transition-colors cursor-pointer shrink-0"
                      title="Tandai Sudah Dibaca"
                    >
                      <CheckCheck className="w-4 h-4" />
                    </button>
                  )}
                </div>
              ))
            )}
          </div>
        </div>
      )}
    </div>
  );
}
