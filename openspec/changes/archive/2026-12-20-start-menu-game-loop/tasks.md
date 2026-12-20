# Tasks

## 1. Screen state and run lifecycle in Elm

- [x] 1.1 Add `type Screen = Title | Help | Playing | Result` and `screen : Screen` on `Model`; add `startRun : Seed -> Model -> Model` that resets run fields (ship, heading, fuel, oxygen, queue, known, collected, turn, status, camera, pan, exec, hovered, menu, interactive) while keeping `viewport` and `prevFrame`; keep `init : Seed -> Model` on `Playing` so existing tests stay valid and add an `initialModel` on `Title`. Verify with `devenv test`: existing suite still passes and new tests in `tests/GameTest.elm` show `init 42` is `Playing` while `initialModel` is `Title`.
- [x] 1.2 Add messages `ScreenAction String`, `RequestSeed`, `SeedReceived Int` and an update path: `Start`/`Play again` send `requestSeed`; `SeedReceived seed` enters `Playing` on `startRun seed`; `How to play` enters `Help`; `Back` returns to `Title`; `Title` returns to `Title`. Gate `AddAction`, `RemoveAction`, `Submit`, `HoverTile`, `TapTile`, `MenuScan`, `MenuUndo`, `HudAction`, `MenuAction` to no-op unless `screen == Playing`. Verify with tests for each transition and for ignored input on `Title`, `Help` and `Result`.
- [x] 1.3 Move to `Result` only when turn execution finishes and the run outcome is `Won`/`Lost` (after the last phase completes, in the frame/exec path), not at submit time. Verify with a test that a turn ending in `Won`/`Lost` stays `Playing` while `exec /= Nothing` and becomes `Result` once execution clears.
- [x] 1.4 Keep `main` init on `Title` and ensure the frame handler still runs on `Result`/`Title` without starting execution; verify `devenv shell --no-tui -- build` succeeds.

## 2. Draw payload for menu screens

- [x] 2.1 Extend `DrawView` with a screen payload carrying `kind` (`title`/`help`/`result`/none), the outcome label and `turns` on result, the help lines on help, and the screen's `ButtonView` list; compute it in `drawView` from `model.screen` (title buttons `Start`, `How to play`; help `Back`; result `Play again`, `Title`) reusing the existing outcome wording. Verify with tests asserting the payload for each screen and that `hud`/`menu` remain as before on `Playing`.
- [x] 2.2 Expose `screenAction : (String -> msg) -> Sub msg`, `requestSeed : () -> Cmd msg` and `seedReceived : (Int -> msg) -> Sub msg` ports and wire them in `main` subscriptions/commands; verify `devenv shell --no-tui -- build` produces `elm.js` with the new ports and `port.js` can subscribe.

## 3. Canvas rendering and input for title, help and result

- [x] 3.1 In `src/port.js`, draw the title screen (SPACE-A title, `START`, `HOW TO PLAY`) and the help panel (goal and controls text, `BACK`) with the existing bitmap font and button drawing, sized for the narrow layout too; verify by running `devenv shell --no-tui -- dev` and checking the title and help screens at desktop and <720 px widths.
- [x] 3.2 Draw the result screen: keep drawing the frozen world and HUD, add a dim overlay and the centered panel with `DOCKED`/`GAME OVER`, turns taken, `PLAY AGAIN` and `TITLE`; verify visually that the world is visible behind a dimmed panel and the panel fits the canvas at both widths.
- [x] 3.3 Route pointer input for menu screens: when a screen payload is present, hit-test only its buttons and send the label over `screenAction`, send `tileHover null` on movement, and do not route to world/HUD/tile menu; verify with manual clicks (START, HOW TO PLAY, BACK, PLAY AGAIN, TITLE) and a pointer over the world on the title screen does nothing.
- [x] 3.4 Answer `requestSeed` in `port.js` with a non-negative random 31-bit integer and send it back over `seedReceived`; verify two consecutive runs from the title/result screens generate different maps (reload and play again show different debris/salvage layouts).

## 4. Tests and integration check

- [x] 4.1 Add tests in `tests/GameTest.elm` covering: title on load/initial model, start with a given seed resets the run, help open/back, result shown after execution with outcome and turns, play again with a new seed resets the run, title from result, input ignored outside `Playing`, and draw payloads for title/help/result. Verify `devenv test` passes.
- [x] 4.2 Run `devenv test` and `devenv shell --no-tui -- build` and manually exercise the full loop in `devenv shell --no-tui -- dev`: load -> title -> HOW TO PLAY -> BACK -> START -> win/lose a run -> result -> PLAY AGAIN -> TITLE.

## Workflow follow-up

- Archive the change after review and keep code, synced main specs and the archived change in one Conventional Commit (`feat(game): ...`).
