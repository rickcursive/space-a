# Tasks

## 1. Upgrade model and rules

- [x] 1.1 Add `Upgrades` record (`fuelTank`, `oxygenTank`, `actionSlots`) to `Model`, zero it in `init` and `startRun`; add track constants (`fuelTankMax = 5`, `oxygenTankMax = 5`, `actionSlotsMax = 2`, `fuelTankGain = 4`, `oxygenTankGain = 2`, `actionSlotGain = 1`) and derived `tankFuel`, `tankOxygen`, `actionLimit` helpers; verify with tests that a new run starts at level 0 and `PLAY AGAIN` resets upgrades.
- [x] 1.2 Add `upgradeCost` (3 parts at level 0, doubling per level), `canBuyUpgrade` (station screen, below max, enough parts) and `buyUpgrade` (deducts cost, raises level, leaves fuel/oxygen/turn/ship unchanged); verify tests for prices 3/6/12/24/48, disabled purchase when at max or unaffordable, and cap-only tank effect.
- [x] 1.3 Update `canRefuel`, `refuel`, both docking oxygen refill paths (`startTick` and `finishPhase`) and the HUD payload maxima to use `tankFuel`/`tankOxygen`; verify with tests that refuel and docking refill reach upgraded maxima and that current fuel/oxygen stays unchanged when a tank upgrade is bought.

## 2. Derived action limit

- [x] 2.1 Replace rule reads of the `maxActions` constant with `actionLimit model` (queue add, reachability budget, ability slot reservation, tutorial route and submit checks, toggleArmed, HUD payload); keep `maxActions = 4` for `scheduledAt`/world-gen; verify with tests for action limit 4, 5 and 6 on queue size, reachable tiles, Scan slot enablement and HUD `maxActions`, and that existing tutorial tests still pass.
- [x] 2.2 Verify `port.js` queue slot drawing and `hudLayout` follow `frame.hud.maxActions` with 5 and 6 slots (build and existing HUD tests; add a payload test for `maxActions`).

## 3. Station screen payload and button ids

- [x] 3.1 Extend `ButtonView`/screen buttons with an action `id` separate from `label`; update all existing screen buttons (`start`, `how-to-play`, `back`, `title`, `play-again`, `refuel`, `undock`, `end-run`) and make `updateScreen` dispatch on id; update `port.js` to send `screenBtn.id`; verify existing screen-button tests pass with ids.
- [x] 3.2 Extend `ScreenView` with station upgrade rows (`track`, `label`, `level`, `maxLevel`, `effect`, `cost`, `enabled`) and build them from the upgrade definitions in `drawView`, with `MAX` at max level and a disabled buy button when unaffordable; verify tests for row contents at level 0/1/max and after a purchase.
- [x] 3.3 Add the station `upgrade:fuel-tank`, `upgrade:oxygen-tank`, `upgrade:action-slots` actions to `updateScreen` calling `buyUpgrade`; verify tests that activating each enabled buy action buys the level and a disabled one changes nothing.

## 4. Station menu layout and drawing

- [x] 4.1 Rework `screenLayout`/`drawScreen` in `port.js` for the station panel: compact stat strip (`TURNS`, `PARTS`, `FUEL cur/max`, `O2 cur/max`), three upgrade rows (name, level/max, next effect, buy button with price), and a footer row with `REFUEL`, `UNDOCK`, `END RUN`; add the `/` glyph if `level/max` is drawn; verify with tests that the station payload produces the expected rows and labels.
- [x] 4.2 Add the fit-to-screen pass in `screenLayout` (reduce gaps/padding, shrink button height toward a tap floor, collapse effect text, wrap footer) so the whole panel stays inside the logical buffer at small and short window sizes; verify with tests at a short/narrow viewport that the layout height is within the buffer and every button rect is inside it and matches its hit area.
- [x] 4.3 Update help panel copy to mention station upgrades if needed and verify the build and help-screen tests pass.

## 5. Integration

- [x] 5.1 Run `devenv test` and `devenv shell --no-tui -- build` and verify all tests and the Elm build pass.
