/** <module> Engineering thresholds

Predicate dictionary:

  threshold(ThresholdId, MeasurementKey, Comparator, Value, Unit, Context,
            Source, Limitation, Confidence)
      ThresholdId   - atom, unique id
      MeasurementKey- atom, matches an observation key from docs/ENGINEERING_VARIABLES.md
      Comparator    - one of lt, lte, gt, gte, outside_range(Low,High), eq
      Value         - number, or Low-High pair for outside_range
      Unit          - atom, SI/engineering unit
      Context       - string, inverter configuration / operating condition this applies to
      Source        - string, supporting technical source or engineering rationale
      Limitation    - string, explicit statement of the threshold's limits
      Confidence    - standard (backed by a cited public standard) or
                      assumption (engineering convention, requires equipment-
                      specific confirmation before being treated as decisive)

Rule B of the master prompt requires every threshold to be traceable and
honest about its limitations; `Confidence = assumption` thresholds are
weighted lower and trigger an explicit "requires additional equipment-
specific information" note in the explanation facility rather than being
used alone to assert a confirmed fault.
*/

:- module(engineering_thresholds, [
    threshold/9
]).

% --- DC input / DC link -----------------------------------------------------
% Expressed in absolute volts (not %% of Vdc) because dc_link_ripple_v is
% collected as a voltage on the diagnostic form; converting to %% of Vdc
% would need a rated-voltage reference that is not always supplied.
threshold(dc_link_ripple_limit, dc_link_ripple_v, gt, 20.0, volts,
    "Generic 2-level/3-level VSI DC-link, moderate DC-link capacitance",
    "IEC 62477-1 general guidance on DC-link ripple for power electronic converter systems, converted to an indicative absolute-volt screening value",
    "IEC 62477-1 gives system-level %% ripple guidance, not a single universal absolute-volt number for every topology/capacitance; treat as an indicative screening value only",
    assumption).

% dc_link_undervoltage / dc_link_overvoltage are evaluated as a ratio of
% vdc to the optional rated_vdc_v case field (see symptom_derivation.pl);
% no absolute-volt threshold is asserted here because an absolute number
% without the equipment's rated DC-link voltage would be fabricated.
threshold(dc_link_undervoltage, vdc, lt, 0.85, ratio_of_rated,
    "Grid-connected string/central inverter operating outside startup/shutdown transients, rated DC-link voltage known",
    "Common industrial VSI design convention: DC-link must stay above ~85%% of rated to maintain controllable PWM modulation index",
    "Only evaluated when the optional rated_vdc_v field is supplied; otherwise reported unknown rather than guessed",
    assumption).

threshold(dc_link_overvoltage, vdc, gt, 1.15, ratio_of_rated,
    "Grid-connected string/central inverter operating outside startup/shutdown transients, rated DC-link voltage known",
    "Common industrial VSI design convention: sustained DC-link above ~115%% of rated risks capacitor and semiconductor overvoltage stress",
    "Only evaluated when the optional rated_vdc_v field is supplied; otherwise reported unknown rather than guessed",
    assumption).

% --- Thermal -----------------------------------------------------------------
threshold(heatsink_overtemp, heatsink_temp_c, gt, 85.0, celsius,
    "Forced-air-cooled industrial IGBT/MOSFET heat-sink, ambient <= 40 C",
    "Common industrial power-converter cooling design practice (heat-sink alarm typically set well below IGBT module Tj(max))",
    "Not a manufacturer-verified datasheet limit; actual safe limit depends on the specific semiconductor module and heat-sink thermal resistance - flagged as an assumption requiring equipment-specific confirmation",
    assumption).

% --- Grid interface / power quality (standards-backed) -----------------------
% grid_freq_band_50hz is the band generically applied by symptom_derivation.pl
% (most industrial PV deployments covered by the master prompt are 50 Hz
% grids); grid_freq_band_60hz is retained as inspectable knowledge-base
% content for 60 Hz sites but is not auto-applied without a nominal-frequency
% case field, to avoid silently applying the wrong regional band.
threshold(grid_freq_band_50hz, grid_freq_hz, outside_range(49.5, 50.5), _, hz,
    "50 Hz nominal grid-connected operation, normal (non-disturbance) steady state",
    "IEC 61727 / IEEE 1547-2018 style nominal frequency ride-through band (typical default, region/DNO configurable)",
    "Exact trip/ride-through bands are set by local grid code and distribution network operator settings; verify against site interconnection agreement",
    standard).

threshold(grid_freq_band_60hz, grid_freq_hz, outside_range(59.3, 60.5), _, hz,
    "60 Hz nominal grid-connected operation, normal (non-disturbance) steady state",
    "IEEE 1547-2018 default Category II frequency ride-through band",
    "Utilities may configure different ride-through settings; verify against site interconnection agreement",
    standard).

threshold(thd_v_limit, thd_v_pct, gt, 5.0, percent,
    "Point of common coupling, systems <= 69 kV",
    "IEEE 519-2014 Table 1, individual voltage THD limit",
    "IEEE 519 limits apply at the point of common coupling under system-level assessment, not strictly at inverter terminals; use as a screening indicator",
    standard).

threshold(thd_i_limit, thd_i_pct, gt, 5.0, percent,
    "Point of common coupling, general distribution system demand",
    "IEEE 519-2014 Table 2, general current distortion limit at PCC",
    "The exact limit depends on the ratio of short-circuit current to load current (Isc/IL); 5%% is the most common bracket, not universal",
    standard).

threshold(sync_error_limit, sync_error_deg, gt, 10.0, degrees,
    "Grid-connected synchronisation check prior to/during parallel operation",
    "Common industrial synchronising-relay practice (phase-angle window typically 5-10 degrees)",
    "Exact synchronising window is set by the protection relay configuration; flagged as an assumption",
    assumption).

% --- Control / MPPT ------------------------------------------------------------
threshold(mppt_error_limit, mppt_tracking_error_pct, gt, 3.0, percent,
    "Steady-state operation, irradiance not classified as low",
    "Common MPPT algorithm performance benchmark cited in PV inverter literature (perturb-and-observe/incremental-conductance steady-state tracking error)",
    "Tracking error naturally increases at low/rapidly-changing irradiance; this threshold only applies outside the low_irradiance operating mode",
    assumption).

threshold(modulation_index_low, modulation_index, lt, 0.3, ratio,
    "Normal grid-connected operation (not startup/shutdown)",
    "Standard two-level VSI modulation theory: index below ~0.3 while claiming rated output is inconsistent with normal linear modulation",
    "Valid modulation range depends on modulation strategy (SPWM vs SVPWM vs overmodulation); treated as a screening indicator",
    assumption).

threshold(modulation_index_high, modulation_index, gt, 1.0, ratio,
    "Normal grid-connected operation (not intentionally over-modulating)",
    "Standard two-level VSI modulation theory: index above 1.0 indicates over-modulation/saturation",
    "Some controllers intentionally over-modulate up to ~1.15 in the six-step boundary; treated as a screening indicator",
    assumption).

threshold(current_ripple_limit, current_ripple_pct, gt, 15.0, percent,
    "LCL/LC filtered two-level VSI output, rated current basis",
    "Common inverter output filter design target (ripple current typically specified below 15-20%% of rated current)",
    "Exact design target depends on the specific filter inductor sizing; flagged as an assumption",
    assumption).
