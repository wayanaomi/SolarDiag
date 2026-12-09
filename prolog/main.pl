/** <module> SolarDiag main inference orchestration

This is the single entry point the HTTP API (server.pl) calls into. It wires
together the full reasoning chain required by the master prompt:

  observations -> validation -> deductive symptom derivation ->
  defaults/exceptions -> abductive candidate generation ->
  consistency-based scoring -> explanation -> maintenance recommendations

Predicate dictionary:

  diagnose_case(+CaseId, +RawPairs, -ResultDict)
      RawPairs - list of Key-Value pairs taken from the posted JSON body
      ResultDict - SWI dict with keys: case_id, explanation, maintenance_recommendations

  validate_only(+RawPairs, -ValidationDict)
      Runs just the observation-normalisation stage; used by /api/validate.

  knowledge_base_dict(-Dict)
      Serialises the static knowledge base for the knowledge-base explorer.
*/

:- module(main, [
    diagnose_case/3,
    validate_only/2,
    knowledge_base_dict/1
]).

:- use_module('reasoning/observation_model').
:- use_module('reasoning/symptom_derivation').
:- use_module('reasoning/abductive_reasoning').
:- use_module('reasoning/defaults_exceptions').
:- use_module('reasoning/consistency').
:- use_module('reasoning/explanations').
:- use_module('maintenance/maintenance').
:- use_module('knowledge/components').
:- use_module('knowledge/operating_modes').
:- use_module('knowledge/fault_taxonomy').
:- use_module('knowledge/symptoms').
:- use_module('knowledge/engineering_thresholds').
:- use_module('reasoning/diagnostic_rules').

diagnose_case(CaseId, RawPairs, ResultDict) :-
    normalize_observations(RawPairs, ObsList, Findings),
    get_obs(ObsList, operating_mode, OmStatus, OmValue),
    ( OmStatus == present -> OperatingMode = OmValue ; OperatingMode = unknown ),
    derive_symptoms(ObsList, RawSymptoms),
    apply_context(OperatingMode, RawSymptoms, EffectiveSymptoms, SuppressionNotes),
    abduce_candidates(EffectiveSymptoms, Candidates),
    evaluate_candidates(Candidates, EffectiveSymptoms, Analyses),
    decide_status(Candidates, Analyses, ObsList, Status),
    build_explanation(CaseId, OperatingMode, ObsList, Findings, EffectiveSymptoms, SuppressionNotes, Analyses, Status, ExplDict),
    recommend_maintenance(Analyses, Recommendations),
    get_time(Now),
    format_time(string(Ts), "%Y-%m-%dT%H:%M:%S%z", Now),
    ResultDict = _{
        case_id: CaseId,
        generated_at: Ts,
        explanation: ExplDict,
        maintenance_recommendations: Recommendations
    }.

validate_only(RawPairs, ValidationDict) :-
    normalize_observations(RawPairs, ObsList, Findings),
    findall(_{key: K, status: St},
        member(obs(K, St, _), ObsList),
        ObsOut),
    findall(_{key: K, type: T, message: M}, member(finding(K, T, M), Findings), FindOut),
    ( findall(f, member(finding(_, invalid, _), Findings), Invalids), Invalids == [] -> Valid = true ; Valid = false ),
    ValidationDict = _{valid: Valid, observations: ObsOut, findings: FindOut}.

knowledge_base_dict(Dict) :-
    findall(_{id: Id, name: Name, description: Desc},
        subsystem(Id, Name, Desc), Subsystems),
    findall(_{id: Id, name: Name, subsystem: Sub, description: Desc},
        component(Id, Name, Sub, Desc), Components),
    findall(_{id: Id, name: Name, subsystem: Sub, description: Desc},
        fault(Id, Name, Sub, Desc), Faults),
    findall(_{id: Id, description: Desc, related_measurements: Keys},
        symptom_def(Id, Desc, Keys), Symptoms),
    findall(_{id: Id, measurement: Key, comparator: CmpStr, value: ValStr, unit: Unit,
              context: Context, source: Source, limitation: Limitation, confidence: Confidence},
        ( threshold(Id, Key, Cmp, Val, Unit, Context, Source, Limitation, Confidence),
          term_string(Cmp, CmpStr), term_string(Val, ValStr) ),
        Thresholds),
    findall(_{fault_id: F, symptom_id: S, strength: Str},
        fault_evidence(F, S, Str), Evidence),
    findall(_{mode: M, description: Desc}, operating_mode(M, Desc), Modes),
    Dict = _{
        subsystems: Subsystems,
        components: Components,
        faults: Faults,
        symptoms: Symptoms,
        thresholds: Thresholds,
        fault_evidence_rules: Evidence,
        operating_modes: Modes
    }.
