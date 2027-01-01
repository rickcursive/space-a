# Proposal

## Why

The level editor's only way to keep a level is to copy an Elm `ManualLevel` literal from an export panel and paste it into `manualLevels` in `src/Main.elm`, then rebuild and redeploy the game. Every save or iteration is a code change, and sharing a level means sharing code. The editor should export and import levels as files instead.

## What Changes

- The editor gains a **name** field: the level's `name`, edited in place with a DOM text overlay (the app's first DOM control, shown only while editing the name).
- `EXPORT` no longer produces an Elm literal in a text panel: it downloads the current editor level as a JSON file (`<name>.json`) carrying the `ManualLevel` fields (`name`, `originX`, `originY`, `cols`, `rows`, `start`, `startRot`, `station`, `tiles`). The text panel and its Copy control are replaced by the download; the export adds the missing `startRot` and takes the level name from the name field instead of the hardcoded `"level"`.
- `IMPORT` reads a previously exported JSON level file and loads it back into the editor: cells, painted tiles, rotations, start, start rotation and station are restored so the level can be edited and re-exported. A file that is not a valid level shows an error and leaves the editor unchanged.
- **BREAKING (workflow)**: exporting an Elm literal to paste into `manualLevels` is removed. The in-code level list is no longer how levels are kept.

Out of scope (deliberately deferred):

- No level library in `localStorage`, no `SAVE` control, no change to the `LEVELS` screen, `manualLevels` or the manual-level `CONTINUE` slot. Levels still become playable only through code for now.
- No name-collision suffixing (`name (n)`) — nothing writes to a shared list yet, so there is nothing to collide with.
- No fetching level files from a `levels/` folder at startup, and no level file format beyond the exported JSON.
- No level validation (unchanged).

## Capabilities

### New Capabilities
(none)

### Modified Capabilities
- `level-editor`: the export requirement changes from an Elm `ManualLevel` literal in a text panel with a Copy control to a JSON file download; a new import requirement covers reading a level file back into the editor; a new name-field requirement covers editing and keeping the level name.

## Impact

- `src/Main.elm`: editor model gains a `name` field and an import error state; `exportLevel` becomes a JSON encoder (`elm/json` is already a direct dependency) and a decoder builds an `EditorState` from a decoded `ManualLevel`; new `Msg`/update branches for name edits, import success and import failure; frame view carries the name field rect, the import/export controls and the error text; `copyText` port usage is dropped from the editor.
- `src/port.js`: downloads the JSON file (Blob + `<a download>`), opens a file picker and reads the chosen file (`<input type="file">` + `FileReader`) sending its text back to Elm, and shows/positions the DOM `<input>` over the name field rect.
- `tests/GameTest.elm`: tests for the exported JSON shape, the decode → editor round trip (cells, tiles, rotations, start, startRot, station, name), invalid/missing file handling, and name editing.
- `openspec/specs/level-editor`: the export requirement is replaced and the import and name requirements added after archive.
- `openspec/specs/canvas-hud`: the "no DOM controls outside the canvas" requirement needs a documented exception for the name input overlay (delta added).
