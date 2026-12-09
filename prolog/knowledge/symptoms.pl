/** <module> Symptom definitions

Predicate dictionary:

  symptom_def(SymptomId, Description, RelatedMeasurements)
      RelatedMeasurements - list of observation keys (see docs/ENGINEERING_VARIABLES.md)
      that are examined to decide whether the symptom is present.

Symptoms are intermediate conclusions derived from raw observations and
thresholds (see reasoning/symptom_derivation.pl). They sit between raw
measurements and fault hypotheses, and are what the explanation facility
reports as "identified symptoms".
*/

:- module(symptoms, [
    symptom_def/3
]).

symptom_def(dc_link_overvoltage,        "DC-link voltage above the documented upper bound for the stated topology.", [vdc]).
symptom_def(dc_link_undervoltage,       "DC-link voltage below the documented lower bound for the stated topology.", [vdc]).
symptom_def(dc_link_ripple_excessive,   "DC-link ripple voltage exceeds the documented limit.", [dc_link_ripple_v, vdc]).
symptom_def(dc_link_alarm_active,      "Inverter-reported DC-link/capacitor alarm is active.", [dc_link_alarm]).
symptom_def(dc_side_disconnected,       "DC-side connection status reports an open/disconnected condition.", [dc_side_connection_status]).
symptom_def(low_dc_power,               "DC input power is low relative to the stated loading/irradiance context.", [pdc, loading_condition, irradiance_condition]).

symptom_def(switching_fault_flag,       "Inverter-reported switching-device fault indication is active.", [switching_fault_indication]).
symptom_def(switching_asymmetry_present, "Switching asymmetry between phases/legs has been observed.", [switching_asymmetry]).
symptom_def(protection_flag_active,     "A semiconductor-stage protection flag is active.", [protection_flags]).

symptom_def(gate_driver_fault_flag,     "Gate-driver status reports a fault condition.", [gate_driver_status]).
symptom_def(gate_driver_supply_abnormal, "Gate-driver supply condition is reported abnormal.", [gate_driver_supply_status]).

symptom_def(mppt_tracking_error_high,   "MPPT tracking error exceeds the documented limit.", [mppt_tracking_error_pct]).
symptom_def(controller_fault_flag,      "Controller status reports a fault/abnormal condition.", [controller_status]).
symptom_def(control_instability_present, "Control-loop instability has been indicated.", [control_instability]).

symptom_def(thermal_alarm_active,       "Thermal alarm status is active.", [thermal_alarm]).
symptom_def(heatsink_overtemperature,   "Heat-sink temperature exceeds the documented (assumption-flagged) limit.", [heatsink_temp_c]).
symptom_def(cooling_fan_fault,          "Cooling fan status reports a fault/stopped condition.", [cooling_fan_status]).
symptom_def(ventilation_restricted,     "Ventilation condition reports restriction/blockage.", [ventilation_condition]).

symptom_def(thd_v_excessive,            "Voltage THD exceeds the IEEE 519 guidance limit.", [thd_v_pct]).
symptom_def(thd_i_excessive,            "Current THD exceeds the IEEE 519 guidance limit.", [thd_i_pct]).
symptom_def(current_ripple_excessive,   "Output current ripple exceeds the documented limit.", [current_ripple_pct]).
symptom_def(waveform_distorted,         "Output waveform condition is reported distorted/abnormal.", [output_waveform_condition]).

symptom_def(pwm_fault_flag,             "PWM status reports a fault condition.", [pwm_status]).
symptom_def(modulation_index_abnormal,  "Modulation index is outside the documented normal band.", [modulation_index]).

symptom_def(grid_sync_loss,             "Grid synchronisation status reports loss of synchronisation.", [grid_sync_status]).
symptom_def(grid_frequency_deviation,   "Grid frequency is outside the IEEE 1547 nominal band.", [grid_freq_hz]).
symptom_def(sync_error_high,            "Phase/synchronisation error exceeds the documented limit.", [sync_error_deg]).

symptom_def(protection_trip_active,     "Protection trip status reports the inverter has tripped.", [protection_trip_status]).
symptom_def(relay_status_abnormal,      "Protection relay status is reported abnormal.", [relay_status]).
symptom_def(alarm_code_present,         "One or more inverter alarm codes are present.", [alarm_codes]).

symptom_def(sensor_invalid,             "A sensor validity flag reports an invalid reading.", [sensor_validity]).
symptom_def(sensor_disconnected,        "A sensor disconnection flag is active.", [sensor_disconnection]).
symptom_def(measurement_implausible,    "A measurement has been flagged implausible (e.g. out of physical range).", [implausible_measurement]).
symptom_def(redundant_sensor_mismatch,  "Redundant sensors disagree beyond the documented tolerance.", [redundant_sensor_mismatch]).
