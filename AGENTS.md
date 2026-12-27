# AGENTS.md

devenv (Nix) project. The environment is defined in `devenv.nix`, inputs in `devenv.yaml`, `devenv.lock` is committed.

- Setup (first time on a machine): see `docs/setup.md`
- Enter shell manually: `devenv shell`
- Run checks: `devenv test` (runs `elm-test-rs`)
- Build: `devenv shell --no-tui -- build` (`elm make src/Main.elm --output=elm.js`)
- Dev server: `devenv shell --no-tui -- dev` (`elm-live`, serves `index.html` on <http://localhost:8000>)
- Publish: `.github/workflows/pages.yml` runs `devenv test` + the build on every push and PR; pushes to `main` also deploy the static bundle (`index.html`, `elm.js`, `src/port.js`) to GitHub Pages at <https://rickcursive.github.io/space-a/>. GitHub auth and Pages setup use `gh` (see `docs/setup.md`).
- Game code is a single `src/Main.elm` (ports + rules + state machine); the whole presentation (canvas world, HUD, tile menu, pointer hit-testing) is `src/port.js`. Tests live in `tests/GameTest.elm`.
- Add tools by editing `devenv.nix` (`packages = [ ... ]`, `languages.<lang>.enable = true`), not by installing into the global Nix profile.
- Do not edit or commit `.devenv/`.
- Commit messages must follow Conventional Commits; the `convco` git hook rejects non-conforming ones.
- OpenSpec is the workflow for changes: skills live in `.agents/skills/`, specs in `openspec/specs/`, proposed changes in `openspec/changes/`. Use the `openspec` skill to route OpenSpec work.
