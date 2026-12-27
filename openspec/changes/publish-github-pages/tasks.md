# Tasks

## 1. gh in devenv

- [x] 1.1 Add `pkgs.gh` to `packages` in `devenv.nix`; verify with `devenv shell --no-tui -- gh --version` that `gh` is on the shell PATH, and run `devenv test` to confirm the shell still builds and the Elm tests pass

## 2. GitHub Actions workflow

- [x] 2.1 Create `.github/workflows/pages.yml` with triggers `push`, `pull_request` and `workflow_dispatch`, one job on `ubuntu-latest` with `permissions: { pages: write, id-token: write }` and `concurrency: { group: pages, cancel-in-progress: false }`; steps: `actions/checkout@v5`, `cachix/install-nix-action@v31`, `cachix/cachix-action@v16` with `name: devenv`, `nix profile add nixpkgs#devenv`, `devenv test`, `devenv shell --no-tui -- build`, stage `_site/` with `mkdir -p _site/src && cp index.html elm.js _site/ && cp src/port.js _site/src/`, then (only on `github.event_name == 'push' && github.ref == 'refs/heads/main'`) `actions/upload-pages-artifact@v3` with `path: _site` and `actions/deploy-pages@v4` in a `github-pages` environment whose URL is the deploy step's `page_url`; verify the YAML parses (`python3 -c "import yaml,sys; yaml.safe_load(open('.github/workflows/pages.yml'))"` or an equivalent check) and that the stage command's listed files exist after a local `devenv shell --no-tui -- build`
- [x] 2.2 Verify the workflow's build and stage commands locally from the repo root: run `devenv shell --no-tui -- build` then run the stage command and confirm `_site/index.html`, `_site/elm.js` and `_site/src/port.js` exist and `_site` contains no other files; remove `_site/` afterwards

## 3. Repository front page

- [x] 3.1 Add `README.md` at the repo root: one-paragraph description of Spacea (Elm + canvas tile-exploration game), the play link `https://rickcursive.github.io/space-a/`, local dev pointer to `docs/setup.md` with the daily commands (`devenv test`, `devenv shell --no-tui -- dev`), and a note that no license has been chosen yet; verify every relative link in the README resolves to an existing file in the repo

## 4. Publishing docs

- [x] 4.1 Update `AGENTS.md`: add a publishing bullet naming `.github/workflows/pages.yml`, that pushes to `main` run checks and deploy to GitHub Pages while pull requests only run checks, and the live URL `https://rickcursive.github.io/space-a/`; verify the file still lists setup, checks, build and dev commands unchanged
- [x] 4.2 Update `docs/setup.md`: add a short "Publishing" section with the workflow file, the push-to-`main` deploy trigger, the PR checks-only behavior and the live URL, and a "First-time GitHub setup" subsection with the `gh` bootstrap: `gh auth login`, `gh auth setup-git`, `git remote set-url origin https://github.com/rickcursive/space-a.git`, and `gh api --method POST repos/rickcursive/space-a/pages -f build_type=workflow` (check `gh api repos/rickcursive/space-a/pages` first; fallback Settings → Pages → Source = `GitHub Actions`), plus `gh run watch`; verify the setup steps above it are unchanged

## 5. Integration check

- [x] 5.1 Run `devenv test` and `devenv shell --no-tui -- build` and confirm both pass unchanged (no game source or test files touched); run `openspec validate publish-github-pages --strict` and confirm the change is valid

## Workflow follow-up

- One-time GitHub bootstrap with `gh` (repo is already public): `gh auth login`, `gh auth setup-git`, `git remote set-url origin https://github.com/rickcursive/space-a.git`, then `gh api repos/rickcursive/space-a/pages` to check and `gh api --method POST repos/rickcursive/space-a/pages -f build_type=workflow` to set the Pages source to GitHub Actions (fallback: Settings UI).
- Push `main` and follow the run with `gh run watch`; confirm the site loads at `https://rickcursive.github.io/space-a/`.
- Merge the worktree branch into `main` with a Conventional Commit, then remove `.worktrees/publish-github-pages` and the branch.
- Archive the change after the site is live, syncing the new `publishing` capability to `openspec/specs/`.
