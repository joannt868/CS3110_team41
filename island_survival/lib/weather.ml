type t =
  | Clear
  | Rain
  | Storm

let name = function
  | Clear -> "Clear"
  | Rain -> "Rain"
  | Storm -> "Storm"

let of_roll roll =
  if roll < 0 || roll > 99 then invalid_arg "Weather.of_roll: roll out of range"
  else if roll < 60 then Clear
  else if roll < 85 then Rain
  else Storm

(** [mix x] scrambles the low 32 bits of [x] with an integer hash. It uses only
    integer arithmetic written here, so every OCaml version and platform gives
    the same result (the standard [Random] module changed between OCaml 4 and
    5). Intermediate values stay below 2^59, so 63-bit ints never overflow. *)
let mix x =
  let step x = x lxor (x lsr 16) * 0x45d9f3b land 0xFFFFFFFF in
  let x = step (step (x land 0xFFFFFFFF)) in
  x lxor (x lsr 16)

(** [roll seed day] is the roll in [0 .. 99] for [day] of the run [seed]. *)
let roll seed day = mix (mix seed + day) mod 100

let random seed day = if day <= 0 then Clear else of_roll (roll seed day)

let fixed days day =
  match if day < 0 then None else List.nth_opt days day with
  | Some weather -> weather
  | None -> Clear

let always weather _ = weather
