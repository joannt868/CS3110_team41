(** Locations on the starter island. *)
type location =
  | Beach
  | Forest
  | Mountain

type t
(** An immutable island containing resource stocks and location-based shelters. *)

(** The reason gathering cannot succeed. *)
type gather_error =
  | Unavailable_here
  | Depleted
(** Reasons why [gather] cannot collect a resource. *)

val name : location -> string
(** [name location] returns the display name for [location]. *)

val destinations : location -> location list
(** [destinations location] returns the locations directly reachable from
    [location]. Beach reaches Forest, Forest reaches Beach and Mountain, and
    Mountain reaches Forest. *)

val can_move : location -> location -> bool
(** [can_move origin destination] returns [true] exactly when [destination]
    is directly reachable from [origin]. *)

val starter : unit -> t
(** [starter ()] returns a new starter World with six Stone and five
    Fresh_water at Beach, eight Wood and six Berries at Forest, and ten Stone
    and three Fresh_water at Mountain. No location starts with a shelter. *)

val build : t -> location -> t
(** [build world location] returns a World equivalent to [world] with a
    shelter at [location]. The input [world] and all resource stocks remain
    unchanged. If [location] already has a shelter, the result is equivalent
    to [world]. *)

val has_shelter : t -> location -> bool
(** [has_shelter world location] returns [true] exactly when [location] has a
    shelter in [world]. *)

val resources : t -> location -> (Resource.t * int) list
(** [resources world location] returns the native resources at [location] and
    their remaining quantities, including resources whose quantity is zero.
    The input [world] remains unchanged. *)

val quantity : t -> location -> Resource.t -> int
(** [quantity world location resource] returns the remaining quantity of
    [resource] at [location], or [0] if it is unavailable there. *)

val gather :
  ?amount:int -> t -> location -> Resource.t -> (t * int, gather_error) result
(** [gather ~amount world location resource] removes up to [amount] units and
    returns [Ok (updated_world, collected)] where [collected] is the actual
    number removed. The default [amount] is one. If [amount] exceeds the
    remaining stock, [collected] is the remaining stock. Nonpositive amounts
    raise [Invalid_argument]. The result is [Error Unavailable_here] if the
    resource is not native to [location], or [Error Depleted] if its stock is
    empty. The input [world] remains unchanged and existing shelters are
    preserved. *)
