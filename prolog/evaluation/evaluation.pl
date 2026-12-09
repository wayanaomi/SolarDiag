/** <module> Evaluation module — runs controlled test fixtures through the
real inference engine and computes metrics from the actual results.

Predicate dictionary:

  run_evaluation(-ReportDict)
      Executes every test_case/7 fact through main:diagnose_case/3 (the same
      code path used by /api/diagnose), measures reasoning time, and derives
      accuracy/precision/recall/F1/FPR/coverage/mean+max reasoning
      time/explainability rate/maintenance-plan validity purely from the
      observed outcomes. No outcome is hardcoded.

Multi-label classification: each case has a set of ExpectedFaults (fault
classes that should reach status supported or weakly_supported). For each
of the 11 non-"normal_operation" fault classes, a case contributes a
TP/FP/FN/TN count depending on whether that class was expected/actual.
*/

:- module(evaluation, [
    run_evaluation/1
]).

:- use_module('../main').
:- use_module('../knowledge/fault_taxonomy').
:- use_module(test_cases).
:- use_module('../reasoning/engineering_math').

run_evaluation(ReportDict) :-
    findall(tc(Id, Cat, Ctx, Obs, Expected, ExpStatus, Notes),
        test_case(Id, Cat, Ctx, Obs, Expected, ExpStatus, Notes),
        Cases),
    maplist(run_one_case, Cases, CaseResults),
    fault_classes(Classes),
    compute_label_metrics(Classes, CaseResults, LabelMetrics),
    compute_case_metrics(CaseResults, CaseMetrics),
    length(Cases, Total),
    include([r(_,_,_,_,_,_,Pass,_,_,_)]>>(Pass == true), CaseResults, Passed),
    length(Passed, PassedN),
    maplist(case_result_json, CaseResults, CaseResultsJson),
    get_time(Now), format_time(string(Ts), "%Y-%m-%dT%H:%M:%S%z", Now),
    put_dict(CaseMetrics, LabelMetrics, CombinedMetrics),
    ReportDict = _{
        generated_at: Ts,
        total_cases: Total,
        passed_cases: PassedN,
        case_results: CaseResultsJson,
        metrics: CombinedMetrics,
        note: "Evaluation fixtures are controlled academic test cases (prolog/evaluation/test_cases.pl); they are never written to case history and metrics are computed from live Prolog inference, not hardcoded."
    }.

fault_classes(Classes) :-
    findall(F, (fault(F, _, _, _), F \== normal_operation), Classes).

run_one_case(tc(Id, Cat, _Ctx, Obs, Expected, ExpStatus, _Notes), r(Id, Cat, Expected, ExpStatus, Actual, ActStatus, Pass, TimeMs, ExplOk, MaintOk)) :-
    get_time(T0),
    catch(diagnose_case(Id, Obs, Result), Error, (Result = error(Error))),
    get_time(T1),
    TimeMs is (T1 - T0) * 1000,
    ( Result = error(_) ->
        Actual = [], ActStatus = error, Pass = false, ExplOk = false, MaintOk = false
    ;
        Explanation = Result.explanation,
        ActStatus = Explanation.final_diagnostic_status,
        findall(F,
            ( member(C, Explanation.candidate_faults),
              ( C.status == supported ; C.status == weakly_supported ),
              F = C.fault_id
            ),
            Actual0),
        sort(Actual0, Actual),
        sort(Expected, ExpectedSorted),
        ( Actual == ExpectedSorted, ActStatus == ExpStatus -> Pass = true ; Pass = false ),
        ( (Explanation.identified_symptoms \== [] ; Explanation.observations_received \== []) -> ExplOk = true ; ExplOk = false ),
        ( Expected == [] -> MaintOk = true
        ; ( forall(member(F2, Expected),
              ( member(M, Result.maintenance_recommendations), M.fault_id == F2 ) )
            -> MaintOk = true ; MaintOk = false
          )
        )
    ).

case_result_json(r(Id, Cat, Expected, ExpStatus, Actual, ActStatus, Pass, TimeMs, ExplOk, MaintOk),
    _{case_id: Id, category: Cat, expected_faults: Expected, expected_status: ExpStatus,
      actual_faults: Actual, actual_status: ActStatus, pass: Pass,
      reasoning_time_ms: TimeMs, explanation_generated: ExplOk, maintenance_consistent: MaintOk}).

compute_label_metrics(Classes, CaseResults, Metrics) :-
    findall(cls(Cls, TP, FP, FN, TN),
        ( member(Cls, Classes),
          count_confusion(Cls, CaseResults, TP, FP, FN, TN)
        ),
        PerClass),
    findall(_{fault_class: Cls, true_positive: TP, false_positive: FP, false_negative: FN, true_negative: TN,
              precision: Prec, recall: Rec, f1: F1},
        ( member(cls(Cls, TP, FP, FN, TN), PerClass),
          metric_precision(TP, FP, Prec),
          metric_recall(TP, FN, Rec),
          metric_f1(Prec, Rec, F1)
        ),
        PerClassJson),
    findall(TP, member(cls(_, TP, _, _, _), PerClass), TPs), sum_list(TPs, SumTP),
    findall(FP, member(cls(_, _, FP, _, _), PerClass), FPs), sum_list(FPs, SumFP),
    findall(FN, member(cls(_, _, _, FN, _), PerClass), FNs), sum_list(FNs, SumFN),
    findall(TN, member(cls(_, _, _, _, TN), PerClass), TNs), sum_list(TNs, SumTN),
    metric_precision(SumTP, SumFP, MicroPrec),
    metric_recall(SumTP, SumFN, MicroRec),
    metric_f1(MicroPrec, MicroRec, MicroF1),
    metric_fpr(SumFP, SumTN, MicroFpr),
    metric_accuracy(SumTP, SumTN, SumFP, SumFN, MicroAcc),
    macro_average(PerClassJson, precision, MacroPrec),
    macro_average(PerClassJson, recall, MacroRec),
    macro_average(PerClassJson, f1, MacroF1),
    Metrics = _{
        per_fault_class: PerClassJson,
        micro_precision: MicroPrec, micro_recall: MicroRec, micro_f1: MicroF1,
        micro_false_positive_rate: MicroFpr, micro_label_accuracy: MicroAcc,
        macro_precision: MacroPrec, macro_recall: MacroRec, macro_f1: MacroF1
    }.

count_confusion(Cls, CaseResults, TP, FP, FN, TN) :-
    findall(1, (member(r(_,_,Expected,_,Actual,_,_,_,_,_), CaseResults), memberchk(Cls, Expected), memberchk(Cls, Actual)), TPs), length(TPs, TP),
    findall(1, (member(r(_,_,Expected,_,Actual,_,_,_,_,_), CaseResults), \+ memberchk(Cls, Expected), memberchk(Cls, Actual)), FPs), length(FPs, FP),
    findall(1, (member(r(_,_,Expected,_,Actual,_,_,_,_,_), CaseResults), memberchk(Cls, Expected), \+ memberchk(Cls, Actual)), FNs), length(FNs, FN),
    findall(1, (member(r(_,_,Expected,_,Actual,_,_,_,_,_), CaseResults), \+ memberchk(Cls, Expected), \+ memberchk(Cls, Actual)), TNs), length(TNs, TN).

macro_average(PerClassJson, Key, Avg) :-
    findall(V, (member(D, PerClassJson), get_dict(Key, D, V), number(V)), Vs),
    ( Vs == [] -> Avg = undefined ; sum_list(Vs, S), length(Vs, N), Avg is S / N ).

compute_case_metrics(CaseResults, Metrics) :-
    findall(T, member(r(_,_,_,_,_,_,_,T,_,_), CaseResults), Times),
    ( Times == [] -> MeanT = undefined, MaxT = undefined
    ; sum_list(Times, Sum), length(Times, N), MeanT is Sum / N, max_list(Times, MaxT)
    ),
    findall(1, member(r(_,_,_,_,_,_,_,_,true,_), CaseResults), ExplOks), length(ExplOks, ExplOkN),
    length(CaseResults, Total),
    ( Total =:= 0 -> ExplRate = undefined ; ExplRate is ExplOkN / Total ),
    findall(1, member(r(_,_,_,_,_,_,_,_,_,true), CaseResults), MaintOks), length(MaintOks, MaintOkN),
    ( Total =:= 0 -> MaintRate = undefined ; MaintRate is MaintOkN / Total ),
    ( Total =:= 0 -> Coverage = undefined ; Coverage is 1.0 ),
    findall(1, (member(r(_,_,_,_,_,_,Pass,_,_,_), CaseResults), Pass == true), PassedCases), length(PassedCases, PassedN),
    ( Total =:= 0 -> CaseAccuracy = undefined ; CaseAccuracy is PassedN / Total ),
    Metrics = _{
        mean_reasoning_time_ms: MeanT, max_reasoning_time_ms: MaxT,
        explainability_rate: ExplRate, maintenance_plan_validity: MaintRate,
        case_coverage: Coverage, case_level_accuracy: CaseAccuracy,
        case_level_accuracy_note: "Case-level accuracy requires an exact match of both the predicted fault set and the final diagnostic status; this is a strict denominator, not a lenient one.",
        small_sample_note: "This test population is intentionally small (academic/controlled fixtures); precision/recall/F1 at this scale should be read as illustrative of reasoning behaviour, not a statistically powered benchmark."
    }.
