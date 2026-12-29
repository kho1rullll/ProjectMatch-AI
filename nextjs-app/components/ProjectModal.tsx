'use client';

import React, { useState, useEffect } from 'react';
import {
  Building2,
  MapPin,
  Clock,
  Wallet,
  CheckCircle2,
  Sparkles,
  X,
  BarChart3,
} from 'lucide-react';
import { ProjectItem } from '@/lib/data';

interface ProjectModalProps {
  project: ProjectItem | null;
  onClose: () => void;
}

export default function ProjectModal({ project, onClose }: ProjectModalProps) {
  const [applied, setApplied] = useState(false);

  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        onClose();
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [onClose]);

  if (!project) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-slate-950/50 backdrop-blur-md">
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="modal-project-title"
        className="bg-white/95 backdrop-blur-xl rounded-[2rem] max-w-2xl w-full max-h-[90vh] overflow-y-auto p-6 sm:p-8 shadow-[0_24px_64px_rgba(11,87,208,0.2)] border border-white/90 ring-1 ring-slate-200/80 space-y-6 relative"
      >
        <button
          type="button"
          onClick={onClose}
          className="absolute top-5 right-5 p-2 rounded-full text-slate-400 hover:text-slate-900 hover:bg-slate-100 transition-colors cursor-pointer"
          aria-label="Tutup modal"
        >
          <X className="w-5 h-5" />
        </button>

        {/* Header */}
        <div className="space-y-3 pr-8">
          <div className="flex flex-wrap items-center gap-2">
            <span className="text-xs font-bold text-[#0B57D0] bg-[#EFF6FF] px-3 py-1 rounded-full border border-[#BFDBFE]">
              {project.category}
            </span>
            <span className="text-xs font-extrabold text-emerald-700 bg-emerald-50 px-3 py-1 rounded-full border border-emerald-200 inline-flex items-center gap-1">
              <Sparkles className="w-3.5 h-3.5" />
              {project.matchScore}% Relevansi AI
            </span>
          </div>

          <h2 id="modal-project-title" className="text-xl sm:text-2xl font-extrabold text-[#0F172A] font-display tracking-tight">
            {project.title}
          </h2>

          <div className="flex flex-wrap items-center gap-4 text-xs text-[#64748B] font-semibold">
            <span className="inline-flex items-center gap-1.5 text-[#0F172A]">
              <Building2 className="w-3.5 h-3.5 text-[#0B57D0]" />
              {project.company}
            </span>
            <span className="inline-flex items-center gap-1">
              <MapPin className="w-3.5 h-3.5 text-slate-400" />
              {project.workType}
            </span>
            <span className="inline-flex items-center gap-1">
              <Clock className="w-3.5 h-3.5 text-slate-400" />
              {project.duration}
            </span>
            <span className="inline-flex items-center gap-1 font-extrabold text-[#0B57D0]">
              <Wallet className="w-3.5 h-3.5" />
              {project.stipend}
            </span>
          </div>
        </div>

        {/* Description */}
        <div className="space-y-2 border-t border-slate-100 pt-4">
          <h3 className="text-xs font-bold uppercase tracking-wider text-slate-400">
            Deskripsi Proyek &amp; Tanggung Jawab
          </h3>
          <p className="text-xs sm:text-sm text-[#64748B] leading-relaxed">
            {project.description}
          </p>
        </div>

        {/* Skills */}
        <div className="space-y-2 border-t border-slate-100 pt-4">
          <h3 className="text-xs font-bold uppercase tracking-wider text-slate-400">
            Kebutuhan Skill &amp; Teknologi
          </h3>
          <div className="flex flex-wrap gap-2">
            {project.skillsRequired.map((skill, idx) => (
              <span
                key={idx}
                className="text-xs font-semibold text-slate-700 bg-[#F8FAFC] px-3 py-1.5 rounded-full border border-slate-200 inline-flex items-center gap-1.5"
              >
                <CheckCircle2 className="w-3.5 h-3.5 text-[#0B57D0]" />
                {skill}
              </span>
            ))}
          </div>
        </div>

        {/* AI Breakdown */}
        <div className="space-y-3 bg-[#F4F7FC] p-5 rounded-2xl border border-slate-200/80">
          <h3 className="text-xs font-extrabold text-[#0F172A] flex items-center gap-2">
            <BarChart3 className="w-4 h-4 text-[#0B57D0]" />
            <span>Analisis Kecocokan AI per Dimensi</span>
          </h3>
          <div className="space-y-3 text-xs">
            <div>
              <div className="flex justify-between text-slate-600 mb-1.5 font-semibold">
                <span>Kesesuaian AI / Machine Learning</span>
                <span className="font-extrabold text-[#0B57D0]">{project.requirementsBreakdown.aiml}%</span>
              </div>
              <div className="w-full h-2 bg-white rounded-full overflow-hidden">
                <div className="h-full bg-[#0B57D0] rounded-full" style={{ width: `${project.requirementsBreakdown.aiml}%` }} />
              </div>
            </div>
            <div>
              <div className="flex justify-between text-slate-600 mb-1.5 font-semibold">
                <span>Kesesuaian Backend &amp; Cloud</span>
                <span className="font-extrabold text-[#0284C7]">{project.requirementsBreakdown.backend}%</span>
              </div>
              <div className="w-full h-2 bg-white rounded-full overflow-hidden">
                <div className="h-full bg-[#38BDF8] rounded-full" style={{ width: `${project.requirementsBreakdown.backend}%` }} />
              </div>
            </div>
          </div>
        </div>

        {/* Actions */}
        <div className="flex items-center justify-end gap-3 pt-4 border-t border-slate-100">
          <button
            type="button"
            onClick={onClose}
            className="px-5 py-2.5 rounded-full text-xs font-bold text-slate-600 hover:bg-slate-100 transition-colors cursor-pointer"
          >
            Tutup
          </button>
          <button
            type="button"
            onClick={() => setApplied(true)}
            disabled={applied}
            className={`px-6 py-2.5 rounded-full text-xs font-bold text-white transition-all shadow-sm cursor-pointer ${
              applied ? 'bg-emerald-600' : 'bg-[#111827] hover:bg-[#1F2937]'
            }`}
          >
            {applied ? 'Lamaran Terkirim' : 'Kirim Portofolio'}
          </button>
        </div>
      </div>
    </div>
  );
}
