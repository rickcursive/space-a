# Tasks

## 1. Tile string encoding

- [x] 1.1 In `src/Main.elm` `cellCode`, drop the `hitsOn model.mined c == 0 -> "0"` branch for mineable tiles so the second digit is always `String.fromInt (remainingCycles model.seed model.mined c tile)`. Verify with `devenv shell --no-tui -- build`.
- [x] 1.2 Update `tests/GameTest.elm`: replace the "untouched mineable tiles encode damage state 0 whatever their durability" test with one asserting untouched mineable tiles encode their remaining cycle count (`2`-`5`), and update "ring mineables encode 60/70 unhit and their remaining count after a hit" to expect the ring tile's real remaining count before a hit. Verify with `devenv test`.

## 2. Renderer comments and state handling

- [x] 2.1 Update `src/port.js` comments in `renderTileLayer`, `drawMineableDebris` and `drawIce` to say the second digit is the remaining cycle count (`1`-`5`, `5` = intact, `1`-`4` = damaged). Confirm that a `5` digit draws the intact mask and `1`-`4` draw the damaged masks, with no logic change needed. Verify with `devenv shell --no-tui -- build`.

## 3. Integration check

- [x] 3.1 Run `devenv test` and `devenv shell --no-tui -- build` and confirm both pass.

## Workflow follow-up

- Archive the change after the implementation is verified.
