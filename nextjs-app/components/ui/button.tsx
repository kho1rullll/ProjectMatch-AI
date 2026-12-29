import * as React from "react";
import { Slot } from "@radix-ui/react-slot";
import { cva, type VariantProps } from "class-variance-authority";
import { cn } from "@/lib/utils";

export const buttonVariants = cva(
  "inline-flex items-center justify-center font-bold rounded-full transition-all duration-200 focus:outline-none focus:ring-2 focus:ring-[#0B57D0]/30 disabled:opacity-50 disabled:pointer-events-none active:scale-[0.98] cursor-pointer",
  {
    variants: {
      variant: {
        primary: "bg-[#111827] hover:bg-[#1F2937] text-white shadow-sm",
        secondary: "bg-[#EFF6FF] hover:bg-[#DBEAFE] text-[#0B57D0] border border-[#BFDBFE]",
        outline: "border border-slate-200 bg-white hover:bg-slate-50 text-slate-900 hover:border-[#0B57D0]/40",
        destructive: "bg-rose-600 hover:bg-rose-700 text-white shadow-sm",
        ghost: "bg-transparent hover:bg-[#EFF6FF] text-slate-700 hover:text-[#0B57D0]",
        accent: "bg-[#0B57D0] hover:bg-[#0846AD] text-white font-bold shadow-[0_8px_24px_-8px_rgba(11,87,208,0.45)]",
      },
      size: {
        sm: "text-xs px-4 py-2 gap-1.5",
        md: "text-xs sm:text-sm px-5 py-2.5 gap-2",
        lg: "text-sm sm:text-base px-7 py-3.5 gap-2.5",
      },
    },
    defaultVariants: {
      variant: "primary",
      size: "md",
    },
  }
);

export interface ButtonProps
  extends React.ButtonHTMLAttributes<HTMLButtonElement>,
    VariantProps<typeof buttonVariants> {
  asChild?: boolean;
}

export const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(
  ({ className, variant, size, asChild = false, ...props }, ref) => {
    const Comp = asChild ? Slot : "button";
    return (
      <Comp
        ref={ref}
        className={cn(buttonVariants({ variant, size, className }))}
        {...props}
      />
    );
  }
);
Button.displayName = "Button";
