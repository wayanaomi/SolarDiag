/** <module> Prolog unit/regression test suite (library(plunit))

Run with:
  swipl -g "run_tests, halt" prolog/tests/test_runner.pl
or from an interactive top-level:
  ?- [tests/test_runner].
  ?- run_tests.

Covers: syntax/load sanity, deductive symptom derivation, abductive
candidate generation, consistency-based exclusion, defaults/exceptions,
explanation structure, maintenance recommendations, and a full regression
run of every fixture in prolog/evaluation/test_cases.pl.
*/

:- module(test_runner, []).

:- use_module(library(plunit)).
:- use_module('../main').
:- use_module('../reasoning/observation_model').
:- use_module('../reasoning/symptom_derivation').
:- use_module('../reasoning/abductive_reasoning').
:- use_module('../reasoning/defaults_exceptions').
:- use_module('../reasoning/consistency').
:- use_module('../evaluation/evaluation').

:- begin_tests(observation_model).

test(unknown_field_is_unknown) :-
    normalize_observations([vdc-700], ObsList, _Findings),
    get_obs(ObsList, heatsink_temp_c, unknown, unknown).

test(invalid_value_is_excluded_not_normal) :-
    normalize_observations([heatsink_temp_c-'not-a-number'], ObsList, Findings),
    get_obs(ObsList, heatsink_temp_c, invalid, _),
    memberchk(finding(heatsink_temp_c, invalid, _), Findings).

:- end_tests(observation_model).

:- begin_tests(symptom_derivation).

test(heatsink_overtemperature_present) :-
    normalize_observations([heatsink_temp_c-96], ObsList, _),
    derive_symptoms(ObsList, Symptoms),
    memberchk(symptom(heatsink_overtemperature, present, _), Symptoms).

test(heatsink_normal_absent) :-
    normalize_observations([heatsink_temp_c-55], ObsList, _),
    derive_symptoms(ObsList, Symptoms),
    memberchk(symptom(heatsink_overtemperature, absent, _), Symptoms).

test(invalid_observation_never_counts_as_normal) :-
    normalize_observations([heatsink_temp_c-'bad'], ObsList, _),
    derive_symptoms(ObsList, Symptoms),
    memberchk(symptom(heatsink_overtemperature, unknown, _), Symptoms).

:- end_tests(symptom_derivation).

:- begin_tests(abduction_and_consistency).

test(thermal_candidate_abduced) :-
    normalize_observations([heatsink_temp_c-96, thermal_alarm-active], ObsList, _),
    derive_symptoms(ObsList, Symptoms),
    abduce_candidates(Symptoms, Candidates),
    memberchk(thermal_fault, Candidates).

test(contradictory_evidence_excludes_candidate) :-
    normalize_observations([irradiance_condition-medium, mppt_tracking_error_pct-6.0, pdc-400], ObsList, _),
    derive_symptoms(ObsList, Symptoms),
    abduce_candidates(Symptoms, Candidates),
    evaluate_candidates(Candidates, Symptoms, Analyses),
    memberchk(candidate_result(control_mppt_fault, excluded, _, _, Contradictory, _), Analyses),
    Contradictory \== [].

:- end_tests(abduction_and_consistency).

:- begin_tests(defaults_and_exceptions).

test(low_irradiance_suppresses_low_dc_power) :-
    normalize_observations([irradiance_condition-low, pdc-200], ObsList, _),
    derive_symptoms(ObsList, Symptoms),
    apply_context(low_irradiance, Symptoms, Effective, Notes),
    memberchk(symptom(low_dc_power, context_explained, _), Effective),
    memberchk(note(low_dc_power, _), Notes).

test(normal_mode_does_not_suppress) :-
    normalize_observations([irradiance_condition-medium, pdc-200], ObsList, _),
    derive_symptoms(ObsList, Symptoms),
    apply_context(normal_operation, Symptoms, Effective, _),
    memberchk(symptom(low_dc_power, present, _), Effective).

:- end_tests(defaults_and_exceptions).

:- begin_tests(end_to_end).

test(diagnose_normal_case_yields_no_candidates) :-
    diagnose_case(unit_test_normal, [heatsink_temp_c-55, thermal_alarm-inactive], Result),
    get_dict(explanation, Result, Expl),
    get_dict(candidate_faults, Expl, []).

test(diagnose_thermal_case_yields_supported_fault_and_maintenance) :-
    diagnose_case(unit_test_thermal,
        [heatsink_temp_c-96, thermal_alarm-active, cooling_fan_status-fault], Result),
    get_dict(explanation, Result, Expl),
    get_dict(candidate_faults, Expl, Candidates),
    member(C, Candidates), get_dict(fault_id, C, thermal_fault), get_dict(status, C, supported),
    get_dict(maintenance_recommendations, Result, Recs),
    member(R, Recs), get_dict(fault_id, R, thermal_fault).

:- end_tests(end_to_end).

:- begin_tests(evaluation_suite).

test(all_controlled_fixtures_pass, [true(Passed =:= Total)]) :-
    run_evaluation(Report),
    get_dict(passed_cases, Report, Passed),
    get_dict(total_cases, Report, Total).

:- end_tests(evaluation_suite).
