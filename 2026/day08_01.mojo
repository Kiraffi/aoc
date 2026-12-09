from std.collections import Set

comptime FILE_NAME = "input/day08"

#seed, start len
def parse() raises -> Tuple[String, Int, Int]:
    var seed: String
    var start: Int
    var length: Int
    with open(FILE_NAME, "r") as file:
        var lines = file.read().splitlines()
        seed = String(lines[0].split(": ")[1])
        start = Int(lines[1].split(": ")[1])
        length = Int(lines[2].split(": ")[1])

    return (seed, start, length)

def main() raises:

    var data = parse()
    var s = data[0]
    var start: Int = data[1] - 1
    var length: Int = data[2]
    var index = 1
    while s.byte_length() < start + length:
        var part = String(s[byte=index - 1 : index + index - 1])
        for c in part.codepoint_slices_reversed():
            s += c
        index += 1
    
    print("Str:", s[byte=start:start + length] , sep = " ")

    
