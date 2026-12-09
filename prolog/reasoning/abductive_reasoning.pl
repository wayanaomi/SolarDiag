/** <module> Abductive reasoning — candidate fault generation

Predicate dictionary:

  abduce_candidates(+Symptoms, -Candidates)
      Symptoms   - list of symptom(SymptomId, Status, Evidence) from
                   symptom_derivation:derive_symptoms/2
      Candidates - list of FaultId such that at least one present symptom is
                   fault_evidence(FaultId, SymptomId, _). Multiple competing
                   hypotheses are deliberately preserved here; no ranking or
                   pruning happens until consistency.pl and
                   defaults_exceptions.pl have run.

This implements classic abductive diagnosis: given an observed effect
(symptom), hypothesise every known cause (fault) that could produce it,
without yet committing to one explanation.
*/

:- module(abductive_reasoning, [
    abduce_candidates/2
]).

:- use_module(diagnostic_rules).

abduce_candidates(Symptoms, Candidates) :-
    findall(F,
        ( member(symptom(S, present, _), Symptoms),
          fault_evidence(F, S, _)
        ),
        Fs),
    sort(Fs, Candidates).
