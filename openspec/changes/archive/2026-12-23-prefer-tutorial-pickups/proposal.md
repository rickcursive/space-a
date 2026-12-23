# Proposal

## Why

The tutorial's guided route ranks the end tile's distance to the station above pending ring pickups, so when the O2 cluster and the fuel canister sit on the same side of the ship (for example top-left and bottom-left), the route queues one pickup and swings right toward the station, leaving the other pickup for a later turn. Because the route cannot come back over already queued tiles, the tutorial then spends extra turns and a longer path to collect the second pickup, even though a single turn can visit both.

## What Changes

- The guided route ranking prefers routes that visit more pending ring pickups (O2 or fuel) over routes that end closer to the station. Concretely the order becomes: fill the remaining action slots (longest route), most pending ring pickups visited, end tile closest to the station, earliest pickup step, then path order.
- With both pickups on the left of the ship (one top-left, one bottom-left), the route now turns up and around the left column to collect both in one turn (top, left, down, down) instead of going left then swinging right toward the station.
- The route still fills the remaining action slots, stays inside the known tiles before the first Scan, never revisits the ship's tile or an already queued tile, and still falls back to station distance when pickups tie.
- Out of scope: the Scan slot/target steps, cues, cockpit staging, action limit, and the general tile-navigation pathfinding (`pathActions`).

## Capabilities

### New Capabilities

- None.

### Modified Capabilities

- `tutorial`: the Path step requirement (guided route ranking) now prefers pending ring pickups before station distance; its scenarios for the pickup preference and the bottom-left fuel turn are updated and a scenario for pickups on the top-left and bottom-left is added.

## Impact

- `src/Main.elm`: reorder the comparison in `rank` inside `tutorialRoute`.
- `tests/GameTest.elm`: update the guided-route test that ranks station distance before pickups and add a regression test for the top-left and bottom-left pickup layout.
- `openspec/specs/tutorial/spec.md`: synced when the change is archived.
- No new dependencies, no new ports, no changes to `src/port.js`.
