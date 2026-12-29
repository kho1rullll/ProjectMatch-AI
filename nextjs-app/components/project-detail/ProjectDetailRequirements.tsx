import React from 'react';
import { CheckCircle2 } from 'lucide-react';

interface ProjectDetailRequirementsProps {
  description: string;
  skills: string[];
}

export default function ProjectDetailRequirements({
  description,
  skills,
}: ProjectDetailRequirementsProps) {
  return (
    <>
      <div className="space-y-3 border-t border-slate-100 pt-6">
        <h2 className="text-xs font-bold uppercase tracking-wider text-slate-400">
          Deskripsi Pekerjaan &amp; Ruang Lingkup
        </h2>
        <p className="text-xs sm:text-sm text-[#64748B] leading-relaxed">
          {description}
        </p>
      </div>

      <div className="space-y-3 border-t border-slate-100 pt-6">
        <h2 className="text-xs font-bold uppercase tracking-wider text-slate-400">
          Teknologi &amp; Kualifikasi yang Dibutuhkan
        </h2>
        <div className="flex flex-wrap gap-2">
          {skills.map((skill, idx) => (
            <span
              key={idx}
              className="text-xs font-semibold text-slate-700 bg-[#F8FAFC] px-3.5 py-1.5 rounded-full border border-slate-200 inline-flex items-center gap-1.5"
            >
              <CheckCircle2 className="w-3.5 h-3.5 text-[#0B57D0]" />
              {skill}
            </span>
          ))}
        </div>
      </div>
    </>
  );
}
