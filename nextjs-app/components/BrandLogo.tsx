'use client';

import React, { useId } from 'react';
import Link from 'next/link';

interface BrandTitleProps {
  variant?: 'light' | 'dark' | 'blue';
  size?: 'sm' | 'md' | 'lg' | 'xl';
  className?: string;
}

export function BrandTitle({ variant = 'light', size = 'md', className = '' }: BrandTitleProps) {
  const isDark = variant === 'dark';
  const isBlue = variant === 'blue';

  const textSizes = {
    sm: 'text-sm sm:text-base',
    md: 'text-base sm:text-lg',
    lg: 'text-lg sm:text-xl',
    xl: 'text-xl sm:text-2xl',
  };

  const badgeSizes = {
    sm: 'text-[10px] px-1.5 py-0.5 rounded-full ml-1.5',
    md: 'text-[11px] px-2 py-0.5 rounded-full ml-1.5',
    lg: 'text-xs px-2.5 py-0.5 rounded-full ml-2',
    xl: 'text-xs px-2.5 py-1 rounded-full ml-2',
  };

  return (
    <span className={`inline-flex items-center tracking-tight font-extrabold ${textSizes[size]} ${className}`}>
      <span className={isDark || isBlue ? 'text-white' : 'text-slate-900'}>Project</span>
      <span className={isBlue ? 'text-sky-200' : isDark ? 'text-sky-400' : 'text-[#0B57D0]'}>Match</span>
      <span
        className={`font-black uppercase tracking-wider inline-flex items-center justify-center leading-none ${
          isBlue
            ? 'theme-preserve bg-white text-[#0B57D0]'
            : 'bg-[#0B57D0] text-white shadow-xs'
        } ${badgeSizes[size]}`}
      >
        AI
      </span>
    </span>
  );
}

interface BrandLogoProps {
  className?: string;
  size?: 'sm' | 'md' | 'lg' | 'xl';
  variant?: 'light' | 'dark' | 'blue';
}

export function BrandLogo({ className = '', size = 'md', variant = 'light' }: BrandLogoProps) {
  const uid = useId().replace(/:/g, '');
  const sizes = {
    sm: 'h-7 w-7',
    md: 'h-8 w-8 sm:h-9 sm:w-9',
    lg: 'h-10 w-10 sm:h-11 sm:w-11',
    xl: 'h-12 w-12 sm:h-14 sm:w-14',
  };

  const isBlue = variant === 'blue';
  const bgId = `pm-bg-${uid}`;
  const card1Id = `pm-c1-${uid}`;
  const card2Id = `pm-c2-${uid}`;

  return (
    <span
      className={`inline-flex items-center justify-center shrink-0 transition-transform group-hover:scale-105 ${sizes[size]} ${className}`}
    >
      {/* Logo #5 — Liquid Glass Prism */}
      <svg className="w-full h-full drop-shadow-[0_6px_14px_rgba(11,87,208,0.28)]" viewBox="0 0 128 128" fill="none" aria-hidden="true">
        <defs>
          <linearGradient id={bgId} x1="8" y1="8" x2="120" y2="120" gradientUnits="userSpaceOnUse">
            <stop offset="0%" stopColor={isBlue ? '#FFFFFF' : '#0B57D0'} />
            <stop offset="100%" stopColor={isBlue ? '#E0EEFF' : '#062E73'} />
          </linearGradient>
          <linearGradient id={card1Id} x1="20" y1="22" x2="86" y2="96" gradientUnits="userSpaceOnUse">
            <stop offset="0%" stopColor={isBlue ? '#0B57D0' : '#FFFFFF'} stopOpacity="0.96" />
            <stop offset="100%" stopColor={isBlue ? '#1D4ED8' : '#DBEAFE'} stopOpacity="0.84" />
          </linearGradient>
          <linearGradient id={card2Id} x1="48" y1="26" x2="108" y2="102" gradientUnits="userSpaceOnUse">
            <stop offset="0%" stopColor="#38BDF8" stopOpacity="0.88" />
            <stop offset="100%" stopColor="#2563EB" stopOpacity="0.74" />
          </linearGradient>
        </defs>
        <rect x="4" y="4" width="120" height="120" rx="30" fill={`url(#${bgId})`} />
        <rect
          x="5"
          y="5"
          width="118"
          height="118"
          rx="29"
          stroke={isBlue ? '#FFFFFF' : '#60A5FA'}
          strokeOpacity={isBlue ? '0.9' : '0.42'}
          strokeWidth="2"
        />
        <circle cx="88" cy="36" r="32" fill="#38BDF8" fillOpacity={isBlue ? '0.18' : '0.22'} />
        <rect
          x="44"
          y="28"
          width="54"
          height="66"
          rx="16"
          transform="rotate(14 71 61)"
          fill={`url(#${card2Id})`}
          stroke={isBlue ? '#93C5FD' : '#BAE6FD'}
          strokeOpacity="0.75"
          strokeWidth="2.5"
        />
        <rect
          x="28"
          y="32"
          width="54"
          height="66"
          rx="16"
          transform="rotate(-11 55 65)"
          fill={`url(#${card1Id})`}
          stroke={isBlue ? '#DBEAFE' : '#FFFFFF'}
          strokeWidth="2.5"
        />
        <path
          d="M64 46 C65.8 57.5 69.5 61.2 81 63 C69.5 64.8 65.8 68.5 64 80 C62.2 68.5 58.5 64.8 47 63 C58.5 61.2 62.2 57.5 64 46Z"
          fill={isBlue ? '#FFFFFF' : '#0B57D0'}
        />
      </svg>
    </span>
  );
}

interface BrandHeaderLinkProps {
  href?: string;
  variant?: 'light' | 'dark' | 'blue';
  size?: 'sm' | 'md' | 'lg' | 'xl';
  subtitle?: React.ReactNode;
  className?: string;
}

export default function BrandHeaderLink({
  href = '/',
  variant = 'light',
  size = 'md',
  subtitle,
  className = '',
}: BrandHeaderLinkProps) {
  return (
    <Link href={href} className={`flex items-center gap-2.5 sm:gap-3 group ${className}`} aria-label="ProjectMatch AI">
      <BrandLogo size={size} variant={variant} />
      <div className="flex flex-col">
        <BrandTitle variant={variant} size={size} />
        {subtitle && (
          <div className="mt-0.5">
            {subtitle}
          </div>
        )}
      </div>
    </Link>
  );
}
