# ability-bar Specification

## Purpose

Defines the cockpit ability bar: four numbered ability slots that arm targeted abilities for the next tile selection, the action slot an armed ability reserves, the preview markers for armed and queued abilities, and the `1`-`4` and `Space` keyboard shortcuts.

## Requirements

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

### Requirement: Arming a targeted ability
Arming an ability SHALL keep the current hovered tile, so the path and ability-marker preview stays visible while the pointer remains on a reachable tile, and SHALL enable interactive navigation mode. At most one ability SHALL be armed at a time. Arming SHALL NOT change the ship, queue or world state. Submitting the turn or turning interactive mode off SHALL disarm any armed ability. Arming SHALL be ignored while a turn is executing or while the starting dialogue is active. When the queue already holds `N - 1` actions and the skill has a valid action on the queue-end tile, activating its slot SHALL queue that action immediately instead of arming.

#### Scenario: Arming enables the preview
- **WHEN** interactive mode is off and the player activates the Scan slot
- **THEN** Scan becomes armed and interactive mode becomes enabled with the reachable highlight and hover preview shown

#### Scenario: Arming keeps the hovered tile and preview
- **WHEN** the player hovers a reachable tile and arms Scan with key `1` or the slot
- **THEN** the hovered tile is unchanged and the hover path and scan marker are still shown for it

#### Scenario: Arming changes no game state
- **WHEN** the player arms Scan
- **THEN** the ship position, queue, resources and world visibility are unchanged

#### Scenario: Submit disarms the ability
- **WHEN** Scan is armed and the player submits the turn
- **THEN** the turn starts executing and no ability remains armed

#### Scenario: Arming is ignored during execution
- **WHEN** a submitted turn is executing and the player activates an ability slot or presses `1`-`4`
- **THEN** no ability is armed and the slot remains disabled

### Requirement: Armed ability reserves an action slot
While an ability is armed, one action slot SHALL be reserved for that ability, so the movement budget SHALL be the remaining action slots minus one (`N` minus the queued actions minus one). The reachable tile highlight, the reachable outline and the pathfinding SHALL all use that reduced budget. A tile beyond the reduced budget SHALL be marked as a target only and SHALL NOT be committable.

#### Scenario: Reachable highlight shrinks by one when armed
- **WHEN** the queue holds k actions, N is the action limit, and the player arms Scan
- **THEN** highlighted tiles are those reachable in at most `N - k - 1` cardinal moves from the end of the queue

#### Scenario: No movement is reachable when only the ability slot is free
- **WHEN** the queue holds `N - 1` actions and the player arms Scan
- **THEN** only the queue-end tile is highlighted and no move can be committed until the ability is disarmed

#### Scenario: Tile beyond the reduced budget is not committable
- **WHEN** Scan is armed and the player clicks a tile beyond the reduced budget
- **THEN** the tile is marked as a target only, no path or ability is appended, and the ability stays armed

### Requirement: Armed and queued ability markers
While an ability is armed and the hovered tile is within the reduced budget, the preview SHALL show the dim path arrows from the queue end to that tile together with the armed ability's marker on that tile; when the hovered tile is the queue end, only the marker SHALL be shown. For a `Laser` armed with no hovered ability target, this applies only to a known mineable tile that can be committed (a firing tile within laser range reachable within the reduced budget): it SHALL show the dim arrows to that firing tile together with the laser marker on the mineable tile, or only the marker when the queue end is already within laser range. Any other hovered tile SHALL show neither the laser marker nor hover path arrows while Laser is armed. Committed ability actions SHALL be drawn as their marker on the tile where they execute, in the bright committed style.

#### Scenario: Hovering a reachable tile shows the ability marker
- **WHEN** Scan is armed and the player hovers a tile reachable within the reduced budget
- **THEN** the preview shows the dim path arrows to that tile and the scan marker on that tile

#### Scenario: Hovering the queue end shows only the marker
- **WHEN** Scan is armed and the player hovers the queue-end tile
- **THEN** the scan marker is shown on the queue-end tile with no path arrows

#### Scenario: Hovering a committable mineable tile with Laser armed shows the path and marker
- **WHEN** Laser is armed and the player hovers a known mineable tile with a firing tile within laser range reachable within the reduced budget
- **THEN** the preview shows the dim path arrows to the firing tile and the laser marker on the mineable tile, and no arrow enters the mineable tile itself

#### Scenario: Hovering an uncommittable tile with Laser armed shows nothing
- **WHEN** Laser is armed and the player hovers a tile that is not a known mineable tile with a reachable firing tile within laser range
- **THEN** no laser marker and no hover path arrows are shown

#### Scenario: Committed scan is marked where it runs
- **WHEN** the queue holds `[East, Scan, East]`
- **THEN** the scan marker is drawn on the tile one step east of the ship, the tile where the scan executes, and not on the final tile

### Requirement: Ping ability in the ability bar
Slot `2` SHALL hold the `Ping` ability and show its icon. `Ping` SHALL behave as a targeted ability like `Scan` and resolve as an ordinary queue action.

#### Scenario: Slot 2 holds Ping
- **WHEN** the cockpit is drawn during play
- **THEN** slot `2` shows the Ping icon and activating it arms or disarms Ping like slot `1` does for Scan

#### Scenario: Arming Ping reserves an action slot
- **WHEN** the queue holds `k` actions, `N` is the action limit, and the player arms Ping
- **THEN** highlighted tiles are those reachable in at most `N - k - 1` cardinal moves from the end of the queue

#### Scenario: Committing Ping queues path plus ping
- **WHEN** Ping is armed and the player clicks a tile two moves away within the reduced budget
- **THEN** the two move actions followed by `Ping` are appended to the queue and Ping is disarmed

#### Scenario: Ping costs a turn
- **WHEN** the player submits a turn whose queue ends with `Ping`
- **THEN** the world ticks once and the turn counter advances by one

#### Scenario: Committed ping is marked where it runs
- **WHEN** the queue holds `[East, Ping, East]`
- **THEN** the ping marker is drawn on the tile one step east of the ship, the tile where the ping executes, and not on the final tile

### Requirement: Ping reveals no tiles
Executing `Ping` SHALL NOT reveal any tiles or mark any tile visited, and SHALL NOT move the ship.

#### Scenario: Ping reveals no tiles
- **WHEN** `Ping` executes
- **THEN** the set of visited tiles is unchanged and the world view shows no newly revealed tiles

#### Scenario: Ping leaves the ship in place
- **WHEN** `Ping` executes
- **THEN** the ship stays on the tile it pinged from

### Requirement: Committing an armed ability
Clicking or tapping a reachable tile while an ability is armed SHALL append the shortest cardinal path from the queue end to that tile followed by the armed ability action, never exceeding the action limit N, and SHALL then disarm the ability. The appended actions SHALL be ordinary queue actions, removable with Undo and resolved in queue order on submit. Clicking the ship tile with an empty queue and an armed ability SHALL commit the ability there instead of toggling interactive mode off.

#### Scenario: Clicking a distant tile queues path plus scan
- **WHEN** Scan is armed and the player clicks a tile two moves away within the reduced budget
- **THEN** the two move actions followed by `Scan` are appended to the queue and Scan is disarmed

#### Scenario: Clicking a distant tile queues path plus ping
- **WHEN** Ping is armed and the player clicks a tile two moves away within the reduced budget
- **THEN** the two move actions followed by `Ping` are appended to the queue and Ping is disarmed

#### Scenario: Clicking the ship tile scans in place
- **WHEN** the queue is empty, Scan is armed, and the player clicks the ship tile
- **THEN** one `Scan` action is appended to the queue, Scan is disarmed, and interactive mode stays enabled

#### Scenario: Committed ability is an ordinary queue action
- **WHEN** the player commits a scan at a distant tile and then presses Undo once
- **THEN** the `Scan` action is removed from the queue and the preceding moves remain

#### Scenario: Committed ability resolves in queue order
- **WHEN** the queue holds path moves followed by `Scan` and the player submits
- **THEN** the ship moves along the path, then scans from the destination tile, then the world ticks

#### Scenario: Committed ping is an ordinary queue action
- **WHEN** the player commits a ping at a distant tile and then presses Undo once
- **THEN** the `Ping` action is removed from the queue and the preceding moves remain

### Requirement: Keyboard shortcuts for abilities and submit
While the game is playing and no turn is executing, pressing a digit key `1` to `4` SHALL activate the matching ability slot exactly as clicking that slot does, and pressing `Space` SHALL submit the turn. While the starting dialogue is active, `Space` SHALL act as a dialogue advance. Keyboard shortcuts SHALL be ignored while the title, help, station or result screen is shown, while the escape menu is open, and while a turn is executing.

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
- **WHEN** the title, help, station or result screen is shown and the player presses `1` to `4` or `Space`
- **THEN** no ability is armed, no turn is submitted and the screen state does not change

#### Scenario: Shortcuts are ignored while the escape menu is open
- **WHEN** the escape menu is open and the player presses a digit key `1` to `4` or `Space`
- **THEN** the armed ability, queue, turn and menu state are unchanged

#### Scenario: Digit key arms the Laser slot
- **WHEN** the game is playing and the player presses `3`
- **THEN** the Laser slot is activated and Laser is armed or disarmed as a click would do

### Requirement: Committing an armed ability on a mineable tile
Clicking or tapping a known mineable tile while Laser is armed SHALL append the shortest cardinal path from the queue end to a tile within laser range of it followed by `Laser` targeting that tile, never exceeding the action limit N, and SHALL disarm Laser. Laser range SHALL be the Manhattan diamond of radius `1 + laser level` around the ship. The appended actions SHALL be ordinary queue actions, removable with Undo and resolved in queue order on submit. Clicking a mineable tile already within laser range of the queue end SHALL append only `Laser`. A known mineable tile with no tile within laser range reachable within the reduced budget SHALL NOT be committable and SHALL leave Laser armed.

#### Scenario: Clicking a distant mineable tile queues path plus laser
- **WHEN** Laser is armed and the player clicks a known mineable tile whose firing tile is one move away within the reduced budget
- **THEN** that move followed by `Laser` on the mineable tile is appended to the queue and Laser is disarmed

#### Scenario: Clicking an adjacent mineable tile queues only laser
- **WHEN** Laser is armed and the player clicks a known mineable tile adjacent to the queue end
- **THEN** only `Laser` on the mineable tile is appended to the queue and Laser is disarmed

#### Scenario: Committed laser is an ordinary queue action
- **WHEN** the player commits a laser at a distant mineable tile and then presses Undo once
- **THEN** the `Laser` action is removed from the queue and the preceding moves remain

#### Scenario: Committed laser resolves in queue order
- **WHEN** the queue holds a path move followed by `Laser` and the player submits
- **THEN** the ship moves to the firing tile, then fires at the mineable tile, then the world ticks

#### Scenario: Unreachable mineable tile leaves Laser armed
- **WHEN** Laser is armed and the player clicks a known mineable tile with no tile within laser range reachable within the reduced budget
- **THEN** nothing is appended to the queue and Laser stays armed

### Requirement: Queued ability icon flight

Whenever a Scan, Ping or Laser action enters the queue, its 9 px icon SHALL pop up centred on the tile where its marker stays, starting three tiles across and shrinking in place toward the 9 px tile icon over roughly 250 ms. When the action leaves the queue before the shrink ends (Undo or cycling back to moves only), the animation SHALL be dropped. The animation SHALL NOT change game state.

#### Scenario: Armed commit pops the icon on its tile
- **WHEN** Scan is armed and the player taps a distant reachable tile
- **THEN** the scan icon appears on the tile where the scan marker is committed, three tiles across, shrinks in place to tile size, and ends as the ordinary committed marker

#### Scenario: In-place armed commit pops the icon on the ship tile
- **WHEN** the queue is empty, Scan is armed, and the player taps the ship's tile
- **THEN** the scan icon appears on the ship's tile, shrinks in place, and ends as the committed scan marker there

#### Scenario: Cycle to Scan or Ping pops the icon on the queue-end tile
- **WHEN** the queue ends at a movement tile with moves only and the player taps the queue-end tile
- **THEN** the scan icon appears on that tile, three tiles across, and shrinks in place to tile size

#### Scenario: Laser pops the icon on the mineable tile
- **WHEN** Laser is armed and the player taps a known mineable tile within reach
- **THEN** the laser icon appears on the mineable tile, shrinks in place, and ends as the committed laser marker there

#### Scenario: Cycling back to moves only drops the animation
- **WHEN** a queued Scan or Ping icon is still shrinking and the player cycles the queue-end tile back to moves only
- **THEN** the animation ends immediately and no icon remains

#### Scenario: Undo drops the animation
- **WHEN** a queued Scan or Ping icon is still shrinking and the player presses Undo
- **THEN** the animation ends immediately and the removed action leaves no icon

#### Scenario: Animation does not change game state
- **WHEN** a queued ability icon shrinks on its tile
- **THEN** the ship position, queue, resources, turn and world visibility are unchanged by the animation

### Requirement: Single remaining slot queues the skill immediately
When the queue holds `N - 1` actions and the player activates a skill slot whose skill has a valid action on the queue-end tile, that action SHALL be appended to the queue immediately and the skill SHALL NOT stay armed. Activation SHALL work from the slot, its digit key or its HUD button, with no hover required. `Scan` and `Ping` are always valid there; `Laser` only when a known mineable tile is within laser range of the queue end. Otherwise the slot SHALL arm or disarm as before.

#### Scenario: Scan queues immediately with one slot left
- **WHEN** the queue holds `N - 1` actions and the player activates the Scan slot
- **THEN** one `Scan` action is appended to the queue, Scan is not armed and no tile hover is required

#### Scenario: Ping queues immediately with one slot left
- **WHEN** the queue holds `N - 1` actions and the player activates the Ping slot
- **THEN** one `Ping` action is appended to the queue and Ping is not armed

#### Scenario: Laser queues immediately on an adjacent mineable tile
- **WHEN** the queue holds `N - 1` actions, a known mineable tile is within laser range of the queue-end tile (adjacent at laser level 0), and the player activates the Laser slot
- **THEN** one `Laser` action targeting that mineable tile is appended to the queue and Laser is not armed

#### Scenario: No valid Laser target arms instead
- **WHEN** the queue holds `N - 1` actions, no known mineable tile is within laser range of the queue-end tile, and the player activates the Laser slot
- **THEN** Laser becomes armed as before and the queue is unchanged

#### Scenario: More than one slot left arms instead
- **WHEN** the queue holds `N - 2` actions and the player activates the Scan slot
- **THEN** Scan becomes armed as before and the queue is unchanged

#### Scenario: Immediate queue works from key and HUD inputs
- **WHEN** the queue holds `N - 1` actions and the player presses `1` or activates HUD slot `1`
- **THEN** one `Scan` action is appended to the queue and Scan is not armed

#### Scenario: Already armed skill disarms with one slot left
- **WHEN** Scan is armed and the queue holds `N - 1` actions and the player activates the Scan slot
- **THEN** Scan is disarmed and the queue is unchanged

#### Scenario: Immediate queued skill is an ordinary queue action
- **WHEN** the last slot queues a skill immediately and the player presses Undo once
- **THEN** the skill action is removed from the queue
