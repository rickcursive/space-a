# Spec Delta

## Purpose

Test and publish Spacea from the GitHub repository: continuous checks on every push and pull request, and an automatic deploy of the static game bundle to GitHub Pages from `main`.

## ADDED Requirements

### Requirement: Static game bundle
The published site SHALL consist of exactly the runtime files the game needs: `index.html`, the built `elm.js`, and `src/port.js`, served from the repository root path. `index.html` SHALL load `elm.js` and `src/port.js` with relative paths so the game runs under the `/space-a/` Pages subpath without edits.

#### Scenario: Built files are the deployed artifact
- **WHEN** the deploy job stages the site after `elm make src/Main.elm --output=elm.js`
- **THEN** the staged directory contains `index.html`, `elm.js` and `src/port.js` and no test, spec, worktree or build-cache files

#### Scenario: Game runs under the Pages subpath
- **WHEN** the site is served from `https://rickcursive.github.io/space-a/`
- **THEN** `index.html` loads `elm.js` and `src/port.js` relative to that path and the game starts

#### Scenario: Published build is not committed
- **WHEN** a change is pushed to the repository
- **THEN** `elm.js` is not tracked in git and is produced by the workflow build

### Requirement: Continuous checks on every push and pull request
Every push and pull request to the repository SHALL run the project's checks in CI using the devenv environment defined in `devenv.nix`, including the Elm test suite (`devenv test`) and the game build.

#### Scenario: Tests fail on a pull request
- **WHEN** a pull request has a failing test in `tests/GameTest.elm`
- **THEN** the workflow run fails and no Pages deployment happens

#### Scenario: Build failure blocks deployment
- **WHEN** `elm make src/Main.elm --output=elm.js` fails on a push to `main`
- **THEN** the workflow run fails and the previously deployed site stays live

#### Scenario: Pull request runs checks without deploying
- **WHEN** a pull request event triggers the workflow
- **THEN** tests and build run and the deploy steps are skipped

### Requirement: Automatic deployment to GitHub Pages on push to main
A push to `main` that passes the checks SHALL upload the staged static bundle as a Pages artifact and deploy it to GitHub Pages, and the live site SHALL be available at `https://rickcursive.github.io/space-a/`.

#### Scenario: Push to main deploys the site
- **WHEN** a commit is pushed to `main` and tests and build pass
- **THEN** the workflow uploads the staged `_site` directory and deploys it to GitHub Pages, and the deploy step reports the Pages URL

#### Scenario: Deploy uses the Pages environment and token
- **WHEN** the deploy job runs
- **THEN** it requests `pages: write` and `id-token: write` permissions and targets the `github-pages` environment with the deployed URL as output

#### Scenario: Overlapping pushes queue instead of racing
- **WHEN** two pushes to `main` happen while a deployment is in progress
- **THEN** the Pages concurrency group serialises them so an older run does not overwrite a newer deploy

#### Scenario: Only the default branch deploys
- **WHEN** a push happens on a branch other than `main`
- **THEN** the checks run and no Pages deployment happens

### Requirement: Repository front page
The repository root SHALL include a `README.md` describing what Spacea is, linking to the playable site at `https://rickcursive.github.io/space-a/`, and pointing to `docs/setup.md` for running it locally.

#### Scenario: README shows the play link and local setup path
- **WHEN** a visitor opens the repository front page on GitHub
- **THEN** the README explains the game, links to the Pages URL and names `docs/setup.md` for local development

### Requirement: Publishing documentation
`AGENTS.md` and `docs/setup.md` SHALL document the publish pipeline: the workflow file, that pushes to `main` deploy and pull requests only test, and the site URL. `docs/setup.md` SHALL also document the one-time GitHub bootstrap with `gh`: `gh auth login`, `gh auth setup-git`, switching `origin` to the HTTPS URL, enabling the Pages source (GitHub Actions) via `gh api` or the Settings UI, and following a run with `gh run watch`.

#### Scenario: Contributor reads how publishing works
- **WHEN** a contributor opens `AGENTS.md` or `docs/setup.md`
- **THEN** they find the workflow file path, the deploy trigger (`push` to `main`), and the live URL

#### Scenario: First-time GitHub setup is scripted with gh
- **WHEN** a contributor follows the first-time GitHub setup in `docs/setup.md`
- **THEN** the steps cover `gh auth login`, `gh auth setup-git`, `git remote set-url origin https://github.com/rickcursive/space-a.git`, enabling the Pages source with `gh api` (or the Settings UI fallback) and `gh run watch`

### Requirement: No open license yet
The repository SHALL go public without a `LICENSE` file; no open-source license SHALL be added by this change.

#### Scenario: Public repo without a license file
- **WHEN** the repository visibility is changed to public
- **THEN** no `LICENSE` file exists in the repository root
