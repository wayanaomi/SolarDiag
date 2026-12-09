import clsx from "clsx";

type Tone = "neutral" | "navy" | "green" | "amber" | "red";

const toneClasses: Record<Tone, string> = {
  neutral: "bg-slate-100 text-foreground-muted border-border",
  navy: "bg-navy-900/5 text-navy-900 border-navy-900/20",
  green: "bg-solar-green-100 text-solar-green-700 border-solar-green-700/20",
  amber: "bg-amber-100 text-amber-600 border-amber-600/20",
  red: "bg-red-100 text-red-700 border-red-700/20",
};

export function Badge({
  tone = "neutral",
  children,
  className,
}: {
  tone?: Tone;
  children: React.ReactNode;
  className?: string;
}) {
  return (
    <span
      className={clsx(
        "inline-flex items-center gap-1 rounded-full border px-2.5 py-0.5 text-xs font-medium",
        toneClasses[tone],
        className
      )}
    >
      {children}
    </span>
  );
}
