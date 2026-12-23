# Proposal

## Why

Fuel and oxygen both drain by one on every world tick, so they hit zero on the same turn and only one clock really exists: a pickup of either resource just extends the same deadline. The long-term goal is an endless exploration game around the station, where range and time should be different constraints. Giving fuel a per-move cost and oxygen a per-turn cost makes the two gauges mean different things (moving burns fuel, hesitating burns air) and sets up a much larger fuel tank with bigger fuel pickups.

## What Changes

- **Two clocks.** Each successful ship move now consumes 1 fuel; the world tick no longer changes fuel. Oxygen still drains by 1 on every world tick. Scan, a move blocked by debris, and a stalled move cost no fuel.
- **Larger fuel tank, bigger fuel pickup.** Starting amounts become fuel 42 and oxygen 8 (was 8 and 8). A fuel salvage tile restores 8 fuel; an oxygen salvage tile still restores 2 oxygen.
- **Empty tank stalls the ship.** With fuel at 0, a queued move leaves the ship in place and shows a stall cue instead of moving. The run is lost at the turn's world tick when fuel or oxygen is 0 and the ship is away from the station, as before; docking with an empty tank stays safe.
- **Corridor salvage is rescheduled for the two clocks.** Scheduled corridor salvage is derived from the per-move fuel cost and the per-turn oxygen cost, so a ship following the corridor at the full action limit per turn still reaches the station before either resource reaches zero, for any corridor length and starting amounts.
- **HUD reflects the new values.** Pickup cues show the actual amount gained (`+8` for fuel, `+2` for oxygen). Resource gauges fill proportionally to the starting tank instead of one cell per unit, so a 42-unit tank still shows as partially full. The world tick flashes only the oxygen gauge; a stalled move shows a stall cue at the ship.
- **Help text explains the two clocks.** The how-to-play panel says oxygen drains every turn and fuel drains every move.
- Out of scope: station upgrades and the endless progression economy, fuel cost for Scan or blocked moves, tank-size upgrades, and scalable salvage density away from the station.

## Capabilities

### New Capabilities
- None.

### Modified Capabilities
- `world-tick`: fuel is consumed per move instead of per tick; a move with zero fuel stalls; the tick still drains oxygen and checks loss.
- `poc-scenario`: salvage amounts are per resource (fuel +8, oxygen +2); depletion still loses at the tick away from the station.
- `world-grid`: scheduled corridor salvage is derived from fuel-per-move and oxygen-per-turn so a full-pace crossing still reaches the station.
- `canvas-hud`: pickup cue shows the resource's gain; gauges fill relative to the starting tank; tick flash and stall cue reflect the new clocks.
- `station-hub`: fuel pickup scenario uses the fuel pickup amount instead of +2.
- `game-flow`: how-to-play panel describes the per-turn oxygen and per-move fuel drain.

## Impact

- `src/Main.elm`: `tick` drains only oxygen; `moveWithEvents` spends fuel and stalls at zero; new stall event/phase; starting amounts and per-resource salvage amounts; `scheduledAt` re-derived; `drawView` pickup cue carries the amount; help panel copy.
- `src/port.js`: pickup cue text uses the cue amount; gauge fill proportional to the starting tank; stall cue drawing; tick cue flashes oxygen only.
- `tests/GameTest.elm`: tick, move, pickup, corridor schedule, docking and HUD cue tests updated for the two clocks and new amounts.
- `openspec/specs/`: synced main specs for the capabilities above.
