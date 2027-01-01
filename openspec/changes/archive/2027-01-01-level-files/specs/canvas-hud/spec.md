## MODIFIED Requirements

### Requirement: Full-window canvas without scrollbars

The game SHALL render into a single canvas that fills the entire browser viewport, with no page scrollbars and no DOM controls outside the canvas. The page SHALL NOT scroll or overflow when the window is resized. The only exception SHALL be the level editor's name text input: a single DOM text input overlaid on the canvas while the player edits the level name, hidden again when editing ends, offering no other control.

#### Scenario: No scrollbars at any window size
- **WHEN** the page loads or the window is resized to any width and height
- **THEN** the canvas covers the viewport (up to the sub-scale rounding strip) and no horizontal or vertical scrollbar is shown

#### Scenario: No DOM UI outside the canvas
- **WHEN** the page is rendered in any game state other than name editing in the level editor
- **THEN** all visible game UI (world, HUD, status text, screens) is drawn on the canvas and no HTML buttons or labels are visible over it

#### Scenario: Name input appears only while editing the level name
- **WHEN** the player activates the level name field in the editor and then confirms or leaves the field
- **THEN** the DOM text input is shown over the field while editing and hidden again afterwards, and no other DOM control is shown
