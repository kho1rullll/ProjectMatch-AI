import React from 'react';
import { BarChart3 } from 'lucide-react';
import type { RequirementsBreakdown } from '@/lib/data';

interface ProjectAiBreakdownProps {
  breakdown: RequirementsBreakdown;
}

export default function ProjectAiBreakdown({ breakdown }: ProjectAiBreakdownProps) {
  return (
    <div className="space-y-4 bg-[#F4F7FC] p-5 sm:p-6 rounded-3xl border border-slate-200/80">
      <h3 className="text-xs font-extrabold text-[#0F172A] flex items-center gap-2">
        <BarChart3 className="w-4 h-4 text-[#0B57D0]" />
        <span>Analisis Kualifikasi Berdasarkan Vektor Portofoliomu</span>
      </h3>
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 text-xs">
        <div>
          <div className="flex justify-between text-slate-600 mb-1.5 font-semibold">
            <span>AI / Machine Learning</span>
            <span className="font-extrabold text-[#0B57D0]">{breakdown.aiml}%</span>
          </div>
          <div className="w-full h-2 bg-white rounded-full overflow-hidden">
            <div className="h-full bg-[#0B57D0] rounded-full" style={{ width: `${breakdown.aiml}%` }} />
          </div>
        </div>

        <div>
          <div className="flex justify-between text-slate-600 mb-1.5 font-semibold">
            <span>Backend &amp; Arsitektur</span>
            <span className="font-extrabold text-[#0284C7]">{breakdown.backend}%</span>
          </div>
          <div className="w-full h-2 bg-white rounded-full overflow-hidden">
            <div className="h-full bg-[#38BDF8] rounded-full" style={{ width: `${breakdown.backend}%` }} />
          </div>
        </div>
      </div>
    </div>
  );
}
