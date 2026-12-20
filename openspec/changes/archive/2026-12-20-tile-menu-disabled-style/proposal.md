# Proposal

## Why

The tile action menu already disables `Scan` when the queue is full, but the disabled button looks identical to an enabled one: `menuButtonStyle` sets background, text color and `cursor: pointer` unconditionally, overriding the browser's greyed-out styling. Players cannot tell that `Scan` is unavailable until clicking does nothing.

## What Changes

- Style disabled menu buttons distinctly: muted text/background colors and a `not-allowed` cursor, so unavailable options read as disabled.
- Apply the disabled styling to every tile action menu button whose option is unavailable (currently `Scan` at the action limit).
- No behavior change: disabled options remain unclickable and the queue stays unchanged when chosen.

## Capabilities

### New Capabilities
<!-- None. -->

### Modified Capabilities
- `tile-navigation`: the tile action menu Scan option requirement gains the visible-disabled expectation (a disabled option is rendered with disabled styling, not only the HTML `disabled` attribute).

## Impact

- `src/Main.elm`: `menuButtonStyle` becomes conditional on the disabled flag (or gains a disabled variant) and is applied in `viewMenu`.
- `tests/GameTest.elm`: no behavioral tests change; existing full-queue Scan test still covers the no-op behavior.
- `src/port.js`, `index.html`: no change.
