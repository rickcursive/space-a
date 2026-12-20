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

  # https://devenv.sh/packages/
  packages = [
    pkgs.git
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
