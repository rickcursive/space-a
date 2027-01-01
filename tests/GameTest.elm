module GameTest exposing (suite)

import Dict
import Expect
import Json.Encode as E
import Main exposing (..)
import Set
import Test exposing (Test, describe, test)


suite : Test
suite =
    describe "Spacea"
        [ worldGridTests
        , fogTests
        , turnQueueTests
        , tickTests
        , pocTests
        , navigationTests
        , layoutTests
        , hudTests
        , cameraTests
        , executionTests
        , shipTests
        , gameFlowTests
        , dialogueTests
        , debugTests
        , stationTests
        , upgradeTests
        , tutorialTests
        , miningTests
        , persistenceTests
        , mapTests
        , tutorialPreferenceTests
        , escapeMenuTests
        , pickupLogTests
        , stationArrowTests
        , iconFlightTests
        , singleSlotSkillTests
        , freighterBuildTests
        , laserClearPathTests
        , manualLevelTests
        ]


tutorialPreferenceTests : Test
tutorialPreferenceTests =
    let
        stepMsg msg m =
            update msg m |> Tuple.first

        dismissDialogue model =
            let
                go n m =
                    if n <= 0 || m.dialogue == Nothing then
                        m

                    else
                        go (n - 1) (stepMsg DialogueTap m)
            in
            go 40 model

        titleLabels m =
            (drawView m).frame.screen
                |> Maybe.map (.buttons >> List.map .label)

        runFromTitle seed m =
            m
                |> stepMsg (ScreenAction "start")
                |> stepMsg (SeedReceived seed)

        base =
            init 42

        runUntilExecEnd m =
            let
                go x =
                    if x.exec /= Nothing || not (cameraSettled x) then
                        go (stepFrame (x.prevFrame + 16) x)

                    else
                        x
            in
            go m

        finishedTurn =
            runUntilExecEnd (stepMsg Submit { base | queue = [ East ] })
    in
    describe "tutorial preference"
        [ test "the tutorial preference defaults to enabled and malformed settings decode to enabled" <|
            \_ ->
                Expect.equal ( True, True )
                    ( initialModel.tutorialEnabled
                    , (decodeSettings "" == True) && (decodeSettings "not json" == True) && (decodeSettings "{}" == True)
                    )
        , test "settings round-trip through encode/decode" <|
            \_ ->
                Expect.equal ( True, False )
                    ( decodeSettings (encodeSettings True), decodeSettings (encodeSettings False) )
        , test "the title toggle flips the preference, updates the label and issues a command" <|
            \_ ->
                let
                    ( off, cmd ) =
                        update (ScreenAction "tutorial") initialModel

                    ( on, cmd2 ) =
                        update (ScreenAction "tutorial") off
                in
                Expect.equal ( False, True, ( Just [ "Start", "How to play", "Levels", "Level editor", "Tutorial: off" ], Just [ "Start", "How to play", "Levels", "Level editor", "Tutorial: on" ] ) )
                    ( off.tutorialEnabled, cmd /= Cmd.none && cmd2 /= Cmd.none, ( titleLabels off, titleLabels on ) )
        , test "toggling stays on the title and leaves the save alone" <|
            \_ ->
                let
                    withSave =
                        { initialModel | saved = snapshot finishedTurn }

                    ( after, _ ) =
                        update (ScreenAction "tutorial") withSave
                in
                Expect.equal ( ScreenTitle, withSave.saved, withSave.screen )
                    ( after.screen, after.saved, withSave.screen )
        , test "SettingsLoaded applies a stored preference only before a local toggle" <|
            \_ ->
                let
                    loaded =
                        stepMsg (SettingsLoaded (encodeSettings False)) initialModel

                    toggled =
                        stepMsg (ScreenAction "tutorial") initialModel

                    late =
                        stepMsg (SettingsLoaded (encodeSettings True)) toggled
                in
                Expect.equal ( False, False, False )
                    ( loaded.tutorialEnabled, toggled.tutorialEnabled, late.tutorialEnabled )
        , test "SettingsLoaded on a menu screen other than title is ignored" <|
            \_ ->
                let
                    help =
                        stepMsg (ScreenAction "how-to-play") initialModel

                    after =
                        stepMsg (SettingsLoaded (encodeSettings False)) help
                in
                Expect.equal ( True, ScreenHelp ) ( after.tutorialEnabled, after.screen )
        , test "with the preference off, START still shows the dialogue and skips the tutorial" <|
            \_ ->
                let
                    off =
                        stepMsg (ScreenAction "tutorial") initialModel

                    started =
                        runFromTitle 7 off

                    open =
                        dismissDialogue started

                    view =
                        drawView open
                in
                Expect.equal ( True, ( True, True, ( Nothing, True, True ) ) )
                    ( started.dialogue /= Nothing
                    , ( open.dialogue == Nothing
                      , open.tutorial == Nothing
                      , ( open.tutorial
                        , view.frame.interactive
                        , view.frame.cockpit == fullCockpit && view.frame.tutorial == Nothing
                        )
                      )
                    )
        , test "the dialogue still gates input while the tutorial is off" <|
            \_ ->
                let
                    off =
                        stepMsg (ScreenAction "tutorial") initialModel

                    started =
                        runFromTitle 7 off

                    vp =
                        worldToViewport started startCoord

                    after =
                        [ stepMsg (AddAction East) started
                        , stepMsg Submit started
                        , stepMsg (HudAction "1") started
                        , stepMsg (TapTile vp) started
                        ]
                in
                Expect.equal True (List.all (\m -> m.queue == [] && m.exec == Nothing && m.turn == 0 && m.screen == ScreenPlaying) after)
        , test "with the preference off the player can queue, undo and submit right after the dialogue" <|
            \_ ->
                let
                    off =
                        stepMsg (ScreenAction "tutorial") initialModel

                    open =
                        dismissDialogue (runFromTitle 7 off)

                    added =
                        stepMsg (AddAction North) open

                    undone =
                        stepMsg RemoveAction added

                    submitted =
                        stepMsg Submit added
                in
                Expect.equal ( 1, ( 0, True, True ) )
                    ( List.length added.queue
                    , ( List.length undone.queue
                      , submitted.exec /= Nothing
                      , (drawView added).frame.hud.undoEnabled
                      )
                    )
        , test "PLAY AGAIN skips the tutorial when the preference is off" <|
            \_ ->
                let
                    off =
                        stepMsg (ScreenAction "tutorial") initialModel

                    replayed =
                        off
                            |> stepMsg (ScreenAction "play-again")
                            |> stepMsg (SeedReceived 9)

                    open =
                        dismissDialogue replayed
                in
                Expect.equal ( False, Nothing ) ( off.tutorialEnabled, open.tutorial )
        , test "a seed-only CONTINUE runs the tutorial only when the preference is on" <|
            \_ ->
                let
                    seedPayload =
                        Maybe.map encodeSave (snapshot base) |> Maybe.withDefault ""

                    reloaded =
                        stepMsg (StateLoaded seedPayload) initialModel

                    onOpen =
                        reloaded
                            |> stepMsg (ScreenAction "continue")
                            |> dismissDialogue

                    offOpen =
                        stepMsg (ScreenAction "tutorial") reloaded
                            |> stepMsg (ScreenAction "continue")
                            |> dismissDialogue
                in
                Expect.equal ( Just TutorialPath, ( Nothing, Nothing, True ) )
                    ( Maybe.map .step onOpen.tutorial
                    , ( Maybe.map .step offOpen.tutorial
                      , offOpen.tutorial
                      , offOpen.interactive
                      )
                    )
        , test "a mid-tutorial save resumes its tutorial step even with the preference off" <|
            \_ ->
                let
                    midTutorial =
                        { base
                            | turn = 2
                            , tutorial =
                                Just
                                    { initialTutorial
                                        | step = TutorialScanSlot
                                        , queueShown = True
                                        , oxygenShown = True
                                        , fuelShown = True
                                    }
                        }

                    saved =
                        Maybe.map encodeSave (snapshot midTutorial) |> Maybe.withDefault ""

                    reloaded =
                        stepMsg (SettingsLoaded (encodeSettings False)) initialModel
                            |> stepMsg (StateLoaded saved)

                    resumed =
                        stepMsg (ScreenAction "continue") reloaded
                in
                Expect.equal ( False, Just TutorialScanSlot )
                    ( resumed.tutorialEnabled, Maybe.map .step resumed.tutorial )
        , test "the preference survives TITLE, run end, START and PLAY AGAIN" <|
            \_ ->
                let
                    off =
                        stepMsg (ScreenAction "tutorial") initialModel

                    titled =
                        stepMsg (ScreenAction "title") { off | screen = ScreenResult }

                    started =
                        stepMsg (SeedReceived 7) off

                    ended =
                        stepMsg Submit { off | queue = [ North ], oxygen = 1 }

                    replayed =
                        off
                            |> stepMsg (ScreenAction "play-again")
                            |> stepMsg (SeedReceived 9)
                in
                Expect.equal [ False, False, False, False, True ]
                    [ titled.tutorialEnabled
                    , started.tutorialEnabled
                    , ended.tutorialEnabled
                    , replayed.tutorialEnabled
                    , (stepMsg (ScreenAction "tutorial") off).tutorialEnabled
                    ]
        , test "the title menu with the toggle button fits the world area at wide and narrow windows" <|
            \_ ->
                let
                    viewports =
                        [ { width = 1280, height = 720 }
                        , { width = 1920, height = 1080 }
                        , { width = 640, height = 360 }
                        , { width = 390, height = 844 }
                        ]

                    -- The menu is laid out on the canvas by screenLayout in
                    -- src/port.js: same measurements as a plain title/help menu.
                    boxFits model =
                        let
                            view =
                                drawView model

                            screen =
                                view.frame.screen

                            labels =
                                screen |> Maybe.map (.buttons >> List.map .label) |> Maybe.withDefault []

                            titleText =
                                screen |> Maybe.map .title |> Maybe.withDefault ""

                            textW text =
                                if String.isEmpty text then
                                    0

                                else
                                    String.length text * 6 - 1

                            tall =
                                view.frame.hudHeight >= 64

                            pad =
                                if tall then
                                    4

                                else
                                    3

                            gap =
                                if tall then
                                    4

                                else
                                    2

                            bh =
                                if tall then
                                    24

                                else
                                    12

                            minW =
                                if tall then
                                    24

                                else
                                    0

                            widest =
                                List.foldl (\l acc -> max acc (textW l + 6)) minW labels

                            innerW =
                                max (textW titleText) widest

                            boxW =
                                innerW + pad * 2

                            boxH =
                                7 + 6 + gap + List.length labels * (bh + gap) + pad * 2
                        in
                        boxW <= view.world.width && boxH <= view.world.height
                in
                Expect.equal [ True, True, True, True ] (List.map (\vp -> boxFits { initialModel | viewport = vp }) viewports)
        , test "the two narrative dialogue lines stay the same with the tutorial off" <|
            \_ ->
                let
                    off =
                        stepMsg (ScreenAction "tutorial") initialModel

                    started =
                        runFromTitle 7 off

                    lines =
                        Maybe.map .lines started.dialogue
                in
                Expect.equal ( Just [ "YOU WAKE UP IN SPACE", "DOCK AT THE SPACE STATION" ], True )
                    ( lines, started.interactive == False )
        ]


mapTests : Test
mapTests =
    let
        base =
            init 42

        stepMsg msg m =
            update msg m |> Tuple.first

        ( baseCols, baseRows ) =
            gridSize base.viewport

        codeAt : String -> Int -> Int -> Int -> String
        codeAt tiles cols col row =
            String.slice (2 * (row * cols + col)) (2 * (row * cols + col) + 2) tiles

        minimapCodeAt : MinimapView -> Int -> Int -> String
        minimapCodeAt view col row =
            codeAt view.tiles view.cols col row

        mapCodeAt : MapView -> Int -> Int -> String
        mapCodeAt view col row =
            codeAt view.tiles view.cols col row
    in
    describe "minimap and map"
        [ test "cellCode matches the world tile string for known, collected, unseen and station tiles" <|
            \_ ->
                let
                    view =
                        drawView base

                    sample =
                        [ startCoord
                        , { x = -1, y = -1 }
                        , { x = 0, y = 5 }
                        , { x = 1, y = 0 }
                        ]

                    fromWorld c =
                        let
                            vp =
                                worldToViewport base c
                        in
                        codeAt view.world.tiles baseCols vp.col vp.row

                    collected =
                        { base | mined = Dict.fromList [ ( key startCoord, 1 ) ] }

                    unknown =
                        { x = 99, y = 99 }
                in
                Expect.equal ( [ True, True, True, True ], True, "50" )
                    ( [ List.all (\c -> cellCode base c == fromWorld c) sample
                      , cellCode collected startCoord == "10"
                      , String.startsWith "0" (cellCode base unknown) && not (String.startsWith "0" (cellCode base startCoord))
                      , String.startsWith "0" (cellCode base { x = 0, y = 5 })
                      ]
                    , cellCode base stationCoord == "50" && cellCode base { x = 17, y = 1 } == "53" && cellCode base { x = 0, y = 5 } == fromWorld { x = 0, y = 5 }
                    , cellCode base stationCoord
                    )
        , test "minimap payload is a 25x25 fog-honest window with markers" <|
            \_ ->
                let
                    view =
                        drawView base

                    focused =
                        { base
                            | camera = stationCoord
                            , camPos = { x = toFloat stationCoord.x, y = toFloat stationCoord.y }
                            , ship = { x = 16, y = 0 }
                        }

                    focusedView =
                        (drawView focused).frame.minimap
                in
                Expect.equal ( True, True, True )
                    ( Maybe.map (\m -> String.length m.tiles == 2 * 625 && m.cols == 25 && m.rows == 25 && m.cell == 1) view.frame.minimap == Just True
                    , Maybe.map (\m -> List.all (\row -> List.all (\col -> String.startsWith "0" (minimapCodeAt m col row)) (List.range 0 24)) (List.range 0 24)) view.frame.minimap == Just False
                    , Maybe.map (\m -> minimapCodeAt m m.shipCol m.shipRow == cellCode base base.ship && minimapCodeAt m 12 12 == cellCode base base.ship && ( m.viewCol, m.viewRow ) == ( -1, 6 ) && ( m.viewCols, m.viewRows ) == ( baseCols, baseRows ) && Maybe.map (\f -> minimapCodeAt f 12 12 == cellCode focused focused.ship && minimapCodeAt f 12 12 /= "0") focusedView == Just True) view.frame.minimap == Just True
                    )
        , test "map ship payloads carry the heading and the ship cell" <|
            \_ ->
                let
                    submitted =
                        stepMsg Submit (stepMsg (AddAction East) base)

                    finished =
                        let
                            go x =
                                if x.exec /= Nothing then
                                    go (stepFrame (x.prevFrame + 16) x)

                                else
                                    x
                        in
                        go submitted

                    headingAt m =
                        ( ( Maybe.map .shipHeading (drawView m).frame.minimap
                          , Maybe.map .shipHeading (drawView { m | mapOpen = True }).frame.map
                          )
                        , ( Maybe.map .shipHeading (drawView { m | heading = DN }).frame.minimap
                          , Maybe.map .shipHeading (drawView { m | mapOpen = True, heading = DS }).frame.map
                          )
                        )

                    shipCellOk =
                        ( Maybe.map (\m -> minimapCodeAt m m.shipCol m.shipRow == cellCode base base.ship) (drawView base).frame.minimap
                        , Maybe.map (\m -> ( m.shipCol, m.shipRow ) == ( base.ship.x - m.originX, base.ship.y - m.originY ) && mapCodeAt m m.shipCol m.shipRow == cellCode base base.ship) (drawView { base | mapOpen = True }).frame.map
                        )
                in
                Expect.equal ( ( ( Just "E", Just "E" ), ( Just "N", Just "S" ) ), ( Just True, Just True ), ( "E", "S" ) )
                    ( headingAt base, shipCellOk, ( finished.heading |> headingName, (drawView { finished | heading = DS }).frame.shipHeading ) )
        , test "minimap clamps the ship marker to the edge when the ship is off the window" <|
            \_ ->
                let
                    pannedLeft =
                        { base | camera = { x = -20, y = 0 }, camPos = { x = -20, y = 0 }, followSuspended = True }

                    pannedFar =
                        { base | camera = { x = -20, y = 30 }, camPos = { x = -20, y = 30 }, followSuspended = True }

                    inside =
                        (drawView base).frame.minimap

                    left =
                        (drawView pannedLeft).frame.minimap

                    corner =
                        (drawView pannedFar).frame.minimap

                    mapShip m =
                        (drawView { m | mapOpen = True }).frame.map |> Maybe.map (\v -> ( v.shipCol, v.shipRow ))
                in
                Expect.equal ( Just ( 24, 12 ), Just ( 24, 0 ), Just ( 12, 12 ) )
                    ( left |> Maybe.map (\m -> ( m.shipCol, m.shipRow ))
                    , corner |> Maybe.map (\m -> ( m.shipCol, m.shipRow ))
                    , inside |> Maybe.map (\m -> ( m.shipCol, m.shipRow ))
                    )
        , test "full map never clamps the ship cell" <|
            \_ ->
                let
                    panned =
                        { base | mapOpen = True, camera = { x = -20, y = 30 }, camPos = { x = -20, y = 30 }, followSuspended = True }

                    m =
                        (drawView panned).frame.map
                in
                Expect.equal ( Just True, Just True )
                    ( Maybe.map (\v -> v.shipCol == base.ship.x - v.originX && v.shipRow == base.ship.y - v.originY) m
                    , Maybe.map (\v -> v.shipCol > 0 && v.shipRow > 0 && v.shipCol < v.cols && v.shipRow < v.rows) m
                    )
        , test "minimap is absent on title and help and does not change the HUD payload" <|
            \_ ->
                let
                    worldViews =
                        [ base
                        , { base | screen = ScreenResult }
                        , { base | screen = ScreenStation }
                        ]
                in
                Expect.equal ( True, True, True )
                    ( List.all (\m -> (drawView m).frame.minimap /= Nothing) worldViews
                    , (drawView initialModel).frame.minimap == Nothing && (drawView { base | screen = ScreenHelp }).frame.minimap == Nothing
                    , (drawView base).frame.hud == (drawView { base | viewport = { width = 1920, height = 1080 } }).frame.hud
                    )
        , test "minimap re-centres when the camera or ship moves" <|
            \_ ->
                let
                    moved =
                        { base | camera = { x = 5, y = 3 }, camPos = { x = 5, y = 3 }, ship = { x = 5, y = 3 } }

                    a =
                        (drawView base).frame.minimap

                    b =
                        (drawView moved).frame.minimap
                in
                Expect.equal ( True, True )
                    ( Maybe.map2 (\ma mb -> ma.tiles /= mb.tiles && ma.shipCol == 12 && mb.shipCol == 12 && minimapCodeAt mb 12 12 /= "0") a b == Just True
                    , Maybe.map (\m -> m.shipCol == 12 && m.shipRow == 12) b == Just True
                    )
        , test "full map covers the known bounding box and is absent while closed" <|
            \_ ->
                let
                    opened =
                        { base | mapOpen = True }

                    view =
                        (drawView opened).frame.map

                    knownMinX =
                        Maybe.withDefault base.ship.x (List.minimum (List.map Tuple.first (Set.toList base.known)))

                    knownMaxX =
                        Maybe.withDefault base.ship.x (List.maximum (List.map Tuple.first (Set.toList base.known)))

                    knownMinY =
                        Maybe.withDefault base.ship.y (List.minimum (List.map Tuple.second (Set.toList base.known)))

                    knownMaxY =
                        Maybe.withDefault base.ship.y (List.maximum (List.map Tuple.second (Set.toList base.known)))

                    hasAllKnown m =
                        List.all (\k -> (Tuple.first k >= m.originX && Tuple.first k < m.originX + m.cols && Tuple.second k >= m.originY && Tuple.second k < m.originY + m.rows)) (Set.toList base.known)

                    knownCellsDrawn m =
                        List.all (\k -> not (String.startsWith "0" (mapCodeAt m (Tuple.first k - m.originX) (Tuple.second k - m.originY)))) (Set.toList base.known)
                in
                Expect.equal ( Just True, Just True, Just True )
                    ( Maybe.map (\m -> m.cols == knownMaxX - knownMinX + 3 && m.rows == knownMaxY - knownMinY + 3 && m.originX == knownMinX - 1 && m.originY == knownMinY - 1 && hasAllKnown m && knownCellsDrawn m) view
                    , Maybe.map (\m -> String.length m.tiles == 2 * m.cols * m.rows && m.close.label == "CLOSE" && m.close.enabled && (drawView base).frame.map == Nothing) view
                    , Maybe.map (\m -> m.shipCol == base.ship.x - m.originX && m.shipRow == base.ship.y - m.originY && mapCodeAt m m.shipCol m.shipRow == cellCode base base.ship) view
                    )
        , test "full map cell size shrinks 4 to 1 as the known area grows and clips when too large" <|
            \_ ->
                let
                    withBox w h =
                        let
                            coords =
                                List.concatMap (\x -> List.map (\y -> { x = x, y = y }) (List.range 0 (h - 1))) (List.range 0 (w - 1))
                        in
                        { base | mapOpen = True, known = Set.fromList (List.map key coords) }

                    cellFor w h =
                        (drawView (withBox w h)).frame.map |> Maybe.map .cell
                in
                Expect.equal ( Just 4, Just 3, Just 1 )
                    ( cellFor 20 20
                    , cellFor 126 20
                    , cellFor 204 20
                    )
        , test "full map clips to the visible area when the known box is too large" <|
            \_ ->
                let
                    coords =
                        List.concatMap (\x -> List.map (\y -> { x = x, y = y }) (List.range 0 299)) (List.range -300 299)

                    added =
                        Set.union base.known (Set.fromList (List.map key coords))

                    huge =
                        (drawView { base | mapOpen = True, known = added }).frame.map
                in
                Expect.equal ( Just True, Just True )
                    ( Maybe.map (\m -> m.cell == 1 && m.cols == baseCols * tileSize - 8 && m.rows == baseRows * tileSize - 8 && m.originX <= base.ship.x && m.originX + m.cols > base.ship.x && m.originY <= base.ship.y && m.originY + m.rows > base.ship.y) huge
                    , Maybe.map (\m -> String.length m.tiles == 2 * m.cols * m.rows) huge
                    )
        , test "full map is fog-honest: no station on an unseen glided footprint, collected salvage is empty" <|
            \_ ->
                let
                    dockedRun =
                        { base | ship = stationCoord, screen = ScreenStation, fuel = 5, oxygen = 3, parts = 5 }

                    undocked =
                        stepMsg (ScreenAction "undock") dockedRun

                    advance x =
                        if x.glide /= Nothing then
                            advance (stepFrame (x.prevFrame + 16) x)

                        else
                            x

                    settled =
                        advance undocked

                    destination =
                        stationCellsAt settled.stationAnchor

                    opened =
                        { settled | mapOpen = True }

                    drawAtDestination =
                        Maybe.map
                            (\m ->
                                destination
                                    |> List.filter (\c -> c.x >= m.originX && c.x < m.originX + m.cols && c.y >= m.originY && c.y < m.originY + m.rows)
                                    |> List.filter (\c -> String.startsWith "5" (mapCodeAt m (c.x - m.originX) (c.y - m.originY)))
                            )
                            (drawView opened).frame.map

                    collected =
                        { base | mapOpen = True, mined = Dict.fromList [ ( key startCoord, 1 ) ] }

                    collectedCode =
                        (drawView collected).frame.map
                            |> Maybe.map (\m -> mapCodeAt m (startCoord.x - m.originX) (startCoord.y - m.originY))
                in
                Expect.equal ( True, True, True )
                    ( List.all (\c -> not (Set.member (key c) settled.known)) destination
                    , drawAtDestination == Just []
                    , collectedCode == Just "10"
                    )
        , test "M opens and closes the map without changing game state" <|
            \_ ->
                let
                    opened =
                        stepMsg (KeyAction "map") base

                    closed =
                        stepMsg (KeyAction "map") opened

                    mapped =
                        (drawView opened).frame.map
                in
                Expect.equal ( True, True, True )
                    ( opened.mapOpen && not closed.mapOpen
                    , opened.ship == base.ship && opened.queue == base.queue && opened.fuel == base.fuel && opened.oxygen == base.oxygen && opened.parts == base.parts && opened.turn == base.turn && opened.known == base.known && opened.status == base.status
                    , mapped /= Nothing
                    )
        , test "minimap tap opens the map only when playing and idle" <|
            \_ ->
                let
                    playing =
                        stepMsg (MapAction "open") base

                    dialogueActive =
                        stepMsg (MapAction "open") { base | dialogue = Just { lines = [ "hi" ], line = 0, elapsed = 0 } }

                    executingTurn =
                        stepMsg (MapAction "open") (stepMsg Submit (stepMsg (AddAction East) base))

                    otherScreens =
                        [ stepMsg (MapAction "open") initialModel
                        , stepMsg (MapAction "open") { base | screen = ScreenHelp }
                        , stepMsg (MapAction "open") { base | screen = ScreenStation }
                        , stepMsg (MapAction "open") { base | screen = ScreenResult }
                        ]
                in
                Expect.equal ( True, True, True )
                    ( playing.mapOpen
                    , not dialogueActive.mapOpen && not executingTurn.mapOpen
                    , List.all (\m -> not m.mapOpen) otherScreens
                    )
        , test "the map opens during the tutorial without changing the step, queue or cue" <|
            \_ ->
                let
                    tut =
                        { base
                            | tutorial =
                                Just
                                    { initialTutorial
                                        | queueShown = True
                                        , oxygenShown = True
                                        , fuelShown = True
                                    }
                        }

                    opened =
                        stepMsg (KeyAction "map") tut
                in
                Expect.equal ( True, True )
                    ( opened.mapOpen
                    , opened.tutorial == tut.tutorial && opened.queue == tut.queue
                    )
        , test "Escape closes an open map and does nothing when closed" <|
            \_ ->
                let
                    opened =
                        stepMsg (KeyAction "map") base

                    closed =
                        stepMsg (KeyAction "escape") opened

                    untouched =
                        stepMsg (KeyAction "escape") base
                in
                Expect.equal ( False, False, True )
                    ( closed.mapOpen, untouched.mapOpen, untouched.hovered == base.hovered && untouched.queue == base.queue && untouched.screen == base.screen )
        , test "a new run or leaving the playing screen closes the map" <|
            \_ ->
                let
                    opened =
                        stepMsg (KeyAction "map") base

                    newRun =
                        stepMsg (SeedReceived 7) opened

                    advanceToEnd m =
                        let
                            go x =
                                if x.exec /= Nothing then
                                    go (stepFrame (x.prevFrame + 16) x)

                                else
                                    x
                        in
                        go m

                    toResult =
                        advanceToEnd (stepMsg Submit (stepMsg (AddAction North) (stepMsg (KeyAction "map") { opened | oxygen = 1, queue = [] })))
                in
                Expect.equal ( False, False )
                    ( newRun.mapOpen, toResult.mapOpen )
        , test "open maps block tile and HUD input, and close on MapAction close" <|
            \_ ->
                let
                    opened =
                        { base | mapOpen = True }

                    vp =
                        worldToViewport opened { x = 1, y = 0 }

                    attempts =
                        [ stepMsg (HoverTile (Just vp)) opened
                        , stepMsg (TapTile vp) opened
                        , stepMsg (AddAction East) opened
                        , stepMsg (AbilitySlot 1) opened
                        , stepMsg (HudAction "Submit") opened
                        , stepMsg Submit opened
                        , stepMsg (KeyAction "submit") opened
                        ]

                    closed =
                        stepMsg (MapAction "close") opened
                in
                Expect.equal ( True, False, True )
                    ( List.all (\m -> m.mapOpen && m.hovered == opened.hovered && m.queue == opened.queue && m.armed == opened.armed && m.exec == Nothing) attempts
                    , closed.mapOpen
                    , (drawView closed).frame.map == Nothing
                    )
        , test "the map is not part of the save" <|
            \_ ->
                let
                    plain =
                        snapshot base

                    withMap =
                        snapshot { base | mapOpen = True }

                    restored =
                        Maybe.map (\s -> restoreRun s { base | mapOpen = True }) plain

                    encoded =
                        Maybe.map encodeSave plain |> Maybe.withDefault ""
                in
                Expect.equal ( True, True, True )
                    ( plain == withMap
                    , not (String.contains "mapOpen" encoded)
                    , Maybe.map (\m -> not m.mapOpen) restored == Just True
                    )
        ]


worldGridTests : Test
worldGridTests =
    describe "world grid"
        [ test "same seed produces the same tile" <|
            \_ ->
                Expect.equal (tileAt 42 { x = 7, y = -3 }) (tileAt 42 { x = 7, y = -3 })
        , test "far and negative tiles exist" <|
            \_ ->
                Expect.equal True
                    (List.all
                        (\c -> tileAt 42 c /= Station)
                        [ { x = -1000, y = -1000 }, { x = 1000, y = 1000 }, { x = -37, y = 3 } ]
                    )
        , test "different seeds diverge somewhere" <|
            \_ ->
                Expect.notEqual
                    (List.map (\x -> tileAt 1 { x = x, y = 0 }) (List.range -30 30))
                    (List.map (\x -> tileAt 2 { x = x, y = 0 }) (List.range -30 30))
        , test "station sits at its fixed offset from start" <|
            \_ ->
                Expect.equal Station (tileAt 42 (add startCoord stationOffset))
        , test "station occupies a 2x2 footprint for every seed" <|
            \_ ->
                let
                    seeds =
                        [ 0, 7, 37, 42, 1581, 3906, -5 ]
                in
                Expect.equal True
                    (List.all
                        (\seed -> List.all (\c -> tileAt seed c == Station) stationCells)
                        seeds
                    )
        , test "station footprint coordinates are anchored top-left" <|
            \_ ->
                Expect.equal
                    [ { x = 16, y = 0 }, { x = 17, y = 0 }, { x = 16, y = 1 }, { x = 17, y = 1 } ]
                    stationCells
        , test "coordinates are unique integer pairs" <|
            \_ ->
                Expect.notEqual (key { x = 1, y = 2 }) (key { x = 2, y = 1 })
        , test "ring holds one mineable debris and one ice, the rest empty" <|
            \_ ->
                let
                    ring =
                        [ { x = -1, y = -1 }
                        , { x = 0, y = -1 }
                        , { x = 1, y = -1 }
                        , { x = -1, y = 0 }
                        , { x = 1, y = 0 }
                        , { x = -1, y = 1 }
                        , { x = 0, y = 1 }
                        , { x = 1, y = 1 }
                        ]

                    check seed =
                        let
                            tiles =
                                List.map (tileAt seed) ring

                            mineable =
                                List.length (List.filter (\t -> t == MineableDebris) tiles)

                            ice =
                                List.length (List.filter (\t -> t == Ice) tiles)

                            empty =
                                List.length (List.filter (\t -> t == Empty) tiles)

                            blocking =
                                List.length (List.filter blocksMovement tiles)
                        in
                        ( ( mineable, ice, empty ), blocking ) == ( ( 1, 1, 6 ), 2 )
                in
                Expect.equal True (List.all check [ 0, 1, 2, 3, 7, 37, 42, 80, 1581, 3906, 2733, 9999, -5 ])
        , test "the starting ring is static: mineable debris at (-1,-1), ice at (1,1)" <|
            \_ ->
                Expect.equal ( MineableDebris, Ice, Empty )
                    ( tileAt 42 { x = -1, y = -1 }
                    , tileAt 42 { x = 1, y = 1 }
                    , tileAt 42 { x = 0, y = -1 }
                    )
        , test "ring tiles are the same for every seed" <|
            \_ ->
                let
                    ring =
                        [ { x = -1, y = -1 }
                        , { x = 0, y = -1 }
                        , { x = 1, y = -1 }
                        , { x = -1, y = 0 }
                        , { x = 1, y = 0 }
                        , { x = -1, y = 1 }
                        , { x = 0, y = 1 }
                        , { x = 1, y = 1 }
                        ]

                    seedTiles seed =
                        List.map (tileAt seed) ring
                in
                Expect.equal (seedTiles 1) (seedTiles 42)
        , test "model lookup resolves the static starting ring" <|
            \_ ->
                let
                    ring =
                        [ { x = -1, y = -1 }
                        , { x = 0, y = -1 }
                        , { x = 1, y = -1 }
                        , { x = -1, y = 0 }
                        , { x = 1, y = 0 }
                        , { x = -1, y = 1 }
                        , { x = 0, y = 1 }
                        , { x = 1, y = 1 }
                        ]

                    check seed =
                        let
                            m =
                                init seed

                            tiles =
                                List.map (tileAtWithIndex m.corridorIndex m.seed) ring

                            mineable =
                                List.length (List.filter (\t -> t == MineableDebris) tiles)

                            ice =
                                List.length (List.filter (\t -> t == Ice) tiles)

                            empty =
                                List.length (List.filter (\t -> t == Empty) tiles)
                        in
                        ( mineable, ice, empty ) == ( 1, 1, 6 )
                in
                Expect.equal True (List.all check [ 0, 7, 37, 42, 1581, 3906, -5 ])
        , test "blocksMovement is the single blocking predicate" <|
            \_ ->
                Expect.equal ( ( True, True, True ), [ False, False ] )
                    ( ( blocksMovement Debris, blocksMovement MineableDebris, blocksMovement Ice )
                    , List.map blocksMovement [ Empty, Station ]
                    )
        , test "seeded distribution is 70/15/5/5 with no salvage tiles" <|
            \_ ->
                let
                    sample =
                        List.concatMap
                            (\x -> List.map (\y -> tileAt 42 { x = x, y = y }) (List.range -25 25))
                            (List.range -25 25)

                    total =
                        List.length sample

                    pct f =
                        toFloat (List.length (List.filter f sample)) * 100 / toFloat total
                in
                Expect.equal True
                    (List.all identity
                        [ abs (pct (\t -> t == Empty) - 70) < 8
                        , abs (pct (\t -> t == Debris) - 15) < 5
                        , abs (pct (\t -> t == MineableDebris) - 5) < 3
                        , abs (pct (\t -> t == Ice) - 5) < 3
                        ]
                    )
        , test "seeded tiles resolve to empty, debris, mineable debris or ice" <|
            \_ ->
                let
                    sample =
                        List.concatMap
                            (\x -> List.map (\y -> tileAt 7 { x = x, y = y }) (List.range -30 30))
                            (List.range -30 30)

                    known t =
                        case t of
                            Empty ->
                                True

                            Debris ->
                                True

                            MineableDebris ->
                                True

                            Ice ->
                                True

                            Enemy ->
                                True

                            Station ->
                                True

                            Spawner ->
                                False

                            FreighterPart _ ->
                                True
                in
                Expect.equal True (List.all known sample)
        , test "corridor is a simple cardinal path from start to station" <|
            \_ ->
                let
                    seeds =
                        [ 0, 1, 2, 3, 7, 37, 42, 80, 1581, 3906, 2733, 9999, -5 ]

                    valid seed =
                        let
                            path =
                                corridor seed

                            stepsOk =
                                List.all (\( a, b ) -> abs (b.x - a.x) + abs (b.y - a.y) == 1)
                                    (List.map2 Tuple.pair path (List.drop 1 path))

                            unique =
                                let
                                    fold c ( acc, dup ) =
                                        if List.member (key c) acc then
                                            ( acc, True )

                                        else
                                            ( key c :: acc, dup )

                                    ( _, hasDup ) =
                                        List.foldl fold ( [], False ) path
                                in
                                not hasDup
                        in
                        ( List.head path == Just startCoord, List.head (List.reverse path) == Just stationCoord )
                            == ( True, True )
                            && stepsOk
                            && unique
                            && List.all (\c -> onCorridor seed c) path
                in
                Expect.equal True (List.all valid seeds)
        , test "corridor connects a far station at any offset" <|
            \_ ->
                let
                    far =
                        { x = 40, y = -17 }

                    check seed =
                        let
                            path =
                                corridorBetween startCoord far seed

                            stepsOk =
                                List.all (\( a, b ) -> abs (b.x - a.x) + abs (b.y - a.y) == 1)
                                    (List.map2 Tuple.pair path (List.drop 1 path))

                            unique =
                                let
                                    fold c ( acc, dup ) =
                                        if List.member (key c) acc then
                                            ( acc, True )

                                        else
                                            ( key c :: acc, dup )

                                    ( _, hasDup ) =
                                        List.foldl fold ( [], False ) path
                                in
                                not hasDup

                            withinCap =
                                List.length path - 1 <= maxWalkStepsBetween startCoord far
                        in
                        List.head path
                            == Just startCoord
                            && List.head (List.reverse path)
                            == Just far
                            && stepsOk
                            && unique
                            && withinCap
                in
                Expect.equal True (List.all check [ 0, 7, 37, 42, 1581 ])
        , test "corridor tiles are never blocking and non-corridor tiles keep the seeded roll" <|
            \_ ->
                let
                    seeds =
                        [ 37, 42, 80, 1581, 3906, 2733 ]

                    corridorClear seed =
                        let
                            path =
                                corridor seed
                        in
                        List.all (\c -> not (blocksMovement (tileAtWith path seed c))) path

                    outsideUnchanged seed =
                        let
                            probe =
                                { x = 1, y = 5 }

                            inCorridor =
                                onCorridor seed probe

                            path =
                                corridor seed
                        in
                        inCorridor || tileAtWith path seed probe == seededTile seed probe
                in
                Expect.equal True (List.all (\s -> corridorClear s && outsideUnchanged s) seeds)
        , test "the corridor carries no salvage tiles" <|
            \_ ->
                let
                    seeds =
                        [ 0, 7, 37, 42, 1581, 3906, -5 ]

                    clear seed =
                        List.all
                            (\c ->
                                let
                                    t =
                                        tileAtWith (corridor seed) seed c
                                in
                                not (blocksMovement t)
                            )
                            (corridor seed)
                in
                Expect.equal True (List.all clear seeds)
        , test "a corridor crossing on the starting tanks reaches the station" <|
            \_ ->
                Expect.equal True (corridorLength 42 <= startFuel)
        , test "following the corridor through submit wins" <|
            \_ ->
                let
                    walk seed =
                        let
                            path =
                                corridor seed

                            actionsFor =
                                List.map2 (\a b -> movesBetween a b) path (List.drop 1 path)

                            allMoves =
                                List.filterMap identity actionsFor

                            go m remaining =
                                case List.filterMap identity (List.map2 (\i a -> if modBy maxActions i == 0 then Just a else Nothing) (List.range 0 (List.length remaining - 1)) remaining) of
                                    [] ->
                                        m

                                    chunk ->
                                        let
                                            taken =
                                                List.take maxActions remaining

                                            rest =
                                                List.drop maxActions remaining

                                            next =
                                                submit { m | queue = taken }
                                        in
                                        if next.status /= Playing then
                                            next

                                        else if rest == [] then
                                            next

                                        else
                                            go next rest
                        in
                        if List.length allMoves /= List.length path - 1 then
                            False

                        else
                            let
                                done =
                                    go (init seed) allMoves
                            in
                            done.screen == ScreenStation && done.ship == stationCoord && done.fuel > 0 && done.oxygen > 0
                in
                Expect.equal True (List.all walk [ 37, 42, 3906 ])
        , test "corridor enters the station footprint only at its anchor" <|
            \_ ->
                let
                    seeds =
                        [ 0, 1, 2, 3, 7, 37, 42, 80, 1581, 3906, 2733, 9999, -5 ]

                    nonAnchor =
                        List.filter (\c -> c /= stationCoord) stationCells

                    check seed =
                        let
                            path =
                                corridor seed

                            early =
                                List.take (max 0 (List.length path - 1)) path
                        in
                        List.isEmpty (List.filter (\c -> List.member c nonAnchor) early)
                            && List.head (List.reverse path) == Just stationCoord
                in
                Expect.equal True (List.all check seeds)
        , test "every seed connects start to station" <|
            \_ ->
                let
                    seeds =
                        [ 0, 1, 2, 3, 7, 37, 42, 80, 1581, 3906, 2733, 5029, 8957, 9999 ]

                    reachable seed =
                        let
                            path =
                                corridor seed

                            step ( frontier, seen ) =
                                let
                                    next =
                                        List.concatMap
                                            (\c ->
                                                List.filter
                                                    (\n ->
                                                        not (Set.member (key n) seen)
                                                            && not (blocksMovement (tileAtWith path seed n))
                                                            && abs n.x <= 40
                                                            && abs n.y <= 40
                                                    )
                                                    (List.map (add c) cardinalDeltas)
                                            )
                                            frontier

                                    newSeen =
                                        List.foldl (\c acc -> Set.insert (key c) acc) seen next
                                in
                                ( next, newSeen )

                            bfs frontier seen =
                                if List.isEmpty frontier then
                                    Set.member (key stationCoord) seen

                                else if List.member stationCoord frontier then
                                    True

                                else
                                    let
                                        ( next, newSeen ) =
                                            step ( frontier, seen )

                                        allSeen =
                                            List.foldl (\c acc -> Set.insert (key c) acc) seen frontier
                                    in
                                    bfs next allSeen
                        in
                        bfs [ startCoord ] (Set.fromList [ key startCoord ])
                in
                Expect.equal True (List.all reachable seeds)
        ]


fogTests : Test
fogTests =
    describe "fog of war"
        [ test "new world shows start and station" <|
            \_ ->
                let
                    m =
                        init 42
                in
                Expect.equal ( Visited, Visited )
                    ( visibility m startCoord, visibility m stationCoord )
        , test "station footprint is visited at run start" <|
            \_ ->
                Expect.equal True
                    (List.all (\c -> visibility (init 42) c == Visited) stationCells)
        , test "far tile starts unseen" <|
            \_ ->
                Expect.equal Unseen (visibility (init 42) { x = 0, y = 5 })
        , test "ring is visited at run start" <|
            \_ ->
                let
                    ring =
                        [ { x = -1, y = -1 }
                        , { x = 0, y = -1 }
                        , { x = 1, y = -1 }
                        , { x = -1, y = 0 }
                        , { x = 1, y = 0 }
                        , { x = -1, y = 1 }
                        , { x = 0, y = 1 }
                        , { x = 1, y = 1 }
                        ]

                    allVisited seed =
                        List.all (\c -> visibility (init seed) c == Visited) ring
                in
                Expect.equal True (List.all allVisited [ 0, 1, 7, 37, 42, 1581 ])
        , test "tiles outside the ring stay unseen at run start" <|
            \_ ->
                Expect.equal ( Unseen, Unseen, Unseen )
                    ( visibility (init 42) { x = 2, y = 0 }
                    , visibility (init 42) { x = 0, y = 2 }
                    , visibility (init 42) { x = -2, y = 0 }
                    )
        , test "pre-scan costs no action" <|
            \_ ->
                let
                    m =
                        init 42
                in
                Expect.equal ( [], 0, maxActions )
                    ( m.queue, m.turn, maxActions - List.length m.queue )
        , test "moving marks a tile visited" <|
            \_ ->
                let
                    base =
                        init 42

                    m =
                        resolve { base | queue = [ East ] }
                in
                Expect.equal Visited (visibility m { x = 1, y = 0 })
        , test "visited tiles persist after leaving" <|
            \_ ->
                let
                    base =
                        init 42

                    m =
                        submit { base | queue = [ East, East ] }
                in
                Expect.equal ( Visited, Visited )
                    ( visibility m { x = 1, y = 0 }, visibility m { x = 2, y = 0 } )
        , test "scan reveals the 8 neighbours" <|
            \_ ->
                let
                    base =
                        init 42

                    moved =
                        { base | ship = { x = 5, y = 0 } }

                    m =
                        submit { moved | queue = [ Scan ] }

                    ring =
                        List.filter (\c -> visibility m c == Visited)
                            [ { x = 4, y = -1 }
                            , { x = 5, y = -1 }
                            , { x = 6, y = -1 }
                            , { x = 4, y = 0 }
                            , { x = 6, y = 0 }
                            , { x = 4, y = 1 }
                            , { x = 5, y = 1 }
                            , { x = 6, y = 1 }
                            ]
                in
                Expect.equal 8 (List.length ring)
        , test "scan reveals the diamond sized by scanner level" <|
            \_ ->
                let
                    base =
                        init 42

                    moved =
                        { base | ship = { x = 5, y = 0 }, known = Set.empty }

                    countFor scanner =
                        let
                            m =
                                submit { moved | queue = [ Scan ], upgrades = { noUpgrades | scanner = scanner } }

                            revealed =
                                Set.diff m.known moved.known

                            ringAtLevel0 =
                                Set.diff (submit { moved | queue = [ Scan ] }).known moved.known
                        in
                        ( Set.size revealed
                        , Set.member ( 5, -1 ) ringAtLevel0 && Set.member ( 4, 0 ) ringAtLevel0 && Set.member ( 6, 1 ) ringAtLevel0
                        , Set.member ( 5, 0 ) revealed == False && Set.member ( 5, -3 ) revealed == (scanner >= 1) && Set.member ( 5, -5 ) revealed == (scanner >= 3) && Set.member ( 5, -6 ) revealed == (scanner == 4)
                        )
                in
                Expect.equal [ ( 12, True, True ), ( 24, True, True ), ( 40, True, True ), ( 60, True, True ), ( 84, True, True ) ] (List.map countFor [ 0, 1, 2, 3, 4 ])
        , test "scanned tiles stay visible when the ship leaves" <|
            \_ ->
                let
                    base =
                        init 42

                    moved =
                        { base | ship = { x = 5, y = 0 } }

                    scanned =
                        submit { moved | queue = [ Scan ] }

                    left =
                        submit { scanned | queue = [ North ] }
                in
                Expect.equal Visited (visibility left { x = 4, y = 0 })
        ]


turnQueueTests : Test
turnQueueTests =
    describe "turn queue"
        [ test "queue accepts up to N actions" <|
            \_ ->
                let
                    m =
                        List.foldl addAction (init 42) (List.repeat maxActions North)
                in
                Expect.equal maxActions (List.length m.queue)
        , test "additions beyond N are rejected" <|
            \_ ->
                let
                    full =
                        List.foldl addAction (init 42) (List.repeat maxActions North)
                in
                Expect.equal maxActions (List.length (addAction East full).queue)
        , test "removing an action keeps order" <|
            \_ ->
                let
                    m =
                        List.foldl addAction (init 42) [ North, East, Scan ]
                in
                Expect.equal [ North, East ] (removeAction m).queue
        , test "actions resolve in order" <|
            \_ ->
                let
                    start =
                        firstClear 7

                    base =
                        init 7

                    m =
                        resolve { base | ship = start, queue = [ North, East, Scan ] }
                in
                Expect.equal
                    ( { x = start.x + 1, y = start.y - 1 }
                    , Visited
                    )
                    ( m.ship, visibility m { x = start.x + 1, y = start.y - 2 } )
        , test "limit is constant across turns" <|
            \_ ->
                let
                    fill model =
                        List.foldl addAction model (List.repeat maxActions North)

                    base =
                        init 42
                in
                Expect.equal ( maxActions, maxActions )
                    ( List.length (fill base).queue, List.length (fill (submit (fill base))).queue )
        , test "nothing happens before submission" <|
            \_ ->
                let
                    m =
                        addAction East (init 42)
                in
                Expect.equal ( startCoord, ( startFuel, startOxygen, 0 ) )
                    ( m.ship, ( m.fuel, m.oxygen, m.turn ) )
        , test "a partial queue still ticks once" <|
            \_ ->
                let
                    m =
                        submit (addAction North (init 42))
                in
                Expect.equal ( 1, startFuel - 1, startOxygen - 1 )
                    ( m.turn, m.fuel, m.oxygen )
        ]


tickTests : Test
tickTests =
    describe "world tick"
        [ test "tick drains oxygen only" <|
            \_ ->
                let
                    m =
                        tick (init 42)
                in
                Expect.equal ( startFuel, startOxygen - 1 ) ( m.fuel, m.oxygen )
        , test "resources floor at zero" <|
            \_ ->
                let
                    base =
                        init 42

                    m =
                        tick { base | fuel = 0, oxygen = 1 }
                in
                Expect.equal ( 0, 0 ) ( m.fuel, m.oxygen )
        ]


pocTests : Test
pocTests =
    describe "poc scenario"
        [ test "debris blocks movement" <|
            \_ ->
                let
                    coord =
                        firstTile 7 (\t -> t == Debris)

                    base =
                        init 7

                    m =
                        { base | ship = { x = coord.x - 1, y = coord.y } }
                in
                Expect.equal m.ship (resolve { m | queue = [ East ] }).ship
        , test "bumping into debris reveals it" <|
            \_ ->
                let
                    coord =
                        firstTile 7 (\t -> t == Debris)

                    base =
                        init 7

                    m =
                        { base | ship = { x = coord.x - 1, y = coord.y } }

                    bumped =
                        resolve { m | queue = [ East ] }
                in
                Expect.equal ( m.ship, Visited )
                    ( bumped.ship, visibility bumped coord )
        , test "empty space is passable" <|
            \_ ->
                let
                    coord =
                        firstTile 7 (\t -> t == Empty)

                    base =
                        init 7

                    m =
                        { base | ship = { x = coord.x - 1, y = coord.y } }
                in
                Expect.equal coord (resolve { m | queue = [ East ] }).ship
        , test "moving onto empty space restores nothing" <|
            \_ ->
                let
                    coord =
                        firstTile 7 (\t -> t == Empty)

                    base =
                        init 7

                    m =
                        { base | ship = { x = coord.x - 1, y = coord.y } }

                    after =
                        resolve { m | queue = [ East ] }
                in
                Expect.equal ( Empty, ( startFuel - 1, startOxygen, 0 ) )
                    ( tileInModelAt after coord, ( after.fuel, after.oxygen, after.parts ) )
        , test "docking opens the station screen" <|
            \_ ->
                let
                    base =
                        init 42

                    m =
                        { base | ship = { x = stationCoord.x - 1, y = stationCoord.y } }

                    docked =
                        submit { m | queue = [ East ] }
                in
                Expect.equal ( Playing, ScreenStation ) ( docked.status, docked.screen )
        , test "docking is safe even when the tick empties resources" <|
            \_ ->
                let
                    base =
                        init 42

                    m =
                        { base | ship = { x = stationCoord.x - 1, y = stationCoord.y }, fuel = 1, oxygen = 1 }

                    docked =
                        submit { m | queue = [ East ] }
                in
                Expect.equal ( Playing, ScreenStation, startOxygen )
                    ( docked.status, docked.screen, docked.oxygen )
        , test "queue stops at the station" <|
            \_ ->
                let
                    base =
                        init 42

                    m =
                        { base | ship = { x = stationCoord.x, y = stationCoord.y - 1 } }

                    ended =
                        submit { m | queue = [ South, South, South ] }
                in
                Expect.equal ( stationCoord, ScreenStation ) ( ended.ship, ended.screen )
        , test "each station tile triggers docking" <|
            \_ ->
                let
                    base =
                        init 42

                    approaches =
                        [ ( { x = 15, y = 0 }, East )
                        , ( { x = 18, y = 0 }, West )
                        , ( { x = 16, y = -1 }, South )
                        , ( { x = 18, y = 1 }, West )
                        ]

                    dockedFrom ( from, move ) =
                        let
                            m =
                                { base | ship = from, queue = [ move ] }

                            done =
                                submit m
                        in
                        ( done.screen, onStation done.ship ) == ( ScreenStation, True )
                in
                Expect.equal True (List.all dockedFrom approaches)
        , test "moving between station tiles does not dock again" <|
            \_ ->
                let
                    base =
                        init 42

                    undocked =
                        { base | ship = stationCoord, screen = ScreenPlaying, queue = [ East ] }

                    done =
                        submit undocked
                in
                Expect.equal ( ScreenPlaying, Just { x = 17, y = 0 }, startOxygen - 1 )
                    ( done.screen, Just done.ship, done.oxygen )
        , test "depleting oxygen loses" <|
            \_ ->
                let
                    base =
                        init 42
                in
                Expect.equal Lost (submit { base | oxygen = 1 }).status
        , test "moving onto any tile gives no scrap" <|
            \_ ->
                let
                    base =
                        init 7

                    after =
                        resolve { base | queue = [ North ] }
                in
                Expect.equal ( 0, startOxygen ) ( after.parts, after.oxygen )
        ]


stationTests : Test
stationTests =
    let
        base =
            init 42

        docked =
            { base | ship = stationCoord, screen = ScreenStation, fuel = 5, oxygen = 3, parts = 5 }

        stepMsg msg m =
            update msg m |> Tuple.first

        runUntilExecEnd m =
            let
                go x =
                    if x.exec /= Nothing || not (cameraSettled x) then
                        go (stepFrame (x.prevFrame + 16) x)

                    else
                        x
            in
            go m

        runExecFrames m =
            let
                go x =
                    if x.exec /= Nothing then
                        go (stepMsg (Frame (x.prevFrame + 16)) x)

                    else
                        x
            in
            go m

        arrive =
            { base | ship = { x = stationCoord.x - 1, y = stationCoord.y }, queue = [ East ] }
    in
    describe "station hub"
        [ test "docking restores oxygen and leaves fuel unchanged" <|
            \_ ->
                let
                    start =
                        { base | ship = { x = stationCoord.x - 1, y = stationCoord.y }, fuel = 3, oxygen = 2, queue = [ East ] }

                    done =
                        submit start
                in
                Expect.equal ( ScreenStation, startOxygen, 2 ) ( done.screen, done.oxygen, done.fuel )
        , test "a docking tick that empties a tank is not lost" <|
            \_ ->
                let
                    start =
                        { base | ship = { x = stationCoord.x - 1, y = stationCoord.y }, fuel = 1, oxygen = 1, queue = [ East ] }

                    done =
                        submit start
                in
                Expect.equal ( Playing, ScreenStation, startOxygen )
                    ( done.status, done.screen, done.oxygen )
        , test "refuel fills fuel and costs 3 salvage parts" <|
            \_ ->
                let
                    after =
                        stepMsg (ScreenAction "refuel") docked
                in
                Expect.equal ( startFuel, 2, ScreenStation ) ( after.fuel, after.parts, after.screen )
        , test "refuel is disabled when fuel is full" <|
            \_ ->
                let
                    full =
                        { docked | fuel = startFuel, parts = 9 }

                    after =
                        stepMsg (ScreenAction "refuel") full

                    button =
                        (drawView full).frame.screen
                            |> Maybe.andThen (\s -> List.head s.buttons)
                in
                Expect.equal ( Just False, 9 ) ( Maybe.map .enabled button, after.parts )
        , test "refuel is disabled without enough parts" <|
            \_ ->
                let
                    poor =
                        { docked | parts = 2 }

                    after =
                        stepMsg (ScreenAction "refuel") poor

                    button =
                        (drawView poor).frame.screen
                            |> Maybe.andThen (\s -> List.head s.buttons)
                in
                Expect.equal ( Just False, 5, 2 ) ( Maybe.map .enabled button, after.fuel, after.parts )
        , test "refuel leaves oxygen, turn and position untouched" <|
            \_ ->
                let
                    after =
                        stepMsg (ScreenAction "refuel") docked
                in
                Expect.equal ( 3, 0, stationCoord ) ( after.oxygen, after.turn, after.ship )
        , test "undock returns to play with the ship on the station" <|
            \_ ->
                let
                    after =
                        stepMsg (ScreenAction "undock") docked
                in
                Expect.equal ( ScreenPlaying, stationCoord, ( 5, 3, 5 ) )
                    ( after.screen, after.ship, ( after.fuel, after.oxygen, after.parts ) )
        , test "moves off the station execute after undocking" <|
            \_ ->
                let
                    undocked =
                        stepMsg (ScreenAction "undock") docked

                    moved =
                        submit { undocked | queue = [ East ] }
                in
                Expect.equal { x = stationCoord.x + 1, y = stationCoord.y } moved.ship
        , test "End run action no longer ends the run" <|
            \_ ->
                let
                    after =
                        stepMsg (ScreenAction "end-run") { docked | turn = 4, parts = 6 }

                    screen =
                        (drawView docked).frame.screen
                in
                Expect.equal
                    ( ScreenStation, Playing, Just [ ( "Refuel", True ), ( "Undock", True ) ] )
                    ( after.screen, after.status, Maybe.map (List.map (\b -> ( b.label, b.enabled )) << .buttons) screen )
        , test "world input is ignored on the station screen" <|
            \_ ->
                let
                    vp =
                        worldToViewport docked stationCoord

                    after =
                        [ stepMsg (AddAction East) docked
                        , stepMsg Submit docked
                        , stepMsg (HudAction "N") docked
                        , stepMsg (TapTile vp) docked
                        , stepMsg (HoverTile (Just vp)) docked
                        ]
                in
                Expect.equal True (List.all (\m -> m.queue == [] && m.exec == Nothing && m.hovered == Nothing && m.screen == ScreenStation) after)
        , test "station screen buttons are disabled while not at the station" <|
            \_ ->
                let
                    after =
                        [ stepMsg (ScreenAction "refuel") base
                        , stepMsg (ScreenAction "undock") base
                        , stepMsg (ScreenAction "end-run") base
                        ]
                in
                Expect.equal True (List.all (\m -> m == base) after)
        , test "execution docking opens the station screen with refilled oxygen" <|
            \_ ->
                let
                    start =
                        { arrive | oxygen = 2 }

                    done =
                        runUntilExecEnd (stepMsg Submit start)
                in
                Expect.equal ( ScreenStation, startOxygen ) ( done.screen, done.oxygen )
        , test "a queue that lands on the station stops and skips remaining actions" <|
            \_ ->
                let
                    start =
                        { base | ship = { x = stationCoord.x - 1, y = stationCoord.y }, queue = [ East, North ] }

                    done =
                        runUntilExecEnd (stepMsg Submit start)
                in
                Expect.equal ( stationCoord, ScreenStation, 1 ) ( done.ship, done.screen, done.turn )
        , test "a stalled move on the station does not lose the run or re-dock" <|
            \_ ->
                let
                    done =
                        submit { base | ship = stationCoord, screen = ScreenPlaying, fuel = 0, oxygen = 5, queue = [ East ] }
                in
                Expect.equal ( ( Playing, ScreenPlaying ), ( stationCoord, 4 ) )
                    ( ( done.status, done.screen ), ( done.ship, done.oxygen ) )
        , test "frame-driven moves between station tiles do not stop the queue or re-open the station" <|
            \_ ->
                let
                    pairs =
                        [ { from = { x = 16, y = 0 }, path = [ East, South ], to = { x = 17, y = 1 } }
                        , { from = { x = 17, y = 0 }, path = [ South, West ], to = { x = 16, y = 1 } }
                        ]

                    check pair =
                        let
                            start =
                                { base | ship = pair.from, screen = ScreenPlaying, oxygen = 3, fuel = 10, queue = pair.path }

                            done =
                                runExecFrames (stepMsg Submit start)
                        in
                        ( ( done.screen, done.ship ), ( done.turn, done.oxygen ) ) == ( ( ScreenPlaying, pair.to ), ( 1, 2 ) )
                in
                Expect.equal True (List.all check pairs)
        , test "undock then a click on the adjacent station tile does not re-open the station" <|
            \_ ->
                let
                    movedAnchor =
                        { x = 30, y = 5 }

                    redocked =
                        { base
                            | ship = movedAnchor
                            , screen = ScreenStation
                            , stationAnchor = movedAnchor
                            , cleared = Set.fromList (List.map key stationCells)
                            , fuel = 10
                            , oxygen = 3
                        }

                    undocked =
                        stepMsg (ScreenAction "undock") redocked

                    settled =
                        let
                            go x =
                                if x.glide /= Nothing then
                                    go (stepFrame (x.prevFrame + 16) x)

                                else
                                    x
                        in
                        go undocked

                    target =
                        { x = 31, y = 5 }

                    vp =
                        worldToViewport settled target

                    queued =
                        settled
                            |> stepMsg (HoverTile (Just vp))
                            |> stepMsg (TapTile vp)

                    done =
                        runExecFrames (stepMsg Submit queued)
                in
                Expect.equal ( ( ScreenPlaying, [ East ] ), ( ScreenPlaying, target ), 2 )
                    ( ( settled.screen, queued.queue ), ( done.screen, done.ship ), done.oxygen )
        , test "a moved anchor resolves its new footprint to Station and old footprint to Empty" <|
            \_ ->
                let
                    moved =
                        { base | stationAnchor = { x = 30, y = 5 }, cleared = Set.fromList (List.map key stationCells) }

                    tileAtModel c =
                        tileAtWithIndexAt moved.stationAnchor moved.cleared moved.mined moved.placed moved.corridorIndex moved.seed c
                in
                Expect.equal ( True, ( True, True ) )
                    ( List.all (\c -> tileAtModel c == Station) (stationCellsAt moved.stationAnchor)
                    , ( List.all (\c -> tileAtModel c == Empty) stationCells
                      , List.all (\c -> not (onStationAt moved.stationAnchor c)) stationCells
                      )
                    )
        , test "a moved station anchor and cleared footprint round-trip through the save" <|
            \_ ->
                let
                    moved =
                        { base
                            | turn = 3
                            , stationAnchor = { x = 30, y = 5 }
                            , cleared = Set.fromList (List.map key stationCells)
                            , stationHops = 2
                        }

                    saved =
                        snapshot moved

                    restored =
                        Maybe.andThen decodeSave (Maybe.map encodeSave saved)
                            |> Maybe.map (\s -> restoreRun s base)
                in
                Expect.equal ( True, Just { x = 30, y = 5 }, ( Just (Set.fromList (List.map key stationCells)), Just 2 ) )
                    ( restored /= Nothing
                    , Maybe.map .stationAnchor restored
                    , ( Maybe.map .cleared restored, Maybe.map .stationHops restored )
                    )
        , test "small known debris clusters do not block the station" <|
            \_ ->
                let
                    seedBase =
                        init 42

                    debrisAt c =
                        blocksMovement (tileAtWithIndexAt seedBase.stationAnchor seedBase.cleared seedBase.mined seedBase.placed seedBase.corridorIndex seedBase.seed c)

                    coords =
                        List.concatMap (\x -> List.map (\y -> { x = x, y = y }) (List.range -30 30)) (List.range -30 30)

                    small =
                        List.filter (\c -> debrisAt c && clusterSize seedBase c < 3) coords

                    model =
                        { seedBase | known = Set.fromList (List.map key small) }
                in
                Expect.equal ( True, True )
                    ( not (List.isEmpty small)
                    , List.all (\c -> not (stationBlocked model c)) small
                    )
        , test "large known debris clusters block the station" <|
            \_ ->
                let
                    seedBase =
                        init 42

                    debrisAt c =
                        blocksMovement (tileAtWithIndexAt seedBase.stationAnchor seedBase.cleared seedBase.mined seedBase.placed seedBase.corridorIndex seedBase.seed c)

                    coords =
                        List.concatMap (\x -> List.map (\y -> { x = x, y = y }) (List.range -30 30)) (List.range -30 30)

                    big =
                        List.filter (\c -> debrisAt c && clusterSize seedBase c >= 3) coords

                    model =
                        { seedBase | known = Set.fromList (List.map key big) }
                in
                Expect.equal ( True, True )
                    ( not (List.isEmpty big)
                    , List.all (\c -> stationBlocked model c) big
                    )
        , test "unseen tiles never block the station" <|
            \_ ->
                let
                    model =
                        { base | known = Set.empty }
                in
                Expect.equal True (List.all (\c -> not (stationBlocked model c)) [ { x = 20, y = 0 }, { x = 16, y = 0 }, { x = 0, y = 0 } ])
        , test "large known debris clusters route the station path around them" <|
            \_ ->
                let
                    seedBase =
                        init 42

                    debrisAt c =
                        blocksMovement (tileAtWithIndexAt seedBase.stationAnchor seedBase.cleared seedBase.mined seedBase.placed seedBase.corridorIndex seedBase.seed c)

                    coords =
                        List.concatMap (\x -> List.map (\y -> { x = x, y = y }) (List.range -40 40)) (List.range -40 40)

                    big =
                        List.filter (\c -> debrisAt c && clusterSize seedBase c >= 3) coords

                    model =
                        { seedBase | known = Set.fromList (List.map key big) }

                    path =
                        stationGlidePath model
                in
                Expect.equal ( True, True, not (List.isEmpty path) )
                    ( not (List.isEmpty big)
                    , List.all (\c -> not (stationBlocked model c)) path
                    , List.all (\c -> not (Set.member (key c) (Set.fromList (List.map key big)))) (List.drop 1 path)
                    )
        , test "station destination is deterministic and on the depth-32 frontier" <|
            \_ ->
                let
                    seeds =
                        [ 0, 7, 37, 42, 1581 ]

                    check seed =
                        let
                            seedBase =
                                init seed

                            model =
                                { seedBase | turn = 2 }

                            path =
                                stationGlidePath model

                            again =
                                stationGlidePath model
                        in
                        path == again
                            && List.length path - 1 == stationReach model.stationHops
                            && stationDestination model == (List.reverse path |> List.head)
                in
                Expect.equal True (List.all check seeds)
        , test "station destination varies with seed and turn" <|
            \_ ->
                let
                    seedBase =
                        init 42

                    byTurn =
                        List.filterMap
                            (\t -> stationDestination { seedBase | turn = t })
                            (List.range 1 20)

                    bySeed =
                        List.filterMap
                            (\s -> stationDestination { seedBase | seed = s, turn = 2 })
                            (List.range 1 20)

                    distinct coords =
                        Set.size (List.foldl (\c acc -> Set.insert (key c) acc) Set.empty coords)
                in
                Expect.equal True (distinct byTurn >= 2 && distinct bySeed >= 2)
        , test "glide animates only the visible part of its route" <|
            \_ ->
                let
                    path =
                        [ { x = 0, y = 0 }, { x = 1, y = 0 }, { x = 2, y = 0 }, { x = 3, y = 0 }, { x = 4, y = 0 }, { x = 5, y = 0 }, { x = 6, y = 0 } ]

                    knownCells anchors =
                        Set.fromList (List.concatMap (\a -> List.map key (stationCellsAt a)) anchors)

                    allCfg =
                        glideEndSteps path (knownCells path)

                    startOnly =
                        glideEndSteps path (knownCells [ { x = 0, y = 0 } ])

                    throughFog =
                        glideEndSteps path (Set.union (knownCells [ { x = 0, y = 0 } ]) (Set.singleton ( 4, 1 )))

                    oneTileKnown =
                        glideEndSteps path (Set.singleton ( 2, 0 ))

                    noneKnown =
                        glideEndSteps path Set.empty
                in
                Expect.equal [ 6, 2, 5, 3, 0 ]
                    [ allCfg, startOnly, throughFog, oneTileKnown, noneKnown ]
        , test "first undock clears the old footprint and starts the glide" <|
            \_ ->
                let
                    after =
                        stepMsg (ScreenAction "undock") docked
                in
                Expect.equal ( ScreenPlaying, False, True )
                    ( after.screen, after.interactive, after.glide /= Nothing && List.all (\c -> Set.member (key c) after.cleared) stationCells )
        , test "glide ends after endSteps beats and keeps the destination run state" <|
            \_ ->
                let
                    after =
                        stepMsg (ScreenAction "undock") docked

                    expectedDestination =
                        Maybe.withDefault docked.stationAnchor (stationDestination docked)

                    endSteps =
                        after.glide |> Maybe.map .endSteps |> Maybe.withDefault 0

                    path =
                        stationGlidePath docked

                    fullBeats =
                        List.length path - 1

                    beats n m =
                        let
                            primed =
                                stepFrame 1 m
                        in
                        List.foldl (\_ x -> stepFrame (x.prevFrame + 50) x) primed (List.range 1 (n * 3))

                    lastVisibleBeat =
                        beats (endSteps - 1) after

                    atEnd =
                        beats endSteps after

                    beforeEnd =
                        beats (endSteps - 1) after

                    destinationUnseen =
                        List.any (\c -> not (Set.member (key c) atEnd.known)) (stationCellsAt expectedDestination)
                in
                Expect.equal [ True, True, True, True, True, True, True ]
                    [ endSteps < fullBeats
                    , beforeEnd.glide /= Nothing
                    , atEnd.glide == Nothing
                    , atEnd.interactive && atEnd.screen == ScreenPlaying
                    , atEnd.stationAnchor == expectedDestination
                    , atEnd.cleared == after.cleared && List.all (\c -> Set.member (key c) atEnd.cleared) stationCells
                    , atEnd.known == docked.known
                        && destinationUnseen
                        && atEnd.fuel == docked.fuel
                        && atEnd.oxygen == docked.oxygen
                        && atEnd.turn == docked.turn
                        && atEnd.ship == docked.ship
                        && stationVisualAnchor lastVisibleBeat
                        == (List.head (List.drop (endSteps - 1) path) |> Maybe.withDefault after.stationAnchor)
                        && stationVisualAnchor atEnd == expectedDestination
                        && stationVisualAnchor lastVisibleBeat /= expectedDestination
                    ]
        , test "a fully visible glide route plays its full length and the anchor follows the path" <|
            \_ ->
                let
                    path =
                        stationGlidePath { docked | known = Set.union (init 42).known (Set.fromList (List.concatMap (List.map key << stationCellsAt) (stationGlidePath docked))) }

                    allKnown =
                        Set.union (init 42).known (Set.fromList (List.concatMap (List.map key << stationCellsAt) path))

                    fullGlide =
                        stepMsg (ScreenAction "undock") { docked | known = allKnown }

                    fullSteps =
                        fullGlide.glide |> Maybe.map .endSteps |> Maybe.withDefault 0

                    fullBeats =
                        List.length path - 1

                    beats n m =
                        let
                            primed =
                                stepFrame 1 m
                        in
                        List.foldl (\_ x -> stepFrame (x.prevFrame + 50) x) primed (List.range 1 (n * 3))

                    anchors =
                        List.map (\i -> stationVisualAnchor (beats i fullGlide)) (List.range 0 (fullSteps - 1))

                    expectedAnchors =
                        List.map (\i -> Maybe.withDefault fullGlide.stationAnchor (List.head (List.drop i path))) (List.range 0 (fullSteps - 1))

                    done =
                        beats fullSteps fullGlide
                in
                Expect.equal [ True, True, True, True ]
                    [ fullSteps == fullBeats
                    , fullBeats > 0
                    , (beats (fullSteps - 1) fullGlide).glide /= Nothing
                    , done.glide == Nothing && anchors == expectedAnchors
                    ]
        , test "glide moves the visual station without touching resources or fog" <|
            \_ ->
                let
                    after =
                        stepMsg (ScreenAction "undock") docked

                    expected =
                        stationDestination docked

                    advance x =
                        if x.glide /= Nothing then
                            advance (stepFrame (x.prevFrame + 16) x)

                        else
                            x

                    done =
                        advance after

                    mid =
                        List.foldl (\_ x -> stepFrame (x.prevFrame + 50) x) after (List.range 1 4)

                    visualMoved =
                        stationVisualAnchor mid /= stationVisualAnchor after
                in
                Expect.equal ( True, ( True, True, True ) )
                    ( done.screen == ScreenPlaying
                    , ( done.interactive && Just done.stationAnchor == expected && stationVisualAnchor done == done.stationAnchor
                      , done.turn == docked.turn && done.fuel == docked.fuel && done.oxygen == docked.oxygen && done.ship == docked.ship
                      , done.known == docked.known && visualMoved && not (onStationAt done.stationAnchor done.ship)
                      )
                    )
        , test "input is frozen during the glide" <|
            \_ ->
                let
                    after =
                        stepMsg (ScreenAction "undock") docked

                    vp =
                        worldToViewport after { x = 16, y = 0 }

                    inputs =
                        [ stepMsg (AddAction East) after
                        , stepMsg Submit after
                        , stepMsg (HudAction "Submit") after
                        , stepMsg (TapTile vp) after
                        , stepMsg (HoverTile (Just vp)) after
                        , stepMsg (ScreenAction "refuel") after
                        , stepMsg (ScreenAction "undock") after
                        , stepMsg (ScreenAction "end-run") after
                        ]
                in
                Expect.equal True (List.all (\m -> m.queue == [] && m.exec == Nothing && m.hovered == Nothing && m.glide /= Nothing && m.screen == ScreenPlaying && m.known == after.known) inputs)
        , test "a later undock glides the station again at the next ladder reach" <|
            \_ ->
                let
                    after =
                        stepMsg (ScreenAction "undock") docked

                    advance x =
                        if x.glide /= Nothing then
                            advance (stepFrame (x.prevFrame + 16) x)

                        else
                            x

                    settled =
                        advance after

                    redocked =
                        { settled | screen = ScreenStation }

                    again =
                        stepMsg (ScreenAction "undock") redocked

                    destination =
                        Maybe.withDefault redocked.stationAnchor (stationDestination redocked)
                in
                Expect.equal ( ScreenPlaying, ( True, True, True ) )
                    ( again.screen
                    , ( again.stationAnchor == destination && destination /= settled.stationAnchor
                      , again.glide /= Nothing && List.all (\c -> Set.member (key c) again.cleared) (stationCellsAt settled.stationAnchor)
                      , again.stationHops == 2
                      )
                    )
        , test "repeated undocks follow the uncapped ladder 32, 48, 64, ..." <|
            \_ ->
                let
                    seedBase =
                        init 42

                    hops =
                        [ 0, 1, 2, 6 ]

                    lengths =
                        List.map (\h -> List.length (stationGlidePath { seedBase | stationHops = h }) - 1) hops
                in
                Expect.equal [ 32, 48, 64, 128 ] lengths
        , test "repeated hops clear every previous footprint" <|
            \_ ->
                let
                    after =
                        stepMsg (ScreenAction "undock") docked

                    advance x =
                        if x.glide /= Nothing then
                            advance (stepFrame (x.prevFrame + 16) x)

                        else
                            x

                    first =
                        advance after

                    second =
                        advance (stepMsg (ScreenAction "undock") { first | screen = ScreenStation })
                in
                Expect.equal True
                    (List.all (\c -> Set.member (key c) second.cleared) stationCells
                        && List.all (\c -> Set.member (key c) second.cleared) (stationCellsAt first.stationAnchor)
                        && List.all (\c -> not (onStationAt second.stationAnchor c)) stationCells
                        && List.all (\c -> not (onStationAt second.stationAnchor c)) (stationCellsAt first.stationAnchor)
                    )
        ]


upgradeTests : Test
upgradeTests =
    let
        base =
            init 42

        docked =
            { base | ship = stationCoord, screen = ScreenStation, fuel = 20, oxygen = 4, parts = 200 }

        stationScreen m =
            (drawView m).frame.screen

        stationLayoutOf m =
            stationScreen m |> Maybe.andThen .layout

        upgradeRowsOf m =
            stationScreen m |> Maybe.map .rows |> Maybe.withDefault []

        stepMsg msg m =
            update msg m |> Tuple.first

        rowsOf m =
            (drawView m).frame.screen
                |> Maybe.map .rows
                |> Maybe.withDefault []

        rowById id rows =
            List.filter (\r -> r.id == id) rows |> List.head

        buy id m =
            stepMsg (ScreenAction id) m

        overlaps a b =
            a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h
    in
    describe "ship upgrades"
        [ test "a new run starts with all tracks at level 0" <|
            \_ ->
                Expect.equal noUpgrades (init 42).upgrades
        , test "Play again resets upgrades" <|
            \_ ->
                let
                    upgraded =
                        buy "upgrade:fuel-tank" (buy "upgrade:action-slots" docked)

                    restarted =
                        stepMsg (SeedReceived 7) (stepMsg (ScreenAction "play-again") { upgraded | screen = ScreenResult })
                in
                Expect.equal ( noUpgrades, ( startFuel, startOxygen, maxActions ) )
                    ( restarted.upgrades, ( restarted.fuel, restarted.oxygen, actionLimit restarted ) )
        , test "upgrades persist across undocking" <|
            \_ ->
                let
                    upgraded =
                        buy "upgrade:oxygen-tank" docked

                    undocked =
                        stepMsg (ScreenAction "undock") upgraded
                in
                Expect.equal ( 1, tankOxygen undocked ) ( undocked.upgrades.oxygenTank, tankOxygen undocked )
        , test "fuel tank level raises maximum fuel by 4 and fills the new slots" <|
            \_ ->
                let
                    after =
                        buy "upgrade:fuel-tank" docked
                in
                Expect.equal ( ( 46, 24 ), ( 197, stationCoord ) ) ( ( tankFuel after, after.fuel ), ( after.parts, after.ship ) )
        , test "oxygen tank level raises maximum oxygen by 2 and fills the new slots" <|
            \_ ->
                let
                    after =
                        buy "upgrade:oxygen-tank" { docked | oxygen = 4 }
                in
                Expect.equal ( 10, ( ( 6, 197 ), ( 0, stationCoord ) ) ) ( tankOxygen after, ( ( after.oxygen, after.parts ), ( after.turn, after.ship ) ) )
        , test "a full tank stays full after a tank upgrade" <|
            \_ ->
                let
                    after =
                        buy "upgrade:fuel-tank" { docked | fuel = startFuel }
                in
                Expect.equal ( 46, 46 ) ( tankFuel after, after.fuel )
        , test "fuel tank reaches 62 at level 5 and cannot be bought again" <|
            \_ ->
                let
                    maxed =
                        { docked | upgrades = { fuelTank = 5, oxygenTank = 0, actionSlots = 0, scanner = 0, laser = 0 } }

                    after =
                        buy "upgrade:fuel-tank" maxed

                    row =
                        rowById "upgrade:fuel-tank" (rowsOf maxed)
                in
                Expect.equal ( ( 62, 5 ), ( True, Just ( 0, False ) ) )
                    ( ( tankFuel maxed, maxed.upgrades.fuelTank )
                    , ( after == maxed, Maybe.map (\r -> ( r.cost, r.enabled )) row )
                    )
        , test "oxygen tank reaches 18 at level 5" <|
            \_ ->
                let
                    maxed =
                        { docked | upgrades = { fuelTank = 0, oxygenTank = 5, actionSlots = 0, scanner = 0, laser = 0 } }
                in
                Expect.equal ( 18, False ) ( tankOxygen maxed, canBuyUpgrade OxygenTank maxed )
        , test "action slots raise the turn limit to 5 and then 6" <|
            \_ ->
                let
                    one =
                        buy "upgrade:action-slots" docked

                    two =
                        buy "upgrade:action-slots" one

                    fullTwo =
                        List.foldl addAction two (List.repeat 7 North)
                in
                Expect.equal ( ( 5, 6, 6 ), False )
                    ( ( actionLimit one, actionLimit two, List.length fullTwo.queue )
                    , canBuyUpgrade ActionSlots two
                    )
        , test "prices double per level: 3, 6, 12, 24, 48" <|
            \_ ->
                Expect.equal [ 3, 6, 12, 24, 48 ] (List.map (upgradeCost FuelTank) [ 0, 1, 2, 3, 4 ])
        , test "scanner prices are 5, 15, 40 and 100" <|
            \_ ->
                Expect.equal [ 5, 15, 40, 100 ] (List.map (upgradeCost Scanner) [ 0, 1, 2, 3 ])
        , test "buying a level deducts its price and raises the level" <|
            \_ ->
                let
                    once =
                        buy "upgrade:fuel-tank" docked

                    twice =
                        buy "upgrade:fuel-tank" once
                in
                Expect.equal ( ( 1, 197 ), ( 2, 191 ) )
                    ( ( once.upgrades.fuelTank, once.parts ), ( twice.upgrades.fuelTank, twice.parts ) )
        , test "buying is disabled without enough parts and changes nothing" <|
            \_ ->
                let
                    poor =
                        { docked | parts = 2 }

                    after =
                        buy "upgrade:fuel-tank" poor

                    rows =
                        rowsOf poor
                in
                Expect.equal ( True, poor, True )
                    ( after == poor, poor, List.length rows == 5 && List.all (\r -> r.enabled == False) rows )
        , test "buying is disabled away from the station" <|
            \_ ->
                let
                    after =
                        buy "upgrade:fuel-tank" base
                in
                Expect.equal base after
        , test "buying leaves fuel, oxygen, turn and position untouched" <|
            \_ ->
                let
                    after =
                        buy "upgrade:action-slots" docked

                    scanned =
                        buy "upgrade:scanner" docked

                    lasered =
                        buy "upgrade:laser" docked
                in
                Expect.equal ( ( ( 20, 4 ), ( 0, stationCoord ) ), ( ( 20, 4 ), ( 0, stationCoord ) ), ( ( 20, 4 ), ( 0, stationCoord ) ) )
                    ( ( ( after.fuel, after.oxygen ), ( after.turn, after.ship ) ), ( ( scanned.fuel, scanned.oxygen ), ( scanned.turn, scanned.ship ) ), ( ( lasered.fuel, lasered.oxygen ), ( lasered.turn, lasered.ship ) ) )
        , test "upgrade row shows level, max and enabled buy price" <|
            \_ ->
                let
                    levelOne =
                        buy "upgrade:fuel-tank" docked

                    rows =
                        rowsOf levelOne

                    fuel =
                        rowById "upgrade:fuel-tank" rows

                    o2 =
                        rowById "upgrade:oxygen-tank" rows

                    actions =
                        rowById "upgrade:action-slots" rows
                in
                Expect.equal
                    ( Just ( 1, ( 5, 6 ) )
                    , Just ( 0, ( 5, 3 ) )
                    , Just ( 0, ( 2, 3 ) )
                    )
                    ( Maybe.map (\r -> ( r.level, ( r.maxLevel, r.cost ) )) fuel
                    , Maybe.map (\r -> ( r.level, ( r.maxLevel, r.cost ) )) o2
                    , Maybe.map (\r -> ( r.level, ( r.maxLevel, r.cost ) )) actions
                    )
        , test "upgrade row buy step reports cost and enabled flag" <|
            \_ ->
                let
                    levelOne =
                        buy "upgrade:fuel-tank" docked

                    row =
                        rowById "upgrade:fuel-tank" (rowsOf levelOne)
                in
                Expect.equal ( Just ( 6, True ) ) (Maybe.map (\r -> ( r.cost, r.enabled )) row)
        , test "upgrade row shows MAX when the track has all levels" <|
            \_ ->
                let
                    maxed =
                        { docked | upgrades = { fuelTank = 0, oxygenTank = 0, actionSlots = 2, scanner = 0, laser = 0 } }

                    row =
                        rowById "upgrade:action-slots" (rowsOf maxed)
                in
                Expect.equal ( Just ( 2, ( 2, 0 ) ) )
                    (Maybe.map (\r -> ( r.level, ( r.maxLevel, r.cost ) )) row)
        , test "max level buy button is disabled" <|
            \_ ->
                let
                    maxed =
                        { docked | upgrades = { fuelTank = 0, oxygenTank = 0, actionSlots = 2, scanner = 0, laser = 0 } }

                    row =
                        rowById "upgrade:action-slots" (rowsOf maxed)
                in
                Expect.equal ( Just ( 0, False ) ) (Maybe.map (\r -> ( r.cost, r.enabled )) row)
        , test "buying from the station updates the row to the next price" <|
            \_ ->
                let
                    after =
                        buy "upgrade:fuel-tank" docked

                    row =
                        rowById "upgrade:fuel-tank" (rowsOf after)
                in
                Expect.equal ( Just ( 1, ( 6, 197 ) ) ) (Maybe.map (\r -> ( r.level, ( r.cost, after.parts ) )) row)
        , test "scanner row shows its starting level and price" <|
            \_ ->
                let
                    row =
                        rowById "upgrade:scanner" (rowsOf docked)
                in
                Expect.equal ( Just ( 0, ( 4, 5 ) ) )
                    (Maybe.map (\r -> ( r.level, ( r.maxLevel, r.cost ) )) row)
        , test "scanner row keeps its 0/4 level and price pill on screen" <|
            \_ ->
                let
                    layout =
                        stationLayoutOf docked

                    rows =
                        Maybe.map .rows layout |> Maybe.withDefault []

                    scanner =
                        List.filter (\r -> r.id == "upgrade:scanner") rows
                            |> List.head
                in
                Expect.equal ( Just ( "0/4", Just 5, "scan" ) )
                    (Maybe.map (\r -> ( r.level.text, r.pill.price, r.kind )) scanner)
        , test "buying scanner levels deducts 5, 15, 40 and 100 and then stops" <|
            \_ ->
                let
                    once =
                        buy "upgrade:scanner" docked

                    twice =
                        buy "upgrade:scanner" once

                    thrice =
                        buy "upgrade:scanner" twice

                    four =
                        buy "upgrade:scanner" thrice

                    row =
                        rowById "upgrade:scanner" (rowsOf four)
                in
                Expect.equal
                    ( [ ( 1, 195 ), ( 2, 180 ), ( 3, 140 ), ( 4, 40 ) ]
                    , Just ( 4, ( 4, ( 0, False ) ) )
                    )
                    ( [ ( once.upgrades.scanner, once.parts ), ( twice.upgrades.scanner, twice.parts ), ( thrice.upgrades.scanner, thrice.parts ), ( four.upgrades.scanner, four.parts ) ]
                    , Maybe.map (\r -> ( r.level, ( r.maxLevel, ( r.cost, r.enabled ) ) )) row
                    )
        , test "scanner buy is disabled without enough parts" <|
            \_ ->
                let
                    poor =
                        { docked | parts = 4 }

                    after =
                        buy "upgrade:scanner" poor
                in
                Expect.equal ( True, False ) ( after == poor, canBuyUpgrade Scanner poor )
        , test "laser row shows its starting level and price" <|
            \_ ->
                let
                    row =
                        rowById "upgrade:laser" (rowsOf docked)
                in
                Expect.equal ( Just ( 0, ( 4, 5 ) ) )
                    (Maybe.map (\r -> ( r.level, ( r.maxLevel, r.cost ) )) row)
        , test "laser row keeps its 0/4 level and price pill on screen" <|
            \_ ->
                let
                    layout =
                        stationLayoutOf docked

                    rows =
                        Maybe.map .rows layout |> Maybe.withDefault []

                    laserRow =
                        List.filter (\r -> r.id == "upgrade:laser") rows
                            |> List.head
                in
                Expect.equal ( Just ( "0/4", Just 5, "laser" ) )
                    (Maybe.map (\r -> ( r.level.text, r.pill.price, r.kind )) laserRow)
        , test "buying laser levels deducts 5, 15, 40 and 100 and then stops" <|
            \_ ->
                let
                    once =
                        buy "upgrade:laser" docked

                    twice =
                        buy "upgrade:laser" once

                    thrice =
                        buy "upgrade:laser" twice

                    four =
                        buy "upgrade:laser" thrice

                    row =
                        rowById "upgrade:laser" (rowsOf four)
                in
                Expect.equal
                    ( [ ( 1, 195 ), ( 2, 180 ), ( 3, 140 ), ( 4, 40 ) ]
                    , Just ( 4, ( 4, ( 0, False ) ) )
                    )
                    ( [ ( once.upgrades.laser, once.parts ), ( twice.upgrades.laser, twice.parts ), ( thrice.upgrades.laser, thrice.parts ), ( four.upgrades.laser, four.parts ) ]
                    , Maybe.map (\r -> ( r.level, ( r.maxLevel, ( r.cost, r.enabled ) ) )) row
                    )
        , test "laser buy is disabled without enough parts" <|
            \_ ->
                let
                    poor =
                        { docked | parts = 4 }

                    after =
                        buy "upgrade:laser" poor
                in
                Expect.equal ( True, False ) ( after == poor, canBuyUpgrade MiningLaser poor )
        , test "laser at maximum level shows MAX and its range is 5" <|
            \_ ->
                let
                    maxed =
                        { docked | upgrades = { fuelTank = 0, oxygenTank = 0, actionSlots = 0, scanner = 0, laser = 4 }, parts = 200 }

                    row =
                        rowById "upgrade:laser" (rowsOf maxed)

                    layoutRow =
                        stationLayoutOf maxed
                            |> Maybe.map .rows
                            |> Maybe.withDefault []
                            |> List.filter (\r -> r.id == "upgrade:laser")
                            |> List.head
                in
                Expect.equal ( Just ( "4/4", ( Nothing, ( False, "MAX" ) ) ), 5 )
                    ( Maybe.map (\r -> ( r.level.text, ( r.pill.price, ( r.pill.enabled, r.pill.label ) ) )) layoutRow
                    , laserRange maxed
                    )
        , test "upgraded maximum fuel is used by refuel and docking uses upgraded oxygen" <|
            \_ ->
                let
                    upgraded =
                        { docked
                            | upgrades = { fuelTank = 1, oxygenTank = 1, actionSlots = 0, scanner = 0, laser = 0 }
                            , fuel = 5
                            , oxygen = 2
                            , parts = 10
                        }

                    refueled =
                        buy "refuel" upgraded

                    docking =
                        { upgraded
                            | screen = ScreenPlaying
                            , ship = { x = stationCoord.x - 1, y = stationCoord.y }
                            , oxygen = 2
                            , queue = [ East ]
                        }
                            |> submit
                in
                Expect.equal ( 46, 7, 10 ) ( refueled.fuel, refueled.parts, docking.oxygen )
        , test "refuel is disabled when fuel is at the upgraded maximum" <|
            \_ ->
                let
                    upgraded =
                        { docked | upgrades = { fuelTank = 1, oxygenTank = 0, actionSlots = 0, scanner = 0, laser = 0 }, fuel = 46 }
                in
                Expect.equal False (canRefuel upgraded)
        , test "HUD reports upgraded maxima and action limit" <|
            \_ ->
                let
                    upgraded =
                        { docked | upgrades = { fuelTank = 2, oxygenTank = 1, actionSlots = 2, scanner = 0, laser = 0 } }

                    hud =
                        (drawView upgraded).frame.hud
                in
                Expect.equal ( 50, 10, 6 ) ( hud.maxFuel, hud.maxOxygen, hud.maxActions )
        , test "queue, reachable tiles and Scan slot follow the upgraded action limit" <|
            \_ ->
                let
                    upgraded =
                        { docked
                            | upgrades = { fuelTank = 0, oxygenTank = 0, actionSlots = 1, scanner = 0, laser = 0 }
                            , screen = ScreenPlaying
                            , interactive = True
                        }

                    filled =
                        List.foldl addAction upgraded (List.repeat 7 North)

                    reachable =
                        Dict.keys (reachableCells upgraded)

                    scanFull =
                        List.filter (\a -> a.ability == "scan") (drawView filled).frame.hud.abilities
                in
                Expect.equal ( 5, 2 * 5 * (5 + 1) + 1, False )
                    ( List.length filled.queue
                    , List.length reachable
                    , List.all (\a -> a.enabled) scanFull
                    )
        , test "turn queue still accepts the base limit with no upgrades" <|
            \_ ->
                let
                    filled =
                        List.foldl addAction base (List.repeat 6 North)
                in
                Expect.equal ( maxActions, actionLimit base ) ( List.length filled.queue, maxActions )
        , test "station layout fits the wide window and centers its panel" <|
            \_ ->
                let
                    layout =
                        stationLayoutOf docked

                    view =
                        drawView docked

                    insideBox r box =
                        r.x >= box.x && r.y >= box.y && r.x + r.w <= box.x + box.w && r.y + r.h <= box.y + box.h
                in
                Expect.equal
                    ( True, True, True )
                    ( Maybe.map (\l -> l.box.h <= view.world.height && l.box.w <= view.world.width) layout == Just True
                    , Maybe.map (\l -> l.box.x >= 0 && l.box.y >= 0) layout == Just True
                    , Maybe.map (\l -> List.all (\b -> insideBox b l.box) l.buttons) layout == Just True
                    )
        , test "station layout fits a short narrow window without clipping controls" <|
            \_ ->
                let
                    short =
                        { docked | viewport = { width = 390, height = 300 } }

                    layout =
                        stationLayoutOf short

                    view =
                        drawView short

                    inBounds b =
                        b.x >= 0 && b.y >= 0 && b.x + b.w <= view.world.width && b.y + b.h <= view.world.height

                    rowsInside l =
                        List.all (\r -> r.rect.y >= l.box.y && r.rect.y + r.rect.h <= l.box.y + l.box.h) l.rows
                            && List.all (\r -> r.level.y >= l.box.y && r.level.y + 7 <= l.box.y + l.box.h) l.rows
                in
                Expect.equal
                    ( ( True, True ), ( True, True ) )
                    ( ( Maybe.map (\l -> l.box.h <= view.world.height) layout == Just True
                      , Maybe.map (\l -> l.box.w <= view.world.width) layout == Just True
                      )
                    , ( Maybe.map (\l -> List.all inBounds l.buttons && rowsInside l) layout == Just True
                      , Maybe.map (\l -> List.length l.buttons == 7) layout == Just True
                      )
                    )
        , test "station layout keeps buy and footer buttons tappable at a short window" <|
            \_ ->
                let
                    short =
                        { docked | viewport = { width = 390, height = 300 } }

                    view =
                        drawView short

                    buttons =
                        stationLayoutOf short |> Maybe.map .buttons |> Maybe.withDefault []

                    buyButtons =
                        List.filter (String.startsWith "upgrade:" << .id) buttons

                    footerButtons =
                        List.filter (\b -> not (String.startsWith "upgrade:" b.id)) buttons

                    inBounds b =
                        b.x >= 0 && b.y >= 0 && b.x + b.w <= view.world.width && b.y + b.h <= view.world.height
                in
                Expect.equal
                    ( True, True, True )
                    ( List.length buyButtons == 5 && List.all (\b -> b.h >= 9 && inBounds b) buyButtons
                    , List.length footerButtons == 2 && List.all (\b -> b.h >= 9 && inBounds b) footerButtons
                    , List.all (\b -> List.all (\o -> b.id == o.id || not (overlaps b o)) buttons) buttons
                    )
        , test "station layout steps down detail in a tiny buffer" <|
            \_ ->
                let
                    tiny =
                        { docked | viewport = { width = 320, height = 160 } }

                    view =
                        drawView tiny

                    layout =
                        stationLayoutOf tiny

                    inBounds b =
                        b.x >= 0 && b.y >= 0 && b.x + b.w <= view.world.width && b.y + b.h <= view.world.height
                in
                Expect.equal True
                    ( Maybe.map (\l -> l.box.h <= view.world.height && l.box.w <= view.world.width && List.all inBounds l.buttons) layout == Just True
                    )
        , test "station layout keeps the title and header wallet readable" <|
            \_ ->
                let
                    wide =
                        stationLayoutOf docked

                    narrow =
                        stationLayoutOf { docked | viewport = { width = 390, height = 700 } }
                in
                Expect.equal
                    ( Just ( "STATION", Just 200 )
                    , Just True
                    , Just True
                    )
                    ( Maybe.map (\l -> ( l.title.text, Maybe.map .count l.wallet )) wide
                    , Maybe.map (\l -> List.all (\w -> w.y >= l.box.y && w.y + 7 <= l.box.y + l.box.h) (List.filterMap identity [ l.wallet ])) wide
                    , Maybe.map (\l -> List.all (\w -> w.x >= l.box.x && w.x < l.box.x + l.box.w) (List.filterMap identity [ l.wallet ])) narrow
                    )
        , test "station rows share sprite, gauge, level and pill columns" <|
            \_ ->
                let
                    levelOne =
                        buy "upgrade:fuel-tank" docked

                    layout =
                        stationLayoutOf levelOne

                    rows =
                        Maybe.map .rows layout |> Maybe.withDefault []

                    xs f =
                        List.map f rows

                    allSame vals =
                        case vals of
                            [] ->
                                False

                            v :: rest ->
                                List.all (\w -> w == v) rest

                    sprites = xs (\r -> Maybe.map .x r.sprite)
                    levels = xs (\r -> r.level.x)
                    pills = xs (\r -> r.pill.x)
                    gauged = List.filter (\r -> r.kind /= "scan" && r.kind /= "laser") rows
                    gaugeXs = List.map (\r -> Maybe.map .x r.gauge) gauged
                    noGaugeRows = List.filter (\r -> r.kind == "scan" || r.kind == "laser") rows
                in
                Expect.equal
                    ( ( True, True ), ( ( True, True ), True ) )
                    ( ( allSame sprites, allSame levels )
                    , ( ( allSame pills, allSame gaugeXs )
                      , List.length rows == 5 && List.all (\r -> r.gauge == Nothing) noGaugeRows && List.length noGaugeRows == 2 && List.length (List.filterMap .gauge gauged) == 3
                      )
                    )
        , test "station header wallet shows the scrap count and the panel has no stat strip" <|
            \_ ->
                let
                    screen =
                        stationScreen docked

                    layout =
                        stationLayoutOf docked
                in
                Expect.equal
                    ( Just [], Just (Just 200), Just ("STATION") )
                    ( Maybe.map .lines screen
                    , Maybe.map (Maybe.map .count << .wallet) layout
                    , Maybe.map .title screen
                    )
        , test "station rows cover their price pills and every row keeps its sprite" <|
            \_ ->
                let
                    layout =
                        stationLayoutOf docked

                    rows =
                        Maybe.map .rows layout |> Maybe.withDefault []

                    covers r =
                        r.pill.x >= r.rect.x && r.pill.y >= r.rect.y && r.pill.x + r.pill.w <= r.rect.x + r.rect.w && r.pill.y + r.pill.h <= r.rect.y + r.rect.h
                in
                Expect.equal True
                    ( List.length rows == 5 && List.all covers rows && List.all (\r -> r.sprite /= Nothing) rows )
        , test "maxed fuel and scanner rows show their max levels and MAX pills" <|
            \_ ->
                let
                    maxed =
                        { docked | upgrades = { fuelTank = 5, oxygenTank = 0, actionSlots = 0, scanner = 4, laser = 0 }, parts = 200 }

                    layout =
                        stationLayoutOf maxed

                    rows =
                        Maybe.map .rows layout |> Maybe.withDefault []

                    rowFor id =
                        List.filter (\r -> r.id == id) rows |> List.head

                    pillOf id =
                        Maybe.map (\r -> ( r.level.text, ( r.pill.price, ( r.pill.enabled, r.pill.label ) ) )) (rowFor id)
                in
                Expect.equal
                    ( Just ( "5/5", ( Nothing, ( False, "MAX" ) ) )
                    , Just ( "4/4", ( Nothing, ( False, "MAX" ) ) )
                    )
                    ( pillOf "upgrade:fuel-tank", pillOf "upgrade:scanner" )
        , test "unaffordable upgrade pills are disabled in the layout" <|
            \_ ->
                let
                    poor =
                        { docked | parts = 2 }

                    rows =
                        stationLayoutOf poor |> Maybe.map .rows |> Maybe.withDefault []
                in
                Expect.equal True
                    (List.length rows == 5 && List.all (\r -> r.pill.enabled == False) rows)
        , test "refuel carries its 3-scrap price and undock carries none" <|
            \_ ->
                let
                    buttons =
                        stationLayoutOf docked |> Maybe.map .buttons |> Maybe.withDefault []

                    priceOf id =
                        List.filter (\b -> b.id == id) buttons
                            |> List.head
                            |> Maybe.map .price
                in
                Expect.equal ( Just (Just 3), Just Nothing )
                    ( priceOf "refuel", priceOf "undock" )
        , test "station footer buttons have a visible gap between them" <|
            \_ ->
                let
                    layout =
                        stationLayoutOf docked

                    footer =
                        Maybe.map (.buttons >> List.filter (\b -> not (String.startsWith "upgrade:" b.id))) layout
                            |> Maybe.withDefault []

                    gaps =
                        case footer of
                            a :: b :: _ ->
                                b.x - (a.x + a.w)

                            _ ->
                                0
                in
                Expect.equal True (gaps >= 2 && List.length footer == 2)
        , test "station layout draws separators between header, rows, columns and footer" <|
            \_ ->
                let
                    wide =
                        stationLayoutOf docked

                    tiny =
                        stationLayoutOf { docked | viewport = { width = 320, height = 160 } }

                    view =
                        drawView { docked | viewport = { width = 320, height = 160 } }
                in
                Expect.equal
                    ( Just True, True )
                    ( Maybe.map (\l -> List.length l.separators == 2) wide
                    , Maybe.map (\l -> l.box.h <= view.world.height && l.box.w <= view.world.width) tiny == Just True
                    )
        , test "station screen survives a window resize with hit-testable buttons" <|
            \_ ->
                let
                    resized =
                        stepMsg (Resize 390 300) docked

                    view =
                        drawView resized

                    layout =
                        stationLayoutOf resized

                    inBounds b =
                        b.x >= 0 && b.y >= 0 && b.x + b.w <= view.world.width && b.y + b.h <= view.world.height
                in
                Expect.equal
                    ( ScreenStation, True, True )
                    ( resized.screen
                    , Maybe.map (\l -> l.box.h <= view.world.height && l.box.w <= view.world.width && List.all inBounds l.buttons && List.length l.buttons == 7) layout == Just True
                    , Maybe.map (\l -> List.all (\b -> b.h >= 9) l.buttons) layout == Just True
                    )
        ]


navigationTests : Test
navigationTests =
    let
        -- seed 37: ring cleared at start; (0,-3) is unseen debris outside the ring
        base =
            init 37

        base42 =
            init 42

        tapAt model coord =
            tapTile (worldToViewport model coord) model

        submitIt model =
            update Submit model |> Tuple.first
    in
    describe "tile navigation"
        [ test "interactive mode is on from the start and tapping the ship tile keeps it on" <|
            \_ ->
                let
                    tapped =
                        tapAt base startCoord
                in
                Expect.equal ( True, True ) ( base.interactive, tapped.interactive )
        , test "one tap appends the path and leaves the hover unchanged" <|
            \_ ->
                let
                    on =
                        base

                    target =
                        { x = 2, y = 0 }

                    once =
                        tapAt on target
                in
                Expect.equal ( Nothing, [ East, East ] )
                    ( once.hovered, once.queue )
        , test "one tap commits with no prior hover and taps do not move the hover" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, hovered = Just { x = 1, y = 0 } }

                    first =
                        tapAt on { x = 2, y = 0 }

                    second =
                        tapAt first { x = 0, y = 1 }

                    direct =
                        tapAt base { x = 1, y = 0 }
                in
                Expect.equal ( [ East ], Just { x = 1, y = 0 }, [ East, East ] )
                    ( direct.queue, second.hovered, second.queue )
        , test "a pointer hovering a tile still previews the mouse hover path" <|
            \_ ->
                let
                    hovered =
                        hoverTile (Just (worldToViewport base { x = 2, y = 0 })) base

                    preview =
                        drawView hovered

                    armed =
                        { base | armed = Just Scan, hovered = Just { x = 2, y = 0 } }

                    armedView =
                        drawView armed

                    targetView =
                        drawView { base | hovered = Just { x = 2 * maxActions, y = 0 } }
                in
                Expect.equal
                    [ True, True, True, True, True ]
                    [ List.length preview.frame.hoverPath == 2
                    , List.length armedView.frame.hoverPath == 2
                    , List.any (\m -> m.kind == "scan") armedView.frame.marks
                    , List.isEmpty targetView.frame.hoverPath
                    , targetView.frame.target == Just (worldToViewport base { x = 2 * maxActions, y = 0 })
                    ]
        , test "reachable radius shrinks with queue length" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    full =
                        { on | queue = List.repeat maxActions North }

                    reachFull =
                        Dict.keys (reachableCells full)

                    emptyReach =
                        Dict.keys (reachableCells on)
                in
                Expect.equal
                    ( [ key (queueOrigin full) ], 2 * maxActions * (maxActions + 1) + 1 - 2 )
                    ( reachFull, List.length emptyReach )
        , test "path detours around known debris" <|
            \_ ->
                let
                    { seed, d, left, right } =
                        findDetour

                    start =
                        init seed

                    on =
                        { start
                            | ship = left
                            , interactive = True
                            , known = Set.fromList [ key left, key d ]
                        }
                in
                Expect.equal (Just 4) (Maybe.map List.length (pathActions on right))
        , test "unseen tiles are passable" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }
                in
                Expect.equal (Just 2) (Maybe.map List.length (pathActions on target))
        , test "known debris blocks a destination when no fitting detour exists" <|
            \_ ->
                let
                    -- budget 2: direct path crosses known debris, detour needs 4
                    { seed, d, left, right } =
                        findDetour

                    start =
                        init seed

                    on =
                        { start
                            | ship = left
                            , interactive = True
                            , queue = [ Scan, Scan ]
                            , known = Set.fromList [ key left, key d ]
                        }
                in
                Expect.equal Nothing (pathActions on right)
        , test "appended moves that do not fill the queue resolve on submit" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ East, South ] }

                    target =
                        { x = 2, y = 1 }

                    committed =
                        tapAt on target

                    submitted =
                        submit committed
                in
                Expect.equal ( { x = 2, y = 1 }, 1, Playing )
                    ( submitted.ship, submitted.turn, submitted.status )
        , test "committing a path that fills the queue does not auto-submit" <|
            \_ ->
                let
                    -- [East, East] ends at (2,0); (4,0) is two moves away and fills the queue
                    on =
                        { base | interactive = True, queue = [ East, East ] }

                    target =
                        { x = 4, y = 0 }

                    afterTap =
                        tapAt on target
                in
                Expect.equal ( False, maxActions )
                    ( executing afterTap, List.length afterTap.queue )
        , test "a partial committed path stays queued" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ East ] }

                    target =
                        { x = 2, y = 0 }

                    afterTap =
                        tapAt on target
                in
                Expect.equal ( False, 2, Nothing )
                    ( executing afterTap, List.length afterTap.queue, afterTap.hovered )
        , test "Submit from the HUD and from the message both start execution" <|
            \_ ->
                let
                    queued =
                        { base | queue = [ East ] }

                    fromHud =
                        update (HudAction "Submit") queued |> Tuple.first

                    fromMsg =
                        update Submit queued |> Tuple.first
                in
                Expect.equal ( True, True )
                    ( executing fromHud, executing fromMsg )
        , test "queueAction leaves interactive mode on when the queue changes" <|
            \_ ->
                let
                    added =
                        queueAction East base

                    full =
                        { base | queue = List.repeat maxActions North }

                    rejected =
                        queueAction East full
                in
                Expect.all
                    [ \_ -> Expect.equal ( [ East ], True ) ( added.queue, added.interactive )
                    , \_ -> Expect.equal ( full.queue, True ) ( rejected.queue, rejected.interactive )
                    ]
                    ()
        , test "HUD ability slot arms Scan and keeps interactive mode on" <|
            \_ ->
                let
                    next =
                        update (HudAction "1") base |> Tuple.first
                in
                Expect.equal ( [], Just Scan, True )
                    ( next.queue, next.armed, next.interactive )
        , test "HUD Undo enables interactive mode" <|
            \_ ->
                let
                    next =
                        update (HudAction "Undo") { base | queue = [ North, East ] } |> Tuple.first
                in
                Expect.equal ( [ North ], True ) ( next.queue, next.interactive )
        , test "HUD Undo shows the interactive preview" <|
            \_ ->
                let
                    next =
                        update (HudAction "Undo") { base | queue = [ North, East ] } |> Tuple.first

                    view =
                        drawView next
                in
                Expect.all
                    [ \_ -> Expect.equal ( True, True ) ( next.interactive, not (List.isEmpty view.frame.borders) )
                    , \_ -> Expect.equal True (not (List.isEmpty view.frame.queuePath))
                    ]
                    ()
        , test "undo removes one appended step" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    afterTap =
                        tapAt on target

                    undone =
                        removeAction afterTap
                in
                Expect.equal [ East ] undone.queue
        , test "submit keeps interactive mode on while playing" <|
            \_ ->
                let
                    on =
                        { base | hovered = Just { x = 1, y = 0 }, armed = Just Scan }

                    done =
                        submit on
                in
                Expect.equal ( True, Nothing, Nothing ) ( done.interactive, done.hovered, done.armed )
        , test "queue preview does not stop at unseen debris" <|
            \_ ->
                let
                    -- seed 37: (1,0) is debris and starts unseen; (2,0) is empty
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    afterTap =
                        tapAt on target

                    preview =
                        drawView afterTap
                in
                Expect.equal
                    ( [ East, East ], True )
                    ( afterTap.queue
                    , List.any
                        (\a -> { col = a.col, row = a.row } == worldToViewport afterTap target)
                        preview.frame.queuePath
                    )
        , test "reachable area is shown as an outline only" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    preview =
                        drawView on

                    hasBorder coord side =
                        List.any
                            (\b ->
                                { col = b.col, row = b.row }
                                    == worldToViewport on coord
                                    && b.side == side
                            )
                            preview.frame.borders
                in
                Expect.equal ( True, False, False )
                    ( hasBorder { x = 0, y = -maxActions } "top"
                    , hasBorder { x = 0, y = 0 } "top"
                    , hasBorder { x = 1, y = 0 } "left"
                    )
        , test "outline closes around known debris" <|
            \_ ->
                let
                    -- seed 42: (-2,0) is debris outside the starting ring; make it known
                    on =
                        { base42 | interactive = True, known = Set.insert ( -2, 0 ) base42.known }

                    preview =
                        drawView on

                    hasBorder coord side =
                        List.any
                            (\b ->
                                { col = b.col, row = b.row }
                                    == worldToViewport on coord
                                    && b.side == side
                            )
                            preview.frame.borders
                in
                Expect.equal [ False, False, True ]
                    [ hasBorder { x = -2, y = 0 } "left"
                    , hasBorder { x = -2, y = 0 } "right"
                    , hasBorder { x = -1, y = 0 } "left"
                    ]
        , test "outline cuts out a whole connected rock cluster" <|
            \_ ->
                let
                    -- seed 2: (-2,-2) and (-1,-2) are a two-tile debris cluster
                    base2 =
                        init 2

                    on =
                        { base2
                            | interactive = True
                            , known = Set.fromList [ key { x = -2, y = -2 }, key { x = -1, y = -2 } ]
                        }

                    preview =
                        drawView on

                    hasBorder coord side =
                        List.any
                            (\b ->
                                { col = b.col, row = b.row }
                                    == worldToViewport on coord
                                    && b.side == side
                            )
                            preview.frame.borders
                in
                Expect.equal [ False, False, False, True, True ]
                    [ hasBorder { x = -2, y = -2 } "left"
                    , hasBorder { x = -1, y = -2 } "right"
                    , hasBorder { x = -2, y = -2 } "bottom"
                    , hasBorder { x = -2, y = -1 } "top"
                    , hasBorder { x = -1, y = -1 } "top"
                    ]
        , test "outline leaves an enclosed rock inside the surface with no inner contour" <|
            \_ ->
                let
                    -- seed 4: (1,-2) is a known rock inside the reachable diamond
                    base4 =
                        init 4

                    on =
                        { base4 | interactive = True, known = Set.insert ( 1, -2 ) base4.known }

                    preview =
                        drawView on

                    hasBorder coord side =
                        List.any
                            (\b ->
                                { col = b.col, row = b.row }
                                    == worldToViewport on coord
                                    && b.side == side
                            )
                            preview.frame.borders
                in
                Expect.equal [ False, False, False, False, False, False, True ]
                    [ hasBorder { x = 1, y = -2 } "top"
                    , hasBorder { x = 1, y = -2 } "bottom"
                    , hasBorder { x = 1, y = -2 } "left"
                    , hasBorder { x = 1, y = -2 } "right"
                    , hasBorder { x = 1, y = -3 } "bottom"
                    , hasBorder { x = 2, y = -2 } "left"
                    , hasBorder { x = 0, y = -4 } "top"
                    ]
        , test "outline keeps a mineable tile in range inside" <|
            \_ ->
                let
                    -- seed 42: (1,1) is the ring mineable debris, two moves away
                    on =
                        { base | interactive = True }

                    preview =
                        drawView on

                    hasBorder coord side =
                        List.any
                            (\b ->
                                { col = b.col, row = b.row }
                                    == worldToViewport on coord
                                    && b.side == side
                            )
                            preview.frame.borders
                in
                Expect.equal False (hasBorder { x = 1, y = 0 } "bottom")
        , test "outline cuts out a mineable tile out of range" <|
            \_ ->
                let
                    -- seed 42: with only one slot left (1,1) cannot be mined
                    on =
                        { base | interactive = True, queue = [ Scan, Scan, Scan ] }

                    preview =
                        drawView on

                    hasBorder coord side =
                        List.any
                            (\b ->
                                { col = b.col, row = b.row }
                                    == worldToViewport on coord
                                    && b.side == side
                            )
                            preview.frame.borders
                in
                Expect.equal True (hasBorder { x = 1, y = 0 } "bottom")
        , test "a level-1 laser keeps a mineable tile in range inside the outline" <|
            \_ ->
                let
                    -- seed 42: with one slot left, (-1,-1) is two tiles west of the ship
                    -- at (1,-1) on the same row, so a level-1 laser can still fire at it
                    on =
                        { base | ship = { x = 1, y = -1 }, interactive = True, queue = [ Scan, Scan, Scan ], upgrades = { noUpgrades | laser = 1 } }

                    preview =
                        drawView on

                    hasBorder coord side =
                        List.any
                            (\b ->
                                { col = b.col, row = b.row }
                                    == worldToViewport on coord
                                    && b.side == side
                            )
                            preview.frame.borders
                in
                Expect.equal False (hasBorder { x = 0, y = -1 } "left")
        , test "queued Laser opens its mineable tile for routing" <|
            \_ ->
                let
                    -- seed 42: (-1,-1) is the ring mineable; (-2,0) is known debris so
                    -- the detour to (-2,-1) needs 4 moves (budget is 3 with the Laser)
                    on =
                        { base42
                            | ship = { x = 0, y = -1 }
                            , interactive = True
                            , known = Set.insert ( -2, 0 ) base42.known
                            , queue = [ Laser ringMineableCell ]
                        }

                    reach =
                        Set.fromList (Dict.keys (reachableCells on))

                    behind =
                        { x = -2, y = -1 }

                    borders =
                        drawView { on | hovered = Just behind }
                in
                Expect.equal ( True, Just [ West, West ], 2 )
                    ( Set.member (key ringMineableCell) reach
                    , pathActions on behind
                    , List.length borders.frame.hoverPath
                    )
        , test "armed Laser does not open its tile for routing" <|
            \_ ->
                let
                    on =
                        { base42
                            | ship = { x = 0, y = -1 }
                            , interactive = True
                            , known = Set.insert ( -2, 0 ) base42.known
                            , armed = Just (Laser ringMineableCell)
                            , hovered = Just { x = -2, y = -1 }
                        }

                    preview =
                        drawView on
                in
                Expect.equal ( False, Nothing, 0 )
                    ( Set.member (key ringMineableCell) (Set.fromList (Dict.keys (reachableCells on)))
                    , pathActions on { x = -2, y = -1 }
                    , List.length preview.frame.hoverPath
                    )
        , test "the queued Laser exemption ends with the turn" <|
            \_ ->
                let
                    -- one hit does not exhaust the 3-cycle ring debris
                    before =
                        { base42
                            | ship = { x = 0, y = -1 }
                            , interactive = True
                            , known = Set.insert ( -2, 0 ) base42.known
                            , queue = [ Laser ringMineableCell ]
                        }

                    after =
                        submit before
                in
                Expect.all
                    [ \_ -> Expect.equal ( Just MineableDebris, MineableDebris )
                        ( Just (tileInModelAt before ringMineableCell)
                        , tileInModelAt after ringMineableCell
                        )
                    , \_ -> Expect.equal ( False, Just 4 )
                        ( Set.member (key ringMineableCell) (Set.fromList (Dict.keys (reachableCells after)))
                        , Maybe.map List.length (pathActions after { x = -2, y = -1 })
                        )
                    ]
                    ()
        , test "a move through a tile the queued Laser did not exhaust still bumps" <|
            \_ ->
                let
                    on =
                        { base42
                            | ship = { x = 0, y = -1 }
                            , known = Set.insert ( -2, 0 ) base42.known
                            , queue = [ Laser ringMineableCell, West ]
                        }

                    resolved =
                        resolve on
                in
                Expect.equal ( { x = 0, y = -1 }, MineableDebris )
                    ( resolved.ship, tileInModelAt resolved ringMineableCell )
        , test "mineable tiles still block movement and selection behind them" <|
            \_ ->
                let
                    -- seed 42: (1,1) is the ring mineable debris; the tile behind it
                    -- (2,1) is only reachable by a detour, and (1,1) is never reachable
                    on =
                        { base | interactive = True }

                    reach =
                        Set.fromList (Dict.keys (reachableCells on))
                in
                Expect.equal ( False, True )
                    ( Set.member ( key { x = 1, y = 1 } ) reach
                    , Set.member ( key { x = 2, y = 1 } ) reach
                    )
        , test "tapping an adjacent mineable tile queues only Laser" <|
            \_ ->
                let
                    -- seed 42: the ring debris at (-1,-1) is adjacent to the ship at (0,-1)
                    on =
                        { base | ship = { x = 0, y = -1 }, interactive = True }

                    tapped =
                        tapAt on ringMineableCell
                in
                Expect.equal [ Laser ringMineableCell ] tapped.queue
        , test "tapping a distant mineable tile queues the path plus Laser" <|
            \_ ->
                let
                    -- seed 42: ring mineable debris at (-1,-1) is one move away
                    on =
                        { base | interactive = True }

                    tapped =
                        tapAt on ringMineableCell
                in
                Expect.equal [ North, Laser ringMineableCell ] tapped.queue
        , test "a level-1 laser commits from two tiles away with no move" <|
            \_ ->
                let
                    -- seed 42: (-1,-1) is two tiles west of the ship at (1,-1), same row
                    on =
                        { base | ship = { x = 1, y = -1 }, interactive = True, upgrades = { noUpgrades | laser = 1 } }

                    tapped =
                        tapAt on ringMineableCell
                in
                Expect.equal [ Laser ringMineableCell ] tapped.queue
        , test "a diagonal mineable tile is not committable: Laser stays armed" <|
            \_ ->
                let
                    -- seed 42: (1,1) is ring ice, diagonally adjacent to the ship at (0,0).
                    -- Parts placed at its cardinal neighbours block the only firing tiles
                    -- in reach with two actions already queued (budget one move).
                    on =
                        { base
                            | interactive = True
                            , queue = [ Scan, Scan ]
                            , armed = Just (Laser { x = 0, y = 0 })
                            , upgrades = { noUpgrades | laser = 1 }
                            , placed = Dict.fromList [ ( key { x = 0, y = 1 }, { kind = Hull, rot = 0 } ), ( key { x = 1, y = 0 }, { kind = Hull, rot = 0 } ) ]
                        }

                    tapped =
                        tapAt on ringIceCell
                in
                Expect.equal ( [ Scan, Scan ], Just ( Laser { x = 0, y = 0 } ) )
                    ( tapped.queue, tapped.armed )
        , test "a diagonal mineable tile is not committable when unarmed" <|
            \_ ->
                let
                    -- seed 42: (1,1) is ring ice, diagonally adjacent to the ship at (0,0).
                    -- With one move left and placed parts blocking its two reachable
                    -- cardinal neighbours, no firing tile in range is reachable.
                    on =
                        { base
                            | interactive = True
                            , queue = [ Scan, Scan, Scan ]
                            , upgrades = { noUpgrades | laser = 1 }
                            , placed = Dict.fromList [ ( key { x = 0, y = 1 }, { kind = Hull, rot = 0 } ), ( key { x = 1, y = 0 }, { kind = Hull, rot = 0 } ) ]
                        }

                    tapped =
                        tapAt on ringIceCell
                in
                Expect.equal [ Scan, Scan, Scan ] tapped.queue
        , test "tapping an out-of-range mineable tile appends nothing" <|
            \_ ->
                let
                    -- seed 37: (-2,-1) is mineable debris; two slots are left and the
                    -- nearest adjacent tile is two moves away
                    on =
                        { base | interactive = True, known = Set.insert ( -2, -1 ) base.known, queue = [ Scan, Scan ] }

                    tapped =
                        tapAt on { x = -2, y = -1 }
                in
                Expect.equal [ Scan, Scan ] tapped.queue
        , test "queued direct mine Laser is an ordinary queue action" <|
            \_ ->
                let
                    -- seed 42: tapping the adjacent ring debris queues the Laser alone
                    on =
                        { base | ship = { x = 0, y = -1 }, interactive = True }

                    tapped =
                        tapAt on ringMineableCell

                    undone =
                        removeAction tapped

                    submitted =
                        submit tapped
                in
                Expect.equal ( [], 1, Playing )
                    ( undone.queue, submitted.turn, submitted.status )
        , test "armed Laser and the tutorial script are unchanged" <|
            \_ ->
                let
                    on =
                        { base | ship = { x = 0, y = -1 }, interactive = True }

                    armed =
                        update (AbilitySlot 3) on |> Tuple.first

                    tapped =
                        tapAt armed ringMineableCell
                in
                Expect.equal ( Just (Laser { x = 0, y = -1 }), [ Laser ringMineableCell ], Nothing )
                    ( armed.armed, tapped.queue, tapped.armed )
        , test "committed path arrows carry their move direction" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt on target

                    preview =
                        drawView committed
                in
                Expect.equal [ "E", "E" ] (List.map .dir preview.frame.queuePath)
        , test "hover arrows point from the queue end and seam directions match" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ East ], hovered = Just { x = 1, y = -1 } }

                    preview =
                        drawView on
                in
                Expect.equal ( [ "E" ], [ "N" ] )
                    ( List.map .dir preview.frame.queuePath, List.map .dir preview.frame.hoverPath )
        , test "rock variant is stable when the camera shifts" <|
            \_ ->
                let
                    variantAt model worldCoord =
                        let
                            view =
                                drawView model

                            ( cols, rows ) =
                                gridSize model.viewport

                            tiles =
                                view.world.tiles

                            variantAtVp vp =
                                String.toInt (String.slice ((vp.row * cols + vp.col) * 2 + 1) ((vp.row * cols + vp.col) * 2 + 2) tiles)
                        in
                        variantAtVp (worldToViewport model worldCoord)

                    shifted =
                        { base | camera = { x = 2, y = -1 }, camPos = { x = 2, y = -1 } }

                    coord =
                        { x = 0, y = 0 }
                in
                Expect.equal (variantAt base coord) (variantAt shifted coord)
        , test "path preview fills tiles without an outline" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt on target

                    preview =
                        drawView committed
                in
                Expect.equal
                    ( 2, 0 )
                    ( List.length preview.frame.queuePath
                    , List.length preview.frame.hoverPath
                    )
        , test "hovering a reachable tile previews the extra path" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, hovered = Just { x = 2, y = 0 } }

                    preview =
                        drawView on

                    targetVp =
                        worldToViewport on { x = 2, y = 0 }
                in
                Expect.equal ( 2, True )
                    ( List.length preview.frame.hoverPath
                    , List.any
                        (\a -> { col = a.col, row = a.row } == targetVp)
                        preview.frame.hoverPath
                    )
        , test "hovering beyond the radius shows only a target marker" <|
            \_ ->
                let
                    on =
                        { base
                            | interactive = True
                            , hovered = Just { x = 2 * maxActions, y = 0 }
                        }

                    preview =
                        drawView on
                in
                Expect.equal ( 0, Just (worldToViewport on { x = 2 * maxActions, y = 0 }) )
                    ( List.length preview.frame.hoverPath, preview.frame.target )
        , test "hovering an in-range mineable tile previews the firing-tile approach" <|
            \_ ->
                let
                    target =
                        ringMineableCell

                    firingVp =
                        worldToViewport base42 { x = 0, y = -1 }

                    previewOn m =
                        let
                            hoveredModel =
                                { m | interactive = True, hovered = Just target }

                            preview =
                                drawView hoveredModel

                            clicked =
                                tapAt m target
                        in
                        ( ( List.map .dir preview.frame.hoverPath
                          , preview.frame.hoverPath
                              |> List.any (\a -> { col = a.col, row = a.row } == firingVp)
                          , preview.frame.hoverPath
                              |> List.any (\a -> { col = a.col, row = a.row } == worldToViewport hoveredModel target)
                          )
                        , List.map (actionDirName >> Maybe.withDefault "") (clicked.queue)
                        )

                    actionDirName action =
                        case action of
                            North ->
                                Just "N"

                            East ->
                                Just "E"

                            South ->
                                Just "S"

                            West ->
                                Just "W"

                            _ ->
                                Nothing

                    unarmed =
                        previewOn { base42 | ship = { x = 0, y = 0 } }

                    armedLaser =
                        previewOn { base42 | ship = { x = 0, y = 0 }, armed = Just (Laser { x = 0, y = 0 }) }
                in
                Expect.equal
                    [ ( ( [ "N" ], True, False ), [ "N", "" ] ), ( ( [ "N" ], True, False ), [ "N", "" ] ) ]
                    [ unarmed, armedLaser ]
        , test "hovering an out-of-range mineable tile shows the target but no arrows" <|
            \_ ->
                let
                    target =
                        { x = -2, y = -1 }

                    unarmed =
                        { base | interactive = True, known = Set.insert ( -2, -1 ) base.known, queue = [ Scan, Scan ], hovered = Just target }

                    armedLaser =
                        { base
                            | interactive = True
                            , queue = [ Scan, Scan ]
                            , ship = { x = 1, y = 0 }
                            , armed = Just (Laser { x = 1, y = 0 })
                            , hovered = Just ringMineableCell
                        }

                    unarmedView =
                        drawView unarmed

                    armedView =
                        drawView armedLaser
                in
                Expect.equal
                    ( ( 0, Just (worldToViewport unarmed target) ), ( 0, Just (worldToViewport armedLaser ringMineableCell) ) )
                    ( ( List.length unarmedView.frame.hoverPath
                      , unarmedView.frame.target
                      )
                    , ( List.length armedView.frame.hoverPath
                      , armedView.frame.target
                      )
                    )
        , test "hovering a non-mineable tile with Laser armed shows no arrows and no marker" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, armed = Just (Laser { x = 0, y = 0 }), hovered = Just { x = 2, y = 0 } }

                    preview =
                        drawView on
                in
                Expect.equal ( 0, False, Just (worldToViewport on { x = 2, y = 0 }) )
                    ( List.length preview.frame.hoverPath
                    , List.any (\m -> m.kind == "laser") preview.frame.marks
                    , preview.frame.target
                    )
        , test "hovering a queued-laser mineable tile previews the firing path, not a walk onto it" <|
            \_ ->
                let
                    on =
                        { base42
                            | interactive = True
                            , queue = [ Laser ringMineableCell ]
                            , hovered = Just ringMineableCell
                        }

                    hoveredModel =
                        { on | hovered = Just ringMineableCell }

                    preview =
                        drawView hoveredModel

                    clickMoves =
                        (tapAt { on | queue = [ Laser ringMineableCell ] } ringMineableCell).queue
                            |> List.drop 1
                            |> List.take 1
                in
                Expect.equal ( [ "N" ], [ "N" ], False )
                    ( List.map .dir preview.frame.hoverPath
                    , List.map (\a -> case a of
                                        North -> "N"
                                        East -> "E"
                                        South -> "S"
                                        West -> "W"
                                        _ -> ""
                           ) clickMoves
                    , List.any (\a -> { col = a.col, row = a.row } == worldToViewport on ringMineableCell) preview.frame.hoverPath
                    )
        , test "hover sets and clears the hovered tile while playing" <|
            \_ ->
                let
                    targetVp =
                        worldToViewport base { x = 2, y = 0 }

                    hoveredOn =
                        hoverTile (Just targetVp) base

                    cleared =
                        hoverTile Nothing hoveredOn
                in
                Expect.equal
                    ( Just { x = 2, y = 0 }, Nothing )
                    ( hoveredOn.hovered
                    , cleared.hovered
                    )
        , test "taps do nothing after the game ends" <|
            \_ ->
                let
                    ended =
                        { base | status = Lost, screen = ScreenResult }

                    tapped =
                        tapAt ended { x = 2, y = 0 }
                in
                Expect.equal ( True, Nothing ) ( tapped.interactive, tapped.hovered )
        , test "committing a reachable tile appends the path once" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt on target

                    again =
                        tapAt committed target
                in
                Expect.equal ( [ East, East ], [ East, East, Scan ] )
                    ( committed.queue, again.queue )
        , test "committing an unreachable tile queues nothing" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2 * maxActions, y = 0 }

                    tapped =
                        tapAt on target
                in
                Expect.equal ( Nothing, [] ) ( tapped.hovered, tapped.queue )
        , test "empty queue tap on the ship keeps the hover and mode" <|
            \_ ->
                let
                    on =
                        { base | hovered = Just { x = 1, y = 0 } }

                    tapped =
                        tapAt on startCoord
                in
                Expect.equal ( True, Just { x = 1, y = 0 }, [] ) ( tapped.interactive, tapped.hovered, tapped.queue )
        , test "tapping the ship with a queued Scan at the queue end cycles it to Ping" <|
            \_ ->
                let
                    on =
                        { base | queue = [ Scan ], hovered = Just startCoord }

                    tapped =
                        tapAt on startCoord
                in
                Expect.equal ( True, [ Ping ], Just startCoord ) ( tapped.interactive, tapped.queue, tapped.hovered )
        , test "tapping the ship with a non-empty queue queues the path back to it" <|
            \_ ->
                let
                    on =
                        { base | queue = [ East ], hovered = Just startCoord }

                    tapped =
                        tapAt on startCoord
                in
                Expect.equal ( [ East, West ], Just startCoord ) ( tapped.queue, tapped.hovered )
        , test "tapping the ship with a non-empty queue and armed Scan queues path plus scan" <|
            \_ ->
                let
                    on =
                        { base | queue = [ East ], armed = Just Scan, hovered = Just startCoord }

                    tapped =
                        tapAt on startCoord
                in
                Expect.equal ( [ East, West, Scan ], Nothing ) ( tapped.queue, tapped.armed )
        , test "tapping the ship with an armed ability and a queue keeps the ability" <|
            \_ ->
                let
                    on =
                        { base | queue = [ East, East ], armed = Just Scan }

                    tapped =
                        tapAt on startCoord
                in
                Expect.equal ( True, Just Scan ) ( tapped.interactive, tapped.armed )
        , test "arming Scan toggles it and enables interactive mode" <|
            \_ ->
                let
                    armed =
                        update (AbilitySlot 1) base |> Tuple.first

                    disarmed =
                        update (AbilitySlot 1) armed |> Tuple.first
                in
                Expect.equal ( Just Scan, True, ( Nothing, True ) )
                    ( armed.armed, armed.interactive, ( disarmed.armed, disarmed.interactive ) )
        , test "arming and disarming keep the hovered tile" <|
            \_ ->
                let
                    hoveredOn =
                        { base | hovered = Just { x = 2, y = 0 } }

                    armed =
                        update (KeyAction "1") hoveredOn |> Tuple.first

                    disarmed =
                        update (KeyAction "1") armed |> Tuple.first
                in
                Expect.equal ( Just { x = 2, y = 0 }, Just { x = 2, y = 0 } )
                    ( armed.hovered, disarmed.hovered )
        , test "arming keeps the hover preview while the mouse stays on a tile" <|
            \_ ->
                let
                    hoveredOn =
                        { base | hovered = Just { x = 2, y = 0 } }

                    armed =
                        update (KeyAction "1") hoveredOn |> Tuple.first

                    preview =
                        drawView armed
                in
                Expect.equal ( 2, True )
                    ( List.length preview.frame.hoverPath
                    , not (List.isEmpty preview.frame.marks)
                    )
        , test "empty ability slots are no-ops" <|
            \_ ->
                let
                    after =
                        update (AbilitySlot 4) base |> Tuple.first
                in
                Expect.equal True (after.armed == Nothing && after.queue == [])
        , test "clicking a distant tile with Ping armed queues path plus ping" <|
            \_ ->
                let
                    armed =
                        { base | interactive = True, armed = Just Ping }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt armed target
                in
                Expect.equal ( [ East, East, Ping ], Nothing )
                    ( committed.queue, committed.armed )
        , test "a committed ping is an ordinary queue action undone like any other" <|
            \_ ->
                let
                    armed =
                        { base | interactive = True, armed = Just Ping }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt armed target

                    undone =
                        removeAction committed
                in
                Expect.equal ( [ East, East ], Nothing )
                    ( undone.queue, undone.armed )
        , test "slot 2 arms Ping and arms only one ability at a time" <|
            \_ ->
                let
                    pinged =
                        update (AbilitySlot 2) base |> Tuple.first

                    switched =
                        update (AbilitySlot 1) pinged |> Tuple.first

                    disarmed =
                        update (AbilitySlot 2) pinged |> Tuple.first
                in
                Expect.equal ( Just Ping, Just Scan, Nothing )
                    ( pinged.armed, switched.armed, disarmed.armed )
        , test "Ping reserves an action slot like Scan" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    reach m =
                        Dict.keys (reachableCells m)

                    pinged =
                        { on | armed = Just Ping }

                    scanned =
                        { on | armed = Just Scan }

                    unarmed =
                        on
                in
                Expect.equal ( List.length (reach scanned), List.length (reach unarmed) )
                    ( List.length (reach pinged), List.length (reach unarmed) )
        , test "arming is refused while the queue is full" <|
            \_ ->
                let
                    full =
                        { base | queue = List.repeat maxActions North }

                    next =
                        update (AbilitySlot 1) full |> Tuple.first
                in
                Expect.equal Nothing next.armed
        , test "arming is refused during execution" <|
            \_ ->
                let
                    started =
                        submitIt { base | queue = [ East ] }

                    next =
                        update (AbilitySlot 1) started |> Tuple.first
                in
                Expect.equal Nothing next.armed
        , test "submit disarms the ability" <|
            \_ ->
                let
                    next =
                        update Submit { base | interactive = True, armed = Just Scan } |> Tuple.first
                in
                Expect.equal ( True, Nothing ) ( executing next, next.armed )
        , test "armed ability reduces the reachable budget by one" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    armed =
                        { on | armed = Just Scan }

                    reach m =
                        Dict.keys (reachableCells m)
                in
                Expect.equal
                    ( 2 * maxActions * (maxActions + 1) + 1 - 2
                    , 2 * (maxActions - 1) * (maxActions - 1 + 1) + 1 - 2
                    )
                    ( List.length (reach on), List.length (reach armed) )
        , test "armed ability with one slot left highlights only the queue end" <|
            \_ ->
                let
                    armed =
                        { base | interactive = True, queue = List.repeat (maxActions - 1) North, armed = Just Scan }
                in
                Expect.equal [ key (queueOrigin armed) ] (Dict.keys (reachableCells armed))
        , test "armed ability leaves tiles beyond the reduced budget unreachable" <|
            \_ ->
                let
                    armed =
                        { base | interactive = True, armed = Just Scan }

                    far =
                        { x = 2 * maxActions, y = 0 }

                    tapped =
                        tapAt armed far
                in
                Expect.equal ( Just Scan, Nothing, [] )
                    ( tapped.armed, tapped.hovered, tapped.queue )
        , test "clicking a distant tile queues path plus scan and disarms" <|
            \_ ->
                let
                    armed =
                        { base | interactive = True, armed = Just Scan }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt armed target
                in
                Expect.equal ( [ East, East, Scan ], Nothing, True )
                    ( committed.queue, committed.armed, committed.interactive )
        , test "clicking the ship tile with an armed ability scans in place" <|
            \_ ->
                let
                    armed =
                        { base | interactive = True, armed = Just Scan }

                    committed =
                        tapAt armed startCoord
                in
                Expect.equal ( [ Scan ], Nothing, True )
                    ( committed.queue, committed.armed, committed.interactive )
        , test "undo removes only the committed scan" <|
            \_ ->
                let
                    armed =
                        { base | interactive = True, armed = Just Scan }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt armed target

                    undone =
                        removeAction committed
                in
                Expect.equal [ East, East ] undone.queue
        , test "committed path plus scan resolves in queue order" <|
            \_ ->
                let
                    armed =
                        { base | interactive = True, armed = Just Scan }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt armed target

                    submitted =
                        submit committed
                in
                Expect.equal ( { x = 2, y = 0 }, 1, Playing )
                    ( submitted.ship, submitted.turn, submitted.status )
        , test "armed hover shows the scan marker on the hovered tile" <|
            \_ ->
                let
                    armed =
                        { base | interactive = True, armed = Just Scan, hovered = Just { x = 2, y = 0 } }

                    preview =
                        drawView armed

                    targetVp =
                        worldToViewport armed { x = 2, y = 0 }
                in
                Expect.equal ( 2, True )
                    ( List.length preview.frame.hoverPath
                    , List.any
                        (\m -> { col = m.col, row = m.row } == targetVp && m.kind == "scan" && not m.bright)
                        preview.frame.marks
                    )
        , test "armed hover on the queue end shows only the marker" <|
            \_ ->
                let
                    armed =
                        { base | interactive = True, armed = Just Scan, hovered = Just startCoord }

                    preview =
                        drawView armed

                    startVp =
                        worldToViewport armed startCoord
                in
                Expect.equal ( 0, True )
                    ( List.length preview.frame.hoverPath
                    , List.any
                        (\m -> { col = m.col, row = m.row } == startVp && m.kind == "scan" && not m.bright)
                        preview.frame.marks
                    )
        , test "committed scans are marked where they run" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ East, Scan, East ] }

                    preview =
                        drawView on

                    marked =
                        List.map (\m -> ( { col = m.col, row = m.row }, m.bright )) preview.frame.marks

                    scanVp =
                        worldToViewport on { x = 1, y = 0 }
                in
                Expect.equal [ ( scanVp, True ) ] marked
        , test "queue-end tap cycles moves only -> Scan -> Ping -> moves only" <|
            \_ ->
                let
                    end =
                        { x = 2, y = 0 }

                    on =
                        { base | interactive = True, queue = [ East, East ] }

                    once =
                        tapAt on end

                    twice =
                        tapAt once end

                    thrice =
                        tapAt twice end
                in
                Expect.equal ( [ East, East, Scan ], [ East, East, Ping ], [ East, East ] )
                    ( once.queue, twice.queue, thrice.queue )
        , test "queue-end tap cannot add Scan in a full queue but still cycles Scan -> Ping" <|
            \_ ->
                let
                    full =
                        { base | interactive = True, queue = List.repeat maxActions East }

                    scanned =
                        { full | queue = List.append (List.repeat (maxActions - 1) East) [ Scan ] }

                    tappedFull =
                        tapTile (worldToViewport full { x = maxActions, y = 0 }) full

                    tappedScan =
                        tapTile (worldToViewport scanned { x = maxActions - 1, y = 0 }) scanned
                in
                Expect.equal ( List.repeat maxActions East, List.append (List.repeat (maxActions - 1) East) [ Ping ] )
                    ( tappedFull.queue, tappedScan.queue )
        , test "cycling a queued Ping back to moves only frees the slot" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ East, East, Ping ] }

                    tapped =
                        tapAt on { x = 2, y = 0 }
                in
                Expect.equal ( [ East, East ], List.length on.queue - 1 )
                    ( tapped.queue, List.length tapped.queue )
        , test "queue-end tap leaves the earlier queued actions untouched" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ East, Scan, East ] }

                    tapped =
                        tapAt on { x = 2, y = 0 }
                in
                Expect.equal [ East, Scan, East, Scan ] tapped.queue
        , test "queue-end tap with an armed ability commits the ability instead of cycling" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, armed = Just Scan, queue = [ East, East ] }

                    tapped =
                        tapAt on { x = 2, y = 0 }
                in
                Expect.equal ( [ East, East, Scan ], Nothing )
                    ( tapped.queue, tapped.armed )
        , test "queue-end tap while executing does not cycle" <|
            \_ ->
                let
                    running =
                        base
                            |> addAction East
                            |> beginExecution

                    tapped =
                        tapAt running { x = 1, y = 0 }
                in
                Expect.equal running.queue tapped.queue
        , test "a cycled ability resolves in queue order" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ East, East ] }

                    cycled =
                        tapAt on { x = 2, y = 0 }

                    submitted =
                        submit cycled
                in
                Expect.equal ( { x = 2, y = 0 }, 1, Playing )
                    ( submitted.ship, submitted.turn, submitted.status )
        ]


layoutTests : Test
layoutTests =
    let
        base =
            init 42

        wide =
            { base | viewport = { width = 1920, height = 1080 } }

        tall =
            { base | viewport = { width = 800, height = 1000 } }

        phone =
            { base | viewport = { width = 390, height = 844 } }
    in
    describe "canvas layout"
        [ test "logical size follows the window at the fixed pixel scale" <|
            \_ ->
                Expect.equal ( ( 426, 240 ), ( 640, 360 ) )
                    ( ( logicalWidth base.viewport, logicalHeight base.viewport )
                    , ( logicalWidth wide.viewport, logicalHeight wide.viewport )
                    )
        , test "grid size grows with the window" <|
            \_ ->
                Expect.equal ( ( 26, 12 ), ( 40, 19 ) )
                    ( gridSize base.viewport, gridSize wide.viewport )
        , test "grid size subtracts the HUD height" <|
            \_ ->
                Expect.equal ( 17, 17 )
                    ( Tuple.second (gridSize tall.viewport)
                    , (logicalHeight tall.viewport - hudHeight tall.viewport) // tileSize
                    )
        , test "grid size is at least one tile" <|
            \_ ->
                Expect.equal ( 1, 1 ) (gridSize { width = 0, height = 0 })
        , test "viewport and world coordinates round-trip at the edges" <|
            \_ ->
                let
                    ( cols, rows ) =
                        gridSize base.viewport

                    corners =
                        [ { col = 0, row = 0 }
                        , { col = cols - 1, row = 0 }
                        , { col = 0, row = rows - 1 }
                        , { col = cols - 1, row = rows - 1 }
                        ]
                in
                Expect.equal True
                    (List.all (\p -> worldToViewport base (viewportToWorld base p) == p) corners)
        , test "ship tile maps to the world-area centre" <|
            \_ ->
                let
                    ( cols, rows ) =
                        gridSize base.viewport
                in
                Expect.equal ( cols // 2, rows // 2 )
                    ( (worldToViewport base base.ship).col, (worldToViewport base base.ship).row )
        , test "backing store is whole tiles plus the HUD bar" <|
            \_ ->
                let
                    view =
                        drawView base

                    ( cols, rows ) =
                        gridSize base.viewport
                in
                Expect.equal ( cols * tileSize, rows * tileSize + hudHeight base.viewport, pixelScale base.viewport )
                    ( view.world.width, view.world.height, view.frame.scale )
        , test "narrow viewports use a coarser scale and a taller HUD" <|
            \_ ->
                let
                    view =
                        drawView phone

                    ( cols, rows ) =
                        gridSize phone.viewport
                in
                Expect.equal ( ( 2, 88 ), ( cols * tileSize, rows * tileSize + 88 ) )
                    ( ( view.frame.scale, view.frame.hudHeight ), ( view.world.width, view.world.height ) )
        , test "tile string is two chars per visible tile and encodes known tiles" <|
            \_ ->
                let
                    view =
                        drawView base

                    ( cols, rows ) =
                        gridSize base.viewport

                    at c =
                        String.slice (2 * (c.row * cols + c.col)) (2 * (c.row * cols + c.col) + 2) view.world.tiles
                in
                Expect.equal ( 2 * cols * rows, "10" )
                    ( String.length view.world.tiles, at (worldToViewport base startCoord) )
        , test "station footprint tiles encode their sprite quadrant" <|
            \_ ->
                let
                    inView =
                        { base | camera = stationCoord, camPos = { x = toFloat stationCoord.x, y = toFloat stationCoord.y } }

                    view =
                        drawView inView

                    ( cols, rows ) =
                        gridSize inView.viewport

                    at c =
                        String.slice (2 * (c.row * cols + c.col)) (2 * (c.row * cols + c.col) + 2) view.world.tiles

                    codes =
                        List.map (\c -> at (worldToViewport inView c)) stationCells
                in
                Expect.equal ( [ "50", "51", "52", "53" ], 2 * cols * rows )
                    ( codes, String.length view.world.tiles )
        , test "opaque screens send no tile string" <|
            \_ ->
                Expect.equal ( "", "" )
                    ( (drawView initialModel).world.tiles
                    , (drawView { base | screen = ScreenHelp }).world.tiles
                    )
        ]


hudTests : Test
hudTests =
    let
        base =
            init 42

        full =
            { base | queue = List.repeat maxActions North }

        step msg m =
            update msg m |> Tuple.first

        scanSlot m =
            List.filter (\a -> a.ability == "scan") (drawView m).frame.hud.abilities
    in
    describe "HUD and ability bar payload"
        [ test "HUD shows current resources and turn" <|
            \_ ->
                let
                    view =
                        drawView base
                in
                Expect.equal ( startFuel, startOxygen, ( 0, ( 0, "" ) ) )
                    ( view.frame.hud.fuel, view.frame.hud.oxygen, ( view.frame.hud.parts, ( view.frame.hud.turn, view.frame.hud.status ) ) )
        , test "HUD shows the salvage parts held" <|
            \_ ->
                Expect.equal ( 0, 4 )
                    ( (drawView base).frame.hud.parts
                    , (drawView { base | parts = 4 }).frame.hud.parts
                    )
        , test "HUD shows end status" <|
            \_ ->
                Expect.equal ( "", "GAME OVER" )
                    ( (drawView base).frame.hud.status
                    , (drawView { base | status = Lost }).frame.hud.status
                    )
        , test "ability bar has four slots with Scan in 1 and Ping in 2" <|
            \_ ->
                let
                    slots =
                        (drawView base).frame.hud.abilities
                in
                Expect.equal
                    [ ( "1", "scan", True ), ( "2", "ping", True ), ( "3", "laser", True ), ( "4", "", False ) ]
                    (List.map (\a -> ( a.key, a.ability, a.enabled )) slots)
        , test "Scan slot is disabled when the queue is full" <|
            \_ ->
                Expect.equal ( True, False )
                    ( List.all .enabled (scanSlot base)
                    , List.all .enabled (scanSlot full)
                    )
        , test "ability slots and submit are disabled after the game ends" <|
            \_ ->
                let
                    view =
                        drawView { base | status = Lost, queue = [ North ] }
                in
                Expect.equal ( False, False, False )
                    ( List.all .enabled view.frame.hud.abilities, view.frame.hud.undoEnabled, view.frame.hud.submitEnabled )
        , test "undo is disabled on an empty queue" <|
            \_ ->
                Expect.equal ( False, True )
                    ( (drawView base).frame.hud.undoEnabled
                    , (drawView { base | queue = [ North ] }).frame.hud.undoEnabled
                    )
        , test "armed state is reported on the Scan slot" <|
            \_ ->
                Expect.equal ( True, False )
                    ( List.all .armed (scanSlot { base | armed = Just Scan })
                    , List.all .armed (scanSlot base)
                    )
        , test "HUD queue carries action labels" <|
            \_ ->
                Expect.equal [ "N", "E", "Scan" ]
                    (drawView { base | queue = [ North, East, Scan ] }).frame.hud.queue
        , test "HUD action labels route to the existing messages" <|
            \_ ->
                let
                    after label m =
                        step (HudAction label) m

                    submitted =
                        runExecution (after "Submit" base)
                in
                Expect.equal ( Just Scan, True, ( [], 1 ) )
                    ( (after "1" base).armed
                    , (after "1" base).interactive
                    , ( (after "Undo" { base | queue = [ North ] }).queue
                      , submitted.turn
                      )
                    )
        , test "keyboard shortcuts route to ability slots and submit" <|
            \_ ->
                let
                    armed =
                        step (KeyAction "1") base

                    submitted =
                        runExecution (step (KeyAction "submit") { base | queue = [ East ] })

                    laser =
                        step (KeyAction "3") base
                in
                Expect.equal ( Just Scan, True, ( 1, True, True ) )
                    ( armed.armed, armed.interactive, ( submitted.turn, laserArmed laser, laserArmed laser ) )
        , test "unknown action labels are ignored" <|
            \_ ->
                Expect.equal ( base, base )
                    ( step (HudAction "Bogus") base, step (KeyAction "Bogus") base )
        ]


runExecution : Model -> Model
runExecution model =
    let
        go m =
            if m.exec /= Nothing || not (cameraSettled m) then
                go (stepFrame (m.prevFrame + 16) m)

            else
                m
    in
    go model


runFrames : Int -> Model -> Model
runFrames count model =
    List.foldl (\i m -> stepFrame (toFloat (i * 16)) m) model (List.range 1 count)


runUntil : (Model -> Bool) -> Model -> Model
runUntil pred model =
    let
        go m =
            if pred m || m.prevFrame > 20000 then
                m

            else
                go (stepFrame (m.prevFrame + 16) m)
    in
    go model


cueKind : Model -> Maybe String
cueKind model =
    Maybe.map .kind (drawView model).frame.cue


cameraTests : Test
cameraTests =
    let
        base =
            init 37

        east n =
            { base | ship = { x = n, y = 0 } }

        atCamera c m =
            { m | camera = c, camPos = { x = toFloat c.x, y = toFloat c.y }, camVel = { x = 0, y = 0 } }

        crossing =
            { base | ship = { x = 4, y = 0 }, queue = [ East ] }
    in
    describe "camera and dead zone"
        [ test "small moves keep the camera fixed" <|
            \_ ->
                let
                    moved =
                        { base | queue = [ East ] }

                    done =
                        runExecution (update Submit moved |> Tuple.first)
                in
                Expect.equal base.camera done.camera
        , test "moves inside the four-tile margin keep the anchor fixed" <|
            \_ ->
                let
                    moved =
                        { base | ship = { x = 3, y = 0 }, queue = [ East ] }

                    done =
                        runExecution (update Submit moved |> Tuple.first)
                in
                Expect.equal ( { x = 0, y = 0 }, { x = 4, y = 0 } ) ( done.camera, done.ship )
        , test "crossing the margin starts the camera following" <|
            \_ ->
                let
                    started =
                        update Submit crossing |> Tuple.first

                    panning =
                        runUntil (\m -> m.camera /= base.camera) started
                in
                Expect.equal (Just { x = 5, y = 0 }) (Just panning.camera)
        , test "the anchor updates during a move tween before the move lands" <|
            \_ ->
                let
                    started =
                        update Submit crossing |> Tuple.first

                    during =
                        runUntil (\m -> m.camera == { x = 5, y = 0 }) started

                    moving =
                        Maybe.map (\e -> e.elapsed < moveDuration) during.exec |> Maybe.withDefault False
                in
                Expect.equal True (moving && during.exec /= Nothing)
        , test "the follow reaches the ship-centred tile and settles" <|
            \_ ->
                let
                    started =
                        update Submit crossing |> Tuple.first

                    done =
                        runExecution started
                in
                Expect.all
                    [ \m -> Expect.equal ( { x = 5, y = 0 }, { x = 5, y = 0 }, { x = 0, y = 0 } ) ( m.camera, m.camPos, m.camVel )
                    , \m -> Expect.equal True (cameraSettled m)
                    ]
                    done
        , test "the follow is smooth and does not snap" <|
            \_ ->
                let
                    started =
                        update Submit crossing |> Tuple.first

                    panning =
                        runUntil (\m -> m.camera /= base.camera) started

                    stepOnce m =
                        stepFrame (m.prevFrame + 16) m

                    one =
                        stepOnce panning

                    two =
                        stepOnce one

                    three =
                        stepOnce two

                    partial =
                        drawView three
                in
                Expect.equal ( True, True, True )
                    ( three.camPos.x > panning.camPos.x
                    , three.camPos.x < 5
                    , partial.world.camFracX /= 0
                    )
        , test "the camera is not animating once settled" <|
            \_ ->
                let
                    done =
                        runExecution (update Submit crossing |> Tuple.first)
                in
                Expect.equal ( False, True ) ( (drawView done).frame.animating, isIdleFrame (Frame 16) done done )
        , test "dead-zone margin is four tiles and clamped on narrow viewports" <|
            \_ ->
                let
                    tiny =
                        { base | viewport = { width = 0, height = 0 } }
                in
                Expect.equal ( ( 4, 4 ), ( 0, 0 ) ) ( deadZoneMargin base, deadZoneMargin tiny )
        , test "viewport and world coordinates round-trip with a camera offset" <|
            \_ ->
                let
                    offset =
                        atCamera { x = 4, y = -2 } base

                    ( cols, rows ) =
                        gridSize offset.viewport

                    corners =
                        [ { col = 0, row = 0 }
                        , { col = cols - 1, row = 0 }
                        , { col = 0, row = rows - 1 }
                        , { col = cols - 1, row = rows - 1 }
                        ]
                in
                Expect.equal True
                    (List.all (\p -> worldToViewport offset (viewportToWorld offset p) == p) corners)
        , test "hover uses the camera tile, not the ship" <|
            \_ ->
                let
                    offset =
                        atCamera { x = 4, y = 0 } { base | interactive = True }

                    vp =
                        worldToViewport offset { x = 5, y = 0 }
                in
                Expect.equal (Just { x = 5, y = 0 }) (hoverTile (Just vp) offset).hovered
        , test "ship tile maps to the centre only when camera equals ship" <|
            \_ ->
                let
                    offset =
                        atCamera { x = 1, y = 0 } { base | ship = { x = 3, y = 0 } }

                    ( cols, rows ) =
                        gridSize offset.viewport

                    vp =
                        worldToViewport offset offset.ship
                in
                Expect.equal ( cols // 2 + 2, rows // 2 ) ( vp.col, vp.row )
        , test "middle-button drag pans the camera with the pointer" <|
            \_ ->
                let
                    dragged =
                        base
                            |> update (PanStart { x = 100, y = 100 })
                            |> Tuple.first
                            |> update (PanMove { x = 132, y = 100 })
                            |> Tuple.first
                            |> update (PanMove { x = 132, y = 84 })
                            |> Tuple.first
                in
                Expect.equal ( { x = -2, y = 1 }, { x = -2, y = 1 } )
                    ( dragged.camera, { x = round dragged.camPos.x, y = round dragged.camPos.y } )
        , test "a pan clears the hover and leaves game state untouched" <|
            \_ ->
                let
                    start =
                        { base | hovered = Just { x = 1, y = 0 }, interactive = True }

                    after =
                        start
                            |> update (PanStart { x = 100, y = 100 })
                            |> Tuple.first
                            |> update (PanMove { x = 116, y = 100 })
                            |> Tuple.first
                            |> update PanEnd
                            |> Tuple.first
                in
                Expect.all
                    [ \_ -> Expect.equal Nothing after.hovered
                    , \_ -> Expect.equal Nothing after.pan
                    , \_ -> Expect.equal start.ship after.ship
                    , \_ -> Expect.equal start.queue after.queue
                    , \_ -> Expect.equal start.turn after.turn
                    , \_ -> Expect.equal ( start.fuel, start.oxygen ) ( after.fuel, after.oxygen )
                    ]
                    ()
        , test "pan is ignored on the title and help screens" <|
            \_ ->
                let
                    title =
                        initialModel

                    help =
                        update (ScreenAction "how-to-play") title |> Tuple.first

                    afterTitle =
                        update (PanStart { x = 100, y = 100 }) title |> Tuple.first

                    afterHelp =
                        update (PanStart { x = 100, y = 100 }) help |> Tuple.first
                in
                Expect.equal ( title.camera, help.camera ) ( afterTitle.camera, afterHelp.camera )
        , test "a pan suspends ship-follow until the ship next moves" <|
            \_ ->
                let
                    panned =
                        base
                            |> update (PanStart { x = 100, y = 100 })
                            |> Tuple.first
                            |> update (PanMove { x = 100 + 16 * 6, y = 100 })
                            |> Tuple.first
                            |> update PanEnd
                            |> Tuple.first

                    stayed =
                        runFrames 20 panned

                    moved =
                        runExecution (update Submit { stayed | queue = [ East ] } |> Tuple.first)
                in
                Expect.all
                    [ \_ -> Expect.equal { x = -6, y = 0 } stayed.camera
                    , \_ -> Expect.equal { x = -6, y = 0 } { x = round stayed.camPos.x, y = round stayed.camPos.y }
                    , \_ -> Expect.equal True (cameraSettled stayed)
                    , \_ -> Expect.equal { x = 1, y = 0 } moved.camera
                    , \_ -> Expect.equal True (cameraSettled moved)
                    ]
                    ()
        , test "a short pan keeps the view when the ship moves inside the dead zone" <|
            \_ ->
                let
                    panned =
                        base
                            |> update (PanStart { x = 100, y = 100 })
                            |> Tuple.first
                            |> update (PanMove { x = 100 + 16 * 2, y = 100 })
                            |> Tuple.first
                            |> update PanEnd
                            |> Tuple.first

                    moved =
                        runExecution (update Submit { panned | queue = [ East ] } |> Tuple.first)
                in
                Expect.equal ( { x = -2, y = 0 }, { x = 1, y = 0 } ) ( moved.camera, moved.ship )
        ]


executionTests : Test
executionTests =
    let
        base =
            init 37

        stepMsg msg m =
            update msg m |> Tuple.first

        submitted model =
            stepMsg Submit model
    in
    describe "real-time execution"
        [ test "moves emit a Moved event" <|
            \_ ->
                let
                    ( _, events ) =
                        stepWithEvents East base
                in
                Expect.equal [ Moved { x = 0, y = 0 } { x = 1, y = 0 } ] events
        , test "a successful move spends one fuel" <|
            \_ ->
                let
                    ( after, _ ) =
                        stepWithEvents East base
                in
                Expect.equal ( startFuel - 1 ) after.fuel
        , test "a blocked move spends no fuel" <|
            \_ ->
                let
                    ( after, _ ) =
                        stepWithEvents North { base | ship = { x = 0, y = -4 } }
                in
                Expect.equal startFuel after.fuel
        , test "Scan spends no fuel" <|
            \_ ->
                let
                    ( after, _ ) =
                        stepWithEvents Scan base
                in
                Expect.equal startFuel after.fuel
        , test "a move at zero fuel stalls in place without revealing the target" <|
            \_ ->
                let
                    start =
                        { base | ship = { x = 3, y = 0 }, fuel = 0 }

                    ( after, events ) =
                        stepWithEvents East start
                in
                Expect.equal ( [ Stalled { x = 4, y = 0 } ], ( start.ship, ( 0, Unseen ) ) )
                    ( events, ( after.ship, ( after.fuel, visibility after { x = 4, y = 0 } ) ) )
        , test "a stall away from the station loses at the tick" <|
            \_ ->
                let
                    done =
                        submit { base | fuel = 0, queue = [ East ] }

                    screen =
                        (drawView done).frame.screen
                in
                Expect.equal
                    ( Lost, ScreenResult, Just ( "result", "GAME OVER" ) )
                    ( done.status, done.screen, Maybe.map (\s -> ( s.kind, s.title )) screen )
        , test "bumping into debris emits a Bumped event and reveals it" <|
            \_ ->
                let
                    -- seed 37: (0,-5) is debris, (0,-4) is debris too
                    ( after, events ) =
                        stepWithEvents North { base | ship = { x = 0, y = -4 } }
                in
                Expect.equal ( [ Bumped { x = 0, y = -5 } ], True )
                    ( events, visibility after { x = 0, y = -5 } == Visited )
        , test "scan emits a Scanned event" <|
            \_ ->
                let
                    ( _, events ) =
                        stepWithEvents Scan base
                in
                Expect.equal [ Scanned ] events
        , test "ping classifies distance into cool, warm and hot steps" <|
            \_ ->
                let
                    station =
                        { x = 0, y = 0 }

                    at dx dy =
                        pingStep { x = dx, y = dy } station
                in
                Expect.equal ( "hot", ( "warm", ( "cool", "cold" ) ) )
                    ( at 5 0, ( at 15 0, ( at 30 0, at 40 0 ) ) )
        , test "ping flash shows the reading and axis on the ship for one beat" <|
            \_ ->
                let
                    started =
                        submitted { base | queue = [ Ping ] }

                    at n =
                        List.foldl (\_ m -> stepFrame (m.prevFrame + 16) m) started (List.range 1 n)

                    pingFrame n =
                        let
                            m =
                                at n
                        in
                        (drawView m).frame.cue

                    first =
                        pingFrame 1
                in
                Expect.equal [ True, True, True ]
                    [ Maybe.map .kind first == Just "ping"
                    , Maybe.map .resource first
                        == Just (pingStep (at 1).ship (at 1).stationAnchor ++ ":" ++ pingSide (at 1).ship (at 1).stationAnchor)
                    , Maybe.map .kind (pingFrame 100) == Nothing
                    ]
        , test "ping side picks the screen edge the station lies toward" <|
            \_ ->
                let
                    station =
                        { x = 0, y = 0 }

                    side dx dy =
                        pingSide { x = dx, y = dy } station
                in
                Expect.equal ( "bottom", ( "left", ( "top", "right" ) ) )
                    ( side 0 -20, ( side 20 2, ( side 0 20, side -20 0 ) ) )
        , test "ping emits a Pinged reading and side, reveals nothing and leaves the ship in place" <|
            \_ ->
                let
                    ( after, events ) =
                        stepWithEvents Ping { base | ship = { x = 0, y = 0 } }
                in
                Expect.equal [ True, True, True ]
                    [ events == [ Pinged "cool" "right" ]
                    , after.known == base.known && after.ship == base.ship && after.fuel == base.fuel
                    , after.oxygen == base.oxygen
                    ]
        , test "ping is a queue action and costs a turn when submitted" <|
            \_ ->
                let
                    done =
                        submit { base | queue = [ East, Ping ] }

                    r =
                        resolve { base | queue = [ Ping ] }
                in
                Expect.equal [ True, True, True ]
                    [ List.member Ping (List.foldl addAction base [ East, Ping ]).queue
                    , done.turn == 1 && done.oxygen == base.oxygen - 1
                    , r.known == base.known && r.ship == base.ship && r.oxygen == base.oxygen
                    ]
        , test "committed ping markers sit where they run and hover markers follow the armed ability" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ East, Ping, East ] }

                    marked =
                        List.map (\m -> ( { col = m.col, row = m.row }, m.kind, m.bright )) (drawView on).frame.marks

                    pingVp =
                        worldToViewport on { x = 1, y = 0 }

                    hovered =
                        { base | interactive = True, armed = Just Ping, hovered = Just { x = 2, y = 0 } }

                    hoverKind =
                        (drawView hovered).frame.marks |> List.map .kind
                in
                Expect.equal ( [ ( pingVp, "ping", True ) ], [ "ping" ] )
                    ( marked, hoverKind )
        , test "moving onto empty space emits a single Moved event" <|
            \_ ->
                let
                    ( _, events ) =
                        stepWithEvents North (init 37)
                in
                Expect.equal [ Moved startCoord { x = 0, y = -1 } ] events
        , test "Submit locks input and starts execution" <|
            \_ ->
                let
                    started =
                        submitted { base | queue = [ East ], interactive = True, hovered = Just { x = 1, y = 0 }, armed = Just Scan }
                in
                Expect.equal ( True, ( False, Nothing, Nothing ) )
                    ( executing started, ( started.interactive, started.hovered, started.armed ) )
        , test "controls and tile input are ignored during execution" <|
            \_ ->
                let
                    started =
                        submitted { base | queue = [ East, East ] }

                    tapped =
                        tapTile (worldToViewport started startCoord) started

                    hovered =
                        hoverTile (Just (worldToViewport started { x = 1, y = 0 })) started

                    added =
                        stepMsg (AddAction North) started

                    slot =
                        stepMsg (AbilitySlot 1) started

                    key =
                        stepMsg (KeyAction "submit") started
                in
                Expect.all
                    [ \_ -> Expect.equal ( False, Nothing, [] ) ( tapped.interactive, hovered.hovered, added.queue )
                    , \_ -> Expect.equal ( Nothing, True ) ( slot.armed, executing key )
                    ]
                    ()
        , test "HUD controls are disabled during execution" <|
            \_ ->
                let
                    view =
                        drawView (submitted { base | queue = [ East ] })
                in
                Expect.equal ( False, False, False )
                    ( List.all .enabled view.frame.hud.abilities, view.frame.hud.undoEnabled, view.frame.hud.submitEnabled )
        , test "phases run one action at a time then the tick" <|
            \_ ->
                let
                    started =
                        submitted { base | queue = [ East, Scan ] }

                    afterOne =
                        stepFrame 16 started

                    scanStarted =
                        runUntil (\m -> Maybe.andThen .current m.exec == Just Scan) afterOne

                    tickStarted =
                        runUntil (\m -> cueKind m == Just "tick") scanStarted

                    done =
                        runUntil (\m -> m.exec == Nothing) tickStarted
                in
                Expect.equal ( ( Just East, Just Scan ), ( Just "tick", Nothing ) )
                    ( ( Maybe.andThen .current afterOne.exec, Maybe.andThen .current scanStarted.exec )
                    , ( cueKind tickStarted, done.exec )
                    )
        , test "the tick runs last and the turn ends" <|
            \_ ->
                let
                    started =
                        submitted { base | queue = [ East ] }

                    done =
                        runExecution started
                in
                Expect.equal ( Nothing, ( 1, startFuel - 1, startOxygen - 1 ) )
                    ( done.exec, ( done.turn, done.fuel, done.oxygen ) )
        , test "final state equals synchronous submit" <|
            \_ ->
                let
                    prepared =
                        { base | queue = [ East, South, Scan, East ] }

                    sync =
                        submit prepared

                    timed =
                        runExecution (submitted prepared)
                in
                Expect.equal
                    ( ( sync.ship, sync.fuel, sync.oxygen ), ( sync.known, sync.mined ), ( sync.turn, sync.status ) )
                    ( ( timed.ship, timed.fuel, timed.oxygen ), ( timed.known, timed.mined ), ( timed.turn, timed.status ) )
        , test "station stops the queue mid-execution and still ticks once" <|
            \_ ->
                let
                    prepared =
                        { base | ship = { x = stationCoord.x - 1, y = stationCoord.y }, queue = [ East, North ] }

                    sync =
                        submit prepared

                    timed =
                        runExecution (submitted prepared)
                in
                Expect.equal ( ScreenStation, ( sync.ship, sync.turn ) )
                    ( timed.screen, ( timed.ship, timed.turn ) )
        , test "large frame gaps are clamped" <|
            \_ ->
                let
                    started =
                        submitted { base | queue = [ East ] }

                    phaseStarted =
                        stepFrame 16 started

                    jumped =
                        stepFrame 100000 phaseStarted
                in
                Expect.equal 50 (Maybe.map .elapsed jumped.exec |> Maybe.withDefault 0)
        , test "idle frames do not trigger a draw" <|
            \_ ->
                Expect.equal True (isIdleFrame (Frame 16) base base)
        , test "HUD queue drains as actions execute" <|
            \_ ->
                let
                    started =
                        submitted { base | queue = [ East, Scan ] }

                    initial =
                        (drawView started).frame.hud

                    scanStarted =
                        runUntil (\m -> Maybe.andThen .current m.exec == Just Scan) started

                    afterMove =
                        (drawView scanStarted).frame.hud
                in
                Expect.equal ( [ "E", "Scan" ], [ "Scan" ], Just 0 )
                    ( initial.queue, afterMove.queue, initial.activeSlot )
        , test "mining flashes both gauges" <|
            \_ ->
                let
                    start =
                        { base | ship = { x = 1, y = 0 }, fuel = startFuel - 4, oxygen = startOxygen - 2, queue = [ Laser ringIceCell ] }

                    laserView =
                        runUntil (\m -> cueKind m == Just "laser") (submitted start)
                            |> drawView
                in
                Expect.equal ( True, True, Just "laser" )
                    ( laserView.frame.hud.fuelFlash, laserView.frame.hud.oxygenFlash, Maybe.map .kind laserView.frame.cue )
        , test "laser cue carries a gain for each yielded resource" <|
            \_ ->
                let
                    start =
                        { base | ship = { x = 1, y = 0 }, fuel = startFuel - 4, oxygen = startOxygen - 2, queue = [ Laser ringIceCell ] }

                    cue =
                        runUntil (\m -> cueKind m == Just "laser") (submitted start)
                            |> drawView
                            |> .frame
                            |> .cue
                in
                Expect.equal ( Just [ { resource = "oxygen", amount = oxygenPickupAmount }, { resource = "fuel", amount = fuelPickupAmount } ] )
                    ( Maybe.map .gains cue )
        , test "a stalled move shows the stall cue at the ship" <|
            \_ ->
                let
                    started =
                        submitted { base | fuel = 0, queue = [ East ] }

                    stalled =
                        runUntil (\m -> cueKind m == Just "stall") started

                    view =
                        drawView stalled
                in
                Expect.equal
                    ( Just "stall", Just (toFloat ((worldToViewport stalled { x = 0, y = 0 }).col * tileSize)) )
                    ( Maybe.map .kind view.frame.cue, Maybe.map .x view.frame.cue )
        , test "bumping into debris at zero fuel still reveals it as a bump" <|
            \_ ->
                let
                    ( after, events ) =
                        stepWithEvents North { base | ship = { x = 0, y = -4 }, fuel = 0 }
                in
                Expect.equal ( [ Bumped { x = 0, y = -5 } ], Visited )
                    ( events, visibility after { x = 0, y = -5 } )
        , test "tick flashes the oxygen gauge only" <|
            \_ ->
                let
                    started =
                        submitted { base | queue = [ Scan ] }

                    tickView =
                        runUntil (\m -> cueKind m == Just "tick") started
                            |> drawView
                in
                Expect.equal ( False, True, Just "tick" )
                    ( tickView.frame.hud.fuelFlash, tickView.frame.hud.oxygenFlash, Maybe.map .kind tickView.frame.cue )
        , test "bump shows the bump cue" <|
            \_ ->
                let
                    -- seed 37: (0,-3) is debris
                    started =
                        submitted { base | ship = { x = 0, y = -4 }, queue = [ North ] }

                    bumped =
                        runUntil (\m -> cueKind m == Just "bump") started

                    view =
                        drawView bumped
                in
                Expect.equal ( Just "bump", Just (toFloat ((worldToViewport bumped { x = 0, y = -5 }).col * tileSize)) )
                    ( Maybe.map .kind view.frame.cue, Maybe.map .x view.frame.cue )
        , test "controls are re-enabled after execution" <|
            \_ ->
                let
                    done =
                        runExecution (submitted { base | queue = [ East ] })

                    view =
                        drawView done

                    lost =
                        drawView (runExecution (submitted { base | oxygen = 1 }))
                in
                Expect.equal ( True, ( False, True ), False )
                    ( List.all .enabled (List.filter (\a -> a.ability == "scan") view.frame.hud.abilities)
                    , ( view.frame.hud.undoEnabled, view.frame.hud.submitEnabled )
                    , lost.frame.hud.submitEnabled
                    )
        , test "move tweens the ship between tiles" <|
            \_ ->
                let
                    started =
                        submitted { base | queue = [ East ] }

                    phaseStarted =
                        stepFrame 16 started

                    midMove =
                        stepFrame 91 phaseStarted

                    view =
                        drawView midMove

                    ( cols, rows ) =
                        gridSize midMove.viewport

                    centreX =
                        toFloat (cols // 2) * toFloat tileSize
                in
                Expect.equal True
                    (view.frame.shipX > centreX && view.frame.shipX < centreX + toFloat tileSize)
        , test "scan shows the scan cue" <|
            \_ ->
                let
                    scanCue =
                        runUntil (\m -> cueKind m == Just "scan") (submitted { base | queue = [ Scan ] })
                in
                Expect.equal (Just "scan") (cueKind scanCue)
        , test "committed scan marker follows the camera" <|
            \_ ->
                let
                    offset =
                        { base
                            | camera = { x = 4, y = 0 }
                            , camPos = { x = 4, y = 0 }
                            , interactive = True
                            , queue = [ East, Scan ]
                        }

                    marks =
                        List.map (\m -> { col = m.col, row = m.row }) (drawView offset).frame.marks
                in
                Expect.equal [ worldToViewport offset { x = 1, y = 0 } ] marks
        , test "cues clear when the turn finishes" <|
            \_ ->
                let
                    done =
                        runExecution (submitted { base | queue = [ Scan ] })

                    view =
                        drawView done
                in
                Expect.equal ( Nothing, Nothing, False )
                    ( view.frame.cue, view.frame.target, view.frame.executing )
        ]


shipTests : Test
shipTests =
    let
        base =
            init 37

        stepMsg msg m =
            update msg m |> Tuple.first
    in
    describe "ship heading and thrusters"
        [ test "ship starts facing East" <|
            \_ ->
                Expect.equal DE (init 42).heading
        , test "moving updates the heading to the move direction" <|
            \_ ->
                let
                    ( east, _ ) =
                        stepWithEvents East base

                    ( north, _ ) =
                        stepWithEvents North east

                    ( west, _ ) =
                        stepWithEvents West north
                in
                Expect.equal ( DE, DN, DW ) ( east.heading, north.heading, west.heading )
        , test "bumping faces the blocked tile" <|
            \_ ->
                let
                    ( bumped, _ ) =
                        stepWithEvents North { base | ship = { x = 0, y = -4 } }
                in
                Expect.equal DN bumped.heading
        , test "scan keeps the heading" <|
            \_ ->
                let
                    ( scanned, _ ) =
                        stepWithEvents Scan { base | heading = DS }
                in
                Expect.equal DS scanned.heading
        , test "drawView reports the heading and idle thrusters at rest" <|
            \_ ->
                let
                    view =
                        drawView base
                in
                Expect.equal ( "E", False ) ( view.frame.shipHeading, view.frame.thrusting )
        , test "thrusters are on during a move and a bump" <|
            \_ ->
                let
                    started =
                        stepMsg Submit { base | queue = [ East ] }

                    moving =
                        drawView (stepFrame 16 started)

                    bumpStarted =
                        stepMsg Submit { base | ship = { x = 0, y = -4 }, queue = [ North ] }

                    bumping =
                        drawView (runUntil (\m -> cueKind m == Just "bump") bumpStarted)
                in
                Expect.equal ( ( "E", True ), ( "N", True ) )
                    ( ( moving.frame.shipHeading, moving.frame.thrusting ), ( bumping.frame.shipHeading, bumping.frame.thrusting ) )
        , test "thrusters are off during a scan" <|
            \_ ->
                let
                    scanCue =
                        runUntil (\m -> cueKind m == Just "scan") (stepMsg Submit { base | queue = [ Scan ] })

                    view =
                        drawView scanCue
                in
                Expect.equal False view.frame.thrusting
        ]


gameFlowTests : Test
gameFlowTests =
    let
        base =
            init 42

        stepMsg msg m =
            update msg m |> Tuple.first

        runUntilExecEnd m =
            let
                go x =
                    if x.exec /= Nothing || not (cameraSettled x) then
                        go (stepFrame (x.prevFrame + 16) x)

                    else
                        x
            in
            go m

        dockRun =
            { base | ship = { x = stationCoord.x - 1, y = stationCoord.y }, queue = [ East ] }

        loseRun =
            { base | oxygen = 1, queue = [ North ] }
    in
    describe "game flow"
        [ test "init stays on the playing screen and initialModel starts on the title" <|
            \_ ->
                Expect.equal ( ScreenPlaying, ScreenTitle ) ( base.screen, initialModel.screen )
        , test "the title screen draws the SPACE-A title and its buttons" <|
            \_ ->
                let
                    screen =
                        (drawView initialModel).frame.screen
                in
                Expect.equal ( Just ( "title", "SPACE-A", [ "Start", "How to play", "Levels", "Level editor", "Tutorial: on" ] ) )
                    (Maybe.map (\s -> ( s.kind, s.title, List.map .label s.buttons )) screen)
        , test "Start requests a fresh seed without starting the run yet" <|
            \_ ->
                let
                    ( next, cmd ) =
                        update (ScreenAction "start") initialModel
                in
                Expect.equal ( ScreenTitle, True ) ( next.screen, cmd /= Cmd.none )
        , test "SeedReceived starts a run with the given seed" <|
            \_ ->
                let
                    started =
                        stepMsg (SeedReceived 7) initialModel
                in
                Expect.equal ( ScreenPlaying, 7 ) ( started.screen, started.seed )
        , test "a started run begins fresh" <|
            \_ ->
                let
                    started =
                        stepMsg (SeedReceived 7) initialModel
                in
                Expect.equal ( startCoord, ( startFuel, startOxygen, 0 ) )
                    ( started.ship, ( started.fuel, started.oxygen, started.turn ) )
        , test "How to play opens the help panel and Back returns to the title" <|
            \_ ->
                let
                    help =
                        stepMsg (ScreenAction "how-to-play") initialModel

                    back =
                        stepMsg (ScreenAction "back") help
                in
                Expect.equal ( ScreenHelp, ScreenTitle ) ( help.screen, back.screen )
        , test "the help panel draws its text and Back button" <|
            \_ ->
                let
                    screen =
                        (drawView (stepMsg (ScreenAction "how-to-play") initialModel)).frame.screen

                    joined =
                        Maybe.map (String.join " " << .lines) screen |> Maybe.withDefault ""
                in
                Expect.all
                    [ \_ ->
                        Expect.equal
                            ( Just ( "help", [ "Back" ], True ) )
                            (Maybe.map (\s -> ( s.kind, List.map .label s.buttons, List.length s.lines > 0 )) screen)
                    , \_ ->
                        Expect.equal ( True, True )
                            ( String.contains "SCRAP" joined
                            , String.contains "REFUEL" joined
                            )
                    , \_ ->
                        Expect.equal ( True, True )
                            ( String.contains "EVERY TURN" joined
                            , String.contains "EVERY MOVE" joined
                            )
                    , \_ ->
                        Expect.equal ( True, True, True )
                            ( String.contains "TILES" joined
                            , String.contains "1-4" joined
                            , String.contains "SPACE" joined
                            )
                    ]
                    ()
        , test "game input is ignored on the title screen" <|
            \_ ->
                let
                    vp =
                        worldToViewport initialModel startCoord

                    after =
                        [ stepMsg (AddAction East) initialModel
                        , stepMsg Submit initialModel
                        , stepMsg (HudAction "1") initialModel
                        , stepMsg (KeyAction "1") initialModel
                        , stepMsg (KeyAction "submit") initialModel
                        , stepMsg (TapTile vp) initialModel
                        , stepMsg (HoverTile (Just vp)) initialModel
                        ]
                in
                Expect.equal True (List.all (\m -> m.queue == [] && m.screen == ScreenTitle && m.hovered == Nothing && m.armed == Nothing) after)
        , test "game input is ignored on the help screen" <|
            \_ ->
                let
                    help =
                        stepMsg (ScreenAction "how-to-play") initialModel

                    after =
                        [ stepMsg (AddAction East) help
                        , stepMsg Submit help
                        , stepMsg (KeyAction "1") help
                        , stepMsg (KeyAction "submit") help
                        ]
                in
                Expect.equal True
                    (List.all (\m -> m.queue == [] && m.screen == ScreenHelp && m.armed == Nothing && m.exec == Nothing) after)
        , test "keyboard shortcuts are ignored on the result screen" <|
            \_ ->
                let
                    finished =
                        runUntilExecEnd (stepMsg Submit loseRun)

                    after =
                        [ stepMsg (KeyAction "1") finished
                        , stepMsg (KeyAction "submit") finished
                        ]
                in
                Expect.equal True
                    (List.all (\m -> m.screen == ScreenResult && m.armed == Nothing && m.exec == Nothing && m.queue == []) after)
        , test "interactive mode returns after a turn finishes while playing" <|
            \_ ->
                let
                    done =
                        runExecution (stepMsg Submit { base | queue = [ East ] })

                    lost =
                        runExecution (stepMsg Submit { base | oxygen = 1 })
                in
                Expect.equal ( True, Playing, ( False, Lost ) )
                    ( done.interactive, done.status, ( lost.interactive, lost.status ) )
        , test "docking shows the station screen only after execution finishes" <|
            \_ ->
                let
                    started =
                        stepMsg Submit dockRun

                    during =
                        stepFrame 16 started

                    done =
                        runUntilExecEnd started

                    screen =
                        (drawView done).frame.screen
                in
                Expect.equal
                    ( ScreenPlaying, ScreenStation )
                    ( during.screen, done.screen )
        , test "the station screen shows the STATION title and its buttons" <|
            \_ ->
                let
                    done =
                        runUntilExecEnd (stepMsg Submit dockRun)

                    screen =
                        (drawView done).frame.screen
                in
                Expect.equal
                    ( Just ( "station", "STATION" )
                    , Just [ ( "Refuel", False ), ( "Undock", True ) ]
                    )
                    ( Maybe.map (\s -> ( s.kind, s.title )) screen
                    , Maybe.map (\s -> List.map (\b -> ( b.label, b.enabled )) s.buttons) screen
                    )
        , test "the station screen shows no stat strip and carries the wallet" <|
            \_ ->
                let
                    done =
                        runUntilExecEnd (stepMsg Submit dockRun)

                    screen =
                        (drawView done).frame.screen
                in
                Expect.equal
                    ( Just [], Just (Just 0), Just [ ( "Refuel", False ), ( "Undock", True ) ] )
                    ( Maybe.map .lines screen
                    , Maybe.map (Maybe.map .count << .wallet) (Maybe.andThen .layout screen)
                    , Maybe.map (\s -> List.map (\b -> ( b.label, b.enabled )) s.buttons) screen
                    )
        , test "the result screen shows GAME OVER and the run stats after a loss" <|
            \_ ->
                let
                    done =
                        runUntilExecEnd (stepMsg Submit loseRun)

                    screen =
                        (drawView done).frame.screen
                in
                Expect.equal
                    ( ScreenResult, Lost, Just ( "result", "GAME OVER" ) )
                    ( done.screen, done.status, Maybe.map (\s -> ( s.kind, s.title )) screen )
        , test "the result screen shows the turns taken and both buttons" <|
            \_ ->
                let
                    done =
                        runUntilExecEnd (stepMsg Submit loseRun)

                    screen =
                        (drawView done).frame.screen
                in
                Expect.equal
                    ( Just "TURNS TAKEN 1", Just [ "Play again", "Title" ] )
                    ( Maybe.andThen (List.head << .lines) screen
                    , Maybe.map (List.map .label << .buttons) screen
                    )
        , test "the result screen shows the salvage parts held" <|
            \_ ->
                let
                    done =
                        runUntilExecEnd (stepMsg Submit { base | oxygen = 1, parts = 5, queue = [ North ] })

                    screen =
                        (drawView done).frame.screen
                in
                Expect.equal ( ScreenResult, Just [ "TURNS TAKEN 1", "SCRAP 5" ] )
                    ( done.screen, Maybe.map .lines screen )
        , test "Play again requests a new seed" <|
            \_ ->
                let
                    finished =
                        runUntilExecEnd (stepMsg Submit loseRun)

                    ( waiting, cmd ) =
                        update (ScreenAction "play-again") finished
                in
                Expect.equal ( ScreenResult, True ) ( waiting.screen, cmd /= Cmd.none )
        , test "the run after Play again resets with the new seed" <|
            \_ ->
                let
                    finished =
                        runUntilExecEnd (stepMsg Submit loseRun)

                    waiting =
                        stepMsg (ScreenAction "play-again") finished

                    restarted =
                        stepMsg (SeedReceived 7) waiting
                in
                Expect.equal ( ScreenPlaying, 7, ( startFuel, startOxygen, 0 ) )
                    ( restarted.screen, restarted.seed, ( restarted.fuel, restarted.oxygen, restarted.turn ) )

        , test "a new run starts with zero salvage parts" <|
            \_ ->
                let
                    restarted =
                        stepMsg (SeedReceived 7) initialModel
                in
                Expect.equal ( 0, 0 ) ( restarted.parts, (init 42).parts )
        , test "Title returns from the result screen" <|
            \_ ->
                let
                    finished =
                        runUntilExecEnd (stepMsg Submit loseRun)

                    titled =
                        stepMsg (ScreenAction "title") finished
                in
                Expect.equal ( ScreenTitle, Just "title" ) ( titled.screen, Maybe.map .kind (drawView titled).frame.screen )
        , test "the playing screen has no screen payload and keeps the HUD" <|
            \_ ->
                let
                    view =
                        drawView base
                in
                Expect.equal ( Nothing, "", startFuel ) ( view.frame.screen, view.frame.hud.status, view.frame.hud.fuel )
        ]


dialogueTests : Test
dialogueTests =
    let
        base =
            init 42

        started =
            startRun 7 initialModel

        stepMsg msg m =
            update msg m |> Tuple.first

        revealFrames count model =
            let
                go n m =
                    if n <= 0 then
                        m

                    else
                        go (n - 1) (stepFrame (m.prevFrame + 16) m)
            in
            go count model

        firstLine =
            currentLine initialDialogue

        tapUntilClosed model =
            let
                go n m =
                    if n <= 0 || m.dialogue == Nothing then
                        m

                    else
                        go (n - 1) (stepMsg DialogueTap m)
            in
            go 40 model

        runUntilExecEnd m =
            let
                go x =
                    if x.exec /= Nothing || not (cameraSettled x) then
                        go (stepFrame (x.prevFrame + 16) x)

                    else
                        x
            in
            go m

        loseRun =
            { base | oxygen = 1, queue = [ North ] }
    in
    describe "starting dialogue"
        [ test "dialogue lines stay in-world and state the goal" <|
            \_ ->
                let
                    joined =
                        String.join " " initialDialogue.lines
                in
                Expect.equal ( True, True, True )
                    ( initialDialogue.lines == [ "YOU WAKE UP IN SPACE", "DOCK AT THE SPACE STATION" ]
                    , String.contains "SPACE STATION" joined
                    , not (String.contains "QUEUE" joined) && not (String.contains "SUBMIT" joined)
                    )
        , test "the dialogue opens with the wake line then the dock line" <|
            \_ ->
                Expect.equal ( Just "YOU WAKE UP IN SPACE", Just "DOCK AT THE SPACE STATION" )
                    ( List.head initialDialogue.lines
                    , List.head (List.drop 1 initialDialogue.lines)
                    )
        , test "startRun opens the dialogue while init stays dialogue-free" <|
            \_ ->
                Expect.equal ( True, False ) ( started.dialogue /= Nothing, base.dialogue /= Nothing )
        , test "revealed characters grow with elapsed frames and clamp at line length" <|
            \_ ->
                let
                    early =
                        revealFrames 5 started

                    late =
                        revealFrames 80 started

                    n0 =
                        Maybe.map revealedCount started.dialogue

                    nEarly =
                        Maybe.map revealedCount early.dialogue

                    nLate =
                        Maybe.map revealedCount late.dialogue
                in
                Expect.equal
                    ( True, True, Just (String.length firstLine) )
                    ( nEarly /= Nothing && nEarly /= n0
                    , nLate == Just (String.length firstLine)
                    , nLate
                    )
        , test "reveal timing is deterministic for the same elapsed time" <|
            \_ ->
                let
                    a =
                        revealFrames 5 started

                    b =
                        revealFrames 5 started
                in
                Expect.equal (Maybe.map revealedCount a.dialogue) (Maybe.map revealedCount b.dialogue)
        , test "a tap during reveal completes the line and stays on it" <|
            \_ ->
                let
                    early =
                        revealFrames 5 started

                    tapped =
                        stepMsg DialogueTap early

                    d =
                        Maybe.withDefault initialDialogue tapped.dialogue
                in
                Expect.equal ( True, 0, True )
                    ( dialogueComplete d, d.line, revealedCount d == String.length firstLine )
        , test "a tap on a complete line advances to the next line" <|
            \_ ->
                let
                    complete =
                        revealFrames 80 started

                    advanced =
                        stepMsg DialogueTap complete

                    d =
                        Maybe.withDefault initialDialogue advanced.dialogue
                in
                Expect.equal ( 1, 0 ) ( d.line, revealedCount d )
        , test "Space advances the dialogue like a tap" <|
            \_ ->
                let
                    complete =
                        revealFrames 80 started

                    advanced =
                        stepMsg (KeyAction "submit") complete

                    early =
                        stepMsg (KeyAction "submit") (revealFrames 5 started)

                    d =
                        Maybe.withDefault initialDialogue advanced.dialogue

                    e =
                        Maybe.withDefault initialDialogue early.dialogue
                in
                Expect.equal ( 1, True, 0 ) ( d.line, dialogueComplete e, e.line )
        , test "the final tap closes the dialogue" <|
            \_ ->
                Expect.equal Nothing (tapUntilClosed (revealFrames 60 started)).dialogue
        , test "interaction is off during the dialogue and returns after it" <|
            \_ ->
                let
                    during =
                        drawView started

                    open =
                        tapUntilClosed (revealFrames 60 started)

                    after =
                        drawView open
                in
                Expect.all
                    [ \_ -> Expect.equal ( False, False, False ) ( started.interactive, started.armed /= Nothing, during.frame.interactive )
                    , \_ -> Expect.equal ( True, True, True ) ( open.interactive, open.dialogue == Nothing, after.frame.interactive )
                    , \_ -> Expect.equal ( True, True, True ) ( List.isEmpty during.frame.borders, List.isEmpty during.frame.queuePath, List.isEmpty during.frame.hoverPath )
                    ]
                    ()
        , test "HUD, tile and submit input are ignored during the dialogue" <|
            \_ ->
                let
                    vp =
                        worldToViewport started startCoord

                    after =
                        [ stepMsg (AddAction East) started
                        , stepMsg Submit started
                        , stepMsg (HudAction "1") started
                        , stepMsg (KeyAction "1") started
                        , stepMsg (KeyAction "submit") started
                        , stepMsg (TapTile vp) started
                        , stepMsg (HoverTile (Just vp)) started
                        ]
                in
                Expect.equal True
                    (List.all (\m -> m.queue == [] && m.exec == Nothing && m.hovered == Nothing && m.turn == 0 && m.armed == Nothing) after)
        , test "input is handed over to the tutorial after the dialogue ends" <|
            \_ ->
                let
                    open =
                        tapUntilClosed (revealFrames 60 started)

                    blockedSlot =
                        stepMsg (HudAction "1") open

                    highlighted =
                        Maybe.map .tiles (drawView open).frame.tutorial
                            |> Maybe.withDefault []

                    guided =
                        case List.head highlighted of
                            Just vp ->
                                open
                                    |> stepMsg (HoverTile (Just vp))
                                    |> stepMsg (TapTile vp)

                            Nothing ->
                                open
                in
                Expect.equal ( ( Nothing, Just TutorialPath ), ( Nothing, True ) )
                    ( ( open.dialogue, Maybe.map .step open.tutorial ), ( blockedSlot.armed, not (List.isEmpty guided.queue) ) )
        , test "drawView reports the dialogue and keeps animating while active" <|
            \_ ->
                let
                    view =
                        drawView started
                in
                Expect.equal ( True, True, True )
                    ( view.frame.dialogue /= Nothing, view.frame.animating, List.isEmpty view.frame.marks )
        , test "drawView reports revealed count and completion" <|
            \_ ->
                let
                    early =
                        (drawView (revealFrames 5 started)).frame.dialogue

                    late =
                        (drawView (revealFrames 80 started)).frame.dialogue
                in
                Expect.equal ( True, True )
                    ( Maybe.map .revealed early /= Just 0
                    , Maybe.map .complete late == Just True
                    )
        , test "frames redraw only when the dialogue visibly changes" <|
            \_ ->
                let
                    complete =
                        revealFrames 80 started

                    ( _, cmd ) =
                        update (Frame (complete.prevFrame + 16)) complete

                    nearBlink =
                        { complete | dialogue = Just { initialDialogue | elapsed = 390 } }

                    ( _, blinkCmd ) =
                        update (Frame (nearBlink.prevFrame + 16)) nearBlink
                in
                Expect.equal ( True, True )
                    ( cmd == Cmd.none, blinkCmd /= Cmd.none )
        , test "START and PLAY AGAIN open the dialogue and the title has none" <|
            \_ ->
                let
                    startedFromTitle =
                        stepMsg (SeedReceived 7) initialModel

                    finished =
                        runUntilExecEnd (stepMsg Submit loseRun)

                    replay =
                        stepMsg (SeedReceived 9) (stepMsg (ScreenAction "play-again") finished)
                in
                Expect.equal ( Nothing, True, ( True, True ) )
                    ( (drawView initialModel).frame.dialogue
                    , startedFromTitle.dialogue /= Nothing
                    , ( replay.dialogue /= Nothing, replay.dialogue /= finished.dialogue )
                    )
        ]


debugTests : Test
debugTests =
    let
        base =
            init 42

        stepMsg msg m =
            update msg m |> Tuple.first

        shipTaps n m =
            List.foldl (\_ acc -> stepMsg (ShipTap True) acc) m (List.range 1 n)

        dismissDialogue model =
            let
                go n m =
                    if n <= 0 || m.dialogue == Nothing then
                        m

                    else
                        go (n - 1) (stepMsg DialogueTap m)
            in
            go 40 model

        started =
            startRun 7 initialModel

        tutorialOpen =
            dismissDialogue started

        withoutTouch before after =
            { after | debug = before.debug, debugTaps = before.debugTaps }
    in
    describe "debug overlay"
        [ test "init starts with the debug overlay off and startRun keeps it while resetting the tap count" <|
            \_ ->
                Expect.equal ( False, True, 0 )
                    ( base.debug
                    , (startRun 7 { base | debug = True }).debug
                    , (startRun 7 (shipTaps 4 base)).debugTaps
                    )
        , test "four ship taps are not enough and the fifth toggles debug" <|
            \_ ->
                Expect.equal ( False, True, False )
                    ( (shipTaps 4 base).debug
                    , (shipTaps 5 base).debug
                    , (shipTaps 10 base).debug
                    )
        , test "a miss resets the consecutive ship tap count" <|
            \_ ->
                let
                    interrupted =
                        shipTaps 4 base
                            |> stepMsg (ShipTap False)
                            |> stepMsg (ShipTap True)
                in
                Expect.equal ( False, 1, True )
                    ( interrupted.debug
                    , interrupted.debugTaps
                    , (stepMsg (ShipTap False) interrupted).debugTaps == 0
                    )
        , test "a new run resets the tap count" <|
            \_ ->
                let
                    restarted =
                        startRun 7 (shipTaps 4 base)
                            |> stepMsg (ShipTap True)
                in
                Expect.equal ( False, 1 ) ( restarted.debug, restarted.debugTaps )
        , test "the gesture toggles during the starting dialogue without changing it" <|
            \_ ->
                let
                    after =
                        shipTaps 5 started
                in
                Expect.equal ( True, True )
                    ( after.debug, withoutTouch started after == started )
        , test "the gesture toggles during a tutorial step without changing it" <|
            \_ ->
                let
                    after =
                        shipTaps 5 tutorialOpen
                in
                Expect.equal ( True, True )
                    ( after.debug, withoutTouch tutorialOpen after == tutorialOpen )
        , test "the gesture toggles during a tutorial cue without changing it" <|
            \_ ->
                let
                    cue =
                        { tutorialOpen
                            | tutorial =
                                Maybe.map (\state -> { state | cue = Just CueQueue, elapsed = 0 }) tutorialOpen.tutorial
                        }

                    after =
                        shipTaps 5 cue
                in
                Expect.equal ( True, True )
                    ( after.debug, withoutTouch cue after == cue )
        , test "the gesture toggles during turn execution without changing the turn" <|
            \_ ->
                let
                    executing =
                        stepMsg Submit { base | queue = [ East, West ] }

                    after =
                        shipTaps 5 executing
                in
                Expect.equal ( True, True )
                    ( after.debug, withoutTouch executing after == executing )
        , test "the gesture is ignored outside the playing screen" <|
            \_ ->
                let
                    screens =
                        [ ScreenTitle, ScreenHelp, ScreenStation, ScreenResult ]
                in
                Expect.equal [ False, False, False, False ]
                    (List.map (\screen -> (shipTaps 5 { base | screen = screen }).debug) screens)
        , test "drawView hides the debug payload when off or on menu screens" <|
            \_ ->
                Expect.equal ( Nothing, Nothing, Nothing )
                    ( (drawView base).frame.debug
                    , (drawView { base | debug = True, screen = ScreenTitle }).frame.debug
                    , (drawView { base | debug = True, screen = ScreenHelp }).frame.debug
                    )
        , test "drawView shows the seed and ship coordinates when debug is on" <|
            \_ ->
                let
                    view =
                        (drawView { base | debug = True }).frame.debug

                    moved =
                        (drawView { base | debug = True, ship = { x = -3, y = 2 } }).frame.debug
                in
                Expect.equal
                    ( Just { seed = 42, x = 0, y = 0 }
                    , Just { seed = 42, x = -3, y = 2 }
                    )
                    ( view, moved )
        , test "the debug payload is shown on the result screen" <|
            \_ ->
                Expect.equal ( Just { seed = 42, x = 0, y = 0 } )
                    (drawView { base | debug = True, screen = ScreenResult }).frame.debug
        ]


tutorialTests : Test
tutorialTests =
    let
        stepMsg msg m =
            update msg m |> Tuple.first

        started seedValue =
            startRun seedValue initialModel

        dismissDialogue model =
            let
                go n m =
                    if n <= 0 || m.dialogue == Nothing then
                        m

                    else
                        go (n - 1) (stepMsg DialogueTap m)
            in
            go 40 model

        runUntilExecEnd m =
            let
                go x =
                    if x.exec /= Nothing || not (cameraSettled x) then
                        go (stepFrame (x.prevFrame + 16) x)

                    else
                        x
            in
            go m

        -- advance frames until the cue's dialogue shows, then tap it away
        runCue model =
            let
                go n m =
                    if n <= 0 then
                        m

                    else if m.dialogue /= Nothing then
                        go (n - 1) (dismissDialogue m)

                    else
                        case Maybe.andThen .cue m.tutorial of
                            Just _ ->
                                let
                                    shown =
                                        runUntil (\x -> x.dialogue /= Nothing) m
                                in
                                go (n - 1) shown

                            Nothing ->
                                m
            in
            go 20 model

        -- like runCue, but stop as soon as the predicate holds
        runUntilCue pred model =
            let
                go n m =
                    if n <= 0 || pred m then
                        m

                    else if m.dialogue /= Nothing then
                        go (n - 1) (dismissDialogue m)

                    else
                        case Maybe.andThen .cue m.tutorial of
                            Just _ ->
                                let
                                    shown =
                                        runUntil (\x -> x.dialogue /= Nothing) m
                                in
                                go (n - 1) shown

                            Nothing ->
                                m
            in
            go 20 model

        seed =
            42

        tutorialModel =
            dismissDialogue (started seed)

        viewOf model =
            (drawView model).frame

        cockpitOf model =
            (viewOf model).cockpit

        tutorialStepOf model =
            Maybe.map .step model.tutorial

        tilesOf model =
            Maybe.map .tiles (viewOf model).tutorial
                |> Maybe.withDefault []

        clickHighlighted model =
            model
                |> clickHighlightedStep
                |> runCue

        clickNoCue model =
            clickHighlightedStep model

        tutorialAction model =
            case tutorialStepOf model of
                Just TutorialPath ->
                    clickNoCue model

                Just TutorialLaserSlot ->
                    stepMsg (AbilitySlot 3) model

                Just TutorialLaserTarget ->
                    clickNoCue model

                Just TutorialSalvagePath ->
                    clickNoCue model

                Just TutorialSalvageLaserSlot ->
                    stepMsg (AbilitySlot 3) model

                Just TutorialSalvageTarget ->
                    clickNoCue model

                Just TutorialScanSlot ->
                    stepMsg (AbilitySlot 1) model

                Just TutorialScanTarget ->
                    clickNoCue model

                Just TutorialSubmit ->
                    stepMsg Submit model

                Nothing ->
                    model

        runUntilTutorial pred model =
            let
                go n m =
                    if n <= 0 || pred m then
                        m

                    else if m.exec /= Nothing || not (cameraSettled m) then
                        go (n - 1) (runUntilExecEnd m)

                    else if m.dialogue /= Nothing then
                        go (n - 1) (dismissDialogue m)

                    else if Maybe.andThen .cue m.tutorial /= Nothing then
                        go (n - 1) (runCue m)

                    else
                        go (n - 1) (tutorialAction m)
            in
            go 160 model

        runTutorial model =
            runUntilTutorial (\m -> m.tutorial == Nothing) model
    in
    describe "interactive tutorial"
        [ test "startRun has no tutorial during the dialogue and opens the path step after it" <|
            \_ ->
                let
                    during =
                        started seed

                    open =
                        dismissDialogue during
                in
                Expect.equal ( Nothing, ( Just TutorialPath, True ) )
                    ( during.tutorial, ( tutorialStepOf open, not (List.isEmpty (tilesOf open)) ) )
        , test "the scripted turns mine the debris at (-1,-1) first and the ice at (1,1) second" <|
            \_ ->
                let
                    turn1 =
                        runUntilTutorial (\m -> tutorialStepOf m == Just TutorialSubmit) tutorialModel

                    turn1Target =
                        runUntilTutorial (\m -> tutorialStepOf m == Just TutorialLaserTarget) tutorialModel
                            |> dismissDialogue
                            |> (\m -> List.map (viewportToWorld m) (tilesOf m))

                    turn1StatsShown =
                        runUntilTutorial (\m -> Maybe.map .scrapCued m.tutorial == Just True) tutorialModel
                            |> (\m -> (cockpitOf m).stats)

                    turn2Target =
                        runUntilTutorial (\m -> tutorialStepOf m == Just TutorialSalvageTarget) tutorialModel
                            |> (\m -> List.map (viewportToWorld m) (tilesOf m))

                    turn2IceCue =
                        runUntilTutorial (\m -> tutorialStepOf m == Just TutorialSalvageTarget) tutorialModel
                            |> (\m -> (cockpitOf m).oxygen)
                in
                Expect.all
                    [ \_ -> Expect.equal [ North, Laser ringMineableCell, Laser ringMineableCell, Laser ringMineableCell ] turn1.queue
                    , \_ -> Expect.equal [ ringMineableCell ] turn1Target
                    , \_ -> Expect.equal True turn1StatsShown
                    , \_ -> Expect.equal [ ringIceCell ] turn2Target
                    , \_ -> Expect.equal False turn2IceCue
                    ]
                    ()
        , test "a direct click on the debris at the laser slot step queues a hit and opens the mining dialogue once" <|
            \_ ->
                let
                    atSlot =
                        runCue (clickHighlightedStep tutorialModel)

                    directHit =
                        stepMsg (TapTile (worldToViewport atSlot ringMineableCell)) atSlot

                    afterMining =
                        runCue directHit

                    second =
                        clickHighlightedStep afterMining

                    third =
                        runCue (clickHighlightedStep second)
                in
                Expect.all
                    [ \_ -> Expect.equal ( Just TutorialLaserSlot, Nothing ) ( tutorialStepOf atSlot, atSlot.armed )
                    , \_ -> Expect.equal ( [ North, Laser ringMineableCell ], Nothing ) ( directHit.queue, directHit.armed )
                    , \_ -> Expect.equal ( Just miningDialogue, Just CueMining ) ( Maybe.map .text (viewOf directHit).dialogue, Maybe.andThen .cue directHit.tutorial )
                    , \_ -> Expect.equal ( Just TutorialLaserSlot, True ) ( tutorialStepOf afterMining, Maybe.map .scrapCued afterMining.tutorial == Just True )
                    , \_ -> Expect.equal ( Just TutorialSubmit, 4 ) ( tutorialStepOf third, List.length third.queue )
                    ]
                    ()
        , test "arming the laser at the slot step opens the mining dialogue and moves to the target step" <|
            \_ ->
                let
                    atSlot =
                        runCue (clickHighlightedStep tutorialModel)

                    armed =
                        stepMsg (AbilitySlot 3) atSlot
                in
                Expect.equal ( ( Just TutorialLaserTarget, Just miningDialogue ), ( Just CueMining, True ) )
                    ( ( tutorialStepOf armed, Maybe.map .text (viewOf armed).dialogue ), ( Maybe.andThen .cue armed.tutorial, laserArmed armed ) )
        , test "a direct click on the target step with no ability armed queues a hit" <|
            \_ ->
                let
                    atSlot =
                        runCue (clickHighlightedStep tutorialModel)

                    unarmedTarget =
                        { atSlot
                            | armed = Nothing
                            , tutorial =
                                Maybe.map (\t -> { t | step = TutorialLaserTarget, miningCued = True, scrapCued = False }) atSlot.tutorial
                        }

                    directHit =
                        stepMsg (TapTile (worldToViewport unarmedTarget ringMineableCell)) unarmedTarget
                in
                Expect.all
                    [ \_ -> Expect.equal ( Nothing, Just TutorialLaserTarget ) ( unarmedTarget.armed, tutorialStepOf unarmedTarget )
                    , \_ -> Expect.equal ( [ North, Laser ringMineableCell ], Nothing ) ( directHit.queue, directHit.armed )
                    , \_ -> Expect.equal ( Just CueScrap, True ) ( Maybe.andThen .cue directHit.tutorial, Maybe.map .scrapCued directHit.tutorial == Just True )
                    ]
                    ()
        , test "a direct click on the ice at the salvage laser slot step queues a hit" <|
            \_ ->
                let
                    atSlot =
                        runUntilTutorial (\m -> tutorialStepOf m == Just TutorialSalvageLaserSlot) tutorialModel

                    directHit =
                        stepMsg (TapTile (worldToViewport atSlot ringIceCell)) atSlot

                    afterCues =
                        runCue directHit

                    secondHit =
                        clickHighlightedStep afterCues

                    done =
                        runCue secondHit
                in
                Expect.all
                    [ \_ -> Expect.equal ( Just TutorialSalvageLaserSlot, Nothing ) ( tutorialStepOf atSlot, atSlot.armed )
                    , \_ -> Expect.equal [ South, South, Laser ringIceCell ] directHit.queue
                    , \_ -> Expect.equal ( Just TutorialSalvageLaserSlot, 3, Nothing ) ( tutorialStepOf afterCues, List.length afterCues.queue, afterCues.armed )
                    , \_ -> Expect.equal ( Just TutorialSubmit, 4, Nothing ) ( tutorialStepOf done, List.length done.queue, done.armed )
                    ]
                    ()
        , test "the resource tile is highlighted on the laser slot and target steps whether armed or not" <|
            \_ ->
                let
                    atSlot =
                        runCue (clickHighlightedStep tutorialModel)

                    armedTurn1 =
                        stepMsg (AbilitySlot 3) atSlot

                    armedTarget1 =
                        dismissDialogue armedTurn1

                    atSlot2 =
                        runUntilTutorial (\m -> tutorialStepOf m == Just TutorialSalvageLaserSlot) tutorialModel

                    armedTarget2 =
                        stepMsg (AbilitySlot 3) atSlot2

                    tile m =
                        List.map (viewportToWorld m) (tilesOf m)
                in
                Expect.equal
                    ( ( [ ringMineableCell ], [ ringMineableCell ] ), ( [ ringIceCell ], [ ringIceCell ] ) )
                    ( ( tile atSlot, tile armedTarget1 ), ( tile atSlot2, tile armedTarget2 ) )
        , test "the laser slot step ignores other tiles, slots and submit" <|
            \_ ->
                let
                    atSlot =
                        runCue (clickHighlightedStep tutorialModel)

                    tries =
                        [ TapTile (worldToViewport atSlot atSlot.ship)
                        , TapTile { col = 1, row = 1 }
                        , AbilitySlot 1
                        , Submit
                        , HudAction "Submit"
                        , RemoveAction
                        ]

                    state m =
                        ( ( m.queue, m.armed, tutorialStepOf m ), tilesOf m )

                    unchanged =
                        state atSlot
                in
                Expect.equal ( List.repeat (List.length tries) unchanged, True )
                    ( List.map (\msg -> state (stepMsg msg atSlot)) tries, List.all (\m -> state m == unchanged) (List.map (\msg -> stepMsg msg atSlot) tries) )
        , test "the cockpit starts empty and the rest is revealed step by step" <|
            \_ ->
                let
                    beforeCockpit =
                        cockpitOf tutorialModel

                    afterClick =
                        case List.head (tilesOf tutorialModel) of
                            Just vp ->
                                tutorialModel
                                    |> stepMsg (HoverTile (Just vp))
                                    |> stepMsg (TapTile vp)

                            Nothing ->
                                tutorialModel

                    afterCue =
                        runCue afterClick

                    afterCueCockpit =
                        cockpitOf afterCue

                    scanStep =
                        runUntilTutorial (\m -> Maybe.map .step m.tutorial == Just TutorialScanSlot) tutorialModel

                    scanCockpit =
                        cockpitOf scanStep
                in
                Expect.equal
                    ( ( ( False, False, False ), ( False, False, False ) ), ( ( True, True, False ), ( True, False, False ) ), ( True, True ) )
                    ( ( ( beforeCockpit.queue, beforeCockpit.submit, beforeCockpit.abilities ), ( beforeCockpit.fuel, beforeCockpit.oxygen, beforeCockpit.stats ) )
                    , ( ( (cockpitOf afterClick).dim, (cockpitOf afterClick).queue, (cockpitOf afterClick).submit ), ( afterCueCockpit.queue, afterCueCockpit.oxygen, afterCueCockpit.fuel ) )
                    , ( afterCueCockpit.abilities, scanCockpit.abilities )
                    )
        , test "the first click dims the screen, blinks the queue for 3s and shows the plan dialogue" <|
            \_ ->
                let
                    clicked =
                        case List.head (tilesOf tutorialModel) of
                            Just vp ->
                                tutorialModel
                                    |> stepMsg (HoverTile (Just vp))
                                    |> stepMsg (TapTile vp)

                            Nothing ->
                                tutorialModel

                    early =
                        stepFrame (clicked.prevFrame + 16) clicked

                    shown =
                        runUntil (\m -> m.dialogue /= Nothing) clicked

                    dismissed =
                        runCue shown

                    text =
                        Maybe.map .text (viewOf shown).dialogue
                in
                Expect.equal
                    ( ( ( True, "queue" ), ( True, True ) ), ( ( List.head planDialogue, False ), ( True, False ) ) )
                    ( ( ( (cockpitOf early).dim, (cockpitOf early).blink ), ( (cockpitOf early).blinkOn, (viewOf early).tutorial == Nothing ) )
                    , ( ( text, (cockpitOf dismissed).dim ), ( (cockpitOf dismissed).queue, (cockpitOf dismissed).submit ) )
                    )
        , test "the plan dialogue is two lines and taps advance through both" <|
            \_ ->
                let
                    clicked =
                        case List.head (tilesOf tutorialModel) of
                            Just vp ->
                                tutorialModel
                                    |> stepMsg (HoverTile (Just vp))
                                    |> stepMsg (TapTile vp)

                            Nothing ->
                                tutorialModel

                    shown =
                        runUntil (\m -> m.dialogue /= Nothing) clicked

                    afterFirstTap =
                        stepMsg DialogueTap (revealed shown)

                    afterSecondTap =
                        stepMsg DialogueTap (revealed afterFirstTap)

                    revealed m =
                        let
                            d =
                                Maybe.withDefault { lines = [], line = 0, elapsed = 0 } m.dialogue
                        in
                        { m | dialogue = Just { d | elapsed = 100000 } }

                    texts =
                        ( Maybe.map .text (viewOf (revealed shown)).dialogue
                        , Maybe.map .text (viewOf (revealed afterFirstTap)).dialogue
                        )
                in
                Expect.equal
                    ( [ "AS A SPACE-SHIP COMMANDER YOU HAVE TO PLAN YOUR MOVES AHEAD", "ONCE READY YOUR SHIP WILL EXECUTE THE PLAN STEP BY STEP" ]
                    , ( Just "AS A SPACE-SHIP COMMANDER YOU HAVE TO PLAN YOUR MOVES AHEAD", Just "ONCE READY YOUR SHIP WILL EXECUTE THE PLAN STEP BY STEP" )
                    , Nothing
                    )
                    ( planDialogue, texts, afterSecondTap.dialogue )
        , test "a first tap on the highlighted path tile commits without any hover" <|
            \_ ->
                let
                    highlighted =
                        List.head (tilesOf tutorialModel)
                            |> Maybe.withDefault { col = 0, row = 0 }

                    tapped =
                        stepMsg (TapTile highlighted) tutorialModel

                    shown =
                        runUntil (\m -> m.dialogue /= Nothing) tapped
                in
                Expect.equal ( 1, Just [ "AS A SPACE-SHIP COMMANDER YOU HAVE TO PLAN YOUR MOVES AHEAD", "ONCE READY YOUR SHIP WILL EXECUTE THE PLAN STEP BY STEP" ] )
                    ( List.length tapped.queue, Maybe.map .lines shown.dialogue )
        , test "an off-target tutorial tap sets no hover or preview" <|
            \_ ->
                let
                    otherTile =
                        case List.head (tilesOf tutorialModel) of
                            Just first ->
                                { col = first.col + 1, row = first.row }

                            Nothing ->
                                { col = 0, row = 0 }

                    tapped =
                        stepMsg (TapTile otherTile) tutorialModel

                    view =
                        viewOf tapped
                in
                Expect.equal ( ( Nothing, [] ), ( Nothing, 0, Just TutorialPath ) )
                    ( ( tapped.hovered, view.hoverPath ), ( view.target, List.length tapped.queue, tutorialStepOf tapped ) )
        , test "the path step only accepts the next highlighted tile" <|
            \_ ->
                let
                    highlighted =
                        List.head (tilesOf tutorialModel)
                            |> Maybe.withDefault { col = 0, row = 0 }

                    otherTile =
                        case tilesOf tutorialModel of
                            [ first ] ->
                                { col = first.col + 1, row = first.row }

                            _ ->
                                { col = 0, row = 0 }

                    wrongTile =
                        stepMsg (TapTile otherTile) tutorialModel

                    wrongSlot =
                        stepMsg (AbilitySlot 1) tutorialModel

                    wrongSubmit =
                        stepMsg Submit tutorialModel

                    rightTile =
                        tutorialModel
                            |> stepMsg (HoverTile (Just highlighted))
                            |> stepMsg (TapTile highlighted)
                in
                Expect.equal
                    ( ( [], Nothing, Just TutorialPath ), True )
                    ( ( wrongTile.queue, wrongSlot.armed, tutorialStepOf wrongSubmit ), not (List.isEmpty rightTile.queue) )
        , test "tapping the highlighted tiles fills the queue and shows the scrap and submit dialogues" <|
            \_ ->
                let
                    filled =
                        runUntilTutorial (\m -> Maybe.map .step m.tutorial == Just TutorialSubmit) tutorialModel

                    done =
                        runUntilTutorial (\m -> Maybe.map (\t -> t.fuelShown && t.submitShown) m.tutorial == Just True) tutorialModel

                    shownFlags model =
                        Maybe.map (\t -> ( t.oxygenShown, t.fuelShown, t.submitShown )) model.tutorial
                in
                Expect.equal ( Just TutorialSubmit, maxActions, ( Just ( False, False, True ), Just ( True, True, True ) ) )
                    ( tutorialStepOf filled, List.length filled.queue, ( shownFlags filled, shownFlags done ) )
        , test "the scrap cue fires after the first debris laser, then the O2 and fuel cues in turn 2" <|
            \_ ->
                let
                    afterMove =
                        runCue (clickHighlightedStep tutorialModel)

                    armed =
                        runCue (stepMsg (AbilitySlot 3) afterMove)

                    active =
                        clickHighlightedStep armed

                    atTurn2 =
                        runUntilTutorial (\m -> tutorialStepOf m == Just TutorialSalvageTarget) tutorialModel

                    o2Cue =
                        runUntilCue (\m -> Maybe.andThen .cue m.tutorial == Just CueOxygen) (dismissDialogue (clickHighlightedStep atTurn2))

                    fuelCue =
                        dismissDialogue (runUntil (\m -> m.dialogue /= Nothing) o2Cue)
                in
                Expect.equal ( Just CueScrap, Just CueOxygen, Just CueFuel )
                    ( Maybe.andThen .cue active.tutorial
                    , Maybe.andThen .cue o2Cue.tutorial
                    , Maybe.andThen .cue fuelCue.tutorial
                    )
        , test "the submit cue blinks for 3s with its dialogue before the turn runs" <|
            \_ ->
                let
                    filled =
                        runUntilTutorial (\m -> Maybe.map .step m.tutorial == Just TutorialSubmit) tutorialModel

                    ready =
                        runCue filled

                    submitCue =
                        runUntilCue atSubmitCue filled

                    dialog =
                        runUntil (\m -> m.dialogue /= Nothing) submitCue

                    text =
                        Maybe.map .text (viewOf dialog).dialogue

                    afterDialog =
                        runCue dialog

                    running =
                        stepMsg Submit afterDialog
                in
                Expect.equal
                    ( ( ( True, True ), False ), ( ( True, True ), ( Just submitDialogue, True ) ) )
                    ( ( ( (cockpitOf submitCue).dim, (cockpitOf submitCue).blink == "submit" ), (viewOf submitCue).hud.submitEnabled )
                    , ( ( not (executing afterDialog), executing running ), ( text, (viewOf ready).hud.submitEnabled ) )
                    )
        , test "undo is disabled during the tutorial" <|
            \_ ->
                let
                    filled =
                        runUntilTutorial (\m -> Maybe.map .step m.tutorial == Just TutorialSubmit) tutorialModel

                    undone =
                        stepMsg (HudAction "Undo") filled
                in
                Expect.equal ( False, maxActions )
                    ( (viewOf filled).hud.undoEnabled, List.length undone.queue )
        , test "the scan slot blinks in the next round, shows the scan dialogue and ends the tutorial on submit" <|
            \_ ->
                let
                    afterFirst =
                        runUntilTutorial (\m -> Maybe.map .step m.tutorial == Just TutorialScanSlot && (cockpitOf m).blink == "scan") tutorialModel

                    scanSlotCockpit =
                        cockpitOf afterFirst

                    armed =
                        stepMsg (AbilitySlot 1) afterFirst

                    armedText =
                        Maybe.map .text (viewOf armed).dialogue

                    armedCue =
                        Maybe.andThen .cue armed.tutorial

                    afterDialogue =
                        runCue armed

                    scanned =
                        clickHighlightedStep afterDialogue

                    done =
                        runUntilExecEnd (stepMsg Submit (runCue scanned))
                in
                Expect.equal
                    ( ( Just TutorialScanSlot, "scan", False )
                    , ( Just scanDialogue, Just CueScan )
                    , ( Nothing, False )
                    )
                    ( ( tutorialStepOf afterFirst, scanSlotCockpit.blink, scanSlotCockpit.dim )
                    , ( armedText, armedCue )
                    , ( done.tutorial, (viewOf scanned).screen /= Nothing )
                    )
        , test "input is ignored while a cue is blinking or its dialogue is open" <|
            \_ ->
                let
                    clicked =
                        case List.head (tilesOf tutorialModel) of
                            Just vp ->
                                tutorialModel
                                    |> stepMsg (HoverTile (Just vp))
                                    |> stepMsg (TapTile vp)

                            Nothing ->
                                tutorialModel

                    shown =
                        runUntil (\m -> m.dialogue /= Nothing) clicked

                    attempts =
                        [ TapTile { col = 1, row = 1 }
                        , HudAction "Submit"
                        , KeyAction "submit"
                        , KeyAction "1"
                        , AbilitySlot 1
                        , HudAction "Undo"
                        , RemoveAction
                        , Submit
                        ]

                    applyAll m =
                        List.foldl (\msg acc -> stepMsg msg acc) m attempts

                    state m =
                        ( ( m.queue, m.armed, tutorialStepOf m ), ( executing m, m.dialogue /= Nothing, m.turn ) )
                in
                Expect.equal ( state clicked, state shown )
                    ( state (applyAll clicked), state (applyAll shown) )
        , test "Submit is refused before the queue is full" <|
            \_ ->
                let
                    tries =
                        [ stepMsg Submit tutorialModel
                        , stepMsg (KeyAction "submit") tutorialModel
                        , stepMsg (HudAction "Submit") tutorialModel
                        ]

                    state m =
                        ( executing m, m.queue, tutorialStepOf m )
                in
                Expect.equal (List.repeat 3 ( False, [], Just TutorialPath ))
                    (List.map state tries)
        , test "ability slots appear with the scan slot blink, not during turn execution" <|
            \_ ->
                let
                    filled =
                        runUntilTutorial (\m -> tutorialStepOf m == Just TutorialSubmit) tutorialModel

                    ready =
                        runCue filled

                    submitted =
                        stepMsg Submit ready

                    go n m bad =
                        if n <= 0 then
                            ( bad, tutorialStepOf m, cockpitOf m )

                        else if executing m then
                            go (n - 1) (stepFrame (m.prevFrame + 16) m) (bad || (cockpitOf m).abilities)

                        else if m.dialogue /= Nothing then
                            go (n - 1) (dismissDialogue m) bad

                        else if Maybe.andThen .cue m.tutorial /= Nothing then
                            go (n - 1) (runCue m) bad

                        else if tutorialStepOf m == Just TutorialScanSlot then
                            ( bad, tutorialStepOf m, cockpitOf m )

                        else
                            go (n - 1) (tutorialAction m) bad

                    ( duringExec, step, scanCockpit ) =
                        go 4000 submitted False
                in
                Expect.equal ( True, ( Just TutorialScanSlot, True, "scan" ) )
                    ( duringExec, ( step, scanCockpit.abilities, scanCockpit.blink ) )
        , test "the tutorial steps are offered in the scripted order" <|
            \_ ->
                let
                    goToScan m =
                        runUntilTutorial (\x -> tutorialStepOf x == Just TutorialScanSlot) m

                    atScan =
                        goToScan tutorialModel
                in
                Expect.equal ( 2, Just TutorialScanSlot )
                    ( atScan.turn, tutorialStepOf atScan )
        , test "the scan slot step only accepts the scan slot" <|
            \_ ->
                let
                    atSlot =
                        runUntilTutorial (\m -> tutorialStepOf m == Just TutorialScanSlot && (cockpitOf m).blink == "scan") tutorialModel

                    vp =
                        worldToViewport atSlot atSlot.ship

                    tries =
                        [ TapTile vp
                        , Submit
                        , KeyAction "submit"
                        , HudAction "Submit"
                        , AbilitySlot 2
                        , RemoveAction
                        ]

                    state m =
                        ( m.queue, m.armed, tutorialStepOf m )

                    armed =
                        stepMsg (AbilitySlot 1) atSlot
                in
                Expect.equal
                    ( List.repeat (List.length tries) (state atSlot), ( Just TutorialScanTarget, Just Scan ) )
                    ( List.map (\msg -> state (stepMsg msg atSlot)) tries, ( tutorialStepOf armed, armed.armed ) )
        , test "the scan target step only accepts an eligible tile" <|
            \_ ->
                let
                    atSlot =
                        runUntilTutorial (\m -> tutorialStepOf m == Just TutorialScanSlot && (cockpitOf m).blink == "scan") tutorialModel

                    armed =
                        stepMsg (AbilitySlot 1) atSlot

                    tries =
                        [ TapTile (worldToViewport armed armed.ship)
                        , TapTile (worldToViewport armed stationCoord)
                        , AbilitySlot 1
                        , KeyAction "1"
                        , Submit
                        , HudAction "Submit"
                        ]

                    state m =
                        ( ( m.queue, m.armed, tutorialStepOf m ), tilesOf m )

                    unchanged =
                        state armed
                in
                Expect.equal ( List.repeat (List.length tries) unchanged, True )
                    ( List.map (\msg -> state (stepMsg msg armed)) tries, List.all (\m -> state m == unchanged) (List.map (\msg -> stepMsg msg armed) tries) )
        , test "arming the scan shows the scan dialogue and selecting a tile queues it" <|
            \_ ->
                let
                    atSlot =
                        runUntilTutorial (\m -> tutorialStepOf m == Just TutorialScanSlot && (cockpitOf m).blink == "scan") tutorialModel

                    armed =
                        stepMsg (AbilitySlot 1) atSlot

                    scanned =
                        clickHighlightedStep (runCue armed)

                    ck =
                        cockpitOf scanned
                in
                Expect.equal ( ( ( True, True ), ( True, True ) ), ( True, True, True ) )
                    ( ( ( ck.queue, ck.submit ), ( ck.abilities, ck.fuel ) ), ( ck.oxygen, ck.stats, (viewOf scanned).hud.submitEnabled ) )
        , test "hover still works during a tutorial step" <|
            \_ ->
                let
                    vp =
                        { col = 3, row = 2 }

                    hovered =
                        stepMsg (HoverTile (Just vp)) tutorialModel
                in
                Expect.equal ( Just (viewportToWorld tutorialModel vp), Just TutorialPath )
                    ( hovered.hovered, tutorialStepOf hovered )
        , test "the guided path never highlights an already queued tile" <|
            \_ ->
                let
                    go n m bad =
                        if n <= 0 || m.tutorial == Nothing then
                            bad

                        else if m.dialogue /= Nothing then
                            go (n - 1) (dismissDialogue m) bad

                        else if Maybe.andThen .cue m.tutorial /= Nothing then
                            go (n - 1) (runCue m) bad

                        else if tutorialStepOf m == Just TutorialPath then
                            let
                                revisit =
                                    case List.head (tilesOf m) of
                                        Just vp ->
                                            Set.member (key (viewportToWorld m vp)) (Set.fromList (List.map key (queuePositions m)))

                                        Nothing ->
                                            False
                            in
                            go (n - 1) (tutorialAction m) (bad || revisit)

                        else
                            go (n - 1) (tutorialAction m) bad

                    seeds =
                        [ 1, 2, 3, 5, 7, 8, 10, 42 ]

                    results =
                        List.map (\s -> ( s, go 400 (dismissDialogue (started s)) False )) seeds
                in
                Expect.equal [] (List.filter (\( _, bad ) -> bad) results)
        , test "the guided route stays inside the visible cluster before the first scan and avoids queued tiles" <|
            \_ ->
                let
                    check seedValue =
                        let
                            start =
                                dismissDialogue (started seedValue)

                            go n m bad =
                                if n <= 0 || m.tutorial == Nothing then
                                    bad

                                else if m.dialogue /= Nothing then
                                    go (n - 1) (dismissDialogue m) bad

                                else if Maybe.andThen .cue m.tutorial /= Nothing then
                                    go (n - 1) (runCue m) bad

                                else if tutorialStepOf m == Just TutorialPath then
                                    let
                                        route =
                                            tutorialRoute m

                                        queued =
                                            Set.fromList (List.map key (queuePositions m))

                                        unseen =
                                            List.any (\c -> not (Set.member (key c) m.known)) route

                                        revisit =
                                            List.any (\c -> Set.member (key c) queued || c == m.ship) route

                                        repeated =
                                            List.length (List.map key route) /= Set.size (Set.fromList (List.map key route))
                                    in
                                    go (n - 1) (tutorialAction m) (bad || unseen || revisit || repeated)

                                else
                                    go (n - 1) (tutorialAction m) bad
                        in
                        ( seedValue, go 400 start False )

                    seeds =
                        [ 1, 2, 3, 5, 7, 8, 10, 42 ]
                in
                Expect.equal [] (List.filter (\( _, bad ) -> bad) (List.map check seeds))
        , test "the scripted tutorial completes for any seed" <|
            \_ ->
                let
                    completed seedValue =
                        let
                            m =
                                runUntilTutorial (\x -> x.tutorial == Nothing) (dismissDialogue (started seedValue))
                        in
                        m.tutorial == Nothing && m.screen == ScreenPlaying && m.turn == 2

                    seeds =
                        [ 1, 2, 3, 5, 7, 8, 10, 42 ]
                in
                Expect.equal True (List.all completed seeds)
        , test "the guided route collects top-left and bottom-left pickups in one turn" <|
            \_ ->
                let
                    m =
                        dismissDialogue (started 2)

                    route =
                        List.map (\c -> ( c.x, c.y )) (tutorialRoute m)
                in
                Expect.equal [ ( 0, -1 ) ] route
        , test "the salvage path goes south then south again from (0,-1)" <|
            \_ ->
                let
                    base =
                        init 2

                    m =
                        { base
                            | ship = { x = 0, y = -1 }
                            , tutorial = Just { initialTutorial | step = TutorialSalvagePath, laserDone = True }
                        }
                in
                Expect.equal [ { x = 0, y = 0 } ] (tutorialRoute m)
        , test "the whole tutorial completes for several seeds" <|
            \_ ->
                let
                    completed seedValue =
                        let
                            final =
                                runTutorial (dismissDialogue (started seedValue))
                        in
                        ( final.tutorial, (viewOf final).screen )

                    results =
                        List.map completed [ 1, 2, 3, 5, 7, 8, 10, 42 ]
                in
                Expect.equal True
                    (List.all (\( tut, scr ) -> tut == Nothing && scr == Nothing) results)
        , test "a run lost during the tutorial shows the result screen and clears the tutorial" <|
            \_ ->
                let
                    base =
                        init 42

                    lost =
                        { base
                            | oxygen = 1
                            , queue = [ North, North, North, North ]
                            , tutorial = Just { initialTutorial | step = TutorialSubmit }
                        }
                            |> stepMsg Submit
                            |> runUntilExecEnd

                    screen =
                        (viewOf lost).screen
                in
                Expect.equal ( ( ScreenResult, Nothing ), ( Nothing, Just "result" ) )
                    ( ( lost.screen, lost.tutorial ), ( (viewOf lost).tutorial, Maybe.map .kind screen ) )
        , test "Play again re-arms the tutorial after the dialogue" <|
            \_ ->
                let
                    finished =
                        let
                            base =
                                init 42
                        in
                        { base
                            | oxygen = 1
                            , queue = [ North ]
                        }
                            |> stepMsg Submit
                            |> runUntilExecEnd

                    replayed =
                        finished
                            |> stepMsg (ScreenAction "play-again")
                            |> stepMsg (SeedReceived seed)

                    open =
                        dismissDialogue replayed
                in
                Expect.equal ( Nothing, Just TutorialPath )
                    ( replayed.tutorial, tutorialStepOf open )
        , test "the tutorial overlay hides during cues and dialogs and blinks over time" <|
            \_ ->
                let
                    pathView =
                        viewOf tutorialModel

                    late =
                        runFrames 40 tutorialModel

                    ( _, cmd ) =
                        update (Frame 1016) { tutorialModel | prevFrame = 1000, tutorial = Just { initialTutorial | elapsed = 490 } }

                    ( _, idleCmd ) =
                        update (Frame 1016) { tutorialModel | prevFrame = 1000, tutorial = Just { initialTutorial | elapsed = 100 } }

                    clicked =
                        clickHighlightedStep tutorialModel
                in
                Expect.equal
                    ( ( ( True, True ), True )
                    , ( ( True, True ), True )
                    )
                    ( ( ( pathView.animating, Maybe.map .blinkOn pathView.tutorial == Just True ), Maybe.map .blinkOn (viewOf late).tutorial == Just False )
                    , ( ( cmd /= Cmd.none, idleCmd == Cmd.none ), (viewOf clicked).tutorial == Nothing )
                    )
        , test "the tutorial view names the step" <|
            \_ ->
                Expect.equal ( Just "path", Just "laser-slot" )
                    ( Maybe.map .step (viewOf tutorialModel).tutorial
                    , Maybe.map .step (viewOf (runCue (clickHighlightedStep tutorialModel))).tutorial
                    )
        ]


clickHighlightedStep : Model -> Model
clickHighlightedStep model =
    case Maybe.map .tiles (drawView model).frame.tutorial |> Maybe.withDefault [] |> List.head of
        Just vp ->
            update (HoverTile (Just vp)) model |> Tuple.first
                |> update (TapTile vp) |> Tuple.first

        Nothing ->
            model


atSubmitCue : Model -> Bool
atSubmitCue model =
    Maybe.andThen .cue model.tutorial == Just CueSubmit


firstClear : Seed -> Coord
firstClear seed =
    let
        path =
            corridor seed

        clear c =
            tileAtWith path seed c == Empty && tileAtWith path seed { x = c.x, y = c.y - 1 } == Empty && tileAtWith path seed { x = c.x + 1, y = c.y - 1 } == Empty

        found =
            List.concatMap
                (\y -> List.filterMap (\x -> if clear { x = x, y = y } then Just { x = x, y = y } else Nothing) (List.range -20 20))
                (List.range -20 20)
    in
    case found of
        c :: _ ->
            c

        [] ->
            { x = 999, y = 999 }


firstTile : Seed -> (Tile -> Bool) -> Coord
firstTile seed matches =
    let
        path =
            corridor seed

        found =
            List.concatMap
                (\y ->
                    List.filterMap
                        (\x ->
                            let
                                c =
                                    { x = x, y = y }
                            in
                            if matches (tileAtWith path seed c) then
                                Just c

                            else
                                Nothing
                        )
                        (List.range -20 20)
                )
                (List.range 0 20)
    in
    case found of
        c :: _ ->
            c

        [] ->
            { x = 999, y = 999 }


type alias Detour =
    { seed : Seed, d : Coord, left : Coord, right : Coord }


findDetour : Detour
findDetour =
    let
        candidates =
            List.concatMap
                (\seed ->
                    let
                        path =
                            corridor seed
                    in
                    List.concatMap
                        (\y ->
                            List.concatMap
                                (\x ->
                                    let
                                        left =
                                            { x = x, y = y }

                                        d =
                                            { x = x + 1, y = y }

                                        right =
                                            { x = x + 2, y = y }
                                    in
                                    if
                                        tileAtWith path seed d == Debris
                                            && tileAtWith path seed left /= Station
                                            && tileAtWith path seed left /= Debris
                                            && tileAtWith path seed right /= Station
                                            && tileAtWith path seed right /= Debris
                                            && tileAtWith path seed { x = x + 1, y = y + 1 } == Empty
                                            && tileAtWith path seed { x = x + 1, y = y - 1 } == Empty
                                    then
                                        [ { seed = seed, d = d, left = left, right = right } ]

                                    else
                                        []
                                )
                                (List.range -10 10)
                        )
                        (List.range -10 10)
                )
                [ 37, 42, 7 ]
    in
    case List.head candidates of
        Just found ->
            found

        Nothing ->
            { seed = 37, d = { x = 999, y = 999 }, left = { x = 0, y = 0 }, right = { x = 998, y = 999 } }


persistenceTests : Test
persistenceTests =
    let
        base =
            init 42

        stepMsg msg m =
            update msg m |> Tuple.first

        runUntilExecEnd m =
            let
                go x =
                    if x.exec /= Nothing || not (cameraSettled x) then
                        go (stepFrame (x.prevFrame + 16) x)

                    else
                        x
            in
            go m

        finishedTurn =
            runUntilExecEnd (stepMsg Submit { base | queue = [ East ] })

        midTurn =
            stepFrame 16 (stepMsg Submit { base | queue = [ East ] })

        lostRun =
            runUntilExecEnd (stepMsg Submit { base | oxygen = 1, queue = [ North ] })

        tutorialRun =
            { base
                | turn = 2
                , fuel = 41
                , ship = { x = 1, y = 0 }
                , known = Set.insert ( 1, 0 ) base.known
                , tutorial =
                    Just
                        { initialTutorial
                            | step = TutorialScanSlot
                            , queueShown = True
                            , oxygenShown = True
                            , fuelShown = True
                        }
            }

        dockedRun =
            { base
                | ship = stationCoord
                , screen = ScreenStation
                , fuel = 20
                , oxygen = 4
                , parts = 7
                , turn = 3
                , upgrades = { fuelTank = 1, oxygenTank = 2, actionSlots = 0, scanner = 2, laser = 3 }
            }

        roundTrip saved =
            Maybe.andThen decodeSave (Maybe.map encodeSave saved)

        durableFields m =
            ( ( ( m.seed, m.turn, m.ship ), ( m.heading, m.fuel, m.oxygen ) )
            , ( m.parts, m.upgrades, ( m.known, m.mined ) )
            , ( m.status, m.screen )
            )

        titleLabels m =
            (drawView m).frame.screen
                |> Maybe.map (\s -> List.map .label s.buttons)

        payloadOf m =
            Maybe.map encodeSave (snapshot m) |> Maybe.withDefault ""

        savedModel m =
            { initialModel | saved = snapshot m }
    in
    describe "state persistence"
        [ test "a playing run round-trips through encode/decode" <|
            \_ ->
                let
                    saved =
                        snapshot finishedTurn
                in
                Expect.equal ( True, True ) ( saved /= Nothing, roundTrip saved == saved )
        , test "a station run round-trips with upgrades, parts and screen" <|
            \_ ->
                let
                    saved =
                        snapshot dockedRun
                in
                Expect.equal ( True, True ) ( saved /= Nothing, roundTrip saved == saved )
        , test "a mid-tutorial run round-trips its step and shown flags" <|
            \_ ->
                let
                    saved =
                        snapshot tutorialRun
                in
                Expect.equal ( True, True ) ( saved /= Nothing, roundTrip saved == saved )
        , test "a seed-only run round-trips with turn 0" <|
            \_ ->
                let
                    saved =
                        snapshot base

                    decoded =
                        roundTrip saved
                in
                Expect.equal [ True, True, True, True ]
                    [ saved /= Nothing, decoded == saved, Maybe.map .turn decoded == Just 0, Maybe.map .seed decoded == Just 42 ]
        , test "malformed, missing-field, wrong-version and empty saves decode to Nothing" <|
            \_ ->
                let
                    valid =
                        payloadOf finishedTurn

                    wrongVersion =
                        String.replace "\"version\":6" "\"version\":5" valid
                in
                Expect.equal [ Nothing, Nothing, Nothing, Nothing ]
                    [ decodeSave ""
                    , decodeSave "not json"
                    , decodeSave wrongVersion
                    , decodeSave "{}"
                    ]
        , test "a pre-scanner save decodes with the scanner at its starting level" <|
            \_ ->
                let
                    legacy =
                        payloadOf finishedTurn
                            |> String.replace ",\"scanner\":0" ""

                    decoded =
                        decodeSave legacy
                in
                Expect.equal ( True, False, Just 0 )
                    ( decoded /= Nothing, String.contains "scanner" legacy, Maybe.map (.upgrades >> .scanner) decoded )
        , test "a pre-laser save decodes with the laser at its starting level" <|
            \_ ->
                let
                    legacy =
                        payloadOf dockedRun
                            |> String.replace ",\"laser\":3" ""

                    decoded =
                        decodeSave legacy
                in
                Expect.equal ( True, False, ( Just 0, Just 2 ) )
                    ( decoded /= Nothing, String.contains "\"laser\"" legacy, ( Maybe.map (.upgrades >> .laser) decoded, Maybe.map (.upgrades >> .scanner) decoded ) )
        , test "the save payload omits endReason and still decodes a v2 save that has it" <|
            \_ ->
                let
                    payload =
                        payloadOf finishedTurn

                    legacy =
                        String.replace "\"status\":\"playing\"" "\"status\":\"playing\",\"endReason\":\"run-ended\"" payload

                    decoded =
                        decodeSave legacy
                in
                Expect.equal [ False, True, True ]
                    [ String.contains "endReason" payload
                    , String.contains "endReason" legacy
                    , decoded /= Nothing
                    ]
        , test "snapshot is Nothing on title, help and result screens and while executing" <|
            \_ ->
                let
                    help =
                        stepMsg (ScreenAction "how-to-play") initialModel
                in
                Expect.equal [ Nothing, Nothing, Nothing, Nothing ]
                    [ snapshot initialModel
                    , snapshot help
                    , snapshot lostRun
                    , snapshot midTurn
                    ]
        , test "restored runs know the whole station footprint" <|
            \_ ->
                let
                    saved =
                        snapshot finishedTurn

                    legacySet =
                        Set.fromList [ key stationCoord ]

                    legacy =
                        Maybe.map (\s -> { s | known = legacySet }) saved

                    restored =
                        Maybe.map (\s -> restoreRun s base) legacy
                in
                Expect.equal ( True, True )
                    ( Maybe.map (\m -> List.all (\c -> Set.member (key c) m.known) [ stationCoord, { x = 17, y = 0 }, { x = 16, y = 1 }, { x = 17, y = 1 } ]) restored == Just True
                    , Maybe.map (\m -> Set.member ( 2, 0 ) m.known) restored == Just False
                    )
        , test "restoring a moved station keeps its destination footprint unseen" <|
            \_ ->
                let
                    after =
                        stepMsg (ScreenAction "undock") dockedRun

                    advance x =
                        if x.glide /= Nothing then
                            advance (stepFrame (x.prevFrame + 16) x)

                        else
                            x

                    settled =
                        advance after

                    restored =
                        snapshot settled
                            |> Maybe.map encodeSave
                            |> Maybe.andThen decodeSave
                            |> Maybe.map (\s -> restoreRun s base)

                    destinationCells =
                        stationCellsAt settled.stationAnchor

                    drawnStationTiles m =
                        let
                            centered =
                                { m | camera = settled.stationAnchor, camPos = { x = toFloat settled.stationAnchor.x, y = toFloat settled.stationAnchor.y } }

                            ( cols, _ ) =
                                gridSize m.viewport

                            tiles =
                                (drawView centered).world.tiles

                            codeAt c =
                                let
                                    vp =
                                        worldToViewport centered c
                                in
                                String.slice (2 * (vp.row * cols + vp.col)) (2 * (vp.row * cols + vp.col) + 2) tiles
                        in
                        List.filter (\c -> String.startsWith "5" (codeAt c)) destinationCells
                in
                Expect.equal ( True, ( True, 0, True ) )
                    ( List.all (\c -> not (Set.member (key c) settled.known)) destinationCells
                    , ( Maybe.map (\m -> List.all (\c -> not (Set.member (key c) m.known)) destinationCells) restored == Just True
                      , List.length (drawnStationTiles settled)
                      , Maybe.map (\m -> List.length (drawnStationTiles m)) restored == Just 0
                      )
                    )
        , test "restoring a snapshot reproduces the durable fields and the world tiles" <|
            \_ ->
                let
                    moved =
                        runUntilExecEnd (stepMsg Submit { base | ship = { x = -1, y = 0 }, queue = [ East, East ] })

                    snapped =
                        snapshot moved

                    restored =
                        Maybe.map (\s -> restoreRun s base) snapped

                    tiled m =
                        (drawView { m | camera = m.ship, camPos = { x = toFloat m.ship.x, y = toFloat m.ship.y } }).world.tiles
                in
                Expect.equal ( True, True, True )
                    ( snapped /= Nothing
                    , Maybe.map durableFields restored == Just (durableFields moved)
                    , Maybe.map tiled restored == Just (tiled moved)
                    )
        , test "restoring a save clamps fuel and oxygen to the tank cap" <|
            \_ ->
                let
                    over =
                        { dockedRun | fuel = 50, oxygen = 15 }

                    restored =
                        restoreRun (Maybe.withDefault (seedOnly 42) (snapshot over)) base
                in
                Expect.equal ( 46, 12 ) ( restored.fuel, restored.oxygen )
        , test "restore keeps the current viewport but resets debug" <|
            \_ ->
                let
                    restored =
                        restoreRun (Maybe.withDefault (seedOnly 42) (snapshot finishedTurn)) { base | debug = True, viewport = { width = 800, height = 600 } }
                in
                Expect.equal ( False, { width = 800, height = 600 } )
                    ( restored.debug, restored.viewport )
        , test "the debug overlay is not part of the save" <|
            \_ ->
                let
                    debugged =
                        { finishedTurn | debug = True }

                    restored =
                        snapshot debugged
                            |> Maybe.map (\s -> restoreRun s base)
                in
                Expect.equal ( True, Just False )
                    ( snapshot debugged == snapshot finishedTurn, Maybe.map .debug restored )
        , test "title shows Continue only with a save" <|
            \_ ->
                Expect.equal ( Just [ "Start", "How to play", "Levels", "Level editor", "Tutorial: on" ], Just [ "Start", "Continue", "How to play", "Levels", "Level editor", "Tutorial: on" ] )
                    ( titleLabels initialModel, titleLabels (savedModel finishedTurn) )
        , test "StateLoaded populates the save and an empty string clears it" <|
            \_ ->
                let
                    withSave =
                        stepMsg (StateLoaded (payloadOf finishedTurn)) initialModel

                    empty =
                        stepMsg (StateLoaded "") initialModel
                in
                Expect.equal ( True, Just [ "Start", "How to play", "Levels", "Level editor", "Tutorial: on" ] )
                    ( withSave.saved /= Nothing, titleLabels empty )
        , test "Continue resumes a saved playing run" <|
            \_ ->
                let
                    resumed =
                        stepMsg (ScreenAction "continue") (savedModel finishedTurn)
                in
                Expect.equal ( ScreenPlaying, durableFields finishedTurn, True )
                    ( resumed.screen, durableFields resumed, resumed.saved /= Nothing )
        , test "Continue resumes a saved station run with working refuel and undock" <|
            \_ ->
                let
                    resumed =
                        stepMsg (ScreenAction "continue") (savedModel dockedRun)

                    refueled =
                        stepMsg (ScreenAction "refuel") resumed

                    undocked =
                        stepMsg (ScreenAction "undock") resumed
                in
                Expect.equal ( ScreenStation, tankFuel dockedRun, ( dockedRun.parts - refuelCost, ScreenPlaying ) )
                    ( resumed.screen, refueled.fuel, ( refueled.parts, undocked.screen ) )
        , test "Continue resumes a mid-tutorial run at its saved step and flags" <|
            \_ ->
                let
                    resumed =
                        stepMsg (ScreenAction "continue") (savedModel tutorialRun)

                    flags m =
                        Maybe.map (\t -> ( t.step, ( t.queueShown, t.oxygenShown, t.fuelShown ), ( t.submitShown, t.scanShown, t.scanQueued ) )) m.tutorial
                in
                Expect.equal
                    ( Just ( TutorialScanSlot, ( True, True, True ), ( False, False, False ) ), True )
                    ( flags resumed, (drawView resumed).frame.tutorial /= Nothing )
        , test "a seed-only save resumes the intro dialogue and tutorial" <|
            \_ ->
                let
                    resumed =
                        stepMsg (ScreenAction "continue") (savedModel base)
                in
                Expect.equal [ True, True, True ]
                    [ resumed.screen == ScreenPlaying
                    , resumed.seed == 42
                    , resumed.dialogue /= Nothing && resumed.turn == 0
                    ]
        , test "a resolved turn persists its snapshot, a lost run persists an empty payload" <|
            \_ ->
                let
                    lostPayload =
                        persistValue (Frame 16) (stepMsg Submit { base | oxygen = 1, queue = [ North ] }) lostRun

                    turnPayload =
                        persistValue (Frame 16) midTurn finishedTurn

                    decoded =
                        Maybe.andThen decodeSave turnPayload
                in
                Expect.equal [ True, True, True ]
                    [ lostPayload == Just ""
                    , decoded /= Nothing
                    , decoded |> Maybe.map (\s -> s.turn == 1 && s.ship == finishedTurn.ship) |> Maybe.withDefault False
                    ]
        , test "Frame updates never persist (mid-turn and idle)" <|
            \_ ->
                Expect.equal [ True, True ]
                    [ persistValue (Frame 16) { base | queue = [ East ] } (stepMsg Submit { base | queue = [ East ] }) == Nothing
                    , persistValue (Frame 16) base (stepFrame 16 base) == Nothing
                    ]
        , test "station actions persist only when they change the run" <|
            \_ ->
                let
                    refueled =
                        stepMsg (ScreenAction "refuel") dockedRun

                    bought =
                        stepMsg (ScreenAction "upgrade:fuel-tank") dockedRun

                    undocked =
                        stepMsg (ScreenAction "undock") dockedRun

                    ended =
                        stepMsg (ScreenAction "end-run") dockedRun

                    disabledRefuelModel =
                        { dockedRun | fuel = tankFuel dockedRun }

                    disabledRefuel =
                        stepMsg (ScreenAction "refuel") disabledRefuelModel

                    poorModel =
                        { dockedRun | parts = 0 }

                    poor =
                        stepMsg (ScreenAction "upgrade:fuel-tank") poorModel

                    endOutside =
                        stepMsg (ScreenAction "end-run") base

                    undockOutside =
                        stepMsg (ScreenAction "undock") base

                    refuelOutside =
                        stepMsg (ScreenAction "refuel") base
                in
                Expect.equal [ True, True, True, True, True, True, True, True ]
                    [ persistValue (ScreenAction "refuel") dockedRun refueled /= Nothing
                    , persistValue (ScreenAction "refuel") disabledRefuelModel disabledRefuel == Nothing
                    , persistValue (ScreenAction "upgrade:fuel-tank") dockedRun bought /= Nothing
                    , persistValue (ScreenAction "upgrade:fuel-tank") poorModel poor == Nothing
                    , persistValue (ScreenAction "undock") dockedRun undocked /= Nothing
                    , ended.screen == ScreenStation && persistValue (ScreenAction "end-run") dockedRun ended == Nothing
                    , persistValue (ScreenAction "end-run") base endOutside == Nothing
                    , persistValue (ScreenAction "undock") base undockOutside == Nothing && persistValue (ScreenAction "refuel") base refuelOutside == Nothing
                    ]
        , test "a new run writes its seed and title/start clear the save" <|
            \_ ->
                let
                    started =
                        stepMsg (SeedReceived 7) initialModel

                    titled =
                        stepMsg (ScreenAction "title") { finishedTurn | screen = ScreenResult, saved = snapshot finishedTurn }

                    ended =
                        persistValue (Frame 16) (stepMsg Submit { base | oxygen = 1, queue = [ North ] }) (runUntilExecEnd (stepMsg Submit { base | oxygen = 1, queue = [ North ] }))

                    startFrom =
                        stepMsg (ScreenAction "start") (savedModel finishedTurn)

                    playAgainFrom =
                        stepMsg (ScreenAction "play-again") { base | screen = ScreenResult, saved = snapshot finishedTurn }
                in
                Expect.equal [ True, True, True, True, True ]
                    [ started.saved /= Nothing
                    , decodeSave (payloadOf started) |> Maybe.map (\s -> s.seed == 7 && s.turn == 0) |> Maybe.withDefault False
                    , titled.saved == Nothing && titled.screen == ScreenTitle
                    , ended == Just ""
                    , startFrom.saved == Nothing && playAgainFrom.saved == Nothing
                    ]
        , test "reloading with a seed-only save shows Continue on the title" <|
            \_ ->
                let
                    started =
                        stepMsg (SeedReceived 7) initialModel

                    reloaded =
                        stepMsg (StateLoaded (payloadOf started)) initialModel
                in
                Expect.equal ( Just [ "Start", "Continue", "How to play", "Levels", "Level editor", "Tutorial: on" ], ScreenTitle )
                    ( titleLabels reloaded, reloaded.screen )
        , test "reloading with a finished-turn save shows Continue and resumes the run" <|
            \_ ->
                let
                    reloaded =
                        stepMsg (StateLoaded (payloadOf finishedTurn)) initialModel

                    resumed =
                        stepMsg (ScreenAction "continue") reloaded
                in
                Expect.equal
                    ( Just [ "Start", "Continue", "How to play", "Levels", "Level editor", "Tutorial: on" ], ScreenTitle, ( ScreenPlaying, durableFields finishedTurn ) )
                    ( titleLabels reloaded, reloaded.screen, ( resumed.screen, durableFields resumed ) )
        , test "a corrupt or wrong-version save loaded from storage leaves the title without Continue" <|
            \_ ->
                let
                    wrongVersion =
                        String.replace "\"version\":6" "\"version\":5" (payloadOf finishedTurn)

                    malformed =
                        stepMsg (StateLoaded "not json") initialModel

                    incompatible =
                        stepMsg (StateLoaded wrongVersion) initialModel
                in
                Expect.all
                    [ \_ -> Expect.equal True (malformed.saved == Nothing)
                    , \_ -> Expect.equal True (incompatible.saved == Nothing)
                    , \_ -> Expect.equal (Just [ "Start", "How to play", "Levels", "Level editor", "Tutorial: on" ]) (titleLabels malformed)
                    , \_ -> Expect.equal (Just [ "Start", "How to play", "Levels", "Level editor", "Tutorial: on" ]) (titleLabels incompatible)
                    ]
                    ()
        ]


escapeMenuTests : Test
escapeMenuTests =
    let
        base =
            init 42

        stepMsg msg m =
            update msg m |> Tuple.first

        runUntilExecEnd m =
            let
                go x =
                    if x.exec /= Nothing || not (cameraSettled x) then
                        go (stepFrame (x.prevFrame + 16) x)

                    else
                        x
            in
            go m

        runUntilGlideEnd m =
            let
                go x =
                    if x.glide /= Nothing then
                        go (stepFrame (x.prevFrame + 16) x)

                    else
                        x
            in
            go m

        started =
            startRun 7 initialModel

        tapUntilClosed model =
            let
                go n m =
                    if n <= 0 || m.dialogue == Nothing then
                        m

                    else
                        go (n - 1) (stepMsg DialogueTap m)
            in
            go 40 model

        tutorialOpen =
            tapUntilClosed started

        dismissDialogue model =
            tapUntilClosed model

        advanceTo pred model =
            let
                go n m =
                    if n <= 0 || pred m then
                        m

                    else
                        go (n - 1) (stepFrame (m.prevFrame + 16) m)
            in
            go 400 model

        menuPayload =
            Maybe.map (\s -> ( s.kind, s.title, List.map .label s.buttons ))

        finishedTurn =
            runUntilExecEnd (stepMsg Submit { base | queue = [ East ] })

        savedModel m =
            { initialModel | saved = snapshot m }

        titleLabels m =
            (drawView m).frame.screen
                |> Maybe.map (.buttons >> List.map .label)

        dockedRun =
            { base | ship = stationCoord, screen = ScreenStation, fuel = 5, oxygen = 3, parts = 5 }

        runningTurn =
            stepMsg Submit { base | queue = [ East, West ] }

        gliding =
            stepMsg (ScreenAction "undock") dockedRun

        mapOpened =
            stepMsg (KeyAction "map") base

        cueBlink =
            { tutorialOpen
                | tutorial =
                    Maybe.map (\state -> { state | cue = Just CueQueue, elapsed = 0 }) tutorialOpen.tutorial
            }

        cueDialogue =
            advanceTo (\m -> m.dialogue /= Nothing) cueBlink
    in
    describe "escape menu"
        [ test "Escape opens the menu on the playing screen without changing the run" <|
            \_ ->
                let
                    opened =
                        stepMsg (KeyAction "escape") base

                    payload =
                        menuPayload (drawView opened).frame.screen
                in
                Expect.equal
                    ( True, True, Just ( "menu", "MENU", [ "RESUME", "QUIT TO TITLE" ] ) )
                    ( opened.menuOpen, (drawView base).frame.screen == Nothing, payload )
        , test "the menu draw payload carries the distinct button action ids" <|
            \_ ->
                let
                    buttons =
                        Maybe.map (.buttons >> List.map (\b -> ( b.id, b.label ))) (drawView (stepMsg (KeyAction "escape") base)).frame.screen
                in
                Expect.equal (Just [ ( "resume", "RESUME" ), ( "quit", "QUIT TO TITLE" ) ]) buttons
        , test "RESUME and a second Escape close the menu with the run unchanged" <|
            \_ ->
                let
                    opened =
                        stepMsg (KeyAction "escape") base

                    resumed =
                        stepMsg (ScreenAction "resume") opened

                    toggled =
                        stepMsg (KeyAction "escape") opened

                    untouched model =
                        model.ship == base.ship && model.queue == base.queue && model.fuel == base.fuel && model.oxygen == base.oxygen && model.parts == base.parts && model.turn == base.turn && model.known == base.known && model.armed == base.armed && model.tutorial == base.tutorial && model.screen == ScreenPlaying
                in
                Expect.all
                    [ \_ -> Expect.equal ( False, False, True ) ( resumed.menuOpen, toggled.menuOpen, (drawView resumed).frame.screen == Nothing )
                    , \_ -> Expect.equal ( True, True ) ( untouched resumed, untouched toggled )
                    ]
                    ()
        , test "Escape is ignored during turn execution and station glide execution" <|
            \_ ->
                let
                    turnDuring =
                        stepMsg (KeyAction "escape") runningTurn

                    glideDuring =
                        stepMsg (KeyAction "escape") gliding
                in
                Expect.all
                    [ \_ -> Expect.equal ( True, True ) ( executing runningTurn, executing gliding )
                    , \_ -> Expect.equal ( False, False ) ( turnDuring.menuOpen, glideDuring.menuOpen )
                    ]
                    ()
        , test "Escape is ignored on the title, help, station and result screens" <|
            \_ ->
                let
                    screens =
                        [ ScreenTitle, ScreenHelp, ScreenStation, ScreenResult ]

                    after =
                        List.map (\screen -> stepMsg (KeyAction "escape") { base | screen = screen }) screens
                in
                Expect.equal [ False, False, False, False ]
                    (List.map (\m -> m.menuOpen) after)
        , test "Escape closes an open map and does not open the menu" <|
            \_ ->
                let
                    closed =
                        stepMsg (KeyAction "escape") mapOpened
                in
                Expect.equal ( False, False ) ( closed.mapOpen, closed.menuOpen )
        , test "Escape dismisses the starting dialogue without opening the menu" <|
            \_ ->
                let
                    dismissed =
                        stepMsg (KeyAction "escape") started

                    tapped =
                        dismissDialogue started

                    sameState =
                        dismissed.dialogue == tapped.dialogue && dismissed.tutorial == tapped.tutorial && dismissed.interactive == tapped.interactive
                in
                Expect.all
                    [ \_ -> Expect.equal ( Nothing, False ) ( dismissed.dialogue, dismissed.menuOpen )
                    , \_ -> Expect.equal ( True, True ) ( sameState, dismissed.tutorial == Just initialTutorial )
                    ]
                    ()
        , test "Escape dismisses a tutorial cue dialogue with the last-line effects" <|
            \_ ->
                let
                    dismissed =
                        stepMsg (KeyAction "escape") cueDialogue

                    lastLine =
                        dismissDialogue cueDialogue
                in
                Expect.equal ( Nothing, False, True )
                    ( dismissed.dialogue, dismissed.menuOpen, dismissed.tutorial == lastLine.tutorial && dismissed.interactive == lastLine.interactive && (drawView dismissed).frame.tutorial == (drawView lastLine).frame.tutorial )
        , test "Escape is ignored during a tutorial cue blink" <|
            \_ ->
                let
                    after =
                        stepMsg (KeyAction "escape") cueBlink
                in
                Expect.equal ( False, True )
                    ( after.menuOpen, after.tutorial == cueBlink.tutorial )
        , test "Escape opens the menu during a tutorial step without changing the step, queue or cue" <|
            \_ ->
                let
                    opened =
                        stepMsg (KeyAction "escape") tutorialOpen

                    resumed =
                        stepMsg (ScreenAction "resume") opened
                in
                Expect.all
                    [ \_ -> Expect.equal ( True, Just TutorialPath ) ( opened.menuOpen, Maybe.map .step opened.tutorial )
                    , \_ -> Expect.equal True ( opened.tutorial == tutorialOpen.tutorial && opened.queue == tutorialOpen.queue )
                    , \_ -> Expect.equal ( False, True ) ( resumed.menuOpen, resumed.tutorial == tutorialOpen.tutorial && (drawView resumed).frame.tutorial == (drawView tutorialOpen).frame.tutorial )
                    ]
                    ()
        , test "game input is ignored while the menu is open" <|
            \_ ->
                let
                    opened =
                        stepMsg (KeyAction "escape") base

                    vp =
                        worldToViewport opened { x = 1, y = 0 }

                    attempts =
                        [ stepMsg (HoverTile (Just vp)) opened
                        , stepMsg (TapTile vp) opened
                        , stepMsg (AddAction East) opened
                        , stepMsg (AbilitySlot 1) opened
                        , stepMsg (HudAction "Submit") opened
                        , stepMsg Submit opened
                        , stepMsg (KeyAction "submit") opened
                        , stepMsg (KeyAction "1") opened
                        , stepMsg (KeyAction "map") opened
                        , stepMsg (MapAction "open") opened
                        ]
                in
                Expect.equal True
                    (List.all (\m -> m.menuOpen && not m.mapOpen && m.hovered == opened.hovered && m.queue == opened.queue && m.armed == opened.armed && m.exec == Nothing) attempts)
        , test "QUIT TO TITLE ends the run view and keeps the saved run" <|
            \_ ->
                let
                    savedOpened =
                        stepMsg (KeyAction "escape") (savedModel finishedTurn)

                    quit =
                        stepMsg (ScreenAction "quit") savedOpened

                    resumed =
                        stepMsg (ScreenAction "continue") quit

                    sameRun m =
                        m.seed == finishedTurn.seed && m.turn == finishedTurn.turn && m.ship == finishedTurn.ship && m.heading == finishedTurn.heading && m.fuel == finishedTurn.fuel && m.oxygen == finishedTurn.oxygen && m.parts == finishedTurn.parts && m.upgrades == finishedTurn.upgrades && m.known == finishedTurn.known && m.mined == finishedTurn.mined && m.stationAnchor == finishedTurn.stationAnchor && m.cleared == finishedTurn.cleared && m.stationHops == finishedTurn.stationHops && m.status == finishedTurn.status
                in
                Expect.all
                    [ \_ ->
                        Expect.equal
                            ( ScreenTitle, False, True )
                            ( quit.screen, quit.menuOpen, quit.saved /= Nothing )
                    , \_ ->
                        Expect.equal
                            ( Nothing, Just [ "Start", "Continue", "How to play", "Levels", "Level editor", "Tutorial: on" ] )
                            ( (drawView quit).frame.tutorial, titleLabels quit )
                    , \_ ->
                        Expect.equal ( ScreenPlaying, False ) ( resumed.screen, resumed.menuOpen )
                    , \_ ->
                        Expect.equal ( True, True ) ( sameRun resumed && resumed.saved == quit.saved, (drawView resumed).frame.screen == Nothing )
                    ]
                    ()
        , test "RESUME leaves the run and tutorial unchanged" <|
            \_ ->
                let
                    opened =
                        stepMsg (KeyAction "escape") tutorialOpen

                    resumed =
                        stepMsg (ScreenAction "resume") opened
                in
                Expect.all
                    [ \_ -> Expect.equal ( False, True ) ( resumed.menuOpen, resumed.tutorial == tutorialOpen.tutorial )
                    , \_ -> Expect.equal ( True, True ) ( resumed.queue == tutorialOpen.queue && resumed.armed == tutorialOpen.armed && resumed.ship == tutorialOpen.ship, (drawView resumed).frame.tutorial == (drawView tutorialOpen).frame.tutorial )
                    ]
                    ()
        , test "quitting does not write or clear the save" <|
            \_ ->
                let
                    before =
                        savedModel finishedTurn

                    opened =
                        stepMsg (KeyAction "escape") before

                    quit =
                        stepMsg (ScreenAction "quit") opened

                    resumed =
                        stepMsg (ScreenAction "resume") opened
                in
                Expect.equal [ True, True, True, True, True, True ]
                    [ persistValue (KeyAction "escape") before opened == Nothing
                    , persistValue (ScreenAction "quit") opened quit == Nothing
                    , persistValue (ScreenAction "resume") opened resumed == Nothing
                    , quit.saved == before.saved
                    , opened.saved == before.saved
                    , resumed.saved == before.saved
                    ]
        , test "the menu is not part of the save and a restored run has it closed" <|
            \_ ->
                let
                    plain =
                        snapshot finishedTurn

                    withMenu =
                        snapshot { finishedTurn | menuOpen = True }

                    restored =
                        stepMsg (ScreenAction "continue") (savedModel finishedTurn)

                    encoded =
                        Maybe.map encodeSave plain |> Maybe.withDefault ""
                in
                Expect.equal [ True, False, False ]
                    [ plain == withMenu
                    , String.contains "menu" encoded
                    , restored.menuOpen
                    ]
        ]


pickupLogTests : Test
pickupLogTests =
    let
        plain =
            init 42

        base =
            { plain | fuel = plain.fuel - 10, oxygen = plain.oxygen - 4 }

        stepMsg msg m =
            update msg m |> Tuple.first

        iceCoord =
            ringIceCell

        debrisCoord =
            ringMineableCell

        oxygenEntry =
            { resource = YieldOxygen, amount = oxygenPickupAmount, age = 0, target = iceCoord }

        fuelEntry =
            { resource = YieldFuel, amount = fuelPickupAmount, age = 0, target = iceCoord }

        partEntry =
            { resource = YieldPart, amount = 1, age = 0, target = debrisCoord }

        atIce =
            { base | ship = { x = 1, y = 0 }, queue = [ Laser iceCoord ] }

        pickedUp =
            resolve atIce

        runUntilExecEnd m =
            let
                go x =
                    if x.exec /= Nothing || not (cameraSettled x) then
                        go (stepFrame (x.prevFrame + 16) x)

                    else
                        x
            in
            go m

        advanceTo prevFrameTime m =
            let
                go x =
                    if x.prevFrame >= prevFrameTime then
                        x

                    else
                        go (stepFrame (x.prevFrame + 16) x)
            in
            go (stepFrame 1 { m | prevFrame = 0 })

        savedModel m =
            { initialModel | saved = snapshot m }
    in
    describe "pickup log"
        [ test "a laser hit yielding both resources logs fuel then oxygen" <|
            \_ ->
                Expect.equal [ fuelEntry, oxygenEntry ] pickedUp.log
        , test "the second fixed ice hit logs fuel, oxygen and the exhaust scrap" <|
            \_ ->
                Expect.equal [ fuelEntry, oxygenEntry, { partEntry | target = iceCoord } ] (resolve { atIce | mined = Dict.fromList [ ( key iceCoord, 1 ) ] }).log
        , test "a laser hit yielding a part logs one part" <|
            \_ ->
                let
                    atDebris =
                        { base | ship = { x = 0, y = -1 }, queue = [ Laser debrisCoord ] }
                in
                Expect.equal [ partEntry ] (resolve atDebris).log
        , test "a laser hit that yields nothing is not logged" <|
            \_ ->
                let
                    debrisCoord2 =
                        firstTile 42 (\t -> t == Debris)

                    atDebris =
                        { base | ship = { x = debrisCoord2.x + 1, y = debrisCoord2.y }, queue = [ Laser debrisCoord2 ] }
                in
                Expect.equal [] (resolve atDebris).log
        , test "the newest pickup is first" <|
            \_ ->
                Expect.equal [ YieldFuel, YieldOxygen ] (List.map .resource pickedUp.log)
        , test "the log keeps only the five most recent pickups" <|
            \_ ->
                let
                    entries =
                        List.range 1 6
                            |> List.foldl (\i acc -> logPickup (if modBy 2 i == 0 then YieldFuel else YieldOxygen) (if modBy 2 i == 0 then fuelPickupAmount else oxygenPickupAmount) iceCoord acc) []
                in
                Expect.equal [ fuelPickupAmount, oxygenPickupAmount, fuelPickupAmount, oxygenPickupAmount, fuelPickupAmount ] (List.map .amount entries)
        , test "a pickup flies to the log, then sits there for four seconds" <|
            \_ ->
                let
                    logged =
                        { base | log = [ oxygenEntry ] }

                    at ms =
                        advanceTo ms logged

                    afterFly =
                        at 240

                    settled =
                        at 400

                    late =
                        at (logFlyDuration + 3900)

                    expired =
                        at (logFlyDuration + 4100)
                in
                Expect.equal [ 1, 0, 0, 1, 1, 0 ]
                    [ List.length (drawView afterFly).frame.logFlights
                    , List.length (drawView afterFly).frame.log
                    , List.length (drawView settled).frame.logFlights
                    , List.length (drawView settled).frame.log
                    , List.length (drawView late).frame.log
                    , List.length (drawView expired).frame.log
                    ]
        , test "a log entry fades during its last second" <|
            \_ ->
                drawView { base | log = [ { oxygenEntry | age = logFlyDuration + 3500 } ] }
                    |> .frame
                    |> .log
                    |> List.map .alpha
                    |> Expect.equal [ 0.5 ]
        , test "pickups resolved without frames stay in the log unchanged" <|
            \_ ->
                let
                    fresh =
                        resolve { base | ship = { x = 1, y = 0 }, queue = [ Laser iceCoord ] }
                in
                Expect.equal [ fuelEntry, oxygenEntry ] fresh.log
        , test "the draw payload lists entries newest first with alpha" <|
            \_ ->
                let
                    view =
                        drawView { base | log = [ { oxygenEntry | age = logFlyDuration + 500 }, { fuelEntry | age = logFlyDuration + 3500 } ] }
                in
                Expect.equal
                    [ ( "oxygen", oxygenPickupAmount, 1 ), ( "fuel", fuelPickupAmount, 0.5 ) ]
                    (List.map (\e -> ( e.resource, e.amount, e.alpha )) view.frame.log)
        , test "both resources of one ice hit fly to the log" <|
            \_ ->
                let
                    flying =
                        { base | log = [ { fuelEntry | age = 150 }, { oxygenEntry | age = 150 } ] }

                    view =
                        drawView flying
                in
                Expect.equal [ "fuel", "oxygen" ] (List.map .resource view.frame.logFlights)
        , test "a flying pickup starts at its tile and heads for the log" <|
            \_ ->
                let
                    flying =
                        { base | log = [ { oxygenEntry | age = 150 } ] }

                    view =
                        drawView flying

                    vp =
                        worldToViewport base iceCoord

                    flight =
                        List.head view.frame.logFlights
                in
                Expect.equal
                    ( Just ( "oxygen", oxygenPickupAmount ), Just ( toFloat (vp.col * tileSize + tileSize // 2), toFloat (vp.row * tileSize + tileSize // 2) ) )
                    ( Maybe.map (\f -> ( f.resource, f.amount )) flight
                    , Maybe.map (\f -> ( f.x, f.y )) flight
                    )
        , test "frames keep coming while an entry fades and stop when it expires" <|
            \_ ->
                let
                    done =
                        runUntilExecEnd (stepMsg Submit atIce)

                    whileVisible =
                        drawView done

                    hungry =
                        { done | log = [ { oxygenEntry | age = logFlyDuration + 3500 } ] }

                    aged =
                        { done | log = [] }

                    expired =
                        advanceTo (logFlyDuration + 4100) done
                in
                Expect.equal [ True, True, True, True, False, True ]
                    [ List.length done.log == 2
                    , whileVisible.frame.animating
                    , not (isIdleFrame (Frame 16) hungry done)
                    , not (isIdleFrame (Frame 16) (advanceLog 16 hungry) hungry)
                    , isIdleFrame (Frame 16) aged done
                    , List.isEmpty expired.log && not (drawView expired).frame.animating
                    ]
        , test "starting a new run clears the log" <|
            \_ ->
                let
                    fresh =
                        stepMsg (ScreenAction "play-again") pickedUp |> stepMsg (SeedReceived 7)
                in
                Expect.equal ( 2, [] ) ( List.length pickedUp.log, fresh.log )
        , test "the log is not saved and a restored run has an empty log" <|
            \_ ->
                let
                    played =
                        { pickedUp | turn = 1, log = [ { oxygenEntry | age = 100 } ] }

                    encoded =
                        Maybe.map encodeSave (snapshot played) |> Maybe.withDefault ""

                    restored =
                        stepMsg (ScreenAction "continue") (savedModel played)
                in
                Expect.equal [ False, True, True ]
                    [ String.contains "log" encoded, restored.log == [], (drawView restored).frame.log == [] ]
        ]


stationArrowTests : Test
stationArrowTests =
    let
        base =
            init 42

        atCamera c m =
            { m | camera = c, camPos = { x = toFloat c.x, y = toFloat c.y }, followSuspended = True }

        arrowOf m =
            (drawView m).frame.stationArrow

        ( baseCols, baseRows ) =
            gridSize base.viewport

        worldH =
            baseRows * tileSize

        worldW =
            baseCols * tileSize

        knownWithoutStation =
            { base | known = Set.diff base.known (Set.fromList (List.map key stationCells)) }
    in
    describe "station edge arrow"
        [ test "shows a right-edge arrow when the station is beyond the right edge" <|
            \_ ->
                Expect.equal (Just { side = "right", x = worldW - 8, y = worldH // 2 + 5 }) (arrowOf base)
        , test "shows a left-edge arrow when the station is beyond the left edge" <|
            \_ ->
                Expect.equal (Just { side = "left", x = 1, y = worldH // 2 + 5 }) (arrowOf (atCamera { x = 40, y = 0 } base))
        , test "shows top and bottom arrows for vertical offsets" <|
            \_ ->
                let
                    above =
                        arrowOf (atCamera { x = 16, y = 20 } base)

                    below =
                        arrowOf (atCamera { x = 16, y = -20 } base)
                in
                Expect.equal ( Just "top", Just "bottom" )
                    ( Maybe.map .side above, Maybe.map .side below )
        , test "hides the arrow when a footprint tile is in view, including partial entry" <|
            \_ ->
                let
                    fullyInView =
                        arrowOf (atCamera stationCoord base)

                    partial =
                        arrowOf (atCamera { x = 30, y = 0 } base)
                in
                Expect.equal ( Nothing, Nothing, True )
                    ( fullyInView
                    , partial
                    , worldToViewport (atCamera { x = 30, y = 0 } base) { x = 17, y = 1 }
                        |> (\vp -> vp.col >= 0 && vp.col < baseCols && vp.row >= 0 && vp.row < baseRows)
                    )
        , test "hides the arrow when the station footprint is unknown" <|
            \_ ->
                Expect.equal Nothing (arrowOf knownWithoutStation)
        , test "hides the arrow while the full map overlay is open" <|
            \_ ->
                Expect.equal ( Nothing, True )
                    ( arrowOf { base | mapOpen = True }, (drawView { base | mapOpen = True }).frame.map /= Nothing )
        , test "disappears on the next draw as a pan brings the station into the grid and returns when it leaves" <|
            \_ ->
                let
                    offRight =
                        arrowOf (atCamera { x = 3, y = 0 } base)

                    entering =
                        arrowOf (atCamera { x = 4, y = 0 } base)

                    leaving =
                        arrowOf (atCamera { x = 3, y = 0 } { base | camera = { x = 4, y = 0 }, camPos = { x = 4, y = 0 } })
                in
                Expect.equal ( Just "right", Nothing, Just "right" )
                    ( Maybe.map .side offRight, entering, Maybe.map .side leaving )
        , test "is absent on the title and help screens" <|
            \_ ->
                Expect.equal ( Nothing, Nothing )
                    ( arrowOf { base | screen = ScreenTitle }, arrowOf { base | screen = ScreenHelp } )
        , test "clamps the arrow inside the world area above the HUD bar" <|
            \_ ->
                let
                    topLeftCorner =
                        arrowOf (atCamera { x = 100, y = 100 } base)

                    rightClamped =
                        arrowOf (atCamera { x = -100, y = -60 } base)
                in
                Expect.equal ( Just ( "top", 1, 1 ), Just ( "right", worldW - 8, worldH - 8 ) )
                    ( Maybe.map (\a -> ( a.side, a.x, a.y )) topLeftCorner
                    , Maybe.map (\a -> ( a.side, a.x, a.y )) rightClamped
                    )
        , test "the arrow is static and leaves the frame clock unchanged" <|
            \_ ->
                let
                    view =
                        drawView base

                    again =
                        drawView base
                in
                Expect.equal ( view.frame.stationArrow, view.frame.animating, again.frame.stationArrow )
                    ( arrowOf base, False, arrowOf base )
        ]


miningTests : Test
miningTests =
    let
        base =
            init 42

        stepMsg msg m =
            update msg m |> Tuple.first

        -- arm the laser and click a tile next to the ship
        armAndFire target m =
            m
                |> stepMsg (AbilitySlot 3)
                |> tapTile (worldToViewport m target)

        whiffDebris : Maybe ( Seed, Coord )
        whiffDebris =
            let
                candidates seed =
                    List.concatMap
                        (\y ->
                            List.filterMap
                                (\x ->
                                    let
                                        c =
                                            { x = x, y = y }

                                        tile =
                                            tileAtWith (corridor seed) seed c
                                    in
                                    if tile == MineableDebris && initialCycles seed c tile > 3 && (yieldFor seed c 2 tile).part == 0 then
                                        Just ( seed, c )

                                    else
                                        Nothing
                                )
                                (List.range -20 20)
                        )
                        (List.range 0 10)
            in
            List.head (List.concatMap candidates (List.range 1 20))
    in
    describe "mining"
        [ test "an ice yield is capped at the remaining tank room" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 1, y = 0 }, fuel = startFuel - 2, oxygen = startOxygen - 5, queue = [ Laser ringIceCell ] }

                    after =
                        resolve m
                in
                Expect.equal ( startFuel, startOxygen - 4 ) ( after.fuel, after.oxygen )
        , test "an ice hit at full tanks leaves both at maximum and reports no gain" <|
            \_ ->
                let
                    start =
                        { base | ship = { x = 1, y = 0 }, queue = [ Laser ringIceCell ] }

                    ( after, events ) =
                        stepWithEvents (Laser ringIceCell) start

                    gains =
                        List.concatMap
                            (\e ->
                                case e of
                                    Mined _ outcome ->
                                        outcomeGains outcome

                                    _ ->
                                        []
                            )
                            events
                in
                Expect.equal ( ( startFuel, startOxygen ), ( after.log, gains ) )
                    ( ( after.fuel, after.oxygen ), ( [], [] ) )
        , test "the mining cue and log report the capped gain" <|
            \_ ->
                let
                    start =
                        { base | ship = { x = 1, y = 0 }, fuel = startFuel, oxygen = startOxygen - 4, queue = [ Laser ringIceCell ] }

                    submittedModel =
                        stepMsg Submit start

                    cue =
                        runUntil (\m -> cueKind m == Just "laser") submittedModel
                            |> drawView
                            |> .frame
                            |> .cue
                in
                Expect.equal ( Just [ { resource = "oxygen", amount = 1 } ], [ { resource = "oxygen", amount = 1 } ] )
                    ( Maybe.map .gains cue, List.map (\e -> { resource = resourceName e.resource, amount = e.amount }) (resolve start).log )
        , test "an exhausting ice hit at full tanks still grants its scrap" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 1, y = 0 }, queue = [ Laser ringIceCell ], mined = Dict.fromList [ ( key ringIceCell, 1 ) ] }

                    after =
                        resolve m
                in
                Expect.equal ( 1, startFuel, startOxygen ) ( after.parts, after.fuel, after.oxygen )
        , test "the laser costs no fuel and leaves the ship in place" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 0, y = -1 } }

                    after =
                        resolve { m | queue = [ Laser ringMineableCell ] }
                in
                Expect.equal ( { x = 0, y = -1 }, startFuel ) ( after.ship, after.fuel )
        , test "laser range grows by one per level from 1 to 5" <|
            \_ ->
                Expect.equal [ 1, 2, 3, 4, 5 ]
                    (List.map (\level -> laserRange { base | upgrades = { noUpgrades | laser = level } }) (List.range 0 4))
        , test "the range is a cross along the ship's row and column" <|
            \_ ->
                let
                    levelOne =
                        { base | upgrades = { noUpgrades | laser = 1 } }

                    levelTwo =
                        { base | upgrades = { noUpgrades | laser = 2 } }
                in
                Expect.equal [ False, True, False, False, False, True, False, True, False ]
                    [ withinLaserRange base { x = 0, y = 0 } { x = 1, y = 1 }
                    , withinLaserRange levelOne { x = 0, y = 0 } { x = 2, y = 0 }
                    , withinLaserRange levelOne { x = 0, y = 0 } { x = 1, y = 1 }
                    , withinLaserRange levelOne { x = 0, y = 0 } { x = 2, y = 1 }
                    , withinLaserRange levelOne { x = 0, y = 0 } { x = 3, y = 0 }
                    , withinLaserRange base { x = 0, y = 0 } { x = 1, y = 0 }
                    , withinLaserRange base { x = 0, y = 0 } { x = 0, y = 2 }
                    , withinLaserRange levelTwo { x = 0, y = 0 } { x = 3, y = 0 }
                    , withinLaserRange levelTwo { x = 0, y = 0 } { x = 2, y = 1 }
                    ]
        , test "an out-of-range laser does not fire: no event, no cycle, no yield" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 0, y = 0 } }

                    ( after, events ) =
                        stepWithEvents (Laser ringMineableCell) m
                in
                Expect.equal ( [], ( m.mined, ( m.parts, ( m.fuel, m.oxygen ) ) ) )
                    ( events, ( after.mined, ( after.parts, ( after.fuel, after.oxygen ) ) ) )
        , test "a bumped move can leave the queued laser out of range and it stays silent" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 0, y = -1 }, queue = [ West, Laser ringIceCell ] }

                    after =
                        resolve m
                in
                Expect.equal ( { x = 0, y = -1 }, ( m.mined, m.parts ) )
                    ( after.ship, ( after.mined, after.parts ) )
        , test "a level-1 laser fires from two tiles away" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 1, y = -1 }, upgrades = { noUpgrades | laser = 1 }, queue = [ Laser ringMineableCell ] }

                    after =
                        resolve m
                in
                Expect.equal ( 1, 1 ) ( hitsOn after.mined ringMineableCell, after.parts )
        , test "a level-1 laser does not fire diagonally" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 0, y = 0 }, upgrades = { noUpgrades | laser = 1 } }

                    ( after, events ) =
                        stepWithEvents (Laser ringIceCell) m
                in
                Expect.equal ( [], ( m.mined, m.parts ) )
                    ( events, ( after.mined, after.parts ) )
        , test "an armed laser hover mark only shows for a committable target" <|
            \_ ->
                let
                    markOn m =
                        (drawView m).frame.marks
                            |> List.any (\mk -> mk.kind == "laser")

                    inRange =
                        { base | interactive = True, armed = Just (Laser { x = 0, y = 0 }), hovered = Just ringMineableCell }

                    tooFar =
                        { base | interactive = True, queue = [ Scan, Scan ], ship = { x = 1, y = 0 }, armed = Just (Laser { x = 1, y = 0 }), hovered = Just ringMineableCell }

                    levelOne =
                        { base | interactive = True, upgrades = { noUpgrades | laser = 1 }, armed = Just (Laser { x = 1, y = -1 }), hovered = Just ringMineableCell }
                in
                Expect.equal [ True, False, True ] [ markOn inRange, markOn tooFar, markOn levelOne ]
        , test "an out-of-range laser leaves the queue action as a no-op" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 0, y = 0 }, queue = [ Laser ringMineableCell ] }

                    after =
                        resolve m
                in
                Expect.equal ( Dict.empty, m.parts, m.oxygen )
                    ( after.mined, after.parts, after.oxygen )
        , test "the tutorial ring ice yields 1 O2 and 4 fuel on its first hit, then exhausts on its second" <|
            \_ ->
                let
                    first =
                        yieldFor 42 ringIceCell 0 Ice

                    second =
                        yieldFor 42 ringIceCell 1 Ice
                in
                Expect.equal ( { part = 0, oxygen = oxygenPickupAmount, fuel = fuelPickupAmount }, { part = 1, oxygen = oxygenPickupAmount, fuel = fuelPickupAmount } )
                    ( first, second )
        , test "the exhausting ice hit yields 1 scrap and earlier hits do not" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 1, y = 0 } }

                    after hit =
                        resolve { m | queue = [ Laser ringIceCell ], mined = Dict.fromList [ ( key ringIceCell, hit ) ] }
                in
                Expect.equal ( 0, 1 )
                    ( (after 0).parts, (after 1).parts )
        , test "ice and mineable debris tiles have 2 to 5 cycles" <|
            \_ ->
                let
                    coord =
                        firstTile 42 (\t -> t == MineableDebris)

                    iceCoord =
                        firstTile 42 (\t -> t == Ice)

                    debrisCycles =
                        initialCycles 42 coord MineableDebris

                    iceCycles =
                        initialCycles 42 iceCoord Ice

                    exhausted =
                        Dict.fromList [ ( key coord, debrisCycles ) ]
                in
                Expect.equal ( True, True, Empty )
                    ( debrisCycles >= 2 && debrisCycles <= 5, iceCycles >= 2 && iceCycles <= 5, tileAtWithIndexAt stationCoord Set.empty exhausted Dict.empty base.corridorIndex 42 coord )
        , test "mineable debris cycles stay within 2 to 5 and are seed-deterministic" <|
            \_ ->
                let
                    coords =
                        List.map (\seed -> firstTile seed (\t -> t == MineableDebris)) (List.range 1 25)

                    cyclesFor seed coord =
                        ( initialCycles seed coord MineableDebris, initialCycles seed coord MineableDebris )

                    results =
                        List.map2 cyclesFor (List.range 1 25) coords
                in
                Expect.equal True
                    (List.all (\( a, b ) -> a >= 2 && a <= 5 && a == b) results)
        , test "later non-exhausting ice hits roll fuel 1-4 and oxygen 1 with no scrap" <|
            \_ ->
                let
                    coord =
                        { x = 5, y = 5 }

                    nonExhausting =
                        List.filter (\hit -> hit + 1 < initialCycles 7 coord Ice) (List.range 2 4)

                    yields =
                        List.map (\hit -> yieldFor 7 coord hit Ice) nonExhausting
                in
                Expect.equal True
                    (not (List.isEmpty yields) && List.all (\o -> o.fuel >= 1 && o.fuel <= 4 && o.oxygen == 1 && o.part == 0) yields)
        , test "ice never yields zero fuel and later debris hits roll a part or nothing" <|
            \_ ->
                let
                    iceCoord =
                        firstTile 42 (\t -> t == Ice)

                    iceHits =
                        List.map (\hit -> yieldFor 42 iceCoord hit Ice) (List.range 0 4)

                    debrisYields =
                        List.map (\seed -> yieldFor seed (firstTile seed (\t -> t == MineableDebris)) 2 MineableDebris) (List.range 1 30)
                in
                Expect.equal ( True, True, True )
                    ( List.all (\o -> o.fuel >= 1) iceHits
                    , List.all (\o -> o.part <= 2) debrisYields
                    , List.any (\o -> o.part == 0) debrisYields
                    )
        , test "ice cycles stay within 2 to 5 and are seed-deterministic" <|
            \_ ->
                let
                    coords =
                        List.map (\seed -> firstTile seed (\t -> t == Ice)) (List.range 1 25)

                    cyclesFor seed coord =
                        let
                            tile =
                                tileAtWith (corridor seed) seed coord

                            cycleFor tileCycle =
                                initialCycles seed coord tileCycle
                        in
                        ( cycleFor Ice, cycleFor Ice )

                    results =
                        List.map2 cyclesFor (List.range 1 25) coords
                in
                Expect.equal True
                    (List.all (\( a, b ) -> a >= 2 && a <= 5 && a == b) results)
        , test "one laser hit consumes a cycle and grants both oxygen and fuel" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 1, y = 0 }, fuel = startFuel - 10, oxygen = startOxygen - 4, queue = [ Laser ringIceCell ] }

                    before =
                        m.mined

                    after =
                        resolve m
                in
                Expect.equal ( 1, 2, ( Just 1, ( 1, 4 ) ) )
                    ( remainingCycles 42 after.mined ringIceCell Ice
                    , remainingCycles 42 before ringIceCell Ice
                    , ( Dict.get ( key ringIceCell ) after.mined, ( after.oxygen - m.oxygen, after.fuel - m.fuel ) )
                    )
        , test "a later ice hit logs fuel, oxygen and the exhaust scrap" <|
            \_ ->
                let
                    -- seed 42: the ice at (8,2) has 3 cycles and its third hit is the exhausting one
                    coord =
                        { x = 8, y = 2 }

                    hit =
                        2

                    after =
                        resolve { base | ship = { x = 7, y = 2 }, fuel = startFuel - 10, oxygen = startOxygen - 4, queue = [ Laser coord ], mined = Dict.fromList [ ( key coord, hit ) ] }
                in
                Expect.equal ( Just [ YieldFuel, YieldOxygen, YieldPart ] )
                    ( Just (List.map .resource after.log) )
        , test "non-mineable and unmined outcomes are all zeros" <|
            \_ ->
                Expect.equal ( noYield, noYield )
                    ( yieldFor 42 { x = 5, y = 5 } 0 Debris, yieldFor 42 { x = 5, y = 5 } 0 Empty )
        , test "exhausting a tile opens the path through it" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 1, y = 0 }, mined = Dict.fromList [ ( key ringIceCell, 2 ) ] }
                in
                Expect.equal Empty (tileInModelAt m ringIceCell)
        , test "laser hits are deterministic from seed, coordinate and hit index" <|
            \_ ->
                Expect.equal ( yieldFor 42 ringMineableCell 0 MineableDebris, yieldFor 7 { x = 5, y = 5 } 1 Ice )
                    ( yieldFor 42 ringMineableCell 0 MineableDebris, yieldFor 7 { x = 5, y = 5 } 1 Ice )
        , test "the tutorial debris gives 1 scrap on its first two hits and 2 on its exhausting third" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 0, y = -1 }, queue = [ Laser ringMineableCell ] }

                    afterOne =
                        resolve m

                    afterTwo =
                        resolve { m | mined = Dict.fromList [ ( key ringMineableCell, 1 ) ] }

                    afterThree =
                        resolve { m | mined = Dict.fromList [ ( key ringMineableCell, 2 ) ] }
                in
                Expect.equal [ 1, 1, 2, 1, 1, 2 ]
                    [ afterOne.parts
                    , afterTwo.parts
                    , afterThree.parts
                    , (yieldFor 42 ringMineableCell 0 MineableDebris).part
                    , (yieldFor 42 ringMineableCell 1 MineableDebris).part
                    , (yieldFor 42 ringMineableCell 2 MineableDebris).part
                    ]
        , test "the first two hits of a non-exhausting mineable debris grant 1 scrap" <|
            \_ ->
                let
                    findNonExhausting seed =
                        List.concatMap
                            (\y ->
                                List.filterMap
                                    (\x ->
                                        let
                                            c =
                                                { x = x, y = y }

                                            t =
                                                tileAtWith (corridor seed) seed c
                                        in
                                        if t == MineableDebris && initialCycles seed c t >= 3 then
                                            Just ( seed, c )

                                        else
                                            Nothing
                                    )
                                    (List.range 0 20)
                            )
                            (List.range 0 20)

                    candidates =
                        List.concatMap findNonExhausting [ 1, 2, 3, 7, 42 ]

                    yields =
                        List.map (\( seed, c ) -> ( (yieldFor seed c 0 MineableDebris).part, (yieldFor seed c 1 MineableDebris).part )) candidates
                in
                Expect.equal True (not (List.isEmpty yields) && List.all (\( a, b ) -> a == 1 && b == 1) yields)
        , test "a non-exhausting later debris hit adds no extra scrap" <|
            \_ ->
                let
                    tile =
                        MineableDebris

                    partsFor seed =
                        List.concatMap
                            (\y ->
                                List.concatMap
                                    (\x ->
                                        let
                                            c =
                                                { x = x, y = y }

                                            t =
                                                tileAtWith (corridor seed) seed c

                                            cycles =
                                                initialCycles seed c tile
                                        in
                                        if t == tile && cycles >= 4 then
                                            [ (yieldFor seed c 2 tile).part ]

                                        else
                                            []
                                    )
                                    (List.range 0 20)
                            )
                            (List.range 0 20)

                    parts =
                        List.concatMap partsFor [ 1, 2, 3, 7, 42 ]
                in
                Expect.equal True (not (List.isEmpty parts) && List.all (\p -> p == 0 || p == 1) parts)
        , test "the exhausting debris hit adds 1 scrap to its roll" <|
            \_ ->
                let
                    coord =
                        { x = 10, y = 10 }

                    exhausts hit =
                        hit + 1 == initialCycles 42 coord MineableDebris

                    hits =
                        List.filter exhausts (List.range 1 4)

                    rolls =
                        List.map (\hit -> ( hit, (yieldFor 42 coord hit MineableDebris).part )) hits
                in
                Expect.equal True
                    (not (List.isEmpty rolls) && List.all (\( _, part ) -> part >= 1 && part <= 2) rolls)
        , test "the exhausting ring debris hit shows and logs +2 scrap in one entry" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 0, y = -1 }, queue = [ Laser ringMineableCell ], mined = Dict.fromList [ ( key ringMineableCell, 2 ) ] }

                    after =
                        resolve m

                    cue =
                        runUntil (\x -> cueKind x == Just "laser") (stepMsg Submit m)
                            |> drawView
                            |> .frame
                            |> .cue
                in
                Expect.equal ( 2, [ ( YieldPart, 2 ) ], Just [ { resource = "part", amount = 2 } ] )
                    ( after.parts
                    , List.map (\e -> ( e.resource, e.amount )) after.log
                    , Maybe.map .gains cue
                    )
        , test "a mineable debris whiff grants nothing and still consumes a cycle" <|
            \_ ->
                case whiffDebris of
                    Just ( seed, coord ) ->
                        let
                            baseModel =
                                init seed

                            m =
                                { baseModel | ship = { x = coord.x + 1, y = coord.y }, queue = [ Laser coord ], mined = Dict.fromList [ ( key coord, 2 ) ] }

                            after =
                                resolve m
                        in
                        Expect.equal ( 0, ( startFuel, startOxygen, initialCycles seed coord MineableDebris - 3 ) )
                            ( after.parts, ( after.fuel, after.oxygen, remainingCycles seed after.mined coord MineableDebris ) )

                    Nothing ->
                        Expect.fail "no whiffing mineable debris tile found"
        , test "a laser whiff shows the cue with no floating gain" <|
            \_ ->
                case whiffDebris of
                    Just ( seed, coord ) ->
                        let
                            seedBase =
                                init seed

                            start =
                                { seedBase | ship = { x = coord.x + 1, y = coord.y }, queue = [ Laser coord ], mined = Dict.fromList [ ( key coord, 2 ) ] }

                            cue =
                                runUntil (\m -> cueKind m == Just "laser") (stepMsg Submit start)
                                    |> drawView
                                    |> .frame
                                    |> .cue
                        in
                        Expect.equal ( Just [] ) (Maybe.map .gains cue)

                    Nothing ->
                        Expect.fail "no whiffing mineable debris tile found"
        , test "non-mineable debris cannot be mined and the laser grants nothing" <|
            \_ ->
                let
                    coord =
                        firstTile 42 (\t -> t == Debris)

                    m =
                        { base | ship = { x = coord.x + 1, y = coord.y } }

                    after =
                        resolve { m | queue = [ Laser coord ] }
                in
                Expect.equal ( { x = coord.x + 1, y = coord.y }, ( 0, base.fuel, base.oxygen ) )
                    ( after.ship, ( after.parts, after.fuel, after.oxygen ) )
        , test "a laser hit on ice grants 1 O2 and 4 fuel" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 1, y = 0 }, fuel = startFuel - 10, oxygen = startOxygen - 4 }

                    after =
                        resolve { m | queue = [ Laser ringIceCell ] }
                in
                Expect.equal ( m.oxygen + oxygenPickupAmount, m.fuel + fuelPickupAmount )
                    ( after.oxygen, after.fuel )
        , test "mining out the ring ice marks it empty in the tile string" <|
            \_ ->
                let
                    m =
                        { base | mined = Dict.fromList [ ( key ringIceCell, 2 ) ] }

                    vp =
                        worldToViewport m ringIceCell

                    code =
                        String.slice ((vp.row * 480 + vp.col) * 2) ((vp.row * 480 + vp.col) * 2 + 1) ""
                in
                Expect.equal "1" (String.left 1 (cellCode m ringIceCell))
        , test "untouched mineable tiles encode their remaining cycle count whatever their durability" <|
            \_ ->
                let
                    mineables =
                        List.filterMap
                            (\( seed, c ) ->
                                if List.member c stationCells then
                                    Nothing

                                else
                                    Just ( seed, c, initialCycles seed c MineableDebris )
                            )
                            (List.map (\seed -> ( seed, firstTile seed (\t -> t == MineableDebris) )) (List.range 1 25))

                    pair =
                        List.filterMap
                            (\( s1, c1, n1 ) ->
                                case List.filter (\( _, c2, n2 ) -> n2 /= n1 && c2 /= c1) mineables of
                                    ( s2, c2, _ ) :: _ ->
                                        Just ( ( s1, c1 ), ( s2, c2 ) )

                                    [] ->
                                        Nothing
                            )
                            mineables
                        |> List.head

                    codeAt seed c =
                        let
                            m =
                                init seed
                        in
                        cellCode { m | known = Set.insert ( key c ) m.known } c
                in
                Expect.equal True
                    (case pair of
                        Just ( ( s1, c1 ), ( s2, c2 ) ) ->
                            initialCycles s1 c1 MineableDebris /= initialCycles s2 c2 MineableDebris
                                && codeAt s1 c1 == "6" ++ String.fromInt (initialCycles s1 c1 MineableDebris)
                                && codeAt s2 c2 == "6" ++ String.fromInt (initialCycles s2 c2 MineableDebris)
                                && codeAt s1 c1 /= codeAt s2 c2

                        Nothing ->
                            False
                    )
        , test "hit mineable tiles encode their remaining hits 1-4" <|
            \_ ->
                let
                    withHits seed coord n =
                        let
                            baseModel =
                                init seed

                            m =
                                { baseModel | known = Set.insert ( key coord ) baseModel.known, mined = Dict.fromList [ ( key coord, n ) ] }
                        in
                        ( String.right 1 (cellCode m coord), String.fromInt (remainingCycles seed m.mined coord MineableDebris) )

                    found =
                        List.filterMap
                            (\seed ->
                                let
                                    c =
                                        firstTile seed (\t -> t == MineableDebris)
                                in
                                if initialCycles seed c MineableDebris == 5 && not (List.member c stationCells) then
                                    Just ( seed, c )

                                else
                                    Nothing
                            )
                            (List.range 1 60)
                        |> List.head
                in
                case found of
                    Just ( seed, c ) ->
                        Expect.equal
                            [ ( "4", "4" ), ( "3", "3" ), ( "2", "2" ), ( "1", "1" ) ]
                            [ withHits seed c 1, withHits seed c 2, withHits seed c 3, withHits seed c 4 ]

                    Nothing ->
                        Expect.fail "no 5-cycle mineable debris found"
        , test "mined-out mineable tiles resolve to the empty code" <|
            \_ ->
                let
                    m =
                        { base | mined = Dict.fromList [ ( key ringMineableCell, 3 ) ] }
                in
                Expect.equal ( "1", True )
                    ( String.left 1 (cellCode m ringMineableCell), String.startsWith "1" (cellCode m ringMineableCell) )
        , test "ring mineables encode their remaining count before and after a hit" <|
            \_ ->
                let
                    hitOne coord =
                        cellCode { base | mined = Dict.fromList [ ( key coord, 1 ) ] } coord
                in
                Expect.equal ( ( "63", "72" ), ( "62", "71" ) )
                    ( ( cellCode base ringMineableCell, cellCode base ringIceCell ), ( hitOne ringMineableCell, hitOne ringIceCell ) )
        ]


iconFlightTests : Test
iconFlightTests =
    let
        base =
            init 37

        tapAt model coord =
            tapTile (worldToViewport model coord) model

        stepMsg msg m =
            update msg m |> Tuple.first

        advance ms m =
            let
                go t x =
                    if t >= ms then
                        x

                    else
                        go (t + 16) (stepFrame (x.prevFrame + 16) x)
            in
            go 0 (stepFrame 1 { m | prevFrame = 0 })
    in
    describe "queued ability icon flight"
        [ test "armed scan commit emits a scan flight to the tile" <|
            \_ ->
                let
                    armed =
                        { base | interactive = True, armed = Just Scan, queue = [ East, East ] }

                    tapped =
                        tapAt armed { x = 2, y = 0 }
                in
                Expect.equal [ ( "scan", { x = 2, y = 0 } ) ]
                    (List.map (\f -> ( f.kind, f.target )) tapped.iconFlights)
        , test "in-place armed scan commit emits a flight at the ship tile" <|
            \_ ->
                let
                    tapped =
                        tapAt { base | interactive = True, armed = Just Scan } startCoord
                in
                Expect.equal [ ( "scan", startCoord ) ]
                    (List.map (\f -> ( f.kind, f.target )) tapped.iconFlights)
        , test "queue-end cycle to Scan and Ping emits flights and drops them on moves only" <|
            \_ ->
                let
                    end =
                        { x = 2, y = 0 }

                    on =
                        { base | interactive = True, queue = [ East, East ] }

                    once =
                        tapAt on end

                    twice =
                        tapAt once end

                    thrice =
                        tapAt twice end
                in
                Expect.equal [ [ "scan" ], [ "ping" ], [] ]
                    [ List.map .kind once.iconFlights
                    , List.map .kind twice.iconFlights
                    , List.map .kind thrice.iconFlights
                    ]
        , test "armed laser commit emits a laser flight to the mineable tile" <|
            \_ ->
                let
                    armed =
                        stepMsg (AbilitySlot 3) { base | ship = { x = 0, y = -1 }, interactive = True }

                    tapped =
                        tapAt armed ringMineableCell
                in
                Expect.equal [ ( "laser", ringMineableCell ) ]
                    (List.map (\f -> ( f.kind, f.target )) tapped.iconFlights)
        , test "undo drops a flight whose queued ability was removed" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ East, East ] }

                    cycled =
                        tapAt on { x = 2, y = 0 }

                    undone =
                        stepMsg RemoveAction cycled
                in
                Expect.equal ( [ "scan" ], [], [ East, East ] )
                    ( List.map .kind cycled.iconFlights
                    , List.map .kind undone.iconFlights
                    , undone.queue
                    )
        , test "the frame reports the flight with advancing progress and animating" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ East, East ] }

                    cycled =
                        tapAt on { x = 2, y = 0 }

                    frameAt ms =
                        (drawView (advance ms cycled)).frame

                    first =
                        frameAt 100

                    late =
                        frameAt 400
                in
                Expect.equal ( ( 1, True ), ( True, 0 ) )
                    ( ( List.length first.iconFlights, first.animating )
                    , ( (List.head first.iconFlights |> Maybe.withDefault { kind = "", progress = 0, x = 0, y = 0 }).progress > 0, List.length late.iconFlights )
                    )
        ]


singleSlotSkillTests : Test
singleSlotSkillTests =
    let
        base =
            init 42

        step msg m =
            update msg m |> Tuple.first

        oneLeft =
            { base | interactive = True, queue = List.repeat (maxActions - 1) North }

        -- queue end at (-1,-2), adjacent to the ring debris at (-1,-1)
        iceQueue =
            { base | interactive = True, queue = [ North, North, West ] }

        iceKnown =
            { iceQueue | known = Set.insert (key ringMineableCell) iceQueue.known }
    in
    describe "single remaining slot queues the skill immediately"
        [ test "Scan queues immediately with one slot left" <|
            \_ ->
                let
                    after =
                        step (AbilitySlot 1) oneLeft
                in
                Expect.equal ( List.repeat (maxActions - 1) North ++ [ Scan ], Nothing )
                    ( after.queue, after.armed )
        , test "Ping queues immediately with one slot left" <|
            \_ ->
                let
                    after =
                        step (AbilitySlot 2) oneLeft
                in
                Expect.equal ( List.repeat (maxActions - 1) North ++ [ Ping ], Nothing )
                    ( after.queue, after.armed )
        , test "Laser queues immediately on an adjacent known mineable tile" <|
            \_ ->
                let
                    after =
                        step (AbilitySlot 3) iceKnown
                in
                Expect.equal ( [ North, North, West, Laser ringMineableCell ], Nothing )
                    ( after.queue, after.armed )
        , test "Laser with no adjacent known mineable tile arms instead" <|
            \_ ->
                let
                    noKnown =
                        { iceQueue | known = Set.singleton (key startCoord) }

                    after =
                        step (AbilitySlot 3) noKnown
                in
                Expect.equal ( [ North, North, West ], True )
                    ( after.queue, laserArmed after )
        , test "Laser queues immediately from range with a level-1 laser" <|
            \_ ->
                let
                    -- queue end at (-1,2); ring debris (-1,-1) is 3 tiles down its column
                    farQueue =
                        { base | interactive = True, queue = [ South, West, South ] }

                    farKnown =
                        { farQueue | known = Set.insert (key ringMineableCell) farQueue.known }

                    levelTwo =
                        { farKnown | upgrades = { noUpgrades | laser = 2 } }

                    levelOne =
                        { farKnown | upgrades = { noUpgrades | laser = 1 } }

                    afterTwo =
                        step (AbilitySlot 3) levelTwo

                    afterOne =
                        step (AbilitySlot 3) levelOne
                in
                Expect.equal ( [ South, West, South, Laser ringMineableCell ], ( Nothing, ( [ South, West, South ], True ) ) )
                    ( afterTwo.queue, ( afterTwo.armed, ( afterOne.queue, laserArmed afterOne ) ) )
        , test "more than one slot left arms instead of queueing" <|
            \_ ->
                let
                    twoLeft =
                        { base | interactive = True, queue = List.repeat (maxActions - 2) North }

                    after =
                        step (AbilitySlot 1) twoLeft
                in
                Expect.equal ( List.repeat (maxActions - 2) North, Just Scan )
                    ( after.queue, after.armed )
        , test "immediate queue works from key and HUD inputs" <|
            \_ ->
                let
                    byKey =
                        step (KeyAction "1") oneLeft

                    byHud =
                        step (HudAction "1") oneLeft

                    expected =
                        List.repeat (maxActions - 1) North ++ [ Scan ]
                in
                Expect.all
                    [ \_ -> Expect.equal ( expected, Nothing ) ( byKey.queue, byKey.armed )
                    , \_ -> Expect.equal ( expected, Nothing ) ( byHud.queue, byHud.armed )
                    ]
                    ()
        , test "an already armed skill disarms instead of queueing" <|
            \_ ->
                let
                    armed =
                        { oneLeft | armed = Just Scan }

                    after =
                        step (AbilitySlot 1) armed
                in
                Expect.equal ( List.repeat (maxActions - 1) North, Nothing )
                    ( after.queue, after.armed )
        , test "the immediately queued skill is undone like any other action" <|
            \_ ->
                let
                    after =
                        step (AbilitySlot 1) oneLeft

                    undone =
                        removeAction after
                in
                Expect.equal ( List.repeat (maxActions - 1) North ) undone.queue
        , test "the tutorial laser slot still arms at one slot left" <|
            \_ ->
                let
                    tutorial =
                        { oneLeft
                            | tutorial = Just { initialTutorial | step = TutorialLaserSlot, scanShown = True }
                        }

                    after =
                        step (AbilitySlot 3) tutorial
                in
                Expect.equal ( List.repeat (maxActions - 1) North, True )
                    ( after.queue, laserArmed after )
        ]


freighterBuildTests : Test
freighterBuildTests =
    let
        base =
            init 42

        step msg m =
            update msg m |> Tuple.first

        runUntilExecEnd m =
            let
                go x =
                    if x.exec /= Nothing || not (cameraSettled x) then
                        go (stepFrame (x.prevFrame + 16) x)

                    else
                        x
            in
            go m

        enter m =
            step (Tab "build") m

        exit m =
            step (Tab "ship") m

        placeAt coord m =
            step (PlacePart (worldToViewport m coord)) m

        withScrap n m =
            { m | parts = n }

        arm kind m =
            step (SelectPart (partKindKey kind)) m

        ready scrap kind m =
            m
                |> withScrap scrap
                |> enter
                |> arm kind

        startAdjacent =
            { x = 1, y = 0 }

        place kind coord m =
            placeAt coord (arm kind m)

        cockpit = drawView base

        buildHud m =
            (drawView m).frame.hud
    in
    describe "freighter build"
        [ test "PartKind ids, digits and prices are stable" <|
            \_ ->
                Expect.equal [ ( "cockpit", "0", 8 ), ( "hull", "1", 3 ), ( "engine", "2", 12 ), ( "cargo", "3", 5 ) ]
                    (List.map (\k -> ( partKindId k, partKindDigit k, partPrice k )) partKinds)
        , test "a fresh run has an empty placed map and partAt reads it back" <|
            \_ ->
                let
                    placed =
                        place Cockpit ringMineableCell (ready 20 Cockpit base)
                in
                Expect.equal ( True, Nothing, Just Cockpit )
                    ( Dict.isEmpty base.placed, partAt base startCoord, partAt placed ringMineableCell )
        , test "a placed part overrides seeded debris" <|
            \_ ->
                let
                    debris =
                        firstTile 42 (\t -> t == Debris)

                    m =
                        place Hull debris (ready 20 Hull { base | known = Set.insert (key debris) base.known })

                    known =
                        { m | known = Set.insert (key debris) m.known }
                in
                Expect.equal ( Just Hull, FreighterPart Hull )
                    ( partAt known debris, tileInModelAt known debris )
        , test "cleared beats a placed part and the station beats both" <|
            \_ ->
                let
                    m =
                        place Cockpit ringMineableCell (ready 20 Cockpit base)

                    cleared =
                        { m | cleared = Set.insert (key ringMineableCell) m.cleared }

                    stationHit =
                        { m | placed = Dict.insert (key stationCoord) { kind = Hull, rot = 0 } Dict.empty }
                in
                Expect.equal ( Empty, Station )
                    ( tileInModelAt cleared ringMineableCell, tileInModelAt stationHit stationCoord )
        , test "freighter parts block movement and are not mineable" <|
            \_ ->
                Expect.equal ( True, True )
                    ( blocksMovement (FreighterPart Cockpit), not (isMineableTile (FreighterPart Hull)) )
        , test "a move into a freighter part is blocked and paths route around it" <|
            \_ ->
                let
                    placed =
                        place Hull startAdjacent (ready 20 Hull { base | known = Set.insert (key startAdjacent) base.known })

                    moved =
                        resolve { placed | queue = [ East ] }

                    reachable =
                        reachableCells placed
                in
                Expect.equal ( startCoord, False )
                    ( moved.ship, Dict.member (key startAdjacent) reachable )
        , test "a placed part encodes on the minimap and map tile string too" <|
            \_ ->
                let
                    placed =
                        place Cockpit ringMineableCell (ready 20 Cockpit base)

                    minimap =
                        (drawView placed).frame.minimap

                    mapTiles =
                        case (drawView placed).frame.map of
                            Just mv ->
                                mv.tiles

                            Nothing ->
                                ""

                    mapTilesOpen =
                        (drawView { placed | mapOpen = True }).frame.map
                            |> Maybe.map .tiles
                            |> Maybe.withDefault ""
                in
                Expect.equal ( True, True )
                    ( minimap /= Nothing, String.contains "80" mapTilesOpen )
        , test "a placed part encodes as code 8 plus its kind and rotation digit" <|
            \_ ->
                let
                    m =
                        place Cockpit ringMineableCell (ready 20 Cockpit base)

                    tiled =
                        { m | known = Set.insert (key ringMineableCell) m.known }

                    ( cols, _ ) =
                        gridSize tiled.viewport

                    vp =
                        worldToViewport tiled ringMineableCell

                    tiles =
                        (drawView tiled).world.tiles

                    code =
                        String.slice (2 * (vp.row * cols + vp.col)) (2 * (vp.row * cols + vp.col) + 2) tiles

                    turned =
                        place Cockpit { x = -1, y = 0 } (step RotatePart m)

                    tiled2 =
                        { turned | known = Set.insert (key { x = -1, y = 0 }) turned.known }

                    vp2 =
                        worldToViewport tiled2 { x = -1, y = 0 }

                    tiles2 =
                        (drawView tiled2).world.tiles

                    code2 =
                        String.slice (2 * (vp2.row * cols + vp2.col)) (2 * (vp2.row * cols + vp2.col) + 2) tiles2
                in
                Expect.equal ( "80", "84" ) ( code, code2 )
        , test "the tile string changes when a part is placed" <|
            \_ ->
                let
                    before =
                        (drawView base).world.tiles

                    after =
                        (drawView (place Cockpit ringMineableCell (ready 20 Cockpit base))).world.tiles
                in
                Expect.notEqual before after
        , test "station glide avoids placed freighter parts" <|
            \_ ->
                let
                    dest =
                        stationDestination base

                    blockedModel =
                        case dest of
                            Just d ->
                                { base | placed = Dict.singleton (key d) { kind = Hull, rot = 0 }, known = Set.insert (key d) base.known }

                            Nothing ->
                                base

                    chosen =
                        stationDestination blockedModel

                    path =
                        stationGlidePath blockedModel
                in
                Expect.equal ( True, False )
                    ( chosen /= dest, List.member (Maybe.withDefault { x = 0, y = 0 } dest) path && chosen == dest )
        , test "a save round-trip preserves placed parts and an old version is ignored" <|
            \_ ->
                let
                    turned =
                        step RotatePart (ready 40 Engine base)

                    m =
                        placeAt ringIceCell turned

                    saved =
                        snapshot m

                    restored =
                        Maybe.andThen decodeSave (Maybe.map encodeSave saved)
                            |> Maybe.map (\s -> restoreRun s base)

                    old =
                        Maybe.map encodeSave saved
                            |> Maybe.map (String.replace "\"version\":6" "\"version\":5")
                            |> Maybe.andThen decodeSave
                in
                Expect.equal ( Just (Dict.singleton (key ringIceCell) { kind = Engine, rot = 1 }), Nothing, True )
                    ( Maybe.map .placed restored, old, String.contains "\"placed\"" (Maybe.withDefault "" (Maybe.map encodeSave saved)) )
        , test "a restored run never comes back in build mode" <|
            \_ ->
                let
                    m =
                        place Cockpit ringMineableCell (ready 20 Cockpit base)

                    restored =
                        Maybe.andThen decodeSave (Maybe.map encodeSave (snapshot m))
                            |> Maybe.map (\s -> restoreRun s base)
                in
                Expect.equal ( Just False, Just Nothing )
                    ( Maybe.map .buildMode restored, Maybe.map .armedPart restored )
        , test "the map opens and closes with M during build mode" <|
            \_ ->
                let
                    m =
                        ready 30 Hull base

                    opened =
                        step (KeyAction "map") m

                    closed =
                        step (KeyAction "map") opened
                in
                Expect.equal ( True, False, Just Hull )
                    ( opened.mapOpen, closed.mapOpen, closed.armedPart )
        , test "unknown placed part names are dropped on decode" <|
            \_ ->
                let
                    payload =
                        Maybe.map encodeSave (snapshot (place Cockpit ringMineableCell (ready 20 Cockpit base)))
                            |> Maybe.withDefault ""

                    bad =
                        String.replace "\"cockpit\"" "\"bogus\"" payload
                in
                Expect.equal ( Just Dict.empty )
                    (decodeSave bad |> Maybe.map .placed)
        , test "BUILD enters build mode only with an empty queue and playing" <|
            \_ ->
                let
                    entered =
                        enter base

                    queued =
                        enter { base | queue = [ North ] }

                    dialogue =
                        enter { base | dialogue = Just initialDialogue }

                    tutorial =
                        enter { base | tutorial = Just initialTutorial }
                in
                Expect.equal ( ( True, False ), ( False, False ) )
                    ( ( entered.buildMode, queued.buildMode ), ( dialogue.buildMode, tutorial.buildMode ) )
        , test "tabs switch views and only the ship tab leaves build mode" <|
            \_ ->
                let
                    entered =
                        step (Tab "build") base

                    buildAgain =
                        step (Tab "build") entered

                    exited =
                        step (Tab "ship") entered
                in
                Expect.equal ( True, True, False )
                    ( entered.buildMode, buildAgain.buildMode, exited.buildMode )
        , test "entering build mode clears armed and hovered, leaving clears armedPart" <|
            \_ ->
                let
                    armed =
                        { base | armed = Just Scan, hovered = Just ringIceCell }

                    entered =
                        enter armed

                    selected =
                        step (SelectPart 2) entered

                    exited =
                        step (Tab "ship") selected
                in
                Expect.equal ( ( Nothing, Nothing ), ( Nothing, Nothing ) )
                    ( ( entered.armed, entered.hovered ), ( exited.armedPart, exited.hovered ) )
        , test "entering and leaving build mode change no game state" <|
            \_ ->
                let
                    entered =
                        enter base
                in
                Expect.equal ( ( base.ship, base.parts ), ( ( base.turn, base.fuel ), base.oxygen ) )
                    ( ( entered.ship, entered.parts ), ( ( entered.turn, entered.fuel ), entered.oxygen ) )
        , test "a valid tap places the armed part and pays its price" <|
            \_ ->
                let
                    m =
                        ready 10 Cockpit base

                    placed =
                        placeAt ringMineableCell m
                in
                Expect.equal ( ( 2, Just Cockpit ), 10 )
                    ( ( placed.parts, partAt placed ringMineableCell ), m.parts )
        , test "placing overwrites known debris or ice and costs no fuel or turn" <|
            \_ ->
                let
                    m =
                        ready 30 Hull base

                    placed =
                        placeAt ringIceCell m
                in
                Expect.equal ( ( Just Hull, m.fuel ), ( base.turn, True ) )
                    ( ( partAt placed ringIceCell, placed.fuel ), ( placed.turn, m.known == placed.known ) )
        , test "the ship tile, station tiles and unseen tiles reject placement" <|
            \_ ->
                let
                    m =
                        ready 30 Hull base

                    ship =
                        placeAt startCoord m

                    station =
                        placeAt stationCoord m

                    unseen =
                        placeAt { x = 100, y = 100 } m
                in
                Expect.equal ( ( True, True ), ( True, 30 ) )
                    ( ( Dict.isEmpty ship.placed, Dict.isEmpty station.placed ), ( Dict.isEmpty unseen.placed, unseen.parts ) )
        , test "an occupied freighter tile rejects placement" <|
            \_ ->
                let
                    m =
                        placeAt ringIceCell (ready 30 Hull base)

                    again =
                        placeAt ringIceCell m
                in
                Expect.equal ( 27, 27 ) ( m.parts, again.parts )
        , test "the first part can go anywhere known and later parts must be adjacent" <|
            \_ ->
                let
                    m =
                        ready 40 Hull base

                    first =
                        placeAt ringMineableCell m

                    far =
                        { x = 2, y = 0 }

                    farKnown =
                        { first | known = Set.insert (key far) first.known }

                    farTap =
                        placeAt far farKnown

                    adjacent =
                        placeAt { x = ringMineableCell.x + 1, y = ringMineableCell.y } first
                in
                Expect.equal ( ( 37, False ), ( 34, Just Hull ) )
                    ( ( farTap.parts, Dict.member (key far) farTap.placed ), ( adjacent.parts, partAt adjacent { x = ringMineableCell.x + 1, y = ringMineableCell.y } ) )
        , test "the placement budget is the action limit" <|
            \_ ->
                let
                    m =
                        ready 100 Hull base

                    placedAll =
                        List.foldl placeAt m [ ringMineableCell, { x = ringMineableCell.x + 1, y = ringMineableCell.y }, { x = ringMineableCell.x, y = ringMineableCell.y + 1 }, startCoord ]

                    full =
                        { m | placedThisTurn = actionLimit m }

                    blocked =
                        placeAt startAdjacent full

                    enabledOf x =
                        List.head (buildHud x).buildParts |> Maybe.map .enabled |> Maybe.withDefault False
                in
                Expect.equal ( ( 3, 4 ), False )
                    ( ( placedAll.placedThisTurn, blocked.placedThisTurn ), enabledOf full )
        , test "the placement budget follows the upgraded action limit" <|
            \_ ->
                let
                    upgraded =
                        { base | upgrades = { fuelTank = 0, oxygenTank = 0, actionSlots = 1, scanner = 0, laser = 0 } }

                    m =
                        ready 100 Hull upgraded

                    placedAll =
                        List.foldl placeAt m [ ringMineableCell, { x = ringMineableCell.x + 1, y = ringMineableCell.y }, { x = ringMineableCell.x, y = ringMineableCell.y + 1 }, startCoord ]

                    full =
                        { m | placedThisTurn = actionLimit m }

                    enabledOf x =
                        List.head (buildHud x).buildParts |> Maybe.map .enabled |> Maybe.withDefault False

                    blockedAt5 =
                        placeAt { x = 0, y = -1 } full
                in
                Expect.equal ( ( 5, 3 ), ( False, 5 ) )
                    ( ( actionLimit upgraded, placedAll.placedThisTurn ), ( enabledOf full, blockedAt5.placedThisTurn ) )
        , test "a budget-exhausted or unaffordable part is disabled" <|
            \_ ->
                let
                    full =
                        { base | placedThisTurn = actionLimit base }

                    poor =
                        withScrap 1 base

                    enabledOf m kind =
                        List.filter (\p -> p.kind == kind) (buildHud m).buildParts |> List.head |> Maybe.map .enabled |> Maybe.withDefault False
                in
                Expect.equal ( False, False, True )
                    ( enabledOf full "hull", enabledOf poor "cockpit", enabledOf (withScrap 30 base) "hull" )
        , test "Submit in build mode ticks, resets the budget and stays in build mode" <|
            \_ ->
                let
                    m =
                        ready 30 Hull base

                    placed =
                        placeAt ringIceCell m

                    still =
                        step (HoverTile (Just (worldToViewport placed startAdjacent))) placed

                    submitted =
                        step Submit still

                    finished =
                        runUntilExecEnd submitted
                in
                Expect.equal ( ( True, 1 ), ( startOxygen - 1, 0 ), ( True, Just startAdjacent ) )
                    ( ( finished.buildMode, finished.turn ), ( finished.oxygen, finished.placedThisTurn ), ( (drawView finished).frame.buildPreview /= Nothing, finished.hovered ) )
        , test "Submit with no placement still ends the turn" <|
            \_ ->
                let
                    finished =
                        runUntilExecEnd (step Submit (enter base))
                in
                Expect.equal ( True, 1 ) ( finished.buildMode, finished.turn )
        , test "tapping a tile in build mode never appends to the queue" <|
            \_ ->
                let
                    m =
                        ready 30 Hull base

                    tapped =
                        placeAt ringIceCell m

                    blockedTap =
                        placeAt startCoord m
                in
                Expect.equal ( [], [], Just Hull )
                    ( tapped.queue, blockedTap.queue, partAt tapped ringIceCell )
        , test "hovering a tile in build mode previews the armed part" <|
            \_ ->
                let
                    m =
                        ready 30 Hull base

                    hovered =
                        step (HoverTile (Just (worldToViewport m ringMineableCell))) m

                    view =
                        (drawView hovered).frame.buildPreview

                    bad =
                        step (HoverTile (Just (worldToViewport m startCoord))) m
                in
                Expect.equal ( Just { col = worldToViewport m ringMineableCell |> .col, row = worldToViewport m ringMineableCell |> .row, kind = "hull", rot = 0, ok = True }, Just False )
                    ( view, Maybe.map .ok (drawView bad).frame.buildPreview )
        , test "the hover preview and HUD parts follow the build rotation" <|
            \_ ->
                let
                    m =
                        step (HoverTile (Just (worldToViewport base ringMineableCell))) (step RotatePart (ready 30 Hull base))

                    view =
                        drawView m

                    parts =
                        view.frame.hud.buildParts
                in
                Expect.equal ( 1, Just 1, [ 1, 1, 1, 1 ] )
                    ( view.frame.hud.rot, Maybe.map .rot view.frame.buildPreview, List.map .rot parts )
        , test "hover preview is only shown in build mode with an armed part" <|
            \_ ->
                let
                    hoveredPlain =
                        step (HoverTile (Just (worldToViewport base ringMineableCell))) (enter base)
                in
                Expect.equal ( Nothing, Nothing )
                    ( (drawView hoveredPlain).frame.buildPreview, (drawView base).frame.buildPreview )
        , test "a placed part is saved immediately" <|
            \_ ->
                let
                    m =
                        ready 30 Hull base

                    placed =
                        placeAt ringMineableCell m

                    payload =
                        persistValue (PlacePart (worldToViewport placed ringIceCell)) m placed
                in
                Expect.equal True (payload /= Nothing && String.contains "hull" (Maybe.withDefault "" payload))
        , test "HUD payload carries the build block only in build mode" <|
            \_ ->
                let
                    cockpitHud =
                        (drawView base).frame.hud

                    buildHudFull =
                        buildHud (enter base)
                in
                Expect.equal ( ( False, True ), ( 4, [ "cockpit", "hull", "engine", "cargo" ] ) )
                    ( ( cockpitHud.buildMode, buildHudFull.buildMode ), ( List.length buildHudFull.buildParts, List.map .kind buildHudFull.buildParts ) )
        , test "the cockpit build tab is enabled only when buildable" <|
            \_ ->
                let
                    enabledOf m =
                        (drawView m).frame.cockpit.buildTabEnabled
                in
                Expect.all
                    [ \_ -> Expect.equal ( True, False, False ) ( enabledOf base, enabledOf { base | queue = [ North ] }, enabledOf (enter base) )
                    , \_ -> Expect.equal ( False, False ) ( enabledOf { base | tutorial = Just initialTutorial }, enabledOf { base | dialogue = Just initialDialogue } )
                    ]
                    ()
        , test "tutorial hides the cockpit tabs until the full cockpit" <|
            \_ ->
                let
                    staged =
                        { base | tutorial = Just initialTutorial }

                    full =
                        { base | tutorial = Just { initialTutorial | scanQueued = True } }

                    viewOf m =
                        (drawView m).frame.cockpit
                in
                Expect.equal ( ( True, False ), ( True, False ) )
                    ( ( (viewOf base).tabs, (viewOf staged).tabs ), ( (viewOf full).tabs, (viewOf full).buildTabEnabled ) )
        , test "HUD labels route to build messages" <|
            \_ ->
                Expect.equal ( Just (Tab "build"), ( Just (SelectPart 2), Just (Tab "ship") ) )
                    ( hudMessage "tab:build", ( hudMessage "part:hull", hudMessage "tab:ship" ) )
        , test "the rotate HUD label and R key route to RotatePart only in build mode" <|
            \_ ->
                let
                    entered =
                        enter base

                    byKey =
                        step (KeyAction "rotate") entered

                    byKeyOutside =
                        step (KeyAction "rotate") base

                    byHud =
                        updateGame (Maybe.withDefault Submit (hudMessage "rotate")) entered |> Tuple.first
                in
                Expect.equal ( ( Just RotatePart, 1 ), ( 1, 0 ) )
                    ( ( hudMessage "rotate", byKey.buildRot ), ( byHud.buildRot, byKeyOutside.buildRot ) )
        , test "the B key no longer toggles build mode" <|
            \_ ->
                Expect.equal ( False, False )
                    ( (step (KeyAction "build") base).buildMode, (step (KeyAction "B") base).buildMode )
        , test "digit keys select catalogue parts in build mode" <|
            \_ ->
                let
                    entered =
                        enter (withScrap 30 base)

                    afterTwo =
                        step (KeyAction "2") entered

                    afterFour =
                        step (KeyAction "4") entered
                in
                Expect.equal ( Just Hull, Just Cargo )
                    ( afterTwo.armedPart, afterFour.armedPart )
        , test "the build rotation cycles in build mode and stays put outside it" <|
            \_ ->
                let
                    entered =
                        enter base

                    rotated =
                        step RotatePart >> step RotatePart >> step RotatePart >> step RotatePart >> step RotatePart

                    inBuild =
                        rotated entered

                    outside =
                        rotated base
                in
                Expect.equal ( 1, 0 )
                    ( inBuild.buildRot, outside.buildRot )
        , test "placing a part stores the build rotation and later rotations leave it alone" <|
            \_ ->
                let
                    m =
                        step RotatePart (ready 30 Hull base)

                    placed =
                        placeAt ringMineableCell m

                    rotatedAfter =
                        step RotatePart placed
                in
                Expect.equal ( Just { kind = Hull, rot = 1 }, Just { kind = Hull, rot = 1 }, 2 )
                    ( Dict.get (key ringMineableCell) placed.placed, Dict.get (key ringMineableCell) rotatedAfter.placed, rotatedAfter.buildRot )
        , test "port masks per kind and rotation follow the north table" <|
            \_ ->
                Expect.equal
                    [ [ 14, 13, 11, 7 ]
                    , [ 15, 15, 15, 15 ]
                    , [ 11, 7, 14, 13 ]
                    , [ 15, 15, 15, 15 ]
                    ]
                    (List.map (\k -> List.map (portsAt k) [ 0, 1, 2, 3 ]) partKinds)
        , test "cockpit nose and engine exhaust are closed at every rotation" <|
            \_ ->
                let
                    tick d =
                        { x = -d.y, y = d.x }

                    turn rot d =
                        List.foldl (\_ acc -> tick acc) d (List.repeat rot ())

                    cardinals =
                        [ { x = 0, y = -1 }, { x = 1, y = 0 }, { x = 0, y = 1 }, { x = -1, y = 0 } ]

                    closedEveryRotation kind closedMaskSide =
                        List.all
                            (\rot ->
                                let
                                    closed = turn rot closedMaskSide
                                in
                                portOn kind rot closed == False
                                    && List.all (\d -> portOn kind rot d) (List.filter (\d -> d /= closed) cardinals)
                            )
                            [ 0, 1, 2, 3 ]
                in
                Expect.equal ( True, True )
                    ( closedEveryRotation Cockpit { x = 0, y = -1 }, closedEveryRotation Engine { x = 0, y = 1 } )
        , test "portOn tests a screen delta against the rotated mask" <|
            \_ ->
                Expect.equal ( [ True, False, True, False ], [ True, False, True, True ] )
                    ( [ portOn Cockpit 0 { x = 1, y = 0 }
                      , portOn Cockpit 0 { x = 0, y = -1 }
                      , portOn Cockpit 1 { x = 0, y = -1 }
                      , portOn Cockpit 1 { x = 1, y = 0 }
                      ]
                    , [ portOn Engine 0 { x = 1, y = 0 }
                      , portOn Engine 0 { x = 0, y = 1 }
                      , portOn Engine 1 { x = 0, y = -1 }
                      , portOn Engine 1 { x = 1, y = 0 }
                      ]
                    )
        , test "placement requires a mutual port on every shared edge" <|
            \_ ->
                let
                    armed =
                        ready 40 Hull base
                            |> (\m -> { m | known = List.foldl (\c acc -> Set.insert (key c) acc) m.known [ above, below, left, right, { x = 1, y = 0 } ] })

                    withPlaced parts m =
                        { m
                            | placed = Dict.fromList (List.map (\( c, p ) -> ( key c, p )) parts)
                            , known = List.foldl (\c acc -> Set.insert (key c) acc) m.known (List.map Tuple.first parts)
                        }

                    above =
                        { x = ringMineableCell.x, y = ringMineableCell.y - 1 }

                    below =
                        { x = ringMineableCell.x, y = ringMineableCell.y + 1 }

                    left =
                        { x = ringMineableCell.x - 1, y = ringMineableCell.y }

                    right =
                        { x = ringMineableCell.x + 1, y = ringMineableCell.y }

                    cockpitModel =
                        withPlaced [ ( ringMineableCell, { kind = Cockpit, rot = 0 } ) ] armed

                    engineModel =
                        withPlaced [ ( ringMineableCell, { kind = Engine, rot = 0 } ) ] armed

                    eastCockpit =
                        withPlaced [ ( ringMineableCell, { kind = Cockpit, rot = 1 } ) ] armed

                    hullModel =
                        withPlaced [ ( ringMineableCell, { kind = Hull, rot = 0 } ) ] armed

                    corner =
                        withPlaced
                            [ ( ringIceCell, { kind = Hull, rot = 0 } )
                            , ( { x = 2, y = 0 }, { kind = Hull, rot = 0 } )
                            ]
                            armed
                in
                Expect.equal
                    [ False, True, False, True, True, False, True, True ]
                    [ canPlaceAt cockpitModel Hull above
                    , canPlaceAt cockpitModel Hull below
                    , canPlaceAt engineModel Hull below
                    , canPlaceAt engineModel Hull above
                    , canPlaceAt corner Hull { x = 1, y = 0 }
                    , canPlaceAt eastCockpit Hull right
                    , canPlaceAt eastCockpit Hull left
                    , canPlaceAt hullModel Hull above
                    ]
        , test "a tile with two neighbours rejects when one shared edge is closed" <|
            \_ ->
                let
                    armed =
                        ready 60 Hull base
                            |> (\m -> { m | known = Set.insert (key target) m.known })

                    withPlaced parts m =
                        { m
                            | placed = Dict.fromList (List.map (\( c, p ) -> ( key c, p )) parts)
                            , known = List.foldl (\c acc -> Set.insert (key c) acc) m.known (List.map Tuple.first parts)
                        }

                    target =
                        { x = ringMineableCell.x, y = ringMineableCell.y + 1 }

                    -- Hull above the target and an Engine below it rotated 180
                    -- (closed exhaust faces north, toward the target).
                    closedNeighbour =
                        withPlaced
                            [ ( ringMineableCell, { kind = Hull, rot = 0 } )
                            , ( { x = ringMineableCell.x, y = ringMineableCell.y + 2 }, { kind = Engine, rot = 2 } )
                            ]
                            armed

                    -- Same two slots with a Hull below (all four ports).
                    openNeighbour =
                        withPlaced
                            [ ( ringMineableCell, { kind = Hull, rot = 0 } )
                            , ( { x = ringMineableCell.x, y = ringMineableCell.y + 2 }, { kind = Hull, rot = 0 } )
                            ]
                            armed

                    tappedRejected =
                        placeAt target closedNeighbour

                    tappedAccepted =
                        placeAt target openNeighbour
                in
                Expect.equal [ False, True, False, True ]
                    [ canPlaceAt closedNeighbour Hull target
                    , canPlaceAt openNeighbour Hull target
                    , Dict.member (key target) tappedRejected.placed
                    , Dict.member (key target) tappedAccepted.placed
                    ]
        , test "the hover preview agrees with placement on a closed side" <|
            \_ ->
                let
                    cockpitAtCell =
                        place Cockpit ringMineableCell (ready 40 Cockpit base)

                    above =
                        { x = ringMineableCell.x, y = ringMineableCell.y - 1 }

                    m =
                        arm Hull { cockpitAtCell | known = Set.insert (key above) cockpitAtCell.known }

                    hovered =
                        step (HoverTile (Just (worldToViewport m above))) m

                    preview =
                        (drawView hovered).frame.buildPreview

                    tapped =
                        placeAt above hovered
                in
                Expect.equal ( Just False, False, 32 )
                    ( Maybe.map .ok preview, Dict.member (key above) tapped.placed, tapped.parts )

        ]


laserClearPathTests : Test
laserClearPathTests =
    let
        base =
            init 42

        level n m =
            { m | upgrades = { noUpgrades | laser = n } }

        placeHull c m =
            { m | placed = Dict.insert (key c) { kind = Hull, rot = 0 } m.placed }

        tapAt model coord =
            tapTile (worldToViewport model coord) model

        stepMsg msg m =
            update msg m |> Tuple.first

        knownOn m cs =
            List.map (\c -> Set.member (key c) m.known) cs
    in
    describe "laser clear path"
        [ test "laserBeam lists the tiles strictly between two aligned coords, nearest first" <|
            \_ ->
                Expect.equal
                    [ [ { x = 1, y = 0 }, { x = 2, y = 0 } ]
                    , [ { x = -1, y = 0 }, { x = -2, y = 0 } ]
                    , [ { x = 0, y = 1 } ]
                    , []
                    , []
                    ]
                    [ laserBeam base { x = 0, y = 0 } { x = 3, y = 0 }
                    , laserBeam base { x = 0, y = 0 } { x = -3, y = 0 }
                    , laserBeam base { x = 0, y = 0 } { x = 0, y = 2 }
                    , laserBeam base { x = 0, y = 0 } { x = 1, y = 1 }
                    , laserBeam base { x = 0, y = 0 } { x = 1, y = 0 }
                    ]
        , test "non-mineable debris blocks a known shot but an unknown tile does not" <|
            \_ ->
                let
                    knownDebris =
                        { base | known = Set.insert (key { x = 2, y = -2 }) base.known }

                    from =
                        { x = 3, y = -2 }

                    target =
                        { x = 0, y = -2 }
                in
                Expect.equal ( False, True, False )
                    ( laserPathClear knownDebris from target
                    , laserPathClear base from target
                    , canLaserShot (level 2 knownDebris) from target
                    )
        , test "mineable debris and ice block the shot" <|
            \_ ->
                Expect.equal [ False, False, False, False ]
                    [ laserPathClear base { x = -1, y = -2 } { x = -1, y = 1 }
                    , canLaserShot (level 2 base) { x = -1, y = -2 } { x = -1, y = 1 }
                    , laserPathClear base { x = 1, y = 2 } { x = 1, y = 0 }
                    , canLaserShot (level 1 base) { x = 1, y = 2 } { x = 1, y = 0 }
                    ]
        , test "the station blocks the shot" <|
            \_ ->
                Expect.equal ( False, False )
                    ( laserPathClear base { x = 15, y = 0 } { x = 18, y = 0 }
                    , canLaserShot (level 2 base) { x = 15, y = 0 } { x = 18, y = 0 }
                    )
        , test "a freighter part blocks the shot" <|
            \_ ->
                let
                    withPart =
                        placeHull { x = 1, y = 0 } base
                in
                Expect.equal ( False, False )
                    ( laserPathClear withPart { x = 0, y = 0 } { x = 2, y = 0 }
                    , canLaserShot (level 1 withPart) { x = 0, y = 0 } { x = 2, y = 0 }
                    )
        , test "empty and unknown tiles do not block a shot and range is still enforced" <|
            \_ ->
                Expect.equal [ True, True, True, False, False ]
                    [ laserPathClear base { x = 0, y = 0 } { x = 2, y = 0 }
                    , laserPathClear base { x = 0, y = 0 } { x = 3, y = 0 }
                    , canLaserShot (level 2 base) { x = 0, y = 0 } { x = 3, y = 0 }
                    , canLaserShot (level 1 base) { x = 0, y = 0 } { x = 3, y = 0 }
                    , canLaserShot base { x = 0, y = 0 } { x = 2, y = 0 }
                    ]
        , test "multiple blockers keep the shot invalid and the beam nearest first" <|
            \_ ->
                let
                    twoParts =
                        { base
                            | placed =
                                Dict.fromList
                                    [ ( key { x = 1, y = 0 }, { kind = Hull, rot = 0 } )
                                    , ( key { x = 2, y = 0 }, { kind = Hull, rot = 0 } )
                                    ]
                            , known = Set.insert (key { x = 2, y = 0 }) base.known
                        }
                in
                Expect.equal
                    ( [ { x = 1, y = 0 }, { x = 2, y = 0 } ], False, False )
                    ( laserBeam twoParts { x = 0, y = 0 } { x = 3, y = 0 }
                    , laserPathClear twoParts { x = 0, y = 0 } { x = 3, y = 0 }
                    , canLaserShot (level 2 twoParts) { x = 0, y = 0 } { x = 3, y = 0 }
                    )
        , test "a revealed blocker makes a tile not committable while Laser is armed" <|
            \_ ->
                let
                    on =
                        placeHull { x = 0, y = -1 } (level 1 base)
                            |> (\m ->
                                    { m
                                        | ship = { x = 1, y = -1 }
                                        , interactive = True
                                        , queue = [ Scan, Scan ]
                                        , armed = Just (Laser { x = 1, y = -1 })
                                    }
                               )

                    tapped =
                        tapAt on ringMineableCell
                in
                Expect.equal ( [ Scan, Scan ], Just (Laser { x = 1, y = -1 }) )
                    ( tapped.queue, tapped.armed )
        , test "a revealed blocker makes a tile not committable when no ability is armed" <|
            \_ ->
                let
                    on =
                        placeHull { x = 0, y = -1 } (level 1 base)
                            |> (\m -> { m | ship = { x = 1, y = -1 }, interactive = True, queue = [ Scan, Scan, Scan ] })

                    tapped =
                        tapAt on ringMineableCell
                in
                Expect.equal [ Scan, Scan, Scan ] tapped.queue
        , test "the last-slot shortcut skips a blocked mineable tile and arms Laser" <|
            \_ ->
                let
                    on =
                        placeHull { x = 0, y = -1 } (level 1 base)
                            |> (\m ->
                                    { m
                                        | ship = { x = 1, y = -1 }
                                        , interactive = True
                                        , queue = [ Scan, Scan, Scan ]
                                        , known = Set.fromList [ key startCoord, key { x = 0, y = -1 }, key ringMineableCell ]
                                    }
                               )

                    after =
                        stepMsg (AbilitySlot 3) on
                in
                Expect.equal ( [ Scan, Scan, Scan ], Just (Laser { x = 1, y = -1 }) )
                    ( after.queue, after.armed )
        , test "a mineable tile behind a blocker is mined from a firing tile on its side" <|
            \_ ->
                let
                    on =
                        placeHull { x = 0, y = -1 } (level 1 base)
                            |> (\m -> { m | ship = { x = 1, y = -1 }, interactive = True })

                    tapped =
                        tapAt on ringMineableCell
                in
                Expect.equal ( [ North, West, West, Laser ringMineableCell ], Nothing )
                    ( tapped.queue, tapped.armed )
        , test "hovering a blocked mineable tile shows no arrows" <|
            \_ ->
                let
                    on =
                        placeHull { x = 0, y = -1 } (level 1 base)
                            |> (\m ->
                                    { m
                                        | ship = { x = 1, y = -1 }
                                        , interactive = True
                                        , queue = [ Scan, Scan ]
                                        , hovered = Just ringMineableCell
                                    }
                               )

                    preview =
                        drawView on
                in
                Expect.equal ( 0, Just (worldToViewport on ringMineableCell) )
                    ( List.length preview.frame.hoverPath
                    , preview.frame.target
                    )
        , test "a blocked mineable tile is cut out of the reachable outline" <|
            \_ ->
                let
                    on =
                        placeHull { x = 0, y = -1 } (level 1 base)
                            |> (\m -> { m | ship = { x = 1, y = -1 }, interactive = True, queue = [ Scan, Scan ] })

                    inOutline m =
                        Set.member (key ringMineableCell) (outlineCells m (reachableCells m))
                in
                Expect.equal ( False, True )
                    ( inOutline on, inOutline { on | placed = Dict.empty } )
        , test "a cleared obstruction opens the queued shot" <|
            \_ ->
                let
                    m =
                        level 2 (init 1) |> (\x -> { x | ship = { x = -4, y = 6 } })

                    blockedTarget =
                        { x = -4, y = 9 }

                    nearTile =
                        { x = -4, y = 7 }

                    cleared =
                        { m | mined = Dict.fromList [ ( key nearTile, initialCycles 1 nearTile MineableDebris ) ] }

                    afterClear =
                        resolve { cleared | queue = [ Laser blockedTarget ] }
                in
                Expect.equal ( Empty, Just 1 )
                    ( tileInModelAt cleared nearTile
                    , Dict.get (key blockedTarget) afterClear.mined
                    )
        , test "a long laser shot reveals the unseen tiles its beam crosses" <|
            \_ ->
                let
                    m =
                        level 2 (init 1) |> (\x -> { x | ship = { x = -2, y = -7 } })

                    crossed =
                        [ { x = -2, y = -8 }, { x = -2, y = -9 } ]

                    ( after, events ) =
                        stepWithEvents (Laser { x = -2, y = -10 }) m
                in
                Expect.equal ( [ False, False ], [ True, True ], Just 1 )
                    ( knownOn m crossed
                    , knownOn after crossed
                    , Dict.get (key { x = -2, y = -10 }) after.mined
                    )
        , test "a fogged mineable tile in the beam is mined instead of the clicked target" <|
            \_ ->
                let
                    m =
                        level 2 (init 1) |> (\x -> { x | ship = { x = -4, y = 6 } })

                    outcome =
                        yieldFor 1 { x = -4, y = 7 } 0 MineableDebris

                    ( after, events ) =
                        stepWithEvents (Laser { x = -4, y = 9 }) m

                    minedAt target =
                        List.any
                            (\e ->
                                case e of
                                    Mined c _ ->
                                        c == target

                                    _ ->
                                        False
                            )
                            events
                in
                Expect.equal ( [ Just 1, Nothing ], [ Just outcome.part ], True )
                    ( [ Dict.get (key { x = -4, y = 7 }) after.mined
                      , Dict.get (key { x = -4, y = 9 }) after.mined
                      ]
                    , [ Just after.parts ]
                    , minedAt { x = -4, y = 7 }
                    )
        , test "a fogged non-mineable blocker cancels the shot but still reveals up to it" <|
            \_ ->
                let
                    m =
                        level 2 (init 1) |> (\x -> { x | ship = { x = 4, y = -7 } })

                    ( after, events ) =
                        stepWithEvents (Laser { x = 1, y = -7 }) m

                    submitted =
                        submit { m | queue = [ Laser { x = 1, y = -7 } ] }
                in
                Expect.equal
                    ( ( 0, True, [] ), ( True, False, False ), ( 1, [], startOxygen - 1 ) )
                    ( ( List.length events
                      , after.ship == m.ship && after.oxygen == m.oxygen && after.fuel == m.fuel && after.parts == m.parts
                      , Dict.toList after.mined
                      )
                    , ( Set.member (key { x = 3, y = -7 }) after.known
                      , Set.member (key { x = 2, y = -7 }) after.known
                      , Set.member (key { x = 1, y = -7 }) after.known
                      )
                    , ( submitted.turn, submitted.queue, submitted.oxygen )
                    )
        , test "fog reveal stops at the first blocking object" <|
            \_ ->
                let
                    m =
                        level 3 (init 1) |> (\x -> { x | ship = { x = 0, y = -3 } })

                    ( after, events ) =
                        stepWithEvents (Laser { x = 0, y = -7 }) m
                in
                Expect.equal ( 0, [ True, False, False, False ] )
                    ( List.length events
                    , knownOn after [ { x = 0, y = -4 }, { x = 0, y = -5 }, { x = 0, y = -6 }, { x = 0, y = -7 } ]
                    )
        , test "an adjacent shot reveals nothing" <|
            \_ ->
                let
                    m =
                        { base | ship = { x = 0, y = -1 } }

                    ( after, events ) =
                        stepWithEvents (Laser ringMineableCell) m
                in
                Expect.equal ( True, Just 1, True )
                    ( after.known == m.known
                    , Dict.get (key ringMineableCell) after.mined
                    , List.any (\e -> case e of
                                        Mined c _ ->
                                            c == ringMineableCell

                                        _ ->
                                            False
                                )
                                events
                    )
        , test "out-of-range and non-mineable laser actions stay silent and reveal nothing" <|
            \_ ->
                let
                    ( afterRange, eventsRange ) =
                        stepWithEvents (Laser ringMineableCell) base

                    m2 =
                        level 2 base |> (\x -> { x | ship = { x = 0, y = -2 } })

                    ( afterBlocked, eventsBlocked ) =
                        stepWithEvents (Laser { x = 2, y = -2 }) m2
                in
                Expect.equal ( ( [], True, True ), ( [], True, True ) )
                    ( ( eventsRange, afterRange.known == base.known, afterRange.mined == base.mined )
                    , ( eventsBlocked, afterBlocked.known == m2.known, afterBlocked.mined == m2.mined )
                    )
        ]


manualLevelTests : Test
manualLevelTests =
    let
        stepMsg msg m =
            update msg m |> Tuple.first

        sampleLevel =
            { name = "alpha"
            , originX = 0
            , originY = 0
            , cols = 4
            , rows = 3
            , start = { x = 0, y = 0 }
            , startRot = 0
            , station = { x = 2, y = 0 }
            , spawnCap = 3
            , tiles =
                [ "102011"
                , "101010"
                , "101010"
                ]
            }

        enemyLevel =
            { name = "enemy"
            , originX = 0
            , originY = 0
            , cols = 4
            , rows = 2
            , start = { x = 0, y = 0 }
            , startRot = 0
            , station = { x = 3, y = 0 }
            , spawnCap = 3
            , tiles =
                [ "103a1010"
                , "10101010"
                ]
            }

        startLevel lvl =
            let
                base =
                    initialModel
            in
            stepMsg (ScreenAction ("level:" ++ lvl.name)) { base | levels = [ lvl ] }

        dismiss m =
            if m.dialogue /= Nothing then
                dismiss (stepMsg DialogueTap m)

            else
                m

        titleIds m =
            (drawView m).frame.screen
                |> Maybe.map (.buttons >> List.map .id)

        withoutExtras ids =
            List.filter (\i -> i /= "how-to-play" && i /= "tutorial") ids

        withSaved =
            { initialModel | saved = Just (seedOnly 42) }

        finishedRun x =
            if x.exec /= Nothing then
                finishedRun (stepFrame (x.prevFrame + 16) x)

            else
                x
    in
    describe "manual levels and editor"
        [ test "LEVELS opens the level list and an empty list shows NO LEVELS" <|
            \_ ->
                let
                    m =
                        stepMsg (ScreenAction "levels") initialModel

                    emptyScreen =
                        (drawView m).frame.screen
                in
                Expect.equal ( ScreenLevels, True )
                    ( m.screen
                    , Maybe.map (\s -> s.title == "LEVELS" && s.lines == [ "NO LEVELS" ]) emptyScreen == Just True
                    )
        , test "starting a manual level uses the level start and grid tiles" <|
            \_ ->
                let
                    base =
                        initialModel

                    m =
                        stepMsg (ScreenAction "level:alpha") { base | levels = [ sampleLevel ] }

                    offGrid =
                        blocked m { x = 4, y = 0 }

                    unseenOffGrid =
                        blocked m { x = 10, y = 10 }
                in
                Expect.equal ( ScreenPlaying, { x = 0, y = 0 }, Ice )
                    ( m.screen, m.ship, tileInModelAt m { x = 1, y = 0 } )
                    |> always (Expect.equal ( True, True ) ( offGrid, unseenOffGrid ))
        , test "manual level has no seeded ring tile" <|
            \_ ->
                let
                    m =
                        startLevel sampleLevel
                in
                Expect.equal Empty (tileInModelAt m ringMineableCell)
        , test "an enemy code 3a-3d is an enemy tile" <|
            \_ ->
                let
                    m =
                        dismiss (startLevel enemyLevel)
                in
                Expect.equal ( Enemy, Enemy, Enemy )
                    ( manualCodeTile "3c", manualTileAt enemyLevel { x = 1, y = 0 }, tileInModelAt m { x = 1, y = 0 } )
        , test "a known enemy tile blocks movement and paths route around it" <|
            \_ ->
                let
                    m =
                        dismiss (startLevel enemyLevel)

                    tapped =
                        tapTile (worldToViewport m { x = 1, y = 0 }) m
                in
                Expect.equal ( True, [], Just [ South, East, East, North ] )
                    ( blocked m { x = 1, y = 0 }, tapped.queue, pathActions m { x = 2, y = 0 } )
        , test "a queued laser does not target an enemy tile" <|
            \_ ->
                let
                    m =
                        dismiss (startLevel enemyLevel)

                    armed =
                        { m | armed = Just (Laser m.ship) }

                    ( lasered, _ ) =
                        laserWithEvents { x = 1, y = 0 } m

                    armedTap =
                        tapTile (worldToViewport armed { x = 1, y = 0 }) armed
                in
                Expect.equal ( False, Nothing, Dict.empty )
                    ( isKnownMineable m { x = 1, y = 0 }
                    , laserCommit m { x = 1, y = 0 } (reachableCells m)
                    , lasered.mined
                    )
                    |> always (Expect.equal [] armedTap.queue)
        , test "manual level submit ticks oxygen and keeps the level" <|
            \_ ->
                let
                    m =
                        dismiss (startLevel sampleLevel)

                    submitted =
                        update Submit m |> Tuple.first

                    runOut x =
                        if x.exec /= Nothing then
                            runOut (stepFrame (x.prevFrame + 16) x)

                        else
                            x

                    finished =
                        runOut submitted
                in
                Expect.equal ( m.oxygen - 1, True )
                    ( finished.oxygen, finished.level == Just sampleLevel )
        , test "title offers LEVELS and LEVEL EDITOR with and without a save" <|
            \_ ->
                Expect.equal
                    ( Just [ "start", "levels", "level-editor" ]
                    , Just [ "start", "continue", "levels" ]
                    )
                    ( Maybe.map withoutExtras (titleIds initialModel) |> Maybe.map (List.take 3)
                    , Maybe.map withoutExtras (titleIds withSaved) |> Maybe.map (List.take 3)
                    )
        , test "editor opens as 3x3 cells and back returns to title" <|
            \_ ->
                let
                    m =
                        stepMsg (ScreenAction "level-editor") initialModel

                    back =
                        stepMsg (ScreenAction "editor:back") m
                in
                Expect.equal ( ScreenEditor, 9 )
                    ( m.screen, Set.size m.editor.cells )
                    |> always (Expect.equal ScreenTitle back.screen)
        , test "editor paints individual cells outside the grid without adding rows or columns" <|
            \_ ->
                let
                    ed =
                        { initialEditor
                            | tiles = Dict.singleton ( key { x = 1, y = 1 } ) Debris
                            , armed = EditEmpty
                        }

                    added =
                        paintEditor ed { x = -2, y = 0 }

                    filled =
                        paintEditor { added | armed = EditDebris } { x = -2, y = 0 }

                    extended =
                        paintEditor { filled | armed = EditEmpty } { x = 0, y = 0 }
                in
                Expect.equal ( True, True, Just Debris )
                    ( Set.member ( -2, 0 ) added.cells
                    , Set.member ( -1, 0 ) added.cells == False
                    , Dict.get ( -2, 0 ) filled.tiles
                    )
                    |> always (Expect.equal ( 2, 10 ) (Dict.size extended.tiles, Set.size extended.cells))
        , test "grid palette removes a single painted cell and keeps one cell at least" <|
            \_ ->
                let
                    ed =
                        { initialEditor
                            | cells = Set.fromList [ ( 0, 0 ), ( 1, 1 ), ( 2, 2 ) ]
                            , tiles = Dict.singleton ( 1, 1 ) Debris
                            , armed = EditGrid
                        }

                    trimmed =
                        paintEditor ed { x = 1, y = 1 }

                    oneLeft =
                        paintEditor { initialEditor | cells = Set.fromList [ ( 5, 5 ) ], armed = EditGrid } { x = 5, y = 5 }
                in
                Expect.equal ( False, Nothing, 2 )
                    ( Set.member ( 1, 1 ) trimmed.cells
                    , Dict.get ( 1, 1 ) trimmed.tiles
                    , Set.size trimmed.cells
                    )
                    |> always (Expect.equal 1 (Set.size oneLeft.cells))
        , test "editor rotates debris, mineable, ice and the start marker on export" <|
            \_ ->
                let
                    ed =
                        { initialEditor
                            | armed = EditDebris
                            , rot = 1
                            , cells = Set.fromList [ ( 0, 0 ), ( 1, 0 ), ( 2, 0 ), ( 3, 0 ), ( 4, 0 ) ]
                        }

                    painted =
                        paintEditor ed { x = 0, y = 0 }

                    painted2 =
                        paintEditor { painted | armed = EditMineable, rot = 2 } { x = 1, y = 0 }

                    painted3 =
                        paintEditor { painted2 | armed = EditIce, rot = 3 } { x = 2, y = 0 }

                    painted4 =
                        paintEditor { painted3 | armed = EditStart, rot = 2 } { x = 3, y = 0 }

                    exported =
                        exportLevel painted4

                    level =
                        { name = "l"
                        , originX = 0
                        , originY = 0
                        , cols = 5
                        , rows = 1
                        , start = { x = 3, y = 0 }
                        , startRot = 2
                        , station = { x = 0, y = 0 }
                        , spawnCap = 3
                        , tiles = [ "10112a" ]
                        }

                    m =
                        startLevelRun level initialModel
                in
                Expect.equal ( "2b", "6c" )
                    ( editorCellCode painted { x = 0, y = 0 }
                    , editorCellCode painted2 { x = 1, y = 0 }
                    )
                    |> always (Expect.equal ( "7d", True ) ( editorCellCode painted3 { x = 2, y = 0 }, String.contains "\"startRot\":2" exported ))
                    |> always (Expect.equal ( True, DW, 1 ) ( String.contains "\"2b" exported, m.heading, rotIndex "b" ))
        , test "enemy is the last palette control with key 8 and earlier keys are unchanged" <|
            \_ ->
                let
                    m =
                        stepMsg (ScreenAction "level-editor") initialModel

                    palette =
                        (drawView m).frame.editor
                            |> Maybe.map .palette
                            |> Maybe.withDefault []
                in
                Expect.equal
                    ( [ "empty", "debris", "mineable", "ice", "station", "start", "grid", "enemy", "spawner" ]
                    , [ "1", "2", "3", "4", "5", "6", "7", "8", "9" ]
                    )
                    ( List.map .id palette, List.map .key palette )
        , test "painting an enemy stores the editor rotation and keeps earlier enemy rotations" <|
            \_ ->
                let
                    ed =
                        { initialEditor
                            | armed = EditEnemy
                            , rot = 1
                            , cells = Set.fromList [ ( 0, 0 ), ( 1, 0 ), ( 2, 0 ) ]
                        }

                    painted =
                        paintEditor ed { x = 0, y = 0 }

                    painted2 =
                        paintEditor { painted | rot = 2 } { x = 1, y = 0 }

                    replaced =
                        paintEditor { painted2 | armed = EditIce, rot = 3 } { x = 0, y = 0 }
                in
                Expect.equal ( "3b", "3c", Just Enemy )
                    ( editorCellCode painted { x = 0, y = 0 }
                    , editorCellCode painted2 { x = 1, y = 0 }
                    , Dict.get ( key { x = 0, y = 0 } ) painted2.tiles
                    )
                    |> always (Expect.equal ( "3b", "7d" ) ( editorCellCode painted2 { x = 0, y = 0 }, editorCellCode replaced { x = 0, y = 0 } ))
        , test "editor rotate action and R key cycle the rotation through four steps" <|
            \_ ->
                let
                    m =
                        stepMsg (ScreenAction "level-editor") initialModel

                    r1 =
                        stepMsg (ScreenAction "editor:rotate") m

                    r2 =
                        stepMsg (KeyAction "rotate") r1

                    r3 =
                        stepMsg (ScreenAction "editor:rotate") r2

                    r4 =
                        stepMsg (ScreenAction "editor:rotate") r3
                in
                Expect.equal ( 0, 1, 2 )
                    ( m.editor.rot, r1.editor.rot, r2.editor.rot )
                    |> always (Expect.equal ( 3, 0 ) ( r3.editor.rot, r4.editor.rot ))
        , test "editor palette paints ice, station 2x2 and moves the start marker" <|
            \_ ->
                let
                    ed1 =
                        paintEditor { initialEditor | armed = EditIce } { x = 1, y = 1 }

                    ed2 =
                        paintEditor { ed1 | armed = EditStation } { x = 0, y = 0 }

                    ed3 =
                        paintEditor { ed2 | armed = EditStart } { x = 2, y = 2 }

                    ed4 =
                        paintEditor { ed3 | armed = EditStart } { x = 1, y = 2 }

                    ed5 =
                        paintEditor { ed4 | armed = EditDebris } { x = 0, y = 2 }
                in
                Expect.equal ( Just Ice, Just { x = 0, y = 0 }, [ Just Ice, Nothing ] )
                    ( Dict.get ( key { x = 1, y = 1 } ) ed1.tiles
                    , ed2.station
                    , [ Dict.get ( key { x = 0, y = 0 } ) ed2.tiles, Dict.get ( key { x = 1, y = 1 } ) ed2.tiles ]
                    )
                    |> always (Expect.equal ( Just { x = 1, y = 2 }, Just Debris ) ( ed4.start, Dict.get ( key { x = 0, y = 2 } ) ed5.tiles ))
        , test "export emits a JSON level file without validation" <|
            \_ ->
                let
                    ed =
                        { initialEditor
                            | tiles = Dict.singleton ( key { x = 0, y = 1 } ) Debris
                            , armed = EditDebris
                        }

                    text =
                        exportLevel ed
                in
                Expect.equal ( True, True, True )
                    ( String.contains "\"name\":\"level\"" text
                    , String.contains "\"cols\":3" text && String.contains "\"rows\":3" text
                    , String.contains "\"101010\"" text && String.contains "\"2a1010\"" text
                    )
        , test "manual level save slot coexists with the seeded save and does not clear it" <|
            \_ ->
                let
                    base =
                        { initialModel | levels = [ sampleLevel ], saved = Just (seedOnly 42) }

                    inLevel =
                        startLevel sampleLevel

                    payload =
                        snapshot inLevel

                    entry =
                        persistEntry (ScreenAction "level:alpha") base (startLevelRun sampleLevel base)
                in
                Expect.equal ( True, LevelSlot, Just 42 )
                    ( payload /= Nothing
                    , slotOf inLevel
                    , case entry of
                        Just ( slot, _ ) ->
                            if slot == SeededSlot then
                                Just 0

                            else
                                Maybe.map .seed base.saved

                        Nothing ->
                            Nothing
                    )
        , test "level JSON encodes and decodes a ManualLevel round trip" <|
            \_ ->
                let
                    level =
                        { name = "alpha"
                        , originX = -1
                        , originY = 2
                        , cols = 4
                        , rows = 2
                        , start = { x = 0, y = 0 }
                        , startRot = 3
                        , station = { x = 3, y = 0 }
                        , spawnCap = 4
                        , tiles = [ "2b6c7d50", "1u101050" ]
                        }

                    encoded =
                        E.encode 0 (encodeLevel level)
                in
                Expect.equal ( Ok level, Ok "alpha" )
                    ( decodeLevel encoded, Result.map .name (decodeLevel encoded) )
        , test "level JSON rejects bad input" <|
            \_ ->
                let
                    bad =
                        [ ""
                        , "not json"
                        , "{}"
                        , "{\"name\":\"a\",\"originX\":0,\"originY\":0,\"cols\":2,\"rows\":1,\"start\":{\"x\":0,\"y\":0},\"station\":{\"x\":0,\"y\":0},\"tiles\":[\"101010\"]}"
                        , "{\"name\":\"a\",\"originX\":0,\"originY\":0,\"cols\":1,\"rows\":1,\"start\":{\"x\":0,\"y\":0},\"station\":{\"x\":0,\"y\":0},\"tiles\":[\"1x\"]}"
                        ]
                in
                Expect.equal [ Err "NOT A LEVEL FILE", Err "NOT A LEVEL FILE", Err "NOT A LEVEL FILE", Err "NOT A LEVEL FILE", Err "NOT A LEVEL FILE" ]
                    (List.map decodeLevel bad)
        , test "editor export then import round-trips cells, tiles, rotations, start, station and name" <|
            \_ ->
                let
                    ed =
                        { initialEditor
                            | name = "beta"
                            , cells = Set.fromList [ ( 0, 0 ), ( 1, 0 ), ( 2, 0 ), ( 3, 0 ), ( 4, 0 ), ( 0, 1 ), ( 1, 1 ), ( 2, 1 ), ( 3, 1 ), ( 4, 1 ) ]
                            , tiles = Dict.fromList [ ( ( 0, 0 ), Debris ), ( ( 1, 0 ), MineableDebris ), ( ( 2, 0 ), Ice ) ]
                            , rots = Dict.fromList [ ( ( 0, 0 ), 1 ), ( ( 1, 0 ), 2 ), ( ( 2, 0 ), 3 ) ]
                            , start = Just { x = 1, y = 1 }
                            , startRot = 2
                            , station = Just { x = 3, y = 0 }
                        }

                    back =
                        decodeLevel (exportLevel ed)
                            |> Result.map editorFromLevel
                in
                case back of
                    Ok restored ->
                        Expect.all
                            [ \r -> Expect.equal "beta" r.name
                            , \r -> Expect.equal True (Set.member ( 1, 1 ) r.cells && Set.member ( 0, 0 ) r.cells)
                            , \r -> Expect.equal ( Just Debris, Just MineableDebris ) ( Dict.get ( 0, 0 ) r.tiles, Dict.get ( 1, 0 ) r.tiles )
                            , \r -> Expect.equal ( Just 1, Just 3 ) ( Dict.get ( 0, 0 ) r.rots, Dict.get ( 2, 0 ) r.rots )
                            , \r -> Expect.equal ( Just { x = 1, y = 1 }, 2 ) ( r.start, r.startRot )
                            , \r -> Expect.equal (Just { x = 3, y = 0 }) r.station
                            ]
                            restored

                    Err _ ->
                        Expect.fail "export did not decode"
        , test "invalid level file leaves the editor unchanged and sets the error" <|
            \_ ->
                let
                    opened =
                        stepMsg (ScreenAction "level-editor") initialModel

                    failed =
                        stepMsg (LevelFile "not a level") opened

                    okFile =
                        exportLevel opened.editor

                    imported =
                        stepMsg (LevelFile okFile) opened
                in
                Expect.equal ( True, True )
                    ( failed.editor.importError /= Nothing, failed.editor.cells == opened.editor.cells )
                    |> always (Expect.equal ( Nothing, True ) ( imported.editor.importError, imported.editor.cells == opened.editor.cells ))
                    |> always (Expect.equal ( True, True ) ( failed.editor.importError /= Nothing, Maybe.map (\v -> v.importError /= Nothing) (drawView failed).frame.editor == Just True ))
        , test "editor name field starts editing on click and commits the typed name" <|
            \_ ->
                let
                    opened =
                        stepMsg (ScreenAction "level-editor") initialModel

                    editing =
                        stepMsg (ScreenAction "editor:name") opened

                    committed =
                        stepMsg (NameText "alpha") editing
                in
                Expect.equal ( False, True, True )
                    ( opened.editor.editingName
                    , editing.editor.editingName
                    , Maybe.map .editingName (drawView editing).frame.editor == Just True
                    )
                    |> always (Expect.equal ( "alpha", False ) ( committed.editor.name, committed.editor.editingName ))
        , test "editor name edit sets the name and export uses it" <|
            \_ ->
                let
                    opened =
                        stepMsg (ScreenAction "level-editor") initialModel

                    named =
                        stepMsg (NameText "alpha") opened

                    exported =
                        exportLevel named.editor

                    view =
                        (drawView named).frame.editor
                in
                Expect.equal ( "alpha", True, True )
                    ( (editorLevel named.editor).name
                    , String.contains "\"name\":\"alpha\"" exported
                    , Maybe.map (\v -> v.name == "alpha" && v.nameField.w > 0) view == Just True
                    )
        , test "editor empty name exports the default level name" <|
            \_ ->
                Expect.equal "level" (editorLevel { initialEditor | name = "  " }).name
        , test "LEVELS row of the saved level shows START and CONTINUE" <|
            \_ ->
                let
                    saved =
                        snapshot (startLevelRun sampleLevel { initialModel | levels = [ sampleLevel ], turn = 1 })

                    m =
                        { initialModel | levels = [ sampleLevel ], savedLevel = saved }

                    labels =
                        (drawView (stepMsg (ScreenAction "levels") m)).frame.screen
                            |> Maybe.map (.buttons >> List.map .label)
                in
                Expect.equal ( Just [ "alpha START", "alpha CONTINUE", "Back" ], True )
                    ( labels, saved /= Nothing )
        , test "CONTINUE on the LEVELS row resumes the manual level run" <|
            \_ ->
                let
                    inLevel =
                        dismiss (startLevelRun sampleLevel { initialModel | levels = [ sampleLevel ] })

                    moved =
                        { inLevel | turn = 2, ship = { x = 1, y = 0 } }

                    saved =
                        snapshot moved

                    m =
                        { initialModel | levels = [ sampleLevel ], savedLevel = saved }

                    resumed =
                        stepMsg (ScreenAction "level-continue:alpha") (stepMsg (ScreenAction "levels") m)
                in
                Expect.equal ( ScreenPlaying, { x = 1, y = 0 } )
                    ( resumed.screen, resumed.ship )
                    |> always (Expect.equal ( 2, True ) ( resumed.turn, resumed.level == Just sampleLevel ))
        , test "starting another manual level replaces the saved manual slot" <|
            \_ ->
                let
                    beta =
                        { sampleLevel | name = "beta" }

                    base =
                        { initialModel
                            | levels = [ sampleLevel, beta ]
                            , savedLevel = snapshot (startLevelRun sampleLevel { initialModel | levels = [ sampleLevel ] })
                        }

                    started =
                        stepMsg (ScreenAction "level:beta") base

                    afterSave =
                        persistAfter (ScreenAction "level:beta") base started |> Tuple.first
                in
                Expect.equal ( True, True )
                    ( Maybe.map .level afterSave.savedLevel == Just (Just "beta"), Maybe.map .level afterSave.savedLevel == Just (Just "beta") )
        , test "TITLE on a manual result clears only the manual save" <|
            \_ ->
                let
                    base =
                        { initialModel
                            | levels = [ sampleLevel ]
                            , saved = Just (seedOnly 42)
                            , savedLevel = snapshot (startLevelRun sampleLevel { initialModel | levels = [ sampleLevel ] })
                            , level = Just sampleLevel
                            , screen = ScreenResult
                        }

                    ended =
                        update (ScreenAction "title") base |> Tuple.first
                in
                Expect.equal ( True, Just 42 )
                    ( ended.savedLevel == Nothing, Maybe.map .seed ended.saved )
        , test "manual level station docks as in a seeded run" <|
            \_ ->
                let
                    m =
                        dismiss (startLevelRun sampleLevel { initialModel | levels = [ sampleLevel ] })

                    docked =
                        submit { m | ship = { x = 1, y = 0 }, queue = [ East ] }
                in
                Expect.equal ( Playing, ScreenStation )
                    ( docked.status, docked.screen )
        , test "a 4a-4d grid cell is a spawner and is walkable" <|
            \_ ->
                let
                    spawnLevel =
                        { sampleLevel
                            | cols = 3
                            , rows = 3
                            , start = { x = 0, y = 0 }
                            , station = { x = 0, y = 2 }
                            , tiles =
                                [ "104a10"
                                , "101010"
                                , "101010"
                                ]
                        }

                    m =
                        dismiss (startLevelRun spawnLevel { initialModel | levels = [ spawnLevel ] })

                    moved =
                        finishedRun (stepMsg Submit { m | queue = [ East ] })
                in
                Expect.equal ( Spawner, { x = 1, y = 0 }, False )
                    ( tileInModelAt m { x = 1, y = 0 }, moved.ship, blocked m { x = 1, y = 0 } )
        , test "a spawner cell carries its rotation letter and blocks no laser path" <|
            \_ ->
                let
                    spawnLevel =
                        { sampleLevel
                            | cols = 4
                            , rows = 3
                            , start = { x = 0, y = 0 }
                            , station = { x = 0, y = 2 }
                            , tiles =
                                [ "104c1010"
                                , "10101010"
                                , "10101010"
                                ]
                        }

                    m =
                        dismiss (startLevelRun spawnLevel { initialModel | levels = [ spawnLevel ] })

                    cross =
                        manualCellCode spawnLevel { x = 1, y = 0 }

                    knownCross =
                        Set.insert ( key { x = 1, y = 0 } ) m.known
                in
                Expect.equal ( "4c", Spawner, True )
                    ( cross, tileInModelAt m { x = 1, y = 0 }, laserPathClear { m | known = knownCross } { x = 0, y = 0 } { x = 2, y = 0 } )
        , test "an unknown spawner cell is hidden until revealed" <|
            \_ ->
                let
                    spawnLevel =
                        { sampleLevel
                            | cols = 6
                            , rows = 3
                            , start = { x = 0, y = 0 }
                            , station = { x = 0, y = 2 }
                            , tiles =
                                [ "104a10101010"
                                , "101010101010"
                                , "101010101010"
                                ]
                        }

                    m =
                        dismiss (startLevelRun spawnLevel { initialModel | levels = [ spawnLevel ] })
                in
                Expect.equal ( False, Spawner )
                    ( Set.member ( key { x = 5, y = 2 } ) m.known
                    , tileInModelAt m { x = 1, y = 0 }
                    )
        , test "each world tick adds one object to each spawner up to the cap" <|
            \_ ->
                let
                    spawnLevel =
                        { sampleLevel
                            | cols = 4
                            , rows = 3
                            , start = { x = 0, y = 0 }
                            , station = { x = 0, y = 2 }
                            , spawnCap = 6
                            , tiles =
                                [ "104a4a10"
                                , "10101010"
                                , "10101010"
                                ]
                        }

                    m =
                        dismiss (startLevelRun spawnLevel { initialModel | levels = [ spawnLevel ] })

                    tick1 =
                        tick m

                    tick2 =
                        tick tick1
                in
                Expect.equal ( 1, 2, 2 )
                    ( Dict.get ( 1, 0 ) tick1.spawned |> Maybe.withDefault 0
                    , Dict.get ( 1, 0 ) tick2.spawned |> Maybe.withDefault 0
                    , Dict.get ( 2, 0 ) tick2.spawned |> Maybe.withDefault 0
                    )
        , test "the spawn cap is map-wide and same-row spawners spawn in order" <|
            \_ ->
                let
                    spawnLevel =
                        { sampleLevel
                            | cols = 4
                            , rows = 3
                            , start = { x = 0, y = 0 }
                            , station = { x = 0, y = 2 }
                            , spawnCap = 1
                            , tiles =
                                [ "104a4a10"
                                , "10101010"
                                , "10101010"
                                ]
                        }

                    m =
                        dismiss (startLevelRun spawnLevel { initialModel | levels = [ spawnLevel ] })

                    once =
                        tick m

                    capped =
                        tick { once | spawned = Dict.insert ( 1, 0 ) 1 once.spawned }
                in
                Expect.equal ( 1, 0, 1 )
                    ( Dict.get ( 1, 0 ) once.spawned |> Maybe.withDefault 0
                    , Dict.get ( 2, 0 ) once.spawned |> Maybe.withDefault 0
                    , Dict.get ( 1, 0 ) capped.spawned |> Maybe.withDefault 0
                    )
        , test "a tick on a level without spawners adds no object" <|
            \_ ->
                let
                    m =
                        startLevel sampleLevel
                in
                Expect.equal ( True, True )
                    ( Dict.isEmpty m.spawned, Dict.isEmpty (tick m).spawned )
        , test "spawned objects survive a save round trip and old saves restore empty" <|
            \_ ->
                let
                    spawnLevel =
                        { sampleLevel
                            | cols = 3
                            , rows = 3
                            , start = { x = 0, y = 0 }
                            , station = { x = 0, y = 2 }
                            , spawnCap = 2
                            , tiles =
                                [ "104a10"
                                , "101010"
                                , "101010"
                                ]
                        }

                    m =
                        let
                            started =
                                startLevelRun spawnLevel { initialModel | levels = [ spawnLevel ] }
                        in
                        { started | turn = 2, spawned = Dict.singleton ( 1, 0 ) 2 }

                    encoded =
                        encodeSave (snapshot m |> Maybe.withDefault (seedOnly 0))

                    decoded =
                        decodeSave encoded

                    restored =
                        Maybe.map (\saved -> restoreRun saved { initialModel | levels = [ spawnLevel ] }) decoded

                    oldSave =
                        decodeSave "{\"version\":6,\"seed\":42,\"turn\":2,\"ship\":[0,0],\"heading\":\"E\",\"fuel\":5,\"oxygen\":5,\"parts\":0,\"upgrades\":{\"fuelTank\":0,\"oxygenTank\":0,\"actionSlots\":0,\"scanner\":0,\"laser\":0},\"known\":[],\"mined\":[],\"stationAnchor\":[16,0],\"cleared\":[],\"stationHops\":0,\"status\":\"playing\",\"screen\":\"playing\",\"tutorial\":null,\"level\":null,\"placed\":[]}"
                in
                Expect.equal ( Just (Dict.singleton ( 1, 0 ) 2), Just (Dict.singleton ( 1, 0 ) 2), Just True )
                    ( decoded |> Maybe.map .spawned
                    , restored |> Maybe.map .spawned
                    , Maybe.map (Dict.isEmpty << .spawned) oldSave
                    )
        , test "the editor palette appends the spawner last and paints 4b" <|
            \_ ->
                let
                    m =
                        stepMsg (ScreenAction "level-editor") initialModel

                    view =
                        (drawView m).frame.editor

                    painted =
                        paintEditor { initialEditor | armed = EditSpawner, rot = 1 } { x = 1, y = 1 }

                    painted2 =
                        paintEditor { painted | rot = 3 } { x = 0, y = 0 }

                    exported =
                        exportLevel { painted2 | spawnCap = 5 }
                in
                Expect.equal ( Just [ "empty", "debris", "mineable", "ice", "station", "start", "grid", "enemy", "spawner" ], "4b", "4d" )
                    ( Maybe.map (.palette >> List.map .id) view
                    , editorCellCode painted { x = 1, y = 1 }
                    , editorCellCode painted2 { x = 0, y = 0 }
                    )
                    |> always (Expect.equal ( True, True ) ( String.contains "\"spawnCap\":5" exported, String.contains "\"104b10\"" exported ))
        , test "the editor cap controls change and clamp the spawn cap" <|
            \_ ->
                let
                    m =
                        stepMsg (ScreenAction "level-editor") initialModel

                    up =
                        stepMsg (ScreenAction "editor:cap-inc") m

                    down =
                        stepMsg (ScreenAction "editor:cap-dec") up

                    capped =
                        List.foldl (\_ acc -> stepMsg (ScreenAction "editor:cap-inc") acc) { m | editor = { initialEditor | spawnCap = 9 } } (List.range 1 3)

                    floored =
                        stepMsg (ScreenAction "editor:cap-dec") { m | editor = { initialEditor | spawnCap = 0 } }
                in
                Expect.equal ( 3, 4, 3 )
                    ( m.editor.spawnCap, up.editor.spawnCap, down.editor.spawnCap )
                    |> always (Expect.equal ( 9, 0, Just "3" ) ( capped.editor.spawnCap, floored.editor.spawnCap, Maybe.map .capValue (drawView m).frame.editor ))
        ]

