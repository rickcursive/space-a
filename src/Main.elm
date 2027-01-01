port module Main exposing (..)

import Bitwise
import Dict exposing (Dict)
import Json.Decode as JD
import Json.Encode as E
import Set exposing (Set)


-- PORTS


port draw : DrawView -> Cmd msg


port tileHover : (Maybe TilePos -> msg) -> Sub msg


port tileTap : (TilePos -> msg) -> Sub msg


port hudAction : (String -> msg) -> Sub msg


port keyAction : (String -> msg) -> Sub msg


port mapAction : (String -> msg) -> Sub msg


port viewportSize : (Viewport -> msg) -> Sub msg


port frame : (Float -> msg) -> Sub msg


port pan : (PanEvent -> msg) -> Sub msg


port screenAction : (String -> msg) -> Sub msg


port dialogueTap : (String -> msg) -> Sub msg


port shipTap : (Bool -> msg) -> Sub msg


port requestSeed : () -> Cmd msg


port seedReceived : (Int -> msg) -> Sub msg


port saveState : String -> Cmd msg


port loadState : () -> Cmd msg


port stateLoaded : (String -> msg) -> Sub msg


port saveLevelState : String -> Cmd msg


port loadLevelState : () -> Cmd msg


port levelStateLoaded : (String -> msg) -> Sub msg


port downloadLevel : { name : String, content : String } -> Cmd msg


port pickLevel : () -> Cmd msg


port levelFile : (String -> msg) -> Sub msg


port editName : Bool -> Cmd msg


port nameText : (String -> msg) -> Sub msg


port settingsState : String -> Cmd msg


port loadSettings : () -> Cmd msg


port settingsLoaded : (String -> msg) -> Sub msg


type alias TilePos =
    { col : Int
    , row : Int
    }


type alias PanEvent =
    { phase : String
    , x : Float
    , y : Float
    }


type alias ButtonView =
    { id : String
    , label : String
    , enabled : Bool
    }


type alias UpgradeRowView =
    { id : String
    , level : Int
    , maxLevel : Int
    , cost : Int
    , enabled : Bool
    }


type alias Rect =
    { x : Int
    , y : Int
    , w : Int
    , h : Int
    }


type alias PlacedText =
    { x : Int
    , y : Int
    , text : String
    }


type alias PlacedButton =
    { id : String
    , label : String
    , enabled : Bool
    , x : Int
    , y : Int
    , w : Int
    , h : Int
    , price : Maybe Int
    }


type alias PlacedWallet =
    { x : Int
    , y : Int
    , count : Int
    }


type alias StationGauge =
    { x : Int
    , y : Int
    , cells : Int
    }


type alias StationRow =
    { id : String
    , kind : String
    , rect : Rect
    , sprite : Maybe Rect
    , gauge : Maybe StationGauge
    , amount : Maybe PlacedText
    , level : PlacedText
    , pill : PlacedButton
    }


type alias StationLayout =
    { box : Rect
    , title : PlacedText
    , wallet : Maybe PlacedWallet
    , rows : List StationRow
    , buttons : List PlacedButton
    , separators : List Rect
    }


type alias AbilityView =
    { key : String
    , ability : String
    , armed : Bool
    , enabled : Bool
    }


type alias PartView =
    { key : String
    , kind : String
    , price : Int
    , rot : Int
    , armed : Bool
    , enabled : Bool
    }


type alias MarkView =
    { col : Int
    , row : Int
    , kind : String
    , bright : Bool
    }


type alias HudView =
    { fuel : Int
    , maxFuel : Int
    , oxygen : Int
    , maxOxygen : Int
    , parts : Int
    , turn : Int
    , status : String
    , queue : List String
    , maxActions : Int
    , abilities : List AbilityView
    , undoEnabled : Bool
    , submitEnabled : Bool
    , activeSlot : Maybe Int
    , fuelFlash : Bool
    , oxygenFlash : Bool
    , flashProgress : Float
    , buildMode : Bool
    , buildParts : List PartView
    , placed : Int
    , rot : Int
    }


type alias EditorPaletteView =
    { id : String
    , key : String
    , armed : Bool
    , x : Int
    , y : Int
    , w : Int
    , h : Int
    , rot : Int
    }


type alias EditorView =
    { cellCount : Int
    , palette : List EditorPaletteView
    , buttons : List PlacedButton
    , barY : Int
    , nameField : Rect
    , name : String
    , editingName : Bool
    , importError : Maybe String
    , spawnCap : Int
    , capValue : String
    , gridX : Int
    , gridY : Int
    , startCol : Maybe Int
    , startRow : Maybe Int
    , armedId : String
    , hoverCol : Maybe Int
    , hoverRow : Maybe Int
    , hoverOk : Bool
    , rot : Int
    }


type alias ScreenView =
    { kind : String
    , resource : String
    , title : String
    , lines : List String
    , turns : Int
    , buttons : List ButtonView
    , rows : List UpgradeRowView
    , layout : Maybe StationLayout
    }


type alias DialogueView =
    { text : String
    , revealed : Int
    , complete : Bool
    , promptOn : Bool
    , line : Int
    , total : Int
    }


type alias DrawView =
    { world : WorldView
    , frame : FrameView
    }


type alias WorldView =
    { width : Int
    , height : Int
    , tileSize : Int
    , camFracX : Float
    , camFracY : Float
    , tiles : String
    }


type alias FrameView =
    { logicalWidth : Int
    , logicalHeight : Int
    , scale : Int
    , hudHeight : Int
    , hud : HudView
    , dialogue : Maybe DialogueView
    , marks : List MarkView
    , minimap : Maybe MinimapView
    , map : Maybe MapView
    , screen : Maybe ScreenView
    , interactive : Bool
    , borders : List BorderView
    , queuePath : List ArrowView
    , hoverPath : List ArrowView
    , target : Maybe TilePos
    , debug : Maybe DebugView
    , shipX : Float
    , shipY : Float
    , shipHeading : String
    , thrusting : Bool
    , cue : Maybe CueView
    , log : List LogView
    , logFlights : List LogFlight
    , iconFlights : List IconFlightView
    , executing : Bool
    , animating : Bool
    , tutorial : Maybe TutorialView
    , cockpit : CockpitView
    , stationArrow : Maybe StationArrow
    , buildPreview : Maybe BuildPreviewView
    , editor : Maybe EditorView
    }


type alias BuildPreviewView =
    { col : Int
    , row : Int
    , kind : String
    , rot : Int
    , ok : Bool
    }


type alias StationArrow =
    { side : String
    , x : Int
    , y : Int
    }


type alias TutorialView =
    { step : String
    , blinkOn : Bool
    , tiles : List TilePos
    }


type alias CockpitView =
    { queue : Bool
    , submit : Bool
    , abilities : Bool
    , fuel : Bool
    , oxygen : Bool
    , stats : Bool
    , tabs : Bool
    , buildTabEnabled : Bool
    , blink : String
    , blinkOn : Bool
    , dim : Bool
    }


fullCockpit : CockpitView
fullCockpit =
    { queue = True
    , submit = True
    , abilities = True
    , fuel = True
    , oxygen = True
    , stats = True
    , tabs = True
    , buildTabEnabled = True
    , blink = ""
    , blinkOn = True
    , dim = False
    }


type alias DebugView =
    { seed : Int
    , x : Int
    , y : Int
    }


minimapCells : Int
minimapCells =
    25


minimapMargin : Int
minimapMargin =
    2


mapMargin : Int
mapMargin =
    4


type alias MinimapView =
    { x : Int
    , y : Int
    , w : Int
    , h : Int
    , cols : Int
    , rows : Int
    , cell : Int
    , tiles : String
    , shipCol : Int
    , shipRow : Int
    , shipHeading : String
    , viewCol : Int
    , viewRow : Int
    , viewCols : Int
    , viewRows : Int
    }


type alias MapView =
    { x : Int
    , y : Int
    , w : Int
    , h : Int
    , cols : Int
    , rows : Int
    , cell : Int
    , gridX : Int
    , gridY : Int
    , originX : Int
    , originY : Int
    , tiles : String
    , shipCol : Int
    , shipRow : Int
    , shipHeading : String
    , titleX : Int
    , titleY : Int
    , close : PlacedButton
    }


type alias Bounds =
    { minX : Int
    , maxX : Int
    , minY : Int
    , maxY : Int
    }


type alias CueView =
    { kind : String
    , resource : String
    , amount : Int
    , gains : List GainView
    , progress : Float
    , x : Float
    , y : Float
    }


type alias GainView =
    { resource : String
    , amount : Int
    }


type alias PickupLogEntry =
    { resource : Yield
    , amount : Int
    , age : Float
    , target : Coord
    }


type alias IconFlight =
    { kind : String
    , target : Coord
    , age : Float
    }


type alias IconFlightView =
    { kind : String
    , progress : Float
    , x : Float
    , y : Float
    }


type alias LogView =
    { resource : String
    , amount : Int
    , alpha : Float
    }


type alias LogFlight =
    { resource : String
    , amount : Int
    , progress : Float
    , x : Float
    , y : Float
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


type alias ArrowView =
    { col : Int
    , row : Int
    , dir : String
    }


-- WORLD


type alias Coord =
    { x : Int
    , y : Int
    }


type alias Seed =
    Int


type Tile
    = Empty
    | Debris
    | MineableDebris
    | Ice
    | Enemy
    | Station
    | Spawner
    | FreighterPart PartKind


type PartKind
    = Cockpit
    | Hull
    | Engine
    | Cargo


type alias PlacedPart =
    { kind : PartKind
    , rot : Int
    }


type Yield
    = YieldPart
    | YieldOxygen
    | YieldFuel
    | YieldNothing


type alias MinedYield =
    { part : Int
    , oxygen : Int
    , fuel : Int
    }


noYield : MinedYield
noYield =
    { part = 0, oxygen = 0, fuel = 0 }


type Action
    = North
    | East
    | South
    | West
    | Scan
    | Ping
    | Laser Coord


type Dir
    = DN
    | DE
    | DS
    | DW


type Status
    = Playing
    | Lost


type Screen
    = ScreenTitle
    | ScreenHelp
    | ScreenPlaying
    | ScreenStation
    | ScreenResult
    | ScreenLevels
    | ScreenEditor


type alias ManualLevel =
    { name : String
    , originX : Int
    , originY : Int
    , cols : Int
    , rows : Int
    , start : Coord
    , startRot : Int
    , station : Coord
    , spawnCap : Int
    , tiles : List String
    }


manualLevels : List ManualLevel
manualLevels =
    []


defaultSpawnCap : Int
defaultSpawnCap =
    3


findManualLevel : List ManualLevel -> String -> Maybe ManualLevel
findManualLevel levels name =
    List.head (List.filter (\l -> l.name == name) levels)


manualOriginX : Int
manualOriginX =
    0


manualOriginY : Int
manualOriginY =
    0


manualInBounds : ManualLevel -> Coord -> Bool
manualInBounds level c =
    c.x >= level.originX && c.y >= level.originY && c.x < level.originX + level.cols && c.y < level.originY + level.rows


manualCodeTile : String -> Tile
manualCodeTile code =
    case String.left 1 code of
        "2" ->
            Debris

        "3" ->
            Enemy

        "4" ->
            Spawner

        "6" ->
            MineableDebris

        "7" ->
            Ice

        "5" ->
            Station

        _ ->
            Empty


manualCellCode : ManualLevel -> Coord -> String
manualCellCode level c =
    if not (manualInBounds level c) then
        "90"

    else
        let
            ix =
                c.x - level.originX

            iy =
                c.y - level.originY
        in
        level.tiles
            |> List.drop iy
            |> List.head
            |> Maybe.withDefault ""
            |> String.slice (ix * 2) (ix * 2 + 2)


manualWallAt : ManualLevel -> Coord -> Bool
manualWallAt level c =
    not (manualInBounds level c) || String.left 1 (manualCellCode level c) == "9"


manualTileAt : ManualLevel -> Coord -> Tile
manualTileAt level c =
    manualCellCode level c |> manualOrientedTile


type EditorKind
    = EditEmpty
    | EditDebris
    | EditMineable
    | EditIce
    | EditStation
    | EditStart
    | EditGrid
    | EditEnemy
    | EditSpawner


type alias EditorState =
    { cells : Set ( Int, Int )
    , tiles : Dict ( Int, Int ) Tile
    , rots : Dict ( Int, Int ) Int
    , name : String
    , startRot : Int
    , start : Maybe Coord
    , station : Maybe Coord
    , spawnCap : Int
    , armed : EditorKind
    , editingName : Bool
    , importError : Maybe String
    , hovered : Maybe Coord
    , originX : Float
    , originY : Float
    , rot : Int
    }


initialEditor : EditorState
initialEditor =
    { cells =
        Set.fromList
            (List.concatMap
                (\y -> List.map (\x -> ( x, y )) [ 0, 1, 2 ])
                [ 0, 1, 2 ]
            )
    , tiles = Dict.empty
    , rots = Dict.empty
    , name = ""
    , startRot = 0
    , start = Nothing
    , station = Nothing
    , spawnCap = defaultSpawnCap
    , armed = EditEmpty
    , editingName = False
    , importError = Nothing
    , hovered = Nothing
    , originX = 0
    , originY = 0
    , rot = 0
    }


openEditor : Model -> EditorState
openEditor model =
    let
        ( cols, rows ) =
            gridSize model.viewport
    in
    { initialEditor
        | originX = toFloat (max 0 ((cols - 3) // 2))
        , originY = toFloat (max 0 ((rows - 3) // 2))
    }


editorKinds : List ( EditorKind, String )
editorKinds =
    [ ( EditEmpty, "empty" )
    , ( EditDebris, "debris" )
    , ( EditMineable, "mineable" )
    , ( EditIce, "ice" )
    , ( EditStation, "station" )
    , ( EditStart, "start" )
    , ( EditGrid, "grid" )
    , ( EditEnemy, "enemy" )
    , ( EditSpawner, "spawner" )
    ]


editorKindFromId : String -> Maybe EditorKind
editorKindFromId id =
    editorKinds
        |> List.filter (\( _, kindId ) -> kindId == id)
        |> List.head
        |> Maybe.map Tuple.first


editorKindId : EditorKind -> String
editorKindId kind =
    editorKinds
        |> List.filter (\( k, _ ) -> k == kind)
        |> List.head
        |> Maybe.map Tuple.second
        |> Maybe.withDefault "empty"


startCoord : Coord
startCoord =
    { x = 0, y = 0 }


stationOffset : Coord
stationOffset =
    { x = 16, y = 0 }


stationCoord : Coord
stationCoord =
    add startCoord stationOffset


stationCellsAt : Coord -> List Coord
stationCellsAt anchor =
    [ anchor
    , add anchor { x = 1, y = 0 }
    , add anchor { x = 0, y = 1 }
    , add anchor { x = 1, y = 1 }
    ]


onStationAt : Coord -> Coord -> Bool
onStationAt anchor c =
    List.member c (stationCellsAt anchor)


stationCells : List Coord
stationCells =
    stationCellsAt stationCoord


onStation : Coord -> Bool
onStation c =
    onStationAt stationCoord c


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
    tileAtWith (corridor seed) seed c


tileAtWith : List Coord -> Seed -> Coord -> Tile
tileAtWith path seed c =
    tileAtWithIndex (corridorIndexFrom path) seed c


corridorIndexFrom : List Coord -> Dict ( Int, Int ) Int
corridorIndexFrom path =
    Dict.fromList (List.indexedMap (\i c -> ( key c, i )) path)


ringCells : List Coord
ringCells =
    List.filter (\c -> c /= startCoord)
        (List.concatMap
            (\dy -> List.map (\dx -> add startCoord { x = dx, y = dy }) [ -1, 0, 1 ])
            [ -1, 0, 1 ]
        )


-- The tutorial block is static: the starting ring is the same for every seed,
-- with mineable debris at the top-left ring tile and ice at the bottom-right.
ringIceCell : Coord
ringIceCell =
    add startCoord { x = 1, y = 1 }


ringMineableCell : Coord
ringMineableCell =
    add startCoord { x = -1, y = -1 }


startingRing : List ( Coord, Tile )
startingRing =
    List.map
        (\c ->
            if c == ringIceCell then
                ( c, Ice )

            else if c == ringMineableCell then
                ( c, MineableDebris )

            else
                ( c, Empty )
        )
        ringCells


ringTileAt : Coord -> Maybe Tile
ringTileAt c =
    case List.filter (\( cell, _ ) -> cell == c) startingRing of
        ( _, tile ) :: _ ->
            Just tile

        [] ->
            Nothing


ringMineableCoord : Maybe Coord
ringMineableCoord =
    Just ringMineableCell


ringIceCoord : Maybe Coord
ringIceCoord =
    Just ringIceCell


tileAtWithIndex : Dict ( Int, Int ) Int -> Seed -> Coord -> Tile
tileAtWithIndex index seed c =
    tileAtWithIndexAt stationCoord Set.empty Dict.empty Dict.empty index seed c


tileAtWithIndexAt : Coord -> Set ( Int, Int ) -> Dict ( Int, Int ) Int -> Dict ( Int, Int ) PlacedPart -> Dict ( Int, Int ) Int -> Seed -> Coord -> Tile
tileAtWithIndexAt anchor cleared hits placed index seed c =
    baseTileAt anchor cleared placed index seed c
        |> applyHits hits seed c


baseTileAt : Coord -> Set ( Int, Int ) -> Dict ( Int, Int ) PlacedPart -> Dict ( Int, Int ) Int -> Seed -> Coord -> Tile
baseTileAt anchor cleared placed index seed c =
    if onStationAt anchor c then
        Station

    else if Set.member (key c) cleared then
        Empty

    else
        case Dict.get (key c) placed of
            Just part ->
                FreighterPart part.kind

            Nothing ->
                if c == startCoord then
                    Empty

                else
                    case ringTileAt c of
                        Just t ->
                            t

                        Nothing ->
                            case Dict.get (key c) index of
                                Just p ->
                                    corridorTile (max 0 (Dict.size index - 1)) seed c p

                                Nothing ->
                                    seededTile seed c


initialCycles : Seed -> Coord -> Tile -> Int
initialCycles seed c tile =
    if c == ringMineableCell then
        3

    else if c == ringIceCell then
        2

    else
        let
            h =
                hash seed c.x (c.y + 101)
        in
        case tile of
            Ice ->
                2 + modBy 4 h

            MineableDebris ->
                2 + modBy 4 h

            _ ->
                1 + modBy 3 h


hitsOn : Dict ( Int, Int ) Int -> Coord -> Int
hitsOn hits c =
    Maybe.withDefault 0 (Dict.get (key c) hits)


applyHits : Dict ( Int, Int ) Int -> Seed -> Coord -> Tile -> Tile
applyHits hits seed c tile =
    case tile of
        MineableDebris ->
            if hitsOn hits c >= initialCycles seed c tile then
                Empty

            else
                tile

        Ice ->
            if hitsOn hits c >= initialCycles seed c tile then
                Empty

            else
                tile

        _ ->
            tile


remainingCycles : Seed -> Dict ( Int, Int ) Int -> Coord -> Tile -> Int
remainingCycles seed hits c tile =
    max 0 (initialCycles seed c tile - hitsOn hits c)


isMineableTile : Tile -> Bool
isMineableTile tile =
    case tile of
        MineableDebris ->
            True

        Ice ->
            True

        _ ->
            False


partKinds : List PartKind
partKinds =
    [ Cockpit, Hull, Engine, Cargo ]


partKindKey : PartKind -> Int
partKindKey kind =
    case kind of
        Cockpit ->
            1

        Hull ->
            2

        Engine ->
            3

        Cargo ->
            4


partKindAt : Int -> Maybe PartKind
partKindAt slot =
    List.head (List.drop (slot - 1) partKinds)


partKindId : PartKind -> String
partKindId kind =
    case kind of
        Cockpit ->
            "cockpit"

        Hull ->
            "hull"

        Engine ->
            "engine"

        Cargo ->
            "cargo"


partKindFromId : String -> Maybe PartKind
partKindFromId id =
    case id of
        "cockpit" ->
            Just Cockpit

        "hull" ->
            Just Hull

        "engine" ->
            Just Engine

        "cargo" ->
            Just Cargo

        _ ->
            Nothing


partKindDigit : PartKind -> String
partKindDigit kind =
    case kind of
        Cockpit ->
            "0"

        Hull ->
            "1"

        Engine ->
            "2"

        Cargo ->
            "3"


partKindFromDigit : String -> Maybe PartKind
partKindFromDigit digit =
    case digit of
        "0" ->
            Just Cockpit

        "1" ->
            Just Hull

        "2" ->
            Just Engine

        "3" ->
            Just Cargo

        _ ->
            Nothing


-- Tile second character for a freighter part: one hex digit packing the
-- rotation (0..3) in the high bits and the kind index (0..3) in the low bits,
-- so rotation 0 keeps the historic 80..83 codes.
partTileDigit : Int -> PartKind -> String
partTileDigit rot kind =
    let
        n =
            modBy 4 rot * 4 + (partKindKey kind - 1)
    in
    String.slice n (n + 1) "0123456789abcdef"


-- Manual level cell codes for orientable tiles: the 2-char code uses the same
-- tileCode alphabet as the world; a freighter part packs rotation into the
-- second char like partTileDigit.
tileForEditor : EditorState -> Coord -> Maybe Tile
tileForEditor ed c =
    if not (Set.member (key c) ed.cells) then
        Nothing

    else if ed.start == Just c then
        Just Empty

    else
        case ed.station of
            Just anchor ->
                if onStationAt anchor c then
                    Just Station

                else
                    Just (Maybe.withDefault Empty (Dict.get (key c) ed.tiles))

            Nothing ->
                Just (Maybe.withDefault Empty (Dict.get (key c) ed.tiles))


rotLetter : Int -> String
rotLetter rot =
    String.slice (modBy 4 rot) (modBy 4 rot + 1) "abcd"


rotIndex : String -> Int
rotIndex code =
    case String.left 1 code of
        "b" ->
            1

        "c" ->
            2

        "d" ->
            3

        _ ->
            0


rotatable : Tile -> Bool
rotatable tile =
    case tile of
        Debris ->
            True

        MineableDebris ->
            True

        Ice ->
            True

        Enemy ->
            True

        Spawner ->
            True

        _ ->
            False


editorCellCode : EditorState -> Coord -> String
editorCellCode ed c =
    case tileForEditor ed c of
        Nothing ->
            "90"

        Just tile ->
            if rotatable tile then
                tileCode tile ++ rotLetter (Maybe.withDefault 0 (Dict.get (key c) ed.rots))

            else
                tileCode tile ++ "0"


manualOrientedTile : String -> Tile
manualOrientedTile code =
    manualCodeTile code


hexValue : String -> Int
hexValue s =
    0


partTileFromDigit : String -> Maybe { kind : PartKind, rot : Int }
partTileFromDigit digit =
    case List.head (List.indexedMap (\i c -> ( String.fromChar c, i )) (String.toList "0123456789abcdef") |> List.filter (\( d, _ ) -> d == digit)) of
        Just ( _, n ) ->
            partKindAt (modBy 4 n + 1)
                |> Maybe.map (\kind -> { kind = kind, rot = n // 4 })

        Nothing ->
            Nothing


partPrice : PartKind -> Int
partPrice kind =
    case kind of
        Cockpit ->
            8

        Hull ->
            3

        Engine ->
            12

        Cargo ->
            5


-- Connection ports at north rotation as a bitmask: N=1, E=2, S=4, W=8.
-- Cockpit's nose faces north (closed), Engine's exhaust faces south
-- (closed); Hull and Cargo connect on all four sides. Mirrored by
-- freighterPorts in src/port.js.
partPorts : PartKind -> Int
partPorts kind =
    case kind of
        Cockpit ->
            14

        Hull ->
            15

        Engine ->
            11

        Cargo ->
            15


-- Turn a port mask clockwise by a quarter-turn count (N -> E -> S -> W).
rotatePorts : Int -> Int -> Int
rotatePorts rot mask =
    let
        go turns m =
            if turns <= 0 then
                m

            else
                go (turns - 1) (Bitwise.or (Bitwise.shiftLeftBy 1 (Bitwise.and m 7)) (Bitwise.shiftRightZfBy 3 (Bitwise.and m 8)))
    in
    go (modBy 4 rot) (Bitwise.and mask 15)


portsAt : PartKind -> Int -> Int
portsAt kind rot =
    rotatePorts rot (partPorts kind)


portBit : Coord -> Int
portBit d =
    if d == { x = 0, y = -1 } then
        1

    else if d == { x = 1, y = 0 } then
        2

    else if d == { x = 0, y = 1 } then
        4

    else if d == { x = -1, y = 0 } then
        8

    else
        0


portOn : PartKind -> Int -> Coord -> Bool
portOn kind rot delta =
    Bitwise.and (portsAt kind rot) (portBit delta) /= 0


corridorTile : Int -> Seed -> Coord -> Int -> Tile
corridorTile length seed c p =
    let
        t =
            seededTile seed c
    in
    if blocksMovement t then
        Empty

    else
        t


seededTile : Seed -> Coord -> Tile
seededTile seed c =
    case modBy 40 (hash seed c.x c.y) of
        n ->
            if n < 28 then
                Empty

            else if n < 34 then
                Debris

            else if n < 36 then
                MineableDebris

            else if n < 38 then
                Ice

            else
                Empty


blocksMovement : Tile -> Bool
blocksMovement tile =
    case tile of
        Debris ->
            True

        MineableDebris ->
            True

        Ice ->
            True

        Enemy ->
            True

        FreighterPart _ ->
            True

        _ ->
            False


dirStep : Int -> Int
dirStep n =
    if n > 0 then
        1

    else if n < 0 then
        -1

    else
        0


corridorMarginBetween : Coord -> Coord -> Int
corridorMarginBetween start station =
    let
        dx =
            abs (station.x - start.x)

        dy =
            abs (station.y - start.y)
    in
    max 2 ((dx + dy) // 2)


inCorridorBoxBetween : Coord -> Coord -> Coord -> Bool
inCorridorBoxBetween start station c =
    let
        m =
            corridorMarginBetween start station

        minX =
            min start.x station.x - m

        maxX =
            max start.x station.x + m

        minY =
            min start.y station.y - m

        maxY =
            max start.y station.y + m
    in
    c.x >= minX && c.x <= maxX && c.y >= minY && c.y <= maxY


inCorridorBox : Coord -> Bool
inCorridorBox c =
    inCorridorBoxBetween startCoord stationCoord c


maxWalkStepsBetween : Coord -> Coord -> Int
maxWalkStepsBetween start station =
    let
        dx =
            abs (station.x - start.x)

        dy =
            abs (station.y - start.y)
    in
    3 * (dx + dy) + 12


walkNodeBudget : Int
walkNodeBudget =
    600


walkRetries : Int
walkRetries =
    4


walkCandidates : Coord -> Coord -> Coord -> Set ( Int, Int ) -> List Coord
walkCandidates start station pos visited =
    List.filter
        (\n ->
            inCorridorBoxBetween start station n
                && not (Set.member (key n) visited)
                && (n == station || not (onStation n))
                && n /= ringIceCell
                && n /= ringMineableCell
        )
        (List.map (add pos) cardinalDeltas)


orderedWalkCandidates : Coord -> Coord -> Seed -> Int -> Coord -> Set ( Int, Int ) -> List Coord
orderedWalkCandidates start station seed nodesUsed pos visited =
    let
        candidates =
            walkCandidates start station pos visited

        distance c =
            abs (c.x - station.x) + abs (c.y - station.y)

        sorted =
            List.sortBy distance candidates
    in
    if modBy 100 (hash seed (nodesUsed + 1) 31) < 50 then
        sorted

    else
        case sorted of
            [] ->
                []

            _ ->
                let
                    index =
                        modBy (List.length sorted) (hash seed (nodesUsed + 5) 17)
                in
                List.drop index sorted ++ List.take index sorted


walkDfs : Coord -> Coord -> Seed -> Coord -> List Coord -> Set ( Int, Int ) -> Int -> Int -> ( Maybe (List Coord), Int )
walkDfs start station seed pos path visited depth nodesLeft =
    if pos == station then
        ( Just (List.reverse path), nodesLeft )

    else if nodesLeft <= 0 || depth >= maxWalkStepsBetween start station then
        ( Nothing, max 0 nodesLeft )

    else
        let
            nodesUsed =
                walkNodeBudget - nodesLeft

            candidates =
                orderedWalkCandidates start station seed nodesUsed pos visited

            try cands remaining =
                case cands of
                    [] ->
                        ( Nothing, remaining )

                    next :: rest ->
                        if remaining <= 0 then
                            ( Nothing, 0 )

                        else
                            let
                                ( result, after ) =
                                    walkDfs start station seed next (next :: path) (Set.insert (key next) visited) (depth + 1) (remaining - 1)
                            in
                            case result of
                                Just found ->
                                    ( Just found, after )

                                Nothing ->
                                    try rest after
        in
        try candidates (nodesLeft - 1)


walkAttempt : Coord -> Coord -> Seed -> Int -> Maybe (List Coord)
walkAttempt start station seed attempt =
    let
        attemptSeed =
            seed + attempt * 7919

        ( result, _ ) =
            walkDfs start station attemptSeed start [ start ] (Set.singleton (key start)) 0 walkNodeBudget
    in
    result


walkCorridorBetween : Coord -> Coord -> Seed -> Maybe (List Coord)
walkCorridorBetween start station seed =
    let
        tryAttempt attempt =
            if attempt > walkRetries then
                Nothing

            else
                case walkAttempt start station seed attempt of
                    Just path ->
                        Just path

                    Nothing ->
                        tryAttempt (attempt + 1)
    in
    tryAttempt 0


straightLegTiles : Coord -> Coord -> List Coord
straightLegTiles a b =
    let
        sx =
            dirStep (b.x - a.x)

        sy =
            dirStep (b.y - a.y)

        horizontal =
            if sx == 0 then
                []

            else
                List.map (\i -> { x = a.x + i * sx, y = a.y }) (List.range 1 (abs (b.x - a.x)))

        vertical =
            if sy == 0 then
                []

            else
                List.map (\i -> { x = b.x, y = a.y + i * sy }) (List.range 1 (abs (b.y - a.y)))
    in
    List.filter (\c -> c /= ringIceCell && c /= ringMineableCell) (horizontal ++ vertical)


straightCorridorBetween : Coord -> Coord -> List Coord
straightCorridorBetween start station =
    start :: straightLegTiles start station


corridorBetween : Coord -> Coord -> Seed -> List Coord
corridorBetween start station seed =
    Maybe.withDefault (straightCorridorBetween start station) (walkCorridorBetween start station seed)


corridor : Seed -> List Coord
corridor seed =
    corridorBetween startCoord stationCoord seed


onCorridor : Seed -> Coord -> Bool
onCorridor seed c =
    inCorridorBox c && List.member c (corridor seed)


corridorLength : Seed -> Int
corridorLength seed =
    max 0 (List.length (corridor seed) - 1)


-- MODEL


type alias Dialogue =
    { lines : List String
    , line : Int
    , elapsed : Float
    }


type Tutorial
    = TutorialPath
    | TutorialScanSlot
    | TutorialScanTarget
    | TutorialSubmit
    | TutorialLaserSlot
    | TutorialLaserTarget
    | TutorialSalvagePath
    | TutorialSalvageLaserSlot
    | TutorialSalvageTarget


type TutorialCue
    = CueQueue
    | CueOxygen
    | CueFuel
    | CueSubmit
    | CueScan
    | CueMining
    | CueScrap


type alias TutorialState =
    { step : Tutorial
    , elapsed : Float
    , scanQueued : Bool
    , laserDone : Bool
    , salvageDone : Bool
    , miningCued : Bool
    , oxygenCued : Bool
    , fuelCued : Bool
    , scrapCued : Bool
    , queueShown : Bool
    , oxygenShown : Bool
    , fuelShown : Bool
    , submitShown : Bool
    , scanShown : Bool
    , cue : Maybe TutorialCue
    }


initialTutorial : TutorialState
initialTutorial =
    { step = TutorialPath
    , elapsed = 0
    , scanQueued = False
    , laserDone = False
    , salvageDone = False
    , miningCued = False
    , oxygenCued = False
    , fuelCued = False
    , scrapCued = False
    , queueShown = False
    , oxygenShown = False
    , fuelShown = False
    , submitShown = False
    , scanShown = False
    , cue = Nothing
    }


type alias Model =
    { seed : Seed
    , ship : Coord
    , heading : Dir
    , fuel : Int
    , oxygen : Int
    , queue : List Action
    , known : Set ( Int, Int )
    , mined : Dict ( Int, Int ) Int
    , spawned : Dict ( Int, Int ) Int
    , placed : Dict ( Int, Int ) PlacedPart
    , stationAnchor : Coord
    , cleared : Set ( Int, Int )
    , stationHops : Int
    , turn : Int
    , parts : Int
    , upgrades : Upgrades
    , status : Status
    , screen : Screen
    , viewport : Viewport
    , interactive : Bool
    , hovered : Maybe Coord
    , dialogue : Maybe Dialogue
    , armed : Maybe Action
    , camera : Coord
    , camPos : { x : Float, y : Float }
    , camVel : { x : Float, y : Float }
    , pan : Maybe { x : Float, y : Float }
    , followSuspended : Bool
    , exec : Maybe Exec
    , glide : Maybe Glide
    , prevFrame : Float
    , corridorPath : List Coord
    , corridorIndex : Dict ( Int, Int ) Int
    , debug : Bool
    , debugTaps : Int
    , mapOpen : Bool
    , menuOpen : Bool
    , buildMode : Bool
    , armedPart : Maybe PartKind
    , buildRot : Int
    , placedThisTurn : Int
    , log : List PickupLogEntry
    , iconFlights : List IconFlight
    , tutorial : Maybe TutorialState
    , tutorialEnabled : Bool
    , settingsTouched : Bool
    , saved : Maybe SavedRun
    , savedLevel : Maybe SavedRun
    , level : Maybe ManualLevel
    , editor : EditorState
    , levels : List ManualLevel
    }


maxActions : Int
maxActions =
    4


type alias Upgrades =
    { fuelTank : Int
    , oxygenTank : Int
    , actionSlots : Int
    , scanner : Int
    , laser : Int
    }


type UpgradeTrack
    = FuelTank
    | OxygenTank
    | ActionSlots
    | Scanner
    | MiningLaser


noUpgrades : Upgrades
noUpgrades =
    { fuelTank = 0, oxygenTank = 0, actionSlots = 0, scanner = 0, laser = 0 }


fuelTankMax : Int
fuelTankMax =
    5


oxygenTankMax : Int
oxygenTankMax =
    5


actionSlotsMax : Int
actionSlotsMax =
    2


fuelTankGain : Int
fuelTankGain =
    4


oxygenTankGain : Int
oxygenTankGain =
    2


actionSlotGain : Int
actionSlotGain =
    1


scannerMax : Int
scannerMax =
    4


scannerGain : Int
scannerGain =
    1


laserMax : Int
laserMax =
    4


laserGain : Int
laserGain =
    1


upgradeLevel : UpgradeTrack -> Upgrades -> Int
upgradeLevel track upgrades =
    case track of
        FuelTank ->
            upgrades.fuelTank

        OxygenTank ->
            upgrades.oxygenTank

        ActionSlots ->
            upgrades.actionSlots

        Scanner ->
            upgrades.scanner

        MiningLaser ->
            upgrades.laser


upgradeMaxLevel : UpgradeTrack -> Int
upgradeMaxLevel track =
    case track of
        FuelTank ->
            fuelTankMax

        OxygenTank ->
            oxygenTankMax

        ActionSlots ->
            actionSlotsMax

        Scanner ->
            scannerMax

        MiningLaser ->
            laserMax


setUpgradeLevel : UpgradeTrack -> Int -> Upgrades -> Upgrades
setUpgradeLevel track level upgrades =
    case track of
        FuelTank ->
            { upgrades | fuelTank = level }

        OxygenTank ->
            { upgrades | oxygenTank = level }

        ActionSlots ->
            { upgrades | actionSlots = level }

        Scanner ->
            { upgrades | scanner = level }

        MiningLaser ->
            { upgrades | laser = level }


tankFuel : Model -> Int
tankFuel model =
    startFuel + fuelTankGain * model.upgrades.fuelTank


tankOxygen : Model -> Int
tankOxygen model =
    startOxygen + oxygenTankGain * model.upgrades.oxygenTank


actionLimit : Model -> Int
actionLimit model =
    maxActions + actionSlotGain * model.upgrades.actionSlots


scannerLevel : Model -> Int
scannerLevel model =
    model.upgrades.scanner


scannerRadius : Model -> Int
scannerRadius model =
    2 + scannerLevel model


laserRange : Model -> Int
laserRange model =
    1 + model.upgrades.laser * laserGain


withinLaserRange : Model -> Coord -> Coord -> Bool
withinLaserRange model a b =
    (a.x == b.x || a.y == b.y)
        && abs (a.x - b.x) + abs (a.y - b.y) <= laserRange model


-- Tiles strictly between two aligned coords, nearest first; unaligned gives [].
laserBeam : Model -> Coord -> Coord -> List Coord
laserBeam _ from to =
    let
        between a b =
            let
                delta =
                    dirStep (b - a)

                go n acc =
                    if n == b then
                        List.reverse acc

                    else
                        go (n + delta) (n :: acc)
            in
            go (a + delta) []
    in
    if from.x == to.x && from.y == to.y then
        []

    else if from.x == to.x then
        List.map (\y -> { x = from.x, y = y }) (between from.y to.y)

    else if from.y == to.y then
        List.map (\x -> { x = x, y = from.y }) (between from.x to.x)

    else
        []


-- A tile blocks the shot when it is known and is a movement blocker or the station;
-- empty space and unseen tiles never block targeting.
laserPathClear : Model -> Coord -> Coord -> Bool
laserPathClear model from to =
    List.all
        (\c ->
            let
                tile =
                    tileInModelAt model c
            in
            not (Set.member (key c) model.known)
                || (not (blocksMovement tile) && tile /= Station)
        )
        (laserBeam model from to)


canLaserShot : Model -> Coord -> Coord -> Bool
canLaserShot model from target =
    withinLaserRange model from target && laserPathClear model from target


-- Offsets of the cross around a target (same row or column only), nearest
-- ring first so the last-slot shortcut picks the closest known mineable tile.
laserReachOffsets : Int -> List Coord
laserReachOffsets radius =
    List.concatMap
        (\dy -> List.map (\dx -> { x = dx, y = dy }) (List.range -radius radius))
        (List.range -radius radius)
        |> List.filter (\d -> (d.x == 0 || d.y == 0) && abs d.x + abs d.y <= radius)
        |> List.sortBy (\d -> abs d.x + abs d.y)


upgradeCost : UpgradeTrack -> Int -> Int
upgradeCost track level =
    case track of
        Scanner ->
            scannerCost level

        MiningLaser ->
            scannerCost level

        _ ->
            3 * 2 ^ level


scannerCost : Int -> Int
scannerCost level =
    case level of
        0 ->
            5

        1 ->
            15

        2 ->
            40

        _ ->
            100


canBuyUpgrade : UpgradeTrack -> Model -> Bool
canBuyUpgrade track model =
    let
        level =
            upgradeLevel track model.upgrades
    in
    model.screen == ScreenStation
        && level < upgradeMaxLevel track
        && model.parts >= upgradeCost track level


buyUpgrade : UpgradeTrack -> Model -> Model
buyUpgrade track model =
    let
        level =
            upgradeLevel track model.upgrades
    in
    if canBuyUpgrade track model then
        let
            upgraded =
                { model
                    | upgrades = setUpgradeLevel track (level + 1) model.upgrades
                    , parts = model.parts - upgradeCost track level
                }
        in
        case track of
            FuelTank ->
                { upgraded | fuel = upgraded.fuel + fuelTankGain }

            OxygenTank ->
                { upgraded | oxygen = upgraded.oxygen + oxygenTankGain }

            ActionSlots ->
                upgraded

            Scanner ->
                upgraded

            MiningLaser ->
                upgraded

    else
        model


upgradeTrackId : UpgradeTrack -> String
upgradeTrackId track =
    case track of
        FuelTank ->
            "fuel-tank"

        OxygenTank ->
            "oxygen-tank"

        ActionSlots ->
            "action-slots"

        Scanner ->
            "scanner"

        MiningLaser ->
            "laser"


upgradeTracks : List UpgradeTrack
upgradeTracks =
    [ FuelTank, OxygenTank, ActionSlots, Scanner, MiningLaser ]


stationViews : Model -> List UpgradeRowView
stationViews model =
    List.map
        (\track ->
            let
                level =
                    upgradeLevel track model.upgrades

                maxLevel =
                    upgradeMaxLevel track

                atMax =
                    level >= maxLevel
            in
            { id = "upgrade:" ++ upgradeTrackId track
            , level = level
            , maxLevel = maxLevel
            , cost =
                if atMax then
                    0

                else
                    upgradeCost track level
            , enabled = canBuyUpgrade track model
            }
        )
        upgradeTracks


textW : String -> Int
textW s =
    if String.isEmpty s then
        0

    else
        String.length s * 6 - 1


type alias StationMetrics =
    { pad : Int
    , gap : Int
    , rowGap : Int
    , bh : Int
    , minW : Int
    , cells : Int
    , amount : Bool
    , glyph : Bool
    , fcols : Int
    , pillH : Int
    }


chunkBy : Int -> List a -> List ( List a )
chunkBy n xs =
    if n <= 0 then
        [ xs ]

    else
        case xs of
            [] ->
                []

            _ ->
                List.take n xs :: chunkBy n (List.drop n xs)


levelText : UpgradeRowView -> String
levelText row =
    String.fromInt row.level ++ "/" ++ String.fromInt row.maxLevel


pillText : UpgradeRowView -> String
pillText row =
    if row.cost > 0 then
        String.fromInt row.cost

    else
        "MAX"


pillWidth : StationMetrics -> UpgradeRowView -> Int
pillWidth m row =
    max m.minW
        ((if m.glyph then
            11 + 2

          else
            0
         )
            + textW (pillText row)
            + 6
        )


rowKind : String -> String
rowKind id =
    if String.endsWith "fuel-tank" id then
        "fuel"

    else if String.endsWith "oxygen-tank" id then
        "oxygen"

    else if String.endsWith "scanner" id then
        "scan"

    else if String.endsWith "laser" id then
        "laser"

    else
        "slots"


slotCells : Int -> Int
slotCells limit =
    max 4 limit


stationLayout : Int -> Int -> Bool -> String -> Int -> Int -> Int -> Int -> List UpgradeRowView -> List ButtonView -> StationLayout
stationLayout width height tall title scrap fuel oxygen limit rows footer =
    let
        tiers =
            if tall then
                [ StationMetrics 4 4 4 24 24 10 True True 3 12
                , StationMetrics 4 3 3 20 24 10 True True 3 12
                , StationMetrics 3 2 2 18 24 10 True True 3 12
                , StationMetrics 2 1 1 16 24 8 True True 3 12
                , StationMetrics 2 1 1 14 24 6 False True 2 10
                , StationMetrics 1 1 1 12 24 6 False False 2 10
                ]

            else
                [ StationMetrics 2 2 2 12 0 10 True True 3 10
                , StationMetrics 2 2 2 11 0 10 True True 3 10
                , StationMetrics 2 1 1 10 0 8 True True 3 10
                , StationMetrics 2 1 1 10 0 6 False True 2 10
                , StationMetrics 1 1 1 10 0 6 False False 2 10
                , StationMetrics 1 1 1 9 0 6 False False 2 10
                ]

        build : StationMetrics -> StationLayout
        build m =
            let
                titleW =
                    textW title

                walletW =
                    11 + 3 + textW (String.fromInt scrap)

                pillW =
                    List.foldl (\r acc -> max acc (pillWidth m r)) m.minW rows

                footerPriceW : ButtonView -> Int
                footerPriceW b =
                    if b.id == "refuel" then
                        11 + 2 + textW (String.fromInt refuelCost)

                    else
                        0

                footerW : ButtonView -> Int
                footerW b =
                    max m.minW (textW b.label + 6 + footerPriceW b)

                frows =
                    chunkBy m.fcols footer

                footRowW : List ButtonView -> Int
                footRowW fr =
                    List.indexedMap
                        (\i b -> footerW b + (if i == 0 then 0 else m.gap))
                        fr
                        |> List.sum

                footW =
                    List.foldl (\fr acc -> max acc (footRowW fr)) 0 frows

                rowInner r =
                    let
                        kind =
                            rowKind r.id

                        gaugeW =
                            if kind == "slots" then
                                slotCells limit * 14 - 2

                            else if kind == "scan" || kind == "laser" then
                                0

                            else
                                m.cells * 5 - 1

                        leadW =
                            16 + 4

                        amountW =
                            if m.amount && kind /= "slots" && kind /= "scan" && kind /= "laser" then
                                textW (String.fromInt (if kind == "fuel" then fuel else oxygen)) + 4

                            else
                                0
                    in
                    leadW + gaugeW + 4 + amountW + textW (levelText r) + 6 + pillW

                maxRowW =
                    List.foldl (\r acc -> max acc (rowInner r)) 0 rows

                innerW =
                    max (titleW + walletW + 6) (max maxRowW footW)

                border =
                    1

                boxW =
                    border * 2 + innerW + m.pad * 2

                rowsH =
                    List.length rows * (m.bh + m.rowGap) - m.rowGap

                footH =
                    if List.length frows > 0 then
                        List.length frows * (m.bh + m.rowGap) - m.rowGap

                    else
                        0

                headerH =
                    m.pad + 7 + m.pad

                bodyH =
                    m.pad + rowsH + m.pad

                footerH =
                    m.pad + footH + m.pad

                boxH =
                    border * 2 + headerH + 1 + bodyH + 1 + footerH

                bx =
                    max 0 ((width - boxW) // 2)

                by =
                    max 0 ((height - boxH) // 2)

                contentX =
                    bx + border + m.pad

                titleY =
                    by + border + m.pad

                headerBottom =
                    by + border + headerH

                rowsTop =
                    headerBottom + 1 + m.pad

                rowsBottom =
                    rowsTop + rowsH

                bodyBottom =
                    rowsBottom + m.pad

                footerStart =
                    bodyBottom + 1 + m.pad

                pillX =
                    contentX + innerW - pillW

                makeRow : Int -> UpgradeRowView -> StationRow
                makeRow i r =
                    let
                        kind =
                            rowKind r.id

                        rowY =
                            rowsTop + i * (m.bh + m.rowGap)

                        textY =
                            rowY + (m.bh - 7) // 2

                        spriteX =
                            contentX

                        spriteY =
                            rowY + (m.bh - 16) // 2

                        gaugeX =
                            spriteX + 20

                        gaugeH =
                            if kind == "slots" then
                                10

                            else
                                6

                        gaugeY =
                            rowY + (m.bh - gaugeH) // 2

                        gauge =
                            if kind == "scan" || kind == "laser" then
                                Nothing

                            else if kind == "slots" then
                                Just { x = gaugeX, y = gaugeY, cells = slotCells limit }

                            else
                                Just { x = gaugeX, y = gaugeY, cells = m.cells }

                        gaugeW =
                            if kind == "slots" then
                                slotCells limit * 14 - 2

                            else if kind == "scan" || kind == "laser" then
                                0

                            else
                                m.cells * 5 - 1

                        amountStr =
                            if kind == "fuel" then
                                String.fromInt fuel

                            else
                                String.fromInt oxygen

                        amount =
                            if m.amount && kind /= "slots" && kind /= "scan" && kind /= "laser" then
                                Just { x = gaugeX + gaugeW + 4, y = textY, text = amountStr }

                            else
                                Nothing

                        levelX =
                            pillX - 6 - textW (levelText r)

                        pillY =
                            rowY + (m.bh - m.pillH) // 2

                        pill =
                            { id = r.id
                            , label = pillText r
                            , enabled = r.enabled
                            , x = pillX
                            , y = pillY
                            , w = pillW
                            , h = m.pillH
                            , price = if r.cost > 0 then Just r.cost else Nothing
                            }
                    in
                    { id = r.id
                    , kind = kind
                    , rect = { x = contentX, y = rowY, w = innerW, h = m.bh }
                    , sprite = Just { x = spriteX, y = spriteY, w = 16, h = 16 }
                    , gauge = gauge
                    , amount = amount
                    , level = { x = levelX, y = textY, text = levelText r }
                    , pill = pill
                    }

                stationRowsBuilt =
                    List.indexedMap makeRow rows

                buyButtons =
                    List.map
                        (\row ->
                            { id = row.id
                            , label = row.pill.label
                            , enabled = row.pill.enabled
                            , x = row.rect.x
                            , y = row.rect.y
                            , w = row.rect.w
                            , h = row.rect.h
                            , price = row.pill.price
                            }
                        )
                        stationRowsBuilt

                footX0 =
                    contentX + (innerW - footW) // 2

                footerButtons =
                    List.concatMap
                        (\(ri, fr) ->
                            List.indexedMap
                                (\ci b ->
                                    let
                                        offset =
                                            footRowW (List.take ci fr) + (if ci > 0 then m.gap else 0)
                                    in
                                    { id = if String.isEmpty b.id then b.label else b.id
                                    , label = b.label
                                    , enabled = b.enabled
                                    , x = footX0 + offset
                                    , y = footerStart + ri * (m.bh + m.rowGap)
                                    , w = footerW b
                                    , h = m.bh
                                    , price = if b.id == "refuel" then Just refuelCost else Nothing
                                    }
                                )
                                fr
                        )
                        (List.indexedMap Tuple.pair frows)

                separators =
                    List.filterMap identity
                        [ if m.gap >= 2 then
                            Just { x = contentX, y = headerBottom, w = innerW, h = 1 }

                          else
                            Nothing
                        , if m.gap >= 2 then
                            Just { x = contentX, y = bodyBottom, w = innerW, h = 1 }

                          else
                            Nothing
                        ]
            in
            { box = { x = bx, y = by, w = boxW, h = boxH }
            , title = { x = contentX + (innerW - titleW) // 2, y = titleY, text = title }
            , wallet = Just { x = contentX + innerW - walletW, y = titleY, count = scrap }
            , rows = stationRowsBuilt
            , buttons = buyButtons ++ footerButtons
            , separators = separators
            }

        fits l =
            l.box.h <= height && l.box.w <= width

        tryTiers ts =
            case ts of
                [] ->
                    Nothing

                m :: rest ->
                    let
                        l =
                            build m
                    in
                    if fits l then
                        Just l

                    else
                        tryTiers rest
    in
    case tryTiers tiers of
        Just l ->
            l

        Nothing ->
            let
                m =
                    List.reverse tiers |> List.head |> Maybe.withDefault (StationMetrics 1 1 1 9 0 6 False False 2 10)

                l =
                    build m

                overflow =
                    l.box.h - height

                frowsCount =
                    max 1 (List.length (chunkBy m.fcols footer))

                rowCount =
                    max 1 (List.length rows + frowsCount)

                rowStep =
                    (overflow + rowCount - 1) // rowCount

                shrunk =
                    { m | bh = max 6 (m.bh - rowStep), gap = max 0 (m.gap - 1) }

                l2 =
                    build shrunk

                box =
                    l2.box
            in
            { l2
                | box =
                    { box
                        | x = if box.w > width then 0 else box.x
                        , y = if box.h > height then 0 else box.y
                    }
            }


startFuel : Int
startFuel =
    42


startOxygen : Int
startOxygen =
    8


fuelPickupAmount : Int
fuelPickupAmount =
    4


oxygenPickupAmount : Int
oxygenPickupAmount =
    1


logCap : Int
logCap =
    5


logPickup : Yield -> Int -> Coord -> List PickupLogEntry -> List PickupLogEntry
logPickup yield amount target entries =
    List.take logCap ({ resource = yield, amount = amount, age = 0, target = target } :: entries)


logYield : MinedYield -> Coord -> List PickupLogEntry -> List PickupLogEntry
logYield outcome target entries =
    List.foldl
        (\( yield, amount ) acc ->
            if amount > 0 then
                logPickup yield amount target acc

            else
                acc
        )
        entries
        [ ( YieldPart, outcome.part )
        , ( YieldOxygen, outcome.oxygen )
        , ( YieldFuel, outcome.fuel )
        ]


logFlyDuration : Float
logFlyDuration =
    300


logDuration : Float
logDuration =
    4000


logFade : Float
logFade =
    1000


iconFlyDuration : Float
iconFlyDuration =
    250


iconFlightKind : Action -> Maybe String
iconFlightKind action =
    case action of
        Scan ->
            Just "scan"

        Ping ->
            Just "ping"

        Laser _ ->
            Just "laser"

        _ ->
            Nothing


iconTarget : Action -> Coord -> Coord
iconTarget action fallback =
    case action of
        Laser target ->
            target

        _ ->
            fallback


refuelCost : Int
refuelCost =
    3


initialSeed : Seed
initialSeed =
    42


dialogueCharMs : Float
dialogueCharMs =
    40


tutorialCueMs : Float
tutorialCueMs =
    3000


planDialogue : List String
planDialogue =
    [ "AS A SPACE-SHIP COMMANDER YOU HAVE TO PLAN YOUR MOVES AHEAD"
    , "ONCE READY YOUR SHIP WILL EXECUTE THE PLAN STEP BY STEP"
    ]


oxygenDialogue : String
oxygenDialogue =
    "OXYGEN IS A RARE RESOURCE, NEVER RUN OUT OF IT"


fuelDialogue : String
fuelDialogue =
    "FUEL IS NECESSARY TO NOT GET STRANDED IN SPACE"


scanDialogue : String
scanDialogue =
    "SCANNING REVEALS NEARBY OBSTACLES AND RESOURCES"


miningDialogue : String
miningDialogue =
    "MINING WITH THE LASER YIELDS FUEL, OXYGEN AND SCRAP"


scrapDialogue : String
scrapDialogue =
    "SCRAP IS SPENT AT THE STATION ON FUEL AND UPGRADES"


submitDialogue : String
submitDialogue =
    "COMMANDER YOU ARE READY TO SUBMIT YOUR ORDERS"


initialDialogue : Dialogue
initialDialogue =
    { lines =
        [ "YOU WAKE UP IN SPACE"
        , "DOCK AT THE SPACE STATION"
        ]
    , line = 0
    , elapsed = 0
    }


currentLine : Dialogue -> String
currentLine dialogue =
    Maybe.withDefault "" (List.head (List.drop dialogue.line dialogue.lines))


revealedCount : Dialogue -> Int
revealedCount dialogue =
    min (String.length (currentLine dialogue)) (floor (dialogue.elapsed / dialogueCharMs))


dialogueComplete : Dialogue -> Bool
dialogueComplete dialogue =
    revealedCount dialogue >= String.length (currentLine dialogue)


dialogueRevealing : Model -> Bool
dialogueRevealing model =
    case model.dialogue of
        Just dialogue ->
            not (dialogueComplete dialogue)

        Nothing ->
            False


advanceDialogue : Model -> Model
advanceDialogue model =
    case model.dialogue of
        Just dialogue ->
            if not (dialogueComplete dialogue) then
                { model
                    | dialogue =
                        Just
                            { dialogue
                                | elapsed = toFloat (String.length (currentLine dialogue)) * dialogueCharMs
                            }
                }

            else if dialogue.line + 1 < List.length dialogue.lines then
                { model | dialogue = Just { dialogue | line = dialogue.line + 1, elapsed = 0 } }

            else
                closeDialogue model

        Nothing ->
            model


closeDialogue : Model -> Model
closeDialogue model =
    { model
        | dialogue = Nothing
        , interactive = model.status == Playing
        , tutorial =
            case model.tutorial of
                Just state ->
                    Just state

                Nothing ->
                    if model.status == Playing && model.tutorialEnabled && model.level == Nothing then
                        Just initialTutorial

                    else
                        Nothing
    }
        |> finishTutorialDialogue


finishTutorialDialogue : Model -> Model
finishTutorialDialogue model =
    case model.tutorial of
        Just state ->
            if state.cue /= Nothing then
                { model
                    | tutorial = Just { state | cue = Nothing, elapsed = 0 }
                    , interactive = model.status == Playing
                }
                    |> nextCue

            else
                model

        Nothing ->
            model


nextCue : Model -> Model
nextCue model =
    case model.tutorial of
        Nothing ->
            model

        Just state ->
            if model.dialogue /= Nothing then
                model

            else if not state.queueShown && not (List.isEmpty model.queue) then
                startCue CueQueue { state | queueShown = True } model

            else if state.step == TutorialSalvageTarget && state.oxygenCued && not state.fuelCued then
                startCue CueFuel { state | fuelCued = True, fuelShown = True } model

            else if state.step == TutorialSalvageTarget && state.fuelCued then
                nextCue (setTutorialStep TutorialSalvageLaserSlot model)

            else if state.step == TutorialLaserTarget && state.miningCued && not state.scrapCued && queuedDebrisLasers model > 0 then
                startCue CueScrap { state | scrapCued = True } model

            else if state.step == TutorialLaserTarget && state.scrapCued then
                nextCue (setTutorialStep TutorialLaserSlot model)

            else if state.step == TutorialSubmit && not state.scanQueued && not state.submitShown then
                startCue CueSubmit { state | submitShown = True } model

            else if state.step == TutorialScanSlot && not state.scanShown then
                { model | tutorial = Just { state | scanShown = True } }

            else if state.step == TutorialLaserSlot && not state.scanShown then
                { model | tutorial = Just { state | scanShown = True } }

            else
                model


startCue : TutorialCue -> TutorialState -> Model -> Model
startCue cue state model =
    { model
        | tutorial = Just { state | cue = Just cue, elapsed = 0 }
        , interactive = False
        , hovered = Nothing
    }


openMiningDialogue : TutorialState -> Model -> Model
openMiningDialogue state model =
    { model
        | dialogue = Just { lines = [ miningDialogue ], line = 0, elapsed = 0 }
        , interactive = False
        , hovered = Nothing
        , tutorial =
            Just
                { state
                    | step = TutorialLaserTarget
                    , elapsed = 0
                    , miningCued = True
                    , cue = Just CueMining
                }
    }


cueText : TutorialCue -> List String
cueText cue =
    case cue of
        CueQueue ->
            planDialogue

        CueOxygen ->
            [ oxygenDialogue ]

        CueFuel ->
            [ fuelDialogue ]

        CueSubmit ->
            [ submitDialogue ]

        CueScan ->
            [ scanDialogue ]

        CueMining ->
            [ miningDialogue ]

        CueScrap ->
            [ scrapDialogue ]


timedCue : TutorialCue -> Bool
timedCue cue =
    case cue of
        CueScan ->
            False

        CueMining ->
            False

        _ ->
            True


tutorialAfter : Msg -> Model -> Model -> Model
tutorialAfter msg before after =
    if before.screen /= ScreenPlaying || before.dialogue /= Nothing || executing before then
        after

    else if isMapMessage msg then
        after

    else
        case after.tutorial of
            Nothing ->
                after

            Just state ->
                if state.cue == Just CueScan || state.cue == Just CueMining then
                    after

                else
                    case state.step of
                        TutorialPath ->
                            if state.cue /= Nothing then
                                after

                            else if List.length after.queue >= actionLimit after then
                                nextCue (setTutorialStep TutorialSubmit after)

                            else if List.isEmpty (tutorialRoute after) then
                                nextCue (setTutorialStep TutorialLaserSlot after)

                            else
                                nextCue after
                        TutorialLaserSlot ->
                            if lastQueuedLaser after && queuedDebrisLasers after > queuedDebrisLasers before then
                                if queuedDebrisLasers after >= tutorialSalvageHits then
                                    let
                                        nextState =
                                            { after
                                                | tutorial =
                                                    Just
                                                        { state
                                                            | laserDone = True
                                                        }
                                            }
                                    in
                                    nextCue (setTutorialStep TutorialSubmit nextState)

                                else if not state.miningCued then
                                    openMiningDialogue state after

                                else if not state.scrapCued then
                                    startCue CueScrap { state | scrapCued = True } after

                                else
                                    after

                            else if laserArmed after then
                                if state.miningCued then
                                    setTutorialStep TutorialLaserTarget after

                                else
                                    openMiningDialogue state after

                            else
                                after

                        TutorialLaserTarget ->
                            if lastQueuedLaser after && queuedDebrisLasers after > queuedDebrisLasers before then
                                let
                                    hitsQueued =
                                        queuedDebrisLasers after
                                in
                                if hitsQueued >= tutorialSalvageHits then
                                    let
                                        nextState =
                                            { after
                                                | tutorial =
                                                    Just
                                                        { state
                                                            | laserDone = True
                                                        }
                                            }
                                    in
                                    nextCue (setTutorialStep TutorialSubmit nextState)

                                else if not state.scrapCued then
                                    startCue CueScrap { state | scrapCued = True } after

                                else
                                    nextCue (setTutorialStep TutorialLaserSlot after)

                            else
                                after

                        TutorialSalvagePath ->
                            if state.cue /= Nothing then
                                after

                            else if List.isEmpty (tutorialRoute after) then
                                nextCue (setTutorialStep TutorialSalvageLaserSlot after)

                            else
                                nextCue after

                        TutorialSalvageLaserSlot ->
                            if lastQueuedLaser after && queuedIceLasers after > queuedIceLasers before then
                                if queuedIceLasers after >= tutorialIceHits then
                                    let
                                        nextState =
                                            { after
                                                | tutorial =
                                                    Just
                                                        { state
                                                            | salvageDone = True
                                                        }
                                            }
                                    in
                                    nextCue (setTutorialStep TutorialSubmit nextState)

                                else if not state.oxygenCued then
                                    startCue CueOxygen { state | step = TutorialSalvageTarget, oxygenCued = True, oxygenShown = True, fuelShown = True } after

                                else if not state.fuelCued then
                                    startCue CueFuel { state | step = TutorialSalvageTarget, fuelCued = True, fuelShown = True } after

                                else
                                    nextCue (setTutorialStep TutorialSalvageLaserSlot after)

                            else if laserArmed after then
                                setTutorialStep TutorialSalvageTarget after

                            else
                                after

                        TutorialSalvageTarget ->
                            if lastQueuedLaser after && queuedIceLasers after > queuedIceLasers before then
                                if queuedIceLasers after >= tutorialIceHits then
                                    let
                                        nextState =
                                            { after
                                                | tutorial =
                                                    Just
                                                        { state
                                                            | salvageDone = True
                                                        }
                                            }
                                    in
                                    nextCue (setTutorialStep TutorialSubmit nextState)

                                else if not state.oxygenCued then
                                    startCue CueOxygen { state | oxygenCued = True, oxygenShown = True, fuelShown = True } after

                                else
                                    nextCue (setTutorialStep TutorialSalvageLaserSlot after)

                            else
                                after
                        TutorialScanSlot ->
                            if after.armed == Just Scan then
                                { after
                                    | dialogue = Just { lines = [ scanDialogue ], line = 0, elapsed = 0 }
                                    , interactive = False
                                    , hovered = Nothing
                                    , tutorial =
                                        Just
                                            { state
                                                | step = TutorialScanTarget
                                                , elapsed = 0
                                                , cue = Just CueScan
                                            }
                                }

                            else
                                after

                        TutorialScanTarget ->
                            if lastQueuedScanOnUnseen after then
                                { after
                                    | tutorial =
                                        Just
                                            { state
                                                | scanQueued = True
                                                , step =
                                                    if List.length after.queue >= actionLimit after then
                                                        TutorialSubmit

                                                    else
                                                        TutorialPath
                                                , elapsed = 0
                                                , cue = Nothing
                                            }
                                }

                            else
                                after

                        TutorialSubmit ->
                            if isSubmitMsg msg && state.scanQueued then
                                { after | tutorial = Nothing }

                            else
                                after


tutorialAllows : Msg -> Model -> Bool
tutorialAllows msg model =
    case model.tutorial of
        Nothing ->
            True

        Just state ->
            if model.screen /= ScreenPlaying || model.dialogue /= Nothing || executing model then
                True

            else
                case msg of
                    Frame _ ->
                        True

                    Resize _ _ ->
                        True

                    HoverTile _ ->
                        True

                    MapAction _ ->
                        True

                    KeyAction "map" ->
                        True

                    KeyAction "escape" ->
                        True

                    PanStart _ ->
                        True

                    PanMove _ ->
                        True

                    PanEnd ->
                        True

                    _ ->
                        if state.cue /= Nothing then
                            False

                        else
                            case state.step of
                                TutorialPath ->
                                    tapOnNextPathTile msg model

                                TutorialLaserSlot ->
                                    isSlotThreeMsg msg || tapOnLaserTarget msg model

                                TutorialLaserTarget ->
                                    tapOnLaserTarget msg model

                                TutorialSalvagePath ->
                                    tapOnNextPathTile msg model

                                TutorialSalvageLaserSlot ->
                                    isSlotThreeMsg msg || tapOnSalvageTarget msg model

                                TutorialSalvageTarget ->
                                    tapOnSalvageTarget msg model

                                TutorialScanSlot ->
                                    isSlotOneMsg msg

                                TutorialScanTarget ->
                                    tapOnEligible msg model

                                TutorialSubmit ->
                                    isSubmitMsg msg && List.length model.queue >= actionLimit model


isSubmitMsg : Msg -> Bool
isSubmitMsg msg =
    case msg of
        Submit ->
            True

        KeyAction "submit" ->
            True

        HudAction "Submit" ->
            True

        _ ->
            False


isMapMessage : Msg -> Bool
isMapMessage msg =
    case msg of
        MapAction _ ->
            True

        KeyAction "map" ->
            True

        KeyAction "escape" ->
            True

        _ ->
            False


isSlotOneMsg : Msg -> Bool
isSlotOneMsg msg =
    case msg of
        AbilitySlot 1 ->
            True

        KeyAction "1" ->
            True

        HudAction "1" ->
            True

        _ ->
            False


isSlotThreeMsg : Msg -> Bool
isSlotThreeMsg msg =
    case msg of
        AbilitySlot 3 ->
            True

        KeyAction "3" ->
            True

        HudAction "3" ->
            True

        _ ->
            False


laserArmed : Model -> Bool
laserArmed model =
    case model.armed of
        Just (Laser _) ->
            True

        _ ->
            False


lastQueuedLaser : Model -> Bool
lastQueuedLaser model =
    case List.reverse model.queue of
        Laser _ :: _ ->
            True

        _ ->
            False


tapOnLaserTarget : Msg -> Model -> Bool
tapOnLaserTarget msg model =
    case msg of
        TapTile pos ->
            viewportToWorld model pos == ringMineableCell

        _ ->
            False


isKnownMineable : Model -> Coord -> Bool
isKnownMineable model c =
    Set.member (key c) model.known && isMineableTile (tileInModelAt model c)


tapOnNextPathTile : Msg -> Model -> Bool
tapOnNextPathTile msg model =
    case msg of
        TapTile pos ->
            case tutorialNextTile model of
                Just next ->
                    viewportToWorld model pos == next

                Nothing ->
                    False

        _ ->
            False


tapOnEligible : Msg -> Model -> Bool
tapOnEligible msg model =
    case msg of
        TapTile pos ->
            model.armed == Just Scan && scanTargetFits model (viewportToWorld model pos)

        _ ->
            False


scanTargetFits : Model -> Coord -> Bool
scanTargetFits model c =
    not (Set.member (key c) model.known)
        && (case pathActions model c of
                Just moves ->
                    List.length model.queue + List.length moves + 1 == actionLimit model

                Nothing ->
                    False
           )


-- Tutorial path: the scripted tile the player clicks first. The starting block
-- is static, so the script is fixed: move north onto (0,-1), then the Laser
-- step mines the ice at (-1,-1) three times in the same turn.


tutorialNextTile : Model -> Maybe Coord
tutorialNextTile model =
    List.head (tutorialRoute model)


tutorialRoute : Model -> List Coord
tutorialRoute model =
    let
        tutorialStep =
            Maybe.map .step model.tutorial

        queued =
            List.length model.queue

        salvagePath =
            [ { x = 0, y = 0 }, { x = 0, y = 1 } ]

        salvageTargets =
            List.drop queued salvagePath
    in
    case tutorialStep of
        Just TutorialSalvagePath ->
            if model.ship == { x = 0, y = -1 } && queued < List.length salvagePath then
                List.take 1 salvageTargets

            else
                []

        _ ->
            if List.length model.queue == 0 && model.ship == startCoord then
                [ { x = 0, y = -1 } ]

            else
                []


-- The debris tile at the start ring takes three hits; the tutorial round has
-- the player arm the laser and click the debris three times (plus the north
-- move). The ice tile takes two hits in turn 2.


tutorialIceHits : Int
tutorialIceHits =
    2

tutorialSalvageHits : Int
tutorialSalvageHits =
    3

tapOnSalvageTarget : Msg -> Model -> Bool
tapOnSalvageTarget msg model =
    case msg of
        TapTile pos ->
            viewportToWorld model pos == ringIceCell

        _ ->
            False

queuedDebrisLasers : Model -> Int
queuedDebrisLasers model =
    List.length
        (List.filter
            (\action ->
                case action of
                    Laser c ->
                        c == ringMineableCell

                    _ ->
                        False
            )
            model.queue
        )


queuedIceLasers : Model -> Int
queuedIceLasers model =
    List.length
        (List.filter
            (\action ->
                case action of
                    Laser c ->
                        c == ringIceCell

                    _ ->
                        False
            )
            model.queue
        )


-- end path helpers


setTutorialStep : Tutorial -> Model -> Model
setTutorialStep nextStep model =
    { model
        | tutorial =
            Maybe.map
                (\t ->
                    { t
                        | step = nextStep
                        , elapsed = 0
                        , scanShown = t.scanShown || nextStep == TutorialScanSlot || nextStep == TutorialLaserSlot
                    }
                )
                model.tutorial
    }


tutorialToggleLabel : Model -> String
tutorialToggleLabel model =
    if model.tutorialEnabled then
        "Tutorial: on"

    else
        "Tutorial: off"


tutorialStepIs : Tutorial -> Model -> Bool
tutorialStepIs wanted model =
    case model.tutorial of
        Just state ->
            state.step == wanted

        Nothing ->
            False


lastQueuedScanOnUnseen : Model -> Bool
lastQueuedScanOnUnseen model =
    case List.reverse model.queue of
        Scan :: _ ->
            not (Set.member (key (queueOrigin model)) model.known)

        _ ->
            False


tutorialAfterTurn : Model -> Model
tutorialAfterTurn model =
    case model.tutorial of
        Nothing ->
            { model | interactive = True }

        Just state ->
            if state.step == TutorialSubmit then
                let
                    nextStep =
                        if state.laserDone && state.salvageDone then
                            { state | step = TutorialScanSlot, elapsed = 0, cue = Nothing, scanShown = True }

                        else if state.laserDone then
                            { state | step = TutorialSalvagePath, elapsed = 0, cue = Nothing }

                        else
                            { state | step = TutorialLaserSlot, elapsed = 0, cue = Nothing }
                in
                { model | interactive = True, tutorial = Just nextStep }

            else
                { model | interactive = True }


init : Seed -> Model
init seed =
    let
        path =
            corridor seed
    in
    { seed = seed
    , ship = startCoord
    , heading = DE
    , fuel = startFuel
    , oxygen = startOxygen
    , queue = []
    , known = Set.union (neighbours startCoord) (Set.fromList (key startCoord :: List.map key stationCells))
    , mined = Dict.empty
    , spawned = Dict.empty
    , placed = Dict.empty
    , stationAnchor = stationCoord
    , cleared = Set.empty
    , stationHops = 0
    , turn = 0
    , parts = 0
    , upgrades = noUpgrades
    , status = Playing
    , screen = ScreenPlaying
    , viewport = { width = 1280, height = 720 }
    , interactive = True
    , hovered = Nothing
    , dialogue = Nothing
    , armed = Nothing
    , camera = startCoord
    , camPos = { x = toFloat startCoord.x, y = toFloat startCoord.y }
    , camVel = { x = 0, y = 0 }
    , pan = Nothing
    , followSuspended = False
    , exec = Nothing
    , glide = Nothing
    , prevFrame = 0
    , corridorPath = path
    , corridorIndex = corridorIndexFrom path
    , debug = False
    , debugTaps = 0
    , mapOpen = False
    , menuOpen = False
    , buildMode = False
    , armedPart = Nothing
    , buildRot = 0
    , placedThisTurn = 0
    , log = []
    , iconFlights = []
    , tutorial = Nothing
    , tutorialEnabled = True
    , settingsTouched = False
    , saved = Nothing
    , savedLevel = Nothing
    , level = Nothing
    , editor = initialEditor
    , levels = manualLevels
    }


initialModel : Model
initialModel =
    let
        base =
            init initialSeed
    in
    { base | screen = ScreenTitle }


startRun : Seed -> Model -> Model
startRun seed model =
    let
        fresh =
            init seed
    in
    { fresh
        | screen = ScreenPlaying
        , dialogue = Just initialDialogue
        , interactive = False
        , menuOpen = False
        , tutorial = Nothing
        , viewport = model.viewport
        , prevFrame = model.prevFrame
        , debug = model.debug
        , debugTaps = 0
        , tutorialEnabled = model.tutorialEnabled
        , settingsTouched = model.settingsTouched
    }


initLevel : Seed -> ManualLevel -> Model
initLevel seed lvl =
    let
        base =
            init seed

        stationCellsLvl =
            stationCellsAt lvl.station
    in
    { base
        | level = Just lvl
        , ship = lvl.start
        , heading = rotDir lvl.startRot
        , camera = lvl.start
        , camPos = { x = toFloat lvl.start.x, y = toFloat lvl.start.y }
        , stationAnchor = lvl.station
        , known = Set.union (neighbours lvl.start) (Set.fromList (key lvl.start :: List.map key stationCellsLvl))
        , corridorPath = []
        , corridorIndex = Dict.empty
    }


startLevelRun : ManualLevel -> Model -> Model
startLevelRun lvl model =
    let
        fresh =
            initLevel initialSeed lvl
    in
    { fresh
        | screen = ScreenPlaying
        , dialogue = Just initialDialogue
        , interactive = False
        , menuOpen = False
        , tutorial = Nothing
        , viewport = model.viewport
        , prevFrame = model.prevFrame
        , debug = model.debug
        , debugTaps = 0
        , tutorialEnabled = model.tutorialEnabled
        , settingsTouched = model.settingsTouched
    }


-- PERSISTENCE


type alias SavedTutorial =
    { step : Tutorial
    , queueShown : Bool
    , oxygenShown : Bool
    , fuelShown : Bool
    , submitShown : Bool
    , scanShown : Bool
    , scanQueued : Bool
    , laserDone : Bool
    , salvageDone : Bool
    }


type alias SavedRun =
    { seed : Seed
    , turn : Int
    , ship : Coord
    , heading : Dir
    , fuel : Int
    , oxygen : Int
    , parts : Int
    , upgrades : Upgrades
    , known : Set ( Int, Int )
    , mined : Dict ( Int, Int ) Int
    , spawned : Dict ( Int, Int ) Int
    , placed : Dict ( Int, Int ) PlacedPart
    , stationAnchor : Coord
    , cleared : Set ( Int, Int )
    , stationHops : Int
    , status : Status
    , screen : Screen
    , tutorial : Maybe SavedTutorial
    , level : Maybe String
    }


saveVersion : Int
saveVersion =
    6


seedOnly : Seed -> SavedRun
seedOnly seed =
    seedOnlyLevel Nothing seed


seedOnlyLevel : Maybe String -> Seed -> SavedRun
seedOnlyLevel level seed =
    let
        base =
            init seed
    in
    { seed = seed
    , turn = 0
    , ship = base.ship
    , heading = base.heading
    , fuel = base.fuel
    , oxygen = base.oxygen
    , parts = base.parts
    , upgrades = base.upgrades
    , known = base.known
    , mined = base.mined
    , spawned = base.spawned
    , placed = base.placed
    , stationAnchor = base.stationAnchor
    , cleared = base.cleared
    , stationHops = base.stationHops
    , status = base.status
    , screen = ScreenPlaying
    , tutorial = Nothing
    , level = level
    }


saveTutorial : TutorialState -> SavedTutorial
saveTutorial state =
    { step = state.step
    , queueShown = state.queueShown
    , oxygenShown = state.oxygenShown
    , fuelShown = state.fuelShown
    , submitShown = state.submitShown
    , scanShown = state.scanShown
    , scanQueued = state.scanQueued
    , laserDone = state.laserDone
    , salvageDone = state.salvageDone
    }


restoreTutorial : SavedTutorial -> TutorialState
restoreTutorial saved =
    { step = saved.step
    , elapsed = 0
    , scanQueued = saved.scanQueued
    , queueShown = saved.queueShown
    , oxygenShown = saved.oxygenShown
    , fuelShown = saved.fuelShown
    , submitShown = saved.submitShown
    , scanShown = saved.scanShown
    , laserDone = saved.laserDone
    , salvageDone = saved.salvageDone
    , miningCued = saved.laserDone
    , oxygenCued = saved.oxygenShown
    , fuelCued = saved.fuelShown
    , scrapCued = saved.laserDone
    , cue = Nothing
    }


snapshot : Model -> Maybe SavedRun
snapshot model =
    if model.exec /= Nothing then
        Nothing

    else
        case model.screen of
            ScreenTitle ->
                Nothing

            ScreenHelp ->
                Nothing

            ScreenResult ->
                Nothing

            ScreenLevels ->
                Nothing

            ScreenEditor ->
                Nothing

            _ ->
                if model.turn == 0 && Dict.isEmpty model.placed && Dict.isEmpty model.spawned then
                    Just (seedOnlyLevel (Maybe.map .name model.level) model.seed)

                else
                    Just
                        { seed = model.seed
                        , turn = model.turn
                        , ship = model.ship
                        , heading = model.heading
                        , fuel = model.fuel
                        , oxygen = model.oxygen
                        , parts = model.parts
                        , upgrades = model.upgrades
                        , known = model.known
                        , mined = model.mined
                        , spawned = model.spawned
                        , placed = model.placed
                        , stationAnchor = model.stationAnchor
                        , cleared = model.cleared
                        , stationHops = model.stationHops
                        , status = model.status
                        , screen = model.screen
                        , tutorial = Maybe.map saveTutorial model.tutorial
                        , level = Maybe.map .name model.level
                        }


restoreRun : SavedRun -> Model -> Model
restoreRun saved current =
    let
        level =
            Maybe.andThen (findManualLevel current.levels) saved.level
    in
    if saved.level /= Nothing && level == Nothing then
        current

    else
        case level of
            Just lvl ->
                restoreManualRun lvl saved current

            Nothing ->
                restoreSeededRun saved current


restoreSeededRun : SavedRun -> Model -> Model
restoreSeededRun saved current =
    if saved.turn == 0 && Dict.isEmpty saved.placed && Dict.isEmpty saved.spawned then
        let
            started =
                startRun saved.seed current
        in
        { started | debug = False }

    else
        let
            base =
                init saved.seed

            restored =
                { base
                    | turn = saved.turn
                    , ship = saved.ship
                    , heading = saved.heading
                    , parts = saved.parts
                    , upgrades = saved.upgrades
                    , known = Set.union (Set.fromList (List.map key stationCells)) saved.known
                    , mined = saved.mined
                    , spawned = saved.spawned
                    , placed = saved.placed
                    , stationAnchor = saved.stationAnchor
                    , cleared = saved.cleared
                    , stationHops = saved.stationHops
                    , status = saved.status
                    , screen = saved.screen
                    , interactive = saved.screen == ScreenPlaying
                    , tutorial = Maybe.map restoreTutorial saved.tutorial
                    , camera = saved.ship
                    , camPos = { x = toFloat saved.ship.x, y = toFloat saved.ship.y }
                    , camVel = { x = 0, y = 0 }
                    , viewport = current.viewport
                    , prevFrame = current.prevFrame
                    , debug = False
                    , tutorialEnabled = current.tutorialEnabled
                    , settingsTouched = current.settingsTouched
                    }
        in
        { restored
            | fuel = min saved.fuel (tankFuel restored)
            , oxygen = min saved.oxygen (tankOxygen restored)
        }

restoreManualRun : ManualLevel -> SavedRun -> Model -> Model
restoreManualRun lvl saved current =
    if saved.turn == 0 && Dict.isEmpty saved.placed && Dict.isEmpty saved.spawned then
        startLevelRun lvl current

    else
        let
            base =
                initLevel saved.seed lvl

            restored =
                { base
                    | turn = saved.turn
                    , ship = saved.ship
                    , heading = saved.heading
                    , parts = saved.parts
                    , upgrades = saved.upgrades
                    , known = Set.union (Set.fromList (List.map key (stationCellsAt lvl.station))) saved.known
                    , mined = saved.mined
                    , spawned = saved.spawned
                    , placed = saved.placed
                    , stationAnchor = saved.stationAnchor
                    , cleared = saved.cleared
                    , stationHops = saved.stationHops
                    , status = saved.status
                    , screen = saved.screen
                    , interactive = saved.screen == ScreenPlaying
                    , tutorial = Maybe.map restoreTutorial saved.tutorial
                    , camera = saved.ship
                    , camPos = { x = toFloat saved.ship.x, y = toFloat saved.ship.y }
                    , camVel = { x = 0, y = 0 }
                    , viewport = current.viewport
                    , prevFrame = current.prevFrame
                    , debug = False
                    , tutorialEnabled = current.tutorialEnabled
                    , settingsTouched = current.settingsTouched
                    }
        in
        { restored
            | fuel = min saved.fuel (tankFuel restored)
            , oxygen = min saved.oxygen (tankOxygen restored)
        }


encodeSettings : Bool -> String
encodeSettings enabled =
    E.encode 0 (E.object [ ( "tutorial", E.bool enabled ) ])


decodeSettings : String -> Bool
decodeSettings raw =
    if String.isEmpty raw then
        True

    else
        JD.decodeString (JD.field "tutorial" JD.bool) raw
            |> Result.withDefault True


encodeSave : SavedRun -> String
encodeSave saved =
    if saved.turn == 0 && saved.screen == ScreenPlaying && Dict.isEmpty saved.placed && Dict.isEmpty saved.spawned then
        E.encode 0
            (E.object
                [ ( "version", E.int saveVersion )
                , ( "seed", E.int saved.seed )
                , ( "turn", E.int 0 )
                , ( "level", levelEncoder saved.level )
                ]
            )

    else
        E.encode 0
            (E.object
                [ ( "version", E.int saveVersion )
                , ( "seed", E.int saved.seed )
                , ( "turn", E.int saved.turn )
                , ( "ship", coordEncoder saved.ship )
                , ( "heading", E.string (headingName saved.heading) )
                , ( "fuel", E.int saved.fuel )
                , ( "oxygen", E.int saved.oxygen )
                , ( "parts", E.int saved.parts )
                , ( "upgrades", upgradesEncoder saved.upgrades )
                , ( "known", coordsEncoder saved.known )
                , ( "mined", minedEncoder saved.mined )
                , ( "spawned", spawnedEncoder saved.spawned )
                , ( "placed", placedEncoder saved.placed )
                , ( "stationAnchor", coordEncoder saved.stationAnchor )
                , ( "cleared", coordsEncoder saved.cleared )
                , ( "stationHops", E.int saved.stationHops )
                , ( "status", E.string (statusName saved.status) )
                , ( "screen", E.string (screenName saved.screen) )
                , ( "tutorial", tutorialEncoder saved.tutorial )
                , ( "level", levelEncoder saved.level )
                ]
            )


levelEncoder : Maybe String -> E.Value
levelEncoder level =
    case level of
        Nothing ->
            E.null

        Just name ->
            E.string name


coordEncoder : Coord -> E.Value
coordEncoder c =
    E.list E.int [ c.x, c.y ]


coordsEncoder : Set ( Int, Int ) -> E.Value
coordsEncoder coords =
    coords
        |> Set.toList
        |> List.map (\( x, y ) -> E.list E.int [ x, y ])
        |> E.list identity


upgradesEncoder : Upgrades -> E.Value
upgradesEncoder upgrades =
    E.object
        [ ( "fuelTank", E.int upgrades.fuelTank )
        , ( "oxygenTank", E.int upgrades.oxygenTank )
        , ( "actionSlots", E.int upgrades.actionSlots )
        , ( "scanner", E.int upgrades.scanner )
        , ( "laser", E.int upgrades.laser )
        ]


tutorialEncoder : Maybe SavedTutorial -> E.Value
tutorialEncoder saved =
    case saved of
        Nothing ->
            E.null

        Just t ->
            E.object
                [ ( "step", E.string (tutorialStepName t.step) )
                , ( "queueShown", E.bool t.queueShown )
                , ( "oxygenShown", E.bool t.oxygenShown )
                , ( "fuelShown", E.bool t.fuelShown )
                , ( "submitShown", E.bool t.submitShown )
                , ( "scanShown", E.bool t.scanShown )
                , ( "scanQueued", E.bool t.scanQueued )
                , ( "laserDone", E.bool t.laserDone )
                , ( "salvageDone", E.bool t.salvageDone )
                ]


statusName : Status -> String
statusName status =
    case status of
        Playing ->
            "playing"

        Lost ->
            "lost"


screenName : Screen -> String
screenName screen =
    case screen of
        ScreenPlaying ->
            "playing"

        ScreenStation ->
            "station"

        _ ->
            "playing"


decodeSave : String -> Maybe SavedRun
decodeSave raw =
    if String.isEmpty raw then
        Nothing

    else
        JD.decodeString saveDecoder raw
            |> Result.toMaybe


saveDecoder : JD.Decoder SavedRun
saveDecoder =
    JD.field "version" JD.int
        |> JD.andThen
            (\version ->
                if version /= saveVersion then
                    JD.fail "unsupported save version"

                else
                    JD.field "seed" JD.int
                        |> JD.andThen
                            (\seed ->
                                JD.field "level" (JD.nullable JD.string)
                                    |> JD.andThen
                                        (\level ->
                                            JD.field "turn" JD.int
                                                |> JD.andThen
                                                    (\turn ->
                                                        if turn == 0 then
                                                            JD.oneOf [ fullSaveDecoder level seed turn, JD.succeed (seedOnlyLevel level seed) ]

                                                        else
                                                            fullSaveDecoder level seed turn
                                                    )
                                        )
                            )
            )


fullSaveDecoder : Maybe String -> Seed -> Int -> JD.Decoder SavedRun
fullSaveDecoder level seed turn =
    JD.map3
        (\body placed spawned -> { body | placed = placed, spawned = spawned })
        (fullSaveDecoderBody level seed turn)
        (JD.oneOf [ JD.field "placed" placedDecoder, JD.succeed Dict.empty ])
        (JD.oneOf [ JD.field "spawned" spawnedDecoder, JD.succeed Dict.empty ])


fullSaveDecoderBody : Maybe String -> Seed -> Int -> JD.Decoder SavedRun
fullSaveDecoderBody level seed turn =
    JD.field "ship" coordDecoder
        |> JD.andThen
            (\ship ->
                JD.field "heading" headingDecoder
                    |> JD.andThen
                        (\heading ->
                            JD.field "fuel" JD.int
                                |> JD.andThen
                                    (\fuel ->
                                        JD.field "oxygen" JD.int
                                            |> JD.andThen
                                                (\oxygen ->
                                                    JD.field "parts" JD.int
                                                        |> JD.andThen
                                                            (\parts ->
                                                                JD.field "upgrades" upgradesDecoder
                                                                    |> JD.andThen
                                                                        (\upgrades ->
                                                                            JD.field "known" coordsDecoder
                                                                                |> JD.andThen
                                                                                    (\known ->
                                                                                        JD.field "mined" minedDecoder
                                                                                            |> JD.andThen
                                                                                                (\mined ->
                                                                                                    JD.field "status" statusDecoder
                                                                                                        |> JD.andThen
                                                                                                            (\status ->
                                                                                                                JD.field "screen" screenDecoder
                                                                                                                    |> JD.andThen
                                                                                                                        (\screen ->
                                                                                                                            JD.field "tutorial" (JD.nullable tutorialDecoder)
                                                                                                                                |> JD.andThen
                                                                                                                                    (\tutorial ->
                                                                                                                                        JD.field "stationAnchor" coordDecoder
                                                                                                                                            |> JD.andThen
                                                                                                                                                (\stationAnchor ->
                                                                                                                                                    JD.field "cleared" coordsDecoder
                                                                                                                                                        |> JD.andThen
                                                                                                                                                            (\cleared ->
                                                                                                                                                                JD.field "stationHops" JD.int
                                                                                                                                                                    |> JD.map
                                                                                                                                                                        (\stationHops ->
                                                                                                                                                                            { seed = seed
                                                                                                                                                                            , turn = turn
                                                                                                                                                                            , ship = ship
                                                                                                                                                                            , heading = heading
                                                                                                                                                                            , fuel = fuel
                                                                                                                                                                            , oxygen = oxygen
                                                                                                                                                                            , parts = parts
                                                                                                                                                                            , upgrades = upgrades
                                                                                                                                                                            , known = known
                                                                                                                                                                            , mined = mined
                                                                                                                                                                            , spawned = Dict.empty
                                                                                                                                                                            , placed = Dict.empty
                                                                                                                                                                            , stationAnchor = stationAnchor
                                                                                                                                                                            , cleared = cleared
                                                                                                                                                                            , stationHops = stationHops
                                                                                                                                                                            , status = status
                                                                                                                                                                            , screen = screen
                                                                                                                                                                            , tutorial = tutorial
                                                                                                                                                                            , level = level
                                                                                                                                                                            }
                                                                                                                                                                        )
                                                                                                                                                            )
                                                                                                                                                )
                                                                                                                                    )
                                                                                                                        )
                                                                                                            )
                                                                                                )
                                                                                    )
                                                                        )
                                                            )
                                                )
                                    )
                        )
            )



coordDecoder : JD.Decoder Coord
coordDecoder =
    JD.map2 Coord
        (JD.index 0 JD.int)
        (JD.index 1 JD.int)


minedEncoder : Dict ( Int, Int ) Int -> E.Value
minedEncoder mined =
    mined
        |> Dict.toList
        |> List.map (\(( x, y ), hits ) -> E.list E.int [ x, y, hits ])
        |> E.list identity


spawnedEncoder : Dict ( Int, Int ) Int -> E.Value
spawnedEncoder spawned =
    spawned
        |> Dict.toList
        |> List.map (\(( x, y ), count ) -> E.list E.int [ x, y, count ])
        |> E.list identity


minedDecoder : JD.Decoder (Dict ( Int, Int ) Int)
minedDecoder =
    JD.list (JD.list JD.int)
        |> JD.map
            (List.filterMap
                (\entry ->
                    case entry of
                        [ x, y, hits ] ->
                            Just ( ( x, y ), hits )

                        _ ->
                            Nothing
                )
                >> Dict.fromList
            )


spawnedDecoder : JD.Decoder (Dict ( Int, Int ) Int)
spawnedDecoder =
    minedDecoder


placedEncoder : Dict ( Int, Int ) PlacedPart -> E.Value
placedEncoder placed =
    placed
        |> Dict.toList
        |> List.map (\(( x, y ), part ) -> E.list identity [ E.int x, E.int y, E.string (partKindId part.kind), E.int part.rot ])
        |> E.list identity


placedDecoder : JD.Decoder (Dict ( Int, Int ) PlacedPart)
placedDecoder =
    JD.list (JD.list JD.value)
        |> JD.map
            (List.filterMap
                (\entry ->
                    case entry of
                        [ xv, yv, kv ] ->
                            case ( JD.decodeValue JD.int xv, JD.decodeValue JD.int yv, JD.decodeValue JD.string kv ) of
                                ( Ok x, Ok y, Ok k ) ->
                                    Maybe.map (\kind -> ( ( x, y ), { kind = kind, rot = 0 } )) (partKindFromId k)

                                _ ->
                                    Nothing

                        [ xv, yv, kv, rv ] ->
                            case ( JD.decodeValue JD.int xv, JD.decodeValue JD.int yv ) of
                                ( Ok x, Ok y ) ->
                                    case ( JD.decodeValue JD.string kv, JD.decodeValue JD.int rv ) of
                                        ( Ok k, Ok r ) ->
                                            Maybe.map (\kind -> ( ( x, y ), { kind = kind, rot = modBy 4 r } )) (partKindFromId k)

                                        _ ->
                                            Nothing

                                _ ->
                                    Nothing

                        _ ->
                            Nothing
                )
                >> Dict.fromList
            )


coordsDecoder : JD.Decoder (Set ( Int, Int ))
coordsDecoder =
    JD.map
        (List.foldl (\( x, y ) -> Set.insert ( x, y )) Set.empty)
        (JD.list (JD.map2 Tuple.pair (JD.index 0 JD.int) (JD.index 1 JD.int)))


headingDecoder : JD.Decoder Dir
headingDecoder =
    JD.string
        |> JD.andThen
            (\s ->
                case s of
                    "N" ->
                        JD.succeed DN

                    "E" ->
                        JD.succeed DE

                    "S" ->
                        JD.succeed DS

                    "W" ->
                        JD.succeed DW

                    _ ->
                        JD.fail "unknown heading"
            )


upgradesDecoder : JD.Decoder Upgrades
upgradesDecoder =
    JD.map5 Upgrades
        (JD.field "fuelTank" JD.int)
        (JD.field "oxygenTank" JD.int)
        (JD.field "actionSlots" JD.int)
        (JD.maybe (JD.field "scanner" JD.int) |> JD.map (Maybe.withDefault 0))
        (JD.maybe (JD.field "laser" JD.int) |> JD.map (Maybe.withDefault 0))


statusDecoder : JD.Decoder Status
statusDecoder =
    JD.string
        |> JD.andThen
            (\s ->
                case s of
                    "playing" ->
                        JD.succeed Playing

                    "lost" ->
                        JD.succeed Lost

                    _ ->
                        JD.fail "unknown status"
            )


screenDecoder : JD.Decoder Screen
screenDecoder =
    JD.string
        |> JD.andThen
            (\s ->
                case s of
                    "playing" ->
                        JD.succeed ScreenPlaying

                    "station" ->
                        JD.succeed ScreenStation

                    _ ->
                        JD.fail "unknown screen"
            )


tutorialStepDecoder : JD.Decoder Tutorial
tutorialStepDecoder =
    JD.string
        |> JD.andThen
            (\s ->
                case s of
                    "path" ->
                        JD.succeed TutorialPath

                    "scan-slot" ->
                        JD.succeed TutorialScanSlot

                    "scan-target" ->
                        JD.succeed TutorialScanTarget

                    "submit" ->
                        JD.succeed TutorialSubmit

                    "laser-slot" ->
                        JD.succeed TutorialLaserSlot

                    "laser-target" ->
                        JD.succeed TutorialLaserTarget

                    "salvage-path" ->
                        JD.succeed TutorialSalvagePath

                    "salvage-laser-slot" ->
                        JD.succeed TutorialSalvageLaserSlot

                    "salvage-target" ->
                        JD.succeed TutorialSalvageTarget

                    _ ->
                        JD.fail "unknown tutorial step"
            )


tutorialDecoder : JD.Decoder SavedTutorial
tutorialDecoder =
    JD.field "step" tutorialStepDecoder
        |> JD.andThen
            (\tutorialStep ->
                JD.field "queueShown" JD.bool
                    |> JD.andThen
                        (\queueShown ->
                            JD.field "oxygenShown" JD.bool
                                |> JD.andThen
                                    (\oxygenShown ->
                                        JD.field "fuelShown" JD.bool
                                            |> JD.andThen
                                                (\fuelShown ->
                                                    JD.field "submitShown" JD.bool
                                                        |> JD.andThen
                                                            (\submitShown ->
                                                                JD.field "scanShown" JD.bool
                                                                    |> JD.andThen
                                                                        (\scanShown ->
                                                                            JD.field "scanQueued" JD.bool
                                                                                |> JD.andThen
                                                                                    (\scanQueued ->
                                                                                        JD.field "laserDone" JD.bool
                                                                                            |> JD.andThen
                                                                                                (\laserDone ->
                                                                                                    JD.field "salvageDone" JD.bool
                                                                                                        |> JD.map
                                                                                                            (\salvageDone ->
                                                                                                                { step = tutorialStep
                                                                                                                , queueShown = queueShown
                                                                                                                , oxygenShown = oxygenShown
                                                                                                                , fuelShown = fuelShown
                                                                                                                , submitShown = submitShown
                                                                                                                , scanShown = scanShown
                                                                                                                , scanQueued = scanQueued
                                                                                                                , laserDone = laserDone
                                                                                                                , salvageDone = salvageDone
                                                                                                                }
                                                                                                            )
                                                                                                )
                                                                                    )
                                                                        )
                                                            )
                                                )
                                    )
                        )
            )


type SaveSlot
    = SeededSlot
    | LevelSlot


persistValue : Msg -> Model -> Model -> Maybe String
persistValue msg before after =
    Maybe.map Tuple.second (persistEntry msg before after)


persistEntry : Msg -> Model -> Model -> Maybe ( SaveSlot, String )
persistEntry msg before after =
    case msg of
        PlacePart _ ->
            if before.placed /= after.placed then
                saveForScreen after

            else
                Nothing

        Frame _ ->
            if before.exec /= Nothing && after.exec == Nothing then
                saveForScreen after

            else
                Nothing

        ScreenAction label ->
            if String.startsWith "level:" label then
                if after.screen == ScreenPlaying && after.level /= Nothing then
                    saveForScreen after

                else
                    Nothing

            else
                case label of
                    "refuel" ->
                        if before.fuel /= after.fuel || before.parts /= after.parts then
                            saveForScreen after

                        else
                            Nothing

                    "undock" ->
                        if before.screen == ScreenStation && after.screen == ScreenPlaying then
                            saveForScreen after

                        else
                            Nothing

                    "upgrade:fuel-tank" ->
                        upgradeSaved before after

                    "upgrade:oxygen-tank" ->
                        upgradeSaved before after

                    "upgrade:action-slots" ->
                        upgradeSaved before after

                    "upgrade:scanner" ->
                        upgradeSaved before after

                    "title" ->
                        if after.screen == ScreenTitle && before.screen /= ScreenTitle then
                            Just ( slotOf before, "" )

                        else
                            Nothing

                    "start" ->
                        clearOnMenu before

                    "play-again" ->
                        clearOnMenu before

                    _ ->
                        Nothing

        SeedReceived _ ->
            Maybe.map (encodeSave >> Tuple.pair SeededSlot) (snapshot after)

        _ ->
            Nothing


slotOf : Model -> SaveSlot
slotOf model =
    case model.level of
        Just _ ->
            LevelSlot

        Nothing ->
            SeededSlot


upgradeSaved : Model -> Model -> Maybe ( SaveSlot, String )
upgradeSaved before after =
    if before.upgrades /= after.upgrades then
        saveForScreen after

    else
        Nothing


clearOnMenu : Model -> Maybe ( SaveSlot, String )
clearOnMenu before =
    if before.screen == ScreenTitle || before.screen == ScreenResult then
        Just ( SeededSlot, "" )

    else
        Nothing


saveForScreen : Model -> Maybe ( SaveSlot, String )
saveForScreen model =
    case model.screen of
        ScreenTitle ->
            Just ( slotOf model, "" )

        ScreenResult ->
            Just ( slotOf model, "" )

        _ ->
            Maybe.map (encodeSave >> Tuple.pair (slotOf model)) (snapshot model)


persistAfter : Msg -> Model -> Model -> ( Model, Cmd Msg )
persistAfter msg before after =
    case persistEntry msg before after of
        Nothing ->
            ( after, Cmd.none )

        Just ( slot, payload ) ->
            case slot of
                SeededSlot ->
                    if String.isEmpty payload then
                        ( { after | saved = Nothing }, saveState "" )

                    else
                        ( { after | saved = decodeSave payload }, saveState payload )

                LevelSlot ->
                    if String.isEmpty payload then
                        ( { after | savedLevel = Nothing }, saveLevelState "" )

                    else
                        ( { after | savedLevel = decodeSave payload }, saveLevelState payload )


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


scanReveal : Int -> Coord -> Set ( Int, Int )
scanReveal radius c =
    List.concatMap
        (\dy ->
            List.filterMap
                (\dx ->
                    if abs dx + abs dy <= radius && (dx /= 0 || dy /= 0) then
                        Just ( c.x + dx, c.y + dy )

                    else
                        Nothing
                )
                (List.range -radius radius)
        )
        (List.range -radius radius)
        |> Set.fromList


type Event
    = Moved Coord Coord
    | Bumped Coord
    | Stalled Coord
    | Scanned
    | Pinged String String
    | Mined Coord MinedYield
    | Ticked


stepWithEvents : Action -> Model -> ( Model, List Event )
stepWithEvents action model =
    case action of
        North ->
            moveWithEvents { x = 0, y = -1 } model

        East ->
            moveWithEvents { x = 1, y = 0 } model

        South ->
            moveWithEvents { x = 0, y = 1 } model

        West ->
            moveWithEvents { x = -1, y = 0 } model

        Scan ->
            ( { model | known = Set.union model.known (scanReveal (scannerRadius model) model.ship) }, [ Scanned ] )

        Ping ->
            ( model, [ Pinged (pingStep model.ship model.stationAnchor) (pingSide model.ship model.stationAnchor) ] )

        Laser target ->
            laserWithEvents target model


moveWithEvents : Coord -> Model -> ( Model, List Event )
moveWithEvents d model =
    let
        target =
            add model.ship d

        heading =
            Maybe.withDefault model.heading (dirOf d)

        tile =
            tileInModelAt model target

        moved =
            { model | ship = target, heading = heading, fuel = max 0 (model.fuel - 1), known = Set.insert (key target) model.known, followSuspended = False }
    in
    if blocksAt model target then
        ( { model | heading = heading, known = if outOfGridBlocked model target then model.known else Set.insert (key target) model.known }, [ Bumped target ] )

    else if model.fuel <= 0 then
        ( { model | heading = heading }, [ Stalled target ] )

    else
        ( moved, [ Moved model.ship target ] )


tileInModelAt : Model -> Coord -> Tile
tileInModelAt model c =
    case model.level of
        Just lvl ->
            tileInLevel lvl model c

        Nothing ->
            tileAtWithIndexAt model.stationAnchor model.cleared model.mined model.placed model.corridorIndex model.seed c


tileInLevel : ManualLevel -> Model -> Coord -> Tile
tileInLevel lvl model c =
    let
        base =
            if onStationAt model.stationAnchor c then
                Station

            else if Set.member (key c) model.cleared then
                Empty

            else
                case Dict.get (key c) model.placed of
                    Just part ->
                        FreighterPart part.kind

                    Nothing ->
                        manualTileAt lvl c
    in
    applyHits model.mined model.seed c base


blocksAt : Model -> Coord -> Bool
blocksAt model c =
    case model.level of
        Just lvl ->
            manualWallAt lvl c || blocksMovement (tileInModelAt model c)

        Nothing ->
            blocksMovement (tileInModelAt model c)


partAt : Model -> Coord -> Maybe PartKind
partAt model c =
    Dict.get (key c) model.placed
        |> Maybe.map .kind


laserWithEvents : Coord -> Model -> ( Model, List Event )
laserWithEvents target model =
    let
        tile =
            tileInModelAt model target

        fires =
            withinLaserRange model target model.ship && isMineableTile tile
    in
    if not fires then
        ( model, [] )

    else
        let
            revealCrossed =
                List.foldl
                    (\c ( m, found ) ->
                        case found of
                            Just _ ->
                                ( m, found )

                            Nothing ->
                                let
                                    t =
                                        tileInModelAt model c
                                in
                                if blocksMovement t || t == Station then
                                    ( m, Just ( c, t ) )

                                else
                                    ( { m | known = Set.insert (key c) m.known }, Nothing )
                    )
                    ( model, Nothing )
                    (laserBeam model model.ship target)

            ( revealed, blocker ) =
                revealCrossed
        in
        case blocker of
            Just ( hit, hitTile ) ->
                if isMineableTile hitTile then
                    laserHit hit hitTile revealed

                else
                    ( revealed, [] )

            Nothing ->
                laserHit target tile revealed


laserHit : Coord -> Tile -> Model -> ( Model, List Event )
laserHit target tile model =
    let
        hitIndex =
            hitsOn model.mined target

        outcome =
            yieldFor model.seed target hitIndex tile

        applied =
            { outcome
                | oxygen = min outcome.oxygen (max 0 (tankOxygen model - model.oxygen))
                , fuel = min outcome.fuel (max 0 (tankFuel model - model.fuel))
            }

        mined =
            Dict.insert (key target) (hitIndex + 1) model.mined

        withYield =
            { model
                | mined = mined
                , parts = model.parts + applied.part
                , oxygen = model.oxygen + applied.oxygen
                , fuel = model.fuel + applied.fuel
                , log = logYield applied target model.log
            }
    in
    ( withYield, [ Mined target applied ] )


yieldFor : Seed -> Coord -> Int -> Tile -> MinedYield
yieldFor seed c hitIndex tile =
    let
        roll =
            modBy 4 (hash seed (c.x * 31 + hitIndex) (c.y * 17 + 7))

        fuelRoll =
            1 + roll

        exhausts =
            hitIndex + 1 >= initialCycles seed c tile
    in
    case tile of
        MineableDebris ->
            let
                hitScrap =
                    if hitIndex < 2 then
                        1

                    else if modBy 2 roll == 0 then
                        1

                    else
                        0
            in
            { noYield | part = hitScrap + exhaustsPart exhausts }

        Ice ->
            if hitIndex < 2 then
                { part = exhaustsPart exhausts, oxygen = oxygenPickupAmount, fuel = fuelPickupAmount }

            else
                { part = exhaustsPart exhausts, oxygen = oxygenPickupAmount, fuel = fuelRoll }

        _ ->
            noYield


exhaustsPart : Bool -> Int
exhaustsPart exhausts =
    if exhausts then
        1

    else
        0


step : Action -> Model -> Model
step action model =
    Tuple.first (stepWithEvents action model)


dirOf : Coord -> Maybe Dir
dirOf d =
    if d == { x = 1, y = 0 } then
        Just DE

    else if d == { x = -1, y = 0 } then
        Just DW

    else if d == { x = 0, y = 1 } then
        Just DS

    else if d == { x = 0, y = -1 } then
        Just DN

    else
        Nothing


headingName : Dir -> String
headingName dir =
    case dir of
        DN ->
            "N"

        DE ->
            "E"

        DS ->
            "S"

        DW ->
            "W"


addAction : Action -> Model -> Model
addAction action model =
    if List.length model.queue < actionLimit model then
        let
            next =
                { model | queue = model.queue ++ [ action ] }
        in
        flyIcon action next

    else
        model


queueAction : Action -> Model -> Model
queueAction action model =
    addAction action model


flyIcon : Action -> Model -> Model
flyIcon action model =
    case iconFlightKind action of
        Just kind ->
            { model | iconFlights = { kind = kind, target = iconTarget action (queueOrigin model), age = 0 } :: model.iconFlights }

        Nothing ->
            model


removeAction : Model -> Model
removeAction model =
    let
        kept =
            List.take (List.length model.queue - 1) model.queue
    in
    { model
        | queue = kept
        , iconFlights = pruneIconFlights model kept model.iconFlights
    }


pruneIconFlights : Model -> List Action -> List IconFlight -> List IconFlight
pruneIconFlights model queue flights =
    let
        queued =
            List.foldl
                (\action ( m, acc ) ->
                    let
                        next =
                            previewStep action m

                        kind =
                            iconFlightKind action
                    in
                    case kind of
                        Just k ->
                            ( next, ( k, iconTarget action next.ship ) :: acc )

                        Nothing ->
                            ( next, acc )
                )
                ( model, [] )
                queue
                |> Tuple.second
    in
    List.filter (\f -> List.member ( f.kind, f.target ) queued) flights


undoAction : Model -> Model
undoAction model =
    removeAction model


arrivedAtStation : Model -> Model -> Bool
arrivedAtStation before after =
    not (onStationAt after.stationAnchor before.ship) && onStationAt after.stationAnchor after.ship


resolveWithArrival : Model -> ( Model, Bool )
resolveWithArrival model =
    let
        go remaining m arrived =
            case remaining of
                [] ->
                    ( m, arrived )

                action :: rest ->
                    let
                        stepped =
                            step action m
                    in
                    if arrivedAtStation m stepped then
                        ( stepped, True )

                    else
                        go rest stepped arrived
    in
    go model.queue model False


resolve : Model -> Model
resolve model =
    Tuple.first (resolveWithArrival model)


tick : Model -> Model
tick model =
    let
        oxygenTicked =
            { model | oxygen = max 0 (model.oxygen - 1) }
    in
    spawnTick oxygenTicked


-- Spawners add one object to their own tile on every world tick, walking the
-- level's spawner cells in row-major order (y then x) and stopping once the
-- map-wide spawn cap is reached.
spawnTick : Model -> Model
spawnTick model =
    case model.level of
        Nothing ->
            model

        Just lvl ->
            let
                total =
                    Dict.foldl (\_ count sum -> sum + count) 0 model.spawned

                spawnerCells =
                    List.concatMap
                        (\iy ->
                            List.indexedMap (\ix _ -> { x = lvl.originX + ix, y = lvl.originY + iy })
                                (List.range 0 (max 0 (lvl.cols - 1)))
                                |> List.filter (\c -> manualTileAt lvl c == Spawner)
                        )
                        (List.range 0 (max 0 (lvl.rows - 1)))

                addOne cell ( acc, room ) =
                    if room <= 0 then
                        ( acc, 0 )

                    else
                        ( Dict.update (key cell) (Maybe.withDefault 0 >> (+) 1 >> Just) acc, room - 1 )

                ( spawnedNext, _ ) =
                    List.foldl addOne ( model.spawned, lvl.spawnCap - total ) spawnerCells
            in
            { model | spawned = spawnedNext }


evaluate : Model -> Status
evaluate model =
    if onStationAt model.stationAnchor model.ship then
        Playing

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
            ( resolved, arrived ) =
                resolveWithArrival model

            ticked =
                tick resolved

            evaluated =
                evaluate ticked

            base =
                { ticked
                    | queue = []
                    , turn = ticked.turn + 1
                    , status = evaluated
                    , interactive = evaluated == Playing
                    , hovered = Nothing
                    , armed = Nothing
                    , placedThisTurn = 0
                }
        in
        if evaluated == Lost then
            { base | screen = ScreenResult, interactive = False, buildMode = False, armedPart = Nothing }

        else if arrived then
            { base | oxygen = max base.oxygen (tankOxygen base), screen = ScreenStation, interactive = False, buildMode = False, armedPart = Nothing }

        else
            base

submitBuild : Model -> Model
submitBuild model =
    if model.status /= Playing then
        model

    else
        let
            next =
                submit model
        in
        if next.screen == ScreenPlaying && next.status == Playing then
            { next | buildMode = True, interactive = True, hovered = model.hovered }

        else
            { next | buildMode = False }


-- EXECUTION


type Phase
    = MovePhase Coord Coord
    | BumpPhase Coord
    | StallPhase Coord
    | ScanPhase
    | PingPhase String String
    | LaserPhase Coord MinedYield
    | TickPhase


type alias Exec =
    { remaining : List Action
    , current : Maybe Action
    , phase : Maybe Phase
    , followUp : Maybe Phase
    , elapsed : Float
    , arrived : Bool
    }


type alias Glide =
    { path : List Coord
    , elapsed : Float
    , endSteps : Int
    }


glideEndSteps : List Coord -> Set ( Int, Int ) -> Int
glideEndSteps path known =
    let
        lastVisible =
            List.foldl
                (\( i, c ) best ->
                    if List.any (\cell -> Set.member (key cell) known) (stationCellsAt c) then
                        Just i

                    else
                        best
                )
                Nothing
                (List.indexedMap Tuple.pair path)

        steps =
            max 0 (List.length path - 1)
    in
    case lastVisible of
        Just k ->
            min steps (k + 1)

        Nothing ->
            0


moveDuration : Float
moveDuration =
    150


bumpDuration : Float
bumpDuration =
    200


scanDuration : Float
scanDuration =
    250

pingDuration : Float
pingDuration =
    3 * pingPulse + 2 * pingPulseGap

pingPulse : Float
pingPulse =
    220

pingPulseGap : Float
pingPulseGap =
    110


laserDuration : Float
laserDuration =
    300


tickDuration : Float
tickDuration =
    200


phaseDuration : Phase -> Float
phaseDuration phase =
    case phase of
        MovePhase _ _ ->
            moveDuration

        BumpPhase _ ->
            bumpDuration

        StallPhase _ ->
            bumpDuration

        ScanPhase ->
            scanDuration

        PingPhase _ _ ->
            pingDuration

        LaserPhase _ _ ->
            laserDuration

        TickPhase ->
            tickDuration


beginExecution : Model -> Model
beginExecution model =
    if model.status /= Playing then
        model

    else
        { model
            | queue = []
            , iconFlights = []
            , interactive = False
            , hovered = Nothing
            , armed = Nothing
            , exec =
                Just
                    { remaining = model.queue
                    , current = Nothing
                    , phase = Nothing
                    , followUp = Nothing
                    , elapsed = 0
                    , arrived = False
                    }
        }
            |> startNextPhase


executing : Model -> Bool
executing model =
    model.exec /= Nothing || model.glide /= Nothing


deadZoneMargin : Model -> ( Int, Int )
deadZoneMargin model =
    let
        ( cols, rows ) =
            gridSize model.viewport
    in
    ( max 0 (min 4 (cols // 2 - 1))
    , max 0 (min 4 (rows // 2 - 1))
    )


recenter : Model -> Model
recenter model =
    if model.followSuspended || model.pan /= Nothing then
        model

    else
        let
            ( mx, my ) =
                deadZoneMargin model

            ( shipX, shipY ) =
                shipTrackFloat model
        in
        if abs (shipX - toFloat model.camera.x) > toFloat mx || abs (shipY - toFloat model.camera.y) > toFloat my then
            { model | camera = model.ship }

        else
            model


shipTrackFloat : Model -> ( Float, Float )
shipTrackFloat model =
    case model.exec of
        Just exec ->
            case exec.phase of
                Just (MovePhase from to) ->
                    moveTweenPosition exec from to

                _ ->
                    ( toFloat model.ship.x, toFloat model.ship.y )

        Nothing ->
            ( toFloat model.ship.x, toFloat model.ship.y )


stepFrame : Float -> Model -> Model
stepFrame t model =
    let
        dt =
            if model.prevFrame == 0 then
                0

            else
                clamp 0 50 (t - model.prevFrame)
    in
    { model | prevFrame = t }
        |> advanceDialogueTime dt
        |> advanceTutorialTime dt
        |> advanceGlide dt
        |> advanceExec dt
        |> advanceLog dt
        |> advanceIconFlights dt
        |> recenter
        |> stepCamera dt


advanceIconFlights : Float -> Model -> Model
advanceIconFlights dt model =
    { model
        | iconFlights =
            model.iconFlights
                |> List.map (\f -> { f | age = f.age + dt })
                |> List.filter (\f -> f.age < iconFlyDuration)
    }


advanceLog : Float -> Model -> Model
advanceLog dt model =
    { model
        | log =
            model.log
                |> List.map (\entry -> { entry | age = entry.age + dt })
                |> List.filter (\entry -> entry.age < logFlyDuration + logDuration)
    }


advanceGlide : Float -> Model -> Model
advanceGlide dt model =
    case model.glide of
        Nothing ->
            model

        Just glide ->
            let
                elapsed =
                    glide.elapsed + dt

                total =
                    toFloat (max 0 glide.endSteps) * moveDuration
            in
            if elapsed >= total then
                { model | glide = Nothing, interactive = model.screen == ScreenPlaying }

            else
                { model | glide = Just { glide | elapsed = elapsed } }


stationVisualAnchor : Model -> Coord
stationVisualAnchor model =
    -- Logical anchor is the destination during a glide; drawing follows this
    -- visual anchor while docking, blocking and saves use stationAnchor.
    case model.glide of
        Nothing ->
            model.stationAnchor

        Just glide ->
            let
                steps =
                    max 0 (min (glide.endSteps - 1) (List.length glide.path - 1))

                index =
                    min steps (floor (glide.elapsed / moveDuration))
            in
            Maybe.withDefault model.stationAnchor (List.head (List.drop index glide.path))


advanceTutorialTime : Float -> Model -> Model
advanceTutorialTime dt model =
    case model.tutorial of
        Just state ->
            let
                elapsed =
                    state.elapsed + dt
            in
            case state.cue of
                Just cue ->
                    if timedCue cue && elapsed >= tutorialCueMs && model.dialogue == Nothing then
                        { model
                            | tutorial = Just { state | elapsed = elapsed }
                            , dialogue = Just { lines = cueText cue, line = 0, elapsed = 0 }
                            , interactive = False
                            , hovered = Nothing
                        }

                    else
                        { model | tutorial = Just { state | elapsed = elapsed } }

                Nothing ->
                    { model | tutorial = Just { state | elapsed = elapsed } }

        Nothing ->
            model


cameraOmega : Float
cameraOmega =
    14


cameraSettleEpsilon : Float
cameraSettleEpsilon =
    0.001


stepCamera : Float -> Model -> Model
stepCamera dt model =
    if model.followSuspended || model.pan /= Nothing then
        model

    else
        stepCameraSpring dt model


stepCameraSpring : Float -> Model -> Model
stepCameraSpring dt model =
    let
        targetX =
            toFloat model.camera.x

        targetY =
            toFloat model.camera.y

        x =
            model.camPos.x - targetX

        y =
            model.camPos.y - targetY

        dtSec =
            dt / 1000

        decay =
            e ^ (-cameraOmega * dtSec)

        bx =
            model.camVel.x + cameraOmega * x

        by =
            model.camVel.y + cameraOmega * y

        nextX =
            targetX + (x + bx * dtSec) * decay

        nextY =
            targetY + (y + by * dtSec) * decay

        nextVelX =
            (model.camVel.x - bx * dtSec * cameraOmega) * decay

        nextVelY =
            (model.camVel.y - by * dtSec * cameraOmega) * decay
    in
    if abs (nextX - targetX) < cameraSettleEpsilon && abs (nextY - targetY) < cameraSettleEpsilon then
        { model | camPos = { x = targetX, y = targetY }, camVel = { x = 0, y = 0 } }

    else
        { model | camPos = { x = nextX, y = nextY }, camVel = { x = nextVelX, y = nextVelY } }


cameraSettled : Model -> Bool
cameraSettled model =
    model.followSuspended
        || (model.camPos.x == toFloat model.camera.x && model.camPos.y == toFloat model.camera.y && model.camVel.x == 0 && model.camVel.y == 0)


advanceDialogueTime : Float -> Model -> Model
advanceDialogueTime dt model =
    case model.dialogue of
        Just dialogue ->
            { model | dialogue = Just { dialogue | elapsed = dialogue.elapsed + dt } }

        Nothing ->
            model


advanceExec : Float -> Model -> Model
advanceExec dt model =
    case model.exec of
        Nothing ->
            model

        Just exec ->
            case exec.phase of
                Nothing ->
                    startNextPhase model

                Just phase ->
                    let
                        elapsed =
                            exec.elapsed + dt
                    in
                    if elapsed < phaseDuration phase then
                        { model | exec = Just { exec | elapsed = elapsed } }

                    else
                        { model | exec = Just { exec | elapsed = phaseDuration phase } }
                            |> finishPhase


startNextPhase : Model -> Model
startNextPhase model =
    case model.exec of
        Nothing ->
            model

        Just exec ->
            case exec.remaining of
                action :: rest ->
                    let
                        ( stepped, events ) =
                            stepWithEvents action model

                        arrivedNow =
                            arrivedAtStation model stepped

                        remaining =
                            if arrivedNow then
                                []

                            else
                                rest
                    in
                    case phasesFor events of
                        Just ( primary, followUp ) ->
                            { stepped
                                | exec =
                                    Just
                                        { exec
                                            | remaining = remaining
                                            , current = Just action
                                            , phase = Just primary
                                            , followUp = followUp
                                            , elapsed = 0
                                            , arrived = exec.arrived || arrivedNow
                                        }
                            }

                        Nothing ->
                            { stepped
                                | exec =
                                    Just
                                        { exec
                                            | remaining = remaining
                                            , current = Just action
                                            , phase = Nothing
                                            , followUp = Nothing
                                            , elapsed = 0
                                            , arrived = exec.arrived || arrivedNow
                                        }
                            }
                                |> startNextPhase

                [] ->
                    startTick model exec


phasesFor : List Event -> Maybe ( Phase, Maybe Phase )
phasesFor events =
    case events of
        [] ->
            Nothing

        Moved from to :: _ ->
            Just ( MovePhase from to, Nothing )

        Bumped target :: _ ->
            Just ( BumpPhase target, Nothing )

        Stalled target :: _ ->
            Just ( StallPhase target, Nothing )

        Scanned :: _ ->
            Just ( ScanPhase, Nothing )

        Pinged reading tilt :: _ ->
            Just ( PingPhase reading tilt, Nothing )

        Mined target outcome :: _ ->
            Just ( LaserPhase target outcome, Nothing )

        Ticked :: _ ->
            Just ( TickPhase, Nothing )


startTick : Model -> Exec -> Model
startTick model exec =
    let
        ticked =
            tick model

        evaluated =
            evaluate ticked

        turned =
            { ticked | turn = ticked.turn + 1, status = evaluated }

        phase =
            Maybe.map Tuple.first (phasesFor [ Ticked ])
                |> Maybe.withDefault TickPhase
    in
    { turned
        | exec =
            Just
                { exec
                    | current = Nothing
                    , phase = Just phase
                    , followUp = Nothing
                    , elapsed = 0
                }
    }


finishPhase : Model -> Model
finishPhase model =
    case model.exec of
        Nothing ->
            model

        Just exec ->
            case exec.followUp of
                Just followUp ->
                    { model | exec = Just { exec | phase = Just followUp, followUp = Nothing, elapsed = 0 } }

                Nothing ->
                    case exec.phase of
                        Just TickPhase ->
                            let
                                cleared =
                                    { model | exec = Nothing }
                            in
                            if model.status == Lost then
                                { cleared
                                    | screen = ScreenResult
                                    , interactive = False
                                    , hovered = Nothing
                                    , armed = Nothing
                                    , tutorial = Nothing
                                    , buildMode = False
                                    , armedPart = Nothing
                                    , placedThisTurn = 0
                                }

                            else if exec.arrived then
                                { cleared
                                    | oxygen = max model.oxygen (tankOxygen model)
                                    , screen = ScreenStation
                                    , interactive = False
                                    , hovered = Nothing
                                    , armed = Nothing
                                    , tutorial = Nothing
                                    , buildMode = False
                                    , armedPart = Nothing
                                    , placedThisTurn = 0
                                }

                            else
                                let
                                    clearedTurn =
                                        { cleared | placedThisTurn = 0 }
                                in
                                tutorialAfterTurn clearedTurn

                        _ ->
                            { model | exec = Just { exec | phase = Nothing, elapsed = 0 } }
                                |> startNextPhase


ease : Float -> Float
ease t =
    let
        c =
            clamp 0 1 t
    in
    c * c * (3 - 2 * c)


phaseProgress : Exec -> Float
phaseProgress exec =
    case exec.phase of
        Just phase ->
            ease (exec.elapsed / phaseDuration phase)

        Nothing ->
            0


cameraFloat : Model -> ( Float, Float )
cameraFloat model =
    ( model.camPos.x, model.camPos.y )


moveTweenPosition : Exec -> Coord -> Coord -> ( Float, Float )
moveTweenPosition exec from to =
    let
        f =
            phaseProgress exec
    in
    ( toFloat from.x + toFloat (to.x - from.x) * f
    , toFloat from.y + toFloat (to.y - from.y) * f
    )


shipTileFloat : Model -> ( Float, Float )
shipTileFloat model =
    case model.exec of
        Just exec ->
            case exec.phase of
                Just (MovePhase from to) ->
                    moveTweenPosition exec from to

                Just (BumpPhase target) ->
                    let
                        f =
                            sin (pi * phaseProgress exec) * 0.25

                        dx =
                            toFloat (target.x - model.ship.x)

                        dy =
                            toFloat (target.y - model.ship.y)
                    in
                    ( toFloat model.ship.x + dx * f, toFloat model.ship.y + dy * f )

                Just (StallPhase target) ->
                    let
                        f =
                            sin (pi * phaseProgress exec) * 0.25

                        dx =
                            toFloat (target.x - model.ship.x)

                        dy =
                            toFloat (target.y - model.ship.y)
                    in
                    ( toFloat model.ship.x + dx * f, toFloat model.ship.y + dy * f )

                _ ->
                    ( toFloat model.ship.x, toFloat model.ship.y )

        Nothing ->
            ( toFloat model.ship.x, toFloat model.ship.y )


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
    let
        tile =
            tileInModelAt model c
    in
    if outOfGridBlocked model c then
        True

    else
        Set.member (key c) model.known
            && blocksMovement tile
            && not (isMineableTile tile && Set.member (key c) (queuedLaserTargets model))


outOfGridBlocked : Model -> Coord -> Bool
outOfGridBlocked model c =
    case model.level of
        Just lvl ->
            manualWallAt lvl c

        Nothing ->
            False


queuedLaserTargets : Model -> Set ( Int, Int )
queuedLaserTargets model =
    List.filterMap
        (\action ->
            case action of
                Laser target ->
                    Just (key target)

                _ ->
                    Nothing
        )
        model.queue
        |> Set.fromList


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

        Ping ->
            model

        Laser _ ->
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
        reserved =
            if model.armed /= Nothing then
                1

            else
                0

        budget =
            max 0 (actionLimit model - List.length model.queue - reserved)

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


-- STATION GLIDE


pingStep : Coord -> Coord -> String
pingStep ship station =
    let
        distance =
            abs (ship.x - station.x) + abs (ship.y - station.y)
    in
    if distance <= 5 then
        "hot"

    else if distance <= 15 then
        "warm"

    else if distance <= 32 then
        "cool"

    else
        "cold"


-- Direction from the ship to the station as a screen side: "left" or
-- "right" when the station is mostly on the horizontal axis, "top" or
-- "bottom" when mostly vertical, and the horizontal side when level.


pingSide : Coord -> Coord -> String
pingSide ship station =
    let
        dx =
            station.x - ship.x

        dy =
            station.y - ship.y

        ax =
            abs dx

        ay =
            abs dy
    in
    if ax >= ay then
        if dx < 0 then
            "left"

        else
            "right"

    else if dy < 0 then
        "top"

    else
        "bottom"


stationReach : Int -> Int
stationReach hops =
    32 + 16 * hops


clusterSize : Model -> Coord -> Int
clusterSize model start =
    let
        isObstacle c =
            case model.level of
                Just lvl ->
                    manualTileAt lvl c /= Empty

                Nothing ->
                    blocksMovement (tileAtWithIndexAt stationCoord Set.empty Dict.empty Dict.empty model.corridorIndex model.seed c)

        flood frontier seen count =
            case frontier of
                [] ->
                    count

                c :: rest ->
                    let
                        next =
                            List.filter
                                (\n -> not (Set.member (key n) seen) && isObstacle n)
                                (List.map (add c) cardinalDeltas)
                    in
                    if count + 1 >= 3 then
                        3

                    else
                        flood (rest ++ next) (List.foldl (\n acc -> Set.insert (key n) acc) seen next) (count + 1)
    in
    if isObstacle start then
        flood [ start ] (Set.singleton (key start)) 0

    else
        0


stationBlocked : Model -> Coord -> Bool
stationBlocked model c =
    if outOfGridBlocked model c then
        True

    else
        Set.member (key c) model.known
            && (Dict.member (key c) model.placed
                    || (blocksMovement (tileInModelAt model c)
                            && clusterSize model c >= 3
                       )
               )


stationGlidePath : Model -> List Coord
stationGlidePath model =
    let
        origin =
            model.stationAnchor

        expand frontier parents =
            List.foldl
                (\c ( next, ps ) ->
                    List.foldl
                        (\d ( nextAcc, psAcc ) ->
                            let
                                n =
                                    add c d
                            in
                            if Dict.member (key n) psAcc || stationBlocked model n then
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
            if depth >= stationReach model.stationHops || List.isEmpty frontier then
                ( depth, List.sort (List.map key frontier), parents )

            else
                let
                    ( next, ps ) =
                        expand frontier parents
                in
                if List.isEmpty next then
                    ( depth, List.sort (List.map key frontier), parents )

                else
                    loop (depth + 1) next ps

        ( reached, frontierKeys, stationParents ) =
            loop 0 [ origin ] (Dict.singleton (key origin) Nothing)
    in
    if reached == 0 || List.isEmpty frontierKeys then
        []

    else
        let
            count =
                List.length frontierKeys

            index =
                modBy count (hash model.seed model.turn 7331)

            chosen =
                unkey (Maybe.withDefault (key origin) (List.head (List.drop index frontierKeys)))
        in
        Maybe.withDefault [] (pathCoords chosen stationParents)


stationDestination : Model -> Maybe Coord
stationDestination model =
    List.reverse (stationGlidePath model) |> List.head


viewportToWorld : Model -> TilePos -> Coord
viewportToWorld model pos =
    let
        ( cols, rows ) =
            gridSize model.viewport

        ( cx, cy ) =
            cameraFloat model
    in
    { x = round cx + pos.col - (cols // 2)
    , y = round cy + pos.row - (rows // 2)
    }


worldToViewport : Model -> Coord -> TilePos
worldToViewport model c =
    let
        ( cols, rows ) =
            gridSize model.viewport

        ( cx, cy ) =
            cameraFloat model
    in
    { col = c.x - round cx + (cols // 2)
    , row = c.y - round cy + (rows // 2)
    }


panAllowed : Model -> Bool
panAllowed model =
    model.screen /= ScreenTitle && model.screen /= ScreenHelp


panStart : { x : Float, y : Float } -> Model -> Model
panStart pos model =
    if not (panAllowed model) then
        model

    else
        { model
            | pan = Just pos
            , followSuspended = True
            , hovered = Nothing
            , camVel = { x = 0, y = 0 }
            , camera = { x = round model.camPos.x, y = round model.camPos.y }
        }


panMove : { x : Float, y : Float } -> Model -> Model
panMove pos model =
    if not (panAllowed model) then
        model

    else
        case model.pan of
            Just prev ->
                let
                    dx =
                        (pos.x - prev.x) / toFloat tileSize

                    dy =
                        (pos.y - prev.y) / toFloat tileSize

                    next =
                        { x = model.camPos.x - dx, y = model.camPos.y - dy }
                in
                { model | camPos = next, camera = { x = round next.x, y = round next.y }, pan = Just pos }

            Nothing ->
                model


panEnd : Model -> Model
panEnd model =
    if not (panAllowed model) then
        model

    else
        { model | pan = Nothing }


hoverTile : Maybe TilePos -> Model -> Model
hoverTile maybePos model =
    if not model.interactive || executing model then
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
    if model.status /= Playing || executing model then
        model

    else if world == model.ship && List.isEmpty model.queue then
        if model.armed /= Nothing then
            commitArmed model

        else
            model

    else if not model.interactive then
        model

    else if laserArmed model then
        case laserCommit model world (reachableCells model) of
            Just actions ->
                List.foldl queueAction model actions
                    |> disarm

            Nothing ->
                model

    else
        case laserCommitOrPath model world of
            Just actions ->
                if model.armed /= Nothing then
                    List.foldl queueAction model (actions ++ List.filterMap identity [ model.armed ])
                        |> disarm

                else if List.isEmpty actions && not (List.isEmpty model.queue) then
                    cycleQueueEnd model

                else
                    List.foldl queueAction model actions

            Nothing ->
                model

-- The queue-end tile cycle: moves only -> Scan -> Ping -> moves only.


cycleQueueEnd : Model -> Model
cycleQueueEnd model =
    case List.reverse model.queue of
        [] ->
            model

        last ::
            rest ->
                let
                    prefix =
                        List.reverse rest

                    free =
                        List.length model.queue < actionLimit model
                in
                case last of
                    Scan ->
                        { model | queue = prefix }
                            |> pruneFlights
                            |> addAction Ping

                    Ping ->
                        { model | queue = prefix }
                            |> pruneFlights

                    _ ->
                        if free then
                            { model | queue = prefix ++ [ last ] }
                                |> pruneFlights
                                |> addAction Scan

                        else
                            model


pruneFlights : Model -> Model
pruneFlights model =
    { model | iconFlights = pruneIconFlights model model.queue model.iconFlights }


laserCommitOrPath : Model -> Coord -> Maybe (List Action)
laserCommitOrPath model world =
    if model.armed == Nothing && isKnownMineable model world then
        laserCommit model world (reachableCells model)

    else
        pathActions model world

laserCommit : Model -> Coord -> Parents -> Maybe (List Action)
laserCommit model target parents =
    if not (isKnownMineable model target) then
        Nothing

    else
        let
            remaining =
                actionLimit model - List.length model.queue

            candidates =
                List.filterMap
                    (\d ->
                        let
                            c =
                                add target d
                        in
                        if Dict.member (key c) parents && canLaserShot model c target then
                            case pathActions model c of
                                Just actions ->
                                    Just actions

                                Nothing ->
                                    Nothing

                        else
                            Nothing
                    )
                    (laserReachOffsets (laserRange model))

            fits actions =
                List.length actions + 1 <= remaining

            best =
                candidates
                    |> List.filter fits
                    |> List.sortBy List.length
                    |> List.head
        in
        Maybe.map (\actions -> actions ++ [ Laser target ]) best


disarm : Model -> Model
disarm model =
    { model | armed = Nothing }


commitArmed : Model -> Model
commitArmed model =
    case model.armed of
        Just ability ->
            model
                |> queueAction ability
                |> disarm

        Nothing ->
            model


-- VIEW


type Msg
    = AddAction Action
    | RemoveAction
    | Submit
    | Resize Int Int
    | HoverTile (Maybe TilePos)
    | TapTile TilePos
    | AbilitySlot Int
    | KeyAction String
    | HudAction String
    | ScreenAction String
    | DialogueTap
    | ShipTap Bool
    | SeedReceived Int
    | StateLoaded String
    | LevelStateLoaded String
    | LevelFile String
    | NameText String
    | SettingsLoaded String
    | Frame Float
    | PanStart { x : Float, y : Float }
    | PanMove { x : Float, y : Float }
    | PanEnd
    | MapAction String
    | Tab String
    | SelectPart Int
    | RotatePart
    | PlacePart TilePos


panMessage : PanEvent -> Msg
panMessage ev =
    case ev.phase of
        "start" ->
            PanStart { x = ev.x, y = ev.y }

        "move" ->
            PanMove { x = ev.x, y = ev.y }

        _ ->
            PanEnd


canRefuel : Model -> Bool
canRefuel model =
    model.screen == ScreenStation && model.fuel < tankFuel model && model.parts >= refuelCost


refuel : Model -> Model
refuel model =
    if canRefuel model then
        { model | fuel = tankFuel model, parts = model.parts - refuelCost }

    else
        model


leaveStation : Model -> Model
leaveStation model =
    { model | interactive = model.screen == ScreenPlaying, hovered = Nothing, armed = Nothing }


updateScreen : String -> Model -> ( Model, Cmd Msg )
updateScreen action model =
    case action of
        "how-to-play" ->
            ( { model | screen = ScreenHelp }, Cmd.none )

        "levels" ->
            ( { model | screen = ScreenLevels }, Cmd.none )

        "level-editor" ->
            ( { model | screen = ScreenEditor, editor = openEditor model }, Cmd.none )

        _ ->
            if String.startsWith "level:" action then
                let
                    target =
                        String.dropLeft 6 action
                in
                case String.toInt target of
                    Just idx ->
                        case List.head (List.drop idx model.levels) of
                            Just lvl ->
                                ( startLevelRun lvl model, Cmd.none )

                            Nothing ->
                                ( model, Cmd.none )

                    Nothing ->
                        case findManualLevel model.levels target of
                            Just lvl ->
                                ( startLevelRun lvl model, Cmd.none )

                            Nothing ->
                                ( model, Cmd.none )

            else if String.startsWith "level-continue:" action then
                let
                    target =
                        String.dropLeft 15 action
                in
                case model.savedLevel of
                    Just saved ->
                        if saved.level == Just target then
                            let
                                resumed =
                                    restoreRun saved model
                            in
                            ( { resumed | savedLevel = Just saved }, Cmd.none )

                        else
                            ( model, Cmd.none )

                    Nothing ->
                        ( model, Cmd.none )

            else if action == "editor:export" then
                ( model, downloadLevel { name = (editorLevel model.editor).name, content = exportLevel model.editor } )

            else if action == "editor:import" then
                ( model, pickLevel () )

            else if action == "editor:name" then
                let
                    ed =
                        model.editor
                in
                ( { model | editor = { ed | editingName = True } }, editName True )

            else if String.startsWith "editor:" action then
                ( editorAction (String.dropLeft 7 action) model, Cmd.none )

            else
                updateScreenGame action model


updateScreenGame : String -> Model -> ( Model, Cmd Msg )
updateScreenGame action model =
    case action of
        "start" ->
            ( model, requestSeed () )

        "play-again" ->
            ( model, requestSeed () )

        "tutorial" ->
            let
                next =
                    { model | tutorialEnabled = not model.tutorialEnabled, settingsTouched = True }
            in
            ( next, settingsState (encodeSettings next.tutorialEnabled) )

        "back" ->
            ( { model | screen = ScreenTitle }, Cmd.none )

        "title" ->
            ( { model | screen = ScreenTitle, tutorial = Nothing }, Cmd.none )

        "resume" ->
            ( { model | menuOpen = False }, Cmd.none )

        "quit" ->
            ( { model
                | screen = ScreenTitle
                , menuOpen = False
                , mapOpen = False
                , tutorial = Nothing
                , interactive = False
                , hovered = Nothing
              }
            , Cmd.none
            )

        "continue" ->
            case model.saved of
                Just saved ->
                    let
                        resumed =
                            restoreRun saved model
                    in
                    ( { resumed | saved = Just saved }, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )

        "refuel" ->
            ( refuel model, Cmd.none )

        "upgrade:fuel-tank" ->
            ( buyUpgrade FuelTank model, Cmd.none )

        "upgrade:oxygen-tank" ->
            ( buyUpgrade OxygenTank model, Cmd.none )

        "upgrade:action-slots" ->
            ( buyUpgrade ActionSlots model, Cmd.none )

        "upgrade:scanner" ->
            ( buyUpgrade Scanner model, Cmd.none )

        "upgrade:laser" ->
            ( buyUpgrade MiningLaser model, Cmd.none )

        "undock" ->
            ( if model.screen == ScreenStation then
                let
                    path =
                        stationGlidePath model
                in
                if List.isEmpty path then
                    leaveStation { model | screen = ScreenPlaying }

                else
                    { model
                        | screen = ScreenPlaying
                        , cleared = Set.union model.cleared (Set.fromList (List.map key (stationCellsAt model.stationAnchor)))
                        , stationAnchor = Maybe.withDefault model.stationAnchor (List.reverse path |> List.head)
                        , stationHops = model.stationHops + 1
                        , glide = Just { path = path, elapsed = 0, endSteps = glideEndSteps path model.known }
                        , interactive = False
                        , hovered = Nothing
                        , armed = Nothing
                    }

              else
                model
            , Cmd.none
            )

        _ ->
            ( model, Cmd.none )


-- LEVEL EDITOR


editorAction : String -> Model -> Model
editorAction action model =
    let
        ed =
            model.editor
    in
    if action == "back" then
        { model | screen = ScreenTitle, editor = { ed | editingName = False } }

    else if action == "rotate" then
        { model | editor = { ed | rot = modBy 4 (ed.rot + 1) } }

    else if action == "cap-dec" then
        { model | editor = { ed | spawnCap = max 0 (ed.spawnCap - 1) } }

    else if action == "cap-inc" then
        { model | editor = { ed | spawnCap = min 9 (ed.spawnCap + 1) } }

    else if String.startsWith "kind:" action then
        case editorKindFromId (String.dropLeft 5 action) of
            Just kind ->
                { model | editor = { ed | armed = kind } }

            Nothing ->
                model

    else if String.startsWith "tap:" action then
        case String.split "," (String.dropLeft 4 action) of
            [ xs, ys ] ->
                case ( String.toInt xs, String.toInt ys ) of
                    ( Just x, Just y ) ->
                        { model | editor = paintEditor ed { x = x, y = y } }

                    _ ->
                        model

            _ ->
                model

    else
        model


paintEditor : EditorState -> Coord -> EditorState
paintEditor ed c =
    let
        inCells =
            Set.member (key c) ed.cells

        removeTile =
            { ed
                | cells = Set.remove (key c) ed.cells
                , tiles = Dict.remove (key c) ed.tiles
                , rots = Dict.remove (key c) ed.rots
                , start = if ed.start == Just c then Nothing else ed.start
            }

        armedTile =
            case ed.armed of
                EditDebris ->
                    Debris

                EditMineable ->
                    MineableDebris

                EditIce ->
                    Ice

                EditEnemy ->
                    Enemy

                EditSpawner ->
                    Spawner

                _ ->
                    Empty
    in
    if not inCells then
        if ed.armed == EditEmpty then
            { ed | cells = Set.insert (key c) ed.cells }

        else
            ed

    else
        case ed.armed of
            EditGrid ->
                if Set.size ed.cells <= 1 then
                    ed

                else
                    { removeTile
                        | station =
                            if ed.station == Just c then
                                Nothing

                            else if Maybe.map (\s -> onStationAt s c) ed.station == Just True then
                                Nothing

                            else
                                ed.station
                    }

            EditStart ->
                { ed
                    | start = Just c
                    , startRot = ed.rot
                    , tiles = Dict.remove (key c) ed.tiles
                }

            EditStation ->
                let
                    cells =
                        [ c
                        , { x = c.x + 1, y = c.y }
                        , { x = c.x, y = c.y + 1 }
                        , { x = c.x + 1, y = c.y + 1 }
                        ]

                    missing =
                        List.filter (\cell -> not (Set.member (key cell) ed.cells)) cells

                    clearedTiles =
                        List.foldl (\cell acc -> Dict.remove (key cell) acc) ed.tiles cells

                    oldStationCleared =
                        case ed.station of
                            Just old ->
                                List.foldl (\cell acc -> Dict.remove (key cell) acc) clearedTiles (stationCellsAt old)

                            Nothing ->
                                clearedTiles
                in
                if not (List.isEmpty missing) then
                    ed

                else
                    { ed | station = Just c, tiles = oldStationCleared }

            _ ->
                { ed
                    | tiles =
                        if armedTile == Empty then
                            Dict.remove (key c) ed.tiles

                        else
                            Dict.insert (key c) armedTile ed.tiles
                    , rots =
                        if armedTile /= Empty && rotatable armedTile then
                            Dict.insert (key c) ed.rot ed.rots

                        else
                            Dict.remove (key c) ed.rots
                    , start = if ed.start == Just c then Nothing else ed.start
                }


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    let
        ( inner, cmd ) =
            updateInner msg model

        ( next, saveCmd ) =
            persistAfter msg model inner

        redraw =
            if next.saved /= inner.saved then
                drawCmd next

            else
                Cmd.none
    in
    ( next, joinCmds cmd (joinCmds saveCmd redraw) )


joinCmds : Cmd Msg -> Cmd Msg -> Cmd Msg
joinCmds a b =
    if b == Cmd.none then
        a

    else if a == Cmd.none then
        b

    else
        Cmd.batch [ a, b ]


updateInner : Msg -> Model -> ( Model, Cmd Msg )
updateInner msg model =
    case msg of
        ScreenAction label ->
            let
                ( next, cmd ) =
                    updateScreen label model
            in
            ( next, Cmd.batch [ cmd, drawCmd next ] )

        LevelStateLoaded raw ->
            if model.screen == ScreenTitle || model.screen == ScreenLevels then
                let
                    next =
                        { model | savedLevel = decodeSave raw }
                in
                ( next, drawCmd next )

            else
                ( model, Cmd.none )

        LevelFile raw ->
            if model.screen == ScreenEditor then
                let
                    ed =
                        model.editor

                    next =
                        case decodeLevel raw of
                            Ok lvl ->
                                let
                                    restored =
                                        editorFromLevel lvl
                                in
                                { model
                                    | editor =
                                        { restored
                                            | hovered = ed.hovered
                                            , originX = ed.originX
                                            , originY = ed.originY
                                        }
                                }

                            Err err ->
                                { model | editor = { ed | importError = Just err } }
                in
                ( next, drawCmd next )

            else
                ( model, Cmd.none )

        NameText value ->
            if model.screen == ScreenEditor then
                let
                    ed =
                        model.editor

                    next =
                        { model | editor = { ed | name = value, editingName = False } }
                in
                ( next, drawCmd next )

            else
                ( model, Cmd.none )

        SeedReceived seed ->
            let
                next =
                    startRun seed model
            in
            ( next, drawCmd next )

        ShipTap hit ->
            let
                next =
                    debugShipTap hit model
            in
            ( next, drawCmd next )

        StateLoaded raw ->
            if model.screen == ScreenTitle then
                let
                    next =
                        { model | saved = decodeSave raw }
                in
                ( next, drawCmd next )

            else
                ( model, Cmd.none )

        SettingsLoaded raw ->
            if model.screen == ScreenTitle && not model.settingsTouched then
                let
                    next =
                        { model | tutorialEnabled = decodeSettings raw }
                in
                ( next, drawCmd next )

            else
                ( model, Cmd.none )

        _ ->
            if model.screen == ScreenEditor then
                updateEditor msg model

            else
                updateGame msg model


updateEditor : Msg -> Model -> ( Model, Cmd Msg )
updateEditor msg model =
    let
        ed0 =
            model.editor

        next =
            case msg of
                Resize w h ->
                    { model | viewport = { width = w, height = h } }

                TapTile pos ->
                    { model
                        | editor =
                            paintEditor model.editor (editorCoordAt model pos)
                    }

                HoverTile maybePos ->
                    { model
                        | editor =
                            { ed0 | hovered = Maybe.map (editorCoordAt model) maybePos }
                    }

                PanStart pos ->
                    { model | pan = Just pos }

                PanMove pos ->
                    case model.pan of
                        Just prev ->
                            { model
                                | editor =
                                    { ed0
                                        | originX = ed0.originX + (pos.x - prev.x) / toFloat tileSize
                                        , originY = ed0.originY + (pos.y - prev.y) / toFloat tileSize
                                    }
                                , pan = Just pos
                            }

                        Nothing ->
                            model

                PanEnd ->
                    { model | pan = Nothing }

                KeyAction label ->
                    if label == "escape" then
                        { model | screen = ScreenTitle }

                    else
                        editorKey label model

                HudAction label ->
                    if String.startsWith "editor:" label then
                        editorAction (String.dropLeft 7 label) model

                    else
                        model

                _ ->
                    model
    in
    ( next, drawCmd next )


editorCoordAt : Model -> TilePos -> Coord
editorCoordAt model pos =
    let
        ed =
            model.editor
    in
    { x = pos.col - round ed.originX
    , y = pos.row - round ed.originY
    }




editorKey : String -> Model -> Model
editorKey label model =
    if label == "rotate" then
        let
            ed =
                model.editor
        in
        { model | editor = { ed | rot = modBy 4 (ed.rot + 1) } }

    else
        editorKeyPalette label model


editorKeyPalette : String -> Model -> Model
editorKeyPalette label model =
    let
        matches =
            List.filterMap
                (\( idx, ( kind, _ ) ) ->
                    if editorPaletteKey idx == label then
                        Just kind

                    else
                        Nothing
                )
                (List.indexedMap Tuple.pair editorKinds)

        ed =
            model.editor
    in
    case List.head matches of
        Just kind ->
            { model | editor = { ed | armed = kind } }

        Nothing ->
            model


editorPaletteKey : Int -> String
editorPaletteKey idx =
    List.drop idx [ "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-" ]
        |> List.head
        |> Maybe.withDefault ""


debugTapThreshold : Int
debugTapThreshold =
    5


debugShipTap : Bool -> Model -> Model
debugShipTap hit model =
    if model.screen /= ScreenPlaying then
        model

    else if not hit then
        { model | debugTaps = 0 }

    else if model.debugTaps + 1 >= debugTapThreshold then
        { model | debug = not model.debug, debugTaps = 0 }

    else
        { model | debugTaps = model.debugTaps + 1 }


updateGame : Msg -> Model -> ( Model, Cmd Msg )
updateGame msg model =
    let
        mapMsg =
            isMapMessage msg

        mapPassThrough =
            case msg of
                Frame _ ->
                    True

                Resize _ _ ->
                    True

                PanStart _ ->
                    True

                PanMove _ ->
                    True

                PanEnd ->
                    True

                _ ->
                    False

        next =
            case msg of
                KeyAction "escape" ->
                    escapeAction model

                _ ->
                    if model.menuOpen && not mapPassThrough then
                        model

                    else if not (tutorialAllows msg model) then
                        model

                    else if model.mapOpen && not mapMsg && not mapPassThrough then
                        model

                    else
                        gameCase msg model
    in
    if isIdleFrame msg next model then
        ( next, Cmd.none )

    else
        ( tutorialAfter msg model next, drawCmd (tutorialAfter msg model next) )


escapeAction : Model -> Model
escapeAction model =
    if model.screen /= ScreenPlaying then
        model

    else if executing model then
        model

    else if model.menuOpen then
        { model | menuOpen = False }

    else if model.mapOpen then
        { model | mapOpen = False }

    else if model.dialogue /= Nothing then
        closeDialogue model

    else if tutorialCueActive model then
        model

    else
        { model | menuOpen = True, hovered = Nothing }


tutorialCueActive : Model -> Bool
tutorialCueActive model =
    case model.tutorial of
        Just state ->
            state.cue /= Nothing

        Nothing ->
            False


gameCase : Msg -> Model -> Model
gameCase msg model =
    let
        playing =
            model.screen == ScreenPlaying && model.dialogue == Nothing
    in
    case msg of
        MapAction label ->
            if label == "open" then
                if mapAllowed model then
                    { model | mapOpen = True, hovered = Nothing }

                else
                    model

            else if label == "close" then
                if model.mapOpen then
                    { model | mapOpen = False }

                else
                    model

            else
                model

        AddAction a ->
            if not playing || executing model then
                model

            else
                queueAction a model

        RemoveAction ->
            if not playing || executing model then
                model

            else
                undoAction model

        Submit ->
            if not playing || executing model then
                model

            else if model.buildMode then
                submitBuild model

            else
                beginExecution model

        Frame t ->
            stepFrame t model

        PanStart pos ->
            if model.mapOpen then
                model

            else
                panStart pos model

        PanMove pos ->
            panMove pos model

        PanEnd ->
            panEnd model

        Resize w h ->
            { model | viewport = { width = w, height = h } }

        HoverTile maybePos ->
            if playing then
                hoverTile maybePos model

            else
                model

        TapTile pos ->
            if playing then
                if model.buildMode then
                    placePart pos model

                else
                    tapTile pos model

            else
                model

        AbilitySlot slot ->
            if not playing || executing model then
                model

            else if model.buildMode then
                selectBuildPart slot model

            else if slot == 1 then
                toggleArmed Scan model

            else if slot == 2 then
                toggleArmed Ping model

            else if slot == 3 then
                toggleLaser model

            else
                model

        KeyAction label ->
            if label == "map" then
                if model.screen /= ScreenPlaying then
                    model

                else if model.mapOpen then
                    { model | mapOpen = False }

                else if mapAllowed model then
                    { model | mapOpen = True, hovered = Nothing }

                else
                    model

            else if label == "escape" then
                model

            else if model.screen /= ScreenPlaying then
                model

            else if label == "submit" then
                if model.dialogue /= Nothing then
                    advanceDialogue model

                else
                    updateGame Submit model |> Tuple.first

            else if label == "rotate" then
                updateGame RotatePart model |> Tuple.first

            else
                case String.toInt label of
                    Just slot ->
                        updateGame (AbilitySlot slot) model |> Tuple.first

                    Nothing ->
                        if label == "rotate" then
                            updateGame RotatePart model |> Tuple.first

                        else
                            model

        HudAction label ->
            if not playing then
                model

            else
                case hudMessage label of
                    Just m ->
                        updateGame m model
                            |> Tuple.first

                    Nothing ->
                        model

        Tab label ->
            if not playing then
                model

            else if label == "ship" then
                exitBuildMode model

            else if label == "build" then
                enterBuildMode model

            else
                model

        SelectPart slot ->
            if playing then
                selectBuildPart slot model

            else
                model

        RotatePart ->
            if playing then
                rotateBuildPart model

            else
                model

        PlacePart pos ->
            if playing then
                placePart pos model

            else
                model

        DialogueTap ->
            if model.screen == ScreenPlaying then
                advanceDialogue model

            else
                model

        ShipTap _ ->
            model

        ScreenAction _ ->
            model

        SeedReceived _ ->
            model

        StateLoaded _ ->
            model

        LevelStateLoaded _ ->
            model

        LevelFile _ ->
            model

        NameText _ ->
            model

        SettingsLoaded _ ->
            model


isIdleFrame : Msg -> Model -> Model -> Bool
isIdleFrame msg next before =
    case msg of
        Frame _ ->
            if next.exec /= Nothing || next.glide /= Nothing || before.exec /= Nothing || before.glide /= Nothing || not (cameraSettled next) || not (cameraSettled before) then
                False

            else if before.log /= next.log then
                False

            else if before.iconFlights /= next.iconFlights then
                False

            else if next.tutorial /= Nothing || before.tutorial /= Nothing || next.dialogue /= Nothing || before.dialogue /= Nothing then
                tutorialVisual next == tutorialVisual before && dialogueVisual next == dialogueVisual before

            else
                True

        _ ->
            False


type alias TutorialVisual =
    { step : Tutorial
    , cue : Maybe TutorialCue
    , blink : Bool
    , dialogue : Bool
    , queueShown : Bool
    , oxygenShown : Bool
    , fuelShown : Bool
    , submitShown : Bool
    , scanShown : Bool
    }


tutorialVisual : Model -> Maybe TutorialVisual
tutorialVisual model =
    Maybe.map
        (\t ->
            { step = t.step
            , cue = t.cue
            , blink = model.dialogue == Nothing && modBy 1000 (floor t.elapsed) < 500
            , dialogue = model.dialogue /= Nothing
            , queueShown = t.queueShown
            , oxygenShown = t.oxygenShown
            , fuelShown = t.fuelShown
            , submitShown = t.submitShown
            , scanShown = t.scanShown
            }
        )
        model.tutorial


dialogueVisual : Model -> Maybe ( Int, Bool, Bool )
dialogueVisual model =
    Maybe.map
        (\d -> ( revealedCount d, dialogueComplete d, modBy 800 (floor d.elapsed) < 400 ))
        model.dialogue


hudMessage : String -> Maybe Msg
hudMessage label =
    case label of
        "Undo" ->
            Just RemoveAction

        "Submit" ->
            Just Submit

        "rotate" ->
            Just RotatePart

        _ ->
            if String.startsWith "tab:" label then
                Just (Tab (String.dropLeft 4 label))

            else
                case String.toInt label of
                    Just slot ->
                        Just (AbilitySlot slot)

                    Nothing ->
                        if String.startsWith "part:" label then
                            partKindFromId (String.dropLeft 5 label)
                                |> Maybe.map (partKindKey >> SelectPart)

                        else
                            Nothing

canBuild : Model -> Bool
canBuild model =
    model.screen == ScreenPlaying
        && model.dialogue == Nothing
        && model.tutorial == Nothing
        && model.queue == []
        && not (executing model)
        && not model.buildMode


enterBuildMode : Model -> Model
enterBuildMode model =
    if canBuild model then
        { model | buildMode = True, armed = Nothing, hovered = Nothing }

    else
        model

exitBuildMode : Model -> Model
exitBuildMode model =
    if model.buildMode then
        { model
            | buildMode = False
            , armedPart = Nothing
            , hovered = Nothing
            , interactive = model.status == Playing && model.screen == ScreenPlaying
        }

    else
        model

selectBuildPart : Int -> Model -> Model
selectBuildPart slot model =
    if not model.buildMode then
        model

    else
        case partKindAt slot of
            Just kind ->
                if partEnabled kind model then
                    { model | armedPart = Just kind }

                else
                    model

            Nothing ->
                model


rotateBuildPart : Model -> Model
rotateBuildPart model =
    if model.buildMode then
        { model | buildRot = modBy 4 (model.buildRot + 1) }

    else
        model

partEnabled : PartKind -> Model -> Bool
partEnabled kind model =
    model.screen == ScreenPlaying
        && model.dialogue == Nothing
        && model.tutorial == Nothing
        && model.placedThisTurn < actionLimit model
        && model.parts >= partPrice kind

placePart : TilePos -> Model -> Model
placePart pos model =
    let
        c =
            viewportToWorld model pos
    in
    if not model.buildMode then
        model

    else
        case model.armedPart of
            Nothing ->
                model

            Just kind ->
                if canPlaceAt model kind c then
                    { model
                        | placed = Dict.insert (key c) { kind = kind, rot = model.buildRot } model.placed
                        , parts = model.parts - partPrice kind
                        , placedThisTurn = model.placedThisTurn + 1
                    }

                else
                    model


canPlaceAt : Model -> PartKind -> Coord -> Bool
canPlaceAt model kind c =
    partEnabled kind model
        && Set.member (key c) model.known
        && not (onStationAt model.stationAnchor c)
        && c /= model.ship
        && not (Dict.member (key c) model.placed)
        && (Dict.isEmpty model.placed || portsConnect model kind model.buildRot c)


-- Every already placed orthogonal neighbour of c must share a connection
-- port with the new part at the build rotation: the new part has a port on
-- the side facing the neighbour and the neighbour has a port facing back.
portsConnect : Model -> PartKind -> Int -> Coord -> Bool
portsConnect model kind rot c =
    let
        seams =
            List.filterMap
                (\d ->
                    Dict.get (key (add c d)) model.placed
                        |> Maybe.map (\part -> ( d, part ))
                )
                cardinalDeltas
    in
    not (List.isEmpty seams)
        && List.all
            (\(d, part) -> portOn kind rot d && portOn part.kind part.rot { x = -d.x, y = -d.y })
            seams


toggleArmed : Action -> Model -> Model
toggleArmed ability model =
    if model.armed == Just ability then
        { model | armed = Nothing }

    else if List.length model.queue >= actionLimit model then
        model

    else if oneSlotLeft model then
        queueAction ability model |> disarm

    else
        { model | armed = Just ability, interactive = True }


toggleLaser : Model -> Model
toggleLaser model =
    if laserArmed model then
        { model | armed = Nothing }

    else if List.length model.queue >= actionLimit model then
        model

    else if oneSlotLeft model then
        case lastSlotLaserTarget model of
            Just target ->
                queueAction (Laser target) model |> disarm

            Nothing ->
                { model | armed = Just (Laser model.ship), interactive = True }

    else
        { model | armed = Just (Laser model.ship), interactive = True }


oneSlotLeft : Model -> Bool
oneSlotLeft model =
    model.tutorial == Nothing && List.length model.queue == actionLimit model - 1


lastSlotLaserTarget : Model -> Maybe Coord
lastSlotLaserTarget model =
    let
        origin =
            queueOrigin model

        mineableAt c =
            if isKnownMineable model c && canLaserShot model origin c then
                Just c

            else
                Nothing
    in
    List.filterMap (mineableAt << add origin) (laserReachOffsets (laserRange model))
        |> List.head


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


resourceName : Yield -> String
resourceName yield =
    case yield of
        YieldPart ->
            "part"

        YieldOxygen ->
            "oxygen"

        YieldFuel ->
            "fuel"

        YieldNothing ->
            "nothing"


outcomeGains : MinedYield -> List GainView
outcomeGains outcome =
    List.filterMap identity
        [ if outcome.part > 0 then
            Just { resource = "part", amount = outcome.part }

          else
            Nothing
        , if outcome.oxygen > 0 then
            Just { resource = "oxygen", amount = outcome.oxygen }

          else
            Nothing
        , if outcome.fuel > 0 then
            Just { resource = "fuel", amount = outcome.fuel }

          else
            Nothing
        ]


tileCode : Tile -> String
tileCode tile =
    case tile of
        Empty ->
            "1"

        Debris ->
            "2"

        MineableDebris ->
            "6"

        Ice ->
            "7"

        Enemy ->
            "3"

        Station ->
            "5"

        Spawner ->
            "4"

        FreighterPart _ ->
            "8"


tileCodeAt : Model -> Int -> Int -> Int -> Int -> String
tileCodeAt model cols rows col row =
    let
        ( cx, cy ) =
            cameraFloat model
    in
    cellCode model { x = round cx + col - (cols // 2), y = round cy + row - (rows // 2) }


cellCode : Model -> Coord -> String
cellCode model c =
    let
        variant =
            String.fromInt (rockVariant c)
    in
    if outOfGridBlocked model c then
        "9" ++ variant

    else if not (Set.member (key c) model.known) then
        "0" ++ variant

    else
        cellCodeKnown model c


cellCodeKnown : Model -> Coord -> String
cellCodeKnown model c =
    let
        variant =
            String.fromInt (rockVariant c)

        anchor =
            stationVisualAnchor model
    in
    if onStationAt anchor c then
        "5" ++ String.fromInt (stationQuadrant anchor c)

    else
        let
            tile =
                tileInModelAt model c

            manualRot =
                case model.level of
                    Just lvl ->
                        let
                            code =
                                manualCellCode lvl c
                        in
                        if rotatable tile && String.length code == 2 then
                            Just (rotIndex (String.slice 1 2 code))

                        else
                            Nothing

                    Nothing ->
                        Nothing

            second =
                case manualRot of
                    Just r ->
                        rotLetter r

                    Nothing ->
                        case tile of
                            FreighterPart kind ->
                                let
                                    rot =
                                        model.placed
                                            |> Dict.get (key c)
                                            |> Maybe.map .rot
                                            |> Maybe.withDefault 0
                                in
                                partTileDigit rot kind

                            Spawner ->
                                String.fromInt (Dict.get (key c) model.spawned |> Maybe.withDefault 0)

                            _ ->
                                if isMineableTile tile then
                                    String.fromInt (remainingCycles model.seed model.mined c tile)

                                else
                                    variant
        in
        tileCode tile ++ second


stationQuadrant : Coord -> Coord -> Int
stationQuadrant anchor c =
    let
        bx =
            modBy 2 (c.x - anchor.x)

        by =
            modBy 2 (c.y - anchor.y)
    in
    bx + by * 2


tileString : Model -> Int -> Int -> String
tileString model cols rows =
    List.concatMap
        (\row -> List.map (\col -> tileCodeAt model cols rows col row) (List.range 0 (cols - 1)))
        (List.range 0 (rows - 1))
    |> String.concat


mapCellsString : Model -> Int -> Int -> Int -> Int -> String
mapCellsString model originX originY cCols rRows =
    List.concatMap
        (\row -> List.map (\col -> cellCode model { x = originX + col, y = originY + row }) (List.range 0 (cCols - 1)))
        (List.range 0 (rRows - 1))
    |> String.concat


knownBounds : Model -> Bounds
knownBounds model =
    let
        coords =
            Set.toList model.known

        xs =
            List.map Tuple.first coords

        ys =
            List.map Tuple.second coords

        baseX =
            model.ship.x

        baseY =
            model.ship.y

        minX =
            Maybe.withDefault baseX (List.minimum xs)

        maxX =
            Maybe.withDefault baseX (List.maximum xs)

        minY =
            Maybe.withDefault baseY (List.minimum ys)

        maxY =
            Maybe.withDefault baseY (List.maximum ys)
    in
    { minX = min minX baseX
    , maxX = max maxX baseX
    , minY = min minY baseY
    , maxY = max maxY baseY
    }


minimapView : Model -> Int -> Int -> MinimapView
minimapView model cols rows =
    let
        ( camX, camY ) =
            cameraFloat model

        centreX =
            round camX

        centreY =
            round camY

        half =
            minimapCells // 2

        originX =
            centreX - half

        originY =
            centreY - half

        size =
            minimapCells + 2

        worldW =
            cols * tileSize

        clampCell v =
            clamp 0 (minimapCells - 1) v
    in
    { x = max 0 (worldW - minimapMargin - size)
    , y = minimapMargin
    , w = size
    , h = size
    , cols = minimapCells
    , rows = minimapCells
    , cell = 1
    , tiles = mapCellsString model originX originY minimapCells minimapCells
    , shipCol = clampCell (model.ship.x - originX)
    , shipRow = clampCell (model.ship.y - originY)
    , shipHeading = headingName model.heading
    , viewCol = (centreX - cols // 2) - originX
    , viewRow = (centreY - rows // 2) - originY
    , viewCols = cols
    , viewRows = rows
    }


mapView : Model -> Int -> Int -> MapView
mapView model cols rows =
    let
        bounds =
            knownBounds model

        bboxCols =
            bounds.maxX - bounds.minX + 3

        bboxRows =
            bounds.maxY - bounds.minY + 3

        worldW =
            cols * tileSize

        worldH =
            rows * tileSize

        availW =
            max 1 (worldW - 2 * mapMargin)

        availH =
            max 1 (worldH - 2 * mapMargin)

        fits c =
            bboxCols * c <= availW && bboxRows * c <= availH

        cell =
            case List.filter fits [ 4, 3, 2, 1 ] of
                first :: _ ->
                    first

                [] ->
                    1

        clipped =
            not (fits 1)

        ( mapCols, mapRows ) =
            if clipped then
                ( max 1 (min bboxCols availW), max 1 (min bboxRows availH) )

            else
                ( bboxCols, bboxRows )

        originX =
            if clipped then
                model.ship.x - mapCols // 2

            else
                bounds.minX - 1

        originY =
            if clipped then
                model.ship.y - mapRows // 2

            else
                bounds.minY - 1

        gridW =
            mapCols * cell

        gridH =
            mapRows * cell

        tall =
            hudHeight model.viewport >= 64

        pad =
            4

        title =
            "MAP"

        titleW =
            textW title

        closeLabel =
            "CLOSE"

        closeW =
            max 24 (textW closeLabel + 8)

        closeH =
            if tall then
                24

            else
                12

        innerW =
            max gridW (max titleW closeW)

        panelW =
            innerW + pad * 2

        panelH =
            pad + 7 + 6 + gridH + 6 + closeH + pad

        x =
            max 0 ((worldW - panelW) // 2)

        y =
            max 0 ((worldH - panelH) // 2)

        gridX =
            x + pad + (innerW - gridW) // 2

        gridY =
            y + pad + 7 + 6

        closeX =
            x + pad + (innerW - closeW) // 2

        closeY =
            gridY + gridH + 6
    in
    { x = x
    , y = y
    , w = panelW
    , h = panelH
    , cols = mapCols
    , rows = mapRows
    , cell = cell
    , gridX = gridX
    , gridY = gridY
    , originX = originX
    , originY = originY
    , tiles = mapCellsString model originX originY mapCols mapRows
    , shipCol = model.ship.x - originX
    , shipRow = model.ship.y - originY
    , shipHeading = headingName model.heading
    , titleX = x + pad + (innerW - titleW) // 2
    , titleY = y + pad
    , close = { id = "close", label = closeLabel, enabled = True, x = closeX, y = closeY, w = closeW, h = closeH, price = Nothing }
    }


mapAllowed : Model -> Bool
mapAllowed model =
    model.screen == ScreenPlaying && model.dialogue == Nothing && not (executing model) && not model.menuOpen


-- STATION EDGE ARROW


stationArrowSize : Int
stationArrowSize =
    7


stationArrowAt : Model -> Int -> Int -> ( Float, Float ) -> Maybe StationArrow
stationArrowAt model cols rows ( camX, camY ) =
    let
        anchor =
            stationVisualAnchor model

        cells =
            stationCellsAt anchor

        inGrid c =
            let
                vp =
                    worldToViewport model c
            in
            vp.col >= 0 && vp.col < cols && vp.row >= 0 && vp.row < rows

        known =
            List.any (\c -> Set.member (key c) model.known) cells

        visible =
            List.any inGrid cells

        worldDrawn =
            model.screen /= ScreenTitle && model.screen /= ScreenHelp

        mapShown =
            model.mapOpen && mapAllowed model
    in
    if not worldDrawn || mapShown || not known || visible then
        Nothing

    else
        let
            worldW =
                cols * tileSize

            worldH =
                rows * tileSize

            centreX =
                (toFloat anchor.x - toFloat (round camX) + toFloat (cols // 2) + 0.5) * toFloat tileSize

            centreY =
                (toFloat anchor.y - toFloat (round camY) + toFloat (rows // 2) + 0.5) * toFloat tileSize

            dx =
                centreX - toFloat worldW / 2

            dy =
                centreY - toFloat worldH / 2

            half =
                stationArrowSize // 2

            clampX v =
                clamp 1 (worldW - stationArrowSize - 1) v

            clampY v =
                clamp 1 (worldH - stationArrowSize - 1) v

            alongX =
                round centreX - half

            alongY =
                round centreY - half
        in
        if abs dx >= abs dy then
            if dx < 0 then
                Just { side = "left", x = 1, y = clampY alongY }

            else
                Just { side = "right", x = worldW - stationArrowSize - 1, y = clampY alongY }

        else if dy < 0 then
            Just { side = "top", x = clampX alongX, y = 1 }

        else
            Just { side = "bottom", x = clampX alongX, y = worldH - stationArrowSize - 1 }


rockVariant : Coord -> Int
rockVariant c =
    modBy 3 (c.x * 7 + c.y * 13)


reachableBorders : Model -> Parents -> List BorderView
reachableBorders model parents =
    bordersForCells
        model
        (fillHoles (outlineCells model parents))


-- The outline is the outer face of the region: every non-region tile enclosed
-- by it lies inside the surface, so it joins the boundary set and gets no
-- inner contour of its own.
fillHoles : Set ( Int, Int ) -> Set ( Int, Int )
fillHoles cells =
    if Set.isEmpty cells then
        cells

    else
        let
            list =
                Set.toList cells

            xs =
                List.map Tuple.first list

            ys =
                List.map Tuple.second list

            minX =
                Maybe.withDefault 0 (List.minimum xs) - 1

            maxX =
                Maybe.withDefault 0 (List.maximum xs) + 1

            minY =
                Maybe.withDefault 0 (List.minimum ys) - 1

            maxY =
                Maybe.withDefault 0 (List.maximum ys) + 1

            box =
                Set.fromList
                    (List.concatMap
                        (\y -> List.map (\x -> ( x, y )) (List.range minX maxX))
                        (List.range minY maxY)
                    )

            onEdge p =
                Tuple.first p == minX || Tuple.first p == maxX || Tuple.second p == minY || Tuple.second p == maxY

            open p =
                Set.member p box && not (Set.member p cells)

            seeds =
                Set.filter (\p -> onEdge p && open p) box

            flood frontier seen =
                if Set.isEmpty frontier then
                    seen

                else
                    let
                        next =
                            List.concatMap
                                (\p -> List.map (\d -> ( Tuple.first p + d.x, Tuple.second p + d.y )) cardinalDeltas)
                                (Set.toList frontier)
                                |> Set.fromList
                                |> Set.filter open
                                |> (\s -> Set.diff s seen)
                    in
                    flood next (Set.union seen next)

            exterior =
                flood seeds seeds

            holes =
                Set.diff (Set.diff box exterior) cells
        in
        Set.union cells holes


outlineCells : Model -> Parents -> Set ( Int, Int )
outlineCells model parents =
    let
        reachable =
            Set.fromList (Dict.keys parents)

        ring =
            List.concatMap (\k -> List.map (\d -> key (add (unkey k) d)) cardinalDeltas) (Set.toList reachable)
                |> Set.fromList
                |> (\s -> Set.diff s reachable)

        clickable =
            Set.filter (\k -> isKnownMineable model (unkey k) && laserCommit model (unkey k) parents /= Nothing) ring
    in
    Set.union reachable clickable


bordersForCells : Model -> Set ( Int, Int ) -> List BorderView
bordersForCells model cells =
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
                    if Set.member (key n) cells then
                        Nothing

                    else
                        Just { col = vp.col, row = vp.row, side = side }
                )
                sides
        )
        (Set.toList cells)


hoverCommitActions : Model -> Coord -> Parents -> Maybe (List Action)
hoverCommitActions model target parents =
    case model.armed of
        Just (Laser _) ->
            if isKnownMineable model target then
                laserCommit model target parents

            else
                Nothing

        Just _ ->
            pathActions model target

        Nothing ->
            if isKnownMineable model target then
                laserCommit model target parents

            else
                pathActions model target


drawView : Model -> DrawView
drawView model =
        let
            ( cols, rows ) =
                gridSize model.viewport

            ( camX, camY ) =
                cameraFloat model

            ( shipTileX, shipTileY ) =
                shipTileFloat model

            shipScreenX =
                (shipTileX - camX + toFloat (cols // 2)) * toFloat tileSize

            shipScreenY =
                (shipTileY - camY + toFloat (rows // 2)) * toFloat tileSize

            execInfo =
                model.exec

            phaseProgressValue =
                case execInfo of
                    Just exec ->
                        phaseProgress exec

                    Nothing ->
                        0

            cue =
                case execInfo of
                    Just exec ->
                        let
                            tileScreen : Coord -> ( Float, Float )
                            tileScreen target =
                                ( (toFloat target.x - camX + toFloat (cols // 2)) * toFloat tileSize
                                , (toFloat target.y - camY + toFloat (rows // 2)) * toFloat tileSize
                                )
                        in
                        case exec.phase of
                            Just (BumpPhase target) ->
                                let
                                    ( px, py ) =
                                        tileScreen target
                                in
                                Just
                                    { kind = "bump"
                                    , resource = ""
                                    , amount = 0
                                    , gains = []
                                    , progress = phaseProgressValue
                                    , x = px
                                    , y = py
                                    }

                            Just (StallPhase _) ->
                                Just
                                    { kind = "stall"
                                    , resource = ""
                                    , amount = 0
                                    , gains = []
                                    , progress = phaseProgressValue
                                    , x = shipScreenX
                                    , y = shipScreenY
                                    }

                            Just ScanPhase ->
                                Just
                                    { kind = "scan"
                                    , resource = ""
                                    , amount = 0
                                    , gains = []
                                    , progress = phaseProgressValue
                                    , x = shipScreenX
                                    , y = shipScreenY
                                    }

                            Just (PingPhase reading tilt) ->
                                Just
                                    { kind = "ping"
                                    , resource = reading ++ ":" ++ tilt
                                    , amount = 0
                                    , gains = []
                                    , progress = clamp 0 1 (exec.elapsed / pingDuration)
                                    , x = shipScreenX
                                    , y = shipScreenY
                                    }

                            Just (LaserPhase target outcome) ->
                                let
                                    ( px, py ) =
                                        tileScreen target
                                in
                                Just
                                    { kind = "laser"
                                    , resource = ""
                                    , amount = 0
                                    , gains = outcomeGains outcome
                                    , progress = phaseProgressValue
                                    , x = px
                                    , y = py
                                    }

                            Just TickPhase ->
                                Just
                                    { kind = "tick"
                                    , resource = ""
                                    , amount = 0
                                    , gains = []
                                    , progress = phaseProgressValue
                                    , x = 0
                                    , y = 0
                                    }

                            _ ->
                                Nothing

                    Nothing ->
                        Nothing

            activeSlot =
                case execInfo of
                    Just exec ->
                        case exec.current of
                            Just _ ->
                                Just 0

                            Nothing ->
                                Nothing

                    Nothing ->
                        Nothing

            displayQueue =
                case execInfo of
                    Just exec ->
                        List.map actionLabel (List.filterMap identity [ exec.current ] ++ exec.remaining)

                    Nothing ->
                        List.map actionLabel model.queue

            laserOutcome =
                case Maybe.andThen .phase execInfo of
                    Just (LaserPhase _ outcome) ->
                        Just outcome

                    _ ->
                        Nothing

            yieldsInto field =
                case laserOutcome of
                    Just outcome ->
                        field outcome > 0

                    Nothing ->
                        False

            tickFlash =
                case Maybe.andThen .phase execInfo of
                    Just TickPhase ->
                        True

                    _ ->
                        False

            fuelFlash =
                yieldsInto .fuel

            oxygenFlash =
                yieldsInto .oxygen || tickFlash

            parents =
                if interactiveNow then
                    reachableCells model

                else
                    Dict.empty

            hoveredPath =
                if interactiveNow then
                    case model.hovered of
                        Just target ->
                            case hoverCommitActions model target parents of
                                Just actions ->
                                    let
                                        advance action ( m, acc ) =
                                            let
                                                next =
                                                    previewStep action m
                                            in
                                            if next.ship == m.ship then
                                                ( next, acc )

                                            else
                                                ( next, next.ship :: acc )

                                        ( _, rev ) =
                                            List.foldl advance ( { model | ship = queueOrigin model }, [] ) actions
                                    in
                                    List.reverse rev

                                Nothing ->
                                    []

                        Nothing ->
                            []

                else
                    []

            queueCells =
                queuePositions model

            dirName action =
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
                        ""

                    Ping ->
                        ""

                    Laser _ ->
                        ""

            scanMarks : List ( Coord, String, Bool )
            scanMarks =
                let
                    collect action ( m, acc ) =
                        let
                            nextModel =
                                previewStep action m
                        in
                        case action of
                            Scan ->
                                ( nextModel, ( nextModel.ship, "scan", True ) :: acc )

                            Ping ->
                                ( nextModel, ( nextModel.ship, "ping", True ) :: acc )

                            Laser target ->
                                ( nextModel, ( target, "laser", True ) :: acc )

                            _ ->
                                ( nextModel, acc )

                    ( _, committed ) =
                        List.foldl collect ( model, [] ) model.queue

                    hoverMark =
                        case ( model.armed, model.hovered ) of
                            ( Just a, Just target ) ->
                                case a of
                                    Laser _ ->
                                        if isKnownMineable model target && laserCommit model target parents /= Nothing then
                                            [ ( target, "laser", False ) ]

                                        else
                                            []

                                    _ ->
                                        [ ( target, markKind a, False ) ]

                            _ ->
                                []

                    markKind a =
                        case a of
                            Scan ->
                                "scan"

                            Ping ->
                                "ping"

                            Laser _ ->
                                "laser"

                            _ ->
                                "scan"
                in
                List.reverse committed ++ hoverMark

            marks =
                List.map
                    (\( coord, kind, bright ) ->
                        let
                            vp =
                                worldToViewport model coord
                        in
                        { col = vp.col, row = vp.row, kind = kind, bright = bright }
                    )
                    scanMarks

            arrowsFrom origin coords =
                let
                    go from remaining acc =
                        case remaining of
                            [] ->
                                List.reverse acc

                            c :: rest ->
                                case movesBetween from c of
                                    Just a ->
                                        let
                                            vp =
                                                worldToViewport model c
                                        in
                                        go c rest ({ col = vp.col, row = vp.row, dir = dirName a } :: acc)

                                    Nothing ->
                                        go from rest acc
                in
                go origin coords []

            playing =
                model.status == Playing && model.screen == ScreenPlaying

            interactiveNow =
                model.interactive && model.dialogue == Nothing && not model.buildMode

            canAdd =
                playing && not (executing model) && List.length model.queue < actionLimit model

            slotEnabled =
                canAdd
                    && (model.tutorial == Nothing
                            || (tutorialCueIdle model && (tutorialStepIs TutorialLaserSlot model || tutorialStepIs TutorialLaserTarget model || tutorialStepIs TutorialSalvageLaserSlot model || tutorialStepIs TutorialSalvageTarget model || tutorialStepIs TutorialScanSlot model || tutorialStepIs TutorialScanTarget model))
                       )

            statusLabel =
                case model.status of
                    Playing ->
                        ""

                    Lost ->
                        "GAME OVER"

            resultTitle =
                "GAME OVER"

            hud =
                { fuel = model.fuel
                , maxFuel = tankFuel model
                , oxygen = model.oxygen
                , maxOxygen = tankOxygen model
                , parts = model.parts
                , turn = model.turn
                , status = statusLabel
                , queue = displayQueue
                , maxActions = actionLimit model
                , abilities = abilitySlots model slotEnabled
                , undoEnabled = playing && not (executing model) && not (List.isEmpty model.queue) && model.tutorial == Nothing
                , submitEnabled = playing && not (executing model) && (model.buildMode || model.tutorial == Nothing || submitReady model)
                , activeSlot = activeSlot
                , fuelFlash = fuelFlash
                , oxygenFlash = oxygenFlash
                , flashProgress = phaseProgressValue
                , buildMode = model.buildMode
                , buildParts = buildPartViews model
                , placed = model.placedThisTurn
                , rot = model.buildRot
                }

            dialogue =
                Maybe.map
                    (\d ->
                        { text = currentLine d
                        , revealed = revealedCount d
                        , complete = dialogueComplete d
                        , promptOn = modBy 800 (floor d.elapsed) < 400
                        , line = d.line
                        , total = List.length d.lines
                        }
                    )
                    model.dialogue

            screen =
                if model.screen == ScreenPlaying && model.menuOpen then
                    Just
                        { kind = "menu"
                        , resource = ""
                        , title = "MENU"
                        , lines = []
                        , turns = 0
                        , buttons =
                            [ { id = "resume", label = "RESUME", enabled = True }
                            , { id = "quit", label = "QUIT TO TITLE", enabled = True }
                            ]
                        , rows = []
                        , layout = Nothing
                        }

                else
                    case model.screen of
                    ScreenTitle ->
                        Just
                            { kind = "title"
                            , resource = ""
                            , title = "SPACE-A"
                            , lines = []
                            , turns = 0
                            , buttons =
                                [ { id = "start", label = "Start", enabled = True } ]
                                    ++ (case model.saved of
                                            Just _ ->
                                                [ { id = "continue", label = "Continue", enabled = True } ]

                                            Nothing ->
                                                []
                                       )
                                    ++ [ { id = "how-to-play", label = "How to play", enabled = True }
                                       , { id = "levels", label = "Levels", enabled = True }
                                       , { id = "level-editor", label = "Level editor", enabled = True }
                                       , { id = "tutorial", label = tutorialToggleLabel model, enabled = True }
                                       ]
                            , rows = []
                            , layout = Nothing
                            }

                    ScreenHelp ->
                        Just
                            { kind = "help"
                            , resource = ""
                            , title = "HOW TO PLAY"
                            , lines =
                                [ "DOCK AT THE STATION TO REFUEL"
                                , "OXYGEN DRAINS EVERY TURN"
                                , "FUEL DRAINS EVERY MOVE"
                                , ""
                                , "MINE ICE WITH LASER"
                                , "FOR OXYGEN OR FUEL."
                                , "MINE DEBRIS FOR"
                                , "SCRAP."
                                , "OXYGEN IS FREE. FUEL"
                                , "COSTS 3 SCRAP."
                                , "SPEND SCRAP ON UPGRADES"
                                , "AT THE STATION."
                                , ""
                                , "TAP TILES TO BUILD"
                                , "A PATH."
                                , "1-4 USE ABILITIES."
                                , "SPACE OR SUBMIT ENDS"
                                , "THE TURN."
                                , ""
                                , "THE HUD TABS SWITCH"
                                , "BETWEEN SHIP VIEW AND"
                                , "BUILD VIEW."
                                ]
                            , turns = 0
                            , buttons = [ { id = "back", label = "Back", enabled = True } ]
                            , rows = []
                            , layout = Nothing
                            }

                    ScreenLevels ->
                        Just
                            { kind = "levels"
                            , resource = ""
                            , title = "LEVELS"
                            , lines =
                                if List.isEmpty model.levels then
                                    [ "NO LEVELS" ]

                                else
                                    []
                            , turns = 0
                            , buttons =
                                List.concatMap
                                    (\lvl ->
                                        let
                                            compiled =
                                                findManualLevel model.levels lvl.name
                                                    |> Maybe.map .name
                                                    |> Maybe.withDefault lvl.name

                                            savedHere =
                                                model.savedLevel /= Nothing && Maybe.map .level model.savedLevel == Just (Just compiled)
                                        in
                                        if savedHere then
                                            [ { id = "level:" ++ compiled, label = lvl.name ++ " START", enabled = True }
                                            , { id = "level-continue:" ++ compiled, label = lvl.name ++ " CONTINUE", enabled = True }
                                            ]

                                        else
                                            [ { id = "level:" ++ compiled, label = lvl.name, enabled = True } ]
                                    )
                                    model.levels
                                    ++ [ { id = "back", label = "Back", enabled = True } ]
                            , rows = []
                            , layout = Nothing
                            }

                    ScreenEditor ->
                        Nothing

                    ScreenStation ->
                        let
                            upgradeRows =
                                stationViews model

                            footer =
                                [ { id = "refuel", label = "Refuel", enabled = canRefuel model }
                                , { id = "undock", label = "Undock", enabled = True }
                                ]

                            layout =
                                stationLayout
                                    (cols * tileSize)
                                    (rows * tileSize + hudHeight model.viewport)
                                    (hudHeight model.viewport >= 64)
                                    "STATION"
                                    model.parts
                                    model.fuel
                                    model.oxygen
                                    (actionLimit model)
                                    upgradeRows
                                    footer
                        in
                        Just
                            { kind = "station"
                            , resource = ""
                            , title = "STATION"
                            , lines = []
                            , turns = model.turn
                            , buttons = footer
                            , rows = upgradeRows
                            , layout = Just layout
                            }

                    ScreenResult ->
                        Just
                            { kind = "result"
                            , resource = ""
                            , title = resultTitle
                            , lines =
                                [ "TURNS TAKEN " ++ String.fromInt model.turn
                                , "SCRAP " ++ String.fromInt model.parts
                                ]
                            , turns = model.turn
                            , buttons =
                                [ { id = "play-again", label = "Play again", enabled = True }
                                , { id = "title", label = "Title", enabled = True }
                                ]
                            , rows = []
                            , layout = Nothing
                            }

                    ScreenPlaying ->
                        Nothing

            tutorial =
                case model.tutorial of
                    Just state ->
                        if model.dialogue /= Nothing || model.screen /= ScreenPlaying || executing model || state.cue /= Nothing then
                            Nothing

                        else
                            let
                                eligible =
                                    if state.step == TutorialPath || state.step == TutorialSalvagePath then
                                        case tutorialNextTile model of
                                            Just next ->
                                                [ worldToViewport model next ]

                                            Nothing ->
                                                []

                                    else if state.step == TutorialLaserSlot || state.step == TutorialLaserTarget then
                                        [ worldToViewport model ringMineableCell ]

                                    else if state.step == TutorialSalvageLaserSlot || state.step == TutorialSalvageTarget then
                                        [ worldToViewport model ringIceCell ]

                                    else if state.step == TutorialScanTarget && model.armed == Just Scan then
                                        Dict.keys parents
                                            |> List.filter (\( x, y ) -> scanTargetFits model (unkey ( x, y )))
                                            |> List.map (worldToViewport model << unkey)

                                    else
                                        []
                            in
                            Just
                                { step = tutorialStepName state.step
                                , blinkOn = modBy 1000 (floor state.elapsed) < 500
                                , tiles = eligible
                                }

                    Nothing ->
                        Nothing

            cockpit =
                case model.tutorial of
                    Just state ->
                        if model.screen /= ScreenPlaying then
                            { fullCockpit | buildTabEnabled = canBuild model }

                        else
                            let
                                staged =
                                    tutorialCockpit state
                            in
                            { staged | buildTabEnabled = False }

                    Nothing ->
                        { fullCockpit | buildTabEnabled = canBuild model }

            debug =
                if model.debug && (model.screen == ScreenPlaying || model.screen == ScreenResult) then
                    Just { seed = model.seed, x = model.ship.x, y = model.ship.y }

                else
                    Nothing

            activeScreen =
                case model.screen of
                    ScreenTitle ->
                        True

                    ScreenHelp ->
                        True

                    ScreenLevels ->
                        True

                    ScreenEditor ->
                        False

                    _ ->
                        False

            world =
                { width = cols * tileSize
                , height = rows * tileSize + hudHeight model.viewport
                , tileSize = tileSize
                , camFracX =
                    if model.screen == ScreenEditor then
                        0

                    else
                        camX - toFloat (round camX)
                , camFracY =
                    if model.screen == ScreenEditor then
                        0

                    else
                        camY - toFloat (round camY)
                , tiles =
                    if activeScreen then
                        ""

                    else if model.screen == ScreenEditor then
                        editorTileString model cols rows

                    else
                        tileString model cols rows
                }

            minimap =
                if activeScreen || model.screen == ScreenEditor then
                    Nothing

                else
                    Just (minimapView model cols rows)

            map =
                if model.mapOpen && mapAllowed model && model.screen /= ScreenEditor then
                    Just (mapView model cols rows)

                else
                    Nothing

            frameView =
                { logicalWidth = logicalWidth model.viewport
                , logicalHeight = logicalHeight model.viewport
                , scale = pixelScale model.viewport
                , hudHeight = hudHeight model.viewport
                , hud = hud
                , dialogue = dialogue
                , marks = marks
                , minimap = minimap
                , map = map
                , screen = screen
                , interactive = interactiveNow
                , borders =
                    if interactiveNow then
                        reachableBorders model parents

                    else
                        []
                , queuePath =
                    if interactiveNow then
                        arrowsFrom model.ship queueCells

                    else
                        []
                , hoverPath =
                    if interactiveNow then
                        arrowsFrom (queueOrigin model) hoveredPath

                    else
                        []
                , target =
                    if interactiveNow then
                        Maybe.map (worldToViewport model) model.hovered

                    else
                        Nothing
                , debug = debug
                , shipX = shipScreenX
                , shipY = shipScreenY
                , shipHeading = headingName model.heading
                , thrusting =
                    case execInfo of
                        Just exec ->
                            case exec.phase of
                                Just (MovePhase _ _) ->
                                    True

                                Just (BumpPhase _) ->
                                    True

                                Just (StallPhase _) ->
                                    True

                                _ ->
                                    False

                        Nothing ->
                            False
                , cue = cue
                , log =
                    List.filterMap
                        (\entry ->
                            if entry.age >= logFlyDuration then
                                Just
                                    { resource = resourceName entry.resource
                                    , amount = entry.amount
                                    , alpha = clamp 0 1 ((logDuration - (entry.age - logFlyDuration)) / logFade)
                                    }

                            else
                                Nothing
                        )
                        model.log
                , logFlights =
                    List.filterMap
                        (\entry ->
                            if entry.age < logFlyDuration then
                                let
                                    px =
                                        (toFloat entry.target.x - camX + toFloat (cols // 2)) * toFloat tileSize + toFloat tileSize / 2

                                    py =
                                        (toFloat entry.target.y - camY + toFloat (rows // 2)) * toFloat tileSize + toFloat tileSize / 2
                                in
                                Just
                                    { resource = resourceName entry.resource
                                    , amount = entry.amount
                                    , progress = clamp 0 1 (entry.age / logFlyDuration)
                                    , x = px
                                    , y = py
                                    }

                            else
                                Nothing
                        )
                        model.log
                , iconFlights =
                    List.map
                        (\entry ->
                            { kind = entry.kind
                            , progress = clamp 0 1 (entry.age / iconFlyDuration)
                            , x = (toFloat entry.target.x - camX + toFloat (cols // 2)) * toFloat tileSize + toFloat tileSize / 2
                            , y = (toFloat entry.target.y - camY + toFloat (rows // 2)) * toFloat tileSize + toFloat tileSize / 2
                            }
                        )
                        model.iconFlights
                , executing = executing model
                , animating = executing model || not (cameraSettled model) || model.dialogue /= Nothing || model.tutorial /= Nothing || not (List.isEmpty model.log) || not (List.isEmpty model.iconFlights)
                , tutorial = tutorial
                , cockpit = cockpit
                , stationArrow = stationArrowAt model cols rows ( camX, camY )
                , buildPreview = buildPreviewAt model
                , editor = editorViewAt model
                }
        in
        { world = world, frame = frameView }


editorViewAt : Model -> Maybe EditorView
editorViewAt model =
    if model.screen /= ScreenEditor then
        Nothing

    else
        let
            ed =
                model.editor

            ( cols, rows ) =
                gridSize model.viewport

            gridX =
                round ed.originX

            gridY =
                round ed.originY

            hudH =
                hudHeight model.viewport

            tall =
                hudH >= 64

            barY =
                rows * tileSize

            palette =
                List.indexedMap
                    (\idx ( kind, kindId ) ->
                        let
                            w =
                                tileSize + 8

                            gap =
                                2

                            x =
                                4 + idx * (w + gap)

                            y =
                                barY + 2
                        in
                        { id = kindId
                        , key = editorPaletteKey idx
                        , armed = ed.armed == kind
                        , x = x
                        , y = y
                        , w = w
                        , h = tileSize + 4
                        , rot = ed.rot
                        }
                    )
                    editorKinds

            paletteEnd =
                4 + List.length editorKinds * (tileSize + 8 + 2)

            buttonY =
                barY + (if tall then 28 else 24)

            buttons =
                [ { id = "editor:rotate", label = "R", enabled = True, x = max 98 (cols * tileSize - 196), y = buttonY, w = 16, h = 14, price = Nothing }
                , { id = "editor:import", label = "Import", enabled = True, x = max 118 (cols * tileSize - 172), y = buttonY, w = 52, h = 14, price = Nothing }
                , { id = "editor:export", label = "Export", enabled = True, x = max 174 (cols * tileSize - 114), y = buttonY, w = 52, h = 14, price = Nothing }
                , { id = "editor:back", label = "Back", enabled = True, x = max 230 (cols * tileSize - 56), y = buttonY, w = 52, h = 14, price = Nothing }
                , { id = "editor:cap-dec", label = "-", enabled = ed.spawnCap > 0, x = 4, y = buttonY, w = 14, h = 14, price = Nothing }
                , { id = "editor:cap-inc", label = "+", enabled = ed.spawnCap < 9, x = 22, y = buttonY, w = 14, h = 14, price = Nothing }
                ]

            nameField =
                { x = 4
                , y = buttonY
                , w = max 40 (min 140 (cols * tileSize - 242))
                , h = 14
                }
        in
        Just
            { cellCount = Set.size ed.cells
            , palette = palette
            , buttons = buttons
            , barY = barY
            , nameField = nameField
            , name = ed.name
            , editingName = ed.editingName
            , importError = ed.importError
            , spawnCap = ed.spawnCap
            , capValue = String.fromInt ed.spawnCap
            , gridX = gridX
            , gridY = gridY
            , startCol = Maybe.map (\c -> gridX + c.x) ed.start
            , startRow = Maybe.map (\c -> gridY + c.y) ed.start
            , armedId = editorKindId ed.armed
            , hoverCol = Maybe.map (\c -> gridX + c.x) ed.hovered
            , hoverRow = Maybe.map (\c -> gridY + c.y) ed.hovered
            , hoverOk = Maybe.map (\c -> Set.member (key c) ed.cells) ed.hovered == Just True
            , rot = ed.rot
            }


startRotLetter : Int -> String
startRotLetter rot =
    String.slice (modBy 4 rot) (modBy 4 rot + 1) "stuv"


startRotIndex : String -> Int
startRotIndex code =
    case String.left 1 code of
        "t" ->
            1

        "u" ->
            2

        "v" ->
            3

        _ ->
            0


rotDir : Int -> Dir
rotDir rot =
    case modBy 4 rot of
        1 ->
            DS

        2 ->
            DW

        3 ->
            DN

        _ ->
            DE


dirRot : Dir -> Int
dirRot dir =
    case dir of
        DE ->
            0

        DS ->
            1

        DW ->
            2

        DN ->
            3


editorTileString : Model -> Int -> Int -> String
editorTileString model cols rows =
    let
        ed =
            model.editor

        originX =
            round ed.originX

        originY =
            round ed.originY

        code col row =
            let
                c =
                    { x = col - originX, y = row - originY }
            in
            if not (Set.member (key c) ed.cells) then
                "90"

            else if ed.start == Just c then
                "1" ++ startRotLetter ed.startRot

            else
                case ed.station of
                    Just anchor ->
                        if onStationAt anchor c then
                            "5" ++ String.fromInt (stationQuadrant anchor c)

                        else
                            editorCellCode ed c

                    Nothing ->
                        editorCellCode ed c
    in
    List.concatMap
        (\row -> List.map (\col -> code col row) (List.range 0 (cols - 1)))
        (List.range 0 (rows - 1))
        |> String.concat


boundsOfCells : Set ( Int, Int ) -> { originX : Int, originY : Int, cols : Int, rows : Int }
boundsOfCells cells =
    let
        list =
            Set.toList cells

        xs =
            List.map Tuple.first list

        ys =
            List.map Tuple.second list

        minX =
            Maybe.withDefault 0 (List.minimum xs)

        maxX =
            Maybe.withDefault 0 (List.maximum xs)

        minY =
            Maybe.withDefault 0 (List.minimum ys)

        maxY =
            Maybe.withDefault 0 (List.maximum ys)
    in
    { originX = minX
    , originY = minY
    , cols = maxX - minX + 1
    , rows = maxY - minY + 1
    }


exportLevel : EditorState -> String
exportLevel ed =
    E.encode 0 (encodeLevel (editorLevel ed))


editorLevel : EditorState -> ManualLevel
editorLevel ed =
    let
        bounds =
            boundsOfCells ed.cells

        coordOrZero maybeCoord =
            Maybe.withDefault { x = 0, y = 0 } maybeCoord

        exportCell x y =
            let
                c =
                    { x = x, y = y }
            in
            if not (Set.member (key c) ed.cells) then
                "90"

            else if ed.start == Just c then
                "1" ++ startRotLetter ed.startRot

            else
                case ed.station of
                    Just anchor ->
                        if onStationAt anchor c then
                            "5" ++ String.fromInt (stationQuadrant anchor c)

                        else
                            editorCellCode ed c

                    Nothing ->
                        editorCellCode ed c

        rowString y =
            List.map (\x -> exportCell x y) (List.range bounds.originX (bounds.originX + bounds.cols - 1))
                |> String.concat

        levelName =
            if String.isEmpty (String.trim ed.name) then
                "level"

            else
                String.trim ed.name
    in
    { name = levelName
    , originX = bounds.originX
    , originY = bounds.originY
    , cols = bounds.cols
    , rows = bounds.rows
    , start = coordOrZero ed.start
    , startRot = modBy 4 ed.startRot
    , station = coordOrZero ed.station
    , spawnCap = ed.spawnCap
    , tiles = List.map rowString (List.range bounds.originY (bounds.originY + bounds.rows - 1))
    }


encodeLevel : ManualLevel -> E.Value
encodeLevel level =
    E.object
        [ ( "name", E.string level.name )
        , ( "originX", E.int level.originX )
        , ( "originY", E.int level.originY )
        , ( "cols", E.int level.cols )
        , ( "rows", E.int level.rows )
        , ( "start", E.object [ ( "x", E.int level.start.x ), ( "y", E.int level.start.y ) ] )
        , ( "startRot", E.int (modBy 4 level.startRot) )
        , ( "station", E.object [ ( "x", E.int level.station.x ), ( "y", E.int level.station.y ) ] )
        , ( "spawnCap", E.int level.spawnCap )
        , ( "tiles", E.list E.string level.tiles )
        ]


decodeLevel : String -> Result String ManualLevel
decodeLevel raw =
    JD.decodeString levelDecoder raw
        |> Result.mapError (\_ -> "NOT A LEVEL FILE")


levelDecoder : JD.Decoder ManualLevel
levelDecoder =
    JD.map8
        (\levelName originX originY cols rows start startRot station ->
            { name = levelName
            , originX = originX
            , originY = originY
            , cols = cols
            , rows = rows
            , start = start
            , startRot = modBy 4 startRot
            , station = station
            , spawnCap = defaultSpawnCap
            , tiles = []
            }
        )
        (JD.field "name" JD.string)
        (JD.field "originX" JD.int)
        (JD.field "originY" JD.int)
        (JD.field "cols" JD.int)
        (JD.field "rows" JD.int)
        (JD.field "start" coordFieldDecoder)
        (JD.oneOf [ JD.field "startRot" JD.int, JD.succeed 0 ])
        (JD.field "station" coordFieldDecoder)
        |> JD.andThen
            (\partial ->
                JD.field "tiles" (JD.list JD.string)
                    |> JD.andThen
                        (\tiles ->
                            let
                                full =
                                    { partial | tiles = tiles }
                            in
                            if levelRowsOk full then
                                JD.succeed full

                            else
                                JD.fail "bad level rows"
                        )
            )
        |> JD.andThen
            (\full ->
                JD.oneOf [ JD.field "spawnCap" JD.int, JD.succeed defaultSpawnCap ]
                    |> JD.map (\cap -> { full | spawnCap = cap })
            )


coordFieldDecoder : JD.Decoder Coord
coordFieldDecoder =
    JD.map2 Coord
        (JD.field "x" JD.int)
        (JD.field "y" JD.int)


levelRowsOk : ManualLevel -> Bool
levelRowsOk level =
    level.cols > 0
        && level.rows > 0
        && List.length level.tiles == level.rows
        && List.all (\row -> String.length row == level.cols * 2) level.tiles
        && List.all cellCodesOk level.tiles


cellCodesOk : String -> Bool
cellCodesOk row =
    let
        pairsOk chars =
            case chars of
                [] ->
                    True

                first :: second :: rest ->
                    codePairOk first second && pairsOk rest

                _ ->
                    False
    in
    pairsOk (String.toList row)


codePairOk : Char -> Char -> Bool
codePairOk first second =
    let
        f =
            String.fromChar first

        s =
            String.fromChar second
    in
    case f of
        "9" ->
            True

        "0" ->
            True

        "1" ->
            String.contains s "stuv0"

        "2" ->
            String.contains s "abcd0"

        "3" ->
            String.contains s "abcd0"

        "4" ->
            String.contains s "abcd0"

        "6" ->
            String.contains s "abcd0"

        "7" ->
            String.contains s "abcd0"

        "5" ->
            String.contains s "0123"

        "8" ->
            String.contains s "0123456789abcdef"

        _ ->
            False


editorFromLevel : ManualLevel -> EditorState
editorFromLevel level =
    let
        coords =
            List.concatMap
                (\row ->
                    List.map (\col -> { x = level.originX + col, y = level.originY + row }) (List.range 0 (level.cols - 1))
                )
                (List.range 0 (level.rows - 1))

        codeAt c =
            let
                rowIndex =
                    c.y - level.originY

                colIndex =
                    c.x - level.originX
            in
            level.tiles
                |> List.drop rowIndex
                |> List.head
                |> Maybe.withDefault ""
                |> String.slice (colIndex * 2) (colIndex * 2 + 2)

        kindOf code =
            case String.left 1 code of
                "2" ->
                    Just Debris

                "3" ->
                    Just Enemy

                "4" ->
                    Just Spawner

                "6" ->
                    Just MineableDebris

                "7" ->
                    Just Ice

                _ ->
                    Nothing

        built =
            List.foldl
                (\c acc ->
                    let
                        code =
                            codeAt c

                        first =
                            String.left 1 code

                        second =
                            String.slice 1 2 code
                    in
                    if first == "9" then
                        acc

                    else if first == "1" then
                        if String.contains second "stuv" then
                            { acc
                                | cells = Set.insert (key c) acc.cells
                                , start = Just c
                                , startRot = startRotIndex second
                            }

                        else
                            { acc | cells = Set.insert (key c) acc.cells }

                    else if first == "5" then
                        let
                            quadrant =
                                Maybe.withDefault 0 (String.toInt second)

                            anchor =
                                { x = c.x - modBy 2 quadrant, y = c.y - (quadrant // 2) }
                        in
                        { acc
                            | cells = Set.insert (key c) acc.cells
                            , station =
                                case acc.station of
                                    Just _ ->
                                        acc.station

                                    Nothing ->
                                        Just anchor
                        }

                    else
                        case kindOf code of
                            Just tile ->
                                { acc
                                    | cells = Set.insert (key c) acc.cells
                                    , tiles = Dict.insert (key c) tile acc.tiles
                                    , rots = Dict.insert (key c) (rotIndex second) acc.rots
                                }

                            Nothing ->
                                { acc | cells = Set.insert (key c) acc.cells }
                )
                { initialEditor
                    | cells = Set.empty
                    , name = level.name
                    , spawnCap = level.spawnCap
                    , startRot = modBy 4 level.startRot
                    , originX = toFloat (level.originX - 1)
                    , originY = toFloat (level.originY - 1)
                }
                coords
    in
    built


buildPreviewAt : Model -> Maybe BuildPreviewView
buildPreviewAt model =
    if not model.buildMode then
        Nothing

    else
        case ( model.armedPart, model.hovered ) of
            ( Just kind, Just target ) ->
                let
                    vp =
                        worldToViewport model target
                in
                Just
                    { col = vp.col
                    , row = vp.row
                    , kind = partKindId kind
                    , rot = model.buildRot
                    , ok = canPlaceAt model kind target
                    }

            _ ->
                Nothing


tutorialStepName : Tutorial -> String
tutorialStepName tutorialStep =
    case tutorialStep of
        TutorialSalvagePath ->
            "salvage-path"

        TutorialSalvageLaserSlot ->
            "salvage-laser-slot"

        TutorialSalvageTarget ->
            "salvage-target"

        TutorialPath ->
            "path"

        TutorialScanSlot ->
            "scan-slot"

        TutorialScanTarget ->
            "scan-target"

        TutorialSubmit ->
            "submit"

        TutorialLaserSlot ->
            "laser-slot"

        TutorialLaserTarget ->
            "laser-target"


tutorialCueIdle : Model -> Bool
tutorialCueIdle model =
    case model.tutorial of
        Just state ->
            state.cue == Nothing

        Nothing ->
            True


tutorialCockpit : TutorialState -> CockpitView
tutorialCockpit state =
    let
        blinkName =
            case state.cue of
                Just CueQueue ->
                    "queue"

                Just CueOxygen ->
                    "oxygen"

                Just CueFuel ->
                    "fuel"

                Just CueSubmit ->
                    "submit"

                Just CueScrap ->
                    "scrap"

                Nothing ->
                    if state.step == TutorialScanSlot then
                        "scan"

                    else if state.step == TutorialLaserSlot || state.step == TutorialSalvageLaserSlot then
                        "laser"

                    else if state.step == TutorialSubmit then
                        "submit"

                    else
                        ""

                Just CueScan ->
                    ""

                Just CueMining ->
                    ""

        dim =
            case state.cue of
                Just CueScan ->
                    False

                Just CueMining ->
                    False

                Just _ ->
                    True

                Nothing ->
                    False
    in
    { queue = state.queueShown
    , submit = state.step == TutorialSubmit
    , abilities = state.scanShown || state.step == TutorialLaserSlot || state.step == TutorialLaserTarget || state.step == TutorialSalvageLaserSlot || state.step == TutorialSalvageTarget
    , fuel = state.fuelShown
    , oxygen = state.oxygenShown
    , stats = state.scanQueued || state.scrapCued
    , tabs = state.scanQueued
    , buildTabEnabled = False
    , blink = blinkName
    , blinkOn = modBy 1000 (floor state.elapsed) < 500
    , dim = dim
    }


submitReady : Model -> Bool
submitReady model =
    case model.tutorial of
        Just state ->
            state.step == TutorialSubmit && List.length model.queue >= actionLimit model && state.cue == Nothing

        Nothing ->
            False


drawCmd : Model -> Cmd Msg
drawCmd model =
    draw (drawView model)


abilitySlots : Model -> Bool -> List AbilityView
abilitySlots model canAdd =
    [ { key = "1"
      , ability = "scan"
      , armed = model.armed == Just Scan
      , enabled = canAdd
      }
    , { key = "2"
      , ability = "ping"
      , armed = model.armed == Just Ping
      , enabled = canAdd
      }
    , { key = "3"
      , ability = "laser"
      , armed = laserArmed model
      , enabled = canAdd
      }
    , { key = "4", ability = "", armed = False, enabled = False }
    ]


buildPartViews : Model -> List PartView
buildPartViews model =
    List.map
        (\kind ->
            { key = String.fromInt (partKindKey kind)
            , kind = partKindId kind
            , price = partPrice kind
            , rot = model.buildRot
            , armed = model.armedPart == Just kind
            , enabled = partEnabled kind model
            }
        )
        partKinds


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

        Ping ->
            "Ping"

        Laser _ ->
            "Laser"


main : Program () Model Msg
main =
    Platform.worker
        { init =
            \_ ->
                let
                    model =
                        initialModel
                in
                ( model, Cmd.batch [ drawCmd model, loadState (), loadLevelState (), loadSettings () ] )
        , update = update
        , subscriptions =
            \_ ->
                Sub.batch
                    [ viewportSize (\vp -> Resize vp.width vp.height)
                    , tileHover HoverTile
                    , tileTap TapTile
                    , hudAction HudAction
                    , keyAction KeyAction
                    , screenAction ScreenAction
                    , dialogueTap (\_ -> DialogueTap)
                    , shipTap ShipTap
                    , seedReceived SeedReceived
                    , stateLoaded StateLoaded
                    , levelStateLoaded LevelStateLoaded
                    , settingsLoaded SettingsLoaded
                    , levelFile LevelFile
                    , nameText NameText
                    , frame Frame
                    , pan panMessage
                    , mapAction MapAction
                    ]
        }
