/** <module> Defaults and exceptions

Predicate dictionary:

  apply_context(+OperatingMode, +Symptoms, -EffectiveSymptoms, -SuppressionNotes)
      Starts from the default assumption (normal_operation thresholds apply)
      and applies any mode_suppresses/3 exceptions that hold for the given
      OperatingMode. A suppressed symptom is downgraded from `present` to
      `context_explained` (never silently dropped — the explanation facility
      still reports it, but it is excluded from abduction/consistency scoring).
*/

:- module(defaults_exceptions, [
    apply_context/4
]).

:- use_module('../knowledge/operating_modes').

apply_context(OperatingMode, Symptoms, EffectiveSymptoms, SuppressionNotes) :-
    ( OperatingMode == unknown -> Mode = normal_operation ; Mode = OperatingMode ),
    findall(
        note(SymptomId, Reason),
        ( member(symptom(SymptomId, present, _), Symptoms),
          mode_suppresses(Mode, SymptomId, Reason)
        ),
        SuppressionNotes
    ),
    maplist(apply_one(SuppressionNotes), Symptoms, EffectiveSymptoms).

apply_one(Notes, symptom(Id, present, Ev), symptom(Id, context_explained, Ev)) :-
    memberchk(note(Id, _), Notes), !.
apply_one(_, S, S).
