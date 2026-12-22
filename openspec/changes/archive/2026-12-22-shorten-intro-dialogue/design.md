# Design

## Context

The starting dialogue is a single `initialDialogue : Dialogue` value in
`src/Main.elm` (lines, line index, elapsed); its reveal, advance, gating,
rendering and replay paths do not depend on the line count. `tests/GameTest.elm`
asserts on the current twelve lines (prologue + station-radio keywords, the
fifth line being `STATION CONTROL`). See proposal.md for motivation.

## Goals / Non-Goals

**Goals:**
- Replace the twelve lines with exactly two lines: `YOU WAKE UP IN SPACE` and
  `DOCK AT THE SPACE STATION`.
- Keep the existing dialogue mechanism untouched.

**Non-Goals:**
- Changing reveal speed, tap/Space handling, gating, HUD rendering or the
  hand-off to the tutorial.
- Changing the tutorial cue lines (`planDialogue`, `oxygenDialogue`, ...).

## Decisions

- **Edit `initialDialogue.lines` in place** rather than adding a new dialogue
  path: the existing list-driven `Dialogue` already handles a shorter list
  (last-line dismissal closes the dialogue). Alternative considered: separate
  intro/tutorial dialogue types - rejected as unnecessary for a content change.
- **Update the two content tests in `tests/GameTest.elm`** to assert the exact
  two lines and the absence of HUD control names, dropping the prologue and
  station-radio keyword assertions that no longer apply.

## Risks / Trade-offs

- [Removing the station-radio lines drops the in-dialogue mention of salvage
  parts and refuelling] → Those concepts are still taught by the tutorial cues
  and the station hub; the spec no longer requires them in the intro.
