# tile-navigation Specification

## Purpose

Defines pointer-driven tile navigation: toggling an interactive mode on the canvas, showing which tiles are reachable and the path to a hovered tile, and translating destination selection into queued move actions.

## Requirements

### Requirement: Interactive mode toggles from the ship tile
Tapping the ship's tile on the canvas SHALL enable interactive navigation mode, and tapping the ship's tile again SHALL disable it. Submitting a turn SHALL also disable interactive mode.

#### Scenario: Tapping the ship enables the mode
- **WHEN** interactive mode is off and the player taps the ship's tile
- **THEN** interactive mode becomes enabled

#### Scenario: Tapping the ship again disables the mode
- **WHEN** interactive mode is on and the player taps the ship's tile
- **THEN** interactive mode becomes disabled and any hovered target is cleared

#### Scenario: Submitting disables the mode
- **WHEN** the player submits a turn while interactive mode is on
- **THEN** the turn resolves and interactive mode becomes disabled

### Requirement: Reachable radius highlight
While interactive mode is on, every tile reachable from the end of the current queue by at most N moves SHALL be highlighted, where N is the number of action slots remaining in the turn's limit. Reachability considers only cardinal moves (north, east, south, west); `Scan` does not change position.

#### Scenario: Radius reflects remaining slots
- **WHEN** interactive mode is on and the queue already holds k actions
- **THEN** highlighted tiles are those reachable in at most (N - k) cardinal moves from the position after the queued moves

#### Scenario: Full queue has only the origin highlighted
- **WHEN** interactive mode is on and the queue holds N actions
- **THEN** only the position at the end of the queue is highlighted

### Requirement: Path preview
While interactive mode is on, the game SHALL preview the path the ship would take: the moves already committed by the queue, plus, when the hovered tile is reachable, the extra moves needed to reach it. A hovered tile outside the reachable radius SHALL still be marked as a target but SHALL NOT show an appended path.

#### Scenario: Hovering a reachable tile previews the path
- **WHEN** the player hovers or taps a tile within the reachable radius
- **THEN** the preview shows the queued path followed by the shortest path to that tile

#### Scenario: Hovering beyond the radius shows only a target marker
- **WHEN** the player hovers or taps a tile beyond the reachable radius
- **THEN** the tile is marked as the target and no extra path is previewed

#### Scenario: Preview does not change game state
- **WHEN** the player hovers or taps tiles without committing a destination
- **THEN** the ship position, queue and world state remain unchanged

### Requirement: Destination appends moves to the queue
Selecting a reachable tile SHALL append the shortest cardinal path from the end of the current queue to that tile to the action queue, never exceeding the action limit N. The appended moves SHALL be ordinary queue actions (visible in the HUD, removable one step at a time with Undo) and SHALL resolve with the queue on submit according to the existing turn rules.

#### Scenario: Selecting a reachable tile extends the queue
- **WHEN** interactive mode is on and the player commits a reachable tile
- **THEN** the cardinal moves from the end of the queue to that tile are appended, up to the remaining action slots

#### Scenario: Selection respects the action limit
- **WHEN** fewer slots remain than the shortest path requires
- **THEN** only paths that fit the remaining slots are offered; a tile is reachable only if the path to it fits

#### Scenario: Appended moves resolve on submit
- **WHEN** the player commits a destination and then submits the turn
- **THEN** the appended moves execute in queue order followed by one world tick

### Requirement: Path avoids known debris
Path selection SHALL route around debris tiles that are already visited, and SHALL treat unseen tiles as passable, so the computed path is the shortest cardinal path that does not enter known debris. A destination whose every fitting path is blocked by known debris SHALL NOT be reachable.

#### Scenario: Path detours around known debris
- **WHEN** the direct route to a reachable tile crosses a visited debris tile
- **THEN** the previewed and appended path goes around the debris

#### Scenario: Unseen tiles are passable
- **WHEN** the shortest path to a tile crosses unseen tiles
- **THEN** the path may include them; a move onto actual debris still follows the blocked-move rule at resolution

#### Scenario: Known debris blocks a destination
- **WHEN** every path within the remaining slots to a tile passes through known debris
- **THEN** that tile is not highlighted as reachable and cannot be selected

### Requirement: Pointer input on mouse and touch
On a mouse device, moving over a tile SHALL set that tile as the hovered target and clicking a reachable tile SHALL commit it. On a touch device, the first tap on a tile SHALL preview it and a second tap on the same tile SHALL commit it; tapping a different tile SHALL preview that tile instead. Pointing outside the canvas or leaving the canvas SHALL clear the hovered target.

#### Scenario: Mouse hover then click commits
- **WHEN** the player hovers a reachable tile and clicks it
- **THEN** the tile is previewed on hover and the path is appended on click

#### Scenario: Touch requires two taps
- **WHEN** the player taps a reachable tile on a touch device
- **THEN** the first tap previews the path and a second tap on the same tile appends it

#### Scenario: Touch on a different tile moves the preview
- **WHEN** a tile is previewed and the player taps a different reachable tile
- **THEN** the preview moves to the new tile without appending the first path
