#compile with mojo build -O3 -D ASSERT=none day_03_02_optimized.mojo && time ./day_03_02_optimized

from std.bit import pop_count, bit_reverse, count_trailing_zeros
from std.time import perf_counter_ns
from std.memory import bitcast, pack_bits

comptime Counts = SIMD[DType.uint64, 4]

@always_inline
def count_bits(value: UInt256) -> Counts:
    return pop_count(bitcast[DType.uint64, 4](value))

from std.bit import bit_reverse, count_trailing_zeros
from std.memory import pack_bits

comptime BLOCK = 32

@always_inline
def decode_block(chars: SIMD[DType.uint8, BLOCK]) -> Tuple[UInt256, Int]:
    var newline = pack_bits(chars.eq(10))
    var bits = bit_reverse(pack_bits(chars.eq(35)))
    var count = BLOCK if newline == 0 else Int(count_trailing_zeros(newline))

    return (UInt256(bits) >> UInt256(BLOCK - count), count)


def read_map(path: String) raises -> List[UInt256]:
    var rows = List[UInt256](capacity=141)
    var value: UInt256 = 0

    with open(path, "r") as file:
        var data = file.read_bytes()
        var length = len(data)

        # Pad the input to allow full SIMD loads at the end.
        for _ in range(BLOCK):
            data.append(10)

        var ptr = data.unsafe_ptr()
        var i = 0

        while i < length:
            var bits, count = decode_block(ptr.unsafe_load[width=BLOCK](i))

            value = (value << UInt256(count)) | bits
            i += count

            #we encountered new line, so will add the line
            if count < BLOCK:
                rows.append(value)
                value = 0
                i += 1

        # Handle a final row ending exactly at a block boundary.
        if length > 0 and data[length - 1] != 10 and i == length:
            rows.append(value)

    return rows^

def main() raises:
    var start = perf_counter_ns()
    var map = read_map("input/day03")
    #var map = read_map("input/day03")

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
