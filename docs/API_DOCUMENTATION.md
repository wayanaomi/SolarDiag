# API Documentation

Base URL: `http://localhost:8085/api` (configurable via `--port=` argument to
`swipl server.pl`, matched by `NEXT_PUBLIC_PROLOG_API_URL` in the frontend).
All endpoints accept/return JSON. CORS is enabled per-request for the
frontend's origin.

## GET /api/health
Liveness check.
```json
{ "status": "ok", "service": "SolarDiag Prolog Reasoning Engine", "version": "1.0.0" }
```

## POST /api/validate
Runs only the observation-normalisation stage (no diagnosis). Body: a flat
JSON object of observation keys (see `docs/ENGINEERING_VARIABLES.md`).

Response:
```json
{
  "valid": true,
  "observations": [{ "key": "vdc", "status": "present" }, ...],
  "findings": [{ "key": "heatsink_temp_c", "type": "missing", "message": "..." }]
}
```

## POST /api/diagnose
Runs the full reasoning chain and **persists** a genuine case record to
`prolog/data/cases/<case_id>.json`. Body: a flat JSON object of observation
keys; an optional `case_id` may be supplied, otherwise one is generated
(`case-<timestamp>-<short-id>`).

Response: the full `DiagnosisResult` — `case_id`, `generated_at`,
`explanation` (see below), `maintenance_recommendations`.

## POST /api/explain
Returns only the `explanation` object, either for an existing case
(`{"case_id": "..."}`) or computed transiently from raw observations without
persisting a case record.

## POST /api/maintenance
Returns only `{ case_id, maintenance_recommendations }`, either for an
existing case or computed transiently from raw observations.

## GET /api/knowledge
Returns the full static knowledge base: `subsystems`, `components`, `faults`,
`symptoms`, `thresholds`, `fault_evidence_rules`, `operating_modes`.

## POST /api/evaluate
Executes every fixture in `prolog/evaluation/test_cases.pl` through
`main:diagnose_case/3` and returns `{ generated_at, total_cases,
passed_cases, case_results[], metrics{}, note }`. See
`docs/TESTING_AND_EVALUATION.md`.

## GET /api/cases
List genuine persisted case summaries: `{ total, cases: [{ case_id,
generated_at, final_diagnostic_status }] }`.

## GET /api/cases/<id>
Full persisted `DiagnosisResult` for one case. 404 if not found.

## Explanation object shape

```jsonc
{
  "case_id": "...",
  "operating_mode": "normal_operation",
  "observations_received": [{ "key": "...", "status": "present|unknown|invalid", "value": "..." }],
  "data_quality_findings": [{ "key": "...", "type": "missing|invalid|noted", "message": "..." }],
  "identified_symptoms": [{ "symptom_id": "...", "description": "...", "status": "present|context_explained", "evidence": { "...": "..." } }],
  "context_exceptions_applied": [{ "symptom_id": "...", "reason": "..." }],
  "rules_activated": [{ "symptom_id": "...", "threshold_id": "...", "confidence": "standard|assumption" }],
  "candidate_faults": [{
    "fault_id": "...", "name": "...", "subsystem": "...", "description": "...",
    "status": "supported|weakly_supported|excluded|insufficient_evidence",
    "confidence": 0.0,
    "supporting_observations": [{ "symptom_id": "...", "strength": "strong|moderate|weak" }],
    "contradictory_observations": ["..."],
    "additional_evidence_required": ["..."]
  }],
  "excluded_hypotheses": [{ "fault_id": "...", "reason": "...", "contradicted_by": ["..."] }],
  "missing_measurements": [{ "key": "...", "message": "..." }],
  "final_diagnostic_status": "normal_operation_supported|fault_hypothesis_supported|multiple_competing_hypotheses|inconclusive_diagnosis|conflicting_evidence|insufficient_observations",
  "recommended_additional_checks": ["..."]
}
```

## Error handling

Every endpoint wraps its logic in `catch/3`. On failure, the response is a
structured JSON error with an explicit HTTP status code — never a
fabricated success:
```json
{ "error": true, "message": "..." }
```
The frontend (`frontend/src/lib/api.ts`) treats network-level failures
(Prolog service not running) distinctly from application-level errors, and
surfaces a clear "Prolog reasoning service unreachable" message rather than
silently showing empty/zero data.
