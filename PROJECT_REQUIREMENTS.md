# Project Requirements — SolarDiag Expert System

## 1. Source documents status

The master development prompt refers to two source PDFs:

1. `DEVELOPMENT OF AN EXPLAINABLE PROLOG-BASED EXPERT SYSTEM FOR INDUSTRIAL SOLAR
   PHOTOVOLTAIC INVERTER FAULT DIAGNOSIS AND CORRECTIVE MAINTENANCE PLANNING.pdf`
2. `MSc_KRR_Mini_Project_13_Industrial_Solar_PV_Inverter_Fault_Diagnosis_Framework.pdf`

**Neither file was present in the workspace** (the workspace contained only a `.github/`
folder prior to this project being built). A full file-system search (`**/*.pdf`) found no
PDF anywhere in the workspace. Rather than halt implementation, the very detailed
master development prompt supplied by the user — which already enumerates the fault
taxonomy, observation model, module list, reasoning requirements, API surface, evaluation
protocol and acceptance criteria in full — is treated as the **primary and sole requirements
specification** for this build. If the original PDFs are later added to the workspace, they
should be reconciled against this document and any deltas recorded here.

## 2. Requirement → Feature mapping

| # | Requirement (from master prompt) | Implementing feature |
|---|---|---|
| A | No demo/fabricated data | No seed data anywhere; dashboard/history show empty states until real cases exist; evaluation fixtures are explicitly labelled `academic_test_case`, kept in `prolog/evaluation/test_cases.pl`, never merged into case history |
| B | Engineering integrity of thresholds | `prolog/knowledge/engineering_thresholds.pl` — every threshold carries measurement name, value, unit, applicable context, source/rationale and documented limitation; thresholds without a defensible standard are marked `assumption` and the reasoning layer surfaces a "requires equipment-specific confirmation" flag instead of asserting a fault |
| C | Genuine Prolog reasoning (not JS/TS/Python/ML) | All inference (`prolog/reasoning/*.pl`) runs in SWI-Prolog; Next.js is presentation-only and calls the Prolog HTTP API for every diagnostic decision |
| D | Simplicity — monolith + one Prolog service | Two processes only: Next.js app (frontend/) and SWI-Prolog HTTP server (prolog/server.pl). No DB, no queues, no auth system |
| E | Safety — advisory only | UI and API never issue equipment commands; every result and maintenance action is labelled advisory with a qualified-personnel verification notice |
| 1 | Dashboard | `frontend` dashboard route — zero/empty states unless genuine cases recorded in `data/cases/` |
| 2 | New Diagnostic Case form | `frontend` diagnosis form, sectioned A–H per spec, collapsible sections, unit labels, "unknown" vs blank distinction |
| 3 | Prolog knowledge base | `prolog/knowledge/*.pl` (components, operating modes, fault taxonomy, symptoms, thresholds) |
| 4 | Inference engine (deductive/abductive/consistency/defaults/SLD) | `prolog/reasoning/*.pl` |
| 5 | Explanation facility | `prolog/reasoning/explanations.pl` + Explanation Trace UI |
| 6 | Maintenance planner | `prolog/maintenance/maintenance.pl` + Maintenance Recommendations UI |
| 7 | Diagnostic results page | `frontend` results route |
| 8 | Knowledge base explorer | `frontend` knowledge-base route + `/api/knowledge` |
| 9 | Evaluation & testing module | `prolog/evaluation/*.pl` + `/api/evaluate` + `frontend` evaluation route |
| 10 | Mathematical/engineering formulas | `prolog/reasoning/engineering_math.pl` (power, THD, RMS, deviations, confidence, metrics) |
| 11 | Backend API | `prolog/server.pl` — `/api/diagnose`, `/api/validate`, `/api/explain`, `/api/maintenance`, `/api/knowledge`, `/api/health`, `/api/evaluate` |
| 12 | Documentation | `docs/*.md`, `README.md` |

## 3. Scope decisions & assumptions (documented, not silent)

- **Topology-agnostic fields**: not every inverter exposes every measurement (e.g. DC-link
  ripple, redundant sensors). All observation fields are optional; absence is represented as
  `unknown`, never coerced to a "normal" value.
- **Thresholds backed by public standards** (IEEE 1547-2018, IEC 62109, IEEE 519-2014) are
  used where genuinely applicable (grid frequency/voltage ride-through bands, THD limits).
  Component-specific numbers that cannot be sourced from a public standard (e.g. an exact
  heat-sink alarm temperature) are explicitly flagged `assumption, requires manufacturer
  datasheet confirmation` and never presented as a confirmed fault on their own.
- **Persistence**: diagnostic case history is persisted as JSON files under
  `prolog/data/cases/` (one file per real submitted case) — transparent, inspectable,
  no database engine. This is populated only by genuine user submissions, never by seed
  scripts.
- **Evaluation fixtures** are a separate, clearly labelled data set
  (`prolog/evaluation/test_cases.pl`) executed live through the same inference engine; their
  results are never copied into case history and the UI labels them "controlled academic
  test case".
