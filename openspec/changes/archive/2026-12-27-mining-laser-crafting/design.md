# Design

## Context

See proposal.md - Why. The relevant current shape of the code:

- The world is a pure function of the seed and coordinate: `tileAtWithIndexAt` (`src/Main.elm:602`) resolves `Station`, else `cleared` → `Empty`, else start tile → `Empty`, else starting ring, else corridor index (`corridorTile`, `src/Main.elm:627`), else `seededTile` (`src/Main.elm:645`, `modBy 100`: 15 debris, 5 fuel, 5 oxygen, 75 empty). Only two overlays exist: `collected` and `cleared`.
- Actions are `North | East | South | West | Scan | Ping`. Scan and Ping are committed through the ability bar, targeting a tile the ship ends on, and execute with no fuel cost. `stepWithEvents` (`src/Main.elm:3165`) is the single rule step.
- The render payload sends a 2-char tile code per tile (`tileCode`, `src/Main.elm:5110`, plus a rock variant digit) to `src/port.js`, which draws the world, minimap and map from it.

## Goals / Non-Goals

**Goals:**
- Remove the `Salvage` tile kind and every pickup path; supply comes only from mining.
- Add a Laser ability that targets a blocking tile from an adjacent passable tile.
- Mineable tiles deplete over a deterministic number of hits and become empty space.
- Yields are deterministic from seed, coordinate and hit index, so saves and tests are stable.

**Non-Goals:**
- Crafting, raw resource cargo, recipes or an inventory.
- Asteroids, planets, sites or any new multi-tile landmark.
- Rebalancing the station economy (refuel price, upgrade prices) beyond removing pickup parts.
- Changing the station glide ladder or the corridor guarantee beyond clearing blocking mineables.

## Decisions

### Tile kind model
`Tile` becomes `Empty | Debris | MineableDebris | Ice | Station`. Salvage is removed. `blocksMovement` is true for `Debris`, `MineableDebris` and `Ice`.

`seededTile` switches from `modBy 100` to `modBy 40` (units of 2.5%): `< 28` empty (70%), `< 34` debris (15%), `< 36` mineable debris (5%), `< 38` ice (5%). Note the old 5% drops are removed, so the 70% empty absorbs them.

Alternative: keep `modBy 100` and test two thresholds for the 2.5% bands; rejected because a single finer modulus is simpler and still exactly resolves every band.

### Where mining state lives
Initial cycles per mineable tile are a pure function of seed and coordinate: `initialCycles seed c = 1 + modBy 3 (hash seed c.x (c.y + 101))` (1–3). Remaining cycles are `initialCycles - hits`, where `hits : Dict ( Int, Int ) Int` keeps the number of laser hits per tile in the model and in `SavedRun`. A tile with `hits >= initialCycles` resolves to `Empty` (it can be handled through the existing `cleared` set at resolution time, or by a `minedOut` predicate; use a single `minedOut` helper that checks `hits`).

The yield roll for hit number `n` (0-based) is `hash seed (c.x * 31 + n) (c.y * 17 + 7)`:
- MineableDebris: `modBy 2 == 0` → +1 part, else nothing.
- Ice: `modBy 4 < 2` → +2 oxygen, else +8 fuel (50/50; use two of four buckets).

Alternative: store remaining cycles per tile directly in the dict. Rejected: storing hit counts keeps the dict append-only and lets the pure initial value be recomputed for any tile.

### Laser as a queue action
`Action` gains `Laser` (no direction needed: the target tile is adjacent to the ship at execution time). Committing with Laser armed on a mineable tile computes the shortest path from the queue end to any tile adjacent to the target (cardinal, avoiding known blockers), appends the path moves, then `Laser`. The targeted tile is not stored in the action; at execution the laser hits the mineable tile among the ship's four neighbours chosen deterministically (e.g. the one nearest the stored hovered commit — but since the action has no direction, prefer a deterministic scan order over the four neighbours and hit the first known mineable tile; if none, the action is a no-op).

Better alternative: make `Laser` carry the targeted tile — `Laser Coord` — so execution is unambiguous and the marker draws on the targeted tile. This changes `Action` to a parameterised constructor and the queue encoder/decoder and the marker code. Recommended, because four neighbour order would be ambiguous when two mineables are adjacent.

### Delivery of yields
A laser hit is resolved inside `stepWithEvents` as an event `Mined Coord (Maybe Yield)` (yield = part/oxygen/fuel/none), added to `Event` for the execution phase so the renderer can show the mining cue. Fuel, oxygen and parts are updated by the same rule step so instant and timed resolution match (turn-queue spec: final state matches instant resolution).

### Target selection while Laser is armed
`tile-navigation` reachable highlight currently excludes known debris as destinations. With Laser armed, known mineable tiles adjacent to a reachable tile become selectable targets. Implement by widening the armed-ability target set in the commit path (click on mineable while Laser armed): compute adjacent tiles of the clicked tile that are within the reachable set; if any, commit. Non-mineable debris stays unselectable.

### Persistence
`SaveVersion` is bumped by one. `SavedRun` gains `mined : Dict ( Int, Int ) Int` (or the hit-map encoded like `cleared`/`collected` with a list of `[x, y, hits]`). Old saves are ignored by the existing version check.

### Renderer
Tile codes: Empty `1`, Debris `2`, MineableDebris `6`, Ice `7`, Station `5`. Remove codes `3` (fuel) and `4` (oxygen) and their sprite draws. Add `drawMineableDebris`, `drawIce`, and a small hit marker for remaining cycles. Add a Laser icon (slot 3), a laser marker kind for committed/armed preview, and a mining cue in `drawCue`. The minimap and map reuse the same codes.

### Static tutorial block and scripted tutorial
After the first implementation pass the tutorial had to be deterministic, so the starting block is static for every seed: ring ice at `(-1,-1)`, mineable debris at `(1,1)`, the other six ring tiles empty (`startingRing`, constants `ringIceCell`/`ringMineableCell`). The corridor route avoids the two ring mineables (`walkCandidates`, `straightLegTiles`), so the ring placement never blocks the corridor. The two tutorial tiles are scripted: the ring ice has 3 cycles and yields oxygen, fuel, oxygen; the ring debris has 2 cycles and always yields 1 scrap.

The tutorial follows a fixed script instead of the ranked walkable route: turn 1 path `(0,-1)` → laser slot → mining dialogue → three manual ice lasers (each arm + click queues one `Laser ringIceCell`), O2/fuel cues after the first hit; turn 2 salvage path `(0,0)` then `(0,1)` → two debris lasers with the scrap cue after the first; turn 3 scan, with the scan dialogue opening when Scan is armed. New steps: `TutorialLaserSlot/TutorialLaserTarget`, `TutorialSalvagePath/TutorialSalvageLaserSlot/TutorialSalvageTarget`; new cues `CueMining`, `CueScrap`. The currency is labelled scrap (`SCR` in the cockpit).

## Risks / Trade-offs

[Supply starvation] → Densities and rolls are intentionally tight; tuning is the cycle count and roll, not code structure. Documented in the proposal.
[Ambiguous laser target when two mineables are adjacent] → `Laser Coord` carries the target.
[Save compatibility] → Version bump invalidates old saves; the tolerant loader already ignores mismatches.
[Corridor guarantee broken by new blocking kinds] → The corridor avoids the static ring mineables and clears blocking seeded tiles in `corridorTile`.
