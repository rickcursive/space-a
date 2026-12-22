# Tasks

## 1. Shorten the starting dialogue

- [x] 1.1 In `src/Main.elm`, replace `initialDialogue.lines` with the two lines `YOU WAKE UP IN SPACE` and `DOCK AT THE SPACE STATION`; verify with `devenv shell --no-tui -- build` that the app compiles
- [x] 1.2 In `tests/GameTest.elm`, update the starting dialogue content tests (lines stay in-world and state the goal; the dialogue opens with the prologue before the station radio) to assert exactly the two lines and no HUD control names (queue/submit); verify with `devenv test` that the suite passes

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Verify the archived result.
