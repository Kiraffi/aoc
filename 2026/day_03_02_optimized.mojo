#compile with mojo build -O3 -D ASSERT=none day_03_02_optimized.mojo && time ./day_03_02_optimized

from std.bit import pop_count
from std.time import perf_counter_ns
from std.memory import bitcast

comptime Counts = SIMD[DType.uint64, 4]

@always_inline
def count_bits(value: UInt256) -> Counts:
    return pop_count(bitcast[DType.uint64, 4](value))

def read_map(path: String) raises -> List[UInt256]:
    var rows = List[UInt256](capacity=141)
    var value: UInt256 = 0

    with open(path, "r") as file:
        for ch in file.read_bytes():
            if ch == 10:
                rows.append(value)
                value = 0
            elif ch != 13:
                value = (value << UInt256(1)) | UInt256(ch == 35)

    return rows^

def main() raises:
    var start = perf_counter_ns()
    var map = read_map("input/day03")

    var parsed = perf_counter_ns()
    var n = len(map)
    var squares = Counts(0)

    var top_right = List[UInt256](capacity=n)
    var bottom_right = List[UInt256](capacity=n)

    for _ in range(n):
        top_right.append(0)
        bottom_right.append(0)

    for r in range(n - 1):
        var value = map[r]

        # Precompute shifts of the current row.
        for s in range(n):
            top_right[s] = value
            value <<= UInt256(1)

        # Prepare reusable bottom-right corners.
        for d in range(1, n - r):
            bottom_right[d] = map[r + d] << UInt256(d)

        # Count squares sharing the same top-right row.
        for k in range(r + 1):
            var i = r - k
            var tl = map[i] << UInt256(k)

            for d in range(1, n - r):
                var tr = top_right[k + d]
                var bl = map[i + d]
                var br = bottom_right[d]

                squares += count_bits(tl & tr & bl & br)

    var total = squares.reduce_add()
    var stop = perf_counter_ns()

    print("Squares:", total)
    print("Parsing:", Float64(parsed - start) / 1e3, "us")
    print("Computation:", Float64(stop - parsed) / 1e3, "us")
    print("Total:", Float64(stop - start) / 1e3, "us")
