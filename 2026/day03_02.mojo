from std.bit import pop_count

def main() raises:
    var map = List[Int256]()

    with open("input/day03", "r") as file:
        for line in file.read().splitlines():
            var value: Int256 = 0
            for ch in line: value = (value  << Int256(1)) | Int256(1 if ch == "#" else 0)
            map.append(value)

    var squares: Int256 = 0
    #k = rotation, i = row offset from top to bottom, j = size of square
    for k in range(0, len(map) - 1):
        for i in range(0, len(map) - k):
            for j in range(k + 1, len(map) - i):
                var tl: Int256 = (map[i] << Int256(k))
                var tr: Int256 = (map[i + k] << Int256(j))
                var bl: Int256 = (map[i + j - k])
                var br: Int256 = (map[i + j] << Int256(j - k))
                squares += pop_count(tl & tr & bl & br)

    print("Squares: ", squares)
