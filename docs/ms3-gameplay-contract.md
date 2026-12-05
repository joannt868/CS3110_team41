# MS3 shared gameplay rules and interfaces

## Gameplay rules

| Topic | Proposed behavior |
| --- | --- |
| Weather | Day 1 starts clear. At each in-game midnight, roll once for the new day: 60% clear, 25% rain, and 15% storm. Consecutive days can have the same weather. Rain is shown in the terminal and has no gameplay effect. |
| Storm damage | An exposed player loses 2 extra health per storm hour, in addition to normal hunger and thirst damage. An exposed storm hour prevents rest recovery. |
| Shelter | `craft shelter` places a shelter at the player's current location. Keep the existing limit of one shelter per run. It blocks storm damage at that location. Normal hunger and thirst rules still apply. |
| Pickaxe | `gather stone` takes one hour on success. It collects one stone without a pickaxe and up to two with one. With one stone left, collect one. With zero left, return the existing depletion error. |
| Timing | Apply the action before spending its hours. A new shelter protects during crafting, and movement uses the destination for exposure. Each hour uses the weather at its start. Failed actions spend no time and leave weather unchanged. |

## Shared interfaces

- **Erik — World and terminal.** Add `World.build` to place a shelter and `World.has_shelter` to check a location. Show the current weather and local shelter status in the terminal.
- **Joann — Crafting and gathering.** In `Game`, call `World.build` when shelter crafting succeeds, before time passes. Have `World.gather` accept an amount (default one) and report how much was collected. Request two only for stone with a pickaxe, and use the actual amount for inventory and display.
- **Trenton — Weather and survival.** Expose `Game.weather` and let tests supply a daily weather schedule. Use one random seed per run. After each successful action, check for shelter and pass any extra hourly storm damage to `Player.pass_hours`.

