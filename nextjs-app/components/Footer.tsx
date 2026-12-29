'use client';

import React from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { GithubIcon } from '@/components/icons/GithubIcon';
import BrandHeaderLink from './BrandLogo';

export default function Footer() {
  const pathname = usePathname();

  // Sembunyikan footer pada landing page (memiliki footer sendiri) serta dashboard
  if (pathname === '/' || pathname.startsWith('/dashboard') || pathname.startsWith('/admin') || pathname.startsWith('/mitra')) {
    return null;
  }

  return (
    <footer className="bg-[#0B57D0] text-white mt-20 relative overflow-hidden">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-16 pb-10">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-10 pb-12 border-b border-white/15">
          {/* Col 1: Brand & Tagline */}
          <div className="lg:col-span-1 space-y-4">
            <BrandHeaderLink href="/" variant="blue" size="md" />
            <p className="text-xs text-blue-100 leading-relaxed">
              Kami membantu mahasiswa dan talenta teknologi menemukan proyek industri paling relevan secara cepat dan transparan.
            </p>
          </div>

          {/* Col 2: Platform */}
          <div className="space-y-3.5">
            <h4 className="text-xs font-extrabold text-white tracking-wide">Platform</h4>
            <ul className="space-y-2.5 text-xs text-blue-100/90">
              <li>
                <Link href="/" className="hover:text-white transition-colors">Beranda Utama</Link>
              </li>
              <li>
                <Link href="/#ai-matching" className="hover:text-white transition-colors">Fitur AI Matching</Link>
              </li>
              <li>
                <Link href="/#comparison" className="hover:text-white transition-colors">Perbandingan Sistem</Link>
              </li>
              <li>
                <Link href="/#faq" className="hover:text-white transition-colors">FAQ</Link>
              </li>
            </ul>
          </div>

          {/* Col 3: Eksplorasi */}
          <div className="space-y-3.5">
            <h4 className="text-xs font-extrabold text-white tracking-wide">Eksplorasi</h4>
            <ul className="space-y-2.5 text-xs text-blue-100/90">
              <li>
                <Link href="/projects" className="hover:text-white transition-colors">Katalog Proyek</Link>
              </li>
              <li>
                <Link href="/talents" className="hover:text-white transition-colors">Direktori Talenta</Link>
              </li>
              <li>
                <Link href="/dashboard" className="hover:text-white transition-colors">Dasbor Mahasiswa</Link>
              </li>
              <li>
                <Link href="/mitra" className="hover:text-white transition-colors">Portal Mitra</Link>
              </li>
            </ul>
          </div>

          {/* Col 4: Dukungan */}
          <div className="space-y-3.5">
            <h4 className="text-xs font-extrabold text-white tracking-wide">Dukungan</h4>
            <ul className="space-y-2.5 text-xs text-blue-100/90">
              <li>
                <Link href="/auth" className="hover:text-white transition-colors">Masuk Akun</Link>
              </li>
              <li>
                <Link href="/auth?register=true" className="hover:text-white transition-colors">Daftar Mahasiswa</Link>
              </li>
              <li>
                <Link href="/#community" className="hover:text-white transition-colors">Komunitas Kampus</Link>
              </li>
              <li>
                <Link href="/#testimonials" className="hover:text-white transition-colors">Testimoni</Link>
              </li>
            </ul>
          </div>

          {/* Col 5: Kontak Info */}
          <div className="space-y-4">
            <h4 className="text-xs font-extrabold text-white tracking-wide">Kontak Info</h4>
            <p className="text-xs text-blue-100">halo@projectmatch.ai</p>
            <div className="flex items-center gap-2.5">
              <a
                href="https://github.com"
                target="_blank"
                rel="noreferrer"
                aria-label="GitHub"
                className="w-9 h-9 rounded-full bg-white text-[#0B57D0] flex items-center justify-center hover:scale-105 transition-transform shadow-sm"
              >
                <GithubIcon className="w-4 h-4" />
              </a>
              <a
                href="https://linkedin.com"
                target="_blank"
                rel="noreferrer"
                aria-label="LinkedIn"
                className="w-9 h-9 rounded-full bg-white text-[#0B57D0] flex items-center justify-center hover:scale-105 transition-transform shadow-sm"
              >
                <svg className="w-4 h-4 fill-current" viewBox="0 0 24 24">
                  <path d="M19 3a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h14m-.5 15.5v-5.3a3.26 3.26 0 0 0-3.26-3.26c-.85 0-1.84.52-2.28 1.3v-1.11h-2.79v8.37h2.79v-4.93c0-.77.62-1.4 1.39-1.4a1.4 1.4 0 0 1 1.4 1.4v4.93h2.75M6.88 8.56a1.68 1.68 0 0 0 1.68-1.68c0-.93-.75-1.69-1.68-1.69a1.69 1.69 0 0 0-1.69 1.69c0 .93.76 1.68 1.69 1.68m1.39 9.94v-8.37H5.5v8.37h2.77z" />
                </svg>
              </a>
              <a
                href="https://twitter.com"
                target="_blank"
                rel="noreferrer"
                aria-label="X / Twitter"
                className="w-9 h-9 rounded-full bg-white text-[#0B57D0] flex items-center justify-center hover:scale-105 transition-transform shadow-sm"
              >
                <svg className="w-3.5 h-3.5 fill-current" viewBox="0 0 24 24">
                  <path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z" />
                </svg>
              </a>
            </div>
          </div>
        </div>

        <div className="pt-7 flex flex-col sm:flex-row items-center justify-between gap-3 text-xs text-blue-100/80">
          <p>© 2026 ProjectMatch AI. Seluruh hak cipta dilindungi.</p>
          <div className="flex items-center gap-6">
            <span>Privasi Data</span>
            <span>Syarat &amp; Ketentuan</span>
            <span>Dokumentasi API</span>
          </div>
        </div>
      </div>
    </footer>
  );
}
