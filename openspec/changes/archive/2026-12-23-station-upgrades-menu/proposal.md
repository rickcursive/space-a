# Proposal

## Why

Salvage parts currently have a single sink: `REFUEL` for 3 parts, so docking is a
pause screen rather than a progression loop. The endless extraction game needs
something to spend parts on that changes how the ship plays, and the station
panel has to hold those purchases without growing past a small screen.

## What Changes

- **Ship upgrades.** Salvage parts can be spent at the station on three
  run-scoped, level-based upgrades:
  - **Fuel tank** — up to 5 levels, each raises max fuel by 4 (42 -> 62).
  - **Oxygen tank** — up to 5 levels, each raises max oxygen by 2 (8 -> 18).
  - **Action slots** — up to 2 levels, each raises the per-turn action limit by
    1 (4 -> 6).
  A tank upgrade raises the cap only; current fuel/oxygen is unchanged. Oxygen
  refills and `REFUEL` fill to the upgraded cap. Upgrades reset on a new run
  (`START`/`PLAY AGAIN`).
- **Doubling price.** Every upgrade level costs 3 parts at level 0 and doubles
  per level: 3, 6, 12, 24, 48. A purchase is disabled at max level or with too
  few parts.
- **Overhauled station menu.** The station panel becomes one fixed-layout
  panel: a compact stat strip, three upgrade rows (name, level/max, next
  effect, buy button with price), and a footer row with `REFUEL`, `UNDOCK` and
  `END RUN`. It lays out to fit the logical buffer at any window size without
  scrolling or clipping, stepping down spacing/button size and collapsing
  details as needed.
- **Action limit is no longer a fixed constant.** `maxActions` becomes the
  base 4 plus the action-slot upgrade; queue limit, reachability, ability slot
  reservation, tutorial, and the HUD slot count all use the derived limit.
- **Screen buttons carry an action id.** Menu buttons send a stable action id
  rather than their visible label, so upgrade rows and price-bearing labels do
  not collide in screen dispatch.

## Capabilities

### New Capabilities
- `ship-upgrades`: the run-scoped upgrade levels (fuel tank, oxygen tank, action
  slots), their effects, doubling costs, purchase gating, and reset on a new run.

### Modified Capabilities
- `station-hub`: the station screen shows the upgrade rows alongside refuel;
  oxygen refill and refuel fill to the upgraded tank caps; upgrade purchases
  spend salvage parts.
- `canvas-hud`: the station panel layout fits any window without scrolling;
  screen buttons and hit-testing carry action ids; HUD gauges and queue slots
  reflect upgraded maxima.
- `turn-queue`: the turn action limit N is the base limit plus the action-slot
  upgrade rather than a fixed constant.

## Impact

- `src/Main.elm`: new `Upgrades` record on `Model` and `tankFuel`/`tankOxygen`/
  `actionLimit` helpers; `maxActions` call sites use the derived limit;
  `canBuyUpgrade`/`buyUpgrade`; `ScreenView` payload and button action ids;
  station screen lines; help copy.
- `src/port.js`: `screenLayout` for the station panel with fit-to-screen
  stepping and upgrade rows; button hit-testing sends ids; slot/queue layout
  uses the HUD payload's action limit.
- `tests/GameTest.elm`: upgrade purchase/effect/gating tests, station menu
  button tests, action-limit tests.
- `openspec/specs/`: synced main specs on archive.
