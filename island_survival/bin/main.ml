open Island_survival

type turn =
  | Prompt
  | Continue of Game.t
  | Stop

(** [finish game] returns [()] after printing the time survived. *)
let finish game = print_endline (Terminal.render_summary game)

(** [run_action game action] returns the next turn after applying [action] and
    printing its result. A failed action keeps the current game. *)
let run_action game action =
  match Game.step game action with
  | Error reason ->
      print_endline (Terminal.render_error reason);
      Prompt
  | Ok updated ->
      print_endline (Terminal.render_success ~before:game ~after:updated action);
      Continue updated

(** [run_command game command] returns the next turn after handling [command].
*)
let run_command game = function
  | Terminal.Actions ->
      print_endline (Terminal.render_actions game);
      Prompt
  | Terminal.Recipes ->
      print_endline (Terminal.render_recipes game);
      Prompt
  | Terminal.Help ->
      print_endline Terminal.help;
      Prompt
  | Terminal.Status -> Continue game
  | Terminal.Quit ->
      finish game;
      Stop
  | Terminal.Action action -> run_action game action

(** [run_line game line] returns the next turn after parsing [line]. Invalid
    input prints guidance and keeps the current game. *)
let run_line game line =
  match Terminal.parse line with
  | Error message ->
      print_endline message;
      Prompt
  | Ok command -> run_command game command

(** [loop game] returns [()] after reading commands until death, quit, or
    end-of-file. It prints the game state before each prompt. *)
let rec loop game =
  print_endline (Terminal.render_state game);
  if not (Game.is_alive game) then finish game
  else prompt game

and prompt game =
    print_endline "\n── Commands ──────────────────";
    print_endline "actions · recipes · help · status · quit";
    print_string "> ";
    flush stdout;
    match read_line () with
    | exception End_of_file ->
        print_newline ();
        finish game
    | line -> (
        match run_line game line with
        | Prompt -> prompt game
        | Continue updated -> loop updated
        | Stop -> ())

(** [seed ()] returns the weather seed for this run: the first command-line
    argument when it is an integer (to replay the same weather), otherwise a
    fresh random seed. *)
let seed () =
  match Array.to_list Sys.argv with
  | _ :: arg :: _ when int_of_string_opt arg <> None -> int_of_string arg
  | _ ->
      Random.self_init ();
      Random.bits ()

let () = loop (Game.initial ~weather:(Weather.random (seed ())) ())
