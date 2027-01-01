# Memory

Notes Lumo Code keeps across sessions. Edit freely.

- spacea is a devenv project; env in devenv.nix/devenv.yaml, devenv.lock committed; setup docs in docs/setup.md; AGENTS.md is short pointer doc. Auto-activation via `eval "$(devenv hook bash)"` in ~/.bashrc, `devenv allow` granted.
- Any new tool/package introduced MUST be added to devenv config (devenv.nix / devenv.yaml inputs), never installed globally (no nix profile install).
- Whenever tooling/setup/requirements change, verify and update docs (docs/setup.md, AGENTS.md) to match.
- Coding philosophy: Evan Czaplicki's "The Life of a File" — start small/single module, let types and modules grow from real usage; no premature splitting/abstraction/one-line helpers.
- spacea Elm app: single src/Main.elm (ports+rules+HUD via elm-css), renderer src/port.js (Canvas 2D), tests in tests/GameTest.elm. Commands: `devenv test` runs elm-test-rs; `devenv shell --no-tui -- build` = elm make src/Main.elm --output=elm.js; `devenv shell --no-tui -- dev` = elm-live on :8000.
- `.lumo/` (Lumo Code project memory) is tracked and may be committed, but always in its own separate commit — never mixed with code or docs changes.
- After openspec-archive-change, commit code + synced main specs + archived change as one Conventional Commit (feat(...): ...) without waiting to be asked; archive guidance in openspec/config.yaml is advisory only.
- Only run automated tests (devenv test / devenv shell --no-tui -- build); never verify manually with curl/grep against dev server or browser checks — user does manual browser checks themselves.
- When merging a worktree branch into main, never `git add -A` — .worktrees/ contains nested git repos that get added as embedded repos (mode 160000). .worktrees/ is now gitignored; verify `git ls-files .worktrees` is empty after merges.
- spacea src/port.js frameTick pitfall: draw subscriber schedules a RAF when frame.animating, so frameTick must only schedule a new RAF when rafId === null after sending the frame; otherwise each drawn frame doubles pending RAF callbacks (lag during long animations like the tutorial blink).
- OpenSpec project context lives in openspec/config.yaml `context:` and is injected into every create/apply/archive instruction; `operations:` only supports apply and archive.
- spacea station is a 2x2 footprint anchored top-left at stationCoord (16,0)-(17,1); onStation/stationCells in src/Main.elm; docking only on entering the footprint from a non-station tile; tile string encodes station quadrant digits 50-53; port.js draws a 32x32 stationMask clipped per tile.
- spacea merges: `git merge <branch> --no-edit` is rejected by the convco pre-commit hook (default "Merge branch ..." message); complete with `git commit -F - <<'EOF' chore(merge): merge <branch> into main` then `git worktree remove .worktrees/<topic>` and `git branch -d explore/<topic>`.
- spacea docking rule (changed 2026-12-23): only a move that ENTERS the station footprint from a non-station tile docks (stops queue, ticks, opens station screen). Moving between station tiles after undocking does NOT dock; Exec carries an `arrived` flag for finishPhase, arrivedAtStation = not onStation before && onStation after.
- you must do all changes in a new worktree. never work or commit on main
- spacea: new git worktree needs the generated, untracked .pre-commit-config.yaml copied from main (cp /home/deck/projects/spacea/.pre-commit-config.yaml .worktrees/<topic>/) before committing, otherwise prek blocks the commit ("config file not found"). It is git-hooks.nix output, not tracked.
- spacea: two Lumo Code sessions can end up in the same .worktrees/<topic> dir; the other session's `git checkout -- src/Main.elm` wipes uncommitted edits. Check peers__list / ask the user before editing a shared worktree, or use a separate worktree.
- spacea: merging a worktree branch into main uses `git merge <branch> --no-edit` which is rejected by the convco hook; instead run `git merge --no-ff <branch>` then complete with `git commit -F - <<'EOF' chore(merge): merge <branch> into main`, then `git worktree remove .worktrees/<topic>` and `git branch -d explore/<topic>`.
- spacea level editor: EXPORT/IMPORT levels as JSON files (ManualLevel verbatim, encodeLevel/decodeLevel/editorFromLevel in src/Main.elm); level name field uses a DOM <input> overlay in src/port.js (documented exception to canvas-hud's no-DOM-controls rule); ports downloadLevel/pickLevel/levelFile/editName/nameText.
