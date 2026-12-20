# Tasks

## 1. Oxygen bubble sprite

- [x] 1.1 In `src/port.js`, add a 16x16 `oxygenMask` (three-bubble gas cluster: one large and two smaller bubbles, light highlight, mid body, dark shadow, 1px outline) and an `oxygenColors` tone map derived from the cyan `#3fb6d8` family, and route `kind === "oxygen"` tiles in the tile drawing loop to a `drawOxygen(x, y)` helper that fills the dark tile base and calls `drawMask`; verify `devenv shell --no-tui -- build` succeeds and in the dev server (`devenv shell --no-tui -- dev`) an oxygen tile reads as a bubble cluster at 2x and 3x scale
- [x] 1.2 Verify oxygen tiles are visually distinct from debris, the ship, and path arrows/overlays, and that pickup/flash cues still render on top of the sprite

## 2. Fuel canister sprite

- [x] 2.1 In `src/port.js`, add a 16x16 `fuelMask` (vertical canister: cap/neck, body with a horizontal band, light left highlight, mid body, dark right shadow, 1px outline) and a `fuelColors` tone map derived from the amber `#e0a030` family, and route `kind === "fuel"` tiles to a `drawFuel(x, y)` helper that fills the dark tile base and calls `drawMask`; verify `devenv shell --no-tui -- build` succeeds and in the dev server a fuel tile reads as a canister at 2x and 3x scale
- [x] 2.2 Verify fuel and oxygen sprites are clearly distinguishable from each other and from rocks, and that no tile kind still renders as a flat fill except `empty` and `station`

## 3. Integration checks

- [x] 3.1 Run `devenv test` and verify all existing Elm tests still pass unchanged (no `Main.elm` or test changes expected)
- [x] 3.2 In the dev server, play a short turn that picks up a fuel tile and an oxygen tile and verify the salvage cue (`+2`, gauge flash) and the sprites look correct at both 2x and 3x scale, with no leftover flat squares
