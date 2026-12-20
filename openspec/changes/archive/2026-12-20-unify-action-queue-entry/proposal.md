# Proposal

## Why

Queueing actions through the bottom HUD and through the canvas (interactive path commits and the tile menu) follow two different rule sets: HUD actions never enable interactive mode, while canvas actions do, and only canvas actions auto-submit when the queue fills. The same queue therefore has two behaviours, and a HUD-built queue shows no path preview or reachable radius until the player also taps the ship.

## What Changes

- HUD queue edits (the N/E/S/W/Scan buttons and Undo) enable interactive mode whenever they change the queue, so the committed path arrows, reachable radius and hover preview appear immediately after queueing from the HUD.
- All queue additions (HUD buttons, tile menu `Scan`, and committed paths) go through one shared queueing step that appends the action when there is room and enables interactive mode; rejected additions change nothing.
- **BREAKING** Remove interactive auto-submit: filling the queue to N actions no longer starts the turn from a committed path or the tile menu's `Scan`. The queue stays editable and the turn starts only from `Submit`, whether from the bottom HUD or the tile menu.
- The tile action menu remains a canvas affordance: it opens at the queue end after a canvas path commit, and HUD clicks do not open it.

## Capabilities

### New Capabilities
<!-- None: the behaviour extends the existing tile-navigation and canvas-hud capabilities. -->

### Modified Capabilities
- `tile-navigation`: interactive mode is also enabled by HUD queue edits; the interactive auto-submit requirement and its scenarios are removed.
- `canvas-hud`: HUD controls that change the queue enable the interactive previews.

## Impact

- `src/Main.elm`: shared queueing step used by `AddAction`, `RemoveAction` (HUD Undo), `MenuScan` and the `tapTile` path commit; drop the auto-submit checks in `tapTile` and `MenuScan`.
- `tests/GameTest.elm`: replace the auto-submit tests with full-queue-stays-queued tests; add tests that HUD add/undo enable interactive mode and that `Submit` is the only path to execution.
- `openspec/specs/tile-navigation/spec.md` and `openspec/specs/canvas-hud/spec.md`: synced on archive.
- No change to `turn-queue`, turn resolution, rendering, or the renderer.
