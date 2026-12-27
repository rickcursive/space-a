# Proposal

## Why

During turn execution a salvage pickup is only announced by a short cue at the tile: a rising sprite ghost, a floating `+8` or `+2` and a gauge flash, all lasting one salvage phase (300 ms). Once the turn finishes the cue is gone, so a player who looks away or has several actions queued cannot tell what was collected or how much. A small log on the left side of the world that keeps each recent pickup visible a few seconds longer makes the collected resources readable after the fact.

## What Changes

- Add a **pickup log overlay** on the left side of the world area (top-left corner, in the same pixel-art panel style as the minimap), listing recent salvage pickups newest first with the amount and resource: `+8 FUEL` in the fuel colour and `+2 O2` in the oxygen colour, using the bitmap font.
- Each entry is added when a salvage pickup resolves and stays visible for **4 seconds**, fading out over its last second before it disappears. Entries are pushed by every pickup (including several in one turn, and pickups in a queue resolved without the animation), newest at the top, capped at the 5 most recent.
- The log is **display only**: no DOM controls, no new input, no pointer blocking; a click on the log area still acts on the world tile beneath. It does not change the HUD bar layout or the existing tile pickup cue (ghost, floating amount, gauge flash stay as they are).
- The log is **ephemeral**: it is not saved or restored, resets on a new run, and its entries age out on the frame clock so the game keeps requesting frames while any entry is visible.
- The log is drawn over the world tiles for every screen that draws the world and stays inside the world area above the HUD bar and clear of the minimap, including narrow windows; it is dimmed with the world when the map overlay or a menu screen is open.
- The world tick and the salvage cue are unchanged.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `canvas-hud`: new pickup log overlay drawn on the left side of the world area (content, ordering, 4 s lifetime with fade, cap, reset rules, passive input, narrow layout); the frame clock also advances pickup log ages and the game keeps requesting frames while an entry is visible; the per-frame draw payload carries the log entries.

## Impact

- `src/Main.elm`: new `PickupLogEntry` type and `log : List PickupLogEntry` on `Model` (init empty, reset by `init`/`startRun`, not in `SavedRun`); `moveWithEvents` appends an entry (resource and `pickupAmount resource`) when a salvage tile is entered; a new `advanceLog dt` step in `stepFrame` ages entries and drops expired ones; `FrameView` gains `log : List LogView` (resource, amount, progress) built in `drawView`; `animating` and `isIdleFrame` treat a non-empty log as animating.
- `src/port.js`: `drawPickupLog(world, frame)` draws the top-left panel and its entries (alpha from the entry progress), placed below the debug panel when it is shown and drawn after the minimap, before the map overlay and screen overlays; no layout or pointer-routing changes.
- `tests/GameTest.elm`: tests for an entry added on fuel and oxygen pickups with the right amount, ordering and cap, entries aging out after the log duration through `stepFrame`, the log reset on a new run and absent from the save, frames continuing while entries fade, and the draw payload carrying the entries with progress.
- `openspec/specs/canvas-hud/spec.md`: synced on archive.
- Build and tests: `devenv test`, `devenv shell --no-tui -- build`.
