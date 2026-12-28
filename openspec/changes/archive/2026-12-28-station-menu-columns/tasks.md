# Tasks

## 1. Station layout model (Elm)

- [x] 1.1 Replace `StationLayout`'s text-row fields (`stats`, `rowLabels`, `rowLevels`, `rowEffects`, `separators`) with `wallet : Maybe PlacedWallet` and `rows : List StationRow`, and give `PlacedButton` a `price : Maybe Int`; verify `devenv test` compiles (tests using the old fields will need the following tasks).
- [x] 1.2 Rework `stationRows`/`UpgradeRowView` into fuel, oxygen, slots and scanner rows carrying `level`, `maxLevel`, `cost`, `enabled`, with no `effect` text; verify new tests assert fuel `1/5` price 6, oxygen `0/5` price 3, slots `0/2` price 3 and scanner `0/4` price 5 at 10 scrap.
- [x] 1.3 Emit one whole-row buy button per upgrade view (`upgrade:<id>`), `REFUEL` carrying `price = Just 3`, `UNDOCK` `Nothing`, and remove the station's `lines` stat strip; verify tests assert 6 buttons, no overlapping rects, `REFUEL` enabled/disabled cases and price 3.
- [x] 1.4 Keep `stationLayout` width/height fitting with the new content and a header wallet row, including the narrow phone tier (gauge cells, amount/glyph dropping); verify the 1280x720, 390x300 and 320x160 fit tests pass with every row and button inside the box.

## 2. Station screen painter (port.js)

- [x] 2.1 Draw the header wallet (`scrapMask` + count) and remove the `PARTS`/stat-strip drawing and the old station branch reading `rowLabels`/`rowLevels`/`rowEffects`; verify the station screen renders in `devenv shell --no-tui -- dev` with `scrap <n>` in the corner.
- [x] 2.2 Draw the fuel and oxygen rows with `fuelMask`/`oxygenMask`, `drawGauge`, the current amount and the `0/5` level; verify both rows show fill, amount, level and the price pill.
- [x] 2.3 Draw the action slots row (`Q` label plus `maxActions` empty cells, upgraded cells in accent border, `0/2` level) and the scanner row (`drawScanIcon`, `0/4`, price pill); verify the scanner row sits with the other rows and buying adds cells.
- [x] 2.4 Draw the shared price pill (`scrapMask` cropped ~12x11 + number, `MAX` when `price = Nothing`, dimmed when disabled) and show `REFUEL` with its 3-scrap price; verify an enabled, disabled and `MAX` pill each read correctly and `REFUEL` shows the glyph and `3`.
- [x] 2.5 Verify the panel renders with no text stat strip and no row names (`Fuel tank`, `Oxygen tank`, `Action slots`, `Scanner`) in the station screen tests' draw output.

## 3. Tests

- [x] 3.1 Update the station screen view tests (`tests/GameTest.elm`) for the new title/wallet/buttons expectations, including `scrap` wording instead of `PARTS`; verify `devenv test` passes.
- [x] 3.2 Update the station layout tests (alignment, fit, tappability, separators) to the row/pill geometry and add assertions that row buy rects cover their price pills; verify `devenv test` passes.
- [x] 3.3 Verify `devenv shell --no-tui -- build` succeeds.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Verify the archived result and commit code, synced specs and archived change together.
