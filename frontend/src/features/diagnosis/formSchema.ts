// Declarative schema for the New Diagnostic Case form. Field `name` values
// match observation_model.pl key_type/2 exactly so the payload sent to
// /api/diagnose requires no renaming on the backend.

export type FieldDef =
  | { kind: "number"; name: string; label: string; unit?: string; helpText?: string }
  | { kind: "select"; name: string; label: string; options: { value: string; label: string }[]; helpText?: string }
  | { kind: "text"; name: string; label: string; placeholder?: string };

export interface FormSection {
  id: string;
  title: string;
  description: string;
  defaultOpen?: boolean;
  fields: FieldDef[];
}

const yesNo = (yes: string, no: string) => [
  { value: no, label: no.replace(/_/g, " ") },
  { value: yes, label: yes.replace(/_/g, " ") },
];

export const FORM_SECTIONS: FormSection[] = [
  {
    id: "case",
    title: "A. Case information",
    description: "Context the inference engine uses to apply defaults and exceptions.",
    defaultOpen: true,
    fields: [
      { kind: "text", name: "inverter_id", label: "Inverter identification", placeholder: "Optional, e.g. INV-07" },
      { kind: "text", name: "topology", label: "Inverter topology / configuration", placeholder: "Optional, e.g. 2-level string inverter" },
      {
        kind: "select", name: "operating_mode", label: "Operating mode",
        options: [
          { value: "normal_operation", label: "Normal operation" },
          { value: "startup", label: "Startup" },
          { value: "shutdown", label: "Shutdown" },
          { value: "low_irradiance", label: "Low irradiance" },
          { value: "grid_disturbance", label: "Grid disturbance" },
          { value: "overload_derating", label: "Overload derating" },
          { value: "maintenance_isolation", label: "Maintenance isolation" },
          { value: "standby", label: "Standby" },
        ],
        helpText: "Used to apply documented defaults/exceptions (e.g. startup transients are not treated as faults).",
      },
      { kind: "number", name: "ambient_temp_c", label: "Ambient temperature", unit: "°C" },
      {
        kind: "select", name: "loading_condition", label: "Electrical loading condition",
        options: [{ value: "low", label: "Low" }, { value: "medium", label: "Medium" }, { value: "high", label: "High" }],
      },
      {
        kind: "select", name: "irradiance_condition", label: "Irradiance / DC input condition",
        options: [{ value: "low", label: "Low" }, { value: "medium", label: "Medium" }, { value: "high", label: "High" }],
      },
    ],
  },
  {
    id: "dc",
    title: "B. DC input and DC link",
    description: "Measurements from the PV array side and the DC-link capacitor bank.",
    fields: [
      { kind: "number", name: "vdc", label: "DC voltage (Vdc)", unit: "V" },
      { kind: "number", name: "idc", label: "DC current (Idc)", unit: "A" },
      { kind: "number", name: "pdc", label: "DC power (Pdc)", unit: "W" },
      {
        kind: "number", name: "rated_vdc_v", label: "Rated / nameplate DC-link voltage", unit: "V",
        helpText: "Optional. Needed to evaluate DC-link under/over-voltage as a ratio of rated voltage — left unknown otherwise rather than guessed.",
      },
      { kind: "number", name: "dc_link_ripple_v", label: "DC-link voltage ripple", unit: "V" },
      {
        kind: "select", name: "dc_side_connection_status", label: "DC-side connection status",
        options: yesNo("disconnected", "connected"),
      },
      {
        kind: "select", name: "dc_link_alarm", label: "DC-link / capacitor alarm status",
        options: yesNo("active", "inactive"),
      },
    ],
  },
  {
    id: "ac",
    title: "C. AC output and grid interface",
    description: "Measurements at the inverter's AC terminals and grid connection point.",
    fields: [
      { kind: "number", name: "vac", label: "AC voltage (Vac)", unit: "V" },
      { kind: "number", name: "iac", label: "AC current (Iac)", unit: "A" },
      { kind: "number", name: "pac", label: "Active power (Pac)", unit: "W" },
      { kind: "number", name: "qac", label: "Reactive power (Qac)", unit: "VAr" },
      { kind: "number", name: "grid_freq_hz", label: "Grid frequency", unit: "Hz" },
      { kind: "number", name: "vac_rms", label: "RMS voltage", unit: "V" },
      { kind: "number", name: "iac_rms", label: "RMS current", unit: "A" },
      {
        kind: "select", name: "grid_sync_status", label: "Grid synchronisation status",
        options: [{ value: "synchronised", label: "Synchronised" }, { value: "lost", label: "Lost" }],
      },
      { kind: "number", name: "sync_error_deg", label: "Phase / synchronisation error", unit: "degrees" },
    ],
  },
  {
    id: "switching",
    title: "D. Semiconductor switching and gate drivers",
    description: "Switching-stage and gate-driver condition indicators.",
    fields: [
      {
        kind: "select", name: "switching_stage_status", label: "Switching-stage status",
        options: [{ value: "normal", label: "Normal" }, { value: "abnormal", label: "Abnormal" }],
      },
      { kind: "select", name: "switching_fault_indication", label: "Switching-device fault indication", options: yesNo("active", "inactive") },
      { kind: "select", name: "gate_driver_status", label: "Gate-driver status", options: [{ value: "ok", label: "OK" }, { value: "fault", label: "Fault" }] },
      { kind: "select", name: "gate_driver_supply_status", label: "Gate-driver supply condition", options: [{ value: "ok", label: "OK" }, { value: "abnormal", label: "Abnormal" }] },
      { kind: "select", name: "switching_asymmetry", label: "Switching asymmetry", options: [{ value: "absent", label: "Absent" }, { value: "present", label: "Present" }] },
      { kind: "text", name: "protection_flags", label: "Protection flags (comma-separated codes)", placeholder: "e.g. OC1, DESAT2" },
    ],
  },
  {
    id: "control",
    title: "E. Control and MPPT",
    description: "Controller and maximum-power-point-tracking behaviour.",
    fields: [
      { kind: "number", name: "mppt_tracking_error_pct", label: "MPPT tracking error", unit: "%" },
      { kind: "select", name: "controller_status", label: "Controller status", options: [{ value: "ok", label: "OK" }, { value: "fault", label: "Fault" }] },
      { kind: "number", name: "modulation_index", label: "Modulation index", unit: "ratio" },
      { kind: "select", name: "pwm_status", label: "PWM status", options: [{ value: "ok", label: "OK" }, { value: "fault", label: "Fault" }] },
      { kind: "select", name: "control_instability", label: "Control-loop instability indication", options: yesNo("active", "inactive") },
    ],
  },
  {
    id: "thermal",
    title: "F. Thermal management",
    description: "Cooling and temperature indicators.",
    fields: [
      { kind: "number", name: "heatsink_temp_c", label: "Heat-sink temperature", unit: "°C" },
      { kind: "number", name: "semiconductor_temp_c", label: "Semiconductor temperature", unit: "°C" },
      { kind: "select", name: "cooling_fan_status", label: "Cooling fan status", options: [{ value: "ok", label: "OK" }, { value: "fault", label: "Fault" }, { value: "stopped", label: "Stopped" }] },
      { kind: "select", name: "ventilation_condition", label: "Ventilation condition", options: [{ value: "clear", label: "Clear" }, { value: "restricted", label: "Restricted" }, { value: "blocked", label: "Blocked" }] },
      { kind: "select", name: "thermal_alarm", label: "Thermal alarm status", options: yesNo("active", "inactive") },
      { kind: "number", name: "electrical_loading_pct", label: "Electrical loading", unit: "% of rated" },
    ],
  },
  {
    id: "filter",
    title: "G. Output filter and power quality",
    description: "Waveform quality and output-filter indicators.",
    fields: [
      { kind: "number", name: "thd_v_pct", label: "Voltage THD (THDv)", unit: "%" },
      { kind: "number", name: "thd_i_pct", label: "Current THD (THDi)", unit: "%" },
      { kind: "select", name: "output_waveform_condition", label: "Output waveform condition", options: [{ value: "normal", label: "Normal" }, { value: "distorted", label: "Distorted" }] },
      { kind: "number", name: "current_ripple_pct", label: "Output current ripple", unit: "%" },
      { kind: "select", name: "modulation_status", label: "Modulation status", options: [{ value: "normal", label: "Normal" }, { value: "abnormal", label: "Abnormal" }] },
    ],
  },
  {
    id: "protection",
    title: "H. Protection and instrumentation",
    description: "Protection system and sensor-integrity indicators.",
    fields: [
      { kind: "select", name: "relay_status", label: "Protection relay status", options: [{ value: "ok", label: "OK" }, { value: "abnormal", label: "Abnormal" }] },
      { kind: "select", name: "protection_trip_status", label: "Protection trip status", options: [{ value: "not_tripped", label: "Not tripped" }, { value: "tripped", label: "Tripped" }] },
      { kind: "text", name: "alarm_codes", label: "Alarm codes (comma-separated)", placeholder: "e.g. A101, A204" },
      { kind: "select", name: "sensor_validity", label: "Sensor validity", options: [{ value: "valid", label: "Valid" }, { value: "invalid", label: "Invalid" }] },
      { kind: "select", name: "sensor_disconnection", label: "Sensor disconnection", options: yesNo("active", "inactive") },
      { kind: "select", name: "implausible_measurement", label: "Implausible measurement indication", options: yesNo("active", "inactive") },
      { kind: "select", name: "redundant_sensor_mismatch", label: "Redundant sensor comparison mismatch", options: yesNo("active", "inactive") },
    ],
  },
];
