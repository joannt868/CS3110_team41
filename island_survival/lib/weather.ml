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

let random seed day =
  if day <= 0 then Clear
  else
    let state = Random.State.make [| seed; day |] in
    of_roll (Random.State.int state 100)

let fixed days day =
  match if day < 0 then None else List.nth_opt days day with
  | Some weather -> weather
  | None -> Clear

let always weather _ = weather
