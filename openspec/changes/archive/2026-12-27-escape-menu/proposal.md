# Proposal

## Why

Once a run is underway there is no way back to the title screen without reloading the page. Players who want to stop playing, check the how-to-play or switch to a new run are stuck inside the run until they lose. An escape menu on the playing screen gives a quick way out, without opening a cheating shortcut: it is unavailable while a turn or station glide is executing (when the result is visible but not yet saved), and quitting keeps the saved run so `CONTINUE` is offered on the title screen.

## What Changes

- Add an **escape menu** overlay on the playing screen, opened with `Escape`, drawn on the canvas over the frozen world like the result and station panels: title `MENU` and two buttons, `RESUME` and `QUIT TO TITLE`.
- `RESUME` (or `Escape` again) closes the menu and returns to the run exactly where it was (same ship, resources, queue, armed ability, tutorial step). No game state changes while the menu is open and all other input (taps, HUD, keys, map) is ignored.
- `QUIT TO TITLE` leaves the run and returns to the title screen **without clearing the saved run**: the title screen offers `CONTINUE` for the last saved state. Nothing is written to storage on quit.
- **Escape precedence on the playing screen** (no cheating):
  - while a turn or station glide is executing, `Escape` is ignored — no menu, no title, no dialogue dismissal;
  - an open escape menu is closed first;
  - an open map is closed next (existing behaviour);
  - a showing dialogue box (starting dialogue or tutorial cue dialogue) is dismissed entirely, the same as dismissing its last line;
  - a blinking tutorial cue (no dialogue box yet) ignores `Escape`;
  - otherwise the escape menu opens.
- `Escape` is ignored on the title, help, station and result screens, and the map cannot be opened from the minimap or `M` while the escape menu is open.
- The menu is not persisted; a run saved while playing is unaffected by opening, resuming or quitting from it.
- The stale "no screen offers a way to end a run voluntarily" sentence is scoped to the result screen, since the escape menu now offers leaving a run to the title.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `game-flow`: the escape menu overlay on the playing screen, `RESUME` and `QUIT TO TITLE`, its unavailability during execution and its escape-closes-modals-first precedence; result screen only offers its own two buttons.
- `canvas-hud`: the escape menu is drawn on the canvas over the dimmed world and HUD with canvas buttons, pointer input reaches only its buttons, and the keyboard shortcuts description for `Escape` now includes the menu and dialogue dismissal.
- `world-map`: the map cannot be opened from the minimap or `M` while the escape menu is open; `Escape` on an open map still closes it before any menu action.
- `state-persistence`: quitting to the title from the escape menu keeps the saved run (no clear, no write); the title screen then offers `CONTINUE`.
- `start-dialogue`: `Escape` while the dialogue is active dismisses the dialogue box entirely (all lines) instead of advancing it.
- `tutorial`: `Escape` opens the escape menu during tutorial steps without changing the step, queue or cue; it dismisses a cue dialogue and is ignored during a cue blink.

## Impact

- `src/Main.elm`: new `Model.menuOpen : Bool` (reset by `init`/`startRun`, not in `SavedRun`); `updateScreen` handles `"resume"` and `"quit"` (quit sets `screen = ScreenTitle`, `menuOpen = False`, `tutorial = Nothing`, `mapOpen = False`, leaves `saved` untouched); `updateGame` gets an `Escape` precedence branch and blocks all input except `Frame`/`Resize`/pan/`Escape` while `menuOpen`; `advanceDialogue`'s final-line branch is extracted as a shared `closeDialogue` helper; `drawView` returns a `"menu"` screen payload while `menuOpen`.
- `src/port.js`: `screenLayout`/`drawScreen` treat the `"menu"` screen kind like the result screen (dim overlay + centered panel + canvas buttons) and set `lastScreen` for it so existing pointer routing sends its button ids over `screenAction`.
- `tests/GameTest.elm`: tests for the Escape precedence, opening/resuming/quitting the menu, input lockout while open, ignored Escape during execution and on other screens, dismissal of the starting and cue dialogues, tutorial-step preservation, the draw payload and the kept save.
- `openspec/specs/{game-flow,canvas-hud,world-map,state-persistence,start-dialogue,tutorial}/spec.md`: synced on archive.
- Build and tests: `devenv test`, `devenv shell --no-tui -- build`.
