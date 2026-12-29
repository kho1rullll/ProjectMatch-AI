'use client';

import React, { useState } from 'react';
import {
  Radar,
  RadarChart,
  PolarGrid,
  PolarAngleAxis,
  PolarRadiusAxis,
  ResponsiveContainer,
  Tooltip,
  Legend,
} from 'recharts';
import { SkillRadarScore } from '@/types/matching';

interface CompetencyRadarChartProps {
  studentData?: Record<string, number>;
  comparisonData?: Record<string, number>;
  comparisonTitle?: string;
  scoreBreakdown?: SkillRadarScore[];
}

export default function CompetencyRadarChart({
  studentData,
  comparisonData,
  comparisonTitle = 'Kualifikasi Lowongan',
}: CompetencyRadarChartProps) {
  const [showOverlay, setShowOverlay] = useState(Boolean(comparisonData));
  const [selectedSkill, setSelectedSkill] = useState<string | null>(null);

  const defaultStudent = {
    'AI & Machine Learning': 88,
    'Frontend Engineering': 86,
    'Backend Services': 92,
    'Database & Cloud': 87,
    'Software Architecture': 85,
  };

  const defaultComparison = {
    'AI & Machine Learning': 80,
    'Frontend Engineering': 85,
    'Backend Services': 90,
    'Database & Cloud': 75,
    'Software Architecture': 80,
  };

  const sMap = (studentData || defaultStudent || {}) as Record<string, any>;
  const tMap = (comparisonData || defaultComparison || {}) as Record<string, any>;

  const chartData = [
    {
      subject: 'AI & ML',
      fullName: 'AI & Machine Learning',
      student: sMap['AI & Machine Learning'] || sMap['AI_ML'] || 85,
      required: tMap['AI & Machine Learning'] || tMap['AI_ML'] || 80,
      description: 'Penguasaan NLP, HuggingFace Transformers, dan integrasi inferensi LLM.',
    },
    {
      subject: 'Frontend',
      fullName: 'Frontend Engineering',
      student: sMap['Frontend Engineering'] || sMap['Frontend'] || 86,
      required: tMap['Frontend Engineering'] || tMap['Frontend'] || 85,
      description: 'Pengembangan web responsif dengan Next.js App Router, TypeScript, dan visualisasi data.',
    },
    {
      subject: 'Backend',
      fullName: 'Backend Services',
      student: sMap['Backend Services'] || sMap['Backend'] || 92,
      required: tMap['Backend Services'] || tMap['Backend'] || 90,
      description: 'Pembuatan REST API FastAPI berkinerja tinggi, RBAC, JWT, dan WebSocket real-time.',
    },
    {
      subject: 'Database',
      fullName: 'Database & Cloud',
      student: sMap['Database & Cloud'] || sMap['Database_Cloud'] || 87,
      required: tMap['Database & Cloud'] || tMap['Database_Cloud'] || 75,
      description: 'Manajemen basis data PostgreSQL, indeks vektor HNSW pgvector, dan optimasi query.',
    },
    {
      subject: 'Architecture',
      fullName: 'Software Architecture',
      student: sMap['Software Architecture'] || sMap['Software_Architecture'] || 85,
      required: tMap['Software Architecture'] || tMap['Software_Architecture'] || 80,
      description: 'Desain Three-Tier modular, decoupling asinkronus, dan pola arsitektur bersih.',
    },
  ];

  const avgStudent = Math.round(
    chartData.reduce((acc, curr) => acc + curr.student, 0) / chartData.length
  );

  return (
    <div className="bg-white rounded-3xl p-6 sm:p-8 border border-slate-200 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.1)] relative overflow-hidden">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-4 border-b border-slate-100 mb-6">
        <div>
          <div className="flex items-center gap-2">
            <span className="w-2.5 h-2.5 rounded-full bg-[#0B57D0]" />
            <h3 className="text-base sm:text-lg font-extrabold text-[#0F172A] tracking-tight">
              Radar Kompetensi GitHub 5-Dimensi
            </h3>
          </div>
          <p className="text-xs text-[#64748B] mt-0.5">
            Visualisasi interaktif hasil sintesis repositori GitHub dibandingkan kebutuhan lowongan
          </p>
        </div>

        <button
          type="button"
          onClick={() => setShowOverlay(!showOverlay)}
          className={`px-4 py-2 rounded-full text-xs font-bold transition-all cursor-pointer ${
            showOverlay
              ? 'bg-[#0B57D0] text-white shadow-xs'
              : 'bg-[#F8FAFC] text-slate-700 border border-slate-200 hover:border-[#0B57D0]/40 hover:text-[#0B57D0]'
          }`}
        >
          {showOverlay ? `Overlay ${comparisonTitle} Aktif` : `+ Bandingkan ${comparisonTitle}`}
        </button>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-center">
        {/* Recharts Radar Chart — Royal Blue & Warm Orange/Sky Palette */}
        <div className="lg:col-span-7 h-[320px] w-full flex items-center justify-center">
          <ResponsiveContainer width="100%" height="100%">
            <RadarChart cx="50%" cy="50%" outerRadius="80%" data={chartData}>
              <PolarGrid stroke="#CBD5E1" strokeDasharray="3 3" />
              <PolarAngleAxis
                dataKey="subject"
                tick={{ fill: '#334155', fontSize: 12, fontWeight: 700 }}
              />
              <PolarRadiusAxis angle={30} domain={[0, 100]} stroke="#CBD5E1" />

              <Radar
                name="Portofolio Mahasiswa"
                dataKey="student"
                stroke="#0B57D0"
                fill="#38BDF8"
                fillOpacity={0.35}
                strokeWidth={2.5}
              />

              {showOverlay && (
                <Radar
                  name={comparisonTitle}
                  dataKey="required"
                  stroke="#FB923C"
                  fill="#FB923C"
                  fillOpacity={0.2}
                  strokeWidth={2.2}
                  strokeDasharray="4 4"
                />
              )}

              <Tooltip
                content={({ active, payload }) => {
                  if (active && payload && payload.length && payload[0]?.payload) {
                    const data = payload[0].payload as (typeof chartData)[0];
                    return (
                      <div className="bg-[#111827] text-white p-3.5 rounded-2xl shadow-xl text-xs space-y-1.5 z-50 border border-white/10">
                        <p className="font-bold text-sky-300">{data.fullName}</p>
                        <p>
                          Keahlian Mahasiswa: <span className="font-bold text-white">{data.student}%</span>
                        </p>
                        {showOverlay && (
                          <p>
                            Kualifikasi Target: <span className="font-bold text-orange-300">{data.required}%</span>
                          </p>
                        )}
                        <p className="text-[11px] text-slate-300 pt-1.5 border-t border-white/10">
                          {data.description}
                        </p>
                      </div>
                    );
                  }
                  return null;
                }}
              />
              <Legend wrapperStyle={{ fontSize: 12, paddingTop: 10 }} />
            </RadarChart>
          </ResponsiveContainer>
        </div>

        {/* Drill-Down Skill Categories */}
        <div className="lg:col-span-5 space-y-3 bg-[#F4F7FC] p-5 sm:p-6 rounded-3xl border border-slate-200/80">
          <div className="flex items-center justify-between pb-2.5 border-b border-slate-200">
            <h4 className="text-xs font-extrabold uppercase tracking-wider text-slate-700">
              Rincian Kategori Skill
            </h4>
            <span className="text-xs font-extrabold px-3 py-1 rounded-full bg-[#EFF6FF] text-[#0B57D0] border border-[#BFDBFE]">
              Rata-rata: {avgStudent}%
            </span>
          </div>

          <div className="space-y-2.5">
            {chartData.map((item) => {
              const isSelected = selectedSkill === item.subject;
              return (
                <div
                  key={item.subject}
                  onClick={() => setSelectedSkill(isSelected ? null : item.subject)}
                  className={`p-3 rounded-2xl transition-all cursor-pointer border text-xs ${
                    isSelected
                      ? 'bg-[#EFF6FF] border-[#93C5FD] shadow-2xs'
                      : 'bg-white border-slate-200/80 hover:border-[#93C5FD]'
                  }`}
                >
                  <div className="flex items-center justify-between font-bold">
                    <span className="text-[#0F172A]">{item.fullName}</span>
                    <div className="flex items-center gap-2">
                      <span className="text-[#0B57D0] font-extrabold">{item.student}%</span>
                      {showOverlay && (
                        <span className="text-[#F97316] font-mono text-[11px]">
                          Target: {item.required}%
                        </span>
                      )}
                    </div>
                  </div>

                  {isSelected && (
                    <div className="mt-2.5 pt-2.5 border-t border-[#BFDBFE]/60 text-[11px] text-slate-600">
                      <p className="leading-relaxed">{item.description}</p>
                      <p className="mt-1.5 font-mono text-[10px] text-[#0B57D0] font-semibold">
                        {item.student >= item.required
                          ? 'Memenuhi atau melampaui kualifikasi target.'
                          : `Perlu peningkatan sekitar +${item.required - item.student}% untuk kecocokan optimal.`}
                      </p>
                    </div>
                  )}
                </div>
              );
            })}
          </div>

          <p className="text-[10px] text-slate-500 text-center pt-1 font-medium">
            Klik salah satu kategori di atas untuk melihat rincian kecocokan.
          </p>
        </div>
      </div>
    </div>
  );
}
