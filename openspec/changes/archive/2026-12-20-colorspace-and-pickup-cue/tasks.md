# Tasks

## 1. Palette rework in `src/port.js`

- [x] 1.1 In `src/port.js`, recolour the sprite tone maps: `shipColors` to a red hull (`o #0e141f`, `l #ff9a8a`, `m #e0504a`, `d #9c2f33`, canopy `c #7fd8ff`, stripe `r #f4f8ff`), `stationColors` to yellow (`o #3a2c10`, `l #ffe9a0`, `m #e6c04a`, `d #a9862c`), `fuelColors` to dark green (`o #0f2a1c`, `l #7fc48f`, `m #3f8f5a`, `d #255c3c`), and leave `oxygenColors` unchanged; set `hudColors.fuelFill` to `#3f8f5a` and leave `oxygenFill`/`gaugeFill`/`menuBorder` cyan. Verify with `devenv shell --no-tui -- build` and by eyeballing the sprites in `devenv shell --no-tui -- dev`.
- [x] 1.2 Verify in the dev server that the red ship, yellow station, dark green canister and cyan oxygen cluster are all mutually distinguishable, that the docked rocket stays readable over the station ring, and that the fuel gauge matches the canister while the oxygen gauge stays cyan.

## 2. Salvage pickup cue

- [x] 2.1 In `src/Main.elm`, add `resource : String` to `CueView`, populate it from `SalvagePhase resource _` as `"fuel"` / `"oxygen"` (empty for the other cue kinds), and lengthen `salvageDuration` from 200 to 300; verify with `devenv shell --no-tui -- build`.
- [x] 2.2 In `src/port.js`, draw the salvage ghost sprite (matching `fuelMask`/`oxygenMask` + tone map, rising `Math.floor(progress * 8)` px, fading via `ctx.globalAlpha = 1 - progress`) and the resource-coloured "+2" (`#7fc48f` fuel, `#a6ecff` oxygen); draw the ghost after the ship so it is not hidden under the rocket; verify in the dev server that a fuel and an oxygen pickup each show their sprite and coloured "+2" for the full phase.
- [x] 2.3 In `tests/GameTest.elm`, add a test that the salvage cue carries the collected resource (`"fuel"` or `"oxygen"`) alongside the existing gauge-flash test, and verify `devenv test` passes.

## 3. Integration checks

- [x] 3.1 Run `devenv shell --no-tui -- build` and `devenv test` and verify both pass.

## Workflow follow-up

- Archive the change after review with `openspec-archive-change`.
