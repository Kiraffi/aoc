from std.collections import Set

comptime FILE_NAME = "input/day07"

comptime ValueType = Int
comptime RowType = List[ValueType]
comptime MapType = List[RowType]

comptime Coord = Tuple[Int, Int]
comptime NameDict = Dict[String, Int]
comptime PivotDict = Dict[Int, Int]


def try_add_name(mut names: NameDict, name: String) raises:
    if name not in names:
        names[name] = len(names)


def parse_coord(s: String) raises -> Coord:
    var splits = s.split(',')
    return (Int(splits[0]), Int(splits[1]))


def parse() raises -> Tuple[MapType, NameDict]:
    var names = NameDict()
    var matrix = MapType()

    with open(FILE_NAME, "r") as file:
        var lines = file.read().splitlines()

        # First pass: collect all variable names.
        for line in lines:
            var splits = line.split()

            if len(splits) == 0:
                continue

            try_add_name(names, String(splits[0]))

            match splits[2][byte=0]:
                case 'a':
                    pass

                case 'b':
                    try_add_name(names, String(splits[3]))
                    try_add_name(names, String(splits[5]))

                case _:
                    try_add_name(names, String(splits[4]))

        var n = len(names)

        # Second pass: construct equations.
        for line in lines:
            var splits = line.split()

            if len(splits) == 0:
                continue

            var a = names[String(splits[0])]
            var row = RowType(length=n + 2, fill=0)

            match splits[2][byte=0]:
                case 'a':
                    # A = (x, y)
                    var coord = parse_coord(String(splits[3]))

                    row[a] = 1
                    row[n] = coord[0]
                    row[n + 1] = coord[1]

                case 'b':
                    # 2A - B - C = 0
                    var b = names[String(splits[3])]
                    var c = names[String(splits[5])]

                    row[a] += 2
                    row[b] -= 1
                    row[c] -= 1

                case _:
                    # A - B = (x, y)
                    var b = names[String(splits[4])]
                    var coord = parse_coord(String(splits[2]))

                    row[a] += 1
                    row[b] -= 1
                    row[n] = coord[0]
                    row[n + 1] = coord[1]

            matrix.append(row^)

    return (matrix^, names^)


def gcd(a: Int, b: Int) -> Int:
    var x = abs(a)
    var y = abs(b)

    while y != 0:
        var t = x % y
        x = y
        y = t

    return x


def simplify(mut row: RowType):
    var g = 0

    for value in row:
        g = gcd(g, value)

        if g == 1:
            return

    if g > 1:
        for i in range(len(row)):
            row[i] //= g


def gauss_jordan(mut matrix: MapType, n: Int) raises -> PivotDict:

    var used = Set[Int]()
    var pivots = PivotDict()

    var rows = len(matrix)
    var cols = n + 2

    for c in range(n):
        var p = -1

        # Find an unused pivot row.
        for r in range(rows):
            if r in used or matrix[r][c] == 0:
                continue
            p = r
            break

        if p == -1:
            continue

        used.add(p)
        pivots[c] = p

        # Eliminate column c from all other rows.
        for r in range(rows):
            if r == p or matrix[r][c] == 0:
                continue

            var a = matrix[p][c]
            var b = matrix[r][c]

            for k in range(cols):
                matrix[r][k] = (a * matrix[r][k] - b * matrix[p][k])

            simplify(matrix[r])

    return pivots^


def main() raises:
    var data = parse()

    ref matrix = data[0]
    ref names = data[1]

    var n = len(names)
    var pivots = gauss_jordan(matrix, n)

    var index = names["X"]
    var r = pivots[index]
    var d = matrix[r][index]
    var x = matrix[r][n] // d
    var y = matrix[r][n + 1] // d

    print(x, y, sep=",")
    