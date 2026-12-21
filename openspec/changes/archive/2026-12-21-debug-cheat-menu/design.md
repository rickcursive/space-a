# Design

## Context

See proposal.md - Why. Current state that shapes the approach:

- `src/Main.elm` is a `Platform.worker`; game state lives in `Model` (`seed`, `ship : Coord`), and the whole presentation is driven by a `DrawView` payload built in `drawView` and drawn by `src/port.js`.
- Input is pointer-only (tile hover/tap, HUD/menu/screen buttons) and all UI is drawn on the canvas with a 5x7 bitmap font that has `A-Z`, `0-9`, space and `- . , ! ? : '` (no `=`, `+`, `(` or `)`).
- A turn queue holds at most 4 actions (`maxActions = 4`). HUD buttons append actions through `queueAction`; tile path commits append shortest paths; `Submit` calls `beginExecution`, which clears the queue and plays phases on the frame clock, ending with a tick and `evaluate`.
- `startRun : Seed -> Model -> Model` rebuilds from `init seed` and carries over only `viewport` and `prevFrame`.
- The title and help screens return early in `port.js` after `drawScreen`; the result screen draws the dimmed world under its panel; the starting dialogue replaces the HUD bar but leaves the world visible.

## Goals / Non-Goals

**Goals:**
- Toggle the overlay from the existing input surface (no new keys, ports or DOM), with a queue that is deliberately pointless in normal play.
- Keep the flag in Elm so the cheat and the payload are unit-testable like the rest of the state machine.
- Draw the panel entirely on the canvas in the existing pixel style, without touching hit-testing.

**Non-Goals:**
- Entering a seed to reproduce a world, editing game state from the overlay, or any other debug controls.
- Keyboard shortcuts, URL flags, or DOM elements.
- Changing world generation, turn rules, input routing, or existing HUD/menu layouts.

## Decisions

### Detect the cheat on Submit, not when the queue fills
The `Submit` branch of `updateGame` compares `model.queue` with `cheatQueue = [ North, South, East, West ]` before calling `beginExecution`, and toggles `model.debug` when it matches. The turn then resolves normally.

- Alternative: detect in `queueAction` when the queue reaches the code. Rejected: `queueAction` is also used by path commits, the queue would have to be cleared or left full, and the panel would appear without an explicit Submit.
- Alternative: detect after the tick phase. Rejected: `beginExecution` discards `queue` into `exec.remaining`, so the executed actions would have to be remembered past the turn; the turn still costs the same and the delay adds state for no benefit.
- Detection compares queue contents, not the resulting ship position, so a bump or a ring salvage picked up mid-loop does not change the trigger. A backtracking `N, S` cannot come from a tile path commit (shortest path never revisits), so the HUD buttons are effectively the only way to enter it, but no extra restriction is added.

### Toggle semantics and persistence
Every matching Submit flips `debug`. `init` sets `debug = False`; `startRun` copies `debug = model.debug` alongside `viewport`/`prevFrame`, so the overlay stays on across `Start` / `Play again` until the code is entered again. A fresh page load starts hidden because `initialModel` comes from `init`.

### Payload: `debug : Maybe DebugView` on `FrameView`
`DebugView = { seed : Int, x : Int, y : Int }`. `drawView` produces `Nothing` when `model.debug` is false or the screen is `ScreenTitle` / `ScreenHelp`, and `Just` while playing (including during the starting dialogue) and on `ScreenResult`. Elm decides visibility so tests can assert it, matching how `hud`, `menu` and `screen` are gated today. `x`/`y` are the integer `ship` coordinates, which update per resolved step rather than per tween pixel.

### Panel rendering in `port.js`
Drawn in the `draw` subscriber after the HUD bar and tile menu, before `drawScreen`, so it sits over the world but under the result panel. A fixed top-left corner box: `menuBg` fill, `menuBorder` outline, two `drawText` lines, `SEED <n>` and `X:<x> Y:<y>`, padded like the tile menu. No glyphs are added; negative coordinates use the existing `-`, and `:` / space replace `=`. The panel is non-interactive: pointer handlers are unchanged, so clicks and hover over it fall through to the world tile underneath.

## Risks / Trade-offs

- [Accidental trigger during normal play] → The sequence returns to the start tile and costs a turn, so a player would have to deliberately queue it; the worst case is a visible panel toggled off by repeating the code.
- [Panel hidden during the result dim] → Drawn before `drawScreen`, it is dimmed with the world on the result screen; acceptable for a debug aid, and avoids covering the centered result panel on narrow buffers.
- [Narrow buffers] → `SEED 2147483647` is 15 chars = 89 logical px and `X:-12 Y:-3` is 59 px, both within the 195 px narrow logical width; no wrapping needed.
