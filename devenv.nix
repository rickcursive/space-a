{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

{
  # https://devenv.sh/basics/
  env.GREET = "devenv";

  # devenv 2.3+ runs the shell in its own PTY and forwards OSC 11 (background
  # colour) to the real terminal while answering CSI 6n itself, so gh's
  # termenv probe gets replies out of order and interactive prompts fail with
  # "unexpected escape sequence from terminal: ['\x1b' ']']" (cachix/devenv#3413,
  # fixed on devenv main in #3408 after v2.4.0). A concrete GLAMOUR_STYLE makes
  # gh skip the OSC 11 probe. Drop this once devenv includes the fix.
  env.GLAMOUR_STYLE = "dark";

  # https://devenv.sh/packages/
  packages = [
    pkgs.git
    pkgs.gh
    pkgs.openspec
    pkgs.elmPackages.elm-test-rs
    pkgs.elmPackages.elm-live
  ];

  # https://devenv.sh/languages/
  languages.elm.enable = true;

  # https://devenv.sh/processes/
  # processes.dev.exec = "${lib.getExe pkgs.watchexec} -n -- ls -la";

  # https://devenv.sh/services/
  # services.postgres.enable = true;

  # https://devenv.sh/scripts/
  scripts.hello.exec = ''
    echo hello from $GREET
  '';

  scripts.build.exec = ''
    elm make src/Main.elm --output=elm.js
  '';

  scripts.check.exec = ''
    elm-test-rs
  '';

  scripts.dev.exec = ''
    elm-live src/Main.elm -- --output=elm.js
  '';

  # https://devenv.sh/basics/
  enterShell = ''
    hello         # Run scripts directly
    git --version # Use packages
  '';

  # https://devenv.sh/tasks/
  # tasks = {
  #   "myproj:setup".exec = "mytool build";
  #   "devenv:enterShell".after = [ "myproj:setup" ];
  # };

  # https://devenv.sh/tests/
  enterTest = ''
    echo "Running tests"
    elm-test-rs
  '';

  # https://devenv.sh/git-hooks/
  git-hooks.hooks.convco.enable = true;

  # See full reference at https://devenv.sh/reference/options/
}
