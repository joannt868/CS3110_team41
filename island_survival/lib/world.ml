type location =
  | Beach
  | Forest
  | Mountain

type t = {
  beach : Resource.stock;
  forest : Resource.stock;
  mountain : Resource.stock;
  shelters : location list;
}

type gather_error =
  | Unavailable_here
  | Depleted

(** [name location] returns the name displayed for [location]. *)
let name = function
  | Beach -> "Beach"
  | Forest -> "Forest"
  | Mountain -> "Mountain"

(** [destinations location] returns the locations directly reachable from
    [location]. *)
let destinations = function
  | Beach -> [ Forest ]
  | Forest -> [ Beach; Mountain ]
  | Mountain -> [ Forest ]

(** [can_move origin destination] returns whether a direct route connects
    [origin] to [destination]. *)
let can_move origin destination = List.mem destination (destinations origin)

(** [starter ()] returns the fixed starter island and its initial stocks. *)
let starter () =
  {
    beach =
      Resource.stock_of_list [ (Resource.Stone, 6); (Resource.Fresh_water, 5) ];
    forest =
      Resource.stock_of_list [ (Resource.Wood, 8); (Resource.Berries, 6) ];
    mountain =
      Resource.stock_of_list [ (Resource.Stone, 10); (Resource.Fresh_water, 3) ];
    shelters = [];
  }

let has_shelter world location = List.mem location world.shelters

let build world location =
  if has_shelter world location then world
  else { world with shelters = location :: world.shelters }

(** [native_resources location] returns the resource kinds available at
    [location]. *)
let native_resources = function
  | Beach | Mountain -> [ Resource.Stone; Resource.Fresh_water ]
  | Forest -> [ Resource.Wood; Resource.Berries ]

(** [stock_at world location] returns the stock at [location]. *)
let stock_at world = function
  | Beach -> world.beach
  | Forest -> world.forest
  | Mountain -> world.mountain

(** [resources world location] returns the native resources at [location] and
    their remaining quantities. *)
let resources world location =
  List.map
    (fun resource ->
      (resource, Resource.quantity (stock_at world location) resource))
    (native_resources location)

(** [quantity world location resource] returns the remaining quantity at
    [location]. *)
let quantity world location resource =
  Resource.quantity (stock_at world location) resource

(** [gather world location resource] returns a world with one unit removed and
    the gathered resource, or an error if gathering cannot succeed. *)
let gather world location resource =
  if not (List.mem resource (native_resources location)) then
    Error Unavailable_here
  else
    match Resource.take_one (stock_at world location) resource with
    | Error Resource.Out_of_stock -> Error Depleted
    | Ok stock ->
        let updated =
          match location with
          | Beach -> { world with beach = stock }
          | Forest -> { world with forest = stock }
          | Mountain -> { world with mountain = stock }
        in
        Ok (updated, resource)
