import Link from "next/link";
import clsx from "clsx";

export function Button({
  href,
  onClick,
  type = "button",
  variant = "primary",
  className,
  children,
  disabled,
}: {
  href?: string;
  onClick?: () => void;
  type?: "button" | "submit" | "reset";
  variant?: "primary" | "secondary" | "ghost";
  className?: string;
  children: React.ReactNode;
  disabled?: boolean;
}) {
  const base =
    "inline-flex items-center justify-center gap-2 rounded-md px-4 py-2 text-sm font-medium transition-colors disabled:opacity-50 disabled:pointer-events-none";
  const variants = {
    primary: "bg-navy-900 text-white hover:bg-navy-800",
    secondary:
      "bg-white text-navy-900 border border-border hover:bg-surface-muted",
    ghost: "text-navy-900 hover:bg-surface-muted",
  };
  const classes = clsx(base, variants[variant], className);

  if (href) {
    return (
      <Link href={href} className={classes}>
        {children}
      </Link>
    );
  }
  return (
    <button type={type} onClick={onClick} disabled={disabled} className={classes}>
      {children}
    </button>
  );
}
