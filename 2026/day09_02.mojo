
from std.bit import pop_count, count_trailing_zeros
from std.time import perf_counter_ns

comptime FILE_NAME = "input/day09"

comptime ColType = UInt256
comptime RowType = List[ColType]
comptime MapType = Array[RowType, 4]

comptime WIDTH = 140

comptime TOP = 0
comptime BOTTOM = 1
comptime LEFT = 2
comptime RIGHT = 3

comptime EMPTY = 0
comptime PIPE_VERTICAL   = (1 << TOP) | (1 << BOTTOM)
comptime PIPE_HORIZONTAL = (1 << LEFT) | (1 << RIGHT)

comptime PIPE_J = (1 << TOP) | (1 << LEFT)
comptime PIPE_L = (1 << TOP) | (1 << RIGHT)
comptime PIPE_7 = (1 << BOTTOM) | (1 << LEFT)
comptime PIPE_F = (1 << BOTTOM) | (1 << RIGHT)

@fieldwise_init
struct Stats:
    var calls: Int
    var decisions: Int
    var disconnected: Int
    var failed: Int
    var deduction_ns: Int


def get_row(map: MapType, d: Int, y: Int) -> ColType:
    return map[d][y]


def set_row(mut map: MapType, d: Int, y: Int, value: ColType) -> ColType:
    var old = get_row(map, d, y)
    map[d][y] = value
    return old ^ value

def parse() raises -> MapType:
    var map = MapType()

    for d in range(4):
        map[d] = RowType()
        map[d].append(0)

    with open(FILE_NAME, "r") as file:
        for line in file.read().splitlines():
            var t = ColType(0)
            var b = ColType(0)
            var l = ColType(0)
            var r = ColType(0)
            var bit = ColType(1)

            for c in line:
                match c:
                    case "#":
                        pass
                    case ".":
                        t |= bit
                        b |= bit
                        l |= bit
                        r |= bit
                    case "|":
                        t |= bit
                        b |= bit
                    case "-":
                        l |= bit
                        r |= bit
                    case "F":
                        b |= bit
                        r |= bit
                    case "7":
                        b |= bit
                        l |= bit
                    case "L":
                        t |= bit
                        r |= bit
                    case "J":
                        t |= bit
                        l |= bit
                    case _:
                        print("Unknown tile:", c)

                bit <<= 1

            map[TOP].append(t)
            map[BOTTOM].append(b)
            map[LEFT].append(l)
            map[RIGHT].append(r)

    for d in range(4):
        map[d].append(0)

    return map^


def get_required(map: MapType) -> RowType:
    var required = RowType()

    for y in range(len(map[0])):
        var t = get_row(map, TOP, y)
        var b = get_row(map, BOTTOM, y)
        var l = get_row(map, LEFT, y)
        var r = get_row(map, RIGHT, y)
        required.append(t | b | l | r)

    return required^


def get_directions(map: MapType, x: Int, y: Int) -> Int:
    var mask = ColType(1) << ColType(x)
    var result = 0

    for d in range(4):
        if (get_row(map, d, y) & mask) != 0:
            result |= 1 << d

    return result


# Exactly two bits across four directional rows.
def count_two_rows(t: ColType, b: ColType, l: ColType, r: ColType) -> ColType:
    var all_b = t & b & l & r  # All 4 bits true
    var one_b = t | b | l | r  # At least 1 bit true
    var xor_b = t ^ b ^ l ^ r  # Either 1 or 3 bits true

    # Not all 4, at least 1, and an even number of bits.
    # This leaves exactly 2 bits true.
    var result = (~all_b) & one_b & (~xor_b)

    return result

def count_twos(map: MapType, y: Int) -> ColType:
    var t = get_row(map, TOP, y)
    var b = get_row(map, BOTTOM, y)
    var l = get_row(map, LEFT, y)
    var r = get_row(map, RIGHT, y)

    return count_two_rows(t, b, l, r)

def cut_neighbours(mut map: MapType, y: Int) -> ColType:
    var t = get_row(map, TOP, y)
    var b = get_row(map, BOTTOM, y)
    var l = get_row(map, LEFT, y)
    var r = get_row(map, RIGHT, y)

    var change = ColType(0)

    var nt = t & get_row(map, BOTTOM, y - 1)
    var nb = b & get_row(map, TOP, y + 1)
    var nl = l & (r << 1)
    var nr = r & (l >> 1)

    # cut the connections that dont have other direction connection
    # like - in next to # or edges or corner pieces
    change |= set_row(map, TOP, y, nt)
    change |= set_row(map, BOTTOM, y, nb)
    change |= set_row(map, LEFT, y, nl)
    change |= set_row(map, RIGHT, y, nr)

    return change


def do_forced_connections(mut map: MapType, y: Int) -> ColType:

    var t = get_row(map, TOP, y)
    var b = get_row(map, BOTTOM, y)
    var l = get_row(map, LEFT, y)
    var r = get_row(map, RIGHT, y)

    var c2 = count_two_rows(t, b, l, r)

    # we want to find the neighbours that have 2 connections, but only count those
    # that are towards our cell
    var t2 = count_twos(map, y - 1) & get_row(map, BOTTOM, y - 1)
    var b2 = count_twos(map, y + 1) & get_row(map, TOP, y + 1)
    var l2 = (c2 & r) << 1
    var r2 = (c2 & l) >> 1

    # now if we have 2 directions that are towards us forced,
    # we need to also make it a connection between those 2, but only
    # if its 2. Technically it would be broken if 3 directions are forced
    # towards this middle cell
    var forced = count_two_rows(t2, b2, l2, r2)

    var change = ColType(0)

    change |= set_row(map, 0, y, t & (~forced | c2 | t2))
    change |= set_row(map, 1, y, b & (~forced | c2 | b2))
    change |= set_row(map, 2, y, l & (~forced | c2 | l2))
    change |= set_row(map, 3, y, r & (~forced | c2 | r2))

    return change


def validate_row(map: MapType, required: RowType, y: Int) -> Bool:
    var t = get_row(map, TOP, y)
    var b = get_row(map, BOTTOM, y)
    var l = get_row(map, LEFT, y)
    var r = get_row(map, RIGHT, y)

    # At least two available directions.
    var valid = (
        (t & b) | (t & l) | (t & r) |
        (b & l) | (b & r) | (l & r)
    )

    if (required[y] & ~valid) != 0:
        return False

    # At most two mandatory connections.
    var c2 = count_two_rows(t, b, l, r)
    var t2 = count_twos(map, y - 1) & get_row(map, BOTTOM, y - 1)
    var b2 = count_twos(map, y + 1) & get_row(map, TOP, y + 1)
    var l2 = (c2 & r) << 1
    var r2 = (c2 & l) >> 1

    var three = (
        (t2 & b2 & l2) | (t2 & b2 & r2) |
        (t2 & l2 & r2) | (b2 & l2 & r2)
    )

    return (three & required[y]) == 0



def solve_known_ones(mut map: MapType, required: RowType) -> Bool:
    var y = 1

    while y < len(required) - 1:
        var change = cut_neighbours(map, y)
        change |= do_forced_connections(map, y)

        if change != 0:
            y = max(1, y - 1)
        else:
            y += 1

    for ry in range(1, len(required) - 1):
        if not validate_row(map, required, ry):
            return False

    return True


def check_connectivity(map: MapType, required: RowType) -> Bool:
    var reached = RowType()

    for _ in range(len(required)):
        reached.append(0)

    # Flood fill starts on tile (1, 1)
    reached[1] = ColType(2)

    var y = 1

    while y < len(required) - 1:
        var current = reached[y]

        var t = get_row(map, TOP, y)
        var b = get_row(map, BOTTOM, y)
        var l = get_row(map, LEFT, y)
        var r = get_row(map, RIGHT, y)

        var next = current
        next |= (current & l) >> 1
        next |= (current & r) << 1
        next |= reached[y - 1] & t
        next |= reached[y + 1] & b

        if next != current:
            reached[y] = next

            if y > 1 and (next & t & ~reached[y - 1]) != 0:
                y -= 1
        else:
            y += 1

    for y in range(1, len(required) - 1):
        if reached[y] != required[y]:
            return False

    return True


def find_unresolved(map: MapType, required: RowType) -> Tuple[Int, Int]:
    var fallback_x = -1
    var fallback_y = -1

    for y in range(1, len(required) - 1):
        var unresolved = required[y] & ~count_twos(map, y)

        if unresolved == 0:
            continue

        var four = (
            get_row(map, TOP, y) &
            get_row(map, BOTTOM, y) &
            get_row(map, LEFT, y) &
            get_row(map, RIGHT, y)
        )

        # Prefer tiles with three available directions.
        var three = unresolved & ~four

        if three != 0:
            return (Int(count_trailing_zeros(three)), y)

        # Remember the first tile with four directions.
        if fallback_x == -1:
            fallback_x = Int(count_trailing_zeros(unresolved))
            fallback_y = y

    return (fallback_x, fallback_y)

# The entire recursive solver.
#
# Each call solves a map, not a path.
def recurse(mut map: MapType, required: RowType, mut stats: Stats) -> Bool:
    stats.calls += 1

    var start = Int(perf_counter_ns())
    var valid = solve_known_ones(map, required)
    stats.deduction_ns += Int(perf_counter_ns()) - start

    if not valid:
        stats.failed += 1
        return False

    if not check_connectivity(map, required):
        stats.disconnected += 1
        return False

    var x, y = find_unresolved(map, required)

    if x == -1:
        return True

    var directions = get_directions(map, x, y)
    var mask = ColType(1) << ColType(x)

    for pair in [
        PIPE_VERTICAL, PIPE_J, PIPE_L,
        PIPE_7, PIPE_F, PIPE_HORIZONTAL
    ]:
        if (directions & pair) != pair:
            continue

        stats.decisions += 1
        var candidate = map.copy()

        for d in range(4):
            if (pair & (1 << d)) == 0:
                ref row = candidate[d][y]
                row &= ~mask

        if recurse(candidate, required, stats):
            map = candidate^
            return True

    return False
    


def draw_map(map: MapType):
    for y in range(len(map[TOP])):
        var s = String()

        for x in range(WIDTH):
            match get_directions(map, x, y):
                case == EMPTY:           s += "#"
                case == PIPE_VERTICAL:   s += "|"
                case == PIPE_HORIZONTAL: s += "-"
                case == PIPE_J:          s += "J"
                case == PIPE_L:          s += "L"
                case == PIPE_7:          s += "7"
                case == PIPE_F:          s += "F"
                case _:                  s += "."

        print(s)


def calculate_map(map: MapType) -> UInt64:
    var result = UInt64(0)

    for y in range(1, len(map[TOP]) - 1):
        for x in range(WIDTH):
            var position = UInt64(y + x * 1000)

            match get_directions(map, x, y):
                case == PIPE_VERTICAL:   result += position * 2
                case == PIPE_HORIZONTAL: result += position * 3
                case == PIPE_J:          result += position * 13
                case == PIPE_L:          result += position * 11
                case == PIPE_7:          result += position * 7
                case == PIPE_F:          result += position * 5
                case _: pass

    return result


def main() raises:
    var start = Int(perf_counter_ns())

    var map = parse()
    var required = get_required(map)
    var total_tiles = 0

    for row in required:
        total_tiles += Int(pop_count(row))

    print("Total tiles:", total_tiles)

    if total_tiles % 2 != 0:
        print("Impossible: odd tile count")
        return

    var stats = Stats(0, 0, 0, 0, 0)

    var solved = recurse(map, required, stats)

    var elapsed = Int(perf_counter_ns()) - start

    print("Was it solved:", solved)

    if solved:
        draw_map(map)
        print("Result:", calculate_map(map))

    print("Calls:", stats.calls)
    print("Decisions:", stats.decisions)
    print("Disconnected:", stats.disconnected)
    print("Failed deductions:", stats.failed)

    print("Deduction:", Float64(stats.deduction_ns) / 1e6, "ms")
    print("Total:", Float64(elapsed) / 1e6, "ms")
