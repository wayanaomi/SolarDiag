/** <module> Observation normalisation and validation

This module turns the raw JSON observation payload (already converted to a
plain `Key-Value` pair list by server.pl) into a normalised observation list
and a set of data-quality findings, keeping confirmed, missing and invalid
observations strictly distinct (section 7F of the master prompt).

Predicate dictionary:

  key_type(Key, Type)
      Type is one of `number`, `status`, `text`, `code_list` — tells the
      validator how to sanity-check a raw value.

  key_bounds(Key, Low, High)
      Physical sanity bounds for numeric keys (not engineering thresholds —
      just "this cannot physically/plausibly be true" bounds).

  normalize_observations(+RawPairs, -ObsList, -Findings)
      ObsList  - list of obs(Key, Status, Value)
                 Status in {present, unknown, invalid}
      Findings - list of finding(Key, Type, Message)
                 Type in {missing, invalid, noted}

  get_obs(+ObsList, +Key, -Status, -Value)
      Lookup helper used throughout the reasoning layer.
*/

:- module(observation_model, [
    key_type/2,
    normalize_observations/3,
    get_obs/4,
    all_known_keys/1
]).

:- use_module(library(apply)).

% --- key typing --------------------------------------------------------------
key_type(vdc, number).                       key_type(idc, number).
key_type(pdc, number).                       key_type(dc_link_ripple_v, number).
key_type(dc_side_connection_status, status). key_type(dc_link_alarm, status).
key_type(rated_vdc_v, number).

key_type(vac, number).                       key_type(iac, number).
key_type(pac, number).                       key_type(qac, number).
key_type(grid_freq_hz, number).              key_type(vac_rms, number).
key_type(iac_rms, number).                   key_type(grid_sync_status, status).
key_type(sync_error_deg, number).

key_type(switching_stage_status, status).    key_type(switching_fault_indication, status).
key_type(gate_driver_status, status).        key_type(gate_driver_supply_status, status).
key_type(switching_asymmetry, status).       key_type(protection_flags, code_list).

key_type(mppt_tracking_error_pct, number).   key_type(controller_status, status).
key_type(modulation_index, number).          key_type(pwm_status, status).
key_type(control_instability, status).

key_type(heatsink_temp_c, number).           key_type(semiconductor_temp_c, number).
key_type(ambient_temp_c, number).            key_type(cooling_fan_status, status).
key_type(ventilation_condition, status).     key_type(thermal_alarm, status).
key_type(electrical_loading_pct, number).

key_type(thd_v_pct, number).                 key_type(thd_i_pct, number).
key_type(output_waveform_condition, status). key_type(current_ripple_pct, number).
key_type(modulation_status, status).

key_type(relay_status, status).              key_type(protection_trip_status, status).
key_type(alarm_codes, code_list).            key_type(sensor_validity, status).
key_type(sensor_disconnection, status).      key_type(implausible_measurement, status).
key_type(redundant_sensor_mismatch, status).

key_type(operating_mode, text).              key_type(loading_condition, text).
key_type(irradiance_condition, text).        key_type(topology, text).
key_type(inverter_id, text).                 key_type(case_timestamp, text).

% --- physical sanity bounds (not engineering diagnostic thresholds) ---------
key_bounds(vdc, 0, 2000).            key_bounds(idc, 0, 5000).
key_bounds(pdc, 0, 10000000).        key_bounds(dc_link_ripple_v, 0, 500).
key_bounds(rated_vdc_v, 0, 2000).
key_bounds(vac, 0, 2000).            key_bounds(iac, 0, 5000).
key_bounds(pac, -10000000, 10000000). key_bounds(qac, -10000000, 10000000).
key_bounds(grid_freq_hz, 0, 100).    key_bounds(vac_rms, 0, 2000).
key_bounds(iac_rms, 0, 5000).        key_bounds(sync_error_deg, -180, 180).
key_bounds(mppt_tracking_error_pct, 0, 100).
key_bounds(modulation_index, 0, 2).
key_bounds(heatsink_temp_c, -40, 250). key_bounds(semiconductor_temp_c, -40, 250).
key_bounds(ambient_temp_c, -40, 70).   key_bounds(electrical_loading_pct, 0, 150).
key_bounds(thd_v_pct, 0, 100).         key_bounds(thd_i_pct, 0, 100).
key_bounds(current_ripple_pct, 0, 200).

all_known_keys(Keys) :-
    findall(K, key_type(K, _), Keys).

%% unknown_token(+Raw) is semidet.
%  Recognises every representation of "not provided" coming from JSON.
unknown_token(Raw) :-
    ( var(Raw)
    ; Raw == null
    ; Raw == ""
    ; atom_or_string_ci(Raw, "unknown")
    ; atom_or_string_ci(Raw, "n/a")
    ).

atom_or_string_ci(Raw, Target) :-
    ( atom(Raw)   -> downcase_atom(Raw, Lower), atom_string(Lower, Target)
    ; string(Raw) -> string_lower(Raw, Lower), Lower == Target
    ; fail
    ).

normalize_observations(RawPairs, ObsList, Findings) :-
    all_known_keys(Keys),
    foldl(normalize_key(RawPairs), Keys, pair([], []), pair(ObsList, FindingsR)),
    reverse(FindingsR, Findings).

normalize_key(RawPairs, Key, pair(ObsAcc, FindAcc), pair([obs(Key, Status, Value)|ObsAcc], FindAcc2)) :-
    ( memberchk(Key-Raw, RawPairs) -> true ; Raw = unknown ),
    key_type(Key, Type),
    ( unknown_token(Raw) ->
        Status = unknown, Value = unknown,
        FindAcc2 = [finding(Key, missing, "No value supplied for this measurement.")|FindAcc]
    ; validate_value(Type, Key, Raw, Value) ->
        Status = present, FindAcc2 = FindAcc
    ; Status = invalid, Value = Raw,
        format(string(Msg), "Value '~w' failed validation for a ~w field and was excluded from reasoning.", [Raw, Type]),
        FindAcc2 = [finding(Key, invalid, Msg)|FindAcc]
    ).

validate_value(number, Key, Raw, Num) :-
    ( number(Raw) -> Num = Raw
    ; atom(Raw)   -> atom_number(Raw, Num)
    ; string(Raw) -> number_string(Num, Raw)
    ),
    ( key_bounds(Key, Low, High) -> Num >= Low, Num =< High ; true ).
validate_value(status, _Key, Raw, Value) :-
    ( atom(Raw) -> Value = Raw
    ; string(Raw) -> atom_string(Value, Raw)
    ),
    Value \== ''.
validate_value(text, _Key, Raw, Value) :-
    ( atom(Raw) -> Value = Raw
    ; string(Raw) -> atom_string(Value, Raw)
    ).
validate_value(code_list, _Key, Raw, Value) :-
    ( is_list(Raw) -> Value = Raw
    ; (atom(Raw) ; string(Raw)) -> Value = [Raw]
    ).

get_obs(ObsList, Key, Status, Value) :-
    ( memberchk(obs(Key, Status, Value), ObsList) -> true ; Status = unknown, Value = unknown ).
