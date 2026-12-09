from std.collections import Set
from std.math import sqrt

comptime FILE_NAME = "input/day08"

comptime NUM_TYPE = UInt128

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


def get_sum(v: NUM_TYPE) -> NUM_TYPE:
    return NUM_TYPE(v * v + v) / NUM_TYPE(2) 

def solve_minimal(v: NUM_TYPE) -> NUM_TYPE:
    var p0: NUM_TYPE = 0
    var p1: NUM_TYPE = v + 1
    while p1 - p0 > 1:
        var p = p0 + (p1 - p0) / NUM_TYPE(2)

        if get_sum(p) <= v:
            p0 = p
        else:
            p1 = p

    return p0


def get_index(v_start: NUM_TYPE, target_under: NUM_TYPE) -> NUM_TYPE:
    var v = v_start
    while v >= target_under:
        var x = v - target_under
        var p = solve_minimal(x)
        var v1 = get_sum(p + 1)
        v = p + v1 - x - 1
    return v

def main() raises:
    var data = parse()
    var s = data[0]
    var start: NUM_TYPE = NUM_TYPE(data[1]) + NUM_TYPE(100000000000000)
    var length: NUM_TYPE = NUM_TYPE(data[2])

    var new_str = ""

    for i in range(start, start + length):
        new_str += s[byte=Int(get_index(i - 1, NUM_TYPE(s.byte_length())))] 

    print("Str:", new_str , sep = " ")

    
