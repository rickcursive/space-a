# Tasks

## 1. Escape menu state and Escape precedence in Elm

- [x] 1.1 Add `menuOpen : Bool` to `Model` (initial `False`, `startRun` resets it to `False`, not part of `SavedRun`); verify `devenv shell --no-tui -- build` succeeds and existing tests still pass.
- [x] 1.2 Extract the final-line branch of `advanceDialogue` into a shared `closeDialogue : Model -> Model` helper that keeps the exact dialogue-completion effects (interactive flag, starting the tutorial when enabled, `finishTutorialDialogue`/`nextCue`), and verify existing starting-dialogue and tutorial tests still pass with `devenv test`.
- [x] 1.3 In `updateGame`, handle `KeyAction "escape"` as a dedicated branch before the tutorial gate and map lock with the precedence: non-playing screens and `executing model` ignore it; an open `menuOpen` closes; an open `mapOpen` closes; a showing `dialogue` calls `closeDialogue`; a tutorial cue with no dialogue (`tutorial` cue active and `dialogue == Nothing`) is ignored; otherwise open the menu (`menuOpen = True`, `hovered = Nothing`). Verify the Escape precedence scenarios with unit tests in `tests/GameTest.elm` (`devenv test`).
- [x] 1.4 Lock out input while `menuOpen` (like `mapOpen`): only `KeyAction "escape"`, `Frame`, `Resize`, `PanStart`, `PanMove`, `PanEnd` pass through, and `mapAllowed` requires `not model.menuOpen`; verify tests that taps, HUD actions, digits, `Space`, `M`/`MapAction "open"` and tile hover change nothing while the menu is open (`devenv test`).
- [x] 1.5 In `updateScreen`, handle `"resume"` (close the menu) and `"quit"` (go to `ScreenTitle`, clear `menuOpen`, `mapOpen`, `tutorial`, `interactive`, `hovered`); `persistValue` returns `Nothing` for both so no save is written or cleared; verify tests that `"quit"` keeps `saved` and the title offers `CONTINUE`, and `"resume"` leaves ship/queue/resources/turn/tutorial unchanged (`devenv test`).

## 2. Canvas rendering and pointer routing for the menu

- [x] 2.1 In `drawView`, return a `"menu"` `ScreenView` while `menuOpen` (title `MENU`, no lines, buttons `{ id = "resume", label = "RESUME" }` and `{ id = "quit", label = "QUIT TO TITLE" }`); verify the draw-payload test in `tests/GameTest.elm` (`devenv test`).
- [x] 2.2 In `src/port.js`, treat screen kind `"menu"` like `"result"` in `screenLayout` (default sizing path), `drawScreen` (dim overlay over the frozen world and HUD, then the centered panel with canvas buttons) and the `lastScreen` assignment, so clicks on the canvas route to `screenAction` button ids and world/HUD/minimap input is suppressed while the menu is open; verify `devenv shell --no-tui -- build` and check in the dev server (`devenv shell --no-tui -- dev`) that Escape opens the panel over the world and both buttons are clickable at wide and narrow widths.
- [x] 2.3 Confirm map and dialogue overlays are not both active with the menu (Escape precedence and the `menuOpen` input lock ensure the map cannot open from minimap/`M` and the dialogue is closed before the menu opens); verify in the dev server that clicking the minimap or pressing `M` while the menu is open leaves the menu open with no map, and that the world does not pan from the title/help screens while panning still works behind the menu.

## 3. Tests for the new behaviour

- [x] 3.1 Add `tests/GameTest.elm` coverage for: Escape opening the menu on the playing screen; `RESUME` and a second `Escape` closing it with the run unchanged; Escape ignored during turn execution and station glide execution, on the title/help/station/result screens, and during a tutorial cue blink; Escape closing an open map without opening the menu; Escape dismissing the starting dialogue and a tutorial cue dialogue with the same completion effects as the last line; Escape opening the menu during a tutorial step without changing the step, queue or cue; input lockout while open; the `"menu"` draw payload; `QUIT TO TITLE` showing the title with `CONTINUE` and no save port output; and the saved run being restored with the menu closed on `CONTINUE`. Verify with `devenv test`.
- [x] 3.2 Run `devenv shell --no-tui -- build` and `devenv test` and confirm both succeed; then manually exercise the flow in `devenv shell --no-tui -- dev`: play, press Escape (menu appears), RESUME, Escape then QUIT TO TITLE (title offers CONTINUE), CONTINUE resumes the saved run; press Escape mid-execution (no menu); press Escape with the map open (map closes); press Escape during the starting dialogue (dialogue closes, no menu).

## Workflow follow-up

- Archive the change after review: sync the delta specs into `openspec/specs/` and commit code, synced specs and archived change together in one Conventional Commit (`feat(game): ...`).
