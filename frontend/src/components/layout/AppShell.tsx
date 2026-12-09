"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import clsx from "clsx";
import {
  LayoutDashboard,
  FilePlus2,
  History,
  BookOpenText,
  FlaskConical,
  Info,
  Sun,
} from "lucide-react";

const NAV_ITEMS = [
  { href: "/", label: "Dashboard", icon: LayoutDashboard },
  { href: "/diagnose", label: "New Diagnosis", icon: FilePlus2 },
  { href: "/history", label: "Diagnostic History", icon: History },
  { href: "/knowledge-base", label: "Knowledge Base", icon: BookOpenText },
  { href: "/evaluation", label: "Evaluation & Testing", icon: FlaskConical },
  { href: "/about", label: "About the System", icon: Info },
];

export function AppShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();

  return (
    <div className="flex min-h-screen">
      <aside className="hidden w-64 flex-shrink-0 flex-col border-r border-border bg-navy-950 text-white md:flex">
        <div className="flex items-center gap-2 px-5 py-5">
          <Sun className="h-6 w-6 text-solar-green-500" strokeWidth={2} />
          <div>
            <p className="text-sm font-semibold leading-tight">SolarDiag</p>
            <p className="text-[11px] leading-tight text-white/60">Expert System</p>
          </div>
        </div>
        <nav className="flex-1 space-y-1 px-3 py-2">
          {NAV_ITEMS.map(({ href, label, icon: Icon }) => {
            const active = href === "/" ? pathname === "/" : pathname?.startsWith(href);
            return (
              <Link
                key={href}
                href={href}
                className={clsx(
                  "flex items-center gap-3 rounded-md px-3 py-2 text-sm transition-colors",
                  active
                    ? "bg-white/10 text-white font-medium"
                    : "text-white/70 hover:bg-white/5 hover:text-white"
                )}
              >
                <Icon className="h-4 w-4" strokeWidth={1.75} />
                {label}
              </Link>
            );
          })}
        </nav>
        <div className="border-t border-white/10 px-5 py-4 text-[11px] leading-relaxed text-white/50">
          Advisory diagnostic tool. Qualified personnel must verify findings before any
          maintenance action.
        </div>
      </aside>

      <div className="flex min-h-screen flex-1 flex-col">
        <header className="border-b border-border bg-surface px-4 py-3 md:hidden">
          <div className="mb-3 flex items-center gap-2">
            <Sun className="h-5 w-5 text-solar-green-600" />
            <span className="font-semibold">SolarDiag</span>
          </div>
          <nav className="flex gap-1 overflow-x-auto">
            {NAV_ITEMS.map(({ href, label, icon: Icon }) => {
              const active = href === "/" ? pathname === "/" : pathname?.startsWith(href);
              return (
                <Link
                  key={href}
                  href={href}
                  className={clsx(
                    "flex flex-shrink-0 items-center gap-1.5 rounded-md px-2.5 py-1.5 text-xs whitespace-nowrap",
                    active ? "bg-navy-900 text-white" : "bg-surface-muted text-foreground-muted"
                  )}
                >
                  <Icon className="h-3.5 w-3.5" strokeWidth={1.75} />
                  {label}
                </Link>
              );
            })}
          </nav>
        </header>
        <main className="flex-1 bg-background px-4 py-6 md:px-8 md:py-8">
          <div className="mx-auto w-full max-w-6xl">{children}</div>
        </main>
      </div>
    </div>
  );
}
