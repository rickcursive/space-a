# Tasks

## 1. Model: status, screen and salvage parts

- [x] 1.1 In `src/Main.elm`, remove `Won` from `Status`, add `ScreenStation` to `Screen`, add `parts : Int` to `Model` (0 in `init`), and add the `endedBy` outcome used for the result title; verify `devenv shell --no-tui -- build` compiles after the downstream tasks (or after this one with temporary placeholders) and `devenv test` reports only the expected old-docking failures
- [x] 1.2 Add `moveWithEvents` +1 part on each `Salvage Fuel` / `Salvage Oxygen` pickup alongside the +2 resource; add tests in `tests/GameTest.elm` that a new run has 0 parts, a fuel pickup gives +2 fuel and +1 part, and an oxygen pickup gives +2 oxygen and +1 part; verify with `devenv test`
- [x] 1.3 Change `evaluate` to lose only when `fuel <= 0 || oxygen <= 0` and `ship /= stationCoord`; add tests that docking on a tick that empties a tank is not lost and that depletion away from the station is lost; verify with `devenv test`

## 2. Station docking and undocking

- [x] 2.1 In `src/Main.elm`, remove the `ship == stationCoord` early return in `stepWithEvents` and `previewStep` and stop the remaining queue on arrival at the station in `resolve` and `startNextPhase`; add tests that a queue landing on the station skips remaining actions, ticks once, and a move after undocking executes off the station tile; verify with `devenv test`
- [x] 2.2 In `finishPhase`, when the tick phase ends with the ship on the station tile and the run not lost, restore oxygen to `startOxygen` and set `screen = ScreenStation`; add tests that docking restores oxygen, leaves fuel unchanged, and opens the station screen only after the tick phase completes; verify with `devenv test`
- [x] 2.3 Add station screen actions in `updateScreen` for `"Refuel"` (fuel -> `startFuel`, parts - 3, only when fuel < `startFuel` and parts >= 3), `"Undock"` (`screen = ScreenPlaying`), and `"End run"` (`screen = ScreenResult` with the `RUN ENDED` outcome); add tests for the refuel cost, the disabled refuel (full fuel / fewer than 3 parts), undock keeping resources and returning to play, and end run showing `RUN ENDED` with turns and parts; verify with `devenv test`

## 3. Canvas: HUD parts counter and station screen

- [x] 3.1 Add `parts : Int` to `HudView` and `drawView`; draw the salvage parts counter in `src/port.js` next to the fuel/oxygen gauges in the wide and narrow HUD layouts (reserving space in `hudLayout`); add layout/HUD payload tests in `tests/GameTest.elm` for the parts value and verify with `devenv test`
- [x] 3.2 Add the station screen payload in `drawView` (`kind = "station"`, title `STATION`, stat lines for turns, salvage parts, fuel and oxygen, buttons `Refuel` with enabled flag, `Undock`, `End run`) and handle `"station"` in `src/port.js` as a dim overlay screen like `"result"`; add draw-payload tests for the station screen and result screen (`GAME OVER` / `RUN ENDED`, turns, salvage parts); verify with `devenv test`
- [x] 3.3 Update the result screen payload so the title comes from the run-end outcome (`GAME OVER` for loss, `RUN ENDED` for `End run`) and the lines show turns taken and salvage parts held; add tests for both outcomes; verify with `devenv test`

## 4. Dialogue, help text and old-test migration

- [x] 4.1 Update `initialDialogue` lines and the help panel lines in `src/Main.elm` so the station is framed as the base to reach and refuel at (not the end), salvage parts are mentioned, and no HUD control names appear; update the dialogue and help tests; verify with `devenv test`
- [x] 4.2 Update the existing docking-win tests in `tests/GameTest.elm` (poc, execution, game-flow) to expect the station screen and oxygen refill instead of `Won`/`DOCKED`; verify with `devenv test`
- [x] 4.3 Run `devenv test` and `devenv shell --no-tui -- build` and confirm both pass with no leftover `Won`/`DOCKED` references in `src/` or `tests/`
