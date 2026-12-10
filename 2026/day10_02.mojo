from std.collections import Set

comptime FILE_NAME = "input/day10"

comptime CellType = UInt32
comptime RowType = List[CellType]
comptime MapType = List[RowType]
comptime CoordType = UInt8
comptime Coord = Array[CoordType, 2]
comptime Coords = List[Coord]
#map, width, height, list of starting points, Goals

comptime CountType = UInt64
comptime NoneCount = CountType(10000)
comptime VisitedType = List[Coord]
comptime Visited = Dict[VisitedType, CountType]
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
                    map[3].append([CoordType(i), CoordType(h)])
                elif  append_c == CellType(ord("S")):
                    map[4].append([CoordType(i), CoordType(h)])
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
def add(a: Coord, b: Coord) -> Coord:
    return [a[0] + b[0], a[1] + b[1]]

def set_visited(mut visited: Visited, players: Coords, count: CountType) -> Bool:
    var cell = visited.get(players)
    if count >= cell.or_else(NoneCount):
        return False

    visited[players.copy()] = count
    return True

def recurse(map: MapType, w: Int, h: Int, mut players: Coords, mut visited: Visited, moves: CountType, mut shortest: CountType) -> Tuple[Bool, UInt64]:
    if moves >= shortest:
        return (False, 0)
    var ends = 0
    for p in players:    
        if map[p[1]][p[0]] == CellType(ord("#")):
            return (False, 0)
        if map[p[1]][p[0]] == CellType(ord("S")):
            ends += 1
    if ends == len(players):
        #print(shortest, moves)
        shortest = moves
        return (True, moves)
    #if ends > 0:
    #    print("Goals reached:", ends, "/", len(players),
    #        "Moves:", moves)

    if not set_visited(visited, players, moves):
        return (False, 0)        

    var pos_offsets = [
        (-1, +0),
        (+1, +0),
        (+0, +1),
        (+0, -1)
    ]

    for pos in pos_offsets:
        var copy_players = players.copy()
        var can_move = False
        for ref p in players:
            p[0] += CoordType(pos[0]) 
            p[1] += CoordType(pos[1])
            if map[p[1]][p[0]] != CellType(ord("#")):
                can_move = True
            else:
                p[0] -= CoordType(pos[0]) 
                p[1] -= CoordType(pos[1]) 
            
        if can_move:
            _ = recurse(map, w, h, players, visited, moves + 1, shortest)
        players = copy_players^
    return (False, 0)        



def solve_single_map(map: MapType, w: Int, h: Int, mut players: Coords, goals: Coords) raises -> UInt64:
    var result = UInt64(0)
    var visited = Visited()
    var shortest = NoneCount
    recurse(map, w, h, players, visited, 0, shortest)

    result = shortest
    #for goal in goals:
    #    result += UInt64(visited[goals])

    #for v in visited:
    #    var s = ""
    #    for c in v:
    #        if c == NoneCell:
    #            s += "    "
    #        else:
    #            s += String(c).ascii_rjust(3, "0") + " "
    #    print(s)
#
    print("Result: ", result)
    return result

def solve_map(maps: MapTypes, index: Int) raises -> UInt64:
    var result = UInt64(0)
    ref map_data = maps[index]
    var w = map_data[1]
    var h = map_data[2]
    #for i in range(len(map_data[3])):
    var players = map_data[3].copy()
    result += solve_single_map(map_data[0], w, h, players, map_data[4])

    return result

def main() raises:

    var maps = parse()
    var result = UInt64(1)

    for i, m in enumerate(maps):
        if m[1] == 0 or m[2] == 0:
            continue

        var r = solve_map(maps, i)
        if r > 0:
            result *= r
            print("sums:", r)
            print("res:", result)

    print("Final result: ", result)



