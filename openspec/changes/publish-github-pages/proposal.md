# Proposal

## Why

Spacea only runs locally (`devenv shell --no-tui -- dev` on `localhost:8000`)
and the GitHub repository `rickcursive/space-a` is private and 7 commits
behind local `main`. The game is a pure static bundle (`index.html` + built
`elm.js` + `src/port.js`, no assets or network calls), so it can be tested,
built and published to GitHub Pages automatically from the repo, and played
by anyone with the link.

## What Changes

- Add a GitHub Actions workflow `.github/workflows/pages.yml`: on every push
  and pull request it installs Nix + devenv, runs `devenv test`, builds
  `elm.js` with `devenv shell --no-tui -- build`, stages only the runtime
  files (`index.html`, `elm.js`, `src/port.js`) into `_site/`, and on pushes
  to `main` uploads and deploys that artifact to GitHub Pages.
- Add a `README.md` at the repo root: what Spacea is, the play link
  (`https://rickcursive.github.io/space-a/`), and how to run it locally via
  `docs/setup.md`.
- Document publishing in `AGENTS.md` and `docs/setup.md` (workflow file,
  how to trigger a deploy, where the site lives).
- Add `gh` to the devenv packages (`devenv.nix`) and document the GitHub
  bootstrap with it in `docs/setup.md`: `gh auth login`, `gh auth setup-git`,
  the remote switched from SSH to HTTPS, enabling the Pages source with
  `gh api`, and `gh run watch` to follow the deploy.
- No license file is added yet: the repo is public (already done) without an
  open license (default copyright), licensing is deferred.

## Capabilities

### New Capabilities

- `publishing`: how the project is tested, built and published — CI checks
  on every push/PR, and the static site deployed to GitHub Pages on push to
  `main`.

### Modified Capabilities

(none)

## Impact

- New files: `.github/workflows/pages.yml`, `README.md`.
- `devenv.nix`: add `pkgs.gh` to `packages` (and the refreshed
  `devenv.lock` from `devenv update`/shell build, if it changes).
- Docs: `AGENTS.md`, `docs/setup.md`.
- No changes to `src/Main.elm`, `src/port.js`, `tests/GameTest.elm`,
  `elm.json` or `devenv.yaml`.
- Game build and runtime are unchanged; `index.html` already uses relative
  paths so it works under the `/space-a/` Pages subpath as-is.
- `localStorage` keys (`spacea.run.v1`, `spacea.settings.v1`) are per
  origin, so saves made on `localhost` do not carry over to the Pages site
  and vice versa.
