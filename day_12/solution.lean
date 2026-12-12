import Lean.Data.HashMap
import Lean.Data.BinomialHeap

def parseContent (content: String) : ((Lean.HashMap String (List (List String))) × (Lean.HashMap String (List (List String)))) := Id.run do
    let mut recursiveRooms : Lean.HashMap String (List (List String)) := Lean.HashMap.empty
    let mut mundaneRooms : Lean.HashMap String (List (List String)) := Lean.HashMap.empty

    let lines := content.trimRight.splitOn "\n"
    let mut currRoomName := ""
    let mut currRecursive : List (List String) := []
    let mut currMundane : List (List String) := []
    let mut parsingRecursive := true

    for line in lines do
        if line.startsWith "Room" then
            let s := line.splitOn "\""
            currRoomName := s[1]!
        else if line != "" then
            let s := line.toList.map toString
            if parsingRecursive then
                currRecursive := currRecursive ++ [s]
            else
                currMundane := currMundane ++ [s]
        else
            if currRoomName != "" && parsingRecursive then
                parsingRecursive := false
            else
                recursiveRooms := recursiveRooms.insert currRoomName currRecursive
                mundaneRooms := mundaneRooms.insert currRoomName currMundane
                currRoomName := ""
                currRecursive := []
                currMundane := []
                parsingRecursive := false

    recursiveRooms := recursiveRooms.insert currRoomName currRecursive
    mundaneRooms := mundaneRooms.insert currRoomName currMundane

    return (recursiveRooms, mundaneRooms)

def dijkstra (start: (Int × Int)) : Lean.HashMap (Int × Int) Int := Id.run do
    let mut distances : Lean.HashMap (Int × Int) Int := Lean.HashMap.empty
    distances := distances.insert start 0
    
    let mut queue : Lean.BinomialHeap (Int × (Int × Int)) (fun a b => a.1 < b.1) :=
        Lean.BinomialHeap.empty.insert (0, start)

    return distances

def partOne (content: String) : IO Unit := do
    let mut answer := 0
    let (recursiveRooms, mundaneRooms) := parseContent content
    let start := "T"

    for _i in [:8] do
        -- Domai- er, I mean recursive expansion 8 times. Except
        -- not, like, fully, because we would not have enough memory
        -- to probably do that :/

    IO.println s!"Part One: {answer}"

def partTwo : IO Unit := do
    IO.println "Part Two: Not today, but Merry Christmas and Happy Holidays!"

def main (args: List String) : IO Unit := do
    let mut filePath := "input.txt"

    if let [path] := args then
        filePath := path

    let mut content := ""

    try
        content ← IO.FS.readFile filePath
    catch e =>
        IO.eprintln s!"Error reading file: {e}"
        return

    partOne content
    partTwo