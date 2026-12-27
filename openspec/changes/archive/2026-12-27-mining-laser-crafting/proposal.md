# Proposal

## Why

Fuel and oxygen salvage tiles make life support a scanning-and-collecting game: supply is free to pick up and scattered evenly across the seeded world, so the clocks only bite when the player wanders aimlessly. Long term the player should produce fuel and oxygen instead of finding them, starting by harvesting raw materials with a tool and removing the free drops.

## What Changes

- **BREAKING** Remove the fuel and oxygen salvage tiles entirely: no seeded drops, no corridor salvage, no starting-ring pickups, no `Salvage` tile kind, no pickup cue. Fuel and oxygen are no longer obtained by moving onto a tile.
- Add a **Laser** ability in ability slot 3: a targeted ability like `Scan` and `Ping`, costs 0 fuel and one action slot, and is committed on a **mineable tile** (the ship paths to an adjacent tile and fires).
- Split blocking rock into two tile kinds:
  - **debris** (15%): blocks movement, the laser does nothing to it.
  - **mineable debris** (5%): blocks movement, takes 1-3 laser hits; each hit has a 50% chance to yield 1 salvage part.
- Add **ice** (5%): blocks movement, takes 1-3 laser hits; each hit has a 50% chance to yield either +2 oxygen or +8 fuel (50/50).
- Each mineable tile carries a deterministic remaining-cycle count; a hit decrements it, the yield roll is deterministic per hit, hits are saved, and a tile at 0 cycles becomes empty space (which opens paths).
- The starting ring holds one mineable debris tile and one ice tile (other ring tiles empty) instead of a fuel and an oxygen pickup, and the tutorial's two bar-reveal steps move to lasering those ring tiles.
- Supply is kept **tight**: mining everything you pass still runs well below consumption, so the station (free oxygen refill, paid fuel refuel, upgrades) stays the primary supply and excursions stay short. Cycle counts are the knob for later tuning.

## Capabilities

### New Capabilities
- `mining`: the Laser ability, mineable tile cycles and depletion, deterministic yield rolls (parts, oxygen, fuel), and ice and mineable-debris tile kinds.

### Modified Capabilities
- `world-grid`: tile kind set (empty, debris, mineable debris, ice, station); seeded distribution 70/15/5/5; drop the corridor-salvage and starting-ring-salvage requirements; starting ring holds one mineable tile of each kind; blocking mineables are cleared from the corridor like debris.
- `poc-scenario`: remove salvage resource tiles and "Salvage restores resources"; ice and mineable debris restore resources through mining; empty space/debris/blocking rules unchanged.
- `world-tick`: fuel per move, oxygen per tick, empty-fuel stall unchanged; note that mining costs no fuel and mining does not itself tick.
- `ability-bar`: slot 3 holds `Laser`; laser targets a mineable tile rather than a passable tile; arming reserves one slot and costs no fuel; laser keyboard shortcut `3`.
- `canvas-hud`: remove fuel/oxygen salvage tile sprites and pickup cues; draw mineable debris, ice and non-mineable debris distinctly (and a mining cue).
- `station-hub`: no salvage-tile part grant; parts come from mining debris; station refill/refuel/upgrades unchanged.
- `tutorial`: bar reveal and cues triggered by mining ring tiles instead of clicking pickups; path step prefers pending ring mineable tiles.
- `game-flow`: help text describes mining for fuel/oxygen instead of collecting salvage.
- `state-persistence`: persist mined tile hit counts / depleted tiles; save version bump.

## Impact

- `src/Main.elm`: `Tile` type (drop `Salvage`, add mineable debris and ice), `seededTile` distribution with a finer modulus (`modBy 40`), removal of `startingRing` salvage, `corridorSalvage`, `pickupAmount` and pickup handling in `moveWithEvents`; new `Laser` action, targeting and queue commit, mining resolution and events, tile-cycle state and save encoding.
- `src/port.js`: tile codes and sprites for mineable debris and ice, removal of fuel/oxygen tile sprites and pickup cue, laser icon, marker and cue, minimap/full-map codes.
- `tests/GameTest.elm`: update distribution, ring, corridor, persistence and ability tests; add mining tests.
- OpenSpec specs listed above.
