port module Main exposing (..)

import Bitwise
import Browser
import Browser.Dom
import Browser.Events
import Css exposing (px)
import Html.Styled as Html exposing (Html, button, div, text)
import Html.Styled.Attributes as StyledAttr
import Html.Styled.Events exposing (onClick)
import Set exposing (Set)
import Task


-- PORTS


port draw : DrawView -> Cmd msg


type alias DrawView =
    { width : Int
    , height : Int
    , tileSize : Int
    , scale : Int
    , tiles : List TileView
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
        }


-- VIEW


type Msg
    = AddAction Action
    | RemoveAction
    | Submit
    | Resize Int Int


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    let
        next =
            case msg of
                AddAction a ->
                    addAction a model

                RemoveAction ->
                    removeAction model

                Submit ->
                    submit model

                Resize w h ->
                    { model | viewport = { width = w, height = h } }
    in
    ( next, drawCmd next )


tileSize : Int
tileSize =
    16


pixelScale : Int
pixelScale =
    3


gridSize : Viewport -> ( Int, Int )
gridSize viewport =
    ( max 1 (viewport.width // (tileSize * pixelScale))
    , max 1 (viewport.height // (tileSize * pixelScale))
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


drawView : Model -> DrawView
drawView model =
    let
        ( cols, rows ) =
            gridSize model.viewport
    in
    { width = cols * tileSize
    , height = rows * tileSize
    , tileSize = tileSize
    , scale = pixelScale
    , tiles =
        List.concatMap
            (\row -> List.map (\col -> tileViewAt model cols rows col row) (List.range 0 (cols - 1)))
            (List.range 0 (rows - 1))
    }


drawCmd : Model -> Cmd Msg
drawCmd model =
    draw (drawView model)


view : Model -> Html Msg
view model =
    div [ StyledAttr.css [ Css.displayFlex, Css.flexDirection Css.column, Css.padding (px 8), Css.fontFamily Css.monospace ] ]
        [ div [ StyledAttr.css [ Css.marginBottom (px 8) ] ] (List.map (viewActionButton model) allActions)
        , div [ StyledAttr.css [ Css.marginBottom (px 8) ] ]
            [ button [ onClick RemoveAction ] [ text "Undo" ]
            , button [ onClick Submit ] [ text "Submit" ]
            ]
        , div [ StyledAttr.css [ Css.marginBottom (px 4) ] ]
            [ text (String.fromInt model.fuel ++ " fuel / " ++ String.fromInt model.oxygen ++ " oxygen") ]
        , div [ StyledAttr.css [ Css.marginBottom (px 4) ] ]
            [ text ("Queue: " ++ String.join " -> " (List.map actionLabel model.queue)) ]
        , div [ StyledAttr.css [ Css.marginBottom (px 4) ] ] [ text (String.fromInt model.turn ++ " turns") ]
        , case model.status of
            Playing ->
                text ""

            Won ->
                text "Docked. You win."

            Lost ->
                text "Out of resources. Game over."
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


viewActionButton : Model -> Action -> Html Msg
viewActionButton model action =
    button
        [ onClick (AddAction action)
        , StyledAttr.disabled (model.status /= Playing || List.length model.queue >= maxActions)
        ]
        [ text (actionLabel action) ]


viewportCmd : Cmd Msg
viewportCmd =
    Task.perform
        (\vp -> Resize (round vp.viewport.width) (round vp.viewport.height))
        Browser.Dom.getViewport


main : Program () Model Msg
main =
    Browser.element
        { init =
            \_ ->
                let
                    model =
                        init initialSeed
                in
                ( model, Cmd.batch [ drawCmd model, viewportCmd ] )
        , update = update
        , subscriptions = \_ -> Browser.Events.onResize Resize
        , view = \m -> Html.toUnstyled (view m)
        }
