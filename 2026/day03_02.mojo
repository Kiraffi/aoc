from std.bit import pop_count

def main() raises:
    #comptime map_size_2: Int = map_size * map_size
    var map = List[Int256]()

#    try: raises
    with open("input/day03", "r") as file:
        for line in file.read().splitlines():
            var value: Int256 = 0
            for ch in line:
                if ch == "#":
                    value = (value) << 1 | 1
                elif ch == ".":
                    value = (value) << 1
            map.append(value)

    var squares: Int256 = 0
    for k in range(0, len(map) - 1):
        for i in range(0, len(map) - k):
            for j in range(k + 1, len(map)):
                if i + j >= len(map):
                    break
                
                var a: Int256 = (map[i] << Int256(k)) & (map[i + k] << Int256(j))
                var b: Int256 = (map[i + j - k]) & (map[i + j] << Int256(j - k))
                squares += pop_count(a & b)

    print("Squares: ", squares)

    #print("Overlapping tiles: ", overlaps)
