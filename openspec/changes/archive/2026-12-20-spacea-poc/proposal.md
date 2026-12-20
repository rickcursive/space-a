# Proposal

## Why

We want a small, playable proof of concept that tests the core mechanics and core loop of
Spacea: a turn-based 2D space exploration game. The PoC proves that pre-programming an action
queue, resolving it, and ticking the world creates a fun, tense decision loop before building
any larger systems or art pipeline.

## What Changes

- Add a browser-based 2D game written in Elm, with HUD/layout in elm-css and the pixel-art
  viewport drawn on Canvas 2D through a single outgoing port.
- Add an infinitely large, seed-deterministic tile grid with unique integer coordinates; tile
  content is derived from `(seed, x, y)`.
- Add fog of war with two tile states: unseen and visited (scanning marks tiles visited permanently).
- Add turn-based action queue: each turn the player submits up to N actions
  (`North`, `East`, `South`, `West`, `Scan`); actions resolve in order, then the world ticks
  once.
- Add world tick hooks: fuel and oxygen decrease by one per world tick.
- Add PoC tile kinds: empty space, debris, salvage (fuel or oxygen), and the station at a fixed
  offset from the ship's start. Win by docking at the station with fuel and oxygen above zero;
  lose if either reaches zero.
- Add the Elm toolchain to the devenv environment and a minimal test setup for the pure Elm
  logic.

## Capabilities

### New Capabilities

- `world-grid`: seeded, infinite, coordinate-addressed tile grid and tile generation.
- `fog-of-war`: unseen and visited tile visibility, including the 8-neighbour scan ring that persists.
- `turn-queue`: per-turn action queue (up to N actions), ordered resolution, and world tick.
- `world-tick`: world tick hooks such as fuel and oxygen consumption.
- `poc-scenario`: PoC tiles (empty, debris, salvage, station), docking win condition, and loss
  on depleted fuel or oxygen.

### Modified Capabilities

_None._

## Impact

- `devenv.nix`: add the Elm toolchain and elm-css tooling to the development shell.
- New Elm application source and test suite.
- `AGENTS.md` / `docs/setup.md` updated if the development commands or required tools change.
