# Design

## Context

See `proposal.md` — Why. Current state that shapes the approach:

- The game is a pure static bundle: `index.html` loads `elm.js` (built by
  `devenv shell --no-tui -- build` = `elm make src/Main.elm --output=elm.js`,
  gitignored) and `src/port.js`, both with relative paths, no assets and no
  network calls. Only `localStorage` (`spacea.run.v1`, `spacea.settings.v1`)
  is used at runtime.
- Tooling is pinned by devenv: `devenv.nix`, `devenv.yaml`, `devenv.lock`.
  `devenv test` runs `elm-test-rs` plus the configured git hooks (convco);
  `devenv shell --no-tui -- <script>` runs one scripted command
  (`build`, `check`, `dev`).
- `origin` is `git@github.com:rickcursive/space-a.git` (public now, 7
  commits behind local `main`). `~/.ssh/id_ed25519` is passphrase-protected
  and there is no ssh-agent or askpass helper, so SSH push fails from the
  tool shells; `gh` with the HTTPS remote and its credential helper avoids
  that. GitHub Pages on a private repo needs GitHub Pro, which is why the
  repo was made public.

## Goals / Non-Goals

**Goals:**
- One workflow that checks every push/PR and deploys the static bundle on
  every push to `main`, using the same devenv toolchain as local dev.
- Deployed artifact contains only runtime files; no build output in git.
- Repo front page explains the game and links to the live site.

**Non-Goals:**
- No license file (licensing deferred by the user).
- No custom domain, no analytics, no PWA/offline service worker.
- No change to game source, tests, `elm.json`, or the game's devenv
  packages (only `pkgs.gh` is added for GitHub bootstrap and CI inspection).
- No Docker/NixOS module or release tagging workflow.

## Decisions

### Single job: checks + build always, deploy gated on main
One workflow `.github/workflows/pages.yml` with one job on
`ubuntu-latest`:

1. `actions/checkout@v5`
2. `cachix/install-nix-action@v31`
3. `cachix/cachix-action@v16` with `name: devenv` (public cache)
4. `nix profile add nixpkgs#devenv`
5. `devenv test`
6. `devenv shell --no-tui -- build` (produces `elm.js`)
7. stage `_site/`: `mkdir -p _site/src && cp index.html elm.js _site/ &&
   cp src/port.js _site/src/`
8. only when `github.event_name == 'push' && github.ref == 'refs/heads/main'`:
   `actions/upload-pages-artifact@v3` (`path: _site`) and
   `actions/deploy-pages@v4`

Triggers: `push`, `pull_request`, `workflow_dispatch`.

Alternative: two jobs (checks, deploy). Rejected: each job pays the cold
Nix + devenv setup separately; a single job reuses the same shell for tests,
build and staging while the step condition still skips deploy on PRs and
non-`main` branches.

Alternative: commit `elm.js` to a `gh-pages` branch or `docs/`. Rejected
earlier in exploration (option B): build output in git can go stale, and
Option A keeps the toolchain in devenv.

### Install devenv the documented way, build in CI
Follow devenv's GitHub Actions guide (`nix profile add nixpkgs#devenv`
after installing Nix, with the `devenv` Cachix cache) instead of a
container image or prebuilt elm. Keeps the workflow short and matching the
pinned `devenv.lock`. `elm.js` is rebuilt every run; `elm make` downloads
Elm packages from `package.elm-lang.org` on each run (small, no cache
step needed).

### Stage only runtime files into `_site/`
Deploying the repository root would publish `openspec/`, `.agents/`,
`tests/` and `.lumo/` as static files. The stage step copies exactly
`index.html`, `elm.js`, `src/port.js`, which matches the `Static game
bundle` requirement.

### Permissions, environment, concurrency
`permissions: pages: write, id-token: write` on the job (or workflow);
`environment: name: github-pages, url: ${{ steps.deployment.outputs.page_url }}`;
`concurrency: { group: pages, cancel-in-progress: false }` so overlapping
pushes queue rather than race.

### Pages source is a manual repo setting
If `actions/configure-pages` is not used, the workflow assumes Settings →
Pages → Source is `GitHub Actions`. That one-time setting is done once
from the CLI with `gh api --method POST repos/rickcursive/space-a/pages -f
build_type=workflow` (falling back to the Settings UI if the call errors
because Pages is already enabled). The workflow stays free of repo-admin
permissions and never tries to turn Pages on itself.

### GitHub bootstrap via `gh`
Add `pkgs.gh` to `devenv.nix` `packages` (it must come from devenv, never a
global install). The one-time setup, documented in `docs/setup.md`:

1. `gh auth login` (GitHub.com, HTTPS, browser or token)
2. `gh auth setup-git` (installs gh's credential helper for `github.com`)
3. `git remote set-url origin https://github.com/rickcursive/space-a.git`
   (switches `origin` off the passphrase SSH key)
4. `gh api --method POST repos/rickcursive/space-a/pages -f
   build_type=workflow` (Pages source = GitHub Actions)
5. `git push origin main`, then `gh run watch` / `gh run view --log-failed`

Alternative: `eval "$(ssh-agent -s)" && ssh-add ~/.ssh/id_ed25519` and keep
the SSH remote. Rejected by the user: the agent only lives per terminal
session and the passphrase prompt breaks tool shells. `gh` also gives the
Pages API and run logs without leaving the shell. `gh` is a dev-side tool
only; the workflow never calls it.

### README at the repo root
Short `README.md`: one-paragraph pitch of Spacea, the play link
`https://rickcursive.github.io/space-a/`, and a pointer to
`docs/setup.md` plus the daily devenv commands (`devenv test`,
`devenv shell --no-tui -- dev`). No screenshots or badges (nothing to
link yet).

### Docs updates
- `AGENTS.md`: add a publishing bullet (workflow file, push to `main`
  deploys, PRs only test, live URL).
- `docs/setup.md`: add a short "Publishing" section with the same facts.

## Risks / Trade-offs

- [First workflow run is slow: Nix + devenv cold build] → `cachix-action`
  with the `devenv` cache warms subsequent runs; Actions minutes are free
  for public repos.
- [Pages on a private repo requires GitHub Pro] → repo becomes public
  before Pages is enabled (manual step in the migration plan).
- [`devenv test` runs git hooks including `convco`; on a detached CI
  checkout or a merge commit the commit-msg hook could fail] → if it does,
  switch step 5 to `devenv shell --no-tui -- check` (runs `elm-test-rs`
  only) in the same task pass and note it.
- [devenv may ask for `devenv allow` on first run in a fresh checkout] →
  if CI prompts/fails, add `devenv allow` before `devenv test`.
- [Old `main` commits are 7 behind local; pushing publishes them] → push
  happens only after the change is merged; the repo is already public and
  nothing sensitive is in history beyond what was reviewed.
- [`gh api --method POST .../pages` errors if Pages is already enabled] →
  check with `gh api repos/rickcursive/space-a/pages` first; otherwise set
  the source in Settings.
- [gh stores the token in `~/.config/gh/hosts.yml` if no system keyring is
  available] → user-home file, not in the repo; acceptable for this single
  user machine.
- [`localStorage` saves do not carry over between `localhost` and the
  Pages origin] → documented in the proposal; no migration.

## Migration Plan

1. Implement on the `explore/publish-github-pages` worktree: add
   `.github/workflows/pages.yml`, `README.md`; add `pkgs.gh` to
   `devenv.nix`; update `AGENTS.md` and `docs/setup.md`.
2. Merge the branch to `main` and commit the Conventional Commit.
3. One-time GitHub bootstrap with `gh`: `gh auth login`, `gh auth setup-git`,
   `git remote set-url origin https://github.com/rickcursive/space-a.git`,
   then `gh api --method POST repos/rickcursive/space-a/pages -f
   build_type=workflow` (or Settings → Pages → Source = `GitHub Actions`).
4. `git push origin main`; follow the run with `gh run watch`; check the live
   site at `https://rickcursive.github.io/space-a/`.
5. Rollback: revert the commit (the workflow stops deploying; the last
   deployed site stays until Pages is disabled in Settings).

## Open Questions

- Custom domain and open-source license: deferred, both are additive later
  and do not change this design.
