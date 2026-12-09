# System Architecture

## Overview

```mermaid
flowchart LR
  subgraph Frontend [Next.js frontend (presentation only)]
    A[New Diagnosis form] -->|POST /api/diagnose| B[Prolog HTTP API]
    C[Results / Knowledge Base / Evaluation pages] -->|GET/POST| B
  end

  subgraph Backend [SWI-Prolog reasoning service]
    B --> D[main.pl: diagnose_case/3]
    D --> E[observation_model.pl: validate/normalise]
    E --> F[symptom_derivation.pl: deductive rules]
    F --> G[defaults_exceptions.pl: operating-context]
    G --> H[abductive_reasoning.pl: candidate faults]
    H --> I[consistency.pl: supporting/contradictory/excluded]
    I --> J[explanations.pl: full reasoning trace]
    I --> K[maintenance.pl: advisory recommendations]
    J & K --> L[(prolog/data/cases/*.json)]
  end
```

## Two-process design

1. **Frontend (`frontend/`)** — Next.js App Router application. Every page
   that shows data fetches it from the Prolog HTTP API at request time
   (`export const dynamic = "force-dynamic"` on data-backed pages). The
   frontend never computes a diagnosis, threshold comparison, or maintenance
   recommendation itself — it only renders what Prolog returns.
2. **Reasoning backend (`prolog/`)** — a single SWI-Prolog process
   (`swipl server.pl`) exposing a JSON HTTP API via
   `library(http/thread_httpd)`. All domain logic lives here.

No database, message queue, or additional service is introduced, per the
"keep the system simple" requirement.

## Request lifecycle (POST /api/diagnose)

1. `server.pl` reads the JSON body (`http_read_json_dict/2`), extracts or
   generates a `case_id`, and flattens the body into `Key-Value` pairs
   (`observations_pairs/3`).
2. `main:diagnose_case/3` is called with the pairs:
   - `observation_model:normalize_observations/3` classifies every known
     field as `present`, `unknown`, or `invalid` (never guesses).
   - `symptom_derivation:derive_symptoms/2` deductively derives up to 30
     intermediate symptom conclusions from observations + documented
     thresholds (SLD resolution over Horn clauses).
   - `defaults_exceptions:apply_context/4` applies the declared operating
     mode's exceptions (e.g. startup transients, low irradiance, grid
     disturbance), downgrading context-explained symptoms so they are shown
     but excluded from further scoring.
   - `abductive_reasoning:abduce_candidates/2` abduces every fault whose
     evidence rule matches at least one present symptom — multiple competing
     hypotheses are preserved, not collapsed.
   - `consistency:evaluate_candidates/3` computes supporting evidence,
     contradicting (defeater) evidence, missing expected evidence, a
     weighted-evidence confidence score, and a status
     (`supported`/`weakly_supported`/`excluded`/`insufficient_evidence`) per
     candidate.
   - `explanations:decide_status/4` derives the overall
     `final_diagnostic_status` from the set of "live" (supported or
     weakly-supported) candidates and any excluded ones.
   - `explanations:build_explanation/9` assembles the full JSON-serialisable
     reasoning trace.
   - `maintenance:recommend_maintenance/2` attaches advisory recommendations
     for every live fault.
3. `server.pl` persists the result as `prolog/data/cases/<case_id>.json`
   (only for genuine `/api/diagnose` submissions — evaluation fixtures are
   never persisted here) and returns it as the HTTP response.

## Why this architecture is "explainable"

Every output field in the explanation is produced by actually walking the
Prolog terms created during reasoning (`evidence(Key, Value, Rule)` terms,
`candidate_result/6` terms) — there is no separate "write a nice message"
step disconnected from the logic. If a threshold rule fires, its id,
comparator, value, unit, context, source and limitation are read directly
from the `threshold/9` fact that fired.
