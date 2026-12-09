from std.collections import Set
from std.bit import pop_count

comptime FILE_NAME = "input/day09"

comptime ColType = UInt256
comptime RowType = List[ColType]
comptime MapType = Array[RowType, 4]

comptime WIDTH = 140
comptime HEIGHT = 140
#comptime Counts = SIMD[DType.uint64, 4]

#seed, start len

def get_t(map: MapType, index: Int) -> ColType:
    return map[0][index]
def get_b(map: MapType, index: Int) -> ColType:
    return map[1][index]
def get_l(map: MapType, index: Int) -> ColType:
    return map[2][index]
def get_r(map: MapType, index: Int) -> ColType:
    return map[3][index]

def set_t(mut map: MapType, index: Int, c: ColType) -> ColType:
    var old = map[0][index] 
    map[0][index] = c
    return old ^ c
def set_b(mut map: MapType, index: Int, c: ColType) -> ColType:
    var old = map[1][index] 
    map[1][index] = c
    return old ^ c
def set_l(mut map: MapType, index: Int, c: ColType) -> ColType:
    var old = map[2][index] 
    map[2][index] = c
    return old ^ c
def set_r(mut map: MapType, index: Int, c: ColType) -> ColType:
    var old = map[3][index] 
    map[3][index] = c
    return old ^ c

def parse() raises -> MapType:
    var map = MapType()
    map[0] = RowType()
    map[1] = RowType()
    map[2] = RowType()
    map[3] = RowType()

    map[0].append(0)
    map[1].append(0)
    map[2].append(0)
    map[3].append(0)
    with open(FILE_NAME, "r") as file:
        for line in file.read().splitlines():
            var row_t = ColType()
            var row_b = ColType()
            var row_l = ColType()
            var row_r = ColType()
            var row_i = ColType(1)
            for c in line:
                match c:
                    case "#": 
                        pass
                    case ".": 
                        row_t |= row_i
                        row_b |= row_i
                        row_l |= row_i
                        row_r |= row_i
                    case "|":
                        row_t |= row_i
                        row_b |= row_i
                    case "-":
                        row_l |= row_i
                        row_r |= row_i
                    case "F":
                        row_b |= row_i
                        row_r |= row_i
                    case "7":
                        row_b |= row_i
                        row_l |= row_i
                    case "L":
                        row_t |= row_i
                        row_r |= row_i
                    case "J":
                        row_t |= row_i
                        row_l |= row_i
                    case _:
                        print("?=+")
                row_i <<= 1
            map[0].append(row_t)
            map[1].append(row_b)
            map[2].append(row_l)
            map[3].append(row_r)

    map[0].append(0)
    map[1].append(0)
    map[2].append(0)
    map[3].append(0)

    return map^

def count_two_rows(var t: ColType, var b: ColType, var l: ColType, var r: ColType) -> ColType:
    var all_b = t & b & l & r # all 4 true, not means 0-3 bits true
    var one_b = t | b | l | r # at least one true
    var xor_b = t ^ b ^ l ^ r # xorring, so 1 or 3 true, not would be either 0, 2 or 4
    var result = (~all_b) & one_b & (~xor_b) # (not all 4), (at least 1) and (either 0, 2 or 4) = 2 bits
    return result


def count_twos(map: MapType, row_index: Int) -> ColType:
    var t = get_t(map, row_index)
    var b = get_b(map, row_index)
    var l = get_l(map, row_index)
    var r = get_r(map, row_index)
    return count_two_rows(t, b, l, r)

def draw_map(map: MapType):
    for row_index in range(len(map[0])):
        var s = String()
        for col in range(WIDTH + 1):
            var t = True if ((map[0][row_index] >> ColType(col)) & 1) == 1 else False 
            var b = True if ((map[1][row_index] >> ColType(col)) & 1) == 1 else False 
            var l = True if ((map[2][row_index] >> ColType(col)) & 1) == 1 else False 
            var r = True if ((map[3][row_index] >> ColType(col)) & 1) == 1 else False 

            if t and b and l and r:
                s += "."
            elif not t and not b and not l and not r:
                s += "#"
            
            elif t and b and not l and not r:
                s += "|"
            elif not t and not b and l and r:
                s += "-"
            
            elif t and not b and l and not r:
                s += "J"
            elif t and not b and not l and r:
                s += "L"

            elif not t and b and l and not r:
                s += "7"
            elif not t and b and not l and r:
                s += "F"

            elif   (t and not b and not l and not r)
                or (not t and b and not l and not r) 
                or (not t and not b and l and not r) 
                or (not t and not b and not l and r):
                    s += "."#"1"
            else:
                s += "."#"3"
        print(s)

def cut_neighbours(mut map: MapType, row_index: Int) -> ColType:
    var change = ColType(0)
    var t = get_b(map, row_index - 1)
    var b = get_t(map, row_index + 1)
    var l = get_r(map, row_index) << 1
    var r = get_l(map, row_index) >> 1

    # cut the connections that dont have other direction connection
    # like - in next to # or edges or corner pieces
    change |= set_l(map, row_index, get_l(map, row_index) & l)
    change |= set_r(map, row_index, get_r(map, row_index) & r)
    change |= set_t(map, row_index, get_t(map, row_index) & t)
    change |= set_b(map, row_index, get_b(map, row_index) & b)
    return change

def do_forced_connections(mut map: MapType, row_index: Int) -> ColType:
    var change = ColType(0)
    var t = get_b(map, row_index - 1)
    var b = get_t(map, row_index + 1)
    var l = get_r(map, row_index) << 1
    var r = get_l(map, row_index) >> 1

    # we want to find the neighbours that have 2 connections, but only count those
    # that are towards our cell
    var t2 = count_twos(map, row_index - 1) & t
    var b2 = count_twos(map, row_index + 1) & b
    var c2 = count_twos(map, row_index + 0)
    var c2l = (c2 << 1) & l
    var c2r = (c2 >> 1) & r

    # now if we have 2 directions that are towards us forced,
    # we need to also make it a connection between those 2, but only
    # if its 2. Technically it would be broken if 3 directions are forced
    # towards this middle cell
    var forced_c2 = count_two_rows(t2, b2, c2l, c2r)

    change |= set_l(map, row_index, get_l(map, row_index) & ((~forced_c2) | c2 | c2l))
    change |= set_r(map, row_index, get_r(map, row_index) & ((~forced_c2) | c2 | c2r))
    change |= set_t(map, row_index, get_t(map, row_index) & ((~forced_c2) | c2 | t2))
    change |= set_b(map, row_index, get_b(map, row_index) & ((~forced_c2) | c2 | b2))
    return change


def calculate_map(map: MapType) -> UInt64:
    var result: UInt64 = 0
    var threes: UInt64 = 0
    # our first row is ###
    for row_index in range(1, len(map[0]) - 1):
        var s = String()
        for col in range(WIDTH + 1):
            var t = True if ((map[0][row_index] >> ColType(col)) & 1) == 1 else False 
            var b = True if ((map[1][row_index] >> ColType(col)) & 1) == 1 else False 
            var l = True if ((map[2][row_index] >> ColType(col)) & 1) == 1 else False 
            var r = True if ((map[3][row_index] >> ColType(col)) & 1) == 1 else False 
            var position_value: UInt64 = UInt64((row_index) + (col) * 1000)
            if t and b and l and r:
                s += "."
                threes += 1

            elif not t and not b and not l and not r:
                s += "#"
            
            elif t and b and not l and not r:
                s += "|"
                result += position_value * 2

            elif not t and not b and l and r:
                s += "-"
                result += position_value * 3
            
            elif t and not b and l and not r:
                s += "J"
                result += position_value * 13
            elif t and not b and not l and r:
                s += "L"
                result += position_value * 11

            elif not t and b and l and not r:
                s += "7"
                result += position_value * 7
            elif not t and b and not l and r:
                s += "F"
                result += position_value * 5

            #elif   (t and not b and not l and not r)
            #    or (not t and b and not l and not r) 
            #    or (not t and not b and l and not r) 
            #    or (not t and not b and not l and r):
            #        s += "."#"1"
            else:
                s += "3"#"3"
                threes += 1
    print("threes:", threes)
    return result

def solve_known_ones(mut map: MapType):
    var change = ColType(1)
    while change != 0:
        change = 0
        for row_index in range(1, len(map[0]) - 1):
            change |= cut_neighbours(map, row_index)
            change |= do_forced_connections(map, row_index)


def recurse(mut map: MapType, x: Int, y: Int, from_dir: Int, mut visited: RowType, depth: Int) -> Bool:
    var visit_mask = UInt256(1) << UInt256(x) 

    #print(x, y)
    if (visited[y - 1] & visit_mask) != 0:
        return False

    if (map[from_dir][y] & visit_mask) == 0:
        return False 


    visited[y - 1] |= visit_mask

    if x == 0 and y == 1:
        for i in range(len(visited)):
            var row = i + 1

            var t = get_t(map, row)
            var b = get_b(map, row)
            var l = get_l(map, row)
            var r = get_r(map, row)

            var required = t | b | l | r

            if visited[i] != required:
                visited[y - 1] &= ~visit_mask
                return False

        return True

    # save previous directions
    var old_values = 0
    for r in range(4):
        if map[r][y] & visit_mask != 0:
            old_values |= 1 << r
    

    for r in range(4):
        if old_values & (1 << r) == 0:
            continue
        if r == from_dir:
            continue
        
        var to_x = x
        var to_y = y

        match r:
            case 0: to_y -= 1
            case 1: to_y += 1
            case 2: to_x -= 1
            case 3: to_x += 1

        # swapping bit 1 will flip dir
        var to_dir = r ^ 1
        if recurse(map, to_x, to_y, to_dir, visited, depth + 1):
            for r2 in range(4):
                if r2 == r or r2 == from_dir:
                    map[r2][y] |= visit_mask
                else:
                    map[r2][y] &= ~visit_mask
            return True
    visited[y - 1] &= ~visit_mask
    return False



def main() raises:

    var map = parse()
    solve_known_ones(map)
    
    # coming from direction 2 left
    var visited = RowType()
    for _ in range(1, len(map[0]) - 1):
        visited.append(0)

    var solved = recurse(map, 1, 1, 2, visited, 0)

    print("was it solved: ", solved)
    draw_map(map)
    print("Printing board: ", calculate_map(map), " ms")
