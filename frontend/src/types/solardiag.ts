// Shared TypeScript types mirroring the JSON shapes produced by the
// SWI-Prolog reasoning engine (prolog/reasoning/explanations.pl,
// prolog/maintenance/maintenance.pl, prolog/main.pl, prolog/evaluation/evaluation.pl).
// Keeping these in one file makes it obvious the frontend never invents a
// shape the backend doesn't actually produce.

export type ObservationStatus = "present" | "unknown" | "invalid";

export interface ObservationReceived {
  key: string;
  status: ObservationStatus;
  value: string | number;
}

export interface DataQualityFinding {
  key: string;
  type: "missing" | "invalid" | "noted";
  message: string;
}

export interface EvidenceDetail {
  key?: string;
  value?: string | number;
  note?: string;
  threshold?: string;
  threshold_id?: string;
  comparator?: string;
  threshold_value?: string;
  unit?: string;
  applicable_context?: string;
  source?: string;
  limitation?: string;
  confidence?: "standard" | "assumption";
  trigger_values?: string[];
  requires_field?: string;
}

export interface IdentifiedSymptom {
  symptom_id: string;
  description: string;
  status: "present" | "absent" | "context_explained";
  evidence: EvidenceDetail;
}

export interface ContextException {
  symptom_id: string;
  reason: string;
}

export interface RuleActivated {
  symptom_id: string;
  threshold_id: string;
  confidence: "standard" | "assumption";
}

export interface SupportingObservation {
  symptom_id: string;
  strength: "strong" | "moderate" | "weak";
}

export type CandidateStatus =
  | "supported"
  | "weakly_supported"
  | "excluded"
  | "insufficient_evidence";

export interface CandidateFault {
  fault_id: string;
  name: string;
  subsystem: string;
  description: string;
  status: CandidateStatus;
  confidence: number;
  supporting_observations: SupportingObservation[];
  contradictory_observations: string[];
  additional_evidence_required: string[];
}

export interface ExcludedHypothesis {
  fault_id: string;
  reason: string;
  contradicted_by: string[];
}

export interface MissingMeasurement {
  key: string;
  message: string;
}

export type FinalDiagnosticStatus =
  | "normal_operation_supported"
  | "fault_hypothesis_supported"
  | "multiple_competing_hypotheses"
  | "inconclusive_diagnosis"
  | "conflicting_evidence"
  | "insufficient_observations"
  | "invalid_diagnostic_input";

export interface Explanation {
  case_id: string;
  operating_mode: string;
  observations_received: ObservationReceived[];
  data_quality_findings: DataQualityFinding[];
  identified_symptoms: IdentifiedSymptom[];
  context_exceptions_applied: ContextException[];
  rules_activated: RuleActivated[];
  candidate_faults: CandidateFault[];
  excluded_hypotheses: ExcludedHypothesis[];
  missing_measurements: MissingMeasurement[];
  final_diagnostic_status: FinalDiagnosticStatus;
  recommended_additional_checks: string[];
}

export interface MaintenanceRecommendation {
  fault_id: string;
  fault_name: string;
  action_id: string;
  status_basis: CandidateStatus;
  confidence: number;
  action: string;
  reason: string;
  supporting_evidence: {
    symptom_id: string;
    strength: "strong" | "moderate" | "weak";
  }[];
  inspection: string;
  verification: string;
  safety_precautions: string;
  escalation: string;
  advisory_notice: string;
}

export interface DiagnosisResult {
  case_id: string;
  generated_at: string;
  explanation: Explanation;
  maintenance_recommendations: MaintenanceRecommendation[];
}

export interface CaseSummary {
  case_id: string;
  generated_at: string;
  final_diagnostic_status: FinalDiagnosticStatus;
}

export interface KnowledgeSubsystem {
  id: string;
  name: string;
  description: string;
}

export interface KnowledgeComponent {
  id: string;
  name: string;
  subsystem: string;
  description: string;
}

export interface KnowledgeFault {
  id: string;
  name: string;
  subsystem: string;
  description: string;
}

export interface KnowledgeSymptom {
  id: string;
  description: string;
  related_measurements: string[];
}

export interface KnowledgeThreshold {
  id: string;
  measurement: string;
  comparator: string;
  value: string;
  unit: string;
  context: string;
  source: string;
  limitation: string;
  confidence: "standard" | "assumption";
}

export interface KnowledgeFaultEvidenceRule {
  fault_id: string;
  symptom_id: string;
  strength: "strong" | "moderate" | "weak";
}

export interface KnowledgeOperatingMode {
  mode: string;
  description: string;
}

export interface KnowledgeBase {
  subsystems: KnowledgeSubsystem[];
  components: KnowledgeComponent[];
  faults: KnowledgeFault[];
  symptoms: KnowledgeSymptom[];
  thresholds: KnowledgeThreshold[];
  fault_evidence_rules: KnowledgeFaultEvidenceRule[];
  operating_modes: KnowledgeOperatingMode[];
}

export interface EvaluationCaseResult {
  case_id: string;
  category: string;
  expected_faults: string[];
  expected_status: FinalDiagnosticStatus;
  actual_faults: string[];
  actual_status: FinalDiagnosticStatus | "error";
  pass: boolean;
  reasoning_time_ms: number;
  explanation_generated: boolean;
  maintenance_consistent: boolean;
}

export interface EvaluationPerClassMetric {
  fault_class: string;
  true_positive: number;
  false_positive: number;
  false_negative: number;
  true_negative: number;
  precision: number | "undefined";
  recall: number | "undefined";
  f1: number | "undefined";
}

export interface EvaluationMetrics {
  per_fault_class: EvaluationPerClassMetric[];
  micro_precision: number | "undefined";
  micro_recall: number | "undefined";
  micro_f1: number | "undefined";
  micro_false_positive_rate: number | "undefined";
  micro_label_accuracy: number | "undefined";
  macro_precision: number | "undefined";
  macro_recall: number | "undefined";
  macro_f1: number | "undefined";
  mean_reasoning_time_ms: number | "undefined";
  max_reasoning_time_ms: number | "undefined";
  explainability_rate: number | "undefined";
  maintenance_plan_validity: number | "undefined";
  case_coverage: number | "undefined";
  case_level_accuracy: number | "undefined";
  case_level_accuracy_note: string;
  small_sample_note: string;
}

export interface EvaluationReport {
  generated_at: string;
  total_cases: number;
  passed_cases: number;
  case_results: EvaluationCaseResult[];
  metrics: EvaluationMetrics;
  note: string;
}
