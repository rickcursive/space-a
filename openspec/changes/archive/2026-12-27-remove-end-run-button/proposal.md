# Proposal

## Why

The station screen shows a `END RUN` button right in the footer next to `UNDOCK`. In a game where runs are meant to be long endless expedition loops, ending a run is a destructive action that a player can trigger by a single misclick, with no confirmation and no undo. A player should never lose a run to an accidental click: runs should only end when the ship runs out of fuel or oxygen.

## What Changes

- Remove the `END RUN` button from the station screen footer; the footer keeps `REFUEL` and `UNDOCK`.
- Remove the `RunEnded` outcome and the `endReason` field: the result screen is now only reached by losing a run, so its title is always `GAME OVER` and the `RUN ENDED` outcome is gone.
- Remove the `"end-run"` screen action and its save-clearing persistence branch; ending a run by loss still clears the save, and `TITLE` on the result screen still clears it.
- Update the station screen tests and payloads (`Refuel`, `Undock`), the result screen title handling, and the persistence tests that used `"end-run"` to reach the result screen.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `station-hub`: the station screen footer no longer offers `END RUN`; the `End run` requirement is removed.
- `game-flow`: the result screen is only entered by a lost run; its outcome is always `GAME OVER` and the `RUN ENDED` outcome is removed.
- `canvas-hud`: the station panel draws the `REFUEL` and `UNDOCK` footer buttons only.
- `state-persistence`: the save is cleared on a lost run or `TITLE` only; the voluntary end from the station no longer exists.
- `tutorial`: the tutorial ends when the run is lost (the voluntary end from the station no longer exists).

## Impact

- `src/Main.elm`: remove the `"end-run"` footer button from the `ScreenStation` payload; remove the `"end-run"` branch in `updateScreen` and in `persistValue`; remove the `RunEnded` constructor, `RunEnd` type and `endReason` field along with its save encoding/decoding; the result title is always `GAME OVER`.
- `tests/GameTest.elm`: remove or rewrite tests that activate `ScreenAction "end-run"`; update the station footer button list, footer button count and layout tests from three footer buttons to two; update persistence tests that used `"end-run"` to use a lost run instead.
- `src/port.js`: no change; the station panel layout and buttons are data-driven from the Elm payload.
- Save format: `endReason` is dropped from the save payload; `saveVersion` stays `2` and the decoder stops requiring the field, so existing v2 saves still decode.
