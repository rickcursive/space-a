# Proposal

## Why

The starting dialogue runs twelve lines before the player can touch the cockpit,
which delays the first playable moment every run and duplicates what the
interactive tutorial now teaches in place. A two-line intro keeps the tone and
the goal while getting out of the way.

## What Changes

- Shorten `initialDialogue` to two lines: `YOU WAKE UP IN SPACE` followed by
  `DOCK AT THE SPACE STATION`. Everything else about the starting dialogue
  (typewriter reveal, tap/Space advance, input gating, replay on every run,
  hand-off to the tutorial) stays as it is.
- The dialogue no longer carries the station-radio lines (tanks running out,
  lost supplies and salvage parts, fuel costs parts, farewell); the tutorial
  cues explain the loop during play.
- Update the dialogue tests to match the two-line content.

## Capabilities

### New Capabilities

### Modified Capabilities

- `start-dialogue`: the starting dialogue content requirement changes from a
  multi-line prologue plus station-radio sequence to two lines (`YOU WAKE UP IN
  SPACE`, `DOCK AT THE SPACE STATION`).

## Impact

- `src/Main.elm`: `initialDialogue` lines.
- `tests/GameTest.elm`: starting dialogue content tests.
- No new dependencies, ports, or HUD changes.
