# Source acknowledgments

## AI assistance

Erik Mauricio(em882) used Codex to help implement the Resource and World modules and draft their OUnit tests. I reviewed the code, checked the expected test values by hand against the rates documented in resource.mli and world.mli, and can explain how it works. This assistance covered:
- `island_survival/lib/resource.ml`, `island_survival/lib/resource.mli`
- `island_survival/lib/world.ml`, `island_survival/lib/world.mli`
- `island_survival/test/test_island_survival.ml`

Codex also assisted with the terminal game and command parser interfaces/implementations, display, and their OUnit tests. This assistance covered:
- `island_survival/lib/game.ml`, `island_survival/lib/game.mli`
- `island_survival/lib/terminal.ml`, `island_survival/lib/terminal.mli`
- `island_survival/bin/main.ml`, `island_survival/test/test_game.ml`, `island_survival/test/test_terminal.ml`
- `README.md` 

Trenton Banks (tib24) used Claude (Anthropic) to help draft the Player module,
Resource.add, and their OUnit tests. I reviewed the code, checked the expected
test values by hand against the rates documented in player.mli, and can explain
how it works. This assistance covered:
- `island_survival/lib/player.ml`, `island_survival/lib/player.mli`
- `island_survival/lib/resource.ml`, `island_survival/lib/resource.mli` (`add`)
- `island_survival/test/test_player.ml`, `island_survival/test/test_island_survival.ml` (`add` tests)

Joann Tran (jt868) used ChatGPT to help write the four OUnit tests. This assistance covered:
- `island_survival/test/test_crafting.ml`


Joann Tran (jt868) used Codex to help connect shelters and pickaxes to gameplay, update gather feedback, and write integration tests.

Trenton Banks (tib24) used Claude (Anthropic) to help implement weather from
the MS3 gameplay contract and draft its OUnit tests. I reviewed the code,
checked the expected test values by hand against the contract's rates, and can
explain how it works. This assistance covered:
- `island_survival/lib/weather.ml`, `island_survival/lib/weather.mli`
- weather and storm damage in `island_survival/lib/game.ml(i)`, `extra_damage` in `island_survival/lib/player.ml(i)`, and the weather line in `island_survival/lib/terminal.ml(i)`
- the weather seed in `island_survival/bin/main.ml` and the weather section of `README.md`
- `island_survival/test/test_weather.ml` and the extra-damage tests in `island_survival/test/test_player.ml`

Joann Tran (jt868) used Codex to help implement the recipes and available-actions commands, update its help and documentation, and test recipe status in the terminal.
