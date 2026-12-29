'use client';

import React, { useState } from 'react';
import type { ProjectItem } from '@/lib/data';
import {
  Briefcase,
  Plus,
  Search,
  MapPin,
  Clock,
  Wallet,
  Users,
  Trash2,
  FolderOpen,
} from 'lucide-react';

interface MitraProjectsViewProps {
  projects: ProjectItem[];
  onAddNewProject: () => void;
  onDeleteProject: (projectId: string) => void;
  onViewApplicants: (projectTitle: string) => void;
}

export default function MitraProjectsView({
  projects,
  onAddNewProject,
  onDeleteProject,
  onViewApplicants,
}: MitraProjectsViewProps) {
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('ALL');

  const categories = ['ALL', 'AI & Machine Learning', 'Frontend & UI/UX', 'Backend & Cloud', 'Blockchain & Web3'];

  const filteredProjects = projects.filter((p) => {
    const matchesSearch =
      p.title.toLowerCase().includes(searchQuery.toLowerCase()) ||
      p.company.toLowerCase().includes(searchQuery.toLowerCase()) ||
      p.description.toLowerCase().includes(searchQuery.toLowerCase());

    const matchesCategory =
      selectedCategory === 'ALL' || p.category.toLowerCase().includes(selectedCategory.toLowerCase());

    return matchesSearch && matchesCategory;
  });

  return (
    <div className="space-y-6">
      <div className="bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.1)] space-y-4">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div>
            <h2 className="text-base sm:text-lg font-extrabold text-[#0F172A] flex items-center gap-2">
              <Briefcase className="w-5 h-5 text-[#0B57D0]" />
              <span>Lowongan Proyek Saya</span>
            </h2>
            <p className="text-xs text-[#64748B] mt-0.5">
              Daftar lowongan magang &amp; proyek riset yang dipublikasikan oleh instansi Anda.
            </p>
          </div>

          <button
            type="button"
            onClick={onAddNewProject}
            className="px-5 py-2.5 rounded-full bg-[#111827] hover:bg-[#1F2937] text-white text-xs font-bold transition-all flex items-center gap-2 cursor-pointer shrink-0"
          >
            <Plus className="w-4 h-4" />
            <span>Pasang Lowongan Baru</span>
          </button>
        </div>

        <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-3 pt-3 border-t border-slate-100">
          <div className="relative flex-1 max-w-md">
            <Search className="w-4 h-4 absolute left-4 top-1/2 -translate-y-1/2 text-[#0B57D0]" />
            <input
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Cari lowongan proyek atau teknologi..."
              className="w-full pl-11 pr-4 py-2.5 bg-[#F8FAFC] border border-slate-200 rounded-full text-xs text-[#0F172A] placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0] transition-all"
            />
          </div>

          <div className="flex items-center gap-2 overflow-x-auto pb-1 sm:pb-0 text-xs font-semibold no-scrollbar">
            {categories.map((cat) => (
              <button
                key={cat}
                type="button"
                onClick={() => setSelectedCategory(cat)}
                className={`px-4 py-2 rounded-full transition-all cursor-pointer whitespace-nowrap ${
                  selectedCategory === cat
                    ? 'bg-[#0B57D0] text-white font-bold shadow-xs'
                    : 'bg-[#F8FAFC] text-slate-600 border border-slate-200 hover:border-[#93C5FD] hover:text-[#0B57D0]'
                }`}
              >
                {cat === 'ALL' ? 'Semua Kategori' : cat}
              </button>
            ))}
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        {filteredProjects.length === 0 ? (
          <div className="md:col-span-2 bg-white rounded-3xl p-12 text-center border border-slate-200 space-y-2">
            <FolderOpen className="w-10 h-10 text-slate-300 mx-auto" />
            <p className="font-extrabold text-[#0F172A] text-sm">Tidak Ada Lowongan Ditemukan</p>
            <p className="text-xs text-slate-500">Coba ubah kata kunci pencarian atau tambah lowongan baru.</p>
          </div>
        ) : (
          filteredProjects.map((proj) => (
            <div
              key={proj.id}
              className="bg-white rounded-3xl p-6 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] hover:shadow-[0_18px_36px_-12px_rgba(11,87,208,0.16)] hover:border-[#93C5FD] hover:-translate-y-1 transition-all flex flex-col justify-between space-y-4 group"
            >
              <div className="space-y-3">
                <div className="flex items-start justify-between gap-2">
                  <div className="space-y-1.5">
                    <span className="inline-block text-[10px] font-bold uppercase tracking-wider text-[#0B57D0] bg-[#EFF6FF] px-3 py-1 rounded-full border border-[#BFDBFE]">
                      {proj.category}
                    </span>
                    <h3 className="text-base font-extrabold text-[#0F172A] group-hover:text-[#0B57D0] transition-colors">
                      {proj.title}
                    </h3>
                  </div>
                  <span className="text-[10px] font-bold text-emerald-700 bg-emerald-50 px-3 py-1 rounded-full border border-emerald-200 shrink-0">
                    Aktif
                  </span>
                </div>

                <p className="text-xs text-[#64748B] line-clamp-2 leading-relaxed">{proj.description}</p>

                <div className="flex flex-wrap gap-2 text-[11px] text-slate-600">
                  <span className="bg-[#F8FAFC] border border-slate-200 px-3 py-1 rounded-full font-medium inline-flex items-center gap-1">
                    <MapPin className="w-3 h-3 text-slate-400" /> {proj.workType || 'Hybrid'}
                  </span>
                  <span className="bg-[#F8FAFC] border border-slate-200 px-3 py-1 rounded-full font-medium inline-flex items-center gap-1">
                    <Clock className="w-3 h-3 text-slate-400" /> {proj.duration || '3 Bulan'}
                  </span>
                  <span className="bg-[#111827] text-white px-3 py-1 rounded-full font-bold inline-flex items-center gap-1">
                    <Wallet className="w-3 h-3" /> {proj.stipend || 'Rp 4.000.000 / bln'}
                  </span>
                </div>

                {proj.skillsRequired && proj.skillsRequired.length > 0 && (
                  <div className="flex flex-wrap gap-1.5 pt-1">
                    {proj.skillsRequired.map((skill) => (
                      <span
                        key={skill}
                        className="text-[10px] font-bold bg-[#F8FAFC] text-slate-600 px-2.5 py-0.5 rounded-full border border-slate-200"
                      >
                        {skill}
                      </span>
                    ))}
                  </div>
                )}
              </div>

              <div className="pt-4 flex items-center gap-2 border-t border-slate-100">
                <button
                  type="button"
                  onClick={() => onViewApplicants(proj.title)}
                  className="flex-1 py-2.5 px-4 rounded-full bg-[#EFF6FF] hover:bg-[#0B57D0] text-[#0B57D0] hover:text-white font-bold text-xs transition-colors cursor-pointer flex items-center justify-center gap-1.5"
                >
                  <Users className="w-3.5 h-3.5" />
                  <span>Tinjau Pelamar</span>
                </button>
                <button
                  type="button"
                  onClick={() => onDeleteProject(proj.id)}
                  className="py-2.5 px-4 rounded-full bg-[#F8FAFC] hover:bg-rose-50 text-slate-500 hover:text-rose-600 font-bold text-xs transition-colors cursor-pointer border border-slate-200 hover:border-rose-200 inline-flex items-center gap-1"
                  title="Hapus Lowongan"
                >
                  <Trash2 className="w-3.5 h-3.5" />
                  <span>Hapus</span>
                </button>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
}
