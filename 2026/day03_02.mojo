from std.bit import pop_count

def main() raises:
    var map = List[Int256]()

    with open("input/day03", "r") as file:
        for line in file.read().splitlines():
            var value: Int256 = 0
            for ch in line: value = (value  << Int256(1)) | Int256(1 if ch == "#" else 0)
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
