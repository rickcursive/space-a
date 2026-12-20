# Tasks

## 1. Disabled button style

- [x] 1.1 Change `menuButtonStyle` in `src/Main.elm` to take a `disabled : Bool` and return muted colors and a `not-allowed` cursor when `True`, keeping the current declarations when `False`; verify with `devenv shell --no-tui -- build` that `viewMenu` compiles
- [x] 1.2 In `viewMenu`, compute the disabled condition for `Scan` (`List.length model.queue >= maxActions`) once and pass it to both `menuButtonStyle` and `StyledAttr.disabled`; verify `Undo` and `Submit` still render with the enabled style

## 2. Verification

- [x] 2.1 Run `devenv test` and confirm all existing navigation and menu tests pass (no behavior change)
- [x] 2.2 In the dev server (`devenv shell --no-tui -- dev`), fill the queue to N actions, open the tile action menu, and confirm `Scan` is visibly dimmed with a `not-allowed` cursor while `Undo` and `Submit` look enabled; confirm clicking the disabled `Scan` does nothing

## Workflow follow-up

- Archive the change after review with `openspec-archive-change`.
