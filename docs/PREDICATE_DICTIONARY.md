# Predicate Dictionary

Authoritative argument meanings for every exported predicate. Each module
also carries this same documentation as a `/** <module> ... */` comment at
the top of its source file — this document collects them in one place.

## prolog/knowledge/components.pl
- `subsystem(SubsystemId, Name, Description)`
- `component(ComponentId, Name, SubsystemId, Description)`
- `component_function(ComponentId, FunctionDescription)`

## prolog/knowledge/operating_modes.pl
- `operating_mode(Mode, Description)`
- `mode_default(Mode, Assumption)`
- `mode_suppresses(Mode, SymptomId, Reason)`

## prolog/knowledge/fault_taxonomy.pl
- `fault(FaultId, Name, SubsystemId, Description)`

## prolog/knowledge/symptoms.pl
- `symptom_def(SymptomId, Description, RelatedMeasurementKeys)`

## prolog/knowledge/engineering_thresholds.pl
- `threshold(ThresholdId, MeasurementKey, Comparator, Value, Unit, Context, Source, Limitation, Confidence)`
  - `Comparator` ∈ `{lt, lte, gt, gte, eq, outside_range(Low,High)}`
  - `Confidence` ∈ `{standard, assumption}`

## prolog/reasoning/observation_model.pl
- `key_type(Key, Type)` — `Type` ∈ `{number, status, text, code_list}`
- `normalize_observations(+RawPairs, -ObsList, -Findings)`
  - `ObsList` — `obs(Key, Status, Value)`, `Status` ∈ `{present, unknown, invalid}`
  - `Findings` — `finding(Key, Type, Message)`, `Type` ∈ `{missing, invalid, noted}`
- `get_obs(+ObsList, +Key, -Status, -Value)`
- `all_known_keys(-Keys)`

## prolog/reasoning/symptom_derivation.pl
- `derive_symptoms(+ObsList, -Symptoms)`
  - `Symptoms` — `symptom(SymptomId, Status, Evidence)`, `Status` ∈
    `{present, absent, unknown}`; `Evidence` — `evidence(Key, Value, Rule)`

## prolog/reasoning/diagnostic_rules.pl
- `fault_evidence(FaultId, SymptomId, Strength)` — `Strength` ∈ `{strong, moderate, weak}`
- `fault_defeater(FaultId, SymptomId)`
- `expected_evidence(FaultId, SymptomId)`

## prolog/reasoning/abductive_reasoning.pl
- `abduce_candidates(+Symptoms, -Candidates)` — `Candidates` is a sorted list of `FaultId`

## prolog/reasoning/defaults_exceptions.pl
- `apply_context(+OperatingMode, +Symptoms, -EffectiveSymptoms, -SuppressionNotes)`

## prolog/reasoning/consistency.pl
- `evaluate_candidates(+Candidates, +EffectiveSymptoms, -Analyses)`
  - `Analyses` — `candidate_result(FaultId, Status, Confidence, Supporting, Contradictory, Missing)`
    - `Status` ∈ `{supported, weakly_supported, excluded, insufficient_evidence}`

## prolog/reasoning/explanations.pl
- `build_explanation(+CaseId, +OperatingMode, +ObsList, +Findings, +EffectiveSymptoms, +SuppressionNotes, +Analyses, +Status, -ExplanationDict)`
- `decide_status(+Candidates, +Analyses, +ObsList, -Status)`
  - `Status` ∈ `{normal_operation_supported, fault_hypothesis_supported,
    multiple_competing_hypotheses, inconclusive_diagnosis,
    conflicting_evidence, insufficient_observations}`

## prolog/reasoning/engineering_math.pl
- `dc_power(Vdc, Idc, Pdc)`, `apparent_power(Vrms, Irms, S)`,
  `power_factor(Pac, S, Pf)`, `conversion_efficiency(Pac, Pdc, EtaPct)`,
  `percent_deviation(Value, Nominal, Pct)`, `evidence_weight(Strength, Weight)`
- `metric_accuracy/5`, `metric_precision/3`, `metric_recall/3`, `metric_f1/3`, `metric_fpr/3`

## prolog/maintenance/maintenance.pl
- `maintenance_action(FaultId, ActionId, Action, Reason, Inspection, Verification, Safety, Escalation)`
- `recommend_maintenance(+Analyses, -Recommendations)`

## prolog/main.pl
- `diagnose_case(+CaseId, +RawPairs, -ResultDict)`
- `validate_only(+RawPairs, -ValidationDict)`
- `knowledge_base_dict(-Dict)`

## prolog/evaluation/test_cases.pl
- `test_case(Id, Category, OperatingContext, ObservationPairs, ExpectedFaults, ExpectedStatus, Notes)`

## prolog/evaluation/evaluation.pl
- `run_evaluation(-ReportDict)`
