# Testing and Evaluation

## Test layers

1. **Frontend**: TypeScript checks (`npx tsc --noEmit`), ESLint
   (`npm run lint`), production build (`npm run build`) — all run and
   passing as of this build (see PROJECT_AUDIT.md for the exact commands
   executed).
2. **Prolog unit/regression tests** (`prolog/tests/test_runner.pl`,
   `library(plunit)`):
   - `observation_model` — unknown vs invalid vs present handling
   - `symptom_derivation` — deductive threshold firing, and that an invalid
     observation is never treated as "normal"
   - `abduction_and_consistency` — candidate generation and
     defeater-based exclusion
   - `defaults_and_exceptions` — operating-mode suppression and the
     unsuppressed baseline
   - `end_to_end` — full `diagnose_case/3` calls asserting both the
     candidate-fault list and that a maintenance recommendation is produced
   - `evaluation_suite` — asserts `passed_cases =:= total_cases` across
     every fixture in `test_cases.pl`, i.e. a full regression gate
   Run with:
   ```bash
   cd prolog
   swipl -g "run_tests, halt" tests/test_runner.pl
   ```
3. **Integration**: start `swipl server.pl`, confirm `/api/health`, submit a
   real diagnosis from the running frontend, confirm the JSON response and
   that the UI renders actual Prolog results (not placeholder text), and
   confirm the UI's explicit "Prolog reasoning service unreachable" message
   appears correctly when the Prolog process is stopped.

## Controlled evaluation fixtures (prolog/evaluation/test_cases.pl)

Each fixture declares: `Id`, `Category` (A–H per the master prompt: normal,
single_fault, multi_fault, ambiguous, incomplete, conflicting, explanation,
maintenance), `OperatingContext`, the observation pairs, the `ExpectedFaults`
set, the `ExpectedStatus`, and a human-readable rationale `Notes`. Current
fixtures:

| Id | Category | Expected faults | Expected status |
|---|---|---|---|
| tc_a1_normal | normal | — | normal_operation_supported |
| tc_b1_thermal | single_fault | thermal_fault | fault_hypothesis_supported |
| tc_b2_dc_link | single_fault | dc_link_fault | fault_hypothesis_supported |
| tc_b3_gate_driver | single_fault | gate_driver_fault | fault_hypothesis_supported |
| tc_b4_sensor | single_fault | instrumentation_sensor_fault | fault_hypothesis_supported |
| tc_b5_grid_interface | single_fault | grid_interface_fault | fault_hypothesis_supported |
| tc_c1_thermal_and_sensor | multi_fault | thermal_fault, instrumentation_sensor_fault | multiple_competing_hypotheses |
| tc_d1_ambiguous_heat | ambiguous | thermal_fault (weak) | inconclusive_diagnosis |
| tc_e1_incomplete | incomplete | — | insufficient_observations |
| tc_f1_conflicting_mppt | conflicting | — (defeated) | conflicting_evidence |
| tc_g1_explanation_trace | explanation | power_quality_sync_fault | fault_hypothesis_supported |
| tc_h1_maintenance | maintenance | protection_relay_fault | fault_hypothesis_supported |
| tc_x1_low_irradiance_default | normal (defaults/exceptions) | — | normal_operation_supported |
| tc_x2_grid_disturbance_default | normal (defaults/exceptions) | — | normal_operation_supported |

These are **controlled academic test cases**, never real operational
records; `run_evaluation/1` never writes them to `prolog/data/cases/`.

## Metrics and how to read them

See `docs/ENGINEERING_VARIABLES.md` for exact formulas. With ~14 fixtures,
precision/recall/F1 are illustrative of reasoning *behaviour* (does the
engine correctly separate single faults, multi-faults, ambiguous evidence,
incomplete data, and conflicting evidence into the right status buckets?),
not a statistically powered benchmark — the evaluation report says this
explicitly (`metrics.small_sample_note`).

## Regression discipline

After any change to a rule in `diagnostic_rules.pl`,
`engineering_thresholds.pl`, or `consistency.pl`, re-run
`swipl -g "run_tests, halt" prolog/tests/test_runner.pl` before considering
the change complete — the `evaluation_suite` test will fail loudly if a
fixture's expected outcome no longer matches the engine's actual behaviour.

## Outstanding verification

SWI-Prolog was not available in the environment this project was built in
(see PROJECT_AUDIT.md), so the Prolog code above has been manually traced
against every fixture's expected outcome (recorded in code comments / this
document) but **has not yet been executed by an interpreter**. Running the
test suite once SWI-Prolog is installed is the next required step before
treating this system as verified.
