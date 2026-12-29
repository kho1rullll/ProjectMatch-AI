'use client';

import React, { useEffect, useState } from 'react';
import { motion, useMotionValue, useSpring, useReducedMotion } from 'framer-motion';

export default function InteractiveBackground() {
  const prefersReduced = useReducedMotion();
  const mouseX = useMotionValue(0);
  const mouseY = useMotionValue(0);

  const smoothX = useSpring(mouseX, { stiffness: 75, damping: 28 });
  const smoothY = useSpring(mouseY, { stiffness: 75, damping: 28 });

  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    setMounted(true);
    if (prefersReduced) return;
    const handleMouseMove = (e: MouseEvent) => {
      mouseX.set(e.clientX);
      mouseY.set(e.clientY);
    };

    window.addEventListener('mousemove', handleMouseMove, { passive: true });
    return () => window.removeEventListener('mousemove', handleMouseMove);
  }, [mouseX, mouseY, prefersReduced]);

  if (!mounted) return null;

  return (
    <div className="pointer-events-none fixed inset-0 z-0 overflow-hidden" aria-hidden="true">
      {/* Subtle Royal Blue Cursor Spotlight */}
      {!prefersReduced && (
        <motion.div
          className="absolute w-[560px] h-[560px] rounded-full blur-[110px] opacity-30"
          style={{
            x: smoothX,
            y: smoothY,
            translateX: '-50%',
            translateY: '-50%',
            background:
              'radial-gradient(circle, rgba(11, 87, 208, 0.14) 0%, rgba(56, 189, 248, 0.08) 45%, transparent 72%)',
          }}
        />
      )}

      {/* Clean Airy Soft-Blue Atmospheric Pods */}
      <div className="absolute -top-32 -left-24 w-[36rem] h-[36rem] bg-gradient-to-b from-blue-100/40 via-sky-50/20 to-transparent rounded-full blur-3xl opacity-60" />
      <div className="absolute top-1/3 -right-24 w-[28rem] h-[28rem] bg-sky-100/35 rounded-full blur-3xl opacity-50" />
      <div className="absolute bottom-20 left-10 w-[26rem] h-[26rem] bg-blue-50/40 rounded-full blur-3xl opacity-45" />
    </div>
  );
}
