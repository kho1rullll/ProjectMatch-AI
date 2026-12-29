'use client';

import React, { useState } from 'react';
import { Building2, CheckCircle2, Plus, X } from 'lucide-react';
import { ALL_PROJECTS, ProjectItem } from '@/lib/data';

interface ApplicationItem {
  id: string;
  projectTitle: string;
  companyName: string;
  matchScore: number;
  status: 'SUBMITTED' | 'REVIEWING' | 'ACCEPTED';
  appliedDate: string;
  notes: string;
}

export default function ApplyMitraView({
  initialSelectedProject,
}: {
  initialSelectedProject?: ProjectItem | null;
}) {
  const [applications, setApplications] = useState<ApplicationItem[]>([
    {
      id: 'app-001',
      projectTitle: 'Pengembangan Engine NLP Berbasis Transformer untuk Riset Medis',
      companyName: 'BioInformatika Nusantara & RS Cipto',
      matchScore: 94,
      status: 'REVIEWING',
      appliedDate: '2 hari lalu',
      notes: 'Berkas portofolio dan CV sedang ditinjau oleh tim teknis mitra.',
    },
    {
      id: 'app-002',
      projectTitle: 'Redesain Sistem Dashboard Telemetri IoT & Smart Campus',
      companyName: 'Pusat Riset Smart City ITB',
      matchScore: 88,
      status: 'ACCEPTED',
      appliedDate: '1 minggu lalu',
      notes: 'Selamat! Anda diterima untuk posisi magang riset.',
    },
    {
      id: 'app-003',
      projectTitle: 'Computer Vision untuk Deteksi Cacat Mutu Produk Manufaktur Otomotif',
      companyName: 'PT Rekayasa Industri Presisi',
      matchScore: 91,
      status: 'SUBMITTED',
      appliedDate: 'Kemarin',
      notes: 'Lamaran terkirim dan menunggu antrean tinjauan.',
    },
  ]);

  const [isApplyModalOpen, setIsApplyModalOpen] = useState(Boolean(initialSelectedProject));
  const [selectedProjectId, setSelectedProjectId] = useState<string>(
    initialSelectedProject?.id || ALL_PROJECTS[0]?.id || ''
  );
  const [coverNote, setCoverNote] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [successMessage, setSuccessMessage] = useState<string | null>(null);

  const handleApplySubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setIsSubmitting(true);

    const targetProject = ALL_PROJECTS.find((p) => p.id === selectedProjectId);
    if (!targetProject) {
      setIsSubmitting(false);
      return;
    }

    setTimeout(() => {
      const newApp: ApplicationItem = {
        id: `app-${Date.now().toString(36)}`,
        projectTitle: targetProject.title,
        companyName: targetProject.company,
        matchScore: targetProject.matchScore,
        status: 'SUBMITTED',
        appliedDate: 'Hari ini',
        notes: coverNote || 'Lamaran diajukan dengan portofolio terverifikasi.',
      };

      setApplications([newApp, ...applications]);
      setIsSubmitting(false);
      setIsApplyModalOpen(false);
      setCoverNote('');
      setSuccessMessage(`Berhasil mengajukan lamaran ke "${targetProject.title}".`);

      setTimeout(() => setSuccessMessage(null), 4000);
    }, 400);
  };

  const getStatusBadge = (status: ApplicationItem['status']) => {
    switch (status) {
      case 'ACCEPTED':
        return (
          <span className="text-xs font-bold text-emerald-700 bg-emerald-50 px-3 py-1 rounded-full border border-emerald-200">
            Diterima
          </span>
        );
      case 'REVIEWING':
        return (
          <span className="text-xs font-bold text-amber-800 bg-amber-50 px-3 py-1 rounded-full border border-amber-200">
            Sedang Ditinjau
          </span>
        );
      case 'SUBMITTED':
      default:
        return (
          <span className="text-xs font-bold text-[#0B57D0] bg-[#EFF6FF] px-3 py-1 rounded-full border border-[#BFDBFE]">
            Terkirim
          </span>
        );
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
          <h1 className="text-xl sm:text-2xl font-extrabold text-[#0F172A] tracking-tight">
            Status Lamaran Proyek
          </h1>
          <p className="text-xs text-[#64748B] mt-1">
            Pantau perkembangan proses lamaran proyek mitra industri Anda di sini.
          </p>
        </div>
        <button
          type="button"
          onClick={() => setIsApplyModalOpen(true)}
          className="px-5 py-2.5 rounded-full text-xs font-bold text-white bg-[#111827] hover:bg-[#1F2937] shadow-sm transition-all cursor-pointer w-fit inline-flex items-center gap-1.5"
        >
          <Plus className="w-4 h-4" />
          <span>Ajukan Lamaran Baru</span>
        </button>
      </div>

      {successMessage && (
        <div className="p-4 rounded-2xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-xs font-bold flex items-center gap-2">
          <CheckCircle2 className="w-4 h-4 text-emerald-600 shrink-0" />
          <span>{successMessage}</span>
        </div>
      )}

      <div className="space-y-4">
        {applications.map((app) => (
          <div
            key={app.id}
            className="bg-white rounded-3xl p-6 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.08)] space-y-3"
          >
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2">
              <div>
                <div className="flex items-center gap-2 text-xs text-slate-500 font-medium">
                  <span>{app.appliedDate}</span>
                  <span>•</span>
                  <span className="font-bold text-[#0B57D0]">{app.matchScore}% Match</span>
                </div>
                <h3 className="text-base font-extrabold text-[#0F172A] mt-1">{app.projectTitle}</h3>
                <p className="text-xs text-[#64748B] font-semibold mt-1 inline-flex items-center gap-1.5">
                  <Building2 className="w-3.5 h-3.5 text-[#0B57D0]" />
                  <span>{app.companyName}</span>
                </p>
              </div>
              <div className="shrink-0">{getStatusBadge(app.status)}</div>
            </div>

            <div className="p-3.5 rounded-2xl bg-[#F8FAFC] border border-slate-100 text-xs text-[#64748B]">
              <span className="font-bold text-[#0F172A]">Catatan: </span>
              <span>{app.notes}</span>
            </div>
          </div>
        ))}
      </div>

      {isApplyModalOpen && (
        <div className="fixed inset-0 z-50 bg-slate-950/50 backdrop-blur-md flex items-center justify-center p-4">
          <div className="bg-white/95 backdrop-blur-xl rounded-3xl max-w-md w-full p-6 sm:p-7 shadow-2xl border border-white/90 ring-1 ring-slate-200 space-y-4">
            <div className="flex items-center justify-between pb-3 border-b border-slate-100">
              <h3 className="text-base font-extrabold text-[#0F172A]">Ajukan Lamaran ke Mitra</h3>
              <button
                type="button"
                onClick={() => setIsApplyModalOpen(false)}
                className="p-1.5 rounded-full text-slate-400 hover:text-slate-700 hover:bg-slate-100 cursor-pointer"
                aria-label="Tutup"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <form onSubmit={handleApplySubmit} className="space-y-4 text-xs">
              <div className="space-y-1.5">
                <label className="font-bold text-slate-700 block">Pilih Proyek Mitra</label>
                <select
                  value={selectedProjectId}
                  onChange={(e) => setSelectedProjectId(e.target.value)}
                  className="w-full px-4 py-3 rounded-2xl bg-[#F8FAFC] border border-slate-200 text-xs font-medium text-[#0F172A] focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0]"
                >
                  {ALL_PROJECTS.map((proj) => (
                    <option key={proj.id} value={proj.id}>
                      {proj.title} ({proj.company})
                    </option>
                  ))}
                </select>
              </div>

              <div className="space-y-1.5">
                <label className="font-bold text-slate-700 block">Pesan Pengantar (Opsional)</label>
                <textarea
                  rows={3}
                  value={coverNote}
                  onChange={(e) => setCoverNote(e.target.value)}
                  placeholder="Tuliskan pengalaman atau motivasi Anda..."
                  className="w-full p-3.5 rounded-2xl bg-[#F8FAFC] border border-slate-200 text-xs text-[#0F172A] focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0]"
                />
              </div>

              <div className="flex items-center justify-end gap-2.5 pt-2">
                <button
                  type="button"
                  onClick={() => setIsApplyModalOpen(false)}
                  className="px-4 py-2.5 rounded-full text-xs font-semibold text-slate-600 hover:bg-slate-100 cursor-pointer"
                >
                  Batal
                </button>
                <button
                  type="submit"
                  disabled={isSubmitting}
                  className="px-6 py-2.5 rounded-full text-xs font-bold text-white bg-[#111827] hover:bg-[#1F2937] transition-all cursor-pointer disabled:opacity-70"
                >
                  {isSubmitting ? 'Mengirim...' : 'Kirim Lamaran'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
