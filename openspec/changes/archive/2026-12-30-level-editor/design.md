# Design

## Context

See `proposal.md` for motivation and `specs/` for requirements.

Current world lookup: `tileAtWithIndexAt` (`src/Main.elm:708`) resolves a coordinate through precedence station anchor > cleared set > placed freighter parts > start tile > starting ring > corridor > `seededTile` (hash of seed and coordinates). It is called from tile rendering (`cellCode`), `blocked`, `tileBlocked`/`stationBlocked`/`clusterSize`, and `stationGlidePath`. The game is a single `src/Main.elm` (state machine + rules) rendered by `src/port.js` from view records encoded in `Json.Encode`. Screens are `Screen` variants (`ScreenTitle`, `ScreenHelp`, `ScreenPlaying`, `ScreenStation`, `ScreenResult`) selected by `screenName`/`screenAction`.

## Goals / Non-Goals

Goals:
- A manual level is a plain Elm literal, pasteable into `src/Main.elm`, needing no parser, JSON or save-schema change to become playable.
- Manual levels and seeded runs share all run rules; only tile lookup differs.
- Editor UI follows the existing canvas HUD patterns (builder catalogue controls) rather than new input plumbing.

Non-Goals:
- No level validation in the editor (by request).
- No saving/loading levels to browser storage; the export + paste flow is the only persistence of level *definitions*. (Run state of the last played manual level is persisted, in its own save slot.)
- No shrinking other than from the right/bottom edge, no tile palette beyond the known tile kinds, no undo/redo.
- No changes to seeded runs, and one manual-level save slot only (not per-level saves).

## Decisions

### Data model: `ManualLevel` literal in `src/Main.elm`
```elm
type alias ManualLevel =
    { name : String
    , cols : Int
    , rows : Int
    , start : Coord
    , station : Coord          -- 2x2 anchor, top-left cell
    , tiles : List String      -- one string per row, 2 chars per tile, existing tileCode alphabet
    }
```
Tile rows reuse `tileCode`/`partTileDigit` style 2-character codes (`1` empty, `2` debris, `6` mineable debris, `7` ice, `5` station) so export and rendering share one encoding. `manualLevels : List ManualLevel` holds the pasted levels; `List.head` is not special-cased, each entry becomes a `LEVELS` row.

Alternative: JSON string/port decode — rejected because paste-into-code should be typed and compiled, not a runtime string.

### Level-aware tile lookup
Add a `Maybe ManualLevel` field to the model (the run's active level; `Nothing` for seeded runs) and thread it through the tile lookup, e.g. `tileAtFor : Model -> Coord -> Tile`, replacing the five `tileAtWithIndexAt` call sites:
- station footprint/station anchor first (unchanged),
- active manual level: outside `0 <= x < cols && 0 <= y < rows` -> blocking (no new `Tile` constructor: a boolean `inBounds` checked alongside `blocksMovement`, or a helper `blocksAt : Model -> Coord -> Bool` used by `blocked`, `stationBlocked`, `clusterSize` and rendering),
- inside the grid: the level tile, cleared/placed precedence as today (mined counts still use `model.seed` for hit counts so a manual run keeps the existing mines),
- no manual level: existing seeded path unchanged.

Out-of-grid branches are checked *before* `known` in `blocked`, so unseen coordinates off the grid block. Rendering encodes out-of-grid as its own code (e.g. `9`) so `port.js` draws the void; the rest of `tileString`/`mapCellsString` is untouched.

Alternative: represent outside as a new `Tile = Wall` constructor — rejected by the user (no new tile right now), and a bounds check keeps the encoding unchanged.

### Editor state and screen
`ScreenEditor` and `ScreenLevels` added to `Screen`; `screenName`/`screenAction`/`updateScreen` handle `"levels"`, `"level-editor"`, `"level:<index>"` (or `<name>`), `"editor:..."`. Editor state lives in the model:
`editor : { cols, rows, tiles : Dict (Int,Int) Tile, start : Maybe Coord, station : Maybe Coord, armed : EditorKind, exportOpen : Bool }`.
Resizing keeps the dict entries inside the new bounds and drops the rest. The editor reuses the existing world canvas + tile encoder to draw the grid (camera centred on the grid, tiles clipped to bounds) and the existing `hudAction`/`keyAction` ports for palette/digit keys; `tileTap` paints while `screen == ScreenEditor`.

Export panel: a text string in the frame view; `port.js` draws it in a box and provides a copy action via `navigator.clipboard.writeText` (canvas has no native selectable text; a hidden `<textarea>` overlay or clipboard write is the simplest; fallback shows the text).

### Editor HUD layout
Palette controls reuse the builder catalogue layout (`PartView`-like records: key, kind, armed, enabled) and `drawPartButton`/sprite drawing in `port.js`. Extra controls: cols `+`/`-`, rows `+`/`-`, and `EXPORT`.

### Separate manual-level save slot
`SavedRun` stays as-is plus a `level : Maybe String` (level name) field, persisted under a second local-storage key (`spacea.level.v1`) instead of `spacea.run.v1`. `Model` holds two saved runs: `saved` (seeded, shown by title `CONTINUE`) and `savedLevel` (the last manual level run). The form is the same `encodeSave`/`decodeSave` JSON, so seeded save/restore logic is reused; on restore the level name is resolved against `manualLevels` and the level state (start, station, grid) overrides the seeded init.

Ports: extend `saveState`/`stateLoaded`/`loadState` to carry a key, or add a parallel `levelSaveState`/`levelLoadState`/`levelStateLoaded` trio; loading both on init. Clearing rules are per slot: starting a seeded run clears/blocks only the seeded slot, starting a manual level touches only the level slot; losing or `TITLE` clears the slot of the run that ended. The `LEVELS` screen shows CONTINUE on the row of the saved level (when `savedLevel.level` matches its name) and starts/resumes it; a different row starts fresh and replaces the slot.

## Risks / Trade-offs

- [Tile lookup call sites drift when one is missed] -> replace `tileAtWithIndexAt` with a single level-aware helper and update all five call sites + `blocked` known-check ordering in one step; add tests for off-grid blocking from unseen tiles.
- [Canvas text is not selectable/copyable for export] -> provide a copy button (clipboard port) and/or a DOM overlay textarea; test the literal string in Elm tests and verify copy manually in the browser.
- [Station glide path may leave the grid] -> the glide path uses the same bounds check, so it stays inside; if no destination inside the grid exists the station stays put (existing no-path behaviour).
- [Manual level and save/continue] -> saved runs store the seed, not the level; the manual slot stores the level name in `SavedRun` and resolves it from `manualLevels` on restore, falling back to no CONTINUE if the level was removed from code.

## Open Questions

- Copy mechanism for the export panel (clipboard port vs DOM overlay textarea) can be settled during implementation without changing specs.
