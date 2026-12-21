# Design

## Context

See `proposal.md` - Why. Relevant current state in `src/Main.elm` and `src/port.js`:

- `Status = Playing | Won | Lost`; `evaluate` returns `Won` when `ship == stationCoord`, else `Lost` when fuel or oxygen is 0.
- `Screen = ScreenTitle | ScreenHelp | ScreenPlaying | ScreenResult`; `finishPhase` moves to `ScreenResult` when execution ends with `status /= Playing`.
- `stepWithEvents` and `previewStep` both return early when `ship == stationCoord`, so the ship freezes on the station tile and the remaining queue is skipped.
- `moveWithEvents` restores `salvageAmount` (2) on `Salvage Fuel` / `Salvage Oxygen` and adds the tile to `collected`.
- `ScreenView` is `{ kind, title, lines, turns, buttons }`; `port.js` draws `title`/`help` opaque and `result` dimmed over the frozen world; `screenAction` routes button labels to `updateScreen`.
- `HudView` has fuel, oxygen, turn, status, queue, actions, undo/submit flags; `port.js` `hudLayout` positions gauges and buttons.

## Goals / Non-Goals

**Goals:**
- Docking opens the station screen; the run continues (endless).
- Salvage parts as the station currency: 0 at run start, +1 per salvage pickup, spent on fuel refill (3 parts).
- Free oxygen refill on docking; docking is safe even when a tank hits 0 on the docking tick.
- Undocking frees the ship to move off the station; voluntary `END RUN` ends the run on the result screen.
- The station screen reuses the existing screen panel/drawing/hit-testing machinery.

**Non-Goals:**
- Shop, upgrades, resource capacity changes (later spec).
- New tile kinds, new action types, or changes to the queue limit, tank sizes or salvage amounts.
- Multiple stations or station placement changes.
- Changes to turn execution phases or the real-time playback model.

## Decisions

- **Station docking is a screen transition, not a status change.** Keep `status` for the run outcome only: remove `Won`, keep `Playing | Lost`. Add `ScreenStation` to `Screen`. When the tick phase of a turn finishes and `ship == stationCoord` (and the run is not lost), apply the free oxygen refill (`oxygen = startOxygen`) and set `screen = ScreenStation`. This reuses the existing `finishPhase` -> screen switch and the `screenAction` port; no new port or draw path.
  - Alternative: keep `Won` as "docked" and show the station screen whenever `status == Won`. Rejected: `Won` then means two different things (run outcome vs. at station) and `evaluate` would need to distinguish `Lost` from "at station" anyway.
  - Alternative: a modal flag (`atStation : Bool`) separate from `screen`. Rejected: the existing screen lifecycle already gates input and drives drawing/hit-testing; a second flag duplicates it.

- **Docking safety.** `evaluate` loses only when `fuel <= 0 || oxygen <= 0` AND `ship /= stationCoord`; the station check comes first so the tick cannot lose the run while on the station. The free oxygen refill happens when the station screen opens, so a docking tick that brings oxygen to 0 still opens the station screen with oxygen at `startOxygen`. Fuel is untouched automatically; the player chooses `REFUEL`.

- **Salvage parts on `Model`.** Add `parts : Int` (0 at `init`). `moveWithEvents` adds 1 part on each `Salvage Fuel` / `Salvage Oxygen` pickup (alongside the existing +2 resource and `collected` insert). Parts are a plain counter, not tied to the `collected` set, so the station economy stays independent of tile identity.
  - Alternative: derive parts as `Set.size collected`. Rejected: it conflates salvage pickups with the currency and would break if pickups later yield different amounts.

- **Station actions in `updateScreen`.** Labels: `"Refuel"`, `"Undock"`, `"End run"` (lowercase labels in the `ButtonView`, displayed uppercase by `drawText` as the other buttons are). `"Refuel"` sets `fuel = startFuel` and `parts = parts - 3` only when enabled (fuel < `startFuel` and parts >= 3); otherwise it is a no-op. `"Undock"` sets `screen = ScreenPlaying` (and clears hover/menu/interactive as a turn submit does). `"End run"` sets `screen = ScreenResult` with a `runEnded` outcome. To carry the two result titles (`GAME OVER` vs `RUN ENDED`), add a small `endedBy : EndedBy` (or `resultTitle : String`) on `Model`, set when the result screen opens (loss in `finishPhase`, `End run` in `updateScreen`), and have `drawView` use it for the result title and the `statusLabel` source. `ScreenView.lines` for the result shows `TURNS TAKEN n` and `SALVAGE n`; the station screen shows `TURNS n`, `SALVAGE n`, `FUEL n`, `OXYGEN n` as info lines.
  - Alternative: reuse `status` for the result title. Rejected: `status` is `Lost` for both `GAME OVER` and `RUN ENDED`; a separate outcome keeps the wording explicit.

- **Unfreeze the station tile.** Remove the `ship == stationCoord` early return in `stepWithEvents` and `previewStep` (they exist only to stop the queue on arrival). To keep "queue stops at the station" on arrival, detect the arrival during resolution: in `resolve` (instant path) and in `startNextPhase` (exec path), stop consuming remaining actions once the ship lands on `stationCoord`, so the remaining actions are skipped and the tick still runs once. Undocking then naturally allows moves off the tile because the ship is no longer frozen.
  - Alternative: keep the early return and special-case "off-station" moves. Rejected: the station tile is an ordinary passable tile once undocked; a special case would be a second movement rule.

- **HUD salvage counter.** Add `parts : Int` to `HudView` and draw it in `port.js` next to the fuel/oxygen gauges (a small label + number, e.g. `SAL 3`), in both the wide and narrow layouts, with `hudLayout` reserving space for it. The dialogue box continues to replace the HUD bar while the dialogue is active.
  - Alternative: a third segmented gauge. Rejected: parts are not a capped resource; a plain counter is clearer and cheaper.

- **Station screen rendering.** `ScreenView.kind = "station"`; `port.js` treats it like `"result"` (dim overlay over the frozen world) rather than `"title"`/`"help"` (opaque fill), so the player sees the station and the ship underneath. `screenLayout` already lays out a title, lines and a vertical button list; the station screen is just another data instance of it. Disabled `REFUEL` is drawn with the existing disabled button style.

- **Result title from `endedBy`.** Loss -> `GAME OVER`; `End run` -> `RUN ENDED`. `drawScreen` colours the result title by outcome; `RUN ENDED` uses the neutral/`statusWon` colour.

- **Dialogue and help copy.** Update `initialDialogue` lines and the help panel text to frame the station as the base to reach and refuel at (not the finish), mention salvage parts, and keep the in-world, no-HUD-names constraint of `start-dialogue`.

## Risks / Trade-offs

- [Existing tests assume docking wins (`Won`, `DOCKED`)] -> Update `tests/GameTest.elm`: docking tests assert `ScreenStation` and oxygen refilled; remove `Won` expectations; keep the loss tests. `winRun` helpers become `dockRun`.
- [Queue-stops-at-station must still hold while the ship can leave the station] -> Stop-on-arrival lives in resolution (`resolve` / `startNextPhase`), not in `step`; add tests that a queue with actions after the docking move stops at the station and opens the station screen, and that a queue submitted after `UNDOCK` moves off the station.
- [`previewStep` / `queueOrigin` previews on the station tile] -> Once the station tile is passable, the interactive preview after undocking may show paths off the station; this is desired. While the station screen is up, `screen == ScreenStation` gates tile input anyway.
- [Docking tick with oxygen 0] -> Free oxygen refill on opening the station screen means the HUD never shows a lost run for a safe docking; test that `evaluate` does not return `Lost` while on the station.
- [Narrow HUD space for the parts counter] -> Keep the counter compact (short label + digits) and let the existing wrap logic handle the narrow row; check both widths.
