type command =
  | Action of Game.action
  | Status
  | Actions
  | Recipes
  | Help
  | Quit

(** [words line] returns lowercase words separated by spaces in [line]. *)
let words line =
  String.split_on_char ' ' (String.lowercase_ascii (String.trim line))
  |> List.filter (fun word -> word <> "")

let unknown_command =
  Error "Unknown command or arguments. Type help to see your options."

(** [parse_move target] returns a move command for a known [target]. *)
let parse_move = function
  | [ "beach" ] -> Ok (Action (Game.Move World.Beach))
  | [ "forest" ] -> Ok (Action (Game.Move World.Forest))
  | [ "mountain" ] -> Ok (Action (Game.Move World.Mountain))
  | _ -> unknown_command

(** [parse_gather target] returns a gather command for a known [target]. *)
let parse_gather = function
  | [ "stone" ] -> Ok (Action (Game.Gather Resource.Stone))
  | [ "water" ] | [ "fresh"; "water" ] ->
      Ok (Action (Game.Gather Resource.Fresh_water))
  | [ "wood" ] -> Ok (Action (Game.Gather Resource.Wood))
  | [ "berries" ] -> Ok (Action (Game.Gather Resource.Berries))
  | _ -> unknown_command

(** [parse_craft target] returns a craft command for a known [target]. *)
let parse_craft = function
  | [ "pickaxe" ] -> Ok (Action (Game.Craft Crafting.Pickaxe))
  | [ "shelter" ] -> Ok (Action (Game.Craft Crafting.Shelter))
  | _ -> unknown_command

(** [parse line] returns a command or a short usage message. *)
let parse line =
  match words line with
  | [ "actions" ] -> Ok Actions
  | [ "recipes" ] -> Ok Recipes
  | [ "help" ] -> Ok Help
  | [ "status" ] -> Ok Status
  | [ "quit" ] -> Ok Quit
  | [ "eat" ] -> Ok (Action Game.Eat)
  | [ "drink" ] -> Ok (Action Game.Drink)
  | [ "rest" ] -> Ok (Action Game.Rest)
  | "move" :: target -> parse_move target
  | "gather" :: target -> parse_gather target
  | "craft" :: target -> parse_craft target
  | [] -> Error "Enter a command. Type help to see your options."
  | _ -> unknown_command

let help =
  String.concat "\n"
    [
      "Commands:";
      "  move beach|forest|mountain  Move to a connected location (2 hours)";
      "  gather stone|water|wood|berries  Collect one unit, or up to two stone \
       with a pickaxe (1 hour)";
      "  actions                   Show currently available actions (no time)";
      "  recipes                   Show ingredients and crafting status (no \
       time)";
      "  craft pickaxe|shelter     Make one item (2 hours)";
      "  eat                       Eat one berry (1 hour)";
      "  drink                     Drink one fresh water (1 hour)";
      "  rest                      Rest for 8 hours";
      "  status                    Show the current state (no time)";
      "  help                      Show these commands (no time)";
      "  quit                      End the run (no time)";
    ]

(** [item_name item] returns the display name for [item]. *)
let item_name = function
  | Crafting.Pickaxe -> "Pickaxe"
  | Crafting.Shelter -> "Shelter"

let items = [ Crafting.Pickaxe; Crafting.Shelter ]

let recipe_status game item =
  if List.mem item (Game.items game) then `Owned
  else
    match Crafting.craft (Player.inventory (Game.player game)) item with
    | Ok _ -> `Ready
    | Error (Crafting.Missing_ingredients missing) -> `Missing missing

let render_recipes game =
  let ingredients entries =
    entries
    |> List.map (fun (resource, count) ->
        Printf.sprintf "%d %s" count
          (String.lowercase_ascii (Resource.name resource)))
    |> String.concat " + "
  in
  let describe item =
    let status =
      match recipe_status game item with
      | `Owned -> "Already crafted"
      | `Ready -> "Ready to craft"
      | `Missing missing -> "Need " ^ ingredients missing
    in
    Printf.sprintf "%s — %s — %s" (item_name item)
      (ingredients (Crafting.recipe item))
      status
  in
  String.concat "\n" (List.map describe items)

let render_actions game =
  let player = Game.player game in
  let location = Player.location player in
  let command verb name = verb ^ " " ^ String.lowercase_ascii name in
  let moves =
    World.destinations location
    |> List.map (fun dest -> command "move" (World.name dest))
  in
  let gathers =
    World.resources (Game.world game) location
    |> List.filter_map (fun (resource, count) ->
        if count = 0 then None
        else
          let name =
            match resource with
            | Resource.Fresh_water -> "water"
            | other -> Resource.name other
          in
          Some (command "gather" name))
  in
  let crafts =
    List.filter_map
      (fun item ->
        if recipe_status game item = `Ready then
          Some (command "craft" (item_name item))
        else None)
      items
  in
  let consume =
    [ ("eat", Resource.Berries); ("drink", Resource.Fresh_water) ]
    |> List.filter_map (fun (action, resource) ->
        if Resource.quantity (Player.inventory player) resource > 0 then
          Some action
        else None)
  in
  let actions = moves @ gathers @ crafts @ consume @ [ "rest" ] in
  String.concat "\n"
    (("Available actions at the " ^ World.name location)
     :: List.map (fun action -> "  " ^ action) actions
    @ [ "Type recipes to see what you need to craft." ])

(** [show_list render values] returns comma-separated [values], or [none] when
    the list is empty. *)
let show_list render values =
  match values with
  | [] -> "none"
  | _ -> String.concat ", " (List.map render values)

(** [show_resources entries] returns resource names and quantities. *)
let show_resources entries =
  show_list
    (fun (resource, count) ->
      Printf.sprintf "%s: %d" (Resource.name resource) count)
    entries

(** [inventory_entries player] returns the counts of all four resource kinds. *)
let inventory_entries player =
  let stock = Player.inventory player in
  List.map
    (fun resource -> (resource, Resource.quantity stock resource))
    [ Resource.Stone; Resource.Fresh_water; Resource.Wood; Resource.Berries ]

(** [days_and_hours total_hours] returns completed days and remaining hours. *)
let days_and_hours total_hours = (total_hours / 24, total_hours mod 24)

(** [render_weather weather sheltered] returns the weather line, warning when a
    storm will cost health because there is no shelter here. *)
let render_weather weather sheltered =
  match weather with
  | Weather.Storm when not sheltered ->
      Printf.sprintf "Weather: Storm (no shelter here: -%d health per hour)"
        Game.storm_damage
  | Weather.Storm -> "Weather: Storm (sheltered)"
  | Weather.Clear | Weather.Rain -> "Weather: " ^ Weather.name weather

(** [render_state game] returns a complete status frame. *)
let render_state game =
  let player = Game.player game in
  let location = Player.location player in
  let shelter = World.has_shelter (Game.world game) location in
  let days, hour = days_and_hours (Game.elapsed_hours game) in
  let routes = show_list World.name (World.destinations location) in
  let resources = show_resources (World.resources (Game.world game) location) in
  let inventory = show_resources (inventory_entries player) in
  let items = show_list item_name (Game.items game) in
  String.concat "\n"
    [
      "";
      "── Surroundings ──────────────";
      Printf.sprintf "Day %d, Hour %d" (days + 1) hour;
      render_weather (Game.weather game) shelter;
      "Location: " ^ World.name location;
      ("Shelter here: " ^ if shelter then "Yes" else "No");
      "Routes: " ^ routes;
      "Resources here: " ^ resources;
      "";
      "── Survivor ──────────────────";
      Printf.sprintf "Health: %d  Hunger: %d  Thirst: %d" (Player.health player)
        (Player.hunger player) (Player.thirst player);
      "Inventory: " ^ inventory;
      "Crafted items: " ^ items;
    ]

(** [render_success action] returns a message for a completed action. *)
let render_success ~before ~after = function
  | Game.Move location -> "Moved to " ^ World.name location ^ "."
  | Game.Gather resource ->
      let count game =
        Resource.quantity (Player.inventory (Game.player game)) resource
      in
      Printf.sprintf "Gathered %d %s."
        (count after - count before)
        (Resource.name resource)
  | Game.Craft item -> "Crafted " ^ item_name item ^ "."
  | Game.Eat -> "Ate one berry."
  | Game.Drink -> "Drank one fresh water."
  | Game.Rest -> "Rested for 8 hours."

(** [render_error error] returns a readable reason for a failed action. *)
let render_error = function
  | Game.Move_error Player.No_route -> "There is no route to that location."
  | Game.Gather_error World.Unavailable_here ->
      "That resource is not available here."
  | Game.Gather_error World.Depleted -> "That resource has run out here."
  | Game.Consume_error (Player.Missing resource) ->
      "You need " ^ Resource.name resource ^ " in your inventory."
  | Game.Craft_error (Crafting.Missing_ingredients missing) ->
      "Missing ingredients: " ^ show_resources missing ^ "."
  | Game.Already_crafted item -> "You already crafted a " ^ item_name item ^ "."
  | Game.Game_over -> "The game is over."

(** [render_summary game] returns elapsed days and hours survived. *)
let render_summary game =
  let days, remaining_hours = days_and_hours (Game.elapsed_hours game) in
  let result = if Game.is_alive game then "Run ended." else "You died." in
  let day_word = if days = 1 then "day" else "days" in
  let hour_word = if remaining_hours = 1 then "hour" else "hours" in
  Printf.sprintf "%s Survived %d %s and %d %s." result days day_word
    remaining_hours hour_word
