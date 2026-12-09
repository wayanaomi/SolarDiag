# Engineering Variables

## Observation keys (form fields → Prolog `key_type/2`)

See `prolog/reasoning/observation_model.pl` for the authoritative list.
Grouped as on the diagnostic form:

**Case information**: `inverter_id`, `topology`, `operating_mode`,
`ambient_temp_c` (°C), `loading_condition`, `irradiance_condition`.

**DC input / DC link**: `vdc` (V), `idc` (A), `pdc` (W), `rated_vdc_v` (V,
optional reference needed only to evaluate DC-link under/over-voltage as a
ratio), `dc_link_ripple_v` (V), `dc_side_connection_status`, `dc_link_alarm`.

**AC output / grid interface**: `vac` (V), `iac` (A), `pac` (W), `qac` (VAr),
`grid_freq_hz` (Hz), `vac_rms` (V), `iac_rms` (A), `grid_sync_status`,
`sync_error_deg` (degrees).

**Switching / gate drivers**: `switching_stage_status`,
`switching_fault_indication`, `gate_driver_status`,
`gate_driver_supply_status`, `switching_asymmetry`, `protection_flags` (list).

**Control / MPPT**: `mppt_tracking_error_pct` (%), `controller_status`,
`modulation_index` (ratio), `pwm_status`, `control_instability`.

**Thermal**: `heatsink_temp_c` (°C), `semiconductor_temp_c` (°C),
`cooling_fan_status`, `ventilation_condition`, `thermal_alarm`,
`electrical_loading_pct` (%).

**Output filter / power quality**: `thd_v_pct` (%), `thd_i_pct` (%),
`output_waveform_condition`, `current_ripple_pct` (%), `modulation_status`.

**Protection / instrumentation**: `relay_status`, `protection_trip_status`,
`alarm_codes` (list), `sensor_validity`, `sensor_disconnection`,
`implausible_measurement`, `redundant_sensor_mismatch`.

## Mathematical formulations implemented

Implemented in `prolog/reasoning/engineering_math.pl` (kept separate from the
logical inference mechanism; the Prolog rule base remains solely responsible
for actual diagnostic conclusions):

| Quantity | Formula | Units |
|---|---|---|
| DC power | `Pdc = Vdc × Idc` | W |
| Apparent power | `S = Vrms × Irms` | VA |
| Power factor | `Pf = Pac / S` | ratio (undefined if S = 0) |
| Conversion efficiency | `η% = Pac / Pdc × 100` | % (undefined if Pdc = 0) |
| Percent deviation | `Pct = (Value − Nominal) / Nominal × 100` | % (undefined if Nominal = 0) |
| Evidence weight | strong = 1.0, moderate = 0.6, weak = 0.3 | dimensionless |

### Evaluation metrics (`engineering_math.pl` + `evaluation.pl`)

| Metric | Formula | Denominator note |
|---|---|---|
| Accuracy | `(TP+TN)/(TP+TN+FP+FN)` | per fault class (micro-aggregated across classes) |
| Precision | `TP/(TP+FP)` | undefined if TP+FP = 0 |
| Recall | `TP/(TP+FN)` | undefined if TP+FN = 0 |
| F1 | `2·P·R/(P+R)` | undefined if precision or recall undefined |
| False-positive rate | `FP/(FP+TN)` | undefined if FP+TN = 0 |
| Case coverage | fraction of fixtures that produced *any* result (no crash) | — |
| Case-level accuracy | fraction of fixtures whose predicted fault set **and** final status both exactly match expectation | strict, documented as such in the API |
| Mean / max reasoning time | wall-clock `get_time/1` delta around `diagnose_case/3` per fixture | milliseconds |
| Explainability rate | fraction of fixtures whose explanation contains at least one observation or symptom | structural completeness, not semantic quality |
| Maintenance-plan validity | fraction of fixtures where every expected supported fault has a matching maintenance recommendation | — |

Multi-label classification is used because a case can have zero, one, or
several expected/actual fault classes simultaneously. Per-class
precision/recall/F1 are reported in addition to micro (pooled TP/FP/FN/TN
across all 11 fault classes) and macro (unweighted mean of per-class
metrics) aggregates — see `docs/TESTING_AND_EVALUATION.md` for how to read
these given the intentionally small controlled fixture set.

### Formulas listed in the assignment but not implemented, and why

Some formulas named in the assignment (e.g. duty ratio, switching-frequency
derived losses, junction-temperature estimation via thermal resistance,
filter impedance) require manufacturer-specific component parameters
(switching frequency set point, thermal resistance Rth(j-c)/Rth(c-s),
filter inductor/capacitor values) that are not collected on the diagnostic
form because they are not reliably known for an arbitrary inverter under
test. Implementing them would require fabricating those parameters, which
violates the engineering-integrity rule. They remain documented here as
future work contingent on equipment-specific datasheet input.
