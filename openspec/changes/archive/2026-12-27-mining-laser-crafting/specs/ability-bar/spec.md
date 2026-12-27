# Spec Delta

## MODIFIED Requirements

### Requirement: Ability bar slots
The cockpit SHALL provide four ability slots numbered `1` to `4`, each displaying its key number. Slot `1` SHALL hold the `Scan` ability and show its icon, slot `2` SHALL hold `Ping`, slot `3` SHALL hold `Laser`, and slot `4` SHALL be an empty reserved slot. Activating a slot holding an ability SHALL arm or disarm it, and activating an empty slot SHALL have no effect. An ability slot SHALL be disabled while the queue holds N actions, a turn is executing, or the game is not playing.

#### Scenario: Slot 1 holds Scan and the other slots are empty
- **WHEN** the cockpit is drawn during play
- **THEN** slot `1` shows the Scan icon, slot `2` shows the Ping icon, slot `3` shows the Laser icon, slot `4` is drawn empty with its number, and activating slot `4` changes nothing

#### Scenario: Activating the Scan slot arms it
- **WHEN** the game is playing, the queue has free slots, and the player clicks or taps slot `1`
- **THEN** the Scan ability becomes armed, the slot is shown highlighted, and the queue, ship and world are unchanged

#### Scenario: Activating the armed slot disarms it
- **WHEN** the Scan ability is armed and the player clicks or taps slot `1` again
- **THEN** the Scan ability is disarmed and the slot is no longer highlighted

#### Scenario: Full queue disables the Scan slot
- **WHEN** the queue already holds N actions and the player clicks slot `1`
- **THEN** the slot is drawn disabled and the Scan ability is not armed

#### Scenario: Activating the Laser slot arms it
- **WHEN** the game is playing, the queue has free slots, and the player clicks or taps slot `3`
- **THEN** the Laser ability becomes armed, the slot is shown highlighted, and the queue, ship and world are unchanged

#### Scenario: Full queue disables the Laser slot
- **WHEN** the queue already holds N actions and the player clicks slot `3`
- **THEN** the slot is drawn disabled and the Laser ability is not armed

### Requirement: Keyboard shortcuts for abilities and submit
While the game is playing and no turn is executing, pressing a digit key `1` to `4` SHALL activate the matching ability slot exactly as clicking that slot does, and pressing `Space` SHALL submit the turn. While the starting dialogue is active, `Space` SHALL act as a dialogue advance. Keyboard shortcuts SHALL be ignored while the title, help or result screen is shown and while a turn is executing.

#### Scenario: Digit key arms the matching slot
- **WHEN** the game is playing and the player presses `1`
- **THEN** the Scan slot is activated and Scan is armed or disarmed as a click would do

#### Scenario: Digit key for an empty slot does nothing
- **WHEN** the game is playing and the player presses `4`
- **THEN** nothing changes

#### Scenario: Space submits the turn
- **WHEN** the game is playing and the player presses `Space`
- **THEN** the turn is submitted through the same path as the Submit button

#### Scenario: Shortcuts are ignored on screens
- **WHEN** the title, help or result screen is shown and the player presses `1` to `4` or `Space`
- **THEN** no ability is armed, no turn is submitted and the screen state does not change

#### Scenario: Digit key arms the Laser slot
- **WHEN** the game is playing and the player presses `3`
- **THEN** the Laser slot is activated and Laser is armed or disarmed as a click would do

## ADDED Requirements

### Requirement: Committing an armed ability on a mineable tile
Clicking or tapping a known mineable tile while Laser is armed SHALL append the shortest cardinal path from the queue end to a tile adjacent to it followed by `Laser` targeting that tile, never exceeding the action limit N, and SHALL disarm Laser. The appended actions SHALL be ordinary queue actions, removable with Undo and resolved in queue order on submit. Clicking a mineable tile adjacent to the queue end SHALL append only `Laser`.

#### Scenario: Clicking a distant mineable tile queues path plus laser
- **WHEN** Laser is armed and the player clicks a known mineable tile whose adjacent tile is one move away within the reduced budget
- **THEN** that move followed by `Laser` on the mineable tile is appended to the queue and Laser is disarmed

#### Scenario: Clicking an adjacent mineable tile queues only laser
- **WHEN** Laser is armed and the player clicks a known mineable tile adjacent to the queue end
- **THEN** only `Laser` on the mineable tile is appended to the queue and Laser is disarmed

#### Scenario: Committed laser is an ordinary queue action
- **WHEN** the player commits a laser at a distant mineable tile and then presses Undo once
- **THEN** the `Laser` action is removed from the queue and the preceding moves remain

#### Scenario: Committed laser resolves in queue order
- **WHEN** the queue holds a path move followed by `Laser` and the player submits
- **THEN** the ship moves to the adjacent tile, then fires at the mineable tile, then the world ticks
