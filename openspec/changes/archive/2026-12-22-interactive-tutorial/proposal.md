# Proposal

## Why

A new player starts every run with a dialogue, a HUD full of controls and an
unfamiliar world, and nothing shows what matters first: that O2 drains every
turn, that Scan is an ability that reveals unseen tiles, how to submit a turn,
and that a fuel pickup refills the tank. New players can burn turns or lose a
run before working out the core loop. A short interactive tutorial that points
at the real controls while the player uses them teaches the loop in the first
turn.

## What Changes

- A one-time guided tutorial plays at the start of every new run, right after
  the starting dialogue closes. The cockpit starts empty and is revealed one
  part at a time as the player advances. Only the next tutorial action is
  accepted at each step, and the turn's queue is filled before Submit:
  1. Highlight one tile at a time along a walkable route from the ship that
     fills the turn and ends as close to the station as possible, preferring
     routes that pass the O2 cluster or the fuel canister and staying inside
     the visible tiles until the first Scan; the player clicks each
     highlighted tile to queue the move.
  2. On the first tile click the screen dims except the queue bar, which blinks
     for 3 seconds; then the plan dialogue shows in the dialogue box. Clicking
     the O2 or fuel tile similarly dims, blinks that resource bar and shows the
     matching dialogue.
  3. When both pickups are queued and some unseen tile's path plus Scan fills
     the queue to all N actions, highlight and blink the Scan ability slot (`1`);
     the player arms Scan and clicks one of the highlighted unseen tiles (only
     positions that fill the queue are offered), which shows the scan dialogue
     and fills the queue. When no scan fills the queue, fill the queue with
     guided moves (inside the known cluster before the first Scan), show the
     Submit cue (blinking Submit for 3s and the submit dialogue) and offer Scan
     in the next round.
  4. Once the queue holds all N actions without a same-round scan, the Submit
     cue dims around the Submit button, blinks it for 3 seconds and shows the
     submit dialogue; the player then submits (button or `Space`).
  5. Queuing Scan shows the full cockpit; after the player submits the turn
     with the scan queued the tutorial ends and normal play continues.
  6. The Submit cue blinks the Submit button for 3 seconds and shows the submit
     dialogue; the button is hidden until then.
- During the tutorial Submit is hidden until the Submit cue or Submit step, drawn
  disabled and refused until the tutorial is on its Submit step with a full
  queue, and Undo is disabled. The guided path tile and the Scan slot are
  highlighted with a blinking border (no arrow).
- `init` stays tutorial-free (tests rely on it); `startRun` opens the tutorial
  once the dialogue closes.

## Capabilities

### New Capabilities

- `tutorial`: the guided first-run tutorial — its ordered steps (guided path,
  Scan slot, Scan target, full-queue Submit), the step-by-step cockpit reveal,
  the 3-second blink cues and dialogue-box explanations, the action each step
  accepts, the Submit/Undo restrictions and the overlay presentation.

### Modified Capabilities

- `game-flow`: a new run opens the tutorial after the starting dialogue closes.
- `canvas-hud`: the canvas renders the staged cockpit, the tutorial overlay
  (blinking-border highlights on HUD controls and tiles, cue dimming) and shows
  cue explanations in the dialogue box.

## Impact

- `src/Main.elm`: `Tutorial` state on `Model` with cue/flag tracking, step
  gating and advancement in `updateGame`/`tutorialAfter`, timed cues in
  `advanceTutorialTime` that open the existing dialogue, `FrameView` gains the
  tutorial payload and `CockpitView`, `animating`/`isIdleFrame` keep frames
  flowing for blinks, `startRun`/`advanceDialogue` hand off to the tutorial.
- `src/port.js`: staged cockpit layout from `CockpitView`, highlight rectangles
  from `hudLayout`, blinking cockpit cues and tile borders, dimming around the
  spotlighted control, eligible-tile highlighting.
- `tests/GameTest.elm`: tutorial flow, staged cockpit, cue/dialogue and
  frame-animation tests; existing dialogue/start tests updated.
- No new dependencies, no new ports.
