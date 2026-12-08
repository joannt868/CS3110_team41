(** Daily island weather.

    A weather schedule maps a day number to that day's weather. Day [0] is the
    first in-game day (shown as Day 1). Schedules are plain functions, so the
    game can use a random schedule while tests supply a fixed one. *)

type t =
  | Clear
  | Rain
  | Storm

val name : t -> string
(** [name weather] returns the name displayed for [weather]. *)

val of_roll : int -> t
(** [of_roll roll] returns the weather for a roll in [0 .. 99]: [0 .. 59] is
    [Clear] (60%), [60 .. 84] is [Rain] (25%), and [85 .. 99] is [Storm] (15%).
    Raises [Invalid_argument] if [roll] is outside [0 .. 99]. *)

val random : int -> int -> t
(** [random seed] returns a schedule for one run. Day [0] is always [Clear].
    Every later day rolls once from a hash of [seed] and the day number, so the
    same seed and day give the same weather on every OCaml version and platform.
    Seed [7] has a storm on Day 2 (day [1]). *)

val fixed : t list -> int -> t
(** [fixed days] returns a schedule whose day [i] is element [i] of [days], and
    [Clear] for any day past the end of the list. Intended for tests. *)

val always : t -> int -> t
(** [always weather] returns a schedule with [weather] on every day. *)
