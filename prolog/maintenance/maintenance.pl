/** <module> Corrective maintenance planner

Predicate dictionary:

  maintenance_action(FaultId, ActionId, Action, Reason, Inspection,
                      Verification, Safety, Escalation)
      Static engineering knowledge connecting a fault hypothesis to an
      advisory corrective-maintenance recommendation. Never a command to
      equipment — every action is phrased as an inspection/verification
      step for qualified personnel (section 9 / section 5E of the master
      prompt).

  recommend_maintenance(+Analyses, -Recommendations)
      Analyses - list of candidate_result/6 from consistency.pl
      Recommendations - one entry per candidate whose Status is `supported`
      or `weakly_supported` (never for `excluded` or `insufficient_evidence`
      candidates — no action is recommended without supporting evidence).
*/

:- module(maintenance, [
    maintenance_action/8,
    recommend_maintenance/2
]).

:- use_module('../knowledge/fault_taxonomy').

maintenance_action(dc_link_fault, dc_link_inspection,
    "DC-link and capacitor-bank inspection",
    "DC-link voltage/ripple or alarm evidence indicates possible DC-side or DC-link degradation.",
    "Visually inspect DC-link capacitors for bulging, leakage or discolouration; check DC contactor/isolator contacts and wiring terminations.",
    "Measure DC-link voltage and ripple with the inverter isolated and de-energised per lock-out/tag-out procedure; compare against manufacturer datasheet limits.",
    "De-energise and discharge the DC link before physical inspection; DC-link capacitors can retain lethal voltage after isolation — follow manufacturer discharge time and verify with a meter before contact.",
    "If capacitor degradation is confirmed, escalate to equipment manufacturer or qualified service technician for replacement assessment.").

maintenance_action(switching_fault, switching_device_test,
    "Semiconductor switching-device testing",
    "Switching-fault indication or asymmetry evidence suggests possible IGBT/MOSFET module degradation.",
    "Inspect switching module for thermal discolouration, visible damage, or loose bus-bar connections.",
    "Qualified personnel to perform an off-line continuity/saturation-voltage test on the switching module following manufacturer test procedure.",
    "Isolate and lock out before accessing the power stage; semiconductor modules sit directly on energised DC/AC bus-bars.",
    "If a failed device is confirmed, escalate to the manufacturer or an authorised service partner — do not substitute devices without manufacturer-approved part numbers.").

maintenance_action(gate_driver_fault, gate_driver_inspection,
    "Gate-driver circuit inspection",
    "Gate-driver fault or supply-abnormality evidence indicates possible gate-drive circuit degradation.",
    "Inspect gate-driver board for visible damage, check isolated supply rails and gate-driver status indicators.",
    "Qualified personnel to verify gate-driver supply voltages and gate signal integrity with the power stage isolated.",
    "Gate-driver circuits are part of the energised power stage; follow full lock-out/tag-out before opening the enclosure.",
    "If the gate-driver board itself is implicated, escalate to the manufacturer for a board-level replacement/repair assessment.").

maintenance_action(control_mppt_fault, controller_mppt_verification,
    "Controller and MPPT verification",
    "MPPT tracking error or controller fault/instability evidence indicates possible control-loop degradation, outside what low irradiance alone would explain.",
    "Review controller event/alarm log and compare commanded vs measured operating point across recent operating history.",
    "Qualified personnel to verify controller firmware version and configuration against manufacturer commissioning records; re-run MPPT self-test if supported.",
    "Control-loop verification can typically be performed without de-energising the DC/AC power stage, but follow manufacturer procedure for any parameter changes.",
    "If instability persists after verification, escalate to the manufacturer for firmware/controller-level investigation.").

maintenance_action(thermal_fault, cooling_system_inspection,
    "Cooling-system inspection and maintenance",
    "Thermal alarm, elevated heat-sink temperature, or cooling-fan/ventilation evidence indicates possible thermal-management degradation.",
    "Inspect heat-sink fins and air filters for dust/debris, verify cooling-fan rotation and inlet/outlet vents are unobstructed.",
    "Qualified personnel to measure actual airflow/fan current against manufacturer specification and confirm ambient enclosure temperature.",
    "Rotating fan parts and hot heat-sink surfaces present mechanical and burn hazards; allow cool-down and follow lock-out procedure before servicing.",
    "If cooling capacity remains inadequate after cleaning/fan verification, escalate to the manufacturer regarding thermal design margin for the installed loading.").

maintenance_action(output_filter_fault, output_filter_inspection,
    "Output filter inspection",
    "Distorted output waveform or excessive current ripple/THD evidence indicates possible output-filter degradation.",
    "Inspect filter inductors/capacitors for visible damage, loose connections or discolouration.",
    "Qualified personnel to measure filter component values/impedance off-line and compare to manufacturer datasheet.",
    "De-energise and isolate before accessing filter components, which may retain stored energy.",
    "If a filter component is confirmed out of specification, escalate to the manufacturer for a replacement part.").

maintenance_action(modulation_pwm_fault, pwm_controller_check,
    "Modulation/PWM stage verification",
    "PWM fault flag or abnormal modulation index indicates possible modulation-stage malfunction.",
    "Review controller modulation-stage diagnostics and compare commanded modulation index to expected operating point.",
    "Qualified personnel to verify PWM carrier/reference signals with an oscilloscope if available, following manufacturer test points.",
    "Follow manufacturer procedure for accessing control boards near the energised power stage.",
    "If the PWM stage itself is implicated, escalate to the manufacturer for control-board level investigation.").

maintenance_action(grid_interface_fault, grid_interface_check,
    "Grid-interface and synchronisation check",
    "Loss of synchronisation or elevated synchronisation error evidence (outside a declared grid disturbance) indicates possible grid-interface malfunction.",
    "Inspect grid-side terminals, voltage/frequency sensing wiring, and synchronisation relay settings.",
    "Qualified personnel to verify synchronisation relay configuration against the site interconnection agreement and utility requirements.",
    "Grid-side terminals remain energised from the utility side even when the inverter is isolated — treat as live until proven otherwise with a rated meter.",
    "If grid-code settings or utility supply quality are implicated, escalate to the distribution network operator / utility as appropriate.").

maintenance_action(protection_relay_fault, protection_system_test,
    "Protection-system testing",
    "Abnormal relay status or trip evidence inconsistent with the observed electrical condition indicates possible protection-system malfunction.",
    "Inspect protection relay wiring, trip coil and auxiliary contacts for visible issues.",
    "Qualified personnel to perform a secondary injection test of the protection relay per manufacturer/utility test procedure.",
    "Protection testing involves energised control circuits; follow site electrical safety procedures and manufacturer test guidance.",
    "If the protection relay fails secondary injection testing, escalate for relay replacement/recalibration before returning to service.").

maintenance_action(power_quality_sync_fault, power_quality_assessment,
    "Power-quality assessment",
    "Elevated voltage/current THD or synchronisation error evidence indicates a power-quality concern distinct from a hard equipment fault.",
    "Review recent power-quality trend data if available and check for other loads/sources on the same point of common coupling.",
    "Qualified personnel to perform a point-of-common-coupling power-quality measurement per IEEE 519 methodology.",
    "Power-quality measurement equipment should be rated for the installation; follow standard electrical safety practice when connecting instrumentation.",
    "If THD remains outside IEEE 519 guidance after inverter-side checks, escalate to the utility/DNO for point-of-common-coupling investigation.").

maintenance_action(instrumentation_sensor_fault, sensor_inspection_calibration,
    "Sensor inspection and calibration",
    "Sensor invalidity, disconnection, implausible-measurement, or redundant-sensor-mismatch evidence indicates a possible measurement-chain fault.",
    "Inspect sensor wiring/connectors for damage or looseness; compare against any redundant/backup sensor reading.",
    "Qualified personnel to verify sensor calibration against a reference instrument per manufacturer procedure.",
    "Follow standard electrical safety practice when accessing sensor wiring that may share terminals with live circuits.",
    "If calibration cannot be restored, escalate for sensor replacement before relying on that measurement for protection decisions.").

%% recommend_maintenance(+Analyses, -Recommendations) is det.
recommend_maintenance(Analyses, Recommendations) :-
    findall(Rec,
        ( member(candidate_result(FaultId, Status, Confidence, Supporting, _, _), Analyses),
          ( Status == supported ; Status == weakly_supported ),
          maintenance_action(FaultId, ActionId, Action, Reason, Inspection, Verification, Safety, Escalation),
          fault(FaultId, FaultName, _, _),
          findall(_{symptom_id: SymptomId, strength: Strength},
              member(SymptomId-Strength, Supporting),
              SupportingOut),
          Rec = _{
              fault_id: FaultId, fault_name: FaultName, action_id: ActionId,
              status_basis: Status, confidence: Confidence,
              action: Action, reason: Reason,
              supporting_evidence: SupportingOut,
              inspection: Inspection, verification: Verification,
              safety_precautions: Safety, escalation: Escalation,
              advisory_notice: "Advisory only. Qualified personnel must verify findings and follow manufacturer procedures and applicable electrical safety requirements before any maintenance action."
          }
        ),
        Recommendations).
