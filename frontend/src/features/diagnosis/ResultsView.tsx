import { ShieldAlert, Wrench, ListTree, AlertCircle } from "lucide-react";
import { Card, CardBody, CardHeader } from "@/components/ui/Card";
import { Badge } from "@/components/ui/Badge";
import { CandidateStatusBadge, FinalStatusBadge } from "@/components/ui/StatusBadge";
import { PrintButton } from "@/components/ui/PrintButton";
import { EmptyState } from "@/components/ui/EmptyState";
import type { DiagnosisResult, IdentifiedSymptom } from "@/types/solardiag";

function findSymptom(symptoms: IdentifiedSymptom[], id: string) {
  return symptoms.find((s) => s.symptom_id === id);
}

const strengthTone = { strong: "red", moderate: "amber", weak: "neutral" } as const;

export function ResultsView({ result }: { result: DiagnosisResult }) {
  const { explanation: e, maintenance_recommendations: maintenance, case_id, generated_at } = result;

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between print:flex-col">
        <div>
          <p className="sd-label">Diagnostic case</p>
          <h1 className="mt-1 text-xl font-semibold text-foreground">{case_id}</h1>
          <p className="mt-1 text-xs text-foreground-muted">
            Generated {generated_at} · Operating mode: {e.operating_mode}
          </p>
        </div>
        <div className="flex items-center gap-3">
          <FinalStatusBadge status={e.final_diagnostic_status} />
          <span className="print:hidden">
            <PrintButton />
          </span>
        </div>
      </div>

      <Card>
        <CardHeader className="flex items-center gap-2">
          <ShieldAlert className="h-4 w-4 text-navy-700" />
          <h2 className="text-sm font-semibold">Fault findings</h2>
        </CardHeader>
        <CardBody className="space-y-4">
          {e.candidate_faults.length === 0 ? (
            <EmptyState
              icon={ShieldAlert}
              title="No fault hypotheses generated"
              description="No supplied observation triggered any documented fault-evidence rule for this case."
            />
          ) : (
            e.candidate_faults.map((c) => (
              <div key={c.fault_id} className="rounded-md border border-border p-4">
                <div className="flex flex-wrap items-center gap-2">
                  <h3 className="text-sm font-semibold text-foreground">{c.name}</h3>
                  <CandidateStatusBadge status={c.status} />
                  <Badge tone="neutral">{c.subsystem.replace(/_/g, " ")}</Badge>
                  <span className="ml-auto text-xs text-foreground-muted">
                    Confidence weight: {(c.confidence * 100).toFixed(0)}%
                  </span>
                </div>
                <p className="mt-2 text-sm text-foreground-muted">{c.description}</p>

                {c.supporting_observations.length > 0 && (
                  <div className="mt-3">
                    <p className="sd-label">Supporting observations</p>
                    <ul className="mt-1 space-y-1">
                      {c.supporting_observations.map((s) => {
                        const sym = findSymptom(e.identified_symptoms, s.symptom_id);
                        return (
                          <li key={s.symptom_id} className="flex items-start gap-2 text-sm">
                            <Badge tone={strengthTone[s.strength]}>{s.strength}</Badge>
                            <span>{sym?.description ?? s.symptom_id}</span>
                          </li>
                        );
                      })}
                    </ul>
                  </div>
                )}

                {c.contradictory_observations.length > 0 && (
                  <div className="mt-3">
                    <p className="sd-label">Contradictory observations</p>
                    <ul className="mt-1 space-y-1">
                      {c.contradictory_observations.map((id) => {
                        const sym = findSymptom(e.identified_symptoms, id);
                        return (
                          <li key={id} className="text-sm text-red-700">
                            {sym?.description ?? id}
                          </li>
                        );
                      })}
                    </ul>
                  </div>
                )}

                {c.additional_evidence_required.length > 0 && (
                  <div className="mt-3">
                    <p className="sd-label">Additional evidence required</p>
                    <p className="mt-1 text-sm text-foreground-muted">
                      {c.additional_evidence_required.join(", ")}
                    </p>
                  </div>
                )}
              </div>
            ))
          )}
        </CardBody>
      </Card>

      <Card>
        <CardHeader className="flex items-center gap-2">
          <Wrench className="h-4 w-4 text-navy-700" />
          <h2 className="text-sm font-semibold">Corrective maintenance recommendations</h2>
        </CardHeader>
        <CardBody className="space-y-4">
          {maintenance.length === 0 ? (
            <EmptyState
              icon={Wrench}
              title="No maintenance action recommended"
              description="No supported or weakly supported fault hypothesis currently warrants a maintenance recommendation."
            />
          ) : (
            maintenance.map((m) => (
              <div key={m.fault_id} className="rounded-md border border-border p-4">
                <div className="flex flex-wrap items-center gap-2">
                  <h3 className="text-sm font-semibold">{m.action}</h3>
                  <Badge tone={m.status_basis === "supported" ? "navy" : "amber"}>
                    basis: {m.status_basis.replace(/_/g, " ")}
                  </Badge>
                </div>
                <p className="mt-2 text-sm text-foreground-muted">{m.reason}</p>
                <dl className="mt-3 grid grid-cols-1 gap-3 sm:grid-cols-2">
                  <div>
                    <dt className="sd-label">Suggested inspection</dt>
                    <dd className="mt-1 text-sm">{m.inspection}</dd>
                  </div>
                  <div>
                    <dt className="sd-label">Verification requirement</dt>
                    <dd className="mt-1 text-sm">{m.verification}</dd>
                  </div>
                  <div>
                    <dt className="sd-label">Safety precautions</dt>
                    <dd className="mt-1 text-sm text-red-700">{m.safety_precautions}</dd>
                  </div>
                  <div>
                    <dt className="sd-label">Escalation guidance</dt>
                    <dd className="mt-1 text-sm">{m.escalation}</dd>
                  </div>
                </dl>
                <p className="mt-3 text-xs italic text-foreground-muted">{m.advisory_notice}</p>
              </div>
            ))
          )}
        </CardBody>
      </Card>

      <Card>
        <CardHeader className="flex items-center gap-2">
          <ListTree className="h-4 w-4 text-navy-700" />
          <h2 className="text-sm font-semibold">Explanation / reasoning trace</h2>
        </CardHeader>
        <CardBody className="space-y-5 text-sm">
          <TraceBlock title="Data-quality findings" empty="No data-quality issues were found.">
            {e.data_quality_findings.map((f, i) => (
              <li key={i}>
                <span className="font-medium">{f.key}</span> — {f.message}
              </li>
            ))}
          </TraceBlock>

          <TraceBlock title="Identified symptoms" empty="No symptoms were derived from the supplied observations.">
            {e.identified_symptoms.map((s) => (
              <li key={s.symptom_id}>
                <span className="font-medium">{s.description}</span>{" "}
                {s.status === "context_explained" && (
                  <Badge tone="neutral" className="ml-1">context-explained</Badge>
                )}
                {s.status === "absent" && (
                  <Badge tone="neutral" className="ml-1">absent</Badge>
                )}
                {s.evidence?.source && (
                  <span className="block text-xs text-foreground-muted">
                    Source: {s.evidence.source} · Limitation: {s.evidence.limitation}
                  </span>
                )}
              </li>
            ))}
          </TraceBlock>

          <TraceBlock title="Context exceptions applied (defaults/exceptions)" empty="No operating-context exceptions applied.">
            {e.context_exceptions_applied.map((n, i) => (
              <li key={i}>
                <span className="font-medium">{n.symptom_id}</span> — {n.reason}
              </li>
            ))}
          </TraceBlock>

          <TraceBlock title="Rules activated" empty="No threshold rules were activated.">
            {e.rules_activated.map((r, i) => (
              <li key={i}>
                {r.symptom_id} via <code className="text-xs">{r.threshold_id}</code>{" "}
                <Badge tone={r.confidence === "standard" ? "green" : "amber"}>{r.confidence}</Badge>
              </li>
            ))}
          </TraceBlock>

          <TraceBlock title="Excluded hypotheses" empty="No hypotheses were excluded.">
            {e.excluded_hypotheses.map((x, i) => (
              <li key={i}>
                <span className="font-medium">{x.fault_id.replace(/_/g, " ")}</span> — {x.reason}:{" "}
                {x.contradicted_by.join(", ")}
              </li>
            ))}
          </TraceBlock>

          <TraceBlock title="Missing measurements" empty="No measurements were missing.">
            {e.missing_measurements.map((m, i) => (
              <li key={i}>
                <span className="font-medium">{m.key}</span> — {m.message}
              </li>
            ))}
          </TraceBlock>

          <TraceBlock title="Recommended additional checks" empty="No additional checks recommended.">
            {e.recommended_additional_checks.map((c, i) => (
              <li key={i}>{c}</li>
            ))}
          </TraceBlock>
        </CardBody>
      </Card>

      <div className="flex items-start gap-2 rounded-md border border-amber-600/30 bg-amber-100 px-4 py-3 text-xs text-amber-600">
        <AlertCircle className="mt-0.5 h-4 w-4 flex-shrink-0" />
        <p>
          This report reflects Prolog logical inference from the supplied observations only. It is
          advisory, not a confirmed physical finding. Qualified personnel must verify findings and
          follow manufacturer procedures and applicable electrical safety requirements.
        </p>
      </div>
    </div>
  );
}

function TraceBlock({
  title,
  empty,
  children,
}: {
  title: string;
  empty: string;
  children: React.ReactNode;
}) {
  const hasChildren = Array.isArray(children) ? children.length > 0 : Boolean(children);
  return (
    <div>
      <p className="sd-label">{title}</p>
      {hasChildren ? (
        <ul className="mt-1 list-inside list-disc space-y-1">{children}</ul>
      ) : (
        <p className="mt-1 text-foreground-muted">{empty}</p>
      )}
    </div>
  );
}
