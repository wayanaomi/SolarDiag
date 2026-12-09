# User Guide

## 1. Install prerequisites
- Node.js ≥ 18 and npm
- SWI-Prolog ≥ 9.x — see README.md "Installing SWI-Prolog"

## 2. Start the Prolog reasoning service
```bash
cd prolog
swipl server.pl
```
Leave this terminal running. Confirm it started correctly:
```bash
curl http://localhost:8085/api/health
```

## 3. Start the frontend
```bash
cd frontend
npm install
npm run dev
```
Open <http://localhost:3000>.

## 4. Submit a diagnosis
1. Click **New Diagnosis** (sidebar or dashboard button).
2. Fill in whatever measurements you actually have. Every field is
   optional — leave a field blank if the value is unavailable; do not guess
   or enter a placeholder number. Select the **Operating mode** that applies
   (startup, normal operation, low irradiance, grid disturbance, etc.) so
   the reasoning engine can apply the correct defaults/exceptions.
3. Click **Run diagnosis**. You are taken to the **Diagnostic Results**
   page for the generated case id.

## 5. Read the results
- **Overall status badge** at the top: one of Normal operation supported,
  Fault hypothesis supported, Multiple competing hypotheses, Inconclusive
  diagnosis, Conflicting evidence, or Insufficient observations.
- **Fault findings**: each candidate fault shows its status, a confidence
  weight (a reasoning aid, not a probability of physical truth), the
  symptoms that support it (with strength), any contradicting observations,
  and any additional evidence that would help confirm or rule it out.
- **Corrective maintenance recommendations**: shown only for
  supported/weakly-supported faults, each with inspection, verification,
  safety precautions and escalation guidance. All advisory.
- **Explanation / reasoning trace** (expand the card): data-quality
  findings, every identified symptom with its description and evidence
  (including the exact threshold rule, source and limitation when a
  numeric threshold fired), context exceptions applied, excluded hypotheses
  and why, missing measurements, and recommended additional checks.
- Use **Print / export report** to generate a printable version containing
  only the real case data and reasoning results.

## 6. Inspect the knowledge base
Go to **Knowledge Base** to see the actual components, fault taxonomy,
symptoms, engineering thresholds (with source and limitation), fault↔symptom
evidence rules, and operating modes the engine uses — this is live data from
`GET /api/knowledge`, not static documentation text.

## 7. Run the evaluation suite
Go to **Evaluation & Testing** and click **Run evaluation suite**. This
executes the controlled academic fixtures in
`prolog/evaluation/test_cases.pl` through the real inference engine and
shows per-fault-class precision/recall, aggregate metrics, mean/max
reasoning time, and a case-by-case pass/fail table. Nothing is shown until
you click the button — there is no pre-populated result.

## 8. Diagnostic history
**Diagnostic History** lists only genuine cases you have submitted via
**New Diagnosis**. If you have not submitted any, it shows an explicit empty
state rather than sample data.

## Known limitations
See the "Known limitations" section of the root `README.md`.
