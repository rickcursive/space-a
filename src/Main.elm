port module Main exposing (..)

import Bitwise
import Dict exposing (Dict)
import Set exposing (Set)


-- PORTS


port draw : DrawView -> Cmd msg


port tileHover : (Maybe TilePos -> msg) -> Sub msg


port tileTap : (TilePos -> msg) -> Sub msg


port hudAction : (String -> msg) -> Sub msg


port menuAction : (String -> msg) -> Sub msg


port viewportSize : (Viewport -> msg) -> Sub msg


type alias TilePos =
    { col : Int
    , row : Int
    }


type alias ButtonView =
    { label : String
    , enabled : Bool
    }


type alias HudView =
    { fuel : Int
    , oxygen : Int
    , turn : Int
    , status : String
    , queue : List String
    , maxActions : Int
    , actions : List ButtonView
    , undoEnabled : Bool
    , submitEnabled : Bool
    }


type alias MenuView =
    { anchor : TilePos
    , options : List ButtonView
    }


type alias DrawView =
    { width : Int
    , height : Int
    , logicalWidth : Int
    , logicalHeight : Int
    , tileSize : Int
    , scale : Int
    , hudHeight : Int
    , hud : HudView
    , menu : Maybe MenuView
    , tiles : List TileView
    , interactive : Bool
    , borders : List BorderView
    , queuePath : List TilePos
    , hoverPath : List TilePos
    , target : Maybe TilePos
    }


type alias BorderView =
    { col : Int
    , row : Int
    , side : String
    }


type alias Viewport =
    { width : Int
    , height : Int
    }


type alias TileView =
    { col : Int
    , row : Int
    , kind : String
    , vis : String
    }


-- WORLD


type alias Coord =
    { x : Int
    , y : Int
    }


type alias Seed =
    Int


type Resource
    = Fuel
    | Oxygen


type Tile
    = Empty
    | Debris
    | Salvage Resource
    | Station


type Action
    = North
    | East
    | South
    | West
    | Scan


type Status
    = Playing
    | Won
    | Lost


startCoord : Coord
startCoord =
    { x = 0, y = 0 }


stationOffset : Coord
stationOffset =
    { x = 3, y = 0 }


stationCoord : Coord
stationCoord =
    add startCoord stationOffset


add : Coord -> Coord -> Coord
add a b =
    { x = a.x + b.x, y = a.y + b.y }


hash : Seed -> Int -> Int -> Int
hash seed x y =
    let
        h0 =
            Bitwise.xor (seed * 374761393) (Bitwise.xor (x * 668265263) (y * 2147483647))

        h1 =
            Bitwise.xor h0 (Bitwise.shiftRightZfBy 13 h0)

        h2 =
            h1 * 1274126177
    in
    Bitwise.xor h2 (Bitwise.shiftRightZfBy 16 h2)


tileAt : Seed -> Coord -> Tile
tileAt seed c =
    if c == stationCoord then
        Station

    else if c == startCoord then
        Empty

    else
        case modBy 100 (hash seed c.x c.y) of
            n ->
                if n < 15 then
                    Debris

                else if n < 20 then
                    Salvage Fuel

                else if n < 25 then
                    Salvage Oxygen

                else
                    Empty


-- MODEL


type alias Model =
    { seed : Seed
    , ship : Coord
    , fuel : Int
    , oxygen : Int
    , queue : List Action
    , known : Set ( Int, Int )
    , collected : Set ( Int, Int )
    , turn : Int
    , status : Status
    , viewport : Viewport
    , interactive : Bool
    , hovered : Maybe Coord
    , menu : Maybe Coord
    }


maxActions : Int
maxActions =
    4


startFuel : Int
startFuel =
    8


startOxygen : Int
startOxygen =
    8


salvageAmount : Int
salvageAmount =
    2


initialSeed : Seed
initialSeed =
    42


init : Seed -> Model
init seed =
    { seed = seed
    , ship = startCoord
    , fuel = startFuel
    , oxygen = startOxygen
    , queue = []
    , known = Set.fromList [ key startCoord, key stationCoord ]
    , collected = Set.empty
    , turn = 0
    , status = Playing
    , viewport = { width = 1280, height = 720 }
    , interactive = False
    , hovered = Nothing
    , menu = Nothing
    }


type Visibility
    = Unseen
    | Visited


key : Coord -> ( Int, Int )
key c =
    ( c.x, c.y )


visibility : Model -> Coord -> Visibility
visibility model c =
    if Set.member (key c) model.known then
        Visited

    else
        Unseen


neighbours : Coord -> Set ( Int, Int )
neighbours c =
    Set.fromList
        (List.filter (\p -> p /= key c)
            (List.concatMap
                (\dy -> List.map (\dx -> ( c.x + dx, c.y + dy )) [ -1, 0, 1 ])
                [ -1, 0, 1 ]
            )
        )


move : Coord -> Model -> Model
move d model =
    let
        target =
            add model.ship d

        tile =
            if Set.member (key target) model.collected then
                Empty

            else
                tileAt model.seed target

        moved =
            { model | ship = target, known = Set.insert (key target) model.known }
    in
    case tile of
        Debris ->
            { model | known = Set.insert (key target) model.known }

        Salvage Fuel ->
            { moved | fuel = model.fuel + salvageAmount, collected = Set.insert (key target) model.collected }

        Salvage Oxygen ->
            { moved | oxygen = model.oxygen + salvageAmount, collected = Set.insert (key target) model.collected }

        _ ->
            moved


step : Action -> Model -> Model
step action model =
    if model.ship == stationCoord then
        model

    else
        case action of
            North ->
                move { x = 0, y = -1 } model

            East ->
                move { x = 1, y = 0 } model

            South ->
                move { x = 0, y = 1 } model

            West ->
                move { x = -1, y = 0 } model

            Scan ->
                { model | known = Set.union model.known (neighbours model.ship) }


addAction : Action -> Model -> Model
addAction action model =
    if List.length model.queue < maxActions then
        { model | queue = model.queue ++ [ action ] }

    else
        model


removeAction : Model -> Model
removeAction model =
    { model | queue = List.take (List.length model.queue - 1) model.queue }


undoAction : Model -> Model
undoAction model =
    let
        undone =
            removeAction model

        anchor =
            if List.isEmpty undone.queue then
                Nothing

            else
                let
                    origin =
                        queueOrigin undone
                in
                if origin == undone.ship then
                    Nothing

                else
                    Just origin
    in
    case model.menu of
        Just _ ->
            { undone | menu = anchor }

        Nothing ->
            undone


resolve : Model -> Model
resolve model =
    List.foldl step model model.queue


tick : Model -> Model
tick model =
    { model
        | fuel = max 0 (model.fuel - 1)
        , oxygen = max 0 (model.oxygen - 1)
    }


evaluate : Model -> Status
evaluate model =
    if model.ship == stationCoord then
        Won

    else if model.fuel <= 0 || model.oxygen <= 0 then
        Lost

    else
        Playing


submit : Model -> Model
submit model =
    if model.status /= Playing then
        model

    else
        let
            ticked =
                tick (resolve model)
        in
        { ticked
            | queue = []
            , turn = ticked.turn + 1
            , status = evaluate ticked
            , interactive = False
            , hovered = Nothing
            , menu = Nothing
        }


-- NAVIGATION


cardinalDeltas : List Coord
cardinalDeltas =
    [ { x = 0, y = -1 }
    , { x = 1, y = 0 }
    , { x = 0, y = 1 }
    , { x = -1, y = 0 }
    ]


unkey : ( Int, Int ) -> Coord
unkey pair =
    { x = Tuple.first pair, y = Tuple.second pair }


blocked : Model -> Coord -> Bool
blocked model c =
    not (Set.member (key c) model.collected)
        && Set.member (key c) model.known
        && tileAt model.seed c == Debris


previewMove : Coord -> Model -> Model
previewMove d model =
    let
        target =
            add model.ship d
    in
    if blocked model target then
        model

    else
        { model | ship = target }


previewStep : Action -> Model -> Model
previewStep action model =
    if model.ship == stationCoord then
        model

    else
        case action of
            North ->
                previewMove { x = 0, y = -1 } model

            East ->
                previewMove { x = 1, y = 0 } model

            South ->
                previewMove { x = 0, y = 1 } model

            West ->
                previewMove { x = -1, y = 0 } model

            Scan ->
                model


queueOrigin : Model -> Coord
queueOrigin model =
    (List.foldl previewStep model model.queue).ship


queuePositions : Model -> List Coord
queuePositions model =
    let
        collect action ( m, acc ) =
            let
                nextModel =
                    previewStep action m
            in
            case acc of
                last :: _ ->
                    if last == nextModel.ship then
                        ( nextModel, acc )

                    else
                        ( nextModel, nextModel.ship :: acc )

                [] ->
                    ( nextModel, [ nextModel.ship ] )

        ( _, rev ) =
            List.foldl collect ( model, [] ) model.queue
    in
    List.reverse rev


type alias Parents =
    Dict ( Int, Int ) (Maybe ( Int, Int ))


reachableCells : Model -> Parents
reachableCells model =
    let
        budget =
            max 0 (maxActions - List.length model.queue)

        origin =
            queueOrigin model

        expand frontier parents =
            List.foldl
                (\c ( next, ps ) ->
                    List.foldl
                        (\d ( nextAcc, psAcc ) ->
                            let
                                n =
                                    add c d
                            in
                            if Dict.member (key n) psAcc || blocked model n then
                                ( nextAcc, psAcc )

                            else
                                ( n :: nextAcc, Dict.insert (key n) (Just (key c)) psAcc )
                        )
                        ( next, ps )
                        cardinalDeltas
                )
                ( [], parents )
                frontier

        loop depth frontier parents =
            if depth >= budget || List.isEmpty frontier then
                parents

            else
                let
                    ( next, ps ) =
                        expand frontier parents
                in
                loop (depth + 1) next ps
    in
    loop 0 [ origin ] (Dict.singleton (key origin) Nothing)


pathCoords : Coord -> Parents -> Maybe (List Coord)
pathCoords target parents =
    let
        go c acc =
            case Dict.get (key c) parents of
                Nothing ->
                    Nothing

                Just Nothing ->
                    Just (c :: acc)

                Just (Just p) ->
                    go (unkey p) (c :: acc)
    in
    go target []


movesBetween : Coord -> Coord -> Maybe Action
movesBetween from to =
    if to == { x = from.x + 1, y = from.y } then
        Just East

    else if to == { x = from.x - 1, y = from.y } then
        Just West

    else if to == { x = from.x, y = from.y + 1 } then
        Just South

    else if to == { x = from.x, y = from.y - 1 } then
        Just North

    else
        Nothing


pathActions : Model -> Coord -> Maybe (List Action)
pathActions model target =
    pathCoords target (reachableCells model)
        |> Maybe.andThen
            (\coords ->
                List.foldl
                    (\c ( from, acc ) ->
                        case acc of
                            Nothing ->
                                ( c, Nothing )

                            Just actions ->
                                case movesBetween from c of
                                    Just a ->
                                        ( c, Just (actions ++ [ a ]) )

                                    Nothing ->
                                        ( c, Nothing )
                    )
                    ( queueOrigin model, Just [] )
                    (List.drop 1 coords)
                    |> Tuple.second
            )


viewportToWorld : Model -> TilePos -> Coord
viewportToWorld model pos =
    let
        ( cols, rows ) =
            gridSize model.viewport
    in
    { x = model.ship.x + pos.col - (cols // 2)
    , y = model.ship.y + pos.row - (rows // 2)
    }


worldToViewport : Model -> Coord -> TilePos
worldToViewport model c =
    let
        ( cols, rows ) =
            gridSize model.viewport
    in
    { col = c.x - model.ship.x + (cols // 2)
    , row = c.y - model.ship.y + (rows // 2)
    }


hoverTile : Maybe TilePos -> Model -> Model
hoverTile maybePos model =
    if not model.interactive then
        model

    else
        case maybePos of
            Just pos ->
                { model | hovered = Just (viewportToWorld model pos) }

            Nothing ->
                { model | hovered = Nothing }


tapTile : TilePos -> Model -> Model
tapTile pos model =
    let
        world =
            viewportToWorld model pos
    in
    if model.status /= Playing then
        model

    else if world == model.ship then
        { model | interactive = not model.interactive, hovered = Nothing, menu = Nothing }

    else if not model.interactive then
        model

    else if model.menu /= Nothing then
        case model.menu of
            Just anchor ->
                if world == anchor then
                    { model | menu = Nothing }

                else
                    tapTile pos { model | menu = Nothing }

            Nothing ->
                model

    else if model.hovered == Just world then
        if model.queue /= [] && world == queueOrigin model then
            { model | menu = Just world }

        else
            case pathActions model world of
                Just actions ->
                    let
                        committed =
                            List.foldl addAction model actions

                        anchor =
                            queueOrigin committed
                    in
                    if committed.queue /= model.queue && anchor /= committed.ship then
                        { committed | menu = Just anchor }

                    else
                        committed

                Nothing ->
                    model

    else
        { model | hovered = Just world }


-- VIEW


type Msg
    = AddAction Action
    | RemoveAction
    | Submit
    | Resize Int Int
    | HoverTile (Maybe TilePos)
    | TapTile TilePos
    | MenuScan
    | MenuUndo
    | HudAction String
    | MenuAction String


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    let
        next =
            case msg of
                AddAction a ->
                    addAction a model

                RemoveAction ->
                    undoAction model

                Submit ->
                    submit model

                Resize w h ->
                    { model | viewport = { width = w, height = h } }

                HoverTile maybePos ->
                    hoverTile maybePos model

                TapTile pos ->
                    tapTile pos model

                MenuScan ->
                    let
                        scanned =
                            addAction Scan model
                    in
                    { scanned | menu = Nothing }

                MenuUndo ->
                    undoAction model

                HudAction label ->
                    case hudMessage label of
                        Just m ->
                            update m model
                                |> Tuple.first

                        Nothing ->
                            model

                MenuAction label ->
                    case menuMessage label of
                        Just m ->
                            update m model
                                |> Tuple.first

                        Nothing ->
                            model
    in
    ( next, drawCmd next )


hudMessage : String -> Maybe Msg
hudMessage label =
    case label of
        "N" ->
            Just (AddAction North)

        "E" ->
            Just (AddAction East)

        "S" ->
            Just (AddAction South)

        "W" ->
            Just (AddAction West)

        "Scan" ->
            Just (AddAction Scan)

        "Undo" ->
            Just RemoveAction

        "Submit" ->
            Just Submit

        _ ->
            Nothing


menuMessage : String -> Maybe Msg
menuMessage label =
    case label of
        "Scan" ->
            Just MenuScan

        "Undo" ->
            Just MenuUndo

        "Submit" ->
            Just Submit

        _ ->
            Nothing


tileSize : Int
tileSize =
    16


pixelScale : Viewport -> Int
pixelScale viewport =
    if viewport.width < 720 then
        2

    else
        3


hudHeight : Viewport -> Int
hudHeight viewport =
    if viewport.width < 720 then
        88

    else
        48


logicalWidth : Viewport -> Int
logicalWidth viewport =
    max 1 (viewport.width // pixelScale viewport)


logicalHeight : Viewport -> Int
logicalHeight viewport =
    max 1 (viewport.height // pixelScale viewport)


gridSize : Viewport -> ( Int, Int )
gridSize viewport =
    ( max 1 (logicalWidth viewport // tileSize)
    , max 1 ((logicalHeight viewport - hudHeight viewport) // tileSize)
    )


kindName : Tile -> String
kindName tile =
    case tile of
        Empty ->
            "empty"

        Debris ->
            "debris"

        Salvage Fuel ->
            "fuel"

        Salvage Oxygen ->
            "oxygen"

        Station ->
            "station"


visName : Visibility -> String
visName vis =
    case vis of
        Unseen ->
            "unseen"

        Visited ->
            "visited"


tileViewAt : Model -> Int -> Int -> Int -> Int -> TileView
tileViewAt model cols rows col row =
    let
        c =
            { x = model.ship.x + col - (cols // 2), y = model.ship.y + row - (rows // 2) }

        tile =
            if Set.member (key c) model.collected then
                Empty

            else
                tileAt model.seed c
    in
    { col = col
    , row = row
    , kind = kindName tile
    , vis = visName (visibility model c)
    }


reachableBorders : Model -> List BorderView
reachableBorders model =
    bordersForCells
        model
        (blocked model)
        (Set.fromList (Dict.keys (reachableCells model)))


bordersForCells : Model -> (Coord -> Bool) -> Set ( Int, Int ) -> List BorderView
bordersForCells model skipNeighbour cells =
    let
        sides =
            [ ( { x = 0, y = -1 }, "top" )
            , ( { x = 1, y = 0 }, "right" )
            , ( { x = 0, y = 1 }, "bottom" )
            , ( { x = -1, y = 0 }, "left" )
            ]
    in
    List.concatMap
        (\pair ->
            let
                c =
                    unkey pair

                vp =
                    worldToViewport model c
            in
            List.filterMap
                (\( d, side ) ->
                    let
                        n =
                            add c d
                    in
                    if Set.member (key n) cells || skipNeighbour n then
                        Nothing

                    else
                        Just { col = vp.col, row = vp.row, side = side }
                )
                sides
        )
        (Set.toList cells)


drawView : Model -> DrawView
drawView model =
        let
            ( cols, rows ) =
                gridSize model.viewport

            parents =
                reachableCells model

            hoveredPath =
                if model.interactive then
                    case model.hovered of
                        Just target ->
                            case pathCoords target parents of
                                Just coords ->
                                    List.drop 1 coords

                                Nothing ->
                                    []

                        Nothing ->
                            []

                else
                    []

            queueCells =
                queuePositions model

            playing =
                model.status == Playing

            canAdd =
                playing && List.length model.queue < maxActions

            statusLabel =
                case model.status of
                    Playing ->
                        ""

                    Won ->
                        "DOCKED"

                    Lost ->
                        "GAME OVER"

            hud =
                { fuel = model.fuel
                , oxygen = model.oxygen
                , turn = model.turn
                , status = statusLabel
                , queue = List.map actionLabel model.queue
                , maxActions = maxActions
                , actions = List.map (\a -> { label = actionLabel a, enabled = canAdd }) allActions
                , undoEnabled = playing && not (List.isEmpty model.queue)
                , submitEnabled = playing
                }

            menu =
                if model.interactive then
                    Maybe.map
                        (\anchor ->
                            { anchor = worldToViewport model anchor
                            , options = List.map menuOptionView (menuButtons model)
                            }
                        )
                        model.menu

                else
                    Nothing
        in
        { width = cols * tileSize
        , height = rows * tileSize + hudHeight model.viewport
        , logicalWidth = logicalWidth model.viewport
        , logicalHeight = logicalHeight model.viewport
        , tileSize = tileSize
        , scale = pixelScale model.viewport
        , hudHeight = hudHeight model.viewport
        , hud = hud
        , menu = menu
        , tiles =
            List.concatMap
                (\row -> List.map (\col -> tileViewAt model cols rows col row) (List.range 0 (cols - 1)))
                (List.range 0 (rows - 1))
        , interactive = model.interactive
        , borders =
            if model.interactive then
                reachableBorders model

            else
                []
        , queuePath =
            if model.interactive then
                List.map (worldToViewport model) queueCells

            else
                []
        , hoverPath =
            if model.interactive then
                List.map (worldToViewport model) hoveredPath

            else
                []
        , target =
            if model.interactive then
                Maybe.map (worldToViewport model) model.hovered

            else
                Nothing
        }


menuOptionView : { label : String, msg : Msg, disabled : Bool } -> ButtonView
menuOptionView option =
    { label = option.label
    , enabled = not option.disabled
    }


drawCmd : Model -> Cmd Msg
drawCmd model =
    draw (drawView model)


menuButtons : Model -> List { label : String, msg : Msg, disabled : Bool }
menuButtons model =
    [ { label = "Scan"
      , msg = MenuScan
      , disabled = List.length model.queue >= maxActions
      }
    , { label = "Undo"
      , msg = MenuUndo
      , disabled = False
      }
    , { label = "Submit"
      , msg = Submit
      , disabled = False
      }
    ]


allActions : List Action
allActions =
    [ North, East, South, West, Scan ]


actionLabel : Action -> String
actionLabel action =
    case action of
        North ->
            "N"

        East ->
            "E"

        South ->
            "S"

        West ->
            "W"

        Scan ->
            "Scan"


main : Program () Model Msg
main =
    Platform.worker
        { init =
            \_ ->
                let
                    model =
                        init initialSeed
                in
                ( model, drawCmd model )
        , update = update
        , subscriptions =
            \_ ->
                Sub.batch
                    [ viewportSize (\vp -> Resize vp.width vp.height)
                    , tileHover HoverTile
                    , tileTap TapTile
                    , hudAction HudAction
                    , menuAction MenuAction
                    ]
        }
