"use client";

import { useState } from "react";
import { FlaskConical, Loader2, AlertTriangle, PlayCircle } from "lucide-react";
import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  Tooltip,
  ResponsiveContainer,
  CartesianGrid,
} from "recharts";
import { Card, CardBody, CardHeader } from "@/components/ui/Card";
import { SectionHeading } from "@/components/ui/SectionHeading";
import { Button } from "@/components/ui/Button";
import { Badge } from "@/components/ui/Badge";
import { EmptyState } from "@/components/ui/EmptyState";
import { runEvaluation } from "@/lib/api";
import type { EvaluationReport } from "@/types/solardiag";

function fmt(v: number | "undefined" | undefined) {
  if (v === undefined || v === "undefined") return "undefined";
  return typeof v === "number" ? v.toFixed(3) : v;
}

export default function EvaluationPage() {
  const [report, setReport] = useState<EvaluationReport | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function handleRun() {
    setLoading(true);
    setError(null);
    const res = await runEvaluation();
    setLoading(false);
    if (!res.ok) {
      setError(res.error);
      return;
    }
    setReport(res.data);
  }

  const chartData = report?.metrics.per_fault_class.map((c) => ({
    name: c.fault_class.replace(/_fault$/, "").replace(/_/g, " "),
    precision: typeof c.precision === "number" ? c.precision : 0,
    recall: typeof c.recall === "number" ? c.recall : 0,
  }));

  return (
    <div>
      <SectionHeading
        title="Evaluation & Testing"
        description="Controlled academic test fixtures executed live through the Prolog inference engine. Metrics are computed from actual results — nothing here is hardcoded."
      />

      {error && (
        <div className="mb-4 flex items-start gap-3 rounded-md border border-red-700/30 bg-red-100 px-4 py-3 text-sm text-red-700">
          <AlertTriangle className="mt-0.5 h-4 w-4 flex-shrink-0" />
          <span>{error}</span>
        </div>
      )}

      {!report ? (
        <Card>
          <CardBody>
            <EmptyState
              icon={FlaskConical}
              title="Evaluation has not been run"
              description="No evaluation results are shown until you run the controlled test suite. Nothing is pre-populated."
              action={
                <Button onClick={handleRun} disabled={loading}>
                  {loading ? <Loader2 className="h-4 w-4 animate-spin" /> : <PlayCircle className="h-4 w-4" />}
                  {loading ? "Running test suite…" : "Run evaluation suite"}
                </Button>
              }
            />
          </CardBody>
        </Card>
      ) : (
        <div className="space-y-6">
          <div className="flex items-center justify-between">
            <p className="text-xs text-foreground-muted">
              Generated {report.generated_at} · {report.note}
            </p>
            <Button variant="secondary" onClick={handleRun} disabled={loading}>
              {loading ? <Loader2 className="h-4 w-4 animate-spin" /> : <PlayCircle className="h-4 w-4" />}
              Re-run
            </Button>
          </div>

          <div className="grid grid-cols-2 gap-4 sm:grid-cols-4">
            <StatCard label="Cases passed" value={`${report.passed_cases}/${report.total_cases}`} />
            <StatCard label="Case-level accuracy" value={fmt(report.metrics.case_level_accuracy)} />
            <StatCard label="Micro F1" value={fmt(report.metrics.micro_f1)} />
            <StatCard label="Mean reasoning time" value={`${fmt(report.metrics.mean_reasoning_time_ms)} ms`} />
          </div>

          <Card>
            <CardHeader>
              <h2 className="text-sm font-semibold">Per-fault-class precision / recall</h2>
            </CardHeader>
            <CardBody>
              <div className="h-72 w-full">
                <ResponsiveContainer width="100%" height="100%">
                  <BarChart data={chartData} margin={{ left: 0, right: 10 }}>
                    <CartesianGrid strokeDasharray="3 3" stroke="var(--color-border)" />
                    <XAxis dataKey="name" tick={{ fontSize: 10 }} interval={0} angle={-25} textAnchor="end" height={70} />
                    <YAxis domain={[0, 1]} tick={{ fontSize: 10 }} />
                    <Tooltip />
                    <Bar dataKey="precision" fill="var(--color-navy-700)" />
                    <Bar dataKey="recall" fill="var(--color-solar-green-600)" />
                  </BarChart>
                </ResponsiveContainer>
              </div>
            </CardBody>
          </Card>

          <Card>
            <CardHeader>
              <h2 className="text-sm font-semibold">Aggregate metrics</h2>
            </CardHeader>
            <CardBody>
              <div className="overflow-x-auto">
                <table className="w-full text-left text-xs">
                  <tbody>
                    {[
                      ["Micro precision", report.metrics.micro_precision],
                      ["Micro recall", report.metrics.micro_recall],
                      ["Micro F1", report.metrics.micro_f1],
                      ["Micro false-positive rate", report.metrics.micro_false_positive_rate],
                      ["Macro precision", report.metrics.macro_precision],
                      ["Macro recall", report.metrics.macro_recall],
                      ["Macro F1", report.metrics.macro_f1],
                      ["Case coverage", report.metrics.case_coverage],
                      ["Explainability rate", report.metrics.explainability_rate],
                      ["Maintenance-plan validity", report.metrics.maintenance_plan_validity],
                      ["Max reasoning time (ms)", report.metrics.max_reasoning_time_ms],
                    ].map(([label, value]) => (
                      <tr key={label as string} className="border-b border-border">
                        <td className="py-2 pr-3 font-medium">{label}</td>
                        <td className="py-2">{fmt(value as number | "undefined")}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
              <p className="mt-3 text-xs text-foreground-muted">{report.metrics.case_level_accuracy_note}</p>
              <p className="mt-1 text-xs text-foreground-muted">{report.metrics.small_sample_note}</p>
            </CardBody>
          </Card>

          <Card>
            <CardHeader>
              <h2 className="text-sm font-semibold">Case-by-case results</h2>
            </CardHeader>
            <CardBody className="p-0">
              <div className="overflow-x-auto">
                <table className="w-full text-left text-xs">
                  <thead>
                    <tr className="border-b border-border text-foreground-muted">
                      <th className="px-5 py-2">Case</th>
                      <th className="px-3 py-2">Category</th>
                      <th className="px-3 py-2">Expected status</th>
                      <th className="px-3 py-2">Actual status</th>
                      <th className="px-3 py-2">Expected faults</th>
                      <th className="px-3 py-2">Actual faults</th>
                      <th className="px-3 py-2">Time (ms)</th>
                      <th className="px-3 py-2">Result</th>
                    </tr>
                  </thead>
                  <tbody>
                    {report.case_results.map((c) => (
                      <tr key={c.case_id} className="border-b border-border align-top">
                        <td className="px-5 py-2 font-medium">{c.case_id}</td>
                        <td className="px-3 py-2">{c.category}</td>
                        <td className="px-3 py-2">{c.expected_status}</td>
                        <td className="px-3 py-2">{c.actual_status}</td>
                        <td className="px-3 py-2">{c.expected_faults.join(", ") || "—"}</td>
                        <td className="px-3 py-2">{c.actual_faults.join(", ") || "—"}</td>
                        <td className="px-3 py-2">{c.reasoning_time_ms.toFixed(2)}</td>
                        <td className="px-3 py-2">
                          <Badge tone={c.pass ? "green" : "red"}>{c.pass ? "Pass" : "Fail"}</Badge>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </CardBody>
          </Card>
        </div>
      )}
    </div>
  );
}

function StatCard({ label, value }: { label: string; value: string | number }) {
  return (
    <Card>
      <CardBody>
        <p className="sd-label">{label}</p>
        <p className="mt-2 text-xl font-semibold text-navy-900">{value}</p>
      </CardBody>
    </Card>
  );
}
