# Design

## Context

See `proposal.md` and `specs/state-persistence/spec.md` for the motivation and behavior contract. The relevant current state in `src/Main.elm` / `src/port.js`:

- `Model` mixes durable run state (`seed`, `ship`, `heading`, `fuel`, `oxygen`, `turn`, `parts`, `upgrades`, `known`, `collected`, `status`, `endReason`, `screen`, `tutorial`) with transient state (`viewport`, `hovered`, `armed`, `dialogue`, `camera`, `camPos`, `camVel`, `exec`, `prevFrame`, `corridorPath`, `corridorIndex`, `debug`).
- `init seed` computes the corridor from `seed`; world tiles are pure functions of `seed` and `collected`/`corridorIndex` (`tileAtWithIndex`).
- Turns execute phase by phase in `beginExecution` / `startNextPhase` / `advanceExec` / `finishPhase`; `stepWithEvents` applies the rule change at phase start and `finishPhase TickPhase` is the single point where a turn has fully resolved — it either enters `ScreenResult` (lost), `ScreenStation` (docked, oxygen refilled), or `tutorialAfterTurn` (playing).
- `main` is a `Platform.worker` with ports; `src/port.js` calls `Elm.Main.init()` and subscribes to ports.
- `elm/json` is already a direct dependency. The open `pure-elm-webgl-render` change may replace the renderer and ports (browser element + DOM events).

## Goals / Non-Goals

**Goals:**
- Survive reload/tab close without losing a run.
- Keep persistence out of the rules: `Model`, `update` and tests stay deterministic, save/restore is a thin layer.
- Make the serialized payload small and stable (no per-frame writes, no animation clocks).

**Non-Goals:**
- Mid-turn save or resuming an animation phase where it left off.
- Cross-device/account sync, save slots, save import/export UI.
- Persisting the debug overlay (specified to start off on a fresh load).
- Changing any game rules, world generation or tutorial behavior.

## Decisions

**Save only at a fully resolved turn (the `exec : Just -> Nothing` transition on a frame) plus station actions.**
At that point the model is a resting state: `exec == Nothing`, `queue == []`, `dialogue == Nothing`, `armed == Nothing`, `tutorial.cue == Nothing` and `tutorial.elapsed` is reset. That makes the snapshot a flat subset of `Model` and removes any need to encode `Exec`, `Phase`, dialogue or clocks. Alternative considered: mid-turn saving by persisting `Exec` and zeroing `elapsed`; rejected as more surface (closed ADTs, phase replay edge cases) for little player value.

**Save the seed only when `turn == 0`; replay `startRun` on `CONTINUE`.**
A run with no resolved turn is still in the intro dialogue or the first tutorial step; its whole state is determined by the seed. Storing only the seed lets `CONTINUE` run the normal intro-dialogue and tutorial path and avoids persisting dialogue progress. A snapshot saved from `START` therefore has `{ seed, turn = 0 }`-like shape (a `Just seed` marker in the save payload) and `CONTINUE` calls the existing `startRun seed`.

**Serialized payload (versioned JSON).**
```
{
  "version": 1,
  "seed": <int>,
  "turn": <int>,
  "ship": [x, y], "heading": "N|E|S|W",
  "fuel": <int>, "oxygen": <int>, "parts": <int>,
  "upgrades": { "fuelTank": n, "oxygenTank": n, "actionSlots": n },
  "known": [[x, y], ...], "collected": [[x, y], ...],
  "status": "playing|lost", "endReason": "run-lost|run-ended",
  "screen": "playing|station",
  "tutorial": null | { "step": "...", "queueShown": bool, "oxygenShown": bool,
                         "fuelShown": bool, "submitShown": bool,
                         "scanShown": bool, "scanQueued": bool }
}
```
Encoding uses `Json.Encode`/`Json.Decode` in Elm and round-trip tests in `tests/GameTest.elm`. `known`/`collected` are `Set (Int, Int)` and serialize as coordinate lists; `Tutorial` and `Status`/`RunEnd`/`Screen`/`Action`/`Dir` map to stable strings. Rebuilding a model decodes, calls `init seed` and overrides the durable fields, so `corridorPath`/`corridorIndex` and viewport defaults come from the existing code.

**Storage key and transport.**
Key `spacea.run.v1` in `localStorage`. Add two ports: `saveState : String -> Cmd msg` (out, payload is already-encoded JSON string or `""` to clear) and `loadState : (String -> msg) -> Sub msg` (in) or pass the raw string via `flags` to `Platform.worker`. Because Elm cannot synchronously read localStorage, the simplest wiring with the existing worker is: `port saveState : String -> Cmd msg`, `port loadState : () -> Cmd msg` and `port stateLoaded : (String -> msg) -> Sub msg`, with `init` requesting the load; `port.js` does `localStorage.setItem(key, value)` on `saveState` and `localStorage.getItem(key) || ""` on `loadState`. Alternative: `flags` in `Elm.Main.init({ flags: localStorage.getItem(key) })`, but that couples the JS bootstrap to the model and is harder to test; the port pair keeps the same pattern as `requestSeed`/`seedReceived`. Choose the port pair.

**Save/clear triggers in `update`.**
The outer `update` wraps `updateInner` and calls `persistAfter` with the message and the before/after models (`persistValue : Msg -> Model -> Model -> Maybe String` decides save vs clear, returning `Nothing` when the message does not change persisted state, `Just ""` to clear, or `Just payload` to save). Checks are made on actual state changes rather than on the screen alone, so disabled buttons are silent:
- `Frame`: when `before.exec /= Nothing && after.exec == Nothing` (a turn fully resolved) → `saveForScreen after`; `ScreenResult` clears, `ScreenStation`/`ScreenPlaying` save.
- `ScreenAction`: `"refuel"` when fuel or parts changed, any upgrade buy when `upgrades` changed, `"undock"` when leaving `ScreenStation` → save; `"end-run"` from `ScreenStation` → clear; `"title"` when leaving a non-title screen → clear; `"start"` / `"play-again"` from title/result → clear (then `SeedReceived` saves the new seed).
- `SeedReceived` after `startRun` → save the seed-only payload (`turn = 0`).
- `"continue"` → restore `model.saved`; no write unless later state changes.
- `StateLoaded` → store the decoded save on `model.saved` and redraw if on the title.

`persistAfter` also sets `model.saved = decodeSave payload` (or `Nothing` on clear) so the `CONTINUE` button updates without a reload; `update` redraws when `model.saved` changed. `Frame` ticks that do not end a turn never write.

**Title screen `CONTINUE`.**
`drawView` adds the `continue` button (id `"continue"`, label `"Continue"`) to `ScreenTitle` buttons only when a decoded save exists (`model.saved : Maybe SavedRun`). `updateScreen "continue"` restores `model.saved` (keeping it so the save stays current) and lands on the restored `screen`. `START` and `PLAY AGAIN` keep their existing behavior and clear the old save via `persistValue` before the new run's seed is written.

**Debug overlay.**
`debug` is not in the payload and resumes as `False` on restore, matching the `debug-overlay` spec.

## Risks / Trade-offs

- [Save is lost if the tab is closed mid-turn] → Accepted; spec says mid-turn reload resumes the previous resting state. The previous turn's save is still present.
- [`localStorage` full or disabled (private mode)] → `port.js` wraps reads/writes in `try/catch` and treats failures as no save; the game still runs without persistence.
- [Save format changes with future `Model` fields] → Version field in the payload; incompatible or malformed decodes return `Nothing` and the title shows no `CONTINUE`; adding fields is a decode default, bump the version only on breaking changes.
- [`pure-elm-webgl-render` changes `main` and removes ports] → The persistence logic (encode/decode, `persist`, `CONTINUE`) stays pure Elm and is independent of transport; only the `saveState`/`loadState` port wiring needs porting to `Browser.element`/flags if that change lands first. Rebase whichever lands second.
- [Snapshot contains large `known` sets] → The world is a small grid and sets are bounded by explored tiles; JSON is a few KB, localStorage limit is ~5MB.
- [Restoring `ScreenStation` after a turn ended there] → The saved model includes `parts`, `upgrades`, `fuel`, `oxygen`, so the station screen's buttons behave identically; covered by a test.

## Migration Plan

No data migration: no save existed before. The key is versioned (`spacea.run.v1`) and unknown versions are ignored. Rollback removes the save logic and the `CONTINUE` button; stale `localStorage` data is simply ignored by older builds.

## Open Questions

None.
