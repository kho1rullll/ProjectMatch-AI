import * as React from "react";
import { cva, type VariantProps } from "class-variance-authority";
import { cn } from "@/lib/utils";

export const badgeVariants = cva(
  "inline-flex items-center font-bold rounded-full transition-colors",
  {
    variants: {
      variant: {
        default: "bg-slate-100 text-slate-700 border border-slate-200",
        high: "bg-emerald-50 text-emerald-700 border border-emerald-200 font-bold",
        medium: "bg-amber-50 text-amber-800 border border-amber-200 font-bold",
        low: "bg-slate-100 text-slate-600 border border-slate-200",
        verified: "bg-[#EFF6FF] text-[#0B57D0] border border-[#BFDBFE] font-bold",
        accent: "bg-[#EFF6FF] text-[#0B57D0] border border-[#BFDBFE] font-bold",
        outline: "border border-slate-200 text-slate-700 bg-white font-semibold",
      },
      size: {
        sm: "text-[10px] px-2.5 py-0.5 gap-1",
        md: "text-xs px-3 py-1 gap-1.5",
      },
    },
    defaultVariants: {
      variant: "default",
      size: "md",
    },
  }
);

export interface BadgeProps
  extends React.HTMLAttributes<HTMLSpanElement>,
    VariantProps<typeof badgeVariants> {}

export function Badge({ className, variant, size, ...props }: BadgeProps) {
  return (
    <span
      className={cn(badgeVariants({ variant, size, className }))}
      {...props}
    />
  );
}
