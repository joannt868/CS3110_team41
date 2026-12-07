(** Locations on the starter island. *)
type location =
  | Beach
  | Forest
  | Mountain

type t
(** The island and its remaining resources. *)

(** The reason gathering cannot succeed. *)
type gather_error =
  | Unavailable_here
  | Depleted

val name : location -> string
(** [name location] returns the name displayed for [location]. *)

val destinations : location -> location list
(** [destinations location] returns the locations directly reachable from
    [location]. *)

val can_move : location -> location -> bool
(** [can_move origin destination] returns whether a direct route connects
    [origin] to [destination]. *)

val starter : unit -> t
(** [starter ()] returns the fixed starter island. The Beach has six Stone and
    five Fresh_water; the Forest has eight Wood and six Berries; the Mountain
    has ten Stone and three Fresh_water. No location starts with a shelter. *)

val build : t -> location -> t
(** [build world location] returns a world with a shelter at [location]. The
    input world and resource stocks are unchanged. If a shelter is already
    present there, the world is returned unchanged. *)

val has_shelter : t -> location -> bool
(** [has_shelter world location] checks for a shelter at [location]. *)

val resources : t -> location -> (Resource.t * int) list
(** [resources world location] returns the native resources at [location] and
    their remaining quantities, including resources whose quantity is zero. *)

val quantity : t -> location -> Resource.t -> int
(** [quantity world location resource] returns the remaining quantity of
    [resource] at [location], or zero if it is unavailable there. *)

val gather :
  ?amount:int -> t -> location -> Resource.t -> (t * int, gather_error) result
(** [gather ~amount world location resource] removes up to [amount] units and
    returns the world and actual count collected. The default is one.
    Nonpositive amounts raise [Invalid_argument]. It returns
    [Error Unavailable_here] if the resource does not occur there, or
    [Error Depleted] if its stock is empty. The input world is unchanged. *)
