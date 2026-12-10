from std.collections import Set

comptime FILE_NAME = "input/day10"

comptime CellType = UInt32
comptime NoneCell = CellType(10000)
comptime RowType = List[CellType]
comptime MapType = List[RowType]
comptime Coord = Tuple[Int, Int]
comptime Coords = List[Coord]
#map, width, height, list of starting points, Goals
comptime MapTypes = List[Tuple[MapType, Int, Int, Coords, Coords]]

def parse() raises -> MapTypes:
    var maps = MapTypes()
    var w = 0
    var h = 0

    with open(FILE_NAME, "r") as file:
        maps.append((MapType(), 0, 0, Coords(), Coords()))
        for line in file.read().splitlines():
            ref map = maps[len(maps) - 1]
            if len(line.bytes()) < 3:
                map[1] = w
                map[2] = h
                maps.append((MapType(), 0, 0, Coords(), Coords()))
                w = 0
                h = 0
                continue

            map[0].append(RowType())
            var i = 0
            for c in line.bytes():
                
                var append_c = CellType(c)
                if  append_c == CellType(ord("@")):
                    append_c = CellType(ord('.'))
                    map[3].append((i, h))
                elif  append_c == CellType(ord("S")):
                    append_c = CellType(ord('.'))
                    map[4].append((i, h))
                map[0][len(map[0]) - 1].append(append_c)

                i += 1
                w = max(w, i)
            h += 1

    if w > 0 and h > 0:
        ref map = maps[len(maps) - 1]
        map[1] = w
        map[2] = h
        maps.append((MapType(), 0, 0, Coords(), Coords()))

    return maps^

def eq(a: Coord, b: Coord) -> Bool:
    return a[0] == b[0] and a[1] == b[1]

def set_visited(mut visited: MapType, player: Coord, count: CellType) -> Bool:
    ref cell = visited[player[1]][player[0]]
    if count >= cell:
        return False
    cell = count
    return True

def recurse(map: MapType, w: Int, h: Int, player: Coord, goal: Coord, mut visited: MapType, moves: CellType) -> Tuple[Bool, UInt64]:
    if map[player[1]][player[0]] == CellType(ord("#")):
        return (False, 0)
    if map[player[1]][player[0]] == CellType(ord("S")):
        return (True, UInt64(moves))
    if not set_visited(visited, player, moves):
        return (False, 0)        

    var posses = [
        (player[0] - 1, player[1] + 0),
        (player[0] + 1, player[1] + 0),
        (player[0] + 0, player[1] + 1),
        (player[0] + 0, player[1] - 1)
    ]
    
    for pos in posses:
        var r = recurse(map, w, h, pos, goal, visited, moves + 1)
        #ir r[0]:
        #    return r

    return (False, 0)        
    #return (True, 1000)



def solve_single_map(map: MapType, w: Int, h: Int, player: Coord, goal: Coord) -> UInt64:
    var result = UInt64(0)
    var visited = MapType()
    for r in map:
        visited.append(RowType())
        for c in r:
            visited[len(visited) - 1].append(NoneCell)

    recurse(map, w, h, player, goal, visited, 0)
    result = UInt64(visited[goal[1]][goal[0]])

    for v in visited:
        var s = ""
        for c in v:
            if c == NoneCell:
                s += "    "
            else:
                s += String(c).ascii_rjust(3, "0") + " "
        print(s)

    print("Result: ", result)
    return result

def solve_map(maps: MapTypes, index: Int) -> UInt64:
    var result = UInt64(0)
    ref map_data = maps[index]
    var w = map_data[1]
    var h = map_data[2]
    for i in range(len(map_data[3])):
        result += solve_single_map(map_data[0], w, h, map_data[3][i], map_data[4][i])

    return result

def main() raises:

    var maps = parse()
    var result = UInt64(1)

    for i, _ in enumerate(maps):
        var r= solve_map(maps, i)
        if r > 0:
            result *= r
            print("sums:", r)
            print("res:", result)

    print("Final result: ", result)



