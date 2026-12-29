import React from 'react';
import { Building2, MapPin, Clock, Wallet, Sparkles } from 'lucide-react';

interface ProjectDetailHeaderProps {
  category: string;
  matchScore: number;
  title: string;
  company: string;
  workType: string;
  duration: string;
  stipend: string;
}

export default function ProjectDetailHeader({
  category,
  matchScore,
  title,
  company,
  workType,
  duration,
  stipend,
}: ProjectDetailHeaderProps) {
  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <span className="text-xs font-bold text-[#0B57D0] bg-[#EFF6FF] px-3.5 py-1.5 rounded-full border border-[#BFDBFE]">
          {category}
        </span>
        <div className="px-4 py-1.5 rounded-full text-xs font-extrabold bg-emerald-50 text-emerald-700 border border-emerald-200 inline-flex items-center gap-1.5">
          <Sparkles className="w-3.5 h-3.5" />
          <span>{matchScore}% Semantic Match</span>
        </div>
      </div>

      <h1 className="text-2xl sm:text-3xl font-extrabold text-[#0F172A] font-display tracking-tight">
        {title}
      </h1>

      <div className="flex flex-wrap items-center gap-4 text-xs text-[#64748B] font-semibold pt-1">
        <span className="inline-flex items-center gap-1.5 text-[#0F172A]">
          <Building2 className="w-4 h-4 text-[#0B57D0]" />
          {company}
        </span>
        <span className="inline-flex items-center gap-1.5">
          <MapPin className="w-4 h-4 text-slate-400" />
          {workType}
        </span>
        <span className="inline-flex items-center gap-1.5">
          <Clock className="w-4 h-4 text-slate-400" />
          Durasi: {duration}
        </span>
        <span className="inline-flex items-center gap-1.5 font-extrabold text-[#0B57D0]">
          <Wallet className="w-4 h-4" />
          {stipend}
        </span>
      </div>
    </div>
  );
}
