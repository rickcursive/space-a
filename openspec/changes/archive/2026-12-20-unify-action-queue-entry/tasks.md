# Tasks

## 1. Shared queueing step

- [x] 1.1 Add `queueAction : Action -> Model -> Model` in `src/Main.elm` next to `addAction`: append via `addAction`, and when the queue changed set `interactive = True`; verify with a test that `queueAction East` on a non-interactive model with room appends `East` and sets `interactive = True`, and that `queueAction East` on a full queue leaves `queue` and `interactive` unchanged
- [x] 1.2 Route `AddAction`, `MenuScan` and the `tapTile` path commit through `queueAction`; verify with a test that the HUD `N` button (via `HudAction "N"`) on a non-interactive model appends the action and enables interactive mode, and that HUD Undo (`HudAction "Undo"`) on a non-interactive model with a non-empty queue removes the action and enables interactive mode

## 2. Explicit Submit only

- [x] 2.1 Remove the auto-submit branch in `tapTile` (`List.length committed.queue >= maxActions -> beginExecution`); verify with a test that committing a path that fills the queue to `maxActions` leaves the model not executing, keeps the queue at `maxActions`, and opens the menu with `Scan` disabled
- [x] 2.2 Remove the auto-submit branch in `MenuScan`; verify with a test that `MenuScan` bringing the queue to `maxActions` keeps the model not executing, leaves the queue at `maxActions`, and closes the menu
- [x] 2.3 Replace the three auto-submit tests in `tests/GameTest.elm` (`filling the queue through a committed path auto-submits`, `Scan filling the queue auto-submits`, `HUD actions filling the queue do not auto-submit`) with the full-queue-stays-queued tests and a test that `Submit` from the HUD and from the tile menu both start execution; verify `devenv test` passes

## 3. HUD interactive previews

- [x] 3.1 Verify with a test that after a HUD queue edit enables interactive mode, `drawView` emits non-empty `borders` and `queuePath` for the queued moves; verify `devenv shell --no-tui -- build` succeeds
- [x] 3.2 Verify with a test that a HUD queue edit from a non-interactive model does not open the tile action menu (`menu == Nothing`)

## 4. Spec sync

- [x] 4.1 Verify `openspec validate unify-action-queue-entry --strict` passes with the delta specs for `tile-navigation` and `canvas-hud`

## Workflow follow-up

- Archive the change after implementation and verification, syncing the main specs in the same Conventional Commit.
