# AGENTS.md

devenv (Nix) project. The environment is defined in `devenv.nix`, inputs in `devenv.yaml`, `devenv.lock` is committed.

- Setup (first time on a machine): see `docs/setup.md`
- Enter shell manually: `devenv shell`
- Run checks: `devenv test`
- Add tools by editing `devenv.nix` (`packages = [ ... ]`, `languages.<lang>.enable = true`), not by installing into the global Nix profile.
- Do not edit or commit `.devenv/`.
- Commit messages must follow Conventional Commits; the `convco` git hook rejects non-conforming ones.
