# Design

## Context

See proposal.md — Why. `src/port.js` currently routes input with pointer events:
`pointerdown` only handles `e.button === 1 && e.pointerType === "mouse"` (middle
button pan), `pointermove` only handles `e.pointerType === "mouse"` (hover),
`click` handles tap/dialogue/HUD/screen routing, and `pointerup`/`pointercancel`
end a middle-button pan. `index.html` already sets `touch-action: none` on the
body and canvas, so the browser will not scroll or pinch-zoom the page on a
multi-touch gesture.

On the Elm side the pan contract is already pointer-type agnostic: the `pan`
port sends `{ phase: "start" | "move" | "end", x, y }` logical-pixel positions,
and `src/Main.elm` (`panStart` / `panMove` / `panEnd`, gated by `panAllowed`
which is false only on the title and help screens) moves `camPos` by the delta
divided by `tileSize`, sets `followSuspended = True` and clears `hovered` on
start. The camera spring (`stepCamera`) is suspended while `model.pan /= Just
_`, and the existing pan tests in `tests/GameTest.elm` drive those messages
directly.

## Goals / Non-Goals

**Goals:**
- Two-finger drag sends the same `pan` start/move/end sequence as the middle
  button, with the midpoint of the two touches as the logical position.
- A two-finger gesture never produces a tile tap, preview, HUD/screen/menu
  action, or map open when fingers lift.
- Single-finger touch behaviour (and the tutorial first-tap change) is
  unaffected.

**Non-Goals:**
- Pinch zoom, wheel zoom, inertia/momentum after release, or one-finger pan.
- Any change to `panAllowed`, camera follow, or panning rules in `src/Main.elm`.
- Changes to mouse hover/click handling.

## Decisions

**Gesture state in `src/port.js`, no new Elm port.** The existing `pan` port
already carries everything `Main.elm` needs (phase and logical position), and
`panAllowed` + follow suspension + hover clearing live in Elm. Options:

- (a) Add a `touchPan` port and separate Elm messages. Rejected: duplicates
  the pan state machine for no behavioural difference.
- (b) Recognise the two-finger gesture in `port.js` and feed the existing
  `pan` port, tracking active touch `pointerId`s and their logical positions
  in a small map. Chosen: all pointer routing already lives in `port.js`
  (`pointerdown`/`pointermove`/`pointerup`/`pointercancel` are there), so pan
  and touch state stay in one place.

**Start on the second touch, not the first.** `pointerdown` for
`pointerType === "touch"` records the pointer; when a second touch arrives, the
midpoint of the two becomes the pan start (`phase: "start"`), and any tap
candidate from the first finger is dropped. `pointermove` of either touch
recomputes the midpoint and sends `phase: "move"`. When a touch ends so fewer
than two remain, send `phase: "end"` and mark the gesture consumed so the
remaining finger's lift does not synthesise a click. Rejected alternative:
starting the pan on the first finger and reverting if no second finger arrives
— it would fight the existing single-tap preview and be indistinguishable on
screen.

**Suppress the `click` for a multi-touch gesture.** Touch input drives `click`
on lift. A flag set when a gesture had two or more touches makes the `click`
handler ignore the event (and clear the flag once all touches are up), so
lifting the remaining finger after a pan cannot tap a tile, HUD control or
screen button. Rejected alternative: relying on browsers not firing `click`
after multi-touch — not reliable across browsers/webviews.

**Pan rules live in Elm and are reused as-is.** `panStart` sets
`followSuspended` and clears `hovered`; `panEnd` clears `model.pan`; ship
movement later resumes follow (`recenter`). Because the stop/help disabling is
`panAllowed` in Elm, the touch path gets the same title/help behaviour without
duplicating checks in JS. `port.js` still ignores touches while the map overlay
is open, matching the existing pan guard there (`lastFrame && lastFrame.map`).

**Midpoint in logical pixels.** Both touch positions go through the existing
`pointerLogical(e)` helper so the midpoint is already in logical pixels and
`panMove`'s delta arithmetic is identical to the mouse path.

## Risks / Trade-offs

- [Pointer events for a touch can be cancelled by the browser (`pointercancel`)]
  → Treat `pointercancel` like a touch end: drop that pointer and end the pan
  when fewer than two remain, with the click-suppression flag set.
- [Pointer ordering/hover emulation varies by browser] → Only track
  `pointerType === "touch"` ids in the gesture map; mouse/trackpad pointer
  paths are untouched, and `pointermove` for non-mouse still does no hover.
- [The tutorial-tap change also edits `src/port.js` touch routing]
  → Both changes are planning-only; whichever applies second should rebase and
  keep the single-finger tap rules from `fix-touch-tutorial-tap` while adding
  the multi-touch gate here.
- [A first finger already previewed before the second lands] → When the second
  touch starts a pan, `panStart` clears `hovered` in Elm and the canvas
  redraws without the preview; a stray `click` is blocked by the suppression
  flag.
