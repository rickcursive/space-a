# Tasks

## 1. Station screen footer without END RUN

- [x] 1.1 In `src/Main.elm` `drawView`'s `ScreenStation` branch, remove the `{ id = "end-run", label = "End run", enabled = True }` entry from `footer` so it holds only `Refuel` and `Undock`; verify with `tests/GameTest.elm` that the station screen payload lists `[("Refuel", …), ("Undock", True)]` and that the drawn station layout has no button whose id or label is `end-run` / `End run`
- [x] 1.2 In `src/Main.elm` remove the `"end-run"` branch from `updateScreen` and the `"end-run"` branch from `persistValue`; verify with tests that `ScreenAction "end-run"` on a docked station model leaves `screen == ScreenStation`, `status == Playing` and the queue untouched, and that `persistValue (ScreenAction "end-run") dockedRun (stepMsg (ScreenAction "end-run") dockedRun) == Nothing`
- [x] 1.3 Update the station footer layout tests in `tests/GameTest.elm` (footer button count assertions at `:2386` and `:2493`, the footer button list at `:4485`) for two footer buttons, and verify `devenv test` passes for the station layout group

## 2. Remove the voluntary run-end outcome

- [x] 2.1 In `src/Main.elm` remove the `RunEnd` type and its `RunEnded` constructor, the `endReason : RunEnd` field from `Model`, `SavedRun`, `init`, `seedOnly`, `snapshot`/`restoreRun`, the `"endReason"` encoder entry, `endReasonName`, `endReasonDecoder` and the `"endReason"` field read in `fullSaveDecoder`; keep `saveVersion = 2` so no saved run is discarded; verify with `devenv shell --no-tui -- build` and with tests that a saved run round-trips through encode/decode without an `"endReason"` field and that a v2 JSON string still containing `"endReason": "run-ended"` decodes successfully (unknown field ignored)
- [x] 2.2 In `src/Main.elm` make the result title constant `"GAME OVER"` in `drawView` (remove the `endReason` case) and remove the `endReason = RunLost` assignments at the loss sites; verify with tests that a lost turn reaches `ScreenResult` with `GAME OVER` and no code path sets any other result title
- [x] 2.3 Rewrite the tests that used `ScreenAction "end-run"` to reach the result screen (`tests/GameTest.elm:1492`, `:1525`, `:4528`, `:4550`, `:4871`, `:6448-6492`) so the result screen is reached by a lost turn (`loseRun` / `oxygen = 1` submit), and assert that the `RUN ENDED` title no longer exists; verify `devenv test` passes for the game-flow, persistence and station groups
- [x] 2.4 Update the persistence test names and assertions that mention `end-run` (`tests/GameTest.elm:6435`, `:6482`) to cover the lost-run and `TITLE` save clears only; verify `devenv test` passes for the state-persistence group

## 3. Docs and checks

- [x] 3.1 Check `docs/` and `AGENTS.md` for any mention of `END RUN`, `RUN ENDED` or `endReason` and update them if present; verify no stale references remain with a search
- [x] 3.2 Run `devenv test` (full suite) and `devenv shell --no-tui -- build` and confirm both pass with the new footer, the removed outcome and the tolerant save decode

## Workflow follow-up

- Verify in the browser that the station screen shows only `REFUEL` and `UNDOCK`, that no click can end a run, and that a lost run still shows `GAME OVER` with the turns and salvage.
- Archive the change after the project's review requirements are satisfied, syncing `station-hub`, `game-flow`, `canvas-hud`, `state-persistence` and `tutorial` to the main specs.
