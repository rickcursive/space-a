# Proposal

## Why

Starting a run drops the player straight into an empty HUD with no sense of who they are or why they are flying. A short Game Boy style dialogue box in the bottom HUD container introduces the mission in-world and doubles as the first tutorial, raising immersion from the moment `START` is pressed.

## What Changes

- A dialogue box drawn inside the bottom HUD container plays at the start of every run (including `PLAY AGAIN`), showing a short prologue that wakes the player in their ship followed by in-world station-radio lines: use the cockpit commands to reach the station before the tanks run out, pick up and use any lost supplies found on the way, and a closing farewell. The lines do not name HUD controls directly; the text is word-wrapped and centered in the bar.
- Letters appear one by one with a Game Boy like typewriter animation; a tap completes the current line instantly, a tap on a completed line advances to the next, and a blinking prompt marks a finished line waiting for input.
- While the dialogue is active, HUD controls and world input are inactive; when the last line is dismissed the normal HUD returns and play begins.
- The bitmap font gains the punctuation glyphs the dialogue prose needs (`.`, `,`, `!`, `?`, `:`, `'`).
- The existing `HOW TO PLAY` panel stays as the reference screen.

## Capabilities

### New Capabilities
- `start-dialogue`: the in-HUD starting dialogue: its content, typewriter reveal, tap-to-advance flow, input gating and replay on every new run.

### Modified Capabilities
- `canvas-hud`: the bottom HUD bar renders the dialogue box in place of the normal controls while a dialogue is active, and canvas pointer input during a dialogue routes to dialogue advance instead of HUD or world actions.
- `game-flow`: starting a run (from `START` or `PLAY AGAIN`) opens the starting dialogue before the HUD becomes usable.

## Impact

- `src/Main.elm`: `Model` dialogue state, typewriter timing driven by the existing frame clock, `update`/`updateGame` gating, `DrawView` dialogue payload, `animating` flag.
- `src/port.js`: dialogue box layout and drawing in the HUD bar, prompt blink, extra font glyphs, click routing to a dialogue-advance action.
- `tests/GameTest.elm`: tests for dialogue content, reveal/advance behaviour, input gating and replay.
- Specs: new `start-dialogue` spec; deltas for `canvas-hud` and `game-flow`.
