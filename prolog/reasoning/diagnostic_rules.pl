/** <module> Deductive fault-evidence rules

Predicate dictionary:

  fault_evidence(FaultId, SymptomId, Strength)
      Strength in {strong, moderate, weak} - how decisively the presence of
      SymptomId supports FaultId. This is the deductive rule base: "if
      SymptomId is present (and not suppressed by context), it counts as
      Strength evidence for FaultId".

  fault_defeater(FaultId, SymptomId)
      If SymptomId is present, it actively contradicts/excludes FaultId
      (e.g. a confirmed sensor fault defeats a thermal fault that rests
      solely on the same sensor's reading).

  expected_evidence(FaultId, SymptomId)
      Symptoms that would reasonably be expected if FaultId were true.
      Used by consistency.pl to report "missing evidence" even when no
      contradiction exists yet.
*/

:- module(diagnostic_rules, [
    fault_evidence/3,
    fault_defeater/2,
    expected_evidence/2
]).

% --- DC input / DC-link fault -------------------------------------------------
fault_evidence(dc_link_fault, dc_link_alarm_active, strong).
fault_evidence(dc_link_fault, dc_link_overvoltage, strong).
fault_evidence(dc_link_fault, dc_link_undervoltage, strong).
fault_evidence(dc_link_fault, dc_link_ripple_excessive, moderate).
fault_evidence(dc_link_fault, dc_side_disconnected, moderate).
fault_defeater(dc_link_fault, sensor_invalid).
expected_evidence(dc_link_fault, dc_link_ripple_excessive).

% --- Semiconductor switching fault --------------------------------------------
fault_evidence(switching_fault, switching_fault_flag, strong).
fault_evidence(switching_fault, protection_flag_active, moderate).
fault_evidence(switching_fault, switching_asymmetry_present, moderate).
fault_defeater(switching_fault, sensor_invalid).
expected_evidence(switching_fault, switching_asymmetry_present).

% --- Gate-driver fault ---------------------------------------------------------
fault_evidence(gate_driver_fault, gate_driver_fault_flag, strong).
fault_evidence(gate_driver_fault, gate_driver_supply_abnormal, strong).
fault_evidence(gate_driver_fault, switching_fault_flag, weak).
expected_evidence(gate_driver_fault, switching_asymmetry_present).

% --- Control / MPPT fault ------------------------------------------------------
fault_evidence(control_mppt_fault, mppt_tracking_error_high, strong).
fault_evidence(control_mppt_fault, controller_fault_flag, strong).
fault_evidence(control_mppt_fault, control_instability_present, moderate).
fault_defeater(control_mppt_fault, low_dc_power).
expected_evidence(control_mppt_fault, control_instability_present).

% --- Thermal / cooling fault ----------------------------------------------------
fault_evidence(thermal_fault, thermal_alarm_active, strong).
fault_evidence(thermal_fault, heatsink_overtemperature, strong).
fault_evidence(thermal_fault, cooling_fan_fault, strong).
fault_evidence(thermal_fault, ventilation_restricted, moderate).
fault_defeater(thermal_fault, sensor_invalid).
fault_defeater(thermal_fault, measurement_implausible).
expected_evidence(thermal_fault, cooling_fan_fault).
expected_evidence(thermal_fault, ventilation_restricted).

% --- Output-filter fault ---------------------------------------------------------
fault_evidence(output_filter_fault, waveform_distorted, strong).
fault_evidence(output_filter_fault, current_ripple_excessive, moderate).
expected_evidence(output_filter_fault, current_ripple_excessive).

% --- Modulation / PWM fault --------------------------------------------------------
fault_evidence(modulation_pwm_fault, pwm_fault_flag, strong).
fault_evidence(modulation_pwm_fault, modulation_index_abnormal, moderate).
expected_evidence(modulation_pwm_fault, waveform_distorted).

% --- Grid-interface fault ------------------------------------------------------------
fault_evidence(grid_interface_fault, grid_sync_loss, strong).
fault_evidence(grid_interface_fault, sync_error_high, moderate).
fault_defeater(grid_interface_fault, grid_frequency_deviation). % handled separately if grid_disturbance context
expected_evidence(grid_interface_fault, sync_error_high).

% --- Protection / relay fault -----------------------------------------------------------
fault_evidence(protection_relay_fault, relay_status_abnormal, strong).
fault_evidence(protection_relay_fault, protection_trip_active, moderate).
fault_evidence(protection_relay_fault, alarm_code_present, weak).
expected_evidence(protection_relay_fault, relay_status_abnormal).

% --- Power-quality / synchronisation abnormality --------------------------------------
fault_evidence(power_quality_sync_fault, thd_v_excessive, strong).
fault_evidence(power_quality_sync_fault, thd_i_excessive, strong).
fault_evidence(power_quality_sync_fault, grid_frequency_deviation, moderate).
expected_evidence(power_quality_sync_fault, thd_v_excessive).
expected_evidence(power_quality_sync_fault, thd_i_excessive).

% --- Instrumentation / sensor fault -----------------------------------------------------
fault_evidence(instrumentation_sensor_fault, sensor_invalid, strong).
fault_evidence(instrumentation_sensor_fault, sensor_disconnected, strong).
fault_evidence(instrumentation_sensor_fault, measurement_implausible, moderate).
fault_evidence(instrumentation_sensor_fault, redundant_sensor_mismatch, strong).
expected_evidence(instrumentation_sensor_fault, redundant_sensor_mismatch).
