# CS3110 Team 41

## Team Members

- Joann Tran (NetID: jt868)
- Erik Mauricio (NETID: em882)
- Trenton Banks (NETID: tib24)

## Run the game

From `island_survival/`, run:

```sh
dune build
dune exec bin/main.exe
```

Each run uses random weather. To replay the same weather, pass a seed, for
example `dune exec bin/main.exe -- 7` (seed 7 has a storm on Day 2 on every OCaml version).

Run the automated tests with `dune test`. The game starts at the Beach with full
health, hunger, and thirst, and an empty inventory. Each turn shows the current
day and hour, location, routes, local resources, inventory, crafted items, and
survival statistics. The goal is to survive as many in-game days as possible.

## Commands

Commands ignore capitalization and spaces around the command. Type `help` in
the game to see this list.

| Command | Result | Time |
| --- | --- | --- |
| `move beach`, `move forest`, or `move mountain` | Move along a direct route | 2 hours |
| `gather stone`, `gather water`, `gather wood`, or `gather berries` | Collect one unit, or up to two stone with a pickaxe | 1 hour |
| `actions` | Show moves, resources, crafting, and survival actions available this turn | No time |
| `recipes` | Show recipe ingredients, shortages, and crafting status | No time |
| `craft pickaxe` or `craft shelter` | Use inventory resources to make one item | 2 hours |
| `eat` | Use one berry to restore hunger | 1 hour |
| `drink` | Use one fresh water to restore thirst | 1 hour |
| `rest` | Rest and recover health when fed and hydrated | 8 hours |
| `status` | Show the current game state | None |
| `help` | Show command instructions | None |
| `quit` | End the run and show survival time | None |

To reach Mountain from the Beach, enter `move forest` then `move mountain`.
`gather fresh water` also works. The Beach starts with six stone and five fresh
water, the Forest with eight wood and six berries, and Mountain with ten stone
and three fresh water. A pickaxe costs one wood and two stone, and a shelter
costs three wood. You can make each item once. A pickaxe lets you gather two
stone at a time, and a shelter is built at your current location.

## Weather

Day 1 is always clear. Each new day at midnight rolls 60% clear, 25% rain, or
15% storm, and the terminal shows the current weather. Rain has no gameplay
effect. During a storm, each hour you spend away from a shelter costs 2 extra
health and stops rest from healing you. A shelter protects you while you are at
its location, including while you build it, and moving uses your destination.

Successful actions reduce hunger and thirst as time passes. Health reaches zero
if survival needs are neglected, ending the run. Invalid commands and failed
actions do not spend time.
