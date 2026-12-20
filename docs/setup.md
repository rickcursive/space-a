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
