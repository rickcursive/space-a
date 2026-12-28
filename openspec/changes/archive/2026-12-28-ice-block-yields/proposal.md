# Proposal

## Why

Ice is the only early-game source of fuel and oxygen, but a 50% whiff on a 1-3 hit block can make a promising ice vein yield nothing at all, and a single ice hit never pays out both resources. Reworking ice so it always yields, guarantees a strong opening, and ramps to a longer, varied block makes early ice mining reliable while keeping its total supply unpredictable.

## What Changes

- **Ice durability** rises from 1-3 hit cycles to 2-5 (seed-deterministic, same hash); minimum is 2. Mineable debris keeps its 1-3 cycles.
- **Ice never whiffs**: every laser hit on ice yields loot (100% loot chance).
- **First two ice hits**: each of the first two hits on an ice tile yields both resources at fixed amounts: +1 oxygen and +4 fuel (so the opening pair gives 2 oxygen and 8 fuel in total).
- **Remaining ice hits** (3rd hit onward, for ice with 3-5 cycles): each hit yields both resources with varied amounts: fuel 1-4 and oxygen 0-1, deterministic from seed, tile coordinate and hit index. Oxygen may roll 0.
- **Exhausting an ice block** (the hit that brings its remaining cycles to zero) SHALL also yield +1 scrap, in addition to that hit's oxygen and fuel.
- **Tutorial ring ice** at `(-1,-1)` follows the general rule: 3 cycles (unchanged), first two hits +1 oxygen and +4 fuel each, third hit the varied fuel 1-4 / oxygen 0-1 roll (no longer a fixed oxygen/fuel/oxygen script).
- **Multi-resource yield feedback**: a hit that yields both oxygen and fuel shows both gains (mining cue and pickup log) instead of one resource per hit; an exhausting ice hit also shows and logs its +1 scrap.

## Capabilities

### New Capabilities
(none)

### Modified Capabilities
- `mining`: ice hit yields (always yields; first two hits fixed +1 O2 and +4 fuel; later hits fuel 1-4 and oxygen 0-1; the exhausting hit also grants +1 scrap), ice hit-cycle range 2-5, tutorial ice follows the general rule, and yield outcome carrying both resource amounts and scrap.
- `canvas-hud`: mining cue and pickup log show both oxygen and fuel when one hit yields both (plus the +1 scrap on an exhausting ice hit).

## Impact

- `src/Main.elm`: `initialCycles` (ice range 2-5), `yieldFor` (ice yields both resources; deterministic fuel/oxygen amounts per hit), the `Yield`/`Mined`/`LaserPhase` event carrying amounts for both resources, `laserWithEvents` applying both gains, `logPickup`/log entries, `yieldAmount`/cue construction.
- `src/port.js`: floating cue and log rendering if they assume one yield per hit (may need two floats/entries per hit).
- `tests/GameTest.elm`: ice yield, durability, tutorial ice and pickup log/cue tests.
- OpenSpec specs listed above.
