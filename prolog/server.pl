/** <module> SolarDiag Prolog HTTP API

Endpoints (all JSON in/out):

  GET  /api/health      - service liveness check
  POST /api/validate    - observation validation only (no diagnosis)
  POST /api/diagnose    - full diagnosis; persists a genuine case record
  POST /api/explain     - explanation only, from a case_id or raw observations
  POST /api/maintenance - maintenance recommendations only, from a case_id or raw observations
  GET  /api/knowledge   - serialised static knowledge base
  POST /api/evaluate    - runs the controlled evaluation suite
  GET  /api/cases       - list genuine persisted diagnostic cases (summary)
  GET  /api/cases/<id>  - full persisted diagnostic case

No endpoint ever returns a fabricated successful response: if the Prolog
reasoning layer raises an error, a structured 500 JSON error is returned
instead of a synthetic result.
*/

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/json)).
:- use_module(library(http/http_parameters)).
:- use_module(library(http/http_cors)).
:- use_module(library(settings)).

:- use_module(library(filesex)).
:- use_module(library(uuid)).
:- use_module(library(option)).
:- use_module(library(main)).

:- use_module(main).
:- use_module('evaluation/evaluation').

% CORS headers are added per-request by cors_enable_all/1 below (there is no
% global `http:cors` setting in library(http/http_cors)).

:- http_handler(root(api/health),      handle_health,       []).
:- http_handler(root(api/validate),    handle_validate,     [methods([post,options])]).
:- http_handler(root(api/diagnose),    handle_diagnose,     [methods([post,options])]).
:- http_handler(root(api/explain),     handle_explain,      [methods([post,options])]).
:- http_handler(root(api/maintenance), handle_maintenance,  [methods([post,options])]).
:- http_handler(root(api/knowledge),   handle_knowledge,    [methods([get,options])]).
:- http_handler(root(api/evaluate),    handle_evaluate,     [methods([post,options])]).
:- http_handler(root(api/cases),       handle_cases,        [prefix, methods([get,options])]).

cases_dir(Dir) :-
    source_file(cases_dir(_), File),
    file_directory_name(File, Here),
    directory_file_path(Here, 'data/cases', Dir),
    ( exists_directory(Dir) -> true ; make_directory_path(Dir) ).

academic_tests_dir(Dir) :-
    source_file(cases_dir(_), File),
    file_directory_name(File, Here),
    directory_file_path(Here, 'data/academic_tests', Dir),
    ( exists_directory(Dir) -> true ; make_directory_path(Dir) ).

% Reserved academic API test IDs use separate storage and never appear
% in the operational case-history listing.
case_storage_dir(CaseId, Dir) :-
    ( atom_concat('academic-api-test-', _, CaseId) ->
        academic_tests_dir(Dir)
    ; cases_dir(Dir)
    ).

cors_enable_all(Request) :-
    ( memberchk(method(options), Request) ->
        cors_enable(Request, [methods([get,post,options])])
    ;
        cors_enable
    ).


%% --- deployment configuration --------------------------------------------

configure_cors :-
    ( getenv('SOLARDIAG_CORS_ORIGINS', Raw), Raw \= '' ->
        split_string(Raw, ",", " ", Strings),
        maplist(string_to_atom, Strings, Origins)
    ;
        Origins = ['http://localhost:3000']
    ),
    set_setting(http:cors, Origins).

server_port(Opts, Port) :-
    ( option(port(P), Opts) -> Port = P
    ; getenv('PORT', Text), catch(number_string(P, Text), _, fail) -> Port = P
    ; Port = 8085
    ),
    integer(Port),
    between(1, 65535, Port).

normalize_case_id(Value, Id) :-
    ( string(Value) -> atom_string(Id, Value)
    ; atom(Value) -> Id = Value
    ; throw(error(type_error(case_id, Value), _))
    ),
    atom_length(Id, Length),
    between(1, 80, Length),
    atom_codes(Id, Codes),
    maplist(safe_case_id_code, Codes).

safe_case_id_code(Code) :-
    ( code_type(Code, alnum)
    ; memberchk(Code, [0'-, 0'_])
    ).

reject_reserved_case_id(Id) :-
    ( sub_atom(Id, 0, _, _, 'academic-api-test-') ->
        throw(error(permission_error(create, reserved_case_id, Id), _))
    ;
        true
    ).

%% --- /api/health --------------------------------------------------------
handle_health(Request) :-
    cors_enable_all(Request),
    reply_json_dict(_{status: "ok", service: "SolarDiag Prolog Reasoning Engine", version: "1.0.0"}).

%% --- /api/validate -------------------------------------------------------
handle_validate(Request) :-
    cors_enable_all(Request),
    ( memberchk(method(options), Request) -> reply_json_dict(_{}) ;
      catch(
        ( http_read_json_dict(Request, Body),
          dict_pairs(Body, _, RawPairs0),
          observations_pairs(Body, RawPairs0, RawPairs),
          validate_only(RawPairs, ValidationDict),
          reply_json_dict(ValidationDict)
        ),
        Error,
        reply_error(400, Error)
      )
    ).

%% --- /api/diagnose --------------------------------------------------------
handle_diagnose(Request) :-
    cors_enable_all(Request),
    ( memberchk(method(options), Request) -> reply_json_dict(_{}) ;
      catch(
        ( http_read_json_dict(Request, Body),
          ( get_dict(case_id, Body, CaseId0) ->
              normalize_case_id(CaseId0, CaseId),
              reject_reserved_case_id(CaseId)
          ;
              generate_case_id(CaseId)
          ),
          dict_pairs(Body, _, RawPairs0),
          observations_pairs(Body, RawPairs0, RawPairs),
          diagnose_case(CaseId, RawPairs, ResultDict),
          persist_case(CaseId, Body, ResultDict),
          reply_json_dict(ResultDict)
        ),
        Error,
        reply_error(500, Error)
      )
    ).

%% --- /api/explain ----------------------------------------------------------
handle_explain(Request) :-
    cors_enable_all(Request),
    ( memberchk(method(options), Request) -> reply_json_dict(_{}) ;
      catch(
        ( http_read_json_dict(Request, Body),
          ( get_dict(case_id, Body, CaseId0) ->
              normalize_case_id(CaseId0, CaseId),
              load_case(CaseId, ResultDict),
              reply_json_dict(ResultDict.explanation)
          ;
              generate_case_id(CaseId),
              dict_pairs(Body, _, RawPairs0),
              observations_pairs(Body, RawPairs0, RawPairs),
              diagnose_case(CaseId, RawPairs, ResultDict),
              reply_json_dict(ResultDict.explanation)
          )
        ),
        Error,
        reply_error(400, Error)
      )
    ).

%% --- /api/maintenance -------------------------------------------------------
handle_maintenance(Request) :-
    cors_enable_all(Request),
    ( memberchk(method(options), Request) -> reply_json_dict(_{}) ;
      catch(
        ( http_read_json_dict(Request, Body),
          ( get_dict(case_id, Body, CaseId0) ->
              normalize_case_id(CaseId0, CaseId),
              load_case(CaseId, ResultDict),
              reply_json_dict(_{case_id: CaseId, maintenance_recommendations: ResultDict.maintenance_recommendations})
          ;
              generate_case_id(CaseId),
              dict_pairs(Body, _, RawPairs0),
              observations_pairs(Body, RawPairs0, RawPairs),
              diagnose_case(CaseId, RawPairs, ResultDict),
              reply_json_dict(_{case_id: CaseId, maintenance_recommendations: ResultDict.maintenance_recommendations})
          )
        ),
        Error,
        reply_error(400, Error)
      )
    ).

%% --- /api/knowledge -----------------------------------------------------------
handle_knowledge(Request) :-
    cors_enable_all(Request),
    ( memberchk(method(options), Request) -> reply_json_dict(_{}) ;
      catch(
        ( knowledge_base_dict(Dict), reply_json_dict(Dict) ),
        Error,
        reply_error(500, Error)
      )
    ).

%% --- /api/evaluate -------------------------------------------------------------
handle_evaluate(Request) :-
    cors_enable_all(Request),
    ( memberchk(method(options), Request) -> reply_json_dict(_{}) ;
      catch(
        ( run_evaluation(ReportDict), reply_json_dict(ReportDict) ),
        Error,
        reply_error(500, Error)
      )
    ).

%% --- /api/cases and /api/cases/<id> -----------------------------------------
%  SWI's http_dispatch does not template path segments directly, so this
%  single prefix handler inspects the remaining request path itself.
handle_cases(Request) :-
    cors_enable_all(Request),
    ( memberchk(method(options), Request) -> reply_json_dict(_{})
    ; memberchk(path(Path), Request),
      atomic_list_concat(Segments, '/', Path),
      exclude(==(''), Segments, Clean),
      ( append(_, [cases], Clean) ->
          catch(reply_cases_list, Error1, reply_error(500, Error1))
      ; append(_, [cases, Id], Clean) ->
          catch(reply_case_get(Id), Error2, reply_error(404, Error2))
      ; reply_error(404, "Unknown /api/cases path")
      )
    ).

reply_cases_list :-
    cases_dir(Dir),
    ( exists_directory(Dir) -> directory_files(Dir, Files0) ; Files0 = [] ),
    include([F]>>sub_atom(F, _, _, 0, '.json'), Files0, Files),
    findall(Summary,
        ( member(F, Files),
          directory_file_path(Dir, F, Path),
          catch(
              ( setup_call_cleanup(open(Path, read, S), json_read_dict(S, D), close(S)),
                Summary = _{case_id: D.case_id, generated_at: D.generated_at,
                            final_diagnostic_status: D.explanation.final_diagnostic_status}
              ),
              _, fail)
        ),
        Summaries),
    length(Summaries, N),
    reply_json_dict(_{total: N, cases: Summaries}).

reply_case_get(Id) :-
    normalize_case_id(Id, IdAtom),
    load_case(IdAtom, ResultDict),
    reply_json_dict(ResultDict).

%% --- helpers ------------------------------------------------------------------

%% observations_pairs(+Body, +RawPairs0, -RawPairs) is det.
%  Flattens the posted body: accepts either a flat dict of observation keys,
%  or a dict with a nested "observations" sub-dict (the shape the frontend
%  form actually sends, keeping case metadata and measurements separate).
observations_pairs(Body, RawPairs0, RawPairs) :-
    ( get_dict(observations, Body, ObsDict), is_dict(ObsDict) ->
        dict_pairs(ObsDict, _, ObsPairs),
        exclude([K-_]>>memberchk(K, [case_id, observations]), RawPairs0, OuterPairs),
        append(OuterPairs, ObsPairs, RawPairs)
    ; exclude([K-_]>>(K == case_id), RawPairs0, RawPairs)
    ).

generate_case_id(CaseId) :-
    get_time(Now),
    format_time(atom(Ts), "%Y%m%dT%H%M%S", Now),
    uuid(UUID0, [format(integer)]),
    format(atom(Short), "~16r", [UUID0]),
    sub_atom(Short, 0, 6, _, ShortId),
    format(atom(CaseId), "case-~w-~w", [Ts, ShortId]).

persist_case(CaseId, _Body, ResultDict) :-
    case_storage_dir(CaseId, Dir),
    format(atom(FileName), "~w.json", [CaseId]),
    directory_file_path(Dir, FileName, Path),
    setup_call_cleanup(
        open(Path, write, S),
        json_write_dict(S, ResultDict, [width(0)]),
        close(S)
    ).

load_case(CaseId, ResultDict) :-
    case_storage_dir(CaseId, Dir),
    format(atom(FileName), "~w.json", [CaseId]),
    directory_file_path(Dir, FileName, Path),
    exists_file(Path),
    setup_call_cleanup(
        open(Path, read, S),
        json_read_dict(S, ResultDict),
        close(S)
    ).

reply_error(Code, Error) :-
    ( string(Error) -> Msg = Error
    ; catch(message_to_string(Error, Msg), _, (term_string(Error, Msg)))
    ),
    format(user_error, "[solardiag] ~w~n", [Msg]),
    reply_json_dict(_{error: true, message: Msg}, [status(Code)]).

:- initialization(main, main).

main(Argv) :-
    configure_cors,
    argv_options(Argv, _, Opts),
    server_port(Opts, Port),
    format("Starting SolarDiag Prolog HTTP server on port ~w~n", [Port]),
    http_server(http_dispatch, [port(Port)]),
    format("SolarDiag Prolog HTTP server listening at http://localhost:~w/api/health~n", [Port]),
    thread_get_message(_).
