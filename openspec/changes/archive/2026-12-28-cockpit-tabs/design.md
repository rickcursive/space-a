# Design

## Context

See `proposal.md` - Why and `specs/` for the behavior contract. Relevant current state:

- The cockpit HUD is drawn by `hudLayout` in `src/port.js` (geometry shared with hit-testing) and rendered from `HudView` fields sent by `hudView` in `src/Main.elm`. `hudLayout` already branches on `f.hud.buildMode` to swap the ability row for the part catalogue row and the queue row for the placed counter, the `BUILD` button (`kind: "build"`, label `"Build"`) and the `EXIT` button (`kind: "exit"`, label `"Exit"`). `hudMessage` maps `"Build"` → `BuildToggle` and `"Exit"` → `ExitBuild`; `KeyAction "build"` (from the `KeyB` listener in `port.js`) calls `toggleBuildMode`; `canBuild` gates entry.
- `CockpitView` (in `FrameView`) already drives staged visibility for the tutorial (`queue`, `submit`, `abilities`, `fuel`, `oxygen`, `stats`).
- The world tile input path in `port.js` handles clicks above `lastHud.barY` as tile taps; the HUD bar takes clicks below it via `hitButton(lastHud.buttons, ...)`.
- `drawStationScreen`/`screenLayout` are a separate screen layer; the cockpit tabs are part of the HUD, not a screen.

## Goals / Non-Goals

**Goals:**
- Make the view switch part of the HUD chrome: two icon-only tabs on the HUD's top edge, one visual grammar for "ship view" and "build view".
- Keep the existing `hudLayout` geometry/hit-testing pipeline: tabs are just another entry in the same `buttons` list plus a small overhang rect.
- Keep all build-mode rules (placement, adjacency, budget, Submit) untouched.

**Non-Goals:**
- No new screen, no modal panel, no DOM controls, no new keyboard grammar (the `B` key is removed, not replaced).
- No change to what the build view can do; only how it is entered and left.

## Decisions

### Tabs are part of `hudLayout`, drawn above `barY`

`hudLayout` adds a tab strip of two buttons `{ kind: "tab", label: "tab:ship" | "tab:build", enabled, active, x, y, w, h }`. Their rectangles straddle the HUD top border: height `h` with `y = barY - overhang`, where `overhang` is about 4 logical px (taller in the narrow layout). The strip is centred on the canvas (`Math.floor((width - stripW) / 2)`) so it never shifts when the HUD content changes width. `barY` stays the bar's top; the tab's lower part sits on the bar and its upper part overhangs the world.

Drawing: active tab uses `hudColors.bg` fill and `hudColors.accent` top/side border with no bottom border so it merges into the bar; inactive tab uses `hudColors.panelBg`, `hudColors.gaugeBorder` border, a dimmed icon and a 1 px lower baseline. Icons: the red rocket reuses the existing minimap/map rocket mask with `shipColors`; the wrench is a new 9x9 monochrome mask in the same pixel vocabulary as `scanIcon`/`laserIcon`, drawn in `hudColors.text` (active) or `hudColors.muted` (inactive/dimmed).

Alternatives rejected: tabs inside the bar (indistinguishable from action buttons, the current problem); a separate tab bar row (eats HUD height and adds a second chrome line); a popup picker (extra modal state).

### Pointer routing checks tabs before tile taps

The tab rects overlap the world area above `barY`, so the canvas click handler must test the tab buttons first: if the click hits a tab rect, send `hudAction` and return without a tile tap; otherwise the existing `pos.y >= barY` branch and the world tile path run unchanged. Hover over a tab is ignored as tile hover (no tile is set) only when the pointer is inside a tab rect; the world stays hoverable everywhere else. In the HUD bar itself the tab buttons are already in `lastHud.buttons` like any other control.

Alternative rejected: reserving HUD height for the tabs (breaks the "world fills the area above the HUD" layout and wastes vertical space).

### The view switch is one `Tab` message, not `BuildToggle`/`ExitBuild`

`hudMessage` maps `"tab:ship"` → a new `Tab Ship` (or `ShowView`) message and `"tab:build"` → `Tab Build`; `updateGame` routes `Tab Build` to the existing enter-build path (guarded by `canBuild`) and `Tab Ship` to the existing exit-build path (guarded by `buildMode`). `toggleBuildMode`, `exitBuildMode`, `canBuild`, `buildMode`, `armedPart` and `placedThisTurn` keep their current semantics. `BuildToggle`, `ExitBuild`, the `"Build"`/`"Exit"` `hudMessage` cases and the `KeyAction "build"` branch are removed; `KeyB` in `port.js` is removed.

Alternatives rejected: keeping `BuildToggle` and adding a separate exit message (two ways to say the same thing); making the tabs a `Screen` (the world must stay live and the HUD is not a screen).

### `CockpitView` gains a `tabs` flag

`CockpitView` gets `tabs : Bool` (true in the full cockpit, false in the staged tutorial cockpit until the full cockpit is revealed; always false while the starting dialogue is shown). `hudView` sets it from the same condition that decides the full cockpit. The build tab's enabled state is `canBuild model` (or an explicit `buildTabEnabled` field), the ship tab is always enabled while playing. During the tutorial `tutorialCockpit` sets `tabs = False` until the full-cockpit step, matching `Fully revealed` in the tutorial spec.

### No `EXIT` control and no `BUILD` control in `HudView`

`HudView` drops `buildEnabled` and the `buildParts`/`placed` fields stay; `hudLayout` drops `buildButton`/`exitButton`, `buildW`, `exitW`, `exitX`, and the `placedText` position stays. The builder HUD's queue-row replacement is now just the placed counter, with the tabs providing the way back.

### How-to-play text

`ScreenHelp` `lines` in `hudView` replace the two `B OPENS BUILD MODE TO PLACE FREIGHTER PARTS ON KNOWN TILES` lines with a tab explanation (`THE HUD TABS SWITCH BETWEEN` / `SHIP VIEW AND BUILD VIEW.`). The `ScreenHelp` layout already wraps lines into the panel.

### Tests stay on the Elm side

`port.js` drawing and pointer routing are verified manually in the browser. Elm tests cover `hudMessage` tab labels, `Tab Build`/`Tab Ship` transitions and `canBuild` gating, `CockpitView.tabs` during the tutorial, the removed `B` key path, and the updated help lines.

## Risks / Trade-offs

- [Tab overhang steals tile clicks near the HUD] → Tabs are small rects on the left edge of the HUD block; hit-testing checks them first only inside their rect, and the rest of the world area above `barY` stays tile input.
- [Tutorial reveal regressions] → `tabs` is derived from the same condition as the full cockpit; tests assert the strip is hidden until the full-cockpit step and the wrench tab is inert while the tutorial runs.
- [Build tab dimmed state out of sync] → `buildTabEnabled` is computed from `canBuild`, the same predicate the old `BUILD` button used; a test asserts it is false with a non-empty queue, during execution, during the tutorial and during the starting dialogue.
- [Help text length] → Two short lines replace two existing lines; the help panel's line wrap is unchanged.
