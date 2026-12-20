# Design

## Context

See `proposal.md` - Why. Current state in `src/Main.elm`:

- `addAction` (`src/Main.elm:498`) appends if `List.length model.queue < maxActions`, else returns the model unchanged; it never touches `interactive`.
- `updateGame` routes `AddAction a` to `addAction`, `RemoveAction` to `undoAction`, and `MenuScan` to `addAction Scan` plus an auto-submit check (`src/Main.elm:1426-1427`).
- The `tapTile` path commit (`src/Main.elm:1278-1297`) folds `addAction` over the path, then auto-submits at `maxActions` (`src/Main.elm:1290-1291`), else opens the menu at the queue end.
- `hoverTile`, `drawView` overlays and `menuButtons` all read `model.interactive`; `beginExecution` clears it.
- `drawView` emits `borders`, `queuePath`, `hoverPath`, `target` only when `interactive` is true.

## Goals / Non-Goals

**Goals:**
- One queueing step shared by every entry point.
- `interactive` turned on by any queue change, regardless of which HUD caused it.
- `Submit` as the only path into `beginExecution`.

**Non-Goals:**
- No change to `addAction`'s limit, `undoAction`'s re-anchoring of the menu, `beginExecution`'s phases, or the renderer.
- No change to how the tile menu opens from canvas taps.

## Decisions

### Shared `queueAction` helper
Add `queueAction : Action -> Model -> Model` next to `addAction`: append via `addAction`; if the queue changed, set `interactive = True`; otherwise return the model unchanged. `AddAction`, `MenuScan` and the path commit call it instead of `addAction` directly.

- Alternative: enable `interactive` in each `updateGame` branch. Rejected: three copies of the same rule, and the path commit lives in `tapTile`, not in `updateGame`.
- Alternative: make `addAction` itself set `interactive`. Rejected: `addAction` is used by the tests as a pure queue operation and is called while constructing previews/executions; keeping the mode change in the HUD/canvas entry step keeps `addAction` a queue primitive.

### HUD Undo enables interactive mode
`RemoveAction` (bottom HUD Undo) goes through the same rule: when the queue changes, `interactive = True`. The tile menu's `MenuUndo` is only reachable while interactive is already on, so `undoAction` itself is untouched.

- Alternative: only action buttons enable interactive, not Undo. Rejected: then the rule depends on the control; "any HUD queue edit shows the preview" is one rule.

### Remove auto-submit
Delete the `List.length committed.queue >= maxActions -> beginExecution` branch in `tapTile` and the equivalent in `MenuScan`. A full queue keeps its action, stays editable, and the menu opens (or stays open) with `Scan` disabled by the existing `menuButtons` check. `Submit` from either HUD calls the unchanged `beginExecution`.

- Alternative: auto-submit everywhere (also from HUD). Rejected in exploration: it removes the ability to Undo the last action and makes a full queue execute on the last click, with no single explicit submit.

### Menu stays canvas-only
The path commit still sets `menu = Just anchor`; HUD clicks never set `menu`. No change needed: `queueAction` does not touch `menu`, and `tapTile`'s menu-open branch stays.

## Risks / Trade-offs

- [Existing auto-submit tests fail] -> Replace the three auto-submit tests (`tests/GameTest.elm:463`, `:498`, `:514`) with tests that a full queue from a path commit or `MenuScan` stays queued (not executing) and that `Submit` starts execution.
- [HUD Undo turns interactive on with an empty queue] -> Accepted: interactive with an empty queue is valid today (full radius, no committed arrows) and tapping the ship still turns it off.
- [Spec wording length limit] -> The modified `canvas-hud` requirement stays under the 500-character description limit; scenarios carry the detail.
