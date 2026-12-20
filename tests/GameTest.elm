module GameTest exposing (suite)

import Dict
import Expect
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
        , test "coordinates are unique integer pairs" <|
            \_ ->
                Expect.notEqual (key { x = 1, y = 2 }) (key { x = 2, y = 1 })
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
        , test "far tile starts unseen" <|
            \_ ->
                Expect.equal Unseen (visibility (init 42) { x = 0, y = 5 })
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

                    m =
                        submit { base | queue = [ Scan ] }

                    ring =
                        List.filter (\c -> visibility m c == Visited)
                            [ { x = -1, y = -1 }
                            , { x = 0, y = -1 }
                            , { x = 1, y = -1 }
                            , { x = -1, y = 0 }
                            , { x = 1, y = 0 }
                            , { x = -1, y = 1 }
                            , { x = 0, y = 1 }
                            , { x = 1, y = 1 }
                            ]
                in
                Expect.equal 8 (List.length ring)
        , test "scanned tiles stay visible when the ship leaves" <|
            \_ ->
                let
                    base =
                        init 42

                    scanned =
                        submit { base | queue = [ Scan ] }

                    moved =
                        submit { scanned | queue = [ North ] }
                in
                Expect.equal Visited (visibility moved { x = -1, y = 0 })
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
                        submit (addAction East (init 42))
                in
                Expect.equal ( 1, startFuel - 1, startOxygen - 1 )
                    ( m.turn, m.fuel, m.oxygen )
        ]


tickTests : Test
tickTests =
    describe "world tick"
        [ test "tick consumes fuel and oxygen" <|
            \_ ->
                let
                    m =
                        tick (init 42)
                in
                Expect.equal ( startFuel - 1, startOxygen - 1 ) ( m.fuel, m.oxygen )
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
        , test "fuel salvage restores fuel" <|
            \_ ->
                let
                    coord =
                        firstTile 7 (\t -> t == Salvage Fuel)

                    base =
                        init 7

                    m =
                        { base | ship = { x = coord.x - 1, y = coord.y } }
                in
                Expect.equal (startFuel + salvageAmount) (resolve { m | queue = [ East ] }).fuel
        , test "oxygen salvage restores oxygen" <|
            \_ ->
                let
                    coord =
                        firstTile 7 (\t -> t == Salvage Oxygen)

                    base =
                        init 7

                    m =
                        { base | ship = { x = coord.x - 1, y = coord.y } }
                in
                Expect.equal (startOxygen + salvageAmount) (resolve { m | queue = [ East ] }).oxygen
        , test "docking with resources wins" <|
            \_ ->
                let
                    base =
                        init 42

                    m =
                        { base | ship = { x = stationCoord.x - 1, y = stationCoord.y } }
                in
                Expect.equal Won (submit { m | queue = [ East ] }).status
        , test "docking wins even when the tick empties resources" <|
            \_ ->
                let
                    base =
                        init 42

                    m =
                        { base | ship = { x = stationCoord.x - 1, y = stationCoord.y }, fuel = 1, oxygen = 1 }
                in
                Expect.equal Won (submit { m | queue = [ East ] }).status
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
                Expect.equal ( stationCoord, Won ) ( ended.ship, ended.status )
        , test "depleting fuel loses" <|
            \_ ->
                let
                    base =
                        init 42
                in
                Expect.equal Lost (submit { base | fuel = 1 }).status
        , test "depleting oxygen loses" <|
            \_ ->
                let
                    base =
                        init 42
                in
                Expect.equal Lost (submit { base | oxygen = 1 }).status
        ]


navigationTests : Test
navigationTests =
    let
        -- seed 37: (1,0) is debris with clear cells below/around
        base =
            init 37

        tapAt model coord =
            tapTile (worldToViewport model coord) model
    in
    describe "tile navigation"
        [ test "tapping the ship toggles interactive mode" <|
            \_ ->
                let
                    on =
                        tapAt base startCoord

                    off =
                        tapAt on startCoord
                in
                Expect.equal ( True, False ) ( on.interactive, off.interactive )
        , test "first tap previews, second tap appends" <|
            \_ ->
                let
                    on =
                        tapAt base startCoord

                    target =
                        { x = 2, y = 0 }

                    once =
                        tapAt on target

                    twice =
                        tapAt once target
                in
                Expect.equal ( Just target, [], [ East, East ] )
                    ( once.hovered, once.queue, twice.queue )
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
                    ( [ key (queueOrigin full) ], 2 * maxActions * (maxActions + 1) + 1 )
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
        , test "appending respects the action limit" <|
            \_ ->
                let
                    -- [South, East] ends at (1,1) with 2 slots left; (3,1) is 2 moves away
                    on =
                        { base | interactive = True, queue = [ South, East ] }

                    target =
                        { x = 3, y = 1 }

                    afterTap =
                        tapAt (tapAt on target) target
                in
                Expect.equal ( maxActions, 2, Just target )
                    ( List.length afterTap.queue, List.length afterTap.queue - 2, afterTap.hovered )
        , test "appended moves resolve on submit" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ South, East ] }

                    target =
                        { x = 3, y = 1 }

                    committed =
                        tapAt (tapAt on target) target

                    submitted =
                        submit committed
                in
                Expect.equal ( { x = 3, y = 1 }, 1, Playing )
                    ( submitted.ship, submitted.turn, submitted.status )
        , test "undo removes one appended step" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    afterTap =
                        tapAt (tapAt on target) target

                    undone =
                        removeAction afterTap
                in
                Expect.equal [ East ] undone.queue
        , test "submit clears interactive mode" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, hovered = Just { x = 1, y = 0 } }

                    done =
                        submit on
                in
                Expect.equal ( False, Nothing ) ( done.interactive, done.hovered )
        , test "queue preview does not stop at unseen debris" <|
            \_ ->
                let
                    -- seed 37: (1,0) is debris and starts unseen; (2,0) is empty
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    afterTap =
                        tapAt (tapAt on target) target

                    preview =
                        drawView afterTap
                in
                Expect.equal
                    ( [ East, East ], True )
                    ( afterTap.queue, List.member (worldToViewport afterTap target) preview.queuePath )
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
                            preview.borders
                in
                Expect.equal ( True, False, False )
                    ( hasBorder { x = 0, y = -maxActions } "top"
                    , hasBorder { x = 0, y = 0 } "top"
                    , hasBorder { x = 1, y = 0 } "left"
                    )
        , test "outline skips edges next to known debris" <|
            \_ ->
                let
                    -- seed 37: (1,0) is debris; make it known
                    on =
                        { base | interactive = True, known = Set.insert ( 1, 0 ) base.known }

                    preview =
                        drawView on

                    hasBorder coord side =
                        List.any
                            (\b ->
                                { col = b.col, row = b.row }
                                    == worldToViewport on coord
                                    && b.side == side
                            )
                            preview.borders
                in
                Expect.equal ( False, False, True )
                    ( hasBorder { x = 0, y = 0 } "right"
                    , hasBorder { x = 1, y = 0 } "left"
                    , hasBorder { x = 0, y = -maxActions } "top"
                    )
        , test "path preview fills tiles without an outline" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt (tapAt on target) target

                    preview =
                        drawView committed
                in
                Expect.equal
                    ( 2, 0 )
                    ( List.length preview.queuePath
                    , List.length preview.hoverPath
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
                    ( List.length preview.hoverPath
                    , List.member targetVp preview.hoverPath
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
                    ( List.length preview.hoverPath, preview.target )
        , test "hover sets and clears the hovered tile only in interactive mode" <|
            \_ ->
                let
                    targetVp =
                        worldToViewport base { x = 2, y = 0 }

                    off =
                        { base | interactive = False }

                    on =
                        { base | interactive = True }

                    hoveredOn =
                        hoverTile (Just targetVp) on

                    cleared =
                        hoverTile Nothing hoveredOn
                in
                Expect.equal
                    ( Nothing, Just { x = 2, y = 0 }, Nothing )
                    ( (hoverTile (Just targetVp) off).hovered
                    , hoveredOn.hovered
                    , cleared.hovered
                    )
        , test "taps do nothing after the game ends" <|
            \_ ->
                let
                    ended =
                        { base | status = Won }

                    tapped =
                        tapAt (tapAt ended startCoord) { x = 2, y = 0 }
                in
                Expect.equal ( False, Nothing ) ( tapped.interactive, tapped.hovered )
        , test "committing a reachable tile opens the menu at the queue end" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt (tapAt on target) target
                in
                Expect.equal ( Just target, [ East, East ] ) ( committed.menu, committed.queue )
        , test "tapping the endpoint closes the menu" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt (tapAt on target) target

                    closed =
                        tapAt committed target
                in
                Expect.equal ( Nothing, committed.queue ) ( closed.menu, closed.queue )
        , test "tapping another tile closes the menu and previews that tile" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt (tapAt on target) target

                    other =
                        { x = 2, y = 1 }

                    moved =
                        tapAt committed other
                in
                Expect.equal ( Nothing, Just other, committed.queue )
                    ( moved.menu, moved.hovered, moved.queue )
        , test "committing an unreachable tile does not open the menu" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2 * maxActions, y = 0 }

                    tapped =
                        tapAt (tapAt on target) target
                in
                Expect.equal ( Nothing, [] ) ( tapped.menu, tapped.queue )
        , test "empty queue does not open the menu" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    toggled =
                        tapAt on startCoord
                in
                Expect.equal ( False, Nothing ) ( toggled.interactive, toggled.menu )
        , test "a scan-only queue still toggles mode when tapping the ship" <|
            \_ ->
                let
                    on =
                        { base | interactive = True, queue = [ Scan ], hovered = Just startCoord }

                    toggled =
                        tapAt on startCoord
                in
                Expect.equal ( False, Nothing ) ( toggled.interactive, toggled.menu )
        , test "tapping the queue-end tile reopens a closed menu" <|
            \_ ->
                let
                    on =
                        { base | interactive = True }

                    target =
                        { x = 2, y = 0 }

                    committed =
                        tapAt (tapAt on target) target

                    closed =
                        tapAt committed target

                    reopened =
                        tapAt closed target
                in
                Expect.equal ( Nothing, Just target, committed.queue )
                    ( closed.menu, reopened.menu, reopened.queue )
        , test "turning interactive mode off closes the menu" <|
            \_ ->
                let
                    opened =
                        { base
                            | interactive = True
                            , queue = [ East, East ]
                            , hovered = Just { x = 2, y = 0 }
                            , menu = Just { x = 2, y = 0 }
                        }

                    toggled =
                        tapAt opened startCoord
                in
                Expect.equal ( False, Nothing ) ( toggled.interactive, toggled.menu )
        , test "menu Undo closes the menu when the new queue end is the ship tile" <|
            \_ ->
                let
                    opened =
                        { base
                            | interactive = True
                            , queue = [ East, West, Scan ]
                            , hovered = Just { x = 0, y = 0 }
                            , menu = Just { x = 0, y = 0 }
                        }

                    ( next, _ ) =
                        update MenuUndo opened
                in
                Expect.equal ( [ East, West ], Nothing ) ( next.queue, next.menu )
        , test "MenuScan appends a scan and closes the menu" <|
            \_ ->
                let
                    opened =
                        { base
                            | interactive = True
                            , queue = [ East, East ]
                            , hovered = Just { x = 2, y = 0 }
                            , menu = Just { x = 2, y = 0 }
                        }

                    ( next, _ ) =
                        update MenuScan opened
                in
                Expect.equal ( [ East, East, Scan ], Nothing ) ( next.queue, next.menu )
        , test "MenuScan does nothing when the queue is full" <|
            \_ ->
                let
                    full =
                        { base
                            | interactive = True
                            , queue = List.repeat maxActions North
                            , hovered = Just { x = 0, y = -maxActions }
                            , menu = Just { x = 0, y = -maxActions }
                        }

                    ( next, _ ) =
                        update MenuScan full
                in
                Expect.equal ( full.queue, Nothing ) ( next.queue, next.menu )
        , test "menu Undo removes the last action and moves the menu to the new queue end" <|
            \_ ->
                let
                    opened =
                        { base
                            | interactive = True
                            , queue = [ East, East ]
                            , hovered = Just { x = 2, y = 0 }
                            , menu = Just { x = 2, y = 0 }
                        }

                    ( next, _ ) =
                        update MenuUndo opened
                in
                Expect.equal ( [ East ], Just { x = 1, y = 0 } ) ( next.queue, next.menu )
        , test "menu Undo closes the menu when the queue empties" <|
            \_ ->
                let
                    opened =
                        { base
                            | interactive = True
                            , queue = [ East ]
                            , hovered = Just { x = 1, y = 0 }
                            , menu = Just { x = 1, y = 0 }
                        }

                    ( next, _ ) =
                        update MenuUndo opened
                in
                Expect.equal ( [], Nothing ) ( next.queue, next.menu )
        , test "menu Submit resolves the turn and closes the menu" <|
            \_ ->
                let
                    opened =
                        { base
                            | interactive = True
                            , queue = [ East, East ]
                            , hovered = Just { x = 2, y = 0 }
                            , menu = Just { x = 2, y = 0 }
                        }

                    ( next, _ ) =
                        update Submit opened
                in
                Expect.equal ( { x = 2, y = 0 }, 1, ( False, Nothing ) )
                    ( next.ship, next.turn, ( next.interactive, next.menu ) )
        , test "Scan is disabled in the menu only when the queue is full" <|
            \_ ->
                let
                    open =
                        { base | interactive = True, queue = [ East ], menu = Just { x = 1, y = 0 } }

                    full =
                        { open | queue = List.repeat maxActions North, menu = Just { x = 0, y = -maxActions } }

                    scanDisabled m =
                        List.filterMap
                            (\o ->
                                if o.label == "Scan" then
                                    Just o.disabled

                                else
                                    Nothing
                            )
                            (menuButtons m)

                    othersEnabled m =
                        List.all (\o -> o.label == "Scan" || not o.disabled) (menuButtons m)
                in
                Expect.all
                    [ \_ -> Expect.equal [ False ] (scanDisabled open)
                    , \_ -> Expect.equal [ True ] (scanDisabled full)
                    , \_ -> Expect.equal True (othersEnabled open)
                    , \_ -> Expect.equal True (othersEnabled full)
                    ]
                    ()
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
                    ( view.width, view.height, view.scale )
        , test "narrow viewports use a coarser scale and a taller HUD" <|
            \_ ->
                let
                    view =
                        drawView phone

                    ( cols, rows ) =
                        gridSize phone.viewport
                in
                Expect.equal ( ( 2, 88 ), ( cols * tileSize, rows * tileSize + 88 ) )
                    ( ( view.scale, view.hudHeight ), ( view.width, view.height ) )
        ]


hudTests : Test
hudTests =
    let
        base =
            init 42

        full =
            { base | queue = List.repeat maxActions North }

        openMenu =
            { base | interactive = True, queue = [ East, East ], menu = Just { x = 2, y = 0 } }

        step msg m =
            update msg m |> Tuple.first
    in
    describe "HUD and menu payload"
        [ test "HUD shows current resources and turn" <|
            \_ ->
                let
                    view =
                        drawView base
                in
                Expect.equal ( startFuel, startOxygen, ( 0, "" ) )
                    ( view.hud.fuel, view.hud.oxygen, ( view.hud.turn, view.hud.status ) )
        , test "HUD shows end status" <|
            \_ ->
                Expect.equal ( "DOCKED", "GAME OVER" )
                    ( (drawView { base | status = Won }).hud.status
                    , (drawView { base | status = Lost }).hud.status
                    )
        , test "action buttons are disabled when the queue is full" <|
            \_ ->
                Expect.equal ( True, False )
                    ( List.all .enabled (drawView base).hud.actions
                    , List.all .enabled (drawView full).hud.actions
                    )
        , test "action buttons and submit are disabled after the game ends" <|
            \_ ->
                let
                    view =
                        drawView { base | status = Lost, queue = [ North ] }
                in
                Expect.equal ( False, False, False )
                    ( List.all .enabled view.hud.actions, view.hud.undoEnabled, view.hud.submitEnabled )
        , test "undo is disabled on an empty queue" <|
            \_ ->
                Expect.equal ( False, True )
                    ( (drawView base).hud.undoEnabled
                    , (drawView { base | queue = [ North ] }).hud.undoEnabled
                    )        , test "HUD queue carries action labels" <|
            \_ ->
                Expect.equal [ "N", "E", "Scan" ]
                    (drawView { base | queue = [ North, East, Scan ] }).hud.queue
        , test "menu payload anchors at the viewport tile and lists options" <|
            \_ ->
                let
                    menu =
                        (drawView openMenu).menu

                    options m =
                        Maybe.map (\v -> List.map (\o -> ( o.label, o.enabled )) v.options) m
                in
                Expect.equal
                    ( Just ( worldToViewport openMenu { x = 2, y = 0 } )
                    , Just [ ( "Scan", True ), ( "Undo", True ), ( "Submit", True ) ]
                    , Just [ ( "Scan", False ), ( "Undo", True ), ( "Submit", True ) ]
                    )
                    ( Maybe.map .anchor menu
                    , options menu
                    , options (drawView { openMenu | queue = List.repeat maxActions North, menu = Just { x = 0, y = -maxActions } }).menu
                    )
        , test "menu payload is absent outside interactive mode" <|
            \_ ->
                Expect.equal Nothing (drawView { openMenu | interactive = False }).menu
        , test "HUD action labels route to the existing messages" <|
            \_ ->
                let
                    after label m =
                        step (HudAction label) m
                in
                Expect.equal ( ( [ North ], [ East ] ), ( [], 1 ) )
                    ( ( (after "N" base).queue
                      , (after "E" base).queue
                      )
                    , ( (after "Undo" { base | queue = [ North ] }).queue
                      , (after "Submit" base).turn
                      )
                    )
        , test "menu action labels route to the existing messages" <|
            \_ ->
                Expect.equal ( [ East, East, Scan ], [ East ], 1 )
                    ( (step (MenuAction "Scan") openMenu).queue
                    , (step (MenuAction "Undo") openMenu).queue
                    , (step (MenuAction "Submit") openMenu).turn
                    )
        , test "unknown action labels are ignored" <|
            \_ ->
                Expect.equal ( base, openMenu )
                    ( step (HudAction "Bogus") base, step (MenuAction "Bogus") openMenu )
        ]


firstClear : Seed -> Coord
firstClear seed =
    let
        clear c =
            tileAt seed c == Empty && tileAt seed { x = c.x, y = c.y - 1 } == Empty && tileAt seed { x = c.x + 1, y = c.y - 1 } == Empty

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
        found =
            List.concatMap
                (\y ->
                    List.filterMap
                        (\x ->
                            let
                                c =
                                    { x = x, y = y }
                            in
                            if matches (tileAt seed c) then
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
                                        tileAt seed d == Debris
                                            && tileAt seed left /= Station
                                            && tileAt seed left /= Debris
                                            && tileAt seed right /= Station
                                            && tileAt seed right /= Debris
                                            && tileAt seed { x = x + 1, y = y + 1 } == Empty
                                            && tileAt seed { x = x + 1, y = y - 1 } == Empty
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
