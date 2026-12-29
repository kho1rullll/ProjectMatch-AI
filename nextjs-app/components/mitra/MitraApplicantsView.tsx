'use client';

import React, { useState } from 'react';
import type { MitraApplication } from '@/services/mitraApi';
import { Users, Search, CheckCircle2, XCircle, Clock } from 'lucide-react';

interface MitraApplicantsViewProps {
  applications: MitraApplication[];
  onUpdateStatus: (applicationId: string, status: 'REVIEW' | 'ACCEPTED' | 'REJECTED') => void;
  isUpdating?: boolean;
}

export default function MitraApplicantsView({
  applications,
  onUpdateStatus,
  isUpdating = false,
}: MitraApplicantsViewProps) {
  const [searchQuery, setSearchQuery] = useState('');
  const [filterStatus, setFilterStatus] = useState<'ALL' | 'REVIEW' | 'ACCEPTED' | 'REJECTED'>('ALL');

  const filteredApps = applications.filter((app) => {
    const matchesSearch =
      (app.studentName && app.studentName.toLowerCase().includes(searchQuery.toLowerCase())) ||
      (app.projectTitle && app.projectTitle.toLowerCase().includes(searchQuery.toLowerCase())) ||
      (app.companyName && app.companyName.toLowerCase().includes(searchQuery.toLowerCase()));

    const status = app.status?.toUpperCase() || 'REVIEW';
    const matchesStatus = filterStatus === 'ALL' || status === filterStatus;

    return matchesSearch && matchesStatus;
  });

  const acceptedCount = applications.filter((a) => a.status === 'ACCEPTED').length;
  const reviewCount = applications.filter((a) => !a.status || a.status === 'REVIEW').length;
  const rejectedCount = applications.filter((a) => a.status === 'REJECTED').length;

  return (
    <div className="space-y-6">
      <div className="bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.1)] space-y-4">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div>
            <h2 className="text-base sm:text-lg font-extrabold text-[#0F172A] flex items-center gap-2">
              <Users className="w-5 h-5 text-[#0B57D0]" />
              <span>Daftar Pelamar Masuk</span>
            </h2>
            <p className="text-xs text-[#64748B] mt-0.5">
              Evaluasi kandidat mahasiswa berdasarkan skor kecocokan AI dan tentukan keputusan penerimaan.
            </p>
          </div>

          <div className="flex items-center gap-2">
            <span className="text-xs font-bold px-3.5 py-1.5 rounded-full bg-amber-50 text-amber-800 border border-amber-200">
              Ditinjau: <strong>{reviewCount}</strong>
            </span>
            <span className="text-xs font-bold px-3.5 py-1.5 rounded-full bg-emerald-50 text-emerald-700 border border-emerald-200">
              Diterima: <strong>{acceptedCount}</strong>
            </span>
          </div>
        </div>

        <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-3 pt-3 border-t border-slate-100">
          <div className="relative flex-1 max-w-md">
            <Search className="w-4 h-4 absolute left-4 top-1/2 -translate-y-1/2 text-[#0B57D0]" />
            <input
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Cari nama mahasiswa atau proyek..."
              className="w-full pl-11 pr-4 py-2.5 bg-[#F8FAFC] border border-slate-200 rounded-full text-xs text-[#0F172A] placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0] transition-all"
            />
          </div>

          <div className="flex items-center gap-1.5 bg-[#F4F7FC] p-1.5 rounded-full border border-slate-200 text-xs font-semibold overflow-x-auto no-scrollbar">
            {[
              { id: 'ALL' as const, label: `Semua (${applications.length})` },
              { id: 'REVIEW' as const, label: `Ditinjau (${reviewCount})` },
              { id: 'ACCEPTED' as const, label: `Diterima (${acceptedCount})` },
              { id: 'REJECTED' as const, label: `Ditolak (${rejectedCount})` },
            ].map((tab) => (
              <button
                key={tab.id}
                type="button"
                onClick={() => setFilterStatus(tab.id)}
                className={`px-3.5 py-1.5 rounded-full transition-all cursor-pointer whitespace-nowrap ${
                  filterStatus === tab.id
                    ? 'bg-[#0B57D0] text-white font-bold shadow-xs'
                    : 'text-slate-600 hover:text-[#0B57D0]'
                }`}
              >
                {tab.label}
              </button>
            ))}
          </div>
        </div>
      </div>

      <div className="space-y-4">
        {filteredApps.length === 0 ? (
          <div className="bg-white rounded-3xl p-12 text-center border border-slate-200 space-y-2">
            <Users className="w-10 h-10 text-slate-300 mx-auto" />
            <p className="font-extrabold text-[#0F172A] text-sm">Tidak Ada Pelamar Ditemukan</p>
            <p className="text-xs text-slate-500">Coba sesuaikan kata kunci atau filter status lamaran.</p>
          </div>
        ) : (
          filteredApps.map((app) => {
            const currentStatus = app.status?.toUpperCase() || 'REVIEW';
            return (
              <div
                key={app.id}
                className="bg-white rounded-3xl p-6 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] hover:border-[#93C5FD] transition-all flex flex-col md:flex-row md:items-center justify-between gap-4"
              >
                <div className="flex items-start sm:items-center gap-4 min-w-0">
                  <div className="w-12 h-12 rounded-full bg-[#EFF6FF] text-[#0B57D0] font-extrabold text-sm flex items-center justify-center shrink-0 border border-[#BFDBFE]">
                    {(app.studentName || 'RS').split(' ').map((n) => n[0]).join('').slice(0, 2).toUpperCase()}
                  </div>

                  <div className="min-w-0 space-y-1">
                    <div className="flex items-center gap-2.5 flex-wrap">
                      <h3 className="font-extrabold text-[#0F172A] text-sm">{app.studentName || 'Raden Satria'}</h3>
                      <span className="text-[10px] font-extrabold text-[#0B57D0] bg-[#EFF6FF] px-3 py-0.5 rounded-full border border-[#BFDBFE]">
                        {app.matchScore}% Match AI
                      </span>
                    </div>

                    <p className="text-xs text-[#64748B]">
                      Melamar Lowongan: <strong className="text-[#0F172A] font-bold">{app.projectTitle}</strong>
                    </p>
                    <p className="text-[11px] text-slate-400 font-medium">Diajukan: {app.appliedAt}</p>
                  </div>
                </div>

                <div className="flex items-center justify-between sm:justify-end gap-3 shrink-0 pt-3 md:pt-0 border-t md:border-t-0 border-slate-100">
                  <span
                    className={`inline-flex items-center gap-1.5 text-[11px] font-bold px-3.5 py-1.5 rounded-full ${
                      currentStatus === 'ACCEPTED'
                        ? 'bg-emerald-50 text-emerald-700 border border-emerald-200'
                        : currentStatus === 'REJECTED'
                        ? 'bg-rose-50 text-rose-700 border border-rose-200'
                        : 'bg-amber-50 text-amber-800 border border-amber-200'
                    }`}
                  >
                    {currentStatus === 'ACCEPTED' ? (
                      <>
                        <CheckCircle2 className="w-3.5 h-3.5" /> Diterima
                      </>
                    ) : currentStatus === 'REJECTED' ? (
                      <>
                        <XCircle className="w-3.5 h-3.5" /> Ditolak
                      </>
                    ) : (
                      <>
                        <Clock className="w-3.5 h-3.5" /> Ditinjau
                      </>
                    )}
                  </span>

                  <div className="flex items-center gap-2">
                    {currentStatus !== 'ACCEPTED' && (
                      <button
                        type="button"
                        disabled={isUpdating}
                        onClick={() => onUpdateStatus(app.id, 'ACCEPTED')}
                        className="px-4 py-2 bg-[#111827] hover:bg-[#1F2937] text-white rounded-full text-xs font-bold transition-all cursor-pointer"
                      >
                        Terima
                      </button>
                    )}

                    {currentStatus !== 'REJECTED' && (
                      <button
                        type="button"
                        disabled={isUpdating}
                        onClick={() => onUpdateStatus(app.id, 'REJECTED')}
                        className="px-4 py-2 bg-rose-50 hover:bg-rose-100 text-rose-600 border border-rose-200 rounded-full text-xs font-bold transition-all cursor-pointer"
                      >
                        Tolak
                      </button>
                    )}

                    {currentStatus !== 'REVIEW' && (
                      <button
                        type="button"
                        disabled={isUpdating}
                        onClick={() => onUpdateStatus(app.id, 'REVIEW')}
                        className="px-4 py-2 bg-[#F8FAFC] hover:bg-slate-100 text-slate-700 border border-slate-200 rounded-full text-xs font-bold transition-all cursor-pointer"
                      >
                        Tinjau
                      </button>
                    )}
                  </div>
                </div>
              </div>
            );
          })
        )}
      </div>
    </div>
  );
}
