# Design

## Context

See proposal.md - Why. The station screen footer is built in `drawView`'s `ScreenStation` branch in `src/Main.elm` as a list of `ButtonView` values passed to `stationLayout` (`src/Main.elm:5769-5786`). `stationLayout` (`src/Main.elm:1360`) receives that footer list and chunks it by `m.fcols` (3 in every tier) into rows, measuring each row's width from the button labels and laying the buttons out as `footerButtons`; it also computes `footW`/`footH` and the `contentH` (so the box height and vertical centring) from the footer. `updateScreen` (`src/Main.elm:4588`) has an `"end-run"` branch setting `screen = ScreenResult, endReason = RunEnded`; `persistValue` (`src/Main.elm:3037`) has an `"end-run"` branch clearing the save when `ScreenStation -> ScreenResult`.

The run-end outcome is a two-constructor type `RunEnd = RunLost | RunEnded` (`src/Main.elm:414`). `endReason : RunEnd` is a `Model` field (`src/Main.elm:1006`, default `RunLost` in `init`), a `SavedRun` field (`src/Main.elm:2475`), encoded as `"endReason"` (`src/Main.elm:2645`, `endReasonName` `src/Main.elm:2703`) and decoded by `endReasonDecoder` (`src/Main.elm:2902`, accepting `"run-lost"` and `"run-ended"`). The only place `endReason` is ever set to `RunEnded` is the `"end-run"` branch in `updateScreen`; losses always set `RunLost` (`src/Main.elm:3370`, `src/Main.elm:3894`). The result title in `drawView` (`src/Main.elm:5667`) maps `RunLost -> "GAME OVER"` and `RunEnded -> "RUN ENDED"`.

`src/port.js` draws the station panel entirely from the layout Elm sends (`s.layout` in `drawScreen`, `src/port.js:1108`); no button labels or counts live there.

Tests that touch the button: `tests/GameTest.elm:1492` (`"End run shows RUN ENDED with turns and salvage parts"`), `:1525` (`"station screen buttons are disabled while not at the station"`), `:4485` (station footer list `[("Refuel", False), ("Undock", True), ("End run", True)]`), `:4528` (`"End run shows RUN ENDED on the result screen"`), `:4550` (`"the result screen shows the salvage parts held"`), `:4871` (START/PLAY AGAIN dialogue test uses `end-run` to reach the result screen), `:1948` (glide input-freeze list), `:2386` and `:2493` (footer button count `== 3`), and the persistence tests at `:6448`, `:6463`, `:6477-6478`, `:6482`, `:6492`.

## Goals / Non-Goals

**Goals:**
- Remove the voluntary run end at the station and every trace of the `RUN ENDED` outcome from code, save format and tests.
- Keep the station panel layout data-driven, so shrinking the footer from three buttons to two reuses `stationLayout` with no `port.js` change.
- Keep the save format tolerant: old saves that still carry `"endReason": "run-ended"` or the field itself must not break `CONTINUE`.

**Non-Goals:**
- Changing the loss rules, the result screen's `GAME OVER` flow, or how the result screen is reached on a lost turn.
- Adding a different way to end or abandon a run (e.g. a confirm dialog on a new `END RUN`).
- Styling the remaining footer buttons differently (e.g. colouring `UNDOCK`) or relocating them.

## Decisions

### Drop the `OUTCOME` concept: one result title, no `RunEnd`
With `END RUN` gone, the only run-ending outcome is a loss, so `RunEnd`/`RunEnded` and `endReason : RunEnd` become dead weight. Remove the `RunEnd` type, the `endReason` model/save field, `endReasonName`, `endReasonDecoder` and the `"endReason"` encoder entry; the result title in `drawView` becomes the constant `"GAME OVER"`. `SavedRun` keeps `status`, which is now always `Lost` when the result screen is reached (status is still needed for the playing run).
- Alternative: keep `RunEnd` with only `RunLost`. Rejected: a single-constructor sum type adds no information and every encoder/decoder branch would be trivial.
- Alternative: keep `endReason : RunEnd` on the model untouched and only delete the button. Rejected: it leaves a dead `RunEnded` constructor and a dead `"RUN ENDED"` branch in the result title and encoder/decoder, which the specs no longer allow.

### Keep the save version, decode tolerantly
`saveVersion` stays `2`: `endReason` is removed from the encoder and the decoder simply stops requiring the `"endReason"` field. Any older v2 save that still contains `"endReason"` decodes fine because Elm's `JD.field` ignores unknown fields, and a v2 save written from now on lacks the field, so it also decodes. No v3 bump is needed because nothing about the meaning of the remaining fields changes.
- Alternative: bump `saveVersion` to 3. Rejected: it would discard every existing saved run for a field whose removal is backwards-compatible on decode.

### Remove the `"end-run"` action entirely instead of disabling it
Delete the `"end-run"` branch in `updateScreen` and the `"end-run"` branch in `persistValue`. An unknown screen action already falls through to `( model, Cmd.none )` and `persistValue`'s `_ -> Nothing`, so deleting the branches means a stale `ScreenAction "end-run"` (from an old canvas, devtools, or a stale screen payload) is a no-op rather than an accidental run end. No button is emitted, so `port.js`'s `hitButton` can never produce it.
- Alternative: keep the branch but gate it on `enabled`. Rejected: the station screen builds its own buttons, so no enabled `end-run` button exists; keeping the branch keeps the failure mode reachable from a crafted action.

### Footer shrinks to `REFUEL` and `UNDOCK`
The `footer` list in the `ScreenStation` payload drops its third entry. `stationLayout` already sizes, wraps and hit-tests arbitrary footer lists; with two items and `fcols = 3` they sit on one row. `contentH` shrinks by one footer row only if the footer would previously have wrapped (it does not at `fcols = 3`), so the panel height is unchanged apart from the button width derived from the longer `END RUN` label. No `stationLayout` or `port.js` change.
- Alternative: put `UNDOCK` alone or move `REFUEL` into the rows. Rejected: the two footer actions are already consistent and the spec keeps them as footer buttons.

## Risks / Trade-offs

- [Old saves that still carry `"endReason"`] -> The decoder stops reading the field and Elm's JSON decoder ignores unknown fields; a result-screen save is cleared anyway (`saveForScreen` returns `""` for `ScreenResult`).
- [Tests reach the result screen via `ScreenAction "end-run"`] -> Rewrite `tests/GameTest.elm:1492`, `1525`, `4485`, `4528`, `4550`, `4871`, `6448-6492` to reach `ScreenResult` by a lost turn (`loseRun` / `oxygen = 1` submit) or to assert the `end-run` action is now a no-op; update the footer button count assertions at `2386` and `2493` from 3 to 2.
- [`station screen buttons are disabled while not at the station`] -> Its `"end-run"` entry becomes a no-op check; keep it or drop it in favour of asserting `ScreenAction "end-run"` changes nothing on a docked model.
- [The archived `station-endless-mode` change introduced `Result screen on run end`; renaming the requirement avoids a MODIFIED delta that omits its removed `RUN ENDED` scenario] -> The `game-flow` delta removes the old requirement and adds `Result screen on a lost run`, mirroring how `station-endless-mode` itself replaced `Result screen when a run ends`.
- [Station panel layout tests assert three footer buttons] -> The station panel keeps four upgrade rows (fuel tank, oxygen tank, action slots, scanner) and now has two footer buttons; update the assertions to the actual counts (`tests/GameTest.elm:2359`, `2386`, `2493`).
