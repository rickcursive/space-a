# Development setup

This project uses [devenv](https://devenv.sh) (Nix under the hood). One-time setup per machine.

1. Install Nix with flakes enabled: <https://nixos.org/download>
2. Install devenv: `nix profile install nixpkgs#devenv`
3. Add the shell hook to your shell config and open a new terminal:
   - bash (`~/.bashrc`): `eval "$(devenv hook bash)"`
   - zsh (`~/.zshrc`): `eval "$(devenv hook zsh)"`
   - fish (`~/.config/fish/config.fish`): `devenv hook fish | source`
4. In the repo root: `devenv allow`
5. `cd` into the repo. The prompt shows `(devenv)` and the environment activates automatically.

Verify: `devenv test`

Daily commands: `devenv shell` (enter manually), `devenv test` (checks), `devenv update` (bump inputs).

## Publishing

GitHub Pages serves the game at <https://rickcursive.github.io/space-a/>.

- `.github/workflows/pages.yml` runs `devenv test` and `devenv shell --no-tui -- build` on every push and pull request.
- A push to `main` that passes also stages `index.html`, `elm.js` and `src/port.js` into `_site/` and deploys it to GitHub Pages. Pull requests only run the checks.
- Follow a run with `gh run watch` (or the repo's Actions tab).

### First-time GitHub setup

Repo access and Pages setup use `gh`, which is in the devenv shell. Run once:

1. `gh auth login` (GitHub.com, HTTPS)
2. `gh auth setup-git` (lets `git` use the `gh` credential helper for `github.com`)
3. `git remote set-url origin https://github.com/rickcursive/space-a.git` (pushes over HTTPS instead of the passphrase-protected SSH key)
4. Enable Pages from Actions: check `gh api repos/rickcursive/space-a/pages` first, then `gh api --method POST repos/rickcursive/space-a/pages -f build_type=workflow` (or set Settings → Pages → Source to `GitHub Actions`)
5. `git push origin main`, then `gh run watch`
