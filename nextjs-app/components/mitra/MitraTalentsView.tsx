'use client';

import React, { useState } from 'react';
import type { Student } from '@/services/adminApi';
import { Target, Search, CheckCircle2, Send } from 'lucide-react';

interface MitraTalentsViewProps {
  students: Student[];
  onScoutStudent?: (studentName: string) => void;
}

export default function MitraTalentsView({
  students,
  onScoutStudent,
}: MitraTalentsViewProps) {
  const [searchQuery, setSearchQuery] = useState('');

  const filteredStudents = students.filter((stud) => {
    return (
      stud.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      (stud.nim && stud.nim.toLowerCase().includes(searchQuery.toLowerCase())) ||
      (stud.university && stud.university.toLowerCase().includes(searchQuery.toLowerCase()))
    );
  });

  return (
    <div className="space-y-6">
      <div className="bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.1)] space-y-4">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div>
            <h2 className="text-base sm:text-lg font-extrabold text-[#0F172A] flex items-center gap-2">
              <Target className="w-5 h-5 text-[#0B57D0]" />
              <span>Eksplorasi Talent Pool Mahasiswa</span>
            </h2>
            <p className="text-xs text-[#64748B] mt-0.5">
              Tinjau talenta mahasiswa kampus terverifikasi dan tawarkan proyek secara langsung.
            </p>
          </div>

          <span className="text-xs font-bold px-3.5 py-1.5 rounded-full bg-[#EFF6FF] text-[#0B57D0] border border-[#BFDBFE]">
            Total Talenta: <strong>{students.length} Mahasiswa</strong>
          </span>
        </div>

        <div className="relative max-w-md pt-2 border-t border-slate-100">
          <Search className="w-4 h-4 absolute left-4 top-1/2 -translate-y-1/2 mt-1 text-[#0B57D0]" />
          <input
            type="text"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Cari talenta berdasarkan nama, NIM, atau program studi..."
            className="w-full pl-11 pr-4 py-2.5 bg-[#F8FAFC] border border-slate-200 rounded-full text-xs text-[#0F172A] placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0] transition-all"
          />
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {filteredStudents.length === 0 ? (
          <div className="col-span-full bg-white rounded-3xl p-12 text-center border border-slate-200 space-y-2">
            <Search className="w-9 h-9 text-slate-300 mx-auto" />
            <p className="font-extrabold text-[#0F172A] text-sm">Talenta Tidak Ditemukan</p>
            <p className="text-xs text-slate-500">Coba gunakan kata kunci pencarian yang berbeda.</p>
          </div>
        ) : (
          filteredStudents.map((stud) => (
            <div
              key={stud.id}
              className="bg-white rounded-3xl p-6 border border-slate-200 shadow-[0_10px_28px_-14px_rgba(11,87,208,0.1)] hover:shadow-[0_18px_36px_-12px_rgba(11,87,208,0.16)] hover:border-[#93C5FD] hover:-translate-y-1 transition-all flex flex-col justify-between space-y-4 group"
            >
              <div className="space-y-3">
                <div className="flex items-start justify-between gap-3">
                  <div className="flex items-center gap-3">
                    <div className="w-11 h-11 rounded-full bg-[#0B57D0] text-white font-extrabold text-xs flex items-center justify-center shrink-0">
                      {stud.name.split(' ').map((n) => n[0]).join('').slice(0, 2).toUpperCase()}
                    </div>
                    <div>
                      <h3 className="font-extrabold text-[#0F172A] text-sm group-hover:text-[#0B57D0] transition-colors">
                        {stud.name}
                      </h3>
                      <p className="text-[11px] text-[#0B57D0] font-mono font-bold">
                        {stud.nim || 'NIM: V3925028'}
                      </p>
                    </div>
                  </div>

                  <span className="text-[10px] font-bold text-emerald-700 bg-emerald-50 px-2.5 py-1 rounded-full border border-emerald-200 shrink-0 inline-flex items-center gap-1">
                    <CheckCircle2 className="w-3 h-3" /> Valid
                  </span>
                </div>

                <div className="p-3.5 bg-[#F8FAFC] rounded-2xl text-[11px] text-slate-600 space-y-1.5 border border-slate-100">
                  <div className="flex justify-between gap-2">
                    <span className="text-slate-400">Prodi:</span>
                    <span className="font-semibold text-[#0F172A] truncate max-w-[170px] text-right">
                      {stud.university || 'D3 Teknik Informatika, UNS'}
                    </span>
                  </div>
                  <div className="flex justify-between gap-2">
                    <span className="text-slate-400">IPK &amp; Semester:</span>
                    <strong className="text-[#0F172A]">
                      IPK {stud.gpa || '3.88'} • {stud.semester || 'Semester 6'}
                    </strong>
                  </div>
                </div>

                <div className="flex flex-wrap gap-1.5 text-[10px] font-bold">
                  <span className="bg-[#EFF6FF] text-[#0B57D0] px-2.5 py-0.5 rounded-full border border-[#BFDBFE]">
                    AI/ML 92%
                  </span>
                  <span className="bg-sky-50 text-[#0284C7] px-2.5 py-0.5 rounded-full border border-sky-200">
                    Backend 90%
                  </span>
                  <span className="bg-orange-50 text-[#F97316] px-2.5 py-0.5 rounded-full border border-orange-200">
                    Frontend 85%
                  </span>
                </div>
              </div>

              <button
                type="button"
                onClick={() => onScoutStudent?.(stud.name)}
                className="w-full py-2.5 rounded-full bg-[#111827] hover:bg-[#1F2937] text-white font-bold text-xs transition-all cursor-pointer flex items-center justify-center gap-1.5"
              >
                <Send className="w-3.5 h-3.5" />
                <span>Tawarkan Proyek</span>
              </button>
            </div>
          ))
        )}
      </div>
    </div>
  );
}
