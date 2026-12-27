# Design

## Context

See proposal.md - Why. `src/Main.elm` owns the whole state machine: `Screen` (`ScreenTitle`, `ScreenHelp`, `ScreenPlaying`, `ScreenStation`, `ScreenResult`), `Model.mapOpen`, `KeyAction String` from the `keyAction` port (`"map"` on `KeyM`, `"escape"` on `Escape`), and `updateGame` which gates input by screen, dialogue, map and tutorial. `drawView` builds a `ScreenView` payload for non-playing screens; `src/port.js` `screenLayout`/`drawScreen` draws it (title and help as opaque full-screen panels, result and station as a dim overlay over the frozen world) and `lastScreen` routes pointer clicks to `screenAction` button ids. Save persists only inside `persistValue` on specific messages, so leaving the run without such a message writes nothing.

## Goals / Non-Goals

**Goals:**
- One boolean overlay state on the playing screen, handled entirely by the existing `KeyAction "escape"` message.
- Reuse the existing menu-screen drawing and hit-testing path in `port.js` (a new screen kind `"menu"` drawn like `"result"`).
- Keep anti-cheat guarantees: unavailable during `executing`, no save write, saved run kept on quit.

**Non-Goals:**
- No pause of frame-driven animation: the menu is only reachable when nothing is executing and no cue blink/dialogue is active, so no timer is running behind it (camera springs may settle; the world is frozen by the state machine).
- No keyboard shortcut labels or new keys beyond `Escape`; no DOM controls, no settings in the menu, no confirmation dialog.
- No changes to save format or `saveVersion`.

## Decisions

- **State**: add `menuOpen : Bool` to `Model` (init `False`, `startRun` resets it, not in `SavedRun`). Alternative: new `Screen` variant `ScreenMenu` — rejected because the playing screen must stay the underlying screen for rendering (world + HUD drawn beneath the overlay) and save/restore and `snapshot` switch on `screen`; a boolean overlay keeps all existing `screen == ScreenPlaying` checks intact.
- **Draw payload**: when `menuOpen`, `drawView`'s `screen` is `Just { kind = "menu", title = "MENU", lines = [], buttons = [ { id = "resume", label = "RESUME" }, { id = "quit", label = "QUIT TO TITLE" } ], ... }` (same as the result screen otherwise). `port.js` treats `"menu"` like `"result"` in `screenLayout` (default path), `drawScreen` (dim overlay then panel) and `lastScreen` assignment (`result`, `station` or `menu`) so clicks go to `screenAction` and hover/tap/HUD input is suppressed by the existing `lastScreen` checks. Also skip world panning in `port.js`? No: panning stays allowed (matches station/result), and `updateGame` passes `Pan*` through while the menu is open.
- **Escape precedence in `updateGame`**: handle `KeyAction "escape"` before the `tutorialAllows` gate and before the `mapOpen` input lock, as a dedicated branch:
  1. `model.screen /= ScreenPlaying` -> no-op.
  2. `executing model` -> no-op.
  3. `model.menuOpen` -> close menu.
  4. `model.mapOpen` -> close map.
  5. `model.dialogue /= Nothing` -> `closeDialogue model` (extracted from `advanceDialogue`'s final-line branch so dialogue completion effects, including starting the tutorial and `finishTutorialDialogue`/`nextCue`, are identical to dismissing the last line).
  6. tutorial cue active with no dialogue (`model.tutorial` has `cue /= Nothing`) -> no-op (this also covers the cue blink that has not yet opened its dialogue box).
  7. otherwise -> `menuOpen = True, hovered = Nothing`.
  `tutorialAllows` already passes `KeyAction "escape"` and `isMapMessage` treats it as a map message (so `tutorialAfter` ignores it) — keep both so the tutorial state is untouched when the menu opens or a cue dialogue is dismissed (dismissal itself triggers the normal cue completion).
- **Input lock while open**: like `mapOpen`, add a pass-through guard in `updateGame`: when `model.menuOpen` and the message is not `KeyAction "escape"`, `Frame`, `Resize`, `PanStart`, `PanMove`, `PanEnd` or `ShipTap`? (`ShipTap` only toggles debug on playing screen; block it since `lastScreen` will suppress ship taps in JS anyway). Simplest: after `tutorialAllows`, if `model.menuOpen` and not `isMenuMessage msg` and not pass-through -> `model`.
- **Screen actions**: `updateScreen` handles `"resume"` -> `{ model | menuOpen = False }` and `"quit"` -> `{ model | screen = ScreenTitle, menuOpen = False, mapOpen = False, tutorial = Nothing, interactive = False, hovered = Nothing }`. `persistValue` returns `Nothing` for both so `persistAfter` writes nothing and `saved` is unchanged; the title screen then shows `CONTINUE` from `model.saved`. (Contrast `"title"` from the result screen, which returns `Just ""` to clear the save.)
- **Map gating**: `mapAllowed` additionally requires `not model.menuOpen`; the `menuOpen` input lock already blocks `M`/`MapAction` while open.
- **Station screen**: `Escape` stays ignored (handled by the screen check) — the user asked for playing screen only.

## Risks / Trade-offs

- [Escape dismissal of a tutorial cue dialogue must not skip the cue's effects] -> reuse `closeDialogue` (the exact final-line path of `advanceDialogue`), so `finishTutorialDialogue` and `nextCue` run as usual. Covered by tests.
- [Input leaking to the world/HUD while the menu is open] -> both the Elm input lock and the JS `lastScreen` routing guard; tests assert state unchanged for taps, HUD actions, keys and map messages while open.
- [Quit writing or clearing the save] -> `persistValue` returns `Nothing` for `"quit"`/`"resume"`; test asserts `saved` and the emitted save port payload are unchanged and that the title offers `CONTINUE`.
- [Stale spec sentence "no screen offers a way to end a run voluntarily"] -> the game-flow delta rewrites that sentence to allow the escape menu's `QUIT TO TITLE`.
