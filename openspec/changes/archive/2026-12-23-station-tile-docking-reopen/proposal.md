# Proposal

## Why

The station became a 2x2 footprint, so moving between its tiles while undocked is a normal move that triggers docking: the station screen should re-open. In the running game a move from one station tile directly into another does not re-open it; the menu only opens again after the ship leaves the footprint and comes back. The player therefore loses the station screen (refuel, upgrades, undock) for the rest of a turn spent on the footprint, and the single-turn path tests in `tests/GameTest.elm` do not catch this because they check `submit` rather than the frame-driven execution the game actually runs.

## What Changes

- Make every move that lands the ship on another station tile open the station screen after the turn's tick, including a station-tile-to-station-tile move executed by the frame-driven executor (`beginExecution`/`startNextPhase`/`finishPhase`), not only the synchronous `submit`/`resolve` path.
- Align the synchronous and frame-driven docking rules: a move between two different station tiles stops the queue, ticks once, refills oxygen and opens the station screen in both paths.
- Add regression tests covering the frame-driven execution (not just `submit`) for a station-to-station move, so the real game loop is the one under test.

Out of scope: any change to the station footprint, the station menu, undocking, or the save format.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `station-hub`: docking on arrival at a station tile is stated for the frame-driven turn execution as well as the rule-level resolution; a move between two station tiles always re-opens the station screen.

## Impact

- `src/Main.elm`: docking trigger and arrival detection shared by `resolve`/`submit` and `startNextPhase`/`finishPhase` (around `arrivedAtStation`, `startNextPhase`, `finishPhase`), and the station-screen open after the tick.
- `tests/GameTest.elm`: frame-driven station-to-station docking regression tests alongside the existing `submit`-based ones.
- `openspec/specs/station-hub/spec.md`: synced on archive.
