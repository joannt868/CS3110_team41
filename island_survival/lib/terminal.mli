(** Pure terminal command parsing and display. *)

type command =
  | Action of Game.action
  | Status
  | Actions
  | Recipes
  | Help
  | Quit

val parse : string -> (command, string) result
(** [parse line] returns the command written in [line], ignoring case and
    surrounding spaces, or a message describing an invalid command. *)

val help : string
(** [help] lists all commands and their arguments. *)

val render_actions : Game.t -> string
(** Lists playable commands for the current turn of a live game. *)

val render_recipes : Game.t -> string
(** Lists ingredients and crafting status for each recipe. *)

val render_weather : Weather.t -> bool -> string
(** [render_weather weather sheltered] returns the weather line of the status
    frame. During a storm it says whether the player is sheltered or loses
    health each hour. *)

val render_state : Game.t -> string
(** [render_state game] returns the current location, routes, resources, shelter
    status, inventory, items, statistics, and time as terminal text. *)

val render_success : before:Game.t -> after:Game.t -> Game.action -> string
(** [render_success action] returns a message for a completed [action]. *)

val render_error : Game.error -> string
(** [render_error error] returns an explanation of a failed action. *)

val render_summary : Game.t -> string
(** [render_summary game] returns the final days and hours survived. *)
