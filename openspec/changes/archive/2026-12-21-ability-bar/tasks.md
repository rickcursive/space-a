# Tasks

## 1. Model and game rules

- [x] 1.1 Remove the tile popup menu from `src/Main.elm`: `Model.menu`, `MenuView`, `menu` in `FrameView`, `MenuScan`, `MenuUndo`, `MenuAction`, `menuButtons`, `menuOptionView`, `menuMessage`, the `menuAction` port and subscription, the menu branches in `tapTile`/`undoAction`/`submit`/`beginExecution`/`drawView`. Verify `devenv shell --no-tui -- build` compiles.
- [x] 1.2 Add armed ability state to `Model` (`armed : Maybe Action`) with an `AbilitySlot Int` message: slot 1 arms/disarms `Scan` (enabling interactive mode and clearing hover), slots 2-4 are no-ops, arming is refused when the queue is full, not playing, executing or in dialogue, and submit/execution/mode-off/commit disarm. Verify with `devenv test` tests for arming, disarming, disabled-when-full and disarm-on-submit.
- [x] 1.6 Make interactive movement mode always on while playing: `init` starts interactive, `submit` keeps it on while playing, finishing a turn re-enables it while playing, the ship-tile tap no longer toggles it off, and `markQueueChanged` is removed. Verify with `devenv test` tests for always-on start, staying on after a turn and after submit, and the ship-tile tap keeping it on.
- [x] 1.7 Let a ship-tile tap with a non-empty queue act as a normal destination selection, queueing the path from the queue end back to the ship tile (plus the armed ability when armed); with an empty queue the ship-tile tap still clears the hover or commits an armed ability in place. Verify with `devenv test` tests for the return-path queue and path-plus-scan on the ship tile.
- [x] 1.3 Reduce the reachable budget by one while an ability is armed in `reachableCells`, so highlight, borders and pathfinding use `N - k - 1`. Verify with `devenv test` tests for the reduced reachable set, only-origin when `k = N - 1`, and unreachable targets staying target-only.
- [x] 1.4 Commit an armed ability from `tapTile`: append the path moves followed by `armed` and disarm, and when the queue is empty let a ship-tile tap commit `[armed]` instead of toggling interactive off. Verify with `devenv test` tests for path+scan commit, in-place scan on the ship tile, undo removing only the scan, and queue-order resolution.
- [x] 1.5 Add ability markers to the draw view (`marks` for committed scans at the tile where each scan runs, and a hover marker on the hovered reachable tile while armed) and verify with `devenv test` payload tests that `[East, Scan, East]` marks the tile after one east move.

## 2. Cockpit HUD and renderer

- [x] 2.1 Replace `HudView.actions` with four ability slots (`key`, `ability`, `armed`, `enabled`) and update `drawView` so slot 1 is Scan (disabled when the queue is full, executing or not playing), slots 2-4 are empty/disabled, and `undoEnabled`/`submitEnabled` keep working. Verify with `devenv test` HUD payload tests.
- [x] 2.2 Draw the ability bar in `src/port.js`: four numbered slots with the scan icon (and armed highlight), a big red Submit button filling the rest of the row, the Undo button beside the queue slots, no N/E/S/W/Scan buttons; keep the 48 px wide bar and 88 px narrow bar with 24 px controls and row wrapping. Verify visually in the browser via `devenv shell --no-tui -- dev` at wide and narrow widths.
- [x] 2.3 Update `port.js` hit-testing to send `hudAction` for slot labels `1`-`4`, `Undo` and `Submit`, ignore disabled slots, and remove `menuLayout`, `menuColors`, `lastMenu` hit-testing and the menu draw pass. Verify slot clicks, Submit and Undo in the browser.
- [x] 2.4 Draw the ability markers from `frame.marks` in `port.js` (scan icon on marked tiles, bright for committed and dim for hover). Verify in the browser that an armed hover shows the icon on the hovered tile and a committed scan shows it on the tile where it runs.

## 3. Keyboard and text

- [x] 3.1 Add the `keyAction` port and a `keydown` listener in `port.js` mapping `Digit1`-`Digit4`/`Numpad1`-`Numpad4` to `"1"`-`"4"` and `Space` to `"submit"` with `preventDefault()`, and handle `KeyAction` in `src/Main.elm`: digits activate ability slots, `"submit"` advances the active dialogue or submits when playing and not executing, and all shortcuts are ignored on title/help/result screens and during execution. Verify with `devenv test` tests for digit arming, empty-slot no-op, Space submit, Space dialogue advance and screen/execution lockout.
- [x] 3.2 Update the `ScreenHelp` lines in `src/Main.elm` to describe tapping tiles to navigate, the ability bar and keys `1`-`4`, and `SPACE`/red Submit, and verify the existing help-text test is updated and passes.

## 4. Tests and verification

- [x] 4.1 Update `tests/GameTest.elm` for the removed tile menu: delete the menu tests and replace them with ability-bar, reduced-budget, marker and keyboard tests; update the HUD payload tests (`abilities` instead of `actions`) and the help-text test. Verify with `devenv test`.
- [x] 4.2 Run `devenv shell --no-tui -- build` and `devenv test` and verify both succeed, then check the cockpit and keyboard flows manually in the browser at wide and narrow widths.
