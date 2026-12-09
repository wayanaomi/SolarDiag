/** <module> Explanation facility

Assembles the full reasoning trace required by section 8 of the master
prompt into a single SWI-Prolog dict, ready to be serialised as JSON by
server.pl. Every field here is derived directly from the actual reasoning
terms produced by symptom_derivation.pl, abductive_reasoning.pl,
defaults_exceptions.pl and consistency.pl — nothing here is a canned string.

Predicate dictionary:

  build_explanation(+CaseId, +OperatingMode, +ObsList, +Findings,
                     +EffectiveSymptoms, +SuppressionNotes, +Analyses,
                     -ExplanationDict)
*/

:- module(explanations, [
    build_explanation/9,
    decide_status/4
]).

:- use_module('../knowledge/symptoms').
:- use_module('../knowledge/fault_taxonomy').

build_explanation(CaseId, OperatingMode, ObsList, Findings, EffectiveSymptoms, SuppressionNotes, Analyses, Status, ExplDict) :-
    observations_received(ObsList, ObsReceived),
    quality_findings(Findings, QualityOut),
    identified_symptoms(EffectiveSymptoms, SymptomsOut),
    rules_activated(EffectiveSymptoms, RulesOut),
    candidate_faults(Analyses, CandidatesOut),
    excluded_hypotheses(Analyses, ExcludedOut),
    missing_measurements(Findings, MissingOut),
    suppression_out(SuppressionNotes, SuppressionOut),
    recommended_checks(Analyses, Findings, Checks),
    ExplDict = _{
        case_id: CaseId,
        operating_mode: OperatingMode,
        observations_received: ObsReceived,
        data_quality_findings: QualityOut,
        identified_symptoms: SymptomsOut,
        context_exceptions_applied: SuppressionOut,
        rules_activated: RulesOut,
        candidate_faults: CandidatesOut,
        excluded_hypotheses: ExcludedOut,
        missing_measurements: MissingOut,
        final_diagnostic_status: Status,
        recommended_additional_checks: Checks
    }.

observations_received(ObsList, Out) :-
    findall(_{key: K, status: St, value: V},
        ( member(obs(K, St, Value), ObsList), to_json_value(Value, V) ),
        Out).

to_json_value(unknown, "unknown") :- !.
to_json_value(V, V) :- (number(V) ; string(V)), !.
to_json_value(V, S) :- atom(V), !, atom_string(V, S).
to_json_value(V, V).

quality_findings(Findings, Out) :-
    findall(_{key: K, type: T, message: M},
        member(finding(K, T, M), Findings),
        Out).

identified_symptoms(Symptoms, Out) :-
    findall(_{symptom_id: S, description: Desc, status: Status, evidence: EvOut},
        ( member(symptom(S, Status, Evidence), Symptoms),
          Status \== unknown,
          symptom_def(S, Desc, _),
          evidence_json(Evidence, EvOut)
        ),
        Out).

evidence_json(none, _{}) :- !.
evidence_json(evidence(Key, Value, invalid_observation), _{key: Key, value: V, note: "Observation failed validation and was excluded"}) :-
    to_json_value(Value, V), !.
evidence_json(evidence(Key, Value, within_bounds(ThresholdId)), _{key: Key, value: V, note: "Within documented bounds", threshold: ThresholdId}) :-
    to_json_value(Value, V), !.
evidence_json(evidence(Key, Value, status_rule(Key, Triggers)), _{key: Key, value: V, note: "Status-based rule", trigger_values: Triggers}) :-
    to_json_value(Value, V), !.
evidence_json(evidence(Key, Value, explained_by_low_irradiance), _{key: Key, value: V, note: "Explained by declared low-irradiance operating context"}) :-
    to_json_value(Value, V), !.
evidence_json(evidence(Key, Value, rule(ThresholdId, Cmp, Thr, Unit, Context, Source, Limitation, Confidence)),
    _{key: Key, value: V, threshold_id: ThresholdId, comparator: CmpStr, threshold_value: ThrStr, unit: Unit,
      applicable_context: Context, source: Source, limitation: Limitation, confidence: Confidence}) :-
    to_json_value(Value, V),
    term_string(Cmp, CmpStr),
    term_string(Thr, ThrStr), !.
evidence_json(evidence(Key, Value, requires(OtherKey)), _{key: Key, value: V, note: "Cannot be evaluated without an additional case field", requires_field: OtherKey}) :-
    to_json_value(Value, V), !.
evidence_json(_, _{note: "No further evidence detail available"}).

rules_activated(Symptoms, Out) :-
    findall(_{symptom_id: S, threshold_id: ThresholdId, confidence: Confidence},
        ( member(symptom(S, present, evidence(_, _, rule(ThresholdId, _, _, _, _, _, _, Confidence))), Symptoms) ),
        Out).

candidate_faults(Analyses, Out) :-
    findall(CandDict,
        ( member(candidate_result(FaultId, Status, Confidence, Supporting, Contradictory, Missing), Analyses),
          fault(FaultId, Name, Subsystem, Desc),
          findall(_{symptom_id: Sid, strength: Str}, member(Sid-Str, Supporting), SupOut),
          CandDict = _{
              fault_id: FaultId, name: Name, subsystem: Subsystem, description: Desc,
              status: Status, confidence: Confidence,
              supporting_observations: SupOut,
              contradictory_observations: Contradictory,
              additional_evidence_required: Missing
          }
        ),
        Out).

excluded_hypotheses(Analyses, Out) :-
    findall(_{fault_id: FaultId, reason: "Contradicted by observed evidence", contradicted_by: Contradictory},
        member(candidate_result(FaultId, excluded, _, _, Contradictory, _), Analyses),
        Out).

missing_measurements(Findings, Out) :-
    findall(_{key: K, message: M},
        member(finding(K, missing, M), Findings),
        Out).

suppression_out(Notes, Out) :-
    findall(_{symptom_id: S, reason: R}, member(note(S, R), Notes), Out).

%% decide_status(+Candidates, +Analyses, +ObsList, -Status) is det.
%  Candidates - the raw abduced fault-id list (before consistency scoring);
%  used only to decide between "genuinely normal" and "not enough data".
%  "Live" candidates are those with status supported or weakly_supported;
%  "excluded" candidates are reported in excluded_hypotheses regardless.
decide_status([], [], ObsList, 'insufficient_observations') :-
    findall(K, member(obs(K, present, _), ObsList), Present),
    length(Present, N), N < 3, !.
decide_status([], [], _, 'normal_operation_supported') :- !.
decide_status(_, Analyses, _, 'conflicting_evidence') :-
    live_candidates(Analyses, []),
    member(candidate_result(_, excluded, _, _, _, _), Analyses), !.
decide_status(_, Analyses, _, 'multiple_competing_hypotheses') :-
    live_candidates(Analyses, Live),
    length(Live, N), N >= 2, !.
decide_status(_, Analyses, _, 'fault_hypothesis_supported') :-
    member(candidate_result(_, supported, _, _, _, _), Analyses), !.
decide_status(_, Analyses, _, 'inconclusive_diagnosis') :-
    member(candidate_result(_, weakly_supported, _, _, _, _), Analyses), !.

live_candidates(Analyses, Live) :-
    include([candidate_result(_, St, _, _, _, _)]>>(St == supported ; St == weakly_supported), Analyses, Live).


recommended_checks(Analyses, Findings, Checks) :-
    findall(Msg,
        ( member(candidate_result(FaultId, Status, _, _, _, Missing), Analyses),
          Status \== excluded, Missing \== [],
          fault(FaultId, Name, _, _),
          format(string(Msg), "To confirm or rule out ~w, obtain: ~w", [Name, Missing])
        ),
        Checks0),
    findall(Msg2,
        ( member(finding(K, missing, _), Findings),
          format(string(Msg2), "Measurement '~w' was not supplied and may be relevant to this case", [K])
        ),
        Checks1),
    append(Checks0, Checks1, Checks).
