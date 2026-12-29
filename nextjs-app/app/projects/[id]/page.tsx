import React from 'react';
import type { Metadata } from 'next';
import Link from 'next/link';
import { notFound } from 'next/navigation';
import { ArrowLeft } from 'lucide-react';
import { ALL_PROJECTS } from '@/lib/data';
import { getProjectById, getAllProjects } from '@/lib/db';
import ProjectDetailHeader from '@/components/project-detail/ProjectDetailHeader';
import ProjectDetailRequirements from '@/components/project-detail/ProjectDetailRequirements';
import ProjectAiBreakdown from '@/components/project-detail/ProjectAiBreakdown';

interface ProjectDetailPageProps {
  params: Promise<{ id: string }>;
}

export async function generateStaticParams() {
  const seedList = ALL_PROJECTS.map((p) => ({ id: p.id }));
  try {
    const dbList = getAllProjects().map((p) => ({ id: p.id }));
    const merged = [...seedList];
    dbList.forEach((p) => {
      if (!merged.some((m) => m.id === p.id)) {
        merged.push(p);
      }
    });
    return merged;
  } catch {
    return seedList;
  }
}

export async function generateMetadata({ params }: ProjectDetailPageProps): Promise<Metadata> {
  const { id } = await params;
  const project = getProjectById(id) || ALL_PROJECTS.find((p) => p.id === id);
  if (!project) {
    return {
      title: 'Proyek Tidak Ditemukan | ProjectMatch AI',
    };
  }
  return {
    title: `${project.title} | ProjectMatch AI`,
    description: project.description.slice(0, 160),
  };
}

export default async function ProjectDetailPage({ params }: ProjectDetailPageProps) {
  const { id } = await params;
  const project = getProjectById(id) || ALL_PROJECTS.find((p) => p.id === id);

  if (!project) {
    notFound();
  }

  const breakdown = project.requirementsBreakdown || {
    aiml: 85,
    backend: 80,
    frontend: 70,
    uiux: 65,
    architecture: 75,
  };

  const skills = Array.isArray(project.skillsRequired)
    ? project.skillsRequired
    : (project.skillsRequired as string).split(',').map((s) => s.trim());

  return (
    <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-12 space-y-6 relative">
      <Link
        href="/projects"
        className="inline-flex items-center gap-2 text-xs font-bold text-[#64748B] hover:text-[#0B57D0] transition-colors"
      >
        <ArrowLeft className="w-4 h-4" />
        <span>Kembali ke Eksplorasi Proyek</span>
      </Link>

      <div className="bg-white rounded-[2rem] p-6 sm:p-10 border border-slate-200 shadow-[0_18px_48px_-16px_rgba(11,87,208,0.12)] space-y-8">
        <ProjectDetailHeader
          category={project.category}
          matchScore={project.matchScore}
          title={project.title}
          company={project.company}
          workType={project.workType}
          duration={project.duration}
          stipend={project.stipend}
        />

        <ProjectDetailRequirements
          description={project.description}
          skills={skills}
        />

        <ProjectAiBreakdown breakdown={breakdown} />

        <div className="pt-6 border-t border-slate-100 flex flex-wrap items-center justify-between gap-4">
          <p className="text-xs text-slate-500">
            Dipublikasikan {project.postedAt} • Mitra Riset Terverifikasi
          </p>
          <Link
            href="/auth"
            className="px-7 py-3.5 rounded-full text-xs font-bold text-white bg-[#111827] hover:bg-[#1F2937] shadow-sm transition-all"
          >
            Kirim Portofolio Sekarang
          </Link>
        </div>
      </div>
    </div>
  );
}
