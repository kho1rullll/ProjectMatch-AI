'use client';

import React, { useState, useMemo } from 'react';
import { Search } from 'lucide-react';
import ProjectFilterBar from '@/components/ProjectFilterBar';
import MatchProjectCard from '@/components/MatchProjectCard';
import ProjectModal from '@/components/ProjectModal';
import { ALL_PROJECTS, ProjectItem } from '@/lib/data';
import { useProjectsQuery } from '@/hooks/useProjects';
import { useUIStore } from '@/store/useUIStore';

export default function ProjectsCatalogClient() {
  const { selectedCategory, setSelectedCategory } = useUIStore();
  const [searchQuery, setSearchQuery] = useState('');
  const [minMatchScore, setMinMatchScore] = useState(50);
  const [selectedProject, setSelectedProject] = useState<ProjectItem | null>(null);

  const { data: serverProjects, isLoading, isError, refetch } = useProjectsQuery();

  const categories = [
    'Semua Kategori',
    'AI & Machine Learning',
    'Frontend & UI/UX',
    'Backend & Cloud',
    'Fullstack Web',
    'Blockchain & Web3',
  ];

  const combinedProjects: ProjectItem[] = useMemo(() => {
    if (!serverProjects || serverProjects.length === 0) {
      return ALL_PROJECTS;
    }

    const list: ProjectItem[] = serverProjects.map((p) => {
      const skills = Array.isArray(p.skillsRequired)
        ? p.skillsRequired
        : typeof p.skillsRequired === 'string'
        ? (p.skillsRequired as string).split(',').map((s) => s.trim())
        : [];

      return {
        id: p.id,
        title: p.title,
        company: p.company,
        category: p.category,
        matchScore: p.matchScore || 90,
        similarityMetric: (p.matchScore || 90) / 100,
        workType: p.workType,
        duration: p.duration || '3 Bulan',
        stipend: p.stipend || 'Rp 4.000.000 / bln',
        description: p.description || '',
        skillsRequired: skills,
        requirementsBreakdown: p.requirementsBreakdown || {
          aiml: 85,
          frontend: 70,
          uiux: 65,
          backend: 80,
          architecture: 75,
        },
        verified: p.verified ?? true,
        postedAt: p.postedAt || 'Baru saja',
      };
    });

    ALL_PROJECTS.forEach((seed) => {
      if (!list.some((item) => item.id === seed.id)) {
        list.push(seed);
      }
    });

    return list;
  }, [serverProjects]);

  const filteredProjects = useMemo(() => {
    return combinedProjects.filter((proj) => {
      if (selectedCategory !== 'Semua Kategori' && proj.category !== selectedCategory) {
        return false;
      }
      if (proj.matchScore < minMatchScore) {
        return false;
      }
      if (searchQuery.trim() !== '') {
        const query = searchQuery.toLowerCase();
        const matchTitle = proj.title.toLowerCase().includes(query);
        const matchCompany = proj.company.toLowerCase().includes(query);
        const matchSkills = proj.skillsRequired.some((s) => s.toLowerCase().includes(query));
        if (!matchTitle && !matchCompany && !matchSkills) {
          return false;
        }
      }
      return true;
    });
  }, [combinedProjects, selectedCategory, minMatchScore, searchQuery]);

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-end gap-2">
        {isLoading && (
          <span className="text-xs font-bold text-[#0B57D0] animate-pulse bg-[#EFF6FF] px-3.5 py-1.5 rounded-full border border-[#BFDBFE]">
            Menyinkronkan data server...
          </span>
        )}
        <span className="text-xs font-bold text-[#0F172A] bg-white px-4 py-2 rounded-full border border-slate-200 shadow-2xs">
          Ditemukan: <strong className="text-[#0B57D0] font-extrabold">{filteredProjects.length} Lowongan</strong>
        </span>
      </div>

      <ProjectFilterBar
        categories={categories}
        selectedCategory={selectedCategory}
        onSelectCategory={setSelectedCategory}
        searchQuery={searchQuery}
        onSearchChange={setSearchQuery}
        minMatchScore={minMatchScore}
        onMinMatchScoreChange={setMinMatchScore}
      />

      {isError && (
        <div className="p-4 rounded-2xl bg-amber-50 border border-amber-200 flex items-center justify-between text-xs text-amber-800">
          <span>Menampilkan data cadangan lokal karena sinkronisasi server tertunda.</span>
          <button
            type="button"
            onClick={() => refetch()}
            className="font-bold underline cursor-pointer hover:text-amber-900"
          >
            Coba Sinkronkan Lagi
          </button>
        </div>
      )}

      {filteredProjects.length > 0 ? (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {filteredProjects.map((project) => (
            <MatchProjectCard
              key={project.id}
              project={project}
              onSelect={(p) => setSelectedProject(p)}
            />
          ))}
        </div>
      ) : (
        <div className="text-center py-16 bg-white rounded-3xl border border-slate-200 space-y-4 p-8">
          <div className="w-14 h-14 rounded-2xl bg-[#EFF6FF] text-[#0B57D0] flex items-center justify-center mx-auto">
            <Search className="w-6 h-6" />
          </div>
          <h3 className="text-lg font-extrabold text-[#0F172A]">Tidak ada proyek yang cocok</h3>
          <p className="text-xs text-[#64748B] max-w-md mx-auto">
            Coba turunkan batas minimum skor kecocokan atau ubah kata kunci pencarian Anda.
          </p>
          <button
            type="button"
            onClick={() => {
              setSelectedCategory('Semua Kategori');
              setSearchQuery('');
              setMinMatchScore(50);
            }}
            className="px-6 py-2.5 rounded-full text-xs font-bold text-white bg-[#111827] hover:bg-[#1F2937] cursor-pointer"
          >
            Reset Seluruh Filter
          </button>
        </div>
      )}

      {selectedProject && (
        <ProjectModal
          project={selectedProject}
          onClose={() => setSelectedProject(null)}
        />
      )}
    </div>
  );
}
