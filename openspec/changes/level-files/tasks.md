# Tasks

## 1. JSON level format in Elm

- [x] 1.1 Add `encodeLevel : ManualLevel -> Json.Encode.Value` and `decodeLevel : String -> Result String ManualLevel` in `src/Main.elm` (module next to the save encoder/decoder), accepting a missing `startRot` as 0 and rejecting wrong types, wrong row counts and non-2-char cell codes; verify with tests covering a full encode/decode round trip and rejected inputs
- [x] 1.2 Rewrite `exportLevel` (`src/Main.elm:9249`) to build a `ManualLevel` from the editor: name from the new name field (default `level` when empty), `startRot`, station cells via `editorCellCode` (not the hardcoded `"50"`), and encode it to JSON; verify with tests that the JSON matches the editor cells and that incomplete levels still encode (`src/Main.elm` export tests around `tests/GameTest.elm:10869-10980` updated)

## 2. Editor name field

- [x] 2.1 Add `name : String` to `EditorState` (default empty) and an `editor:name`/name-edit update branch taking the typed text; verify with tests that the name is set and shown in the frame view
- [x] 2.2 Add the name field rect to the editor frame view in `src/Main.elm` and draw the field and its text in `src/port.js`; verify with a draw-view test for the rect and a manual browser check of the drawn field
- [x] 2.3 Add the DOM `<input type="text">` overlay in `src/port.js` (show/position from the frame view when editing, hide on Enter/blur or leaving the editor) with new ports `editName : Bool -> Cmd msg` and `nameText : (String -> msg) -> Sub msg`, and handle them in `src/Main.elm`; verify the typed name lands in the editor state in a manual browser check

## 3. Export download

- [x] 3.1 Replace the export text panel and Copy control (`editor:copy`, `copyText` port use, panel drawing) with an `EXPORT` that sends a new `downloadLevel : { name : String, content : String } -> Cmd msg` port and downloads `<name>.json` in `src/port.js` (Blob + `<a download>`); verify with tests that `editor:export` emits the download and in a manual browser check that the file lands and its JSON matches the editor
- [x] 3.2 Update `tests/GameTest.elm` editor export tests to assert the JSON shape and the emitted download command; verify `devenv test` passes

## 4. Import file into the editor

- [x] 4.1 Add `editorFromLevel : ManualLevel -> EditorState` rebuilding the sparse cell set (`9` codes are outside it), tiles, rotations, start, startRot, station and name, plus an `importError : Maybe String` in the editor state; verify with tests that export -> import round-trips cells, tiles, rotations, start, startRot, station and name, and that invalid input leaves the editor unchanged with an error
- [x] 4.2 Add an `IMPORT` control to the editor HUD (layout, hit-testing, `editor:import` action), a new `pickLevel : () -> Cmd msg` port opening a hidden file input, and a `levelFile : (String -> msg) -> Sub msg` port carrying the chosen file's text into `LevelFile String`; verify in a manual browser check that picking an exported file restores the editor
- [x] 4.3 Draw the import error in the editor (`src/port.js` + frame view) so an invalid file is visibly reported and the editor is left unchanged; verify with a draw-view test for the error text and a manual check with a non-level file

## 5. Integration checks

- [x] 5.1 Run `devenv test` and `devenv shell --no-tui -- build`; verify all editor tests pass and the build compiles
- [ ] 5.2 Manual browser check (`devenv shell --no-tui -- dev`): paint a level with rotation and a station, set the name, export, reload, import the file, confirm the editor matches, and confirm an invalid file shows an error

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied (sync the `level-editor` and `canvas-hud` deltas into `openspec/specs/`).
- Update `docs` / help text if any mention the old export-literal workflow.
