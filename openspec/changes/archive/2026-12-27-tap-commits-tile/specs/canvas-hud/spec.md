# Spec Delta

## MODIFIED Requirements

### Requirement: Two-finger touch input is pan only

Two-finger touch input on the canvas SHALL NOT tap or preview tiles, activate HUD controls, menu options or screen buttons, open the tile menu or the full map, commit a path or advance a dialogue. A touch gesture that has become a two-finger pan SHALL NOT emit a tap or preview when its fingers lift.

#### Scenario: Two-finger touch does not tap or preview
- **WHEN** the player touches two fingers on a tile, a HUD control, a menu option or a screen button and then lifts them
- **THEN** no tile tap or preview, no path commit, no HUD action, no menu action and no screen action is generated

#### Scenario: No tap after a two-finger pan
- **WHEN** the player starts a two-finger drag and one finger lifts before the other
- **THEN** the pan ends and lifting the remaining finger emits no tile tap, preview or other action

#### Scenario: Single-finger touch still taps
- **WHEN** the player taps the canvas with one finger and lifts it without a second finger touching
- **THEN** the single-touch tap commits the tapped tile directly, as a click does, with no preview tap
