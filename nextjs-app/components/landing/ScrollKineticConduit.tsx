'use client';

import React, { useRef, useState, useEffect } from 'react';
import { motion, useScroll, useTransform, useSpring, useReducedMotion } from 'framer-motion';

const CONDUIT_KEYFRAMES = [
  { progress: 0, x: 760, y: 120 },
  { progress: 0.08, x: 680.9, y: 311.9 },
  { progress: 0.16, x: 525.1, y: 455.5 },
  { progress: 0.24, x: 449.5, y: 650.4 },
  { progress: 0.32, x: 304.4, y: 806.6 },
  { progress: 0.40, x: 245.7, y: 1002.4 },
  { progress: 0.48, x: 360.8, y: 1177.9 },
  { progress: 0.56, x: 533.6, y: 1302.7 },
  { progress: 0.64, x: 708.2, y: 1424.9 },
  { progress: 0.72, x: 774.5, y: 1614.4 },
  { progress: 0.80, x: 681.4, y: 1803.4 },
  { progress: 0.88, x: 523.5, y: 1946.4 },
  { progress: 1.0, x: 500.0, y: 2220.0 },
];

const Y_INPUTS = CONDUIT_KEYFRAMES.map((k) => k.y);
const X_OUTPUTS = CONDUIT_KEYFRAMES.map((k) => k.x);
const PROGRESS_OUTPUTS = CONDUIT_KEYFRAMES.map((k) => k.progress);

export default function ScrollKineticConduit() {
  const prefersReduced = useReducedMotion();
  const containerRef = useRef<HTMLDivElement>(null);
  const [viewportHeight, setViewportHeight] = useState<number>(750);

  useEffect(() => {
    if (typeof window !== 'undefined') {
      const handleResize = () => setViewportHeight(window.innerHeight || 750);
      handleResize();
      window.addEventListener('resize', handleResize, { passive: true });
      return () => window.removeEventListener('resize', handleResize);
    }
  }, []);

  const { scrollY } = useScroll();
  const centerOffset = viewportHeight * 0.48;
  const scrollEnd = Math.max(1400, 2220 - centerOffset);

  const rawIndicatorY = useTransform(
    scrollY,
    [0, 240, scrollEnd],
    [120, 240 + centerOffset, 2220],
    { clamp: true }
  );

  const indicatorY = useSpring(rawIndicatorY, {
    stiffness: 120,
    damping: 26,
    restDelta: 0.1,
  });

  const tokenX = useTransform(indicatorY, Y_INPUTS, X_OUTPUTS);
  const pathProgress = useTransform(indicatorY, Y_INPUTS, PROGRESS_OUTPUTS);

  if (prefersReduced) return null;

  return (
    <div
      ref={containerRef}
      className="pointer-events-none absolute inset-x-0 top-0 h-[2260px] hidden lg:block overflow-hidden z-0 opacity-[0.16]"
      aria-hidden="true"
    >
      <div className="max-w-7xl mx-auto h-full relative">
        <svg
          viewBox="0 0 1000 2300"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
          className="w-full h-full"
        >
          <defs>
            <linearGradient id="conduitBlueGrad" x1="0%" y1="0%" x2="100%" y2="100%">
              <stop offset="0%" stopColor="#0B57D0" stopOpacity="0.85" />
              <stop offset="50%" stopColor="#38BDF8" stopOpacity="0.9" />
              <stop offset="100%" stopColor="#0B57D0" stopOpacity="0.85" />
            </linearGradient>
          </defs>

          <path
            d="M 760,120 C 760,350 520,380 520,480 C 520,680 240,780 240,950 C 240,1250 780,1350 780,1550 C 780,1850 440,1950 440,2050 C 440,2150 500,2180 500,2220"
            stroke="rgba(11, 87, 208, 0.22)"
            strokeWidth="3"
            strokeLinecap="round"
            strokeDasharray="6 10"
          />

          <motion.path
            d="M 760,120 C 760,350 520,380 520,480 C 520,680 240,780 240,950 C 240,1250 780,1350 780,1550 C 780,1850 440,1950 440,2050 C 440,2150 500,2180 500,2220"
            stroke="url(#conduitBlueGrad)"
            strokeWidth="3"
            strokeLinecap="round"
            style={{ pathLength: pathProgress }}
          />

          <motion.g style={{ x: tokenX, y: indicatorY }} className="pointer-events-none">
            <circle cx="0" cy="0" r="10" fill="#0B57D0" stroke="#FFFFFF" strokeWidth="2.5" />
            <circle cx="0" cy="0" r="4" fill="#38BDF8" />
          </motion.g>
        </svg>
      </div>
    </div>
  );
}
