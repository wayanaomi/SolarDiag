/** <module> Fault taxonomy

Predicate dictionary:

  fault(FaultId, Name, SubsystemId, Description)
      The 12 fault families from the master prompt (11 fault categories +
      normal_operation), each tied to the subsystem it primarily affects.
*/

:- module(fault_taxonomy, [
    fault/4
]).

fault(dc_link_fault,            "DC Input / DC-Link Fault",            dc_input,
    "Abnormal DC-side or DC-link behaviour: excessive ripple, undervoltage/overvoltage, disconnection or capacitor-related alarm.").
fault(switching_fault,          "Semiconductor Switching Fault",       power_stage,
    "Evidence of IGBT/MOSFET switching-device malfunction (fault indication, asymmetry, protection flags).").
fault(gate_driver_fault,        "Gate-Driver Fault",                   power_stage,
    "Gate-driver status or supply abnormality affecting reliable switching of the power semiconductors.").
fault(control_mppt_fault,       "Control / MPPT Fault",                control,
    "Controller instability or abnormal MPPT tracking error not explained by low irradiance.").
fault(thermal_fault,            "Thermal / Cooling Fault",             thermal,
    "Elevated heat-sink/semiconductor temperature associated with cooling-system or ventilation degradation.").
fault(output_filter_fault,      "Output-Filter Fault",                 output_filter,
    "Abnormal output waveform, current ripple or filter-related degradation.").
fault(modulation_pwm_fault,     "Modulation / PWM Fault",              control,
    "PWM status or modulation-index abnormality indicating a modulation-stage problem.").
fault(grid_interface_fault,     "Grid-Interface Fault",                grid_interface,
    "Grid synchronisation or phase-error evidence not attributable to a declared grid disturbance.").
fault(protection_relay_fault,   "Protection / Relay Fault",            protection,
    "Protection system (relay/trip logic) behaving inconsistently with the observed electrical condition.").
fault(power_quality_sync_fault, "Power-Quality / Synchronisation Abnormality", grid_interface,
    "Elevated THD or synchronisation error indicating a power-quality problem distinct from a hard grid-interface fault.").
fault(instrumentation_sensor_fault, "Instrumentation / Sensor Fault",  protection,
    "Sensor invalidity, disconnection or implausible/redundant-sensor mismatch indicating a measurement-chain fault.").
fault(normal_operation,         "Normal Operation",                    none,
    "No fault hypothesis is supported by current evidence; observed values are within documented operating bounds for the stated context.").
