# SolarDiag Expert System

Explainable Prolog-based expert system for industrial solar photovoltaic (PV)
inverter fault diagnosis and corrective-maintenance planning.

> Advisory diagnostic tool for academic demonstration, research evaluation and
> technical decision support. It never switches equipment on/off, isolates
> circuits, changes inverter parameters, or authorises maintenance work.
> Qualified personnel must verify every finding against manufacturer
> procedures and applicable electrical safety requirements.

## Features

- **Genuine Prolog reasoning** — deductive symptom derivation, abductive
  fault-hypothesis generation, consistency-based evidence checking
  (supporting/contradictory/missing evidence, exclusions) and
  defaults/exceptions for non-standard operating conditions (startup,
  shutdown, low irradiance, grid disturbance, overload derating, maintenance
  isolation), all implemented in SWI-Prolog (`prolog/`).
- **11 documented fault categories** plus a normal-operation outcome: DC
  input/DC-link, semiconductor switching, gate driver, control/MPPT, thermal,
  output filter, modulation/PWM, grid interface, protection/relay,
  power-quality/synchronisation, instrumentation/sensor.
- **Full explanation facility** — every diagnosis shows the observations
  received, data-quality findings, identified symptoms, rules activated,
  candidate faults with supporting/contradictory evidence, excluded
  hypotheses and reasons, missing measurements, final diagnostic status and
  recommended additional checks.
- **Corrective maintenance planner** — advisory recommendations tied to
  supported/weakly-supported fault hypotheses, each with inspection,
  verification, safety precautions and escalation guidance.
- **Knowledge-base explorer** — inspect the actual components, fault
  taxonomy, symptoms, engineering thresholds (with source and documented
  limitations) and rules the engine uses.
- **Controlled evaluation module** — runs a fixed academic test suite live
  through the Prolog engine and computes accuracy/precision/recall/F1/FPR,
  coverage, mean/max reasoning time, explainability rate and
  maintenance-plan validity from the actual results.
- **No fabricated data anywhere.** Dashboard, history and evaluation show
  genuine empty states until real/controlled data exists.

## Technology stack

| Layer | Technology |
|---|---|
| Frontend | Next.js (App Router), React, TypeScript, Tailwind CSS, Lucide React, Recharts |
| Reasoning backend | SWI-Prolog, `library(http/thread_httpd)` + `library(http/http_json)` |
| Communication | Frontend → Prolog HTTP API, JSON in/out |
| Persistence | Plain JSON files per diagnostic case (`prolog/data/cases/`) — no database |

## Project structure

```
frontend/            Next.js application (UI only — no diagnostic logic)
prolog/
  server.pl          HTTP API (endpoints, request/response handling)
  main.pl            Orchestrates the full reasoning chain
  knowledge/          Static knowledge base (components, taxonomy, thresholds, symptoms, operating modes)
  reasoning/          Observation validation, symptom derivation, abduction, consistency, defaults/exceptions, explanations, math
  maintenance/        Maintenance recommendation knowledge
  evaluation/          Controlled test fixtures + metrics computation
  tests/              plunit regression suite
  data/cases/          Genuine persisted diagnostic cases (git-ignored)
docs/                 Architecture, predicate dictionary, API docs, user guide, testing/evaluation docs
PROJECT_REQUIREMENTS.md   Requirements → feature mapping, documented assumptions
PROJECT_AUDIT.md          Environment/tooling audit
```

## Requirements

- Node.js ≥ 18 and npm (frontend)
- **SWI-Prolog ≥ 9.x** (reasoning backend) — **not bundled**, must be
  installed separately (see below)

## Installing SWI-Prolog

**macOS**: download the official `.pkg` installer from
<https://www.swi-prolog.org/download/stable> and install it (double-click, or
`sudo installer -pkg swipl-*.pkg -target /` in a terminal — requires your
admin password). Homebrew (`brew install swi-prolog`) also works if you have
Homebrew installed.

**Linux**: `sudo apt install swi-prolog` (Debian/Ubuntu) or use your
distribution's package, or the SWI-Prolog PPA for the latest version.

**Windows**: download and run the Windows installer from the same download
page.

Verify installation:

```bash
swipl --version
```

## Running the application

### 1. Start the Prolog reasoning service

```bash
cd prolog
swipl server.pl
# or choose a port:
swipl server.pl -- --port=8085
```

You should see `SolarDiag Prolog HTTP server listening at http://localhost:8085/api/health`.
Confirm with:

```bash
curl http://localhost:8085/api/health
```

### 2. Start the frontend

```bash
cd frontend
npm install
cp .env.local.example .env.local   # if not already present; defaults to localhost:8085
npm run dev
```

Open <http://localhost:3000>.

## Running a diagnosis

1. Go to **New Diagnosis**, fill in whatever observations are available
   (every field is optional — leave unknown measurements blank).
2. Submit. The frontend posts the observations to `POST /api/diagnose`; SWI-Prolog
   performs the entire diagnostic reasoning chain and returns a case id with
   a full result.
3. You are redirected to **Diagnostic Results**, showing fault findings,
   maintenance recommendations and an expandable **Explanation / reasoning
   trace** — the actual Prolog reasoning path, not a canned message.

## Running the evaluation suite

Go to **Evaluation & Testing** and click **Run evaluation suite**. This POSTs
to `/api/evaluate`, which executes every fixture in
`prolog/evaluation/test_cases.pl` through the real inference engine
(`main:diagnose_case/3`) and computes metrics from the actual results. Nothing
is shown until you run it — there is no pre-populated chart.

## Running the Prolog test suite directly

```bash
cd prolog
swipl -g "run_tests, halt" tests/test_runner.pl
```

This runs unit tests for observation validation, deductive symptom
derivation, abduction, consistency-based exclusion, defaults/exceptions, and
a full regression pass over every evaluation fixture (asserting the actual
pass count equals the total case count).

## Documentation

- [PROJECT_REQUIREMENTS.md](PROJECT_REQUIREMENTS.md) — requirements → feature mapping, documented scope decisions
- [PROJECT_AUDIT.md](PROJECT_AUDIT.md) — environment/tooling audit
- [docs/SYSTEM_ARCHITECTURE.md](docs/SYSTEM_ARCHITECTURE.md)
- [docs/PROLOG_KNOWLEDGE_BASE.md](docs/PROLOG_KNOWLEDGE_BASE.md)
- [docs/PREDICATE_DICTIONARY.md](docs/PREDICATE_DICTIONARY.md)
- [docs/RULE_PROVENANCE.md](docs/RULE_PROVENANCE.md)
- [docs/ENGINEERING_VARIABLES.md](docs/ENGINEERING_VARIABLES.md)
- [docs/API_DOCUMENTATION.md](docs/API_DOCUMENTATION.md)
- [docs/USER_GUIDE.md](docs/USER_GUIDE.md)
- [docs/TESTING_AND_EVALUATION.md](docs/TESTING_AND_EVALUATION.md)

## Known limitations

- SWI-Prolog could not be installed or executed in the environment this
  project was built in (no Homebrew/package manager, and the official
  distribution requires an admin-privileged installer — see
  PROJECT_AUDIT.md). The Prolog code has been written and manually traced
  against the evaluation fixtures but **has not yet been executed**. Install
  SWI-Prolog and run `swipl -g "run_tests, halt" prolog/tests/test_runner.pl`
  to validate, and report/file any issue found so it can be corrected.
- Engineering thresholds not backed by a public standard are explicitly
  marked `confidence: assumption` in the knowledge base and explanations —
  treat these as screening indicators requiring equipment-specific
  confirmation, not manufacturer-verified limits.
- Grid frequency deviation is evaluated against the 50 Hz nominal band only;
  a 60 Hz band threshold exists in the knowledge base for reference but is
  not auto-selected (no nominal-frequency case field yet).
- Case persistence is flat JSON files, suitable for an academic/demo
  deployment, not for concurrent multi-user production use.
