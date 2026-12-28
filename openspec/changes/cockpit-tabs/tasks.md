# Tasks

## 1. Elm state and messages

- [ ] 1.1 Add a `Tab` view-switch message (`Tab Ship` / `Tab Build`) to `Msg`, route it in `updateGame`/`update` to the existing enter-build (`canBuild`) and exit-build paths, and remove `BuildToggle`, `ExitBuild`, the `"Build"`/`"Exit"` cases of `hudMessage` and the `KeyAction "build"` branch; verify `devenv test` passes the updated message tests
- [ ] 1.2 Add `tabs : Bool` to `CockpitView`, set it from the full-cockpit condition in `hudView` and false in the staged tutorial cockpit, and expose the build tab's enabled state from `canBuild`; verify tests cover `tabs` during the tutorial and `buildTabEnabled` with a non-empty queue, execution, tutorial and starting dialogue
- [ ] 1.3 Replace the two `B OPENS BUILD MODE ...` lines in the `ScreenHelp` lines with the cockpit-tabs explanation; verify the help lines no longer mention `B` and mention the tabs
- [ ] 1.4 Update `tests/GameTest.elm` build-mode entry/exit tests to the tab messages and add tests for the removed `B` key path; verify `devenv test` passes

## 2. Renderer: tabs and hit-testing

- [ ] 2.1 In `src/port.js`, add the tab strip to `hudLayout`: two `kind: "tab"` buttons (`label: "tab:ship"` / `"tab:build"`) starting at `layout.left`, straddling `barY` with a small overhang, active/inactive geometry, and include them in `layout.buttons`; verify `devenv shell --no-tui -- build` succeeds
- [ ] 2.2 Draw the tabs: rocket mask with `shipColors` for the ship tab and a new 9x9 wrench mask for the build tab, active tab attached to the bar (`hudColors.bg`, accent border) and inactive tab dimmed (`panelBg`, `gaugeBorder`, muted icon, 1 px lower); verify visually in the browser at wide and narrow widths
- [ ] 2.3 Remove the `BUILD` and `EXIT` buttons from `hudLayout`/drawing and remove the `KeyB` listener; verify the HUD draws no `BUILD`/`EXIT` text and pressing `B` does nothing
- [ ] 2.4 Update the canvas click handler to hit-test the tab rects before the world tile path (including the overhang above `barY`) and send `hudAction` without a tile tap; verify clicking the overhanging part of a tab switches the view and does not tap the tile under it
- [ ] 2.5 In build view, verify the builder HUD still draws the catalogue, placed counter and Submit and no `EXIT` control, and clicking the spaceship tab returns to the ship view

## 3. Integration checks

- [ ] 3.1 Run `devenv test` and `devenv shell --no-tui -- build` and verify both succeed
- [ ] 3.2 Check manually in the browser: tabs appear on the HUD top edge, wrench tab enters build view, ship tab leaves it, wrench tab is dimmed with a queued turn/executing/tutorial/dialogue, tutorial reveals the tabs only with the full cockpit, help panel explains the tabs
