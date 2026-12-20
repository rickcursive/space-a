# Design

## Context

See `proposal.md` - Why. Relevant current state:

- `src/Main.elm` is a `Platform.worker` (no DOM view) that draws by sending a `DrawView` record over the `draw` port; `src/port.js` renders it on the canvas and routes pointer input back through `tileHover`, `tileTap`, `hudAction`, `menuAction`, and `viewportSize`, plus a `frame` clock.
- `Model.status : Status` (`Playing | Won | Lost`) is the run outcome; the HUD shows `DOCKED` / `GAME OVER` when it is `Won` / `Lost`. `init : Seed -> Model` is pure and `main` calls `init initialSeed` (`initialSeed = 42`).
- `drawView : Model -> DrawView` computes `hud` and `menu` payloads and is covered by tests; `port.js` hit-tests HUD and tile-menu buttons against layouts it computes from the same payload.
- Constraints from existing specs: single full-window canvas, no DOM controls, pixel bitmap font, integer scale, narrow-window touch layout.

## Goals / Non-Goals

**Goals:**
- Add a run lifecycle: title screen -> run -> result screen -> play again or title, with a help panel reachable from the title.
- Fresh random seed per run supplied by the browser, while keeping world generation pure and testable.
- Keep all existing game rules, HUD behaviour and tests intact.

**Non-Goals:**
- Persisting runs, high scores, settings, or the seed across reloads (no storage).
- Showing or entering a seed on the title screen.
- Changing game rules, map generation, turn resolution, or HUD layout.
- Sound, animations on the title screen, or backdrop art.

## Decisions

### Separate `Screen` state from `Status`
Add `type Screen = Title | Help | Playing | Result` and `screen : Screen` on `Model`; keep `Status` as the run outcome. `update` gates game messages by `screen`: tile hover/tap, HUD and tile-menu actions, and `Submit`/`AddAction`/`RemoveAction` are no-ops unless `screen == Playing`; the `Frame` handler still runs so camera pans and turn execution complete before the result screen appears. Transition to `Result` happens when the last execution phase finishes and `evaluate` has set `Won`/`Lost`, not at `submit` time (the spec requires the result only after the turn's animation finishes).
- Alternative: overload `Status` with a `Title`/`Result` variant. Rejected: it conflates game outcome with presentation and breaks existing HUD tests that set `status = Won/Lost` directly.
- Alternative: derive `screen` from `status` and a `started : Bool`. Rejected: `Help` and the `Won/Lost` vs `Result` timing need their own state.

### Screen buttons as data in `DrawView`, routed by `port.js`
`DrawView` gains a `screen` payload: e.g. `{ kind : String, title : String, buttons : List ButtonView, lines : List String, turns : Int }` (exact shape in implementation). `port.js` draws the title/help/result panel with the existing `drawText`/`drawButton`, computes button rects, and sends the button label over a new `screenAction : (String -> msg) -> Sub msg` port (labels `Start`, `How to play`, `Back`, `Play again`, `Title`), mirroring `hudAction`/`menuAction`.
- Alternative: reuse `hudAction`. Rejected: mixing screen and HUD messages on one port makes the label namespace ambiguous and harder to test.

`port.js` keeps a `lastScreen` layout (like `lastHud`/`lastMenu`): when a screen payload is present, the click handler hit-tests only its buttons and the pointermove handler sends `tileHover null` without `tileAtLogical`. When absent, the existing world/HUD/menu routing is unchanged. Elm also ignores stray world input outside `Playing`, so both layers agree.

### Random seed through a `seed : () -> Cmd` port (request/response)
Elm cannot generate randomness without a port. Add an outgoing port `requestSeed : () -> Cmd msg` and an incoming `seedReceived : (Int -> msg) -> Sub msg`; `port.js` answers `requestSeed` with `Math.floor(Math.random() * 2147483647)` (non-negative, within 31 bits so `hash` arithmetic stays safe). On `START` and `PLAY AGAIN`, Elm sends `requestSeed` and enters `Playing` with a placeholder seed replaced when `seedReceived` arrives; to avoid drawing a stale world for a frame, the run is initialised in `seedReceived` (the click sends `requestSeed` and waits for the response, which arrives in the same task turn).
- Alternative: `init` takes the seed from `Elm.Main.init({ flags: seed })` and a JS restart reloads the page. Rejected: reloading loses the seamless loop and the title/result screens.
- Alternative: let `port.js` pick the seed and send `startRun(seed)` over one port. Simpler (one incoming port, no request), but then "start" is a JS-initiated message rather than an Elm command; the request/response pair keeps the state machine in Elm and is testable by feeding `SeedReceived n` messages. Either is acceptable; the design picks request/response.
- `init : Seed -> Model` keeps its signature for tests; a helper `startRun : Seed -> Model -> Model` resets run fields (ship, heading, resources, queue, known, collected, turn, status, camera, pan, exec, hovered, menu, interactive) while preserving `viewport` and `prevFrame`.

### Initial model and draw on load
`main`'s `init` creates a model on `Screen Title` (with `init initialSeed` for the run fields, unused until started) and sends `drawCmd model`; `drawView` on `Title` still produces tiles (behind nothing, since `port.js` draws the title screen opaque over the background) but `interactive = False`, `menu = Nothing`, and a title `screen` payload. `hud` and `menu` payloads are still computed (kept non-empty for existing tests) but `port.js` skips drawing the world/HUD when the screen payload says `title`/`help`. On `Result`, the world and HUD are drawn as frozen (no `executing`), dimmed, with the result panel on top.

### Result data
The result panel shows the outcome label (`DOCKED` / `GAME OVER`, same strings as the HUD status) and `model.turn` as turns taken. The HUD status label logic is reused for the outcome string so there is one source for the wording.

## Risks / Trade-offs

- [Existing tests construct `init 42` and assume `Playing`] -> `init` will default to `Screen Playing` for test compatibility, and a separate `initialModel : Model` / `main` init puts it on `Title`. Tests for the title screen use `initialModel` or `{ base | screen = Title }`. Verify the full suite after the change.
- [Seed placeholder drawn before `seedReceived`] -> Only enter `Playing` when `SeedReceived` is handled, so no frame shows the old seed; `requestSeed` is a no-op while waiting if a second click arrives (button not present after leaving the title).
- [Narrow-window menu screens] -> Reuse `hudHeight`/`pixelScale` logic to size title/help/result buttons at 24 logical px in the narrow layout, like HUD buttons; verify at <720 px width.
- [Frame loop on Title] -> `isIdleFrame` already suppresses draw on idle frames; on Title no `exec`/`pan` exists, so no continuous redraw. Resize and state changes still draw.
- [Port protocol change] -> `port.js` must be updated in lockstep with `Main.elm`; `elm.js` is built from `Main.elm` with `devenv shell --no-tui -- build`.

## Open Questions

- Exact wording/lines of the `HOW TO PLAY` panel (can be tuned during implementation without changing the specs).
