'use client';

import React from 'react';
import Link from 'next/link';
import { Building2, CheckCircle2, Sparkles } from 'lucide-react';
import { ProjectItem } from '@/lib/data';
import { Card } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';

interface MatchProjectCardProps {
  project: ProjectItem;
  onSelect?: (project: ProjectItem) => void;
}

export default function MatchProjectCard({ project, onSelect }: MatchProjectCardProps) {
  const isHighMatch = project.matchScore >= 85;

  return (
    <Card
      variant="interactive"
      padding="none"
      className="bg-white rounded-3xl p-6 flex flex-col justify-between border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] hover:shadow-[0_18px_36px_-12px_rgba(11,87,208,0.18)] hover:border-[#93C5FD] hover:-translate-y-1 transition-all duration-300 relative group"
    >
      <div>
        <div className="flex items-center justify-between gap-2 mb-3.5">
          <Badge variant="default" size="sm" className="bg-[#F8FAFC] text-slate-700 border-slate-200 font-bold rounded-full">
            {project.category}
          </Badge>
          <Badge
            variant={isHighMatch ? 'verified' : 'medium'}
            size="sm"
            className="flex items-center gap-1 font-extrabold px-3 py-1 rounded-full"
          >
            <Sparkles className="w-3 h-3" />
            <span>{project.matchScore}% Cocok</span>
          </Badge>
        </div>

        <h3 className="font-extrabold text-base text-[#0F172A] line-clamp-2 leading-snug group-hover:text-[#0B57D0] transition-colors">
          {project.title}
        </h3>
        <p className="text-xs font-semibold text-[#64748B] mt-2 flex items-center gap-1.5 flex-wrap">
          <Building2 className="w-3.5 h-3.5 text-[#0B57D0] shrink-0" />
          <span>{project.company}</span>
          {project.verified && (
            <span className="inline-flex items-center gap-0.5 text-[#0B57D0] text-[10px] bg-[#EFF6FF] px-2 py-0.5 rounded-full font-bold border border-[#BFDBFE]">
              <CheckCircle2 className="w-3 h-3" />
              Terverifikasi
            </span>
          )}
        </p>

        <p className="text-xs text-[#64748B] mt-3 line-clamp-3 leading-relaxed">
          {project.description}
        </p>

        <div className="flex flex-wrap gap-1.5 mt-4">
          {project.skillsRequired.slice(0, 4).map((skill, idx) => (
            <span
              key={idx}
              className="text-[11px] font-semibold text-slate-700 bg-[#F8FAFC] border border-slate-200 px-2.5 py-1 rounded-full inline-flex items-center gap-1"
            >
              <CheckCircle2 className="w-3 h-3 text-[#0B57D0]" />
              {skill}
            </span>
          ))}
          {project.skillsRequired.length > 4 && (
            <span className="text-[11px] font-bold text-[#0B57D0] bg-[#EFF6FF] px-2.5 py-1 rounded-full">
              +{project.skillsRequired.length - 4}
            </span>
          )}
        </div>
      </div>

      <div className="mt-6 pt-4 border-t border-slate-100 flex items-center justify-between text-xs gap-2">
        <div>
          <span className="text-[10px] text-slate-400 uppercase tracking-wider block font-bold">Insentif / Bulan</span>
          <span className="font-extrabold text-[#0F172A]">{project.stipend}</span>
        </div>

        <div className="flex items-center gap-2">
          {onSelect ? (
            <Button
              type="button"
              variant="primary"
              size="sm"
              onClick={() => onSelect(project)}
              className="rounded-full"
            >
              Lihat Detail
            </Button>
          ) : (
            <Link
              href={`/projects/${project.id}`}
              className="px-4 py-2 rounded-full text-xs font-bold text-white bg-[#111827] hover:bg-[#1F2937] transition-all"
            >
              Lihat Detail
            </Link>
          )}
        </div>
      </div>
    </Card>
  );
}
