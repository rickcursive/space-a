module GameTest exposing (suite)

import Expect
import Main exposing (..)
import Test exposing (Test, describe, test)


suite : Test
suite =
    describe "Spacea"
        [ worldGridTests
        , fogTests
        , turnQueueTests
        , tickTests
        , pocTests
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
