(** The playable game state and action rules. *)

type t
(** An immutable game state. *)

type action =
  | Move of World.location
  | Gather of Resource.t
  | Craft of Crafting.item
  | Eat
  | Drink
  | Rest

type error =
  | Move_error of Player.move_error
  | Gather_error of World.gather_error
  | Consume_error of Player.consume_error
  | Craft_error of Crafting.error
  | Already_crafted of Crafting.item
  | Game_over

val storm_damage : int
(** [storm_damage] is the extra health an exposed player loses for each storm
    hour (2). A player is exposed unless there is a shelter at their location.
    An exposed storm hour also prevents rest recovery. *)

val create : ?weather:(int -> Weather.t) -> World.t -> Player.t -> t
(** [create ?weather world player] returns a game with [world] and [player], no
    crafted items, and zero elapsed hours. [weather] is the daily schedule (day
    [0] is Day 1); it defaults to clear every day. It supports tests with an
    explicit starting situation and weather. *)

val initial : ?weather:(int -> Weather.t) -> unit -> t
(** [initial ?weather ()] returns a game starting at the Beach with full
    statistics and an empty inventory, using the schedule [weather] (clear every
    day by default). The executable passes [Weather.random seed]. *)

val world : t -> World.t
(** [world game] returns the current island. *)

val player : t -> Player.t
(** [player game] returns the current player. *)

val items : t -> Crafting.item list
(** [items game] returns the crafted items in their crafting order. *)

val elapsed_hours : t -> int
(** [elapsed_hours game] returns the number of in-game hours spent. *)

val weather : t -> Weather.t
(** [weather game] returns the weather at the current in-game hour. *)

val is_alive : t -> bool
(** [is_alive game] returns whether the player is alive. *)

val step : t -> action -> (t, error) result
(** [step game action] returns the next state after a successful [action]. It
    applies the action first and then spends its hours once. Each hour uses the
    weather at its start; a storm hour costs [storm_damage] extra health unless
    there is a shelter at the player's location after the action (so a new
    shelter protects while it is built, and a move uses the destination). On
    failure it returns an error and leaves [game] unchanged. Actions after death
    return [Error Game_over]. *)
