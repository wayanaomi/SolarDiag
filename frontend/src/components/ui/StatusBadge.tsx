import { Badge } from "./Badge";
import type { CandidateStatus, FinalDiagnosticStatus } from "@/types/solardiag";

const candidateMap: Record<CandidateStatus, { label: string; tone: "navy" | "amber" | "red" | "neutral" }> = {
  supported: { label: "Supported", tone: "navy" },
  weakly_supported: { label: "Weakly supported", tone: "amber" },
  excluded: { label: "Excluded", tone: "red" },
  insufficient_evidence: { label: "Insufficient evidence", tone: "neutral" },
};

const finalMap: Record<FinalDiagnosticStatus, { label: string; tone: "navy" | "green" | "amber" | "red" | "neutral" }> = {
  normal_operation_supported: { label: "Normal operation supported", tone: "green" },
  fault_hypothesis_supported: { label: "Fault hypothesis supported", tone: "navy" },
  multiple_competing_hypotheses: { label: "Multiple competing hypotheses", tone: "amber" },
  inconclusive_diagnosis: { label: "Inconclusive diagnosis", tone: "amber" },
  conflicting_evidence: { label: "Conflicting evidence", tone: "red" },
  insufficient_observations: { label: "Insufficient observations", tone: "neutral" },
  invalid_diagnostic_input: { label: "Invalid diagnostic input", tone: "red" },
};

export function CandidateStatusBadge({ status }: { status: CandidateStatus }) {
  const m = candidateMap[status] ?? { label: status, tone: "neutral" as const };
  return <Badge tone={m.tone}>{m.label}</Badge>;
}

export function FinalStatusBadge({ status }: { status: FinalDiagnosticStatus | "error" }) {
  const m = finalMap[status as FinalDiagnosticStatus] ?? { label: status, tone: "neutral" as const };
  return <Badge tone={m.tone}>{m.label}</Badge>;
}
