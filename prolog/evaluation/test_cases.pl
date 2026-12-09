/** <module> Controlled evaluation test fixtures

Predicate dictionary:

  test_case(Id, Category, OperatingContext, ObservationPairs, ExpectedFaults,
             ExpectedStatus, Notes)
      Id               - atom, unique test identifier (e.g. tc_b1_thermal)
      Category         - one of normal, single_fault, multi_fault, ambiguous,
                         incomplete, conflicting, explanation, maintenance
                         (maps to categories A-H of section 12)
      OperatingContext - atom, matches operating_modes:operating_mode/2, or
                         unknown if not specified for the test
      ObservationPairs - Key-Value list, same shape posted to /api/diagnose
      ExpectedFaults   - list of fault_id expected to reach status
                         `supported` or `weakly_supported` ([] for normal
                         operation)
      ExpectedStatus   - expected final_diagnostic_status atom
      Notes            - string describing the rationale for the case

These are explicitly controlled academic test cases, not real operational
records — never written to prolog/data/cases/ and never shown in the
application's case history.
*/

:- module(test_cases, [
    test_case/7
]).

% --- Category A: normal operation -------------------------------------------
test_case(tc_a1_normal, normal, normal_operation,
    [ operating_mode-normal_operation, loading_condition-medium, irradiance_condition-high,
      vdc-700, idc-120, pdc-84000, dc_link_ripple_v-2.0, dc_side_connection_status-connected, dc_link_alarm-inactive,
      vac-400, iac-140, pac-80000, qac-2000, grid_freq_hz-50.0, vac_rms-400, iac_rms-140,
      grid_sync_status-synchronised, sync_error_deg-1.0,
      switching_fault_indication-inactive, switching_asymmetry-absent, protection_flags-[],
      gate_driver_status-ok, gate_driver_supply_status-ok,
      mppt_tracking_error_pct-1.0, controller_status-ok, modulation_index-0.85, pwm_status-ok, control_instability-inactive,
      heatsink_temp_c-55, ambient_temp_c-28, cooling_fan_status-ok, ventilation_condition-clear, thermal_alarm-inactive, electrical_loading_pct-80,
      thd_v_pct-1.5, thd_i_pct-2.0, output_waveform_condition-normal, current_ripple_pct-5.0,
      relay_status-ok, protection_trip_status-not_tripped, alarm_codes-[], sensor_validity-valid,
      sensor_disconnection-inactive, implausible_measurement-inactive, redundant_sensor_mismatch-inactive
    ],
    [], normal_operation_supported,
    "All measurements within documented normal bounds; must yield no fault candidates.").

% --- Category B: isolated single-fault cases --------------------------------
test_case(tc_b1_thermal, single_fault, normal_operation,
    [ operating_mode-normal_operation, loading_condition-high, irradiance_condition-high,
      heatsink_temp_c-96, thermal_alarm-active, cooling_fan_status-fault, ventilation_condition-clear,
      ambient_temp_c-35, electrical_loading_pct-95,
      sensor_validity-valid, sensor_disconnection-inactive, implausible_measurement-inactive
    ],
    [thermal_fault], fault_hypothesis_supported,
    "Heat-sink over-temperature + active thermal alarm + failed cooling fan, no sensor-fault evidence.").

test_case(tc_b2_dc_link, single_fault, normal_operation,
    [ operating_mode-normal_operation, vdc-950, rated_vdc_v-800, dc_link_alarm-active, dc_link_ripple_v-25.0,
      sensor_validity-valid
    ],
    [dc_link_fault], fault_hypothesis_supported,
    "DC-link overvoltage ratio (950/800 = 1.19 > 1.15) exceeded, active DC-link alarm, and excessive ripple.").

test_case(tc_b3_gate_driver, single_fault, normal_operation,
    [ operating_mode-normal_operation, gate_driver_status-fault, gate_driver_supply_status-abnormal,
      switching_fault_indication-inactive
    ],
    [gate_driver_fault], fault_hypothesis_supported,
    "Gate-driver fault and supply abnormality with no independent switching-device evidence.").

test_case(tc_b4_sensor, single_fault, normal_operation,
    [ operating_mode-normal_operation, sensor_validity-invalid, redundant_sensor_mismatch-active,
      sensor_disconnection-active, heatsink_temp_c-60
    ],
    [instrumentation_sensor_fault], fault_hypothesis_supported,
    "Sensor invalidity, disconnection and redundant-sensor mismatch with otherwise normal heat-sink reading.").

test_case(tc_b5_grid_interface, single_fault, normal_operation,
    [ operating_mode-normal_operation, grid_sync_status-lost, sync_error_deg-25.0,
      grid_freq_hz-50.0
    ],
    [grid_interface_fault], fault_hypothesis_supported,
    "Loss of synchronisation and high sync error while grid frequency is nominal (not a declared disturbance).").

% --- Category C: multiple simultaneous faults -------------------------------
test_case(tc_c1_thermal_and_sensor, multi_fault, normal_operation,
    [ operating_mode-normal_operation, heatsink_temp_c-92, thermal_alarm-active, cooling_fan_status-fault,
      sensor_validity-invalid, redundant_sensor_mismatch-active
    ],
    [thermal_fault, instrumentation_sensor_fault], multiple_competing_hypotheses,
    "Thermal evidence co-occurs with an independent sensor-validity fault; both must remain visible, not collapsed into one.").

% --- Category D: ambiguous symptom combinations -----------------------------
test_case(tc_d1_ambiguous_heat, ambiguous, normal_operation,
    [ operating_mode-normal_operation, heatsink_temp_c-88, electrical_loading_pct-98
    ],
    [thermal_fault], inconclusive_diagnosis,
    "Over-temperature alone (no fan/ventilation/alarm evidence) with high loading: competing explanations (cooling degradation vs. legitimate high-load heating) remain weakly supported.").

% --- Category E: incomplete observations ------------------------------------
test_case(tc_e1_incomplete, incomplete, unknown,
    [ vdc-700
    ],
    [], insufficient_observations,
    "Only one measurement supplied; the system must not infer normal operation from near-total absence of data.").

% --- Category F: conflicting observations -----------------------------------
test_case(tc_f1_conflicting_mppt, conflicting, normal_operation,
    [ operating_mode-normal_operation, irradiance_condition-medium,
      mppt_tracking_error_pct-6.0, pdc-400
    ],
    [], conflicting_evidence,
    "MPPT tracking-error evidence would normally support a control/MPPT fault, but it is directly defeated by a concurrently low DC input power reading (not explained by low irradiance), leaving no live hypothesis — the exclusion itself is the reportable finding.").

% --- Category G: explanation generation (reuses a single-fault case) -------
test_case(tc_g1_explanation_trace, explanation, normal_operation,
    [ operating_mode-normal_operation, thd_v_pct-7.5, thd_i_pct-8.0
    ],
    [power_quality_sync_fault], fault_hypothesis_supported,
    "Checks that the explanation facility reports the IEEE 519 threshold rule that fired.").

% --- Category H: corrective maintenance recommendation ----------------------
test_case(tc_h1_maintenance, maintenance, normal_operation,
    [ operating_mode-normal_operation, relay_status-abnormal, protection_trip_status-tripped
    ],
    [protection_relay_fault], fault_hypothesis_supported,
    "Checks that a maintenance recommendation (protection-system testing) is produced for a supported protection-relay fault.").

% --- Defaults/exceptions regression case ------------------------------------
test_case(tc_x1_low_irradiance_default, normal, low_irradiance,
    [ operating_mode-low_irradiance, irradiance_condition-low, pdc-400, mppt_tracking_error_pct-6.0
    ],
    [], normal_operation_supported,
    "Low DC power and elevated MPPT error are expected/suppressed under a declared low-irradiance context.").

test_case(tc_x2_grid_disturbance_default, normal, grid_disturbance,
    [ operating_mode-grid_disturbance, grid_sync_status-lost, grid_freq_hz-48.0
    ],
    [], normal_operation_supported,
    "Loss of sync and frequency deviation are the expected protective response during a declared grid disturbance.").
