/** <module> Consistency-based diagnosis

Predicate dictionary:

  evaluate_candidates(+Candidates, +EffectiveSymptoms, -Analyses)
      Analyses - list of candidate_result(FaultId, Status, Confidence,
                 Supporting, Contradictory, Missing)
      Status       in {supported, weakly_supported, excluded, insufficient_evidence}
      Confidence   - 0.0-1.0 weighted-evidence score (see engineering_math.pl
                     evidence_weight/2 for the weighting scheme); presented to
                     the user as a reasoning aid only, never as a probability
                     of physical ground truth.
      Supporting   - list of symptom_id-Strength pairs that support FaultId
      Contradictory- list of symptom_ids that defeat FaultId
      Missing      - list of symptom_ids expected for FaultId but unknown

Every candidate retains its full supporting/contradictory/missing evidence
list even when excluded, so the explanation facility can state *why* a
hypothesis was ruled out rather than silently dropping it.
*/

:- module(consistency, [
    evaluate_candidates/3
]).

:- use_module(diagnostic_rules).
:- use_module(engineering_math).

evaluate_candidates(Candidates, Symptoms, Analyses) :-
    maplist(evaluate_one(Symptoms), Candidates, Analyses).

evaluate_one(Symptoms, FaultId, candidate_result(FaultId, Status, Confidence, Supporting, Contradictory, Missing)) :-
    findall(SymptomId-Strength,
        ( fault_evidence(FaultId, SymptomId, Strength),
          member(symptom(SymptomId, present, _), Symptoms)
        ),
        Supporting),
    findall(SymptomId,
        ( fault_defeater(FaultId, SymptomId),
          member(symptom(SymptomId, present, _), Symptoms)
        ),
        Contradictory),
    findall(SymptomId,
        ( expected_evidence(FaultId, SymptomId),
          member(symptom(SymptomId, Status0, _), Symptoms),
          Status0 == unknown
        ),
        Missing),
    findall(W, (fault_evidence(FaultId, _, Str), evidence_weight(Str, W)), AllWeights),
    sum_list(AllWeights, TotalWeight),
    findall(W, (member(_-Str, Supporting), evidence_weight(Str, W)), SupWeights),
    sum_list(SupWeights, SupWeight),
    ( TotalWeight =:= 0 -> Confidence0 = 0.0 ; Confidence0 is SupWeight / TotalWeight ),
    ( decisive_contradiction(FaultId, Supporting, Contradictory) ->
        Status = excluded, Confidence is 0.0
    ; Supporting == [] ->
        Status = insufficient_evidence, Confidence = Confidence0
    ; Confidence0 >= 0.6 ->
        Status = supported, Confidence = Confidence0
    ;
        Status = weakly_supported, Confidence = Confidence0
    ).


% A sensor contradiction defeats a thermal hypothesis based only on
% the heat-sink measurement. Independent thermal evidence keeps the
% hypothesis available while preserving the contradiction in the trace.
decisive_contradiction(thermal_fault, Supporting, Contradictory) :-
    Contradictory \== [],
    \+ independent_thermal_support(Supporting).

decisive_contradiction(FaultId, _, Contradictory) :-
    FaultId \== thermal_fault,
    Contradictory \== [].

independent_thermal_support(Supporting) :-
    ( member(thermal_alarm_active-_, Supporting)
    ; member(cooling_fan_fault-_, Supporting)
    ; member(ventilation_restricted-_, Supporting)
    ).
