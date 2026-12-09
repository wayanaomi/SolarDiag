/** <module> Engineering and evaluation mathematics

Implements the numeric formulations referenced in section 13 of the master
prompt that are justified by the inputs collected on the diagnostic form.
Kept separate from the logical inference mechanism (diagnostic conclusions
are always produced by the Prolog rule base in the reasoning modules); this module
only supplies derived numeric quantities that the explanation facility and
evaluation module may display or use as additional (non-decisive) evidence.

Predicate dictionary:

  dc_power(Vdc, Idc, Pdc)                     Pdc = Vdc * Idc
  apparent_power(Vrms, Irms, S)               S = Vrms * Irms
  power_factor(Pac, S, Pf)                    Pf = Pac / S
  conversion_efficiency(Pac, Pdc, EtaPct)      Eta = Pac / Pdc * 100
  percent_deviation(Value, Nominal, Pct)       Pct = (Value - Nominal) / Nominal * 100
  evidence_weight(Strength, Weight)            strong=1.0, moderate=0.6, weak=0.3

  metric_accuracy(TP, TN, FP, FN, Acc)
  metric_precision(TP, FP, Prec)
  metric_recall(TP, FN, Rec)
  metric_f1(Prec, Rec, F1)
  metric_fpr(FP, TN, Fpr)

All division-by-zero cases are guarded and return `undefined` rather than
raising/crashing, so the evaluation module can display "undefined (no
negative cases in this run)" instead of fabricating a number.
*/

:- module(engineering_math, [
    dc_power/3,
    apparent_power/3,
    power_factor/3,
    conversion_efficiency/3,
    percent_deviation/3,
    evidence_weight/2,
    metric_accuracy/5,
    metric_precision/3,
    metric_recall/3,
    metric_f1/3,
    metric_fpr/3
]).

dc_power(Vdc, Idc, Pdc) :- Pdc is Vdc * Idc.

apparent_power(Vrms, Irms, S) :- S is Vrms * Irms.

power_factor(_Pac, S, undefined) :- S =:= 0, !.
power_factor(Pac, S, Pf) :- Pf is Pac / S.

conversion_efficiency(_Pac, Pdc, undefined) :- Pdc =:= 0, !.
conversion_efficiency(Pac, Pdc, EtaPct) :- EtaPct is (Pac / Pdc) * 100.

percent_deviation(_Value, Nominal, undefined) :- Nominal =:= 0, !.
percent_deviation(Value, Nominal, Pct) :- Pct is ((Value - Nominal) / Nominal) * 100.

evidence_weight(strong, 1.0).
evidence_weight(moderate, 0.6).
evidence_weight(weak, 0.3).

metric_accuracy(TP, TN, FP, FN, undefined) :- Total is TP+TN+FP+FN, Total =:= 0, !.
metric_accuracy(TP, TN, FP, FN, Acc) :- Total is TP+TN+FP+FN, Acc is (TP+TN)/Total.

metric_precision(TP, FP, undefined) :- TP+FP =:= 0, !.
metric_precision(TP, FP, Prec) :- Prec is TP/(TP+FP).

metric_recall(TP, FN, undefined) :- TP+FN =:= 0, !.
metric_recall(TP, FN, Rec) :- Rec is TP/(TP+FN).

metric_f1(undefined, _, undefined) :- !.
metric_f1(_, undefined, undefined) :- !.
metric_f1(Prec, Rec, undefined) :- Prec+Rec =:= 0, !.
metric_f1(Prec, Rec, F1) :- F1 is 2*(Prec*Rec)/(Prec+Rec).

metric_fpr(FP, TN, undefined) :- FP+TN =:= 0, !.
metric_fpr(FP, TN, Fpr) :- Fpr is FP/(FP+TN).
