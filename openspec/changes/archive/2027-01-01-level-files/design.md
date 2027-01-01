# Design

## Context

See `proposal.md` - Why. Current state that shapes the design:

- `src/Main.elm` is a single module: `ManualLevel` (`src/Main.elm:620`), `EditorState` (`717`), `editorAction`/`paintEditor` (`6561`), `exportLevel` (`9249`), `editorCellCode`/`tileForEditor` (`1206`), frame view for the editor (`~9020-9116`).
- `src/port.js` draws everything (world, HUD, screens, editor export panel) and routes pointer/key input over the existing ports (`hudAction`, `keyAction`, `screenAction`, `tileTap`); `copyText` (`port.js:2653`) writes to the clipboard.
- `elm/json` is already a direct dependency; `elm.json` has a single source directory `src`.
- `manualLevels : List ManualLevel` is empty and `LEVELS`/`CONTINUE` read from it; nothing in this change touches them.

## Goals / Non-Goals

**Goals:**
- The exported file is the full `ManualLevel` record as JSON, and importing it rebuilds the exact editor state (sparse cells, tiles, rotations, start, startRot, station).
- The editor stays canvas-drawn except the name text input, which is the single DOM overlay in the app.
- The change is limited to `src/Main.elm`, `src/port.js` and `tests/GameTest.elm`; build, deploy and storage are untouched.

**Non-Goals:**
- No `localStorage` level library, no `SAVE` control, no `LEVELS`/`CONTINUE`/`manualLevels` change, no name collision suffixing.
- No startup fetch of level files; no `levels/` folder and no generated manifest.
- No level validation; no new tile kinds or editor features.

## Decisions

### JSON shape: the `ManualLevel` record verbatim
The file is `{"name","originX","originY","cols","rows","start":{"x","y"},"startRot","station":{"x","y"},"tiles":["…"]}` — exactly the `ManualLevel` record `manualLevels` holds. `Json.Decode`/`Json.Encode` (in `src/Main.elm`, next to the existing save encoder/decoder) map straight onto it; `elm/json` is already a dependency. Decoding tolerates a missing `startRot` as `0` and rejects wrong types so a stray file produces an error instead of a half-built editor.

Alternative: the existing 2-char code text lines without JSON — rejected because the user asked for JSON and it needs a hand-written parser for no gain.
Alternative: an Elm record literal file compiled into the build — rejected because the browser cannot read a directory and it re-couples saving to a rebuild.

### Editor state <-> `ManualLevel`
Export already walks the bounding box of `ed.cells` (`boundsOfCells`) and calls `editorCellCode` per cell (`9008-9120`); keep that walk and write the codes into `ManualLevel.tiles`, with `originX/originY/cols/rows` from the bounds, `start`/`station` as `(0,0)` when unset, `startRot` from `startRotLetter`, and `name` from the new editor name field (default `level` when empty). The station quadrant cells keep the same 2-char codes `editorCellCode` writes, so import can reverse them: a cell code whose first character is `9` is outside the sparse cell set, other codes re-add the cell; `1s`-`1v` sets `start` + `startRot`; `5x` sets `station` to the top-left cell of the 2x2 footprint; `2a`-`2d`/`6a`-`6d`/`7a`-`7d` set `tiles` + `rots`.

Import lives in Elm as `decodeLevel : String -> Result String ManualLevel` plus `editorFromLevel : ManualLevel -> EditorState`; the browser side only hands over the file's text.

### DOM overlay for the name field
`port.js` creates one `<input type="text">` (positioned over the name field rect from the editor frame view, same style discipline as the canvas) when the frame view reports name editing, and wires `Enter`/blur to a new port `nameText : (String -> msg) -> Sub msg` plus `editName : Bool -> Cmd msg` for show/hide. This keeps the Elm state machine pure and testable; the input is the only DOM control (delta in `canvas-hud`).

Alternative: on-canvas text entry through generic key actions — rejected because it needs per-character key mapping and has no soft keyboard on mobile.
Alternative: name from the file name only — rejected by the user; the name is an editable field.

### File download and file picker in `port.js`
`EXPORT` calls a port `downloadLevel : { name : String, content : String } -> Cmd msg`; `port.js` builds a `Blob` (`application/json`), an object URL, a temporary `<a download="<name>.json">` and clicks it. `IMPORT` calls `pickLevel : () -> Cmd msg`; `port.js` keeps a hidden `<input type="file" accept="application/json,.json">`, opens it, reads the file with `FileReader` and sends the text over `levelFile : (String -> msg) -> Sub msg`. Both Elm messages are simple: `LevelFile String` decodes into `EditorState` or sets an `importError : Maybe String` shown in the editor panel; `downloadLevel` is fired from the existing update branch.

Alternative: clipboard copy/paste (the current flow) — rejected by the user: files are the requested medium.

## Risks / Trade-offs

- [DOM overlay input drifts from canvas layout on resize] → the overlay is positioned from the same frame-view rect used to draw the field, and hidden when the editor closes or the screen changes; browser check covers a resize while editing.
- [Import of a hand-edited file with mismatched `cols`/`rows` or short rows] → decode validates row count and 2-char cell codes and returns an error shown in the editor, leaving the editor unchanged.
- [Station code mismatch between export and import] → export uses `editorCellCode` for station cells too (not the hardcoded `"50"` in `exportLevel` today), so the quadrant letter survives the round trip; a round-trip test pins this.
- [Removing the text panel removes the copyable literal some docs/spec examples rely on] → the spec delta replaces the export requirement and `manual-levels` still accepts literals in code; no code path depends on the old panel.

## Migration Plan

No data migration: no levels exist in code (`manualLevels = []`), no storage keys change. After implementation the editor's export/import replaces the literal workflow; levels created the old way remain valid `ManualLevel` values in `manualLevels`.
