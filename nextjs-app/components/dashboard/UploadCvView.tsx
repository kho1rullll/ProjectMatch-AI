'use client';

import React, { useState } from 'react';
import { FileText, CheckCircle2, Lightbulb, RefreshCw } from 'lucide-react';
import { Github } from '@/components/icons/GithubIcon';

export default function UploadCvView() {
  const [dragActive, setDragActive] = useState(false);
  const [file, setFile] = useState<File | null>(null);
  const [githubUrl, setGithubUrl] = useState('https://github.com/radensatria');
  const [isUploading, setIsUploading] = useState(false);
  const [uploadProgress, setUploadProgress] = useState(0);
  const [uploadSuccess, setUploadSuccess] = useState(false);

  const skills = [
    'Python & PyTorch',
    'FastAPI & Docker',
    'Next.js & React',
    'TypeScript & TailwindCSS',
    'PostgreSQL & Vector DB',
    'Computer Vision / YOLO',
  ];

  const handleDrag = (e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
    if (e.type === 'dragenter' || e.type === 'dragover') {
      setDragActive(true);
    } else if (e.type === 'dragleave') {
      setDragActive(false);
    }
  };

  const handleDrop = (e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
    setDragActive(false);
    if (e.dataTransfer.files && e.dataTransfer.files[0]) {
      processUpload(e.dataTransfer.files[0]);
    }
  };

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files && e.target.files[0]) {
      processUpload(e.target.files[0]);
    }
  };

  const processUpload = (uploadedFile: File) => {
    setFile(uploadedFile);
    setIsUploading(true);
    setUploadProgress(20);

    const interval = setInterval(() => {
      setUploadProgress((prev) => {
        if (prev >= 100) {
          clearInterval(interval);
          setIsUploading(false);
          setUploadSuccess(true);
          return 100;
        }
        return prev + 25;
      });
    }, 150);
  };

  const handleSyncGithub = (e: React.FormEvent) => {
    e.preventDefault();
    alert(`Sinkronisasi repositori GitHub (${githubUrl}) berhasil! Data portofolio telah diperbarui.`);
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-xl sm:text-2xl font-extrabold text-[#0F172A] tracking-tight">
          Unggah CV &amp; Sinkronisasi Portofolio
        </h1>
        <p className="text-xs text-[#64748B] mt-1">
          Unggah resume terbaru atau tautkan GitHub untuk meningkatkan akurasi rekomendasi proyek.
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        <div className="lg:col-span-7 space-y-6">
          <div className="bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.08)] space-y-4">
            <div>
              <h3 className="text-sm font-extrabold text-[#0F172A]">1. Unggah Berkas CV (PDF / DOCX)</h3>
              <p className="text-xs text-[#64748B]">Maksimal ukuran berkas: 10 MB</p>
            </div>

            <div
              onDragEnter={handleDrag}
              onDragLeave={handleDrag}
              onDragOver={handleDrag}
              onDrop={handleDrop}
              className={`border-2 border-dashed rounded-3xl p-8 text-center transition-all cursor-pointer relative ${
                dragActive
                  ? 'border-[#0B57D0] bg-[#EFF6FF]'
                  : 'border-slate-300 hover:border-[#0B57D0]/50 bg-[#F8FAFC]'
              }`}
            >
              <input
                type="file"
                accept=".pdf,.docx"
                onChange={handleFileChange}
                className="absolute inset-0 w-full h-full opacity-0 cursor-pointer"
                aria-label="Pilih berkas CV"
              />

              <div className="space-y-2.5">
                <div className="w-12 h-12 rounded-2xl bg-[#EFF6FF] text-[#0B57D0] flex items-center justify-center mx-auto">
                  <FileText className="w-6 h-6" />
                </div>
                <div>
                  <p className="text-xs font-bold text-[#0F172A]">
                    {file ? file.name : 'Klik untuk memilih berkas atau tarik ke sini'}
                  </p>
                  <p className="text-[11px] text-slate-500 mt-0.5">
                    Format berkas yang didukung: PDF atau DOCX
                  </p>
                </div>
              </div>
            </div>

            {isUploading && (
              <div className="space-y-1.5">
                <div className="flex justify-between text-xs font-semibold text-slate-700">
                  <span>Mengekstrak informasi keahlian...</span>
                  <span className="font-bold text-[#0B57D0]">{uploadProgress}%</span>
                </div>
                <div className="w-full h-2 bg-slate-100 rounded-full overflow-hidden">
                  <div
                    className="h-full bg-[#0B57D0] transition-all duration-200 rounded-full"
                    style={{ width: `${uploadProgress}%` }}
                  />
                </div>
              </div>
            )}

            {uploadSuccess && (
              <div className="p-3.5 rounded-2xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-xs font-bold flex items-center gap-2">
                <CheckCircle2 className="w-4 h-4 text-emerald-600 shrink-0" />
                <span>Berkas CV berhasil dianalisis dan disimpan.</span>
              </div>
            )}
          </div>

          <div className="bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.08)] space-y-3">
            <div>
              <h3 className="text-sm font-extrabold text-[#0F172A] flex items-center gap-2">
                <Github className="w-4 h-4 text-[#0B57D0]" />
                <span>2. Tautkan Akun GitHub</span>
              </h3>
              <p className="text-xs text-[#64748B]">Hubungkan repositori untuk memvalidasi portofolio kode nyata.</p>
            </div>

            <form onSubmit={handleSyncGithub} className="space-y-3">
              <input
                type="url"
                value={githubUrl}
                onChange={(e) => setGithubUrl(e.target.value)}
                placeholder="https://github.com/username"
                className="w-full px-4 py-3 rounded-full bg-[#F8FAFC] border border-slate-200 text-xs text-[#0F172A] focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/20 focus:border-[#0B57D0] font-mono"
              />
              <button
                type="submit"
                className="px-6 py-2.5 rounded-full text-xs font-bold text-white bg-[#111827] hover:bg-[#1F2937] transition-all cursor-pointer inline-flex items-center gap-2"
              >
                <RefreshCw className="w-3.5 h-3.5" />
                <span>Sinkronkan Repositori</span>
              </button>
            </form>
          </div>
        </div>

        <div className="lg:col-span-5 bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-[0_12px_32px_-12px_rgba(11,87,208,0.08)] space-y-4">
          <div>
            <h3 className="text-sm font-extrabold text-[#0F172A]">Keahlian yang Terdeteksi</h3>
            <p className="text-xs text-[#64748B]">Hasil ekstraksi otomatis dari CV dan GitHub Anda:</p>
          </div>

          <div className="flex flex-wrap gap-2">
            {skills.map((skill, i) => (
              <span
                key={i}
                className="text-xs font-bold text-slate-700 bg-[#F8FAFC] px-3.5 py-1.5 rounded-full border border-slate-200 inline-flex items-center gap-1.5"
              >
                <CheckCircle2 className="w-3.5 h-3.5 text-[#0B57D0]" />
                {skill}
              </span>
            ))}
          </div>

          <div className="p-4 rounded-2xl bg-[#EFF6FF] border border-[#BFDBFE] text-xs text-slate-700 space-y-1.5">
            <p className="font-extrabold text-[#0B57D0] flex items-center gap-1.5">
              <Lightbulb className="w-4 h-4" />
              <span>Tips Peningkatan Profil</span>
            </p>
            <p className="text-[11px] text-slate-600 leading-relaxed">
              Tambahkan detail proyek akhir atau kontribusi open-source untuk memaksimalkan peluang dipanggil wawancara oleh mitra industri.
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}
