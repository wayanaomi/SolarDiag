# Rule Provenance

Every engineering threshold used by the reasoning engine is declared in
`prolog/knowledge/engineering_thresholds.pl` as a 9-ary `threshold/9` fact
carrying its own source and limitation — this file summarises them and
records the two-tier confidence policy (section 6.B of the master prompt).

## Confidence tiers

- **`standard`** — backed by a cited public engineering standard, applied
  generically because the standard's band is genuinely topology-independent
  for the stated context.
- **`assumption`** — a documented engineering convention / design rule of
  thumb that could not be sourced to a specific public standard for every
  topology. These are explicitly flagged in the API and UI and are weighted
  the same as any other threshold-based symptom but their explanation always
  carries the `limitation` text verbatim so a user is told to confirm
  against equipment-specific documentation before treating the result as
  decisive.

## Thresholds and their sources

| Threshold id | Measurement | Rule | Confidence | Source |
|---|---|---|---|---|
| `dc_link_ripple_limit` | `dc_link_ripple_v` | > 20 V | assumption | IEC 62477-1 general ripple guidance, converted to an indicative absolute-volt screening value |
| `dc_link_undervoltage` | `vdc` / `rated_vdc_v` ratio | < 0.85 | assumption | Common industrial VSI design convention (controllable modulation index floor) |
| `dc_link_overvoltage` | `vdc` / `rated_vdc_v` ratio | > 1.15 | assumption | Common industrial VSI design convention (capacitor/semiconductor overvoltage stress) |
| `heatsink_overtemp` | `heatsink_temp_c` | > 85 °C | assumption | Common industrial cooling design practice; **not** manufacturer-verified |
| `grid_freq_band_50hz` | `grid_freq_hz` | outside 49.5–50.5 Hz | standard | IEC 61727 / IEEE 1547-2018 style nominal band |
| `grid_freq_band_60hz` | `grid_freq_hz` | outside 59.3–60.5 Hz | standard | IEEE 1547-2018 default Category II band (reference only, not auto-applied) |
| `thd_v_limit` | `thd_v_pct` | > 5% | standard | IEEE 519-2014 Table 1 |
| `thd_i_limit` | `thd_i_pct` | > 5% | standard | IEEE 519-2014 Table 2 (general bracket; exact value depends on Isc/IL ratio) |
| `sync_error_limit` | `sync_error_deg` | > 10° | assumption | Common synchronising-relay practice |
| `mppt_error_limit` | `mppt_tracking_error_pct` | > 3% | assumption | Common P&O/INC steady-state tracking-error benchmark; only applied outside `low_irradiance` |
| `modulation_index_low` / `_high` | `modulation_index` | < 0.3 / > 1.0 | assumption | Standard two-level VSI modulation theory |
| `current_ripple_limit` | `current_ripple_pct` | > 15% | assumption | Common output-filter design target |

## Fault-evidence rule provenance

`prolog/reasoning/diagnostic_rules.pl` encodes which symptoms support, defeat,
or are expected for each fault, based on standard power-electronics fault
diagnosis reasoning (e.g. a confirmed sensor-validity fault defeats a thermal
or switching hypothesis resting on the same reading; a confirmed
low-DC-power reading — not explained by low irradiance — defeats a
control/MPPT fault hypothesis because the controller cannot track a
power-point that genuinely is not there). These are documented engineering
judgements, not derived from a specific numbered standard; they are recorded
here for transparency and are open to refinement with additional supervisor
or literature input.
