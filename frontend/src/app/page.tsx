import Link from "next/link";
import { Activity, BookOpenText, FlaskConical, FilePlus2, AlertTriangle, CheckCircle2 } from "lucide-react";
import { Card, CardBody, CardHeader } from "@/components/ui/Card";
import { Button } from "@/components/ui/Button";
import { EmptyState } from "@/components/ui/EmptyState";
import { FinalStatusBadge } from "@/components/ui/StatusBadge";
import { listCases, getKnowledgeBase, checkHealth } from "@/lib/api";

export const dynamic = "force-dynamic";

export default async function DashboardPage() {
  const [health, casesRes, kbRes] = await Promise.all([
    checkHealth(),
    listCases(),
    getKnowledgeBase(),
  ]);

  const cases = casesRes.ok ? casesRes.data.cases : [];
  const totalCases = cases.length;
  const normalCount = cases.filter(
    (c) => c.final_diagnostic_status === "normal_operation_supported"
  ).length;
  const unresolved = totalCases - normalCount;
  const supportedDiagnoses = kbRes.ok
    ? kbRes.data.faults.filter((f) => f.id !== "normal_operation").length
    : null;
  const recent = [...cases]
    .sort((a, b) => (a.generated_at < b.generated_at ? 1 : -1))
    .slice(0, 6);

  return (
    <div>
      <div className="mb-8 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="text-2xl font-semibold text-foreground">SolarDiag Expert System</h1>
          <p className="mt-1 max-w-2xl text-sm text-foreground-muted">
            Intelligent industrial solar PV inverter fault diagnosis and corrective maintenance
            planning, reasoned entirely by a SWI-Prolog expert system.
          </p>
        </div>
        <Button href="/diagnose" className="whitespace-nowrap">
          <FilePlus2 className="h-4 w-4" /> New Diagnosis
        </Button>
      </div>

      {!health.ok && (
        <div className="mb-6 flex items-start gap-3 rounded-md border border-red-700/30 bg-red-100 px-4 py-3 text-sm text-red-700">
          <AlertTriangle className="mt-0.5 h-4 w-4 flex-shrink-0" />
          <div>
            <p className="font-medium">Prolog reasoning service unreachable</p>
            <p className="mt-0.5">{health.error}</p>
          </div>
        </div>
      )}

      <div className="mb-8 grid grid-cols-1 gap-4 sm:grid-cols-3">
        <StatCard label="Completed diagnostic cases" value={totalCases} />
        <StatCard
          label="Supported fault categories"
          value={supportedDiagnoses ?? "—"}
        />
        <StatCard label="Unresolved / fault cases" value={totalCases > 0 ? unresolved : 0} />
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        <Card className="lg:col-span-2">
          <CardHeader className="flex items-center justify-between">
            <h2 className="text-sm font-semibold">Recent diagnostic activity</h2>
            {totalCases > 0 && (
              <Link href="/history" className="text-xs font-medium text-navy-700 hover:underline">
                View all
              </Link>
            )}
          </CardHeader>
          <CardBody>
            {recent.length === 0 ? (
              <EmptyState
                icon={Activity}
                title="No diagnostic cases yet"
                description="You have not performed any diagnoses. Submit a new diagnostic case to see activity here."
                action={
                  <Button href="/diagnose" variant="secondary">
                    Start a diagnosis
                  </Button>
                }
              />
            ) : (
              <ul className="divide-y divide-border">
                {recent.map((c) => (
                  <li key={c.case_id} className="flex items-center justify-between py-3 text-sm">
                    <div>
                      <Link href={`/results/${c.case_id}`} className="font-medium text-navy-900 hover:underline">
                        {c.case_id}
                      </Link>
                      <p className="text-xs text-foreground-muted">{c.generated_at}</p>
                    </div>
                    <FinalStatusBadge status={c.final_diagnostic_status} />
                  </li>
                ))}
              </ul>
            )}
          </CardBody>
        </Card>

        <div className="space-y-6">
          <Card>
            <CardBody className="flex items-start gap-3">
              <BookOpenText className="mt-0.5 h-5 w-5 text-navy-700" />
              <div>
                <p className="text-sm font-semibold">Knowledge base</p>
                <p className="mt-1 text-xs text-foreground-muted">
                  Inspect the components, fault taxonomy, symptoms and rules the reasoning engine
                  uses.
                </p>
                <Link href="/knowledge-base" className="mt-2 inline-block text-xs font-medium text-navy-700 hover:underline">
                  Open knowledge base →
                </Link>
              </div>
            </CardBody>
          </Card>
          <Card>
            <CardBody className="flex items-start gap-3">
              <FlaskConical className="mt-0.5 h-5 w-5 text-navy-700" />
              <div>
                <p className="text-sm font-semibold">Evaluation &amp; testing</p>
                <p className="mt-1 text-xs text-foreground-muted">
                  Run the controlled academic test suite and inspect accuracy/precision/recall
                  metrics computed from live Prolog inference.
                </p>
                <Link href="/evaluation" className="mt-2 inline-block text-xs font-medium text-navy-700 hover:underline">
                  Open evaluation →
                </Link>
              </div>
            </CardBody>
          </Card>
          <Card>
            <CardBody className="flex items-start gap-3">
              <CheckCircle2 className="mt-0.5 h-5 w-5 text-solar-green-600" />
              <div>
                <p className="text-sm font-semibold">Advisory notice</p>
                <p className="mt-1 text-xs text-foreground-muted">
                  SolarDiag is an advisory diagnostic tool. It never switches equipment on/off or
                  changes inverter parameters. Qualified personnel must verify findings.
                </p>
              </div>
            </CardBody>
          </Card>
        </div>
      </div>
    </div>
  );
}

function StatCard({ label, value }: { label: string; value: number | string }) {
  return (
    <Card>
      <CardBody>
        <p className="sd-label">{label}</p>
        <p className="mt-2 text-3xl font-semibold text-navy-900">{value}</p>
      </CardBody>
    </Card>
  );
}
