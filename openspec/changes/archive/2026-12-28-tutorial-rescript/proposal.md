# Proposal

## Why

Tank capacity is now capped, so the scripted tutorial's turn 1 no longer works
as written: three laser hits on the ring ice at `(-1,-1)` would add more fuel
and oxygen than a fresh ship's tanks hold, the gains are clamped at the tank
maximum, and the O2/fuel feedback the tutorial teaches stops appearing.
The script has to be reordered so the player first mines scrap (not capped) and
then mines the fuel block while the tanks have room after the moves.

## What Changes

- **Swap the two ring mineables**: the static starting ring now holds mineable
  debris at `(-1,-1)` (top-left) and ice at `(1,1)` (bottom-right); the other
  six ring tiles stay empty.
- **Swap their hit cycles** accordingly so the scripted movement stays the
  same: the ring debris at `(-1,-1)` gets **3 cycles** and the ring ice at
  `(1,1)` gets **2 cycles** (previously ice 3 / debris 2).
- **Rescript the tutorial**:
  - Turn 1 (mine scrap): path `(0,-1)` → laser slot → mining dialogue → laser
    the debris at `(-1,-1)`; after the first hit the scrap cue and scrap
    counter highlight play; the third hit fills the queue and opens the Submit
    step.
  - Turn 2 (mine fuel): salvage path `(0,0)` then `(0,1)` → laser slot → laser
    the ice at `(1,1)`; after the first hit the O2 cue then the fuel cue and
    bars play; the second hit fills the queue and opens the Submit step.
  - Turn 3 (scan and finish): unchanged — the Scan slot blinks, scanning fills
    the queue and submitting ends the tutorial.
- **Update the cockpit reveal order** to match: O2 and fuel bars now appear
  after the first ice hit in turn 2; the scrap counter / SAL-TURN stats still
  appear after the first debris hit in turn 1; the full cockpit after the scan.
- Bump the save version so a mid-tutorial save from the old script is ignored
  instead of resuming the wrong step.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `tutorial`: turn 1 mines the debris at `(-1,-1)` and shows the scrap cue;
  turn 2 mines the ice at `(1,1)` and shows the O2 then fuel cues; the cockpit
  reveal and the highlight requirements follow the swapped tiles.
- `world-grid`: the starting ring's fixed positions swap (mineable debris at
  `(-1,-1)`, ice at `(1,1)`).
- `mining`: the static ring cycles swap (ring debris `(-1,-1)` 3 cycles, ring
  ice `(1,1)` 2 cycles) and the tutorial yield scenarios follow the swap.
- `station-hub`: the tutorial debris coordinate in the scrap-from-mining
  requirement moves to `(-1,-1)`.

## Impact

- `src/Main.elm`: `ringIceCell` / `ringMineableCell` swapped, `initialCycles`
  ring entries swapped, tutorial step machine / route / cue triggers / cockpit
  reveal updated (turn 1 debris 3 hits with the scrap cue, turn 2 ice 2 hits
  with the O2 then fuel cues), `saveVersion` bumped from 4 to 5.
- `src/port.js`: no change (step names stay `path`, `laser-slot`,
  `laser-target`, `salvage-path`, `salvage-laser-slot`, `salvage-target`,
  `scan-slot`, `scan-target`, `submit`).
- `tests/GameTest.elm`: starting-ring position tests, ring cycle/yield tests,
  tutorial script/order/cockpit tests, save version tests.
- Main specs synced on archive: `tutorial`, `world-grid`, `mining`,
  `station-hub`.
