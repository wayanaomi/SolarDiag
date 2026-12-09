/** <module> Operating modes, contextual defaults and exceptions

Predicate dictionary:

  operating_mode(Mode, Description)
      Mode - atom, one of the recognised operating contexts.

  mode_default(Mode, Assumption)
      Describes the default assumption that holds *unless* contradicted by
      an exception. Implements the "defaults and exceptions" reasoning
      requirement (section 7D of the master prompt).

  mode_suppresses(Mode, SymptomId, Reason)
      An exception: while operating in Mode, the given symptom must not be
      treated as fault evidence, because it is an expected transient
      consequence of that mode. Reasoning code in defaults_exceptions.pl
      consults this before accepting a symptom as evidence.
*/

:- module(operating_modes, [
    operating_mode/2,
    mode_default/2,
    mode_suppresses/3
]).

operating_mode(startup,              "Inverter is energising and has not yet reached steady-state operation.").
operating_mode(normal_operation,     "Steady-state grid-connected operation under stable irradiance.").
operating_mode(shutdown,             "Inverter is de-energising in a controlled manner.").
operating_mode(low_irradiance,       "PV array irradiance is low (e.g. dawn/dusk/cloud cover); reduced power is expected.").
operating_mode(grid_disturbance,     "Utility grid voltage/frequency is outside normal steady-state bounds.").
operating_mode(overload_derating,    "Inverter is intentionally reducing output due to thermal or rated-power limits.").
operating_mode(maintenance_isolation, "Inverter is isolated for maintenance; output and protection behaviour is intentionally abnormal.").
operating_mode(standby,              "Inverter is energised but not exporting power (e.g. waiting for grid conditions to clear).").

% Default assumption: unless the operating context says otherwise, assume
% steady grid-connected operation is the expected baseline against which
% symptoms are evaluated.
mode_default(normal_operation, "Steady-state behaviour and standard engineering thresholds apply without modification.").

% Exceptions that override the default during specific operating contexts.
mode_suppresses(startup, transient_overcurrent,
    "Inrush/soft-start current transients are expected while energising and do not indicate a switching fault.").
mode_suppresses(startup, transient_voltage_deviation,
    "DC/AC voltages have not yet settled during the startup ramp.").
mode_suppresses(shutdown, transient_undervoltage,
    "Voltages fall as the controller ramps down output; this is expected, not a fault.").
mode_suppresses(low_irradiance, low_dc_power,
    "Low DC power is explained by low irradiance, not necessarily an MPPT or DC-input fault.").
mode_suppresses(low_irradiance, mppt_tracking_error_high,
    "MPPT error can be noisy at very low irradiance because the P-V curve is shallow; treat as weak evidence only.").
mode_suppresses(grid_disturbance, grid_sync_loss,
    "Loss of synchronisation during a genuine grid disturbance is the correct protective response, not an inverter fault.").
mode_suppresses(grid_disturbance, grid_frequency_deviation,
    "Frequency deviation originates from the grid, not the inverter, during a declared grid disturbance.").
mode_suppresses(overload_derating, thermal_alarm_active,
    "Intentional derating can accompany elevated temperature without indicating a cooling-system fault, provided derating is confirmed by the controller status.").
mode_suppresses(maintenance_isolation, protection_trip_active,
    "A trip during a declared maintenance isolation is expected switching behaviour, not evidence of a protection-system fault.").
