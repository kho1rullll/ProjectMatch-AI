'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import { Building2, CheckCircle2, Eye, AlertCircle, Sparkles } from 'lucide-react';
import { CreateProjectSchema, CreateProjectInput, AsyncState, ProjectId, toProjectId } from '@/types/project';
import { useCreateProjectMutation } from '@/hooks/useProjects';
import { Button } from '@/components/ui/button';

interface Props {
  onSuccess?: () => void;
}

export default function ProjectFormClient({ onSuccess }: Props) {
  const [formData, setFormData] = useState<CreateProjectInput>({
    title: '',
    company: '',
    category: 'AI & Machine Learning',
    workType: 'Hybrid (Jakarta)',
    duration: '3 Bulan',
    stipend: 'Rp 4.000.000 / bln',
    skillsRequired: 'Python, PyTorch, FastAPI',
    description: '',
    reqAiml: 90,
    reqFrontend: 60,
    reqUiux: 50,
    reqBackend: 85,
    reqArchitecture: 75,
  });

  const [errors, setErrors] = useState<Record<string, string>>({});
  const [submissionState, setSubmissionState] = useState<AsyncState<{ id: ProjectId; title: string }>>({
    status: 'idle',
  });

  const createMutation = useCreateProjectMutation();

  const handleChange = (
    e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement>
  ) => {
    const { name, value } = e.target;
    setFormData((prev) => ({ ...prev, [name]: value }));
    if (errors[name]) {
      setErrors((prev) => {
        const next = { ...prev };
        delete next[name];
        return next;
      });
    }
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setErrors({});

    const result = CreateProjectSchema.safeParse(formData);
    if (!result.success) {
      const fieldErrors: Record<string, string> = {};
      result.error.issues.forEach((issue) => {
        if (issue.path[0]) {
          fieldErrors[issue.path[0].toString()] = issue.message;
        }
      });
      setErrors(fieldErrors);
      return;
    }

    setSubmissionState({ status: 'loading' });

    createMutation.mutate(result.data, {
      onSuccess: (savedProject) => {
        setSubmissionState({
          status: 'success',
          data: {
            id: toProjectId(savedProject.id),
            title: savedProject.title,
          },
        });
        if (onSuccess) onSuccess();
      },
      onError: (err) => {
        setSubmissionState({
          status: 'error',
          errorMessage: err.message || 'Gagal mempublikasikan proyek.',
        });
      },
    });
  };

  const skillsList = (formData.skillsRequired || '')
    .split(',')
    .map((s) => s.trim())
    .filter((s) => s.length > 0);

  const fieldCls =
    'w-full px-4 py-2.5 rounded-2xl bg-[#F8FAFC] border border-slate-200 text-xs text-[#0F172A] focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0] focus:bg-white transition-all';

  return (
    <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
      <div className="lg:col-span-7 bg-white rounded-3xl p-6 sm:p-8 border border-slate-200 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.1)] space-y-6">
        {submissionState.status === 'success' ? (
          <div className="text-center py-12 space-y-4">
            <div className="w-16 h-16 rounded-full bg-emerald-50 text-emerald-600 border border-emerald-200 flex items-center justify-center mx-auto">
              <CheckCircle2 className="w-8 h-8" />
            </div>
            <h2 className="text-xl font-extrabold text-[#0F172A]">Lowongan Berhasil Disimpan</h2>
            <p className="text-xs text-[#64748B] max-w-md mx-auto leading-relaxed">
              Proyek <strong>&quot;{submissionState.data.title}&quot;</strong> (ID:{' '}
              <code className="bg-[#EFF6FF] px-2 py-0.5 rounded font-mono text-[#0B57D0]">
                {submissionState.data.id}
              </code>
              ) telah masuk ke database dan siap untuk pencocokan AI dengan mahasiswa.
            </p>
            <div className="pt-4 flex justify-center gap-3 flex-wrap">
              <Button
                type="button"
                variant="outline"
                size="md"
                onClick={() => {
                  setSubmissionState({ status: 'idle' });
                  setFormData({
                    title: '',
                    company: '',
                    category: 'AI & Machine Learning',
                    workType: 'Hybrid (Jakarta)',
                    duration: '3 Bulan',
                    stipend: 'Rp 4.000.000 / bln',
                    skillsRequired: 'Python, PyTorch, FastAPI',
                    description: '',
                    reqAiml: 90,
                    reqFrontend: 60,
                    reqUiux: 50,
                    reqBackend: 85,
                    reqArchitecture: 75,
                  });
                }}
              >
                Pasang Lowongan Lain
              </Button>
              <Link
                href="/projects"
                className="px-6 py-2.5 rounded-full text-xs font-bold text-white bg-[#111827] hover:bg-[#1F2937] transition-all"
              >
                Lihat di Katalog Proyek
              </Link>
            </div>
          </div>
        ) : (
          <form onSubmit={handleSubmit} className="space-y-5">
            {submissionState.status === 'error' && (
              <div className="p-3.5 bg-rose-50 border border-rose-200 text-rose-700 text-xs rounded-2xl font-semibold flex items-center gap-2">
                <AlertCircle className="w-4 h-4 shrink-0" />
                <span>{submissionState.errorMessage}</span>
              </div>
            )}

            <div className="space-y-1.5">
              <label className="text-xs font-bold text-[#0F172A]">
                Judul Proyek / Posisi Riset <span className="text-rose-500">*</span>
              </label>
              <input
                type="text"
                name="title"
                required
                placeholder="Contoh: Implementasi Transformer untuk Rekam Medis"
                value={formData.title}
                onChange={handleChange}
                className={`${fieldCls} ${errors.title ? 'border-rose-400 bg-rose-50/30' : ''}`}
              />
              {errors.title && <p className="text-[11px] text-rose-600 font-semibold">{errors.title}</p>}
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div className="space-y-1.5">
                <label className="text-xs font-bold text-[#0F172A]">
                  Nama Mitra / Lembaga <span className="text-rose-500">*</span>
                </label>
                <input
                  type="text"
                  name="company"
                  required
                  placeholder="Contoh: PT Riset Digital Nusantara"
                  value={formData.company}
                  onChange={handleChange}
                  className={`${fieldCls} ${errors.company ? 'border-rose-400 bg-rose-50/30' : ''}`}
                />
                {errors.company && <p className="text-[11px] text-rose-600 font-semibold">{errors.company}</p>}
              </div>

              <div className="space-y-1.5">
                <label className="text-xs font-bold text-[#0F172A]">Bidang / Kategori Proyek</label>
                <select name="category" value={formData.category} onChange={handleChange} className={fieldCls}>
                  <option>AI & Machine Learning</option>
                  <option>Frontend & UI/UX</option>
                  <option>Backend & Cloud</option>
                  <option>Fullstack Web</option>
                  <option>Blockchain & Web3</option>
                </select>
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
              <div className="space-y-1.5">
                <label className="text-xs font-bold text-[#0F172A]">Model Kerja</label>
                <input type="text" name="workType" value={formData.workType} onChange={handleChange} className={fieldCls} />
              </div>
              <div className="space-y-1.5">
                <label className="text-xs font-bold text-[#0F172A]">Durasi</label>
                <input type="text" name="duration" value={formData.duration} onChange={handleChange} className={fieldCls} />
              </div>
              <div className="space-y-1.5">
                <label className="text-xs font-bold text-[#0F172A]">Insentif / Stipend</label>
                <input type="text" name="stipend" value={formData.stipend} onChange={handleChange} className={fieldCls} />
              </div>
            </div>

            <div className="space-y-1.5">
              <label className="text-xs font-bold text-[#0F172A]">
                Keahlian &amp; Teknologi Dibutuhkan (Pisahkan dengan koma)
              </label>
              <input
                type="text"
                name="skillsRequired"
                value={formData.skillsRequired}
                onChange={handleChange}
                placeholder="Python, PyTorch, Docker, PostgreSQL"
                className={fieldCls}
              />
              {errors.skillsRequired && <p className="text-[11px] text-rose-600 font-semibold">{errors.skillsRequired}</p>}
            </div>

            <div className="space-y-1.5">
              <label className="text-xs font-bold text-[#0F172A]">
                Deskripsi Lengkap &amp; Target Luaran <span className="text-rose-500">*</span>
              </label>
              <textarea
                name="description"
                rows={4}
                required
                placeholder="Jelaskan tujuan riset, tanggung jawab mahasiswa, dan hasil yang diharapkan..."
                value={formData.description}
                onChange={handleChange}
                className={`${fieldCls} ${errors.description ? 'border-rose-400 bg-rose-50/30' : ''}`}
              />
              {errors.description && <p className="text-[11px] text-rose-600 font-semibold">{errors.description}</p>}
            </div>

            <Button
              type="submit"
              variant="primary"
              size="lg"
              disabled={createMutation.isPending || submissionState.status === 'loading'}
              className="w-full py-3.5 rounded-full"
            >
              {createMutation.isPending || submissionState.status === 'loading' ? (
                <>
                  <span className="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin" />
                  <span>Menyimpan ke Database...</span>
                </>
              ) : (
                'Publikasikan Lowongan Proyek'
              )}
            </Button>
          </form>
        )}
      </div>

      {/* Live Preview */}
      <div className="lg:col-span-5 space-y-4">
        <div className="flex items-center justify-between">
          <h3 className="text-xs font-bold uppercase tracking-wider text-slate-500 inline-flex items-center gap-1.5">
            <Eye className="w-4 h-4 text-[#0B57D0]" />
            <span>Pratinjau Tampilan Mahasiswa</span>
          </h3>
          <span className="text-[10px] font-bold text-[#0B57D0] bg-[#EFF6FF] px-2.5 py-0.5 rounded-full border border-[#BFDBFE]">
            Live Preview
          </span>
        </div>

        <div className="bg-white rounded-3xl p-6 border border-slate-200 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.12)] space-y-4">
          <div className="flex items-center justify-between gap-2">
            <span className="text-[11px] font-bold text-[#0B57D0] bg-[#EFF6FF] px-3 py-1 rounded-full border border-[#BFDBFE]">
              {formData.category}
            </span>
            <span className="bg-emerald-50 text-emerald-700 border border-emerald-200 px-3 py-1 rounded-full text-xs font-extrabold inline-flex items-center gap-1">
              <Sparkles className="w-3.5 h-3.5" />
              92% Match
            </span>
          </div>

          <h4 className="font-extrabold text-base text-[#0F172A] leading-snug">
            {formData.title || 'Judul Proyek Riset Industri'}
          </h4>

          <p className="text-xs font-semibold text-[#64748B] inline-flex items-center gap-1.5">
            <Building2 className="w-3.5 h-3.5 text-[#0B57D0]" />
            <span>{formData.company || 'Nama Perusahaan / Laboratorium'}</span>
          </p>

          <p className="text-xs text-[#64748B] line-clamp-3 leading-relaxed">
            {formData.description ||
              'Deskripsi proyek akan tampil di sini secara langsung saat Anda mengisi formulir.'}
          </p>

          <div className="flex flex-wrap gap-1.5 pt-2">
            {skillsList.length > 0 ? (
              skillsList.map((skill, idx) => (
                <span
                  key={idx}
                  className="text-[11px] font-semibold text-slate-700 bg-[#F8FAFC] border border-slate-200 px-2.5 py-1 rounded-full inline-flex items-center gap-1"
                >
                  <CheckCircle2 className="w-3 h-3 text-[#0B57D0]" />
                  {skill}
                </span>
              ))
            ) : (
              <span className="text-[11px] text-slate-400">Belum ada keahlian yang ditambahkan</span>
            )}
          </div>

          <div className="pt-4 border-t border-slate-100 flex items-center justify-between text-xs">
            <div>
              <span className="text-[10px] text-slate-400 block font-bold uppercase tracking-wider">Insentif</span>
              <span className="font-extrabold text-[#0F172A]">{formData.stipend}</span>
            </div>
            <span className="text-[11px] text-[#64748B] font-medium">
              {formData.workType} • {formData.duration}
            </span>
          </div>
        </div>
      </div>
    </div>
  );
}
