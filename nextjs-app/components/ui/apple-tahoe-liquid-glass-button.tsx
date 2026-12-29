'use client';

import * as React from "react";
import { cva, type VariantProps } from "class-variance-authority";

const POSITION = new Set(["static", "fixed", "absolute", "relative", "sticky"]);

function cn(...inputs: Array<string | false | null | undefined>): string {
  const classes = inputs.filter(Boolean).join(" ").split(/\s+/).filter(Boolean);
  let lastPos = -1;
  classes.forEach((c, i) => {
    if (POSITION.has(c)) lastPos = i;
  });
  return classes.filter((c, i) => !(POSITION.has(c) && i !== lastPos)).join(" ");
}

// --------------------------------------------------------------------------
// Public types (100% API-compatible)
// --------------------------------------------------------------------------

export type LiquidGlassMode = "auto" | "refract" | "frost";
export type GlassMaterial = "clear" | "regular";
export type GlassAppearance = "light" | "dark";
export type GlassMotion = "full" | "reduced" | "none";
export type GlassEngine = "chromium" | "webkit" | "gecko";

export interface LiquidGlassOptions {
  material?: GlassMaterial;
  appearance?: GlassAppearance;
  refraction?: number;
  bezel?: number;
  blur?: number;
  saturation?: number;
  brightness?: number;
  dispersion?: number;
  fallbackBlur?: number;
  mode?: LiquidGlassMode;
  interactive?: boolean;
  motion?: GlassMotion;
  fluid?: boolean;
  tint?: string;
}

export interface LiquidGlassProps
  extends React.HTMLAttributes<HTMLDivElement>,
    LiquidGlassOptions,
    Omit<VariantProps<typeof glassVariants>, "material"> {
  asChild?: boolean;
}

export interface LiquidGlassButtonProps
  extends React.ButtonHTMLAttributes<HTMLButtonElement>,
    LiquidGlassOptions,
    Omit<VariantProps<typeof glassButtonVariants>, "material"> {
  asChild?: boolean;
}

export interface SquircleOutline {
  corners: [Float64Array, Float64Array, Float64Array, Float64Array];
  extent: number;
  polygon: string;
  width: number;
  height: number;
  radius: number;
}

export function detectEngine(): GlassEngine {
  if (typeof navigator === "undefined") return "webkit";
  const ua = navigator.userAgent;
  if (/Firefox\//.test(ua)) return "gecko";
  if (/(Chrome|Chromium|Edg|SamsungBrowser)\/\d+/.test(ua)) return "chromium";
  return "webkit";
}

export function squircleOutline(w: number, h: number, radius: number): SquircleOutline {
  return {
    corners: [new Float64Array(0), new Float64Array(0), new Float64Array(0), new Float64Array(0)],
    extent: 0,
    polygon: `polygon(0px 0px, ${w}px 0px, ${w}px ${h}px, 0px ${h}px)`,
    width: w,
    height: h,
    radius: Math.min(radius, w / 2, h / 2),
  };
}

// --------------------------------------------------------------------------
// Calibrated Crystal-Clear Liquid Glass Variants (No Muddy Grey Tint)
// --------------------------------------------------------------------------

const glassVariants = cva("relative isolate rounded-3xl transition-all duration-300", {
  variants: {
    material: {
      clear: "",
      regular: "",
    },
  },
  defaultVariants: { material: "clear" },
});

const glassButtonVariants = cva(
  [
    "relative isolate inline-flex cursor-pointer select-none items-center justify-center gap-2",
    "rounded-full outline-none transition-all duration-200 active:scale-[0.98]",
    "focus-visible:ring-2 focus-visible:ring-[#0B57D0]/50",
  ].join(" "),
  {
    variants: {
      material: { clear: "", regular: "" },
      size: {
        default: "px-8 py-3.5 text-sm font-bold tracking-tight",
        sm: "px-5 py-2 text-xs font-bold tracking-tight",
        lg: "px-8 py-4 text-sm font-bold tracking-tight",
        icon: "h-11 w-11",
      },
    },
    defaultVariants: { material: "clear", size: "default" },
  }
);

function hexToRgba(hex: string | undefined, alpha: number): string | undefined {
  if (!hex || !/^#[\da-f]{6}$/i.test(hex)) return undefined;
  const r = parseInt(hex.slice(1, 3), 16);
  const g = parseInt(hex.slice(3, 5), 16);
  const b = parseInt(hex.slice(5, 7), 16);
  return `rgba(${r}, ${g}, ${b}, ${alpha})`;
}

function buildSurfaceStyle(opts: {
  appearance: GlassAppearance;
  material: GlassMaterial;
  blur?: number;
  tint?: string;
  isButton?: boolean;
}): React.CSSProperties {
  const { appearance, material, blur, tint, isButton } = opts;
  const dark = appearance === "dark";
  const blurPx = blur !== undefined ? Math.max(12, blur * 1.5) : 20;

  if (tint) {
    const normalized = tint.toUpperCase();
    // Preserve high contrast for solid dark or pure white tints
    if (normalized === "#FFFFFF") {
      return {
        backgroundColor: "rgba(255, 255, 255, 0.96)",
        backdropFilter: `blur(${blurPx}px)`,
        WebkitBackdropFilter: `blur(${blurPx}px)`,
        border: "1px solid rgba(255, 255, 255, 0.95)",
        boxShadow: "0 10px 28px -8px rgba(11, 87, 208, 0.16), inset 0 1px 0 rgba(255, 255, 255, 1)",
      };
    }
    const alpha = isButton ? 0.94 : material === "regular" ? 0.85 : 0.78;
    const bg = hexToRgba(tint, alpha);
    return {
      backgroundColor: bg,
      backdropFilter: `blur(${blurPx}px) saturate(1.3)`,
      WebkitBackdropFilter: `blur(${blurPx}px) saturate(1.3)`,
      border: dark ? "1px solid rgba(255, 255, 255, 0.18)" : "1px solid rgba(255, 255, 255, 0.35)",
      boxShadow: dark
        ? "0 14px 36px -12px rgba(2, 6, 23, 0.45), inset 0 1px 0 rgba(255, 255, 255, 0.14)"
        : "0 12px 30px -10px rgba(11, 87, 208, 0.25), inset 0 1px 0 rgba(255, 255, 255, 0.3)",
    };
  }

  if (dark) {
    return {
      backgroundColor: material === "regular" ? "rgba(15, 23, 42, 0.74)" : "rgba(15, 23, 42, 0.62)",
      backdropFilter: `blur(${blurPx}px) saturate(1.3)`,
      WebkitBackdropFilter: `blur(${blurPx}px) saturate(1.3)`,
      border: "1px solid rgba(255, 255, 255, 0.16)",
      boxShadow: "0 12px 32px -12px rgba(2, 6, 23, 0.45), inset 0 1px 0 rgba(255, 255, 255, 0.14)",
    };
  }

  // Luminous Crystal-Clear Light Glass (No grey veil)
  return {
    backgroundColor: material === "regular" ? "rgba(255, 255, 255, 0.78)" : "rgba(255, 255, 255, 0.68)",
    backdropFilter: `blur(${blurPx}px) saturate(1.45)`,
    WebkitBackdropFilter: `blur(${blurPx}px) saturate(1.45)`,
    border: "1px solid rgba(255, 255, 255, 0.85)",
    boxShadow: "0 8px 32px rgba(11, 87, 208, 0.08), inset 0 1px 0 rgba(255, 255, 255, 0.92)",
  };
}

function mergeRefs<T>(...refs: Array<React.Ref<T> | undefined>) {
  return (value: T | null) => {
    for (const ref of refs) {
      if (!ref) continue;
      if (typeof ref === "function") ref(value);
      else (ref as React.MutableRefObject<T | null>).current = value;
    }
  };
}

type AnyProps = Record<string, any>;

function renderSurface(
  asChild: boolean | undefined,
  tag: "div" | "button",
  props: AnyProps,
  specularLayer: React.ReactNode,
  children: React.ReactNode
): React.ReactElement {
  if (asChild && React.isValidElement(children)) {
    const child = children as React.ReactElement<AnyProps>;
    const childProps = child.props;
    const merged: AnyProps = { ...props, ...childProps };
    for (const key of Object.keys(props)) {
      if (/^on[A-Z]/.test(key) && typeof props[key] === "function" && typeof childProps[key] === "function") {
        merged[key] = (...args: unknown[]) => {
          childProps[key](...args);
          props[key](...args);
        };
      }
    }
    merged.className = cn(props.className, childProps.className);
    merged.style = { ...props.style, ...childProps.style };
    const childRef =
      childProps.ref ??
      (parseInt(React.version, 10) >= 19 ? undefined : (child as unknown as { ref?: React.Ref<unknown> }).ref);
    merged.ref = mergeRefs(props.ref, childRef);
    return React.cloneElement(child, merged, specularLayer, childProps.children);
  }
  return React.createElement(tag, props, specularLayer, children);
}

function SpecularSheen({ dark }: { dark: boolean }) {
  return (
    <span
      aria-hidden="true"
      className="pointer-events-none absolute inset-0 -z-10 rounded-[inherit]"
      style={{
        background: dark
          ? "linear-gradient(180deg, rgba(255,255,255,0.12) 0%, rgba(255,255,255,0.02) 45%, transparent 100%)"
          : "linear-gradient(180deg, rgba(255,255,255,0.65) 0%, rgba(255,255,255,0.08) 45%, transparent 100%)",
      }}
    />
  );
}

export const LiquidGlass = React.forwardRef<HTMLDivElement, LiquidGlassProps>(
  (
    {
      material = "clear",
      appearance = "light",
      refraction: _refraction,
      bezel: _bezel,
      blur,
      saturation: _saturation,
      brightness: _brightness,
      dispersion: _dispersion,
      fallbackBlur: _fallbackBlur,
      mode: _mode,
      interactive = false,
      motion: _motion,
      fluid: _fluid,
      tint,
      asChild,
      className,
      style,
      children,
      ...props
    },
    ref
  ) => {
    const surfaceStyle = buildSurfaceStyle({ appearance, material, blur, tint, isButton: false });
    return renderSurface(
      asChild,
      "div",
      {
        ref,
        "data-liquid-glass": "clear",
        "data-material": material,
        "data-appearance": appearance,
        ...props,
        className: cn(
          glassVariants({ material }),
          interactive && "hover:-translate-y-0.5 hover:shadow-[0_14px_36px_rgba(11,87,208,0.12)]",
          className
        ),
        style: { ...surfaceStyle, ...style },
      },
      <SpecularSheen dark={appearance === "dark"} />,
      children
    );
  }
);
LiquidGlass.displayName = "LiquidGlass";

export const LiquidGlassButton = React.forwardRef<HTMLButtonElement, LiquidGlassButtonProps>(
  (
    {
      material = "clear",
      appearance = "light",
      size,
      refraction: _refraction,
      bezel: _bezel,
      blur,
      saturation: _saturation,
      brightness: _brightness,
      dispersion: _dispersion,
      fallbackBlur: _fallbackBlur,
      mode: _mode,
      interactive = true,
      motion: _motion,
      fluid: _fluid,
      tint,
      asChild,
      className,
      style,
      children,
      ...props
    },
    ref
  ) => {
    const surfaceStyle = buildSurfaceStyle({ appearance, material, blur, tint, isButton: true });
    return renderSurface(
      asChild,
      "button",
      {
        ref,
        "data-liquid-glass": "clear",
        "data-material": material,
        "data-appearance": appearance,
        ...props,
        className: cn(
          glassButtonVariants({ material, size }),
          interactive && "hover:-translate-y-0.5",
          className
        ),
        style: { ...surfaceStyle, ...style },
      },
      <SpecularSheen dark={appearance === "dark" || Boolean(tint && tint.toUpperCase() !== "#FFFFFF")} />,
      children
    );
  }
);
LiquidGlassButton.displayName = "LiquidGlassButton";

export interface LiquidGlassViewportProps extends React.HTMLAttributes<HTMLDivElement> {
  bgImage?: string;
  fallbackMode?: "webgl" | "blur";
}

export const LiquidGlassViewport = React.forwardRef<HTMLDivElement, LiquidGlassViewportProps>(
  ({ bgImage, fallbackMode: _fallbackMode, className, style, children, ...props }, ref) => (
    <div
      ref={ref}
      className={cn("relative h-full w-full overflow-hidden", className)}
      style={
        bgImage
          ? { backgroundImage: `url(${bgImage})`, backgroundSize: "cover", backgroundPosition: "center", ...style }
          : style
      }
      {...props}
    >
      {children}
    </div>
  )
);
LiquidGlassViewport.displayName = "LiquidGlassViewport";

export { glassVariants, glassButtonVariants };
