# Design

## Context

See `proposal.md` - Why. Current state in `src/Main.elm` and `src/port.js`:

- `Screen = ScreenTitle | ScreenHelp | ScreenPlaying | ScreenStation |
  ScreenResult`; `startRun` opens `ScreenPlaying` with `dialogue = Just
  initialDialogue` and `interactive = False`. `advanceDialogue` sets
  `dialogue = Nothing` and `interactive = model.status == Playing` when the last
  line is dismissed. `init` is dialogue-free for tests.
- `updateGame` computes `playing = model.screen == ScreenPlaying && model.dialogue
  == Nothing`; `AddAction`, `RemoveAction`, `Submit`, `HoverTile`, `TapTile`,
  `AbilitySlot`, `KeyAction` and `HudAction` are gated on it. `Submit` calls
  `beginExecution`; `finishPhase` ends the turn after `TickPhase`, then opens
  `ScreenResult` (lost), `ScreenStation` (ship on station) or re-enables
  `interactive`.
- `Scan` is slot 1: `AbilitySlot 1` toggles `armed = Just Scan` via `toggleArmed`
  (ignored when the queue is full), and `tapTile` commits path + armed ability
  with `queueAction`, clearing `armed`. `previewStep` / `previewMove` walk the
  queue without changing the world; `queueOrigin` is the ship position after the
  queue and `queuePositions` the tiles visited by it.
- The starting ring (`startingRing`) is pre-scanned into `known` in `init` and
  holds one `Salvage Fuel` and one `Salvage Oxygen` at seed-chosen positions;
  `ringFuelCoord`/`ringOxygenCoord` look them up.
- `DrawView` = `world` (static tiles, camera) + `frame` (`FrameView`: HUD, dialogue,
  marks, screen, interactive overlays, cue, ship, `executing`, `animating`,
  `tutorial`, `cockpit`). `isIdleFrame` suppresses `Frame` draws unless `exec`,
  camera, dialogue or tutorial visuals change; `animating` keeps RAF alive.
- `port.js`: `hudLayout(w, f)` returns HUD rect coordinates and `buttons`, shared
  by drawing and click hit-testing. `drawDialogueBox` wraps text with
  `wrapText`; `drawScanIcon`, `drawFuel` and `drawOxygen` exist. There is no JS
  test harness; layout/drawing in `port.js` is checked manually in the browser.

## Goals / Non-Goals

**Goals:**
- Deterministic, pure tutorial state machine in Elm driven by `update`/`stepFrame`.
- Empty cockpit that reveals its parts one at a time, without overwhelming the player.
- Cues that dim the screen around the relevant control, blink it for 3 seconds and
  explain it in the existing dialogue box (no extra modal or panel).
- Hard gating: only the next tutorial action reaches the game rules.

**Non-Goals:**
- No changes to turn rules, action limit, scan mechanics, fog, resources,
  station, camera or dialogue content.
- No localStorage/persistence: the tutorial replays on every run.
- No new ports, no DOM controls, no new dependencies, no audio.

## Decisions

### Tutorial state in `Model`

```
type Tutorial
    = TutorialPath | TutorialScanSlot | TutorialScanTarget | TutorialSubmit

type TutorialCue
    = CueQueue | CueOxygen | CueFuel | CueSubmit | CueScan

type alias TutorialState =
    { step : Tutorial
    , elapsed : Float
    , scanQueued : Bool
    , queueShown : Bool
    , oxygenShown : Bool
    , fuelShown : Bool
    , submitShown : Bool
    , scanShown : Bool
    , cue : Maybe TutorialCue
    }
```

`tutorial : Maybe TutorialState` on `Model`; `Nothing` means no tutorial.
`init` and `startRun` set it to `Nothing`, `advanceDialogue` sets
`Just initialTutorial` when the closing dialogue started no tutorial. `ScreenResult`,
`ScreenStation`, `ScreenTitle` and `End run` clear it.

### Step gating

`tutorialAllows : Msg -> Model -> Bool` at the top of `updateGame` when the
tutorial is active on the playing screen and no turn is executing. It always
allows `Frame`, `Resize` and `HoverTile`; while `state.cue /= Nothing` every
other game input is ignored. Per step:

- `TutorialPath`: `TapTile` on the tile returned by `tutorialNextTile`.
- `TutorialScanSlot`: `AbilitySlot 1`, `HudAction "1"` or `KeyAction "1"`.
- `TutorialScanTarget`: `TapTile` on an unseen tile while `armed == Just Scan`
  whose path plus `Scan` fills the queue to `maxActions` (`scanTargetFits`).
- `TutorialSubmit`: `Submit`, `HudAction "Submit"` or `KeyAction "submit"` with
  a full queue and no active cue.

The HUD draws `undoEnabled = False` during the tutorial and `submitEnabled` only
on `TutorialSubmit` with a full queue; the Scan slot is enabled only on
`TutorialScanSlot`/`TutorialScanTarget` with no active cue.

### Guided path and step advancement

`tutorialRoute` (and `tutorialNextTile`, its first tile) enumerates the walkable
routes of the remaining action budget from `queueOrigin` (cardinal moves,
excluding blocked tiles, the ship's tile and already queued tiles) and picks the
best one by: longest route (fill the budget), then end tile closest to
`stationCoord`, then most pending ring pickups (O2/fuel) visited, then the
earliest pickup step, then route order. Before the first Scan is queued
(`tutorial.scanQueued` false) the route is restricted to `known` tiles, so it
never leads outside the visible cluster; after a Scan it may enter unseen tiles.
`tutorialAfter` advances:

- `Path` → `Submit` at a full queue; `Path` → `ScanSlot` when both pickups are
  queued, Scan is not queued and `scanFitsSameRound` holds.
- `ScanSlot` → `ScanTarget` when `armed == Just Scan`.
- `ScanTarget`: queueing Scan on an unseen tile (`lastQueuedScanOnUnseen`) sets
  `scanQueued = True`, stores `cue = Just CueScan` and opens the scan dialogue
  immediately; advances to `Submit` (full) or `Path`.
- `Submit`: submitting with `scanQueued` ends the tutorial.

### Cues, staged cockpit and dialogue

`nextCue` starts the next unseen cue in order: queue (once the queue is non-empty),
O2 (once the O2 pickup is queued/collected), fuel, then submit (on `Submit` with
no scan queued). `startCue` sets `cue`, resets `elapsed` and makes the game
non-interactive; `tutorialCockpit` dims the screen for every cue except Scan.
`advanceTutorialTime` adds `dt` to `elapsed`; for timed cues, after
`tutorialCueMs = 3000` ms it opens `dialogue = Just { lines = cueText cue, ... }`.
The plan dialogue is two lines (tap through both); the other cue dialogues are one line.
Dismissing that dialogue runs `finishTutorialDialogue`: clears the cue (ending the
dim), restores interactivity and runs `nextCue`.

`CockpitView` in `FrameView` drives what `port.js` draws: `queue` appears after
the first tile, `submit` only on the Submit step (which includes its Submit
cue), `oxygen` on O2 click, `fuel` on fuel click, `abilities` only from the Scan
slot step on (set by `nextCue` when that step begins, so the slots appear with
the blinking border, not during the preceding turn execution), `stats` once
`scanQueued`, plus `blink` (control name), `blinkOn` (1s period) and `dim`.
During turn execution the cockpit stays in its staged state; once the tutorial
ends the full cockpit is shown. While a cue is active or a dialogue is
open, `TutorialView` is `Nothing`, hiding tile and control highlights.

The Submit button is drawn as a round red button two rows tall (`2 * bh + gap`)
on the right of the cockpit, spanning the ability row and the queue row; its
hit box is its bounding square. The ability slots wrap before it when narrow.

The guided path never leads through the ship's current tile or an already queued
tile: `tutorialRoute` excludes them from the route search, and the route search
is a bounded DFS over the remaining action budget (at most 4 moves, so the
branching stays small).

Dialogue copy lives in constants: `planDialogue` (two lines), `oxygenDialogue`,
`fuelDialogue`, `submitDialogue`, `scanDialogue`.

### Tutorial payload in `FrameView`

`TutorialView = { step : String, blinkOn : Bool, tiles : List TilePos }`; `tiles`
holds the guided tile (`path`) or eligible unseen scan tiles (`scan-target` while
Scan is armed). `port.js` draws the overlay using `hudLayout` rects, blinking
borders on the Scan slot, the guided tile and cockpit cues (no arrow), and the
dimming mask that leaves the spotlighted control undimmed (`dimExcept`).

## Risks / Trade-offs

- [Existing tests that expect normal play after the dialogue] → they now land on
  `TutorialPath`; the dialogue hand-off test was updated.
- [Guided path dead-end] → the guided route is a bounded DFS over the remaining
  action budget inside the known tiles (and all ring pickups sit there); whole-tutorial
  tests over several seeds assert completion.
- [Both pickups queued in one round] → both O2 and fuel cues run back to back
  (queue → O2 → fuel → submit) via `nextCue`.
- [Renderer layout untested] → `port.js` has no JS harness; highlights reuse
  `hudLayout` so they track resize/narrow layouts by construction.
- [Blink causes continuous redraws] → `isIdleFrame` compares `tutorialVisual` and
  `dialogueVisual` so draws happen only when visible state changes.

## Open Questions

None.
