open OUnit2
open Island_survival

(* Expected values were worked out by hand from docs/ms3-gameplay-contract.md:
   hunger -4/hour, thirst -6/hour, -10 health/hour per empty stat, +5 health per
   resting hour with no damage, and -2 extra health per exposed storm hour
   (which also blocks rest recovery). *)

let ok = function
  | Ok x -> x
  | Error _ -> assert_failure "expected Ok"

let assert_stats ~health ~hunger ~thirst game =
  let p = Game.player game in
  assert_equal ~printer:string_of_int ~msg:"health" health (Player.health p);
  assert_equal ~printer:string_of_int ~msg:"hunger" hunger (Player.hunger p);
  assert_equal ~printer:string_of_int ~msg:"thirst" thirst (Player.thirst p)

let printer = Weather.name

let rolls_tests =
  "weather rolls"
  >::: [
         ( "names" >:: fun _ ->
           assert_equal
             [ "Clear"; "Rain"; "Storm" ]
             (List.map Weather.name Weather.[ Clear; Rain; Storm ]) );
         ( "roll boundaries give 60/25/15 percent" >:: fun _ ->
           assert_equal ~printer Weather.Clear (Weather.of_roll 0);
           assert_equal ~printer Weather.Clear (Weather.of_roll 59);
           assert_equal ~printer Weather.Rain (Weather.of_roll 60);
           assert_equal ~printer Weather.Rain (Weather.of_roll 84);
           assert_equal ~printer Weather.Storm (Weather.of_roll 85);
           assert_equal ~printer Weather.Storm (Weather.of_roll 99) );
         ( "rolls outside 0..99 are rejected" >:: fun _ ->
           assert_raises (Invalid_argument "Weather.of_roll: roll out of range")
             (fun () -> Weather.of_roll (-1));
           assert_raises (Invalid_argument "Weather.of_roll: roll out of range")
             (fun () -> Weather.of_roll 100) );
       ]

(** [count weather seed days] counts days [1 .. days] with [weather]. *)
let count weather seed days =
  List.length
    (List.filter
       (fun day -> Weather.random seed day = weather)
       (List.init days (fun i -> i + 1)))

let schedule_tests =
  "weather schedules"
  >::: [
         ( "day 1 is always clear" >:: fun _ ->
           List.iter
             (fun seed ->
               assert_equal ~printer Weather.Clear (Weather.random seed 0))
             [ 0; 1; 42; 3110; -7 ] );
         ( "same seed and day give the same weather" >:: fun _ ->
           List.iter
             (fun day ->
               assert_equal ~printer (Weather.random 42 day)
                 (Weather.random 42 day))
             [ 1; 2; 10; 365 ] );
         ( "seeded weather is the same on every OCaml version" >:: fun _ ->
           (* Expected days 1-7 for seed 7 were computed independently with a
              Python reimplementation of the documented 32-bit hash; the
              README's storm-on-Day-2 example relies on day 1 being a storm. *)
           assert_equal
             ~printer:(fun l -> String.concat "," (List.map Weather.name l))
             Weather.[ Storm; Clear; Clear; Clear; Storm; Storm; Storm ]
             (List.init 7 (fun d -> Weather.random 7 (d + 1)));
           assert_equal ~printer Weather.Clear (Weather.random (-7) 1);
           assert_equal ~printer Weather.Storm (Weather.random (-7) 3) );
         ( "different seeds give different runs" >:: fun _ ->
           let run seed = List.init 30 (fun d -> Weather.random seed (d + 1)) in
           assert_bool "30-day runs differ" (run 1 <> run 2) );
         ( "random days follow the 60/25/15 split" >:: fun _ ->
           (* Over 10000 days each share should be within 3 percentage
              points. *)
           let within lo hi n = lo <= n && n <= hi in
           let clear = count Weather.Clear 3110 10000 in
           let rain = count Weather.Rain 3110 10000 in
           let storm = count Weather.Storm 3110 10000 in
           assert_equal 10000 (clear + rain + storm);
           assert_bool "clear near 60%" (within 5700 6300 clear);
           assert_bool "rain near 25%" (within 2200 2800 rain);
           assert_bool "storm near 15%" (within 1200 1800 storm) );
         ( "fixed schedules for tests" >:: fun _ ->
           let schedule = Weather.fixed Weather.[ Rain; Storm ] in
           assert_equal ~printer Weather.Rain (schedule 0);
           assert_equal ~printer Weather.Storm (schedule 1);
           assert_equal ~printer Weather.Clear (schedule 2);
           assert_equal ~printer Weather.Clear (schedule (-1));
           assert_equal ~printer Weather.Storm (Weather.always Weather.Storm 99)
         );
       ]

let storm = Weather.always Weather.Storm
let starter_with_shelter location = World.build (World.starter ()) location

let game_tests =
  "weather in the game"
  >::: [
         ( "games are clear unless given a schedule" >:: fun _ ->
           assert_equal ~printer Weather.Clear (Game.weather (Game.initial ()));
           assert_equal ~printer Weather.Storm
             (Game.weather (Game.initial ~weather:storm ())) );
         ( "exposed storm rest loses 2 per hour and does not heal" >:: fun _ ->
           (* 8 storm hours: 50 - 8 * 2 = 34; clear would heal to 90. *)
           Game.create ~weather:storm (World.starter ())
             (Player.create ~health:50 World.Beach)
           |> (fun g -> ok (Game.step g Game.Rest))
           |> assert_stats ~health:34 ~hunger:68 ~thirst:52 );
         ( "a shelter blocks storm damage" >:: fun _ ->
           Game.create ~weather:storm
             (starter_with_shelter World.Beach)
             (Player.create ~health:50 World.Beach)
           |> (fun g -> ok (Game.step g Game.Rest))
           |> assert_stats ~health:90 ~hunger:68 ~thirst:52 );
         ( "rain has no gameplay effect" >:: fun _ ->
           Game.create
             ~weather:(Weather.always Weather.Rain)
             (World.starter ())
             (Player.create ~health:50 World.Beach)
           |> (fun g -> ok (Game.step g Game.Rest))
           |> assert_stats ~health:90 ~hunger:68 ~thirst:52 );
         ( "a new shelter protects while it is built" >:: fun _ ->
           let inventory = Resource.stock_of_list [ (Resource.Wood, 3) ] in
           let game =
             Game.create ~weather:storm (World.starter ())
               (Player.create ~inventory World.Beach)
           in
           let built = ok (Game.step game (Game.Craft Crafting.Shelter)) in
           assert_bool "shelter placed"
             (World.has_shelter (Game.world built) World.Beach);
           assert_stats ~health:100 ~hunger:92 ~thirst:88 built );
         ( "crafting a pickaxe in a storm is exposed" >:: fun _ ->
           let inventory =
             Resource.stock_of_list [ (Resource.Wood, 1); (Resource.Stone, 2) ]
           in
           Game.create ~weather:storm (World.starter ())
             (Player.create ~inventory World.Beach)
           |> (fun g -> ok (Game.step g (Game.Craft Crafting.Pickaxe)))
           |> assert_stats ~health:96 ~hunger:92 ~thirst:88 );
         ( "moving uses the destination's shelter" >:: fun _ ->
           let move world =
             ok
               (Game.step
                  (Game.create ~weather:storm world (Player.create World.Beach))
                  (Game.Move World.Forest))
           in
           assert_stats ~health:100 ~hunger:92 ~thirst:88
             (move (starter_with_shelter World.Forest));
           assert_stats ~health:96 ~hunger:92 ~thirst:88
             (move (starter_with_shelter World.Beach)) );
         ( "a failed action in a storm costs nothing" >:: fun _ ->
           let game =
             Game.create ~weather:storm (World.starter ())
               (Player.create World.Beach)
           in
           assert_equal (Error (Game.Gather_error World.Unavailable_here))
             (Game.step game (Game.Gather Resource.Wood));
           assert_equal 0 (Game.elapsed_hours game);
           assert_stats ~health:100 ~hunger:100 ~thirst:100 game );
         ( "each hour uses the weather at its start" >:: fun _ ->
           (* Day 1 clear, Day 2 storm. Eat and drink to reach hour 20 with
              health 100, hunger 60, thirst 40. Resting hours 20-23 are clear
              (capped at 100); hours 24-27 are storms: 98, 96, then thirst is
              empty, so 84 and 72. All clear would end at 80. *)
           let inventory =
             Resource.stock_of_list
               [ (Resource.Berries, 2); (Resource.Fresh_water, 2) ]
           in
           let run weather =
             List.fold_left
               (fun g a -> ok (Game.step g a))
               (Game.create ~weather (World.starter ())
                  (Player.create ~inventory World.Beach))
               Game.[ Rest; Rest; Drink; Eat; Drink; Eat ]
           in
           let at_20 = run (Weather.fixed Weather.[ Clear; Storm ]) in
           assert_equal 20 (Game.elapsed_hours at_20);
           assert_equal ~printer Weather.Clear (Game.weather at_20);
           assert_stats ~health:100 ~hunger:60 ~thirst:40 at_20;
           let stormy = ok (Game.step at_20 Game.Rest) in
           assert_equal ~printer Weather.Storm (Game.weather stormy);
           assert_stats ~health:72 ~hunger:28 ~thirst:0 stormy;
           let clear =
             ok (Game.step (run (Weather.always Weather.Clear)) Game.Rest)
           in
           assert_stats ~health:80 ~hunger:28 ~thirst:0 clear );
       ]

let terminal_tests =
  "weather display"
  >::: [
         ( "weather lines" >:: fun _ ->
           assert_equal "Weather: Clear"
             (Terminal.render_weather Weather.Clear false);
           assert_equal "Weather: Rain"
             (Terminal.render_weather Weather.Rain false);
           assert_equal "Weather: Storm (no shelter here: -2 health per hour)"
             (Terminal.render_weather Weather.Storm false);
           assert_equal "Weather: Storm (sheltered)"
             (Terminal.render_weather Weather.Storm true) );
         ( "status frame shows the weather" >:: fun _ ->
           let lines g = String.split_on_char '\n' (Terminal.render_state g) in
           assert_bool "clear start"
             (List.mem "Weather: Clear" (lines (Game.initial ())));
           assert_bool "exposed storm"
             (List.mem "Weather: Storm (no shelter here: -2 health per hour)"
                (lines (Game.initial ~weather:storm ()))) );
       ]

let () =
  run_test_tt_main
    ("weather" >::: [ rolls_tests; schedule_tests; game_tests; terminal_tests ])
