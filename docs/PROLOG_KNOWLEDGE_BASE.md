# Prolog Knowledge Base

## File map

| File | Role |
|---|---|
| `prolog/knowledge/components.pl` | Subsystems, components, component functions |
| `prolog/knowledge/operating_modes.pl` | Operating modes, default assumption, mode exceptions |
| `prolog/knowledge/fault_taxonomy.pl` | The 12 fault categories (11 faults + normal operation) |
| `prolog/knowledge/symptoms.pl` | 30 intermediate symptom definitions |
| `prolog/knowledge/engineering_thresholds.pl` | Documented thresholds: value, unit, context, source, limitation, confidence |
| `prolog/reasoning/observation_model.pl` | Key typing, physical sanity bounds, observation normalisation |
| `prolog/reasoning/symptom_derivation.pl` | Deductive rules: observations + thresholds → symptoms |
| `prolog/reasoning/diagnostic_rules.pl` | `fault_evidence/3`, `fault_defeater/2`, `expected_evidence/2` |
| `prolog/reasoning/abductive_reasoning.pl` | Abduces candidate faults from present symptoms |
| `prolog/reasoning/defaults_exceptions.pl` | Applies operating-mode exceptions |
| `prolog/reasoning/consistency.pl` | Supporting/contradictory/missing evidence, status, confidence |
| `prolog/reasoning/explanations.pl` | Final-status decision + full explanation assembly |
| `prolog/reasoning/engineering_math.pl` | Power/efficiency/deviation formulas, evaluation metric formulas |
| `prolog/maintenance/maintenance.pl` | Fault → advisory maintenance-action knowledge |
| `prolog/evaluation/test_cases.pl` | Controlled academic test fixtures (categories A–H) |
| `prolog/evaluation/evaluation.pl` | Runs fixtures through the real engine, computes metrics |

## Fault taxonomy (12 categories)

1. `dc_link_fault` — DC input / DC-link
2. `switching_fault` — Semiconductor switching
3. `gate_driver_fault` — Gate driver
4. `control_mppt_fault` — Control / MPPT
5. `thermal_fault` — Thermal / cooling
6. `output_filter_fault` — Output filter
7. `modulation_pwm_fault` — Modulation / PWM
8. `grid_interface_fault` — Grid interface
9. `protection_relay_fault` — Protection / relay
10. `power_quality_sync_fault` — Power quality / synchronisation
11. `instrumentation_sensor_fault` — Instrumentation / sensor
12. `normal_operation` — No fault hypothesis supported by current evidence

## Reasoning styles implemented

- **Deductive (Horn-clause/SLD)**: `symptom_derivation.pl` derives symptom
  conclusions from observation facts and threshold rules via standard
  Prolog resolution. `?- derive_symptoms([heatsink_temp_c-96], S).` is a
  representative query a supervisor can run directly.
- **Abductive**: `abductive_reasoning.pl` hypothesises every fault whose
  `fault_evidence/3` rule matches an observed symptom, keeping competing
  explanations open rather than committing to one.
- **Consistency-based**: `consistency.pl` checks each candidate against
  *all* available evidence — supporting, contradicting (`fault_defeater/2`),
  and missing (`expected_evidence/2`) — and only then assigns a status.
- **Defaults and exceptions**: `operating_modes.pl` declares a default
  assumption (`mode_default/2`) and explicit `mode_suppresses/3` exceptions
  for startup, shutdown, low irradiance, grid disturbance, overload derating
  and maintenance isolation, applied by `defaults_exceptions.pl`.
- **Unification / SLD resolution**: every predicate call above is ordinary
  Prolog resolution over facts and rules — no simulated/fake visual
  substitute was built.

## Evidence weighting (confidence)

Each `fault_evidence(Fault, Symptom, Strength)` carries `strong` (1.0),
`moderate` (0.6) or `weak` (0.3) — see `engineering_math:evidence_weight/2`.
A candidate's confidence is `sum(supporting weights) / sum(all weights
defined for that fault)`. `status = excluded` if any defeater is present
(regardless of confidence); `supported` if confidence ≥ 0.6; otherwise
`weakly_supported`. This is documented as a reasoning aid, never presented
as a probability of physical ground truth (see `candidate_faults[].confidence`
in the API and `docs/ENGINEERING_VARIABLES.md`).
