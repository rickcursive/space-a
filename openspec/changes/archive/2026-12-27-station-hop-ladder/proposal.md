# Proposal

## Why

After the first undock the station settles at a new footprint and never moves again, so once the player has found it once the station is a fixed landmark for the rest of the run: the upgrade shop caps out and there is no reason to push deeper into the fog. Making the glide a repeatable hop on a widening ladder turns the station into a moving home base that keeps leading the player further out, and a warm/cold `Ping` action gives the player a way to hunt for it again without breaking the fog rules.

## What Changes

- **Every undock glides the station, not only the first.** Each `UNDOCK` of a run moves the station to a new 2x2 footprint and clears its old one, exactly as the first glide does today. The glide stays purely visual: no ticks, no resource cost, no fog revealed, input frozen while it animates, and the new footprint stays unseen until explored.
- **The hop distance climbs on a fixed ladder.** The glide reaches `32 + 16 * (hop - 1)` tiles from the current anchor (32, 48, 64, 80, ... with no upper cap). The reach comes from the number of glides the run has made so far, persisted with the run.
- **Destination and path rules are unchanged** apart from the reach: the destination is chosen deterministically from the world seed and the turn counter at undock on the depth-`reach` BFS frontier (or the deepest reachable layer when the frontier is empty); the path is the shortest cardinal path with unseen tiles passable and only known obstacle clusters of 3+ tiles blocking; the glide animates only through visible positions.
- **New `Ping` ability in the ability bar.** Slot `2` (today an empty reserved slot) gains the `Ping` action: armed and queued like `Scan`, it costs an action slot and a turn, resolves at the tile where it runs, reveals no tiles and marks no tile as visited. On resolution it shows a brief four-step warm/cold colour flash on the ship (cold / cool / warm / hot) based on the distance from the ping tile to the station anchor, so the player can steer toward the station through fog.
- The world tile mix is **not** changed: `seededTile` keeps its current thresholds for every coordinate.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `station-hub`: every undock glides the station instead of only the first; the glide reach is a fixed ladder `32 + 16 * (hop - 1)` driven by the run's hop count; destination, path, old-footprint clearing and fog-honest animation rules carry over with the ladder reach.
- `ability-bar`: slot `2` holds the new `Ping` ability; arming, reserving an action slot, committing and undo work like `Scan`; a queued ping is marked on the tile where it executes.
- `canvas-hud`: the ping resolves with a brief warm/cold colour flash on the ship.
- `state-persistence`: the station hop count is saved and restored with the run; the save version is bumped.

## Impact

- `src/Main.elm`: `Action` gains `Ping`; `Phase` gains a ping phase with a cue; `Model` and `SavedRun` gain the hop count (with `saveVersion` bump and `restoreRun`); `stationReach` becomes a function of the hop count; the undock handler always glides; ping distance-to-station classification; ability bar payload gains the `Ping` slot; `DrawView` gains the ping flash cue.
- `src/port.js`: draw the `Ping` slot icon and the cold/cool/warm/hot flash cue on the ship.
- `tests/GameTest.elm`: tests for the repeated glide and ladder distance, old footprint clearing on repeated hops, hop count persistence, `Ping` queuing/cost/no-reveal and its four colour steps.
- `openspec/specs/{station-hub,ability-bar,canvas-hud,state-persistence}/spec.md`: synced on archive.
