# Installation and usage

These instructions support macOS on Apple Silicon. They were tested on macOS
26.6.2 with OCaml 5.3.0, Dune 3.24.2, and Opam 2.5.2.

## Prerequisites

Install the following tools before starting:

- Git
- Opam 2.5 or later
- A C compiler and standard build tools

On macOS, Homebrew can install Opam and the build tools:

```sh
brew install opam
```

Follow Homebrew's installation instructions if Homebrew is not already
installed. macOS may prompt for its developer tools during setup.

If Opam has not been initialized on the machine, initialize it once:

```sh
opam init --bare -a -y
```

Do not put `sudo` before any `opam` command. If Opam reports that its package
repository is out of date, update it before creating the switch:

```sh
opam update
```

Linux users should install Opam and the standard build tools with their
distribution's package manager. Windows users should use Ubuntu through WSL2;
inside Ubuntu, run:

```sh
sudo apt install opam zip unzip build-essential
```

These platforms have not been part of the verified setup for this project.

The game does not require an external service, data download, password, or
runtime asset.

## Fresh setup

Run the clone command from the directory where you keep projects:

```sh
git clone https://github.com/joannt868/CS3110_team41.git
cd CS3110_team41/island_survival
```

Create a fresh switch for this project and activate its environment:

```sh
opam switch create cs3110-team41 ocaml-base-compiler.5.3.0
eval $(opam env)
```

Confirm that the new switch is selected and uses OCaml 5.3.0:

```sh
opam switch list
ocamlc -version
```

The selected switch should be `cs3110-team41`, and `ocamlc -version` should
print `5.3.0`.

Install the project tools and test dependency:

```sh
opam install dune ounit2
eval $(opam env)
```

All remaining commands in this document should be run from the
`CS3110_team41/island_survival` directory.

## Build and test

Build the game with:

```sh
dune build
```

Run the automated OUnit test suite with:

```sh
dune test
```

The test suite checks resource stocks, world routes and gathering, player
survival statistics, crafting, game transitions, command parsing and display,
and deterministic weather behavior. A successful run returns to the shell
without an error.

## Run the game

Start a game with a randomly generated weather seed:

```sh
dune exec bin/main.exe
```

The game starts at the Beach with full health, hunger, and thirst. Type
`help` to see the available commands. Commands include movement, gathering,
crafting, eating, drinking, resting, status, recipes, actions, and quit.

For a repeatable weather schedule, provide an integer seed:

```sh
dune exec bin/main.exe -- 6
```

## Example run

The following smoke test starts a deterministic game, displays the initial
status, moves to the Forest, gathers berries, eats one, and quits:

```sh
printf 'status\nmove forest\ngather berries\neat\nquit\n' \
  | dune exec bin/main.exe -- 6
```

The output should show the initial Beach status, then successful messages for
moving to the Forest, gathering one berry, and eating it. The final output
should contain a survival summary after `quit`. Exact hour and statistic
values may vary only if the command sequence or seed is changed.

## Fresh-install verification

Before submission, a teammate other than the author of these instructions
should follow this document from a fresh clone and a fresh Opam switch. Record
the result here:

| Tester | Operating system | OCaml version | Result |
| --- | --- | --- | --- |
| _To be completed_ | _To be completed_ | _To be completed_ | _To be completed_ |

The tester should confirm that `dune build`, `dune test`, and the example run
all work without relying on files or packages outside the documented setup.
