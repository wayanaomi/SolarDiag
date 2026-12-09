/** <module> Deductive symptom derivation

Predicate dictionary:

  derive_symptoms(+ObsList, -Symptoms)
      Symptoms - list of symptom(SymptomId, Status, Evidence)
                 Status   in {present, absent, unknown}
                 Evidence - evidence(Key, Value, Rule) describing exactly
                            which observation and which threshold/rule
                            produced the conclusion (used by explanations.pl
                            to show "rules activated").

This is deductive, Horn-clause reasoning: given facts (observations) and
rules (thresholds / status equivalences), SLD resolution derives symptom
conclusions. Every symptom(_, present, _) has a traceable rule.
*/

:- module(symptom_derivation, [
    derive_symptoms/2
]).

:- use_module(observation_model).
:- use_module('../knowledge/engineering_thresholds').
:- use_module('../knowledge/symptoms').

derive_symptoms(ObsList, Symptoms) :-
    findall(S, symptom_def(S, _, _), SymptomIds),
    maplist(derive_one(ObsList), SymptomIds, Symptoms).

derive_one(ObsList, SymptomId, symptom(SymptomId, Status, Evidence)) :-
    ( numeric_symptom(SymptomId, Key, ThresholdId) ->
        get_obs(ObsList, Key, OStatus, Value),
        ( OStatus == unknown -> Status = unknown, Evidence = none
        ; OStatus == invalid -> Status = unknown, Evidence = evidence(Key, Value, invalid_observation)
        ; threshold(ThresholdId, Key, Cmp, Thr, Unit, Context, Source, Limitation, Confidence),
          ( compare_threshold(Cmp, Value, Thr) ->
              Status = present,
              Evidence = evidence(Key, Value, rule(ThresholdId, Cmp, Thr, Unit, Context, Source, Limitation, Confidence))
          ; Status = absent, Evidence = evidence(Key, Value, within_bounds(ThresholdId))
          )
        )
    ; status_symptom(SymptomId, Key, TriggerValues) ->
        get_obs(ObsList, Key, OStatus, Value),
        ( OStatus == unknown -> Status = unknown, Evidence = none
        ; OStatus == invalid -> Status = unknown, Evidence = evidence(Key, Value, invalid_observation)
        ; ( code_list_symptom(Key) ->
              ( Value \== [] -> Status = present ; Status = absent )
          ; memberchk(Value, TriggerValues) -> Status = present
          ; Status = absent
          ),
          Evidence = evidence(Key, Value, status_rule(Key, TriggerValues))
        )
    ).

code_list_symptom(protection_flags).
code_list_symptom(alarm_codes).

compare_threshold(gt, Value, Thr)  :- Value > Thr.
compare_threshold(gte, Value, Thr) :- Value >= Thr.
compare_threshold(lt, Value, Thr)  :- Value < Thr.
compare_threshold(lte, Value, Thr) :- Value =< Thr.
compare_threshold(eq, Value, Thr)  :- Value =:= Thr.
compare_threshold(outside_range(Low, High), Value, _) :- ( Value < Low ; Value > High ).

% --- mapping of symptoms to the measurement + threshold that decides them ---
% dc_link_undervoltage/overvoltage are intentionally absent here: they need
% a rated-voltage reference and are derived below by a dedicated clause.
numeric_symptom(dc_link_ripple_excessive,  dc_link_ripple_v, dc_link_ripple_limit).
numeric_symptom(heatsink_overtemperature,  heatsink_temp_c, heatsink_overtemp).
numeric_symptom(grid_frequency_deviation,  grid_freq_hz, grid_freq_band_50hz).
numeric_symptom(thd_v_excessive,           thd_v_pct, thd_v_limit).
numeric_symptom(thd_i_excessive,           thd_i_pct, thd_i_limit).
numeric_symptom(sync_error_high,           sync_error_deg, sync_error_limit).
numeric_symptom(mppt_tracking_error_high,  mppt_tracking_error_pct, mppt_error_limit).
numeric_symptom(current_ripple_excessive,  current_ripple_pct, current_ripple_limit).

% --- mapping of symptoms to a status field + the set of values that count as "present"
status_symptom(dc_link_alarm_active,      dc_link_alarm,            [active, true, fault, alarm]).
status_symptom(dc_side_disconnected,      dc_side_connection_status,[disconnected, open]).
status_symptom(switching_fault_flag,      switching_fault_indication, [active, true, fault]).
status_symptom(switching_asymmetry_present, switching_asymmetry,    [active, true, present]).
status_symptom(protection_flag_active,    protection_flags,         []).
status_symptom(gate_driver_fault_flag,    gate_driver_status,       [fault, active, abnormal]).
status_symptom(gate_driver_supply_abnormal, gate_driver_supply_status, [abnormal, fault, active]).
status_symptom(controller_fault_flag,     controller_status,        [fault, abnormal]).
status_symptom(control_instability_present, control_instability,    [active, true, present]).
status_symptom(thermal_alarm_active,      thermal_alarm,            [active, true, alarm]).
status_symptom(cooling_fan_fault,         cooling_fan_status,       [fault, stopped, abnormal]).
status_symptom(ventilation_restricted,    ventilation_condition,    [restricted, blocked, abnormal]).
status_symptom(waveform_distorted,        output_waveform_condition,[distorted, abnormal]).
status_symptom(pwm_fault_flag,            pwm_status,               [fault, abnormal]).
status_symptom(grid_sync_loss,            grid_sync_status,         [lost, out_of_sync, false]).
status_symptom(protection_trip_active,    protection_trip_status,   [tripped, active, true]).
status_symptom(relay_status_abnormal,     relay_status,             [abnormal, fault]).
status_symptom(alarm_code_present,        alarm_codes,              []).
status_symptom(sensor_invalid,            sensor_validity,          [invalid, false]).
status_symptom(sensor_disconnected,       sensor_disconnection,     [active, true, disconnected]).
status_symptom(measurement_implausible,   implausible_measurement,  [active, true, flagged]).
status_symptom(redundant_sensor_mismatch, redundant_sensor_mismatch,[active, true, mismatch]).

% --- symptoms that are context-dependent (no single threshold/status, require
%     a small combination rule) are handled directly rather than via the
%     generic tables above.
derive_one(ObsList, low_dc_power, symptom(low_dc_power, Status, Evidence)) :-
    \+ numeric_symptom(low_dc_power, _, _), \+ status_symptom(low_dc_power, _, _),
    get_obs(ObsList, pdc, PStatus, Pdc),
    get_obs(ObsList, irradiance_condition, IStatus, Irr),
    ( PStatus == unknown ->
        Status = unknown, Evidence = none
    ; PStatus == invalid ->
        Status = unknown, Evidence = evidence(pdc, Pdc, invalid_observation)
    ; IStatus == unknown ->
        Status = unknown, Evidence = evidence(irradiance_condition, Irr, requires_valid_irradiance_context)
    ; IStatus == invalid ->
        Status = unknown, Evidence = evidence(irradiance_condition, Irr, invalid_observation)
    ; Irr == low ->
        Status = present, Evidence = evidence(pdc, Pdc, low_power_observed_under_low_irradiance)
    ; Pdc < 1000 ->
        Status = present, Evidence = evidence(pdc, Pdc, rule(low_dc_power_heuristic, lt, 1000, watt,
          "Not low-irradiance context", "Screening heuristic only", "Absolute watt threshold is site/array-size specific", assumption))
    ; Status = absent, Evidence = evidence(pdc, Pdc, within_bounds(low_dc_power_heuristic))
    ).

derive_one(ObsList, modulation_index_abnormal, symptom(modulation_index_abnormal, Status, Evidence)) :-
    \+ numeric_symptom(modulation_index_abnormal, _, _),
    get_obs(ObsList, modulation_index, MStatus, M),
    ( MStatus \== present -> ( MStatus == invalid -> Status = unknown, Evidence = evidence(modulation_index, M, invalid_observation) ; Status = unknown, Evidence = none )
    ; threshold(modulation_index_low, modulation_index, lt, Low, _, _, _, _, _),
      threshold(modulation_index_high, modulation_index, gt, High, _, _, _, _, _),
      ( M < Low -> Status = present, Evidence = evidence(modulation_index, M, rule(modulation_index_low, lt, Low, ratio, "", "", "", assumption))
      ; M > High -> Status = present, Evidence = evidence(modulation_index, M, rule(modulation_index_high, gt, High, ratio, "", "", "", assumption))
      ; Status = absent, Evidence = evidence(modulation_index, M, within_bounds(modulation_index))
      )
    ).

% dc_link_undervoltage/overvoltage require both vdc and the optional
% rated_vdc_v reference; without a rated value the ratio cannot honestly be
% computed, so the symptom is reported unknown rather than guessed.
derive_one(ObsList, dc_link_undervoltage, symptom(dc_link_undervoltage, Status, Evidence)) :-
    get_obs(ObsList, vdc, VStatus, Vdc),
    get_obs(ObsList, rated_vdc_v, RStatus, Rated),
    ( (VStatus \== present ; RStatus \== present) ->
        Status = unknown, Evidence = evidence(vdc, Vdc, requires(rated_vdc_v))
    ; threshold(dc_link_undervoltage, vdc, lt, Low, Unit, Context, Source, Limitation, Confidence),
      Ratio is Vdc / Rated,
      ( Ratio < Low ->
          Status = present,
          Evidence = evidence(vdc, Vdc, rule(dc_link_undervoltage, lt, Low, Unit, Context, Source, Limitation, Confidence))
      ; Status = absent, Evidence = evidence(vdc, Vdc, within_bounds(dc_link_undervoltage))
      )
    ).

derive_one(ObsList, dc_link_overvoltage, symptom(dc_link_overvoltage, Status, Evidence)) :-
    get_obs(ObsList, vdc, VStatus, Vdc),
    get_obs(ObsList, rated_vdc_v, RStatus, Rated),
    ( (VStatus \== present ; RStatus \== present) ->
        Status = unknown, Evidence = evidence(vdc, Vdc, requires(rated_vdc_v))
    ; threshold(dc_link_overvoltage, vdc, gt, High, Unit, Context, Source, Limitation, Confidence),
      Ratio is Vdc / Rated,
      ( Ratio > High ->
          Status = present,
          Evidence = evidence(vdc, Vdc, rule(dc_link_overvoltage, gt, High, Unit, Context, Source, Limitation, Confidence))
      ; Status = absent, Evidence = evidence(vdc, Vdc, within_bounds(dc_link_overvoltage))
      )
    ).
