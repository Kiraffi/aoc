#compile with mojo build -O3 -D ASSERT=none day_03_02_optimized.mojo && time ./day_03_02_optimized

from std.bit import pop_count, bit_reverse, count_trailing_zeros
from std.time import perf_counter_ns
from std.memory import bitcast, pack_bits
from std.algorithm.functional import vectorize

comptime BLOCK = 64
comptime UNROLL = 8

comptime RUNS = 20000
comptime WARMUP = 1000

comptime Counts = SIMD[DType.uint64, 4]


@always_inline
def count_bits(tl: UInt256, tr: UInt256, bl: UInt256, br: UInt256) -> Counts:
    return pop_count(
        bitcast[DType.uint64, 4](tl) &
        bitcast[DType.uint64, 4](tr) &
        bitcast[DType.uint64, 4](bl) &
        bitcast[DType.uint64, 4](br)
    )


def read_map(path: String) raises -> List[UInt256]:
    var rows = List[UInt256](capacity=141)

    with open(path, "r") as file:
        var data = file.read_bytes()
        var ptr = data.unsafe_ptr()
        var start = 0

        while start < len(data):
            var end = data.try_index(10, start).or_else(len(data))
            var value: UInt256 = 0

            @always_inline
            def decode[width: Int](idx: Int) {imm, mut value}:
                var chars = ptr.unsafe_load[width=width](start + idx)
                var bits = bit_reverse(pack_bits(chars.eq(35)))

                value = (value << UInt256(width)) | UInt256(bits)

            vectorize[BLOCK](end - start, decode)

            rows.append(value)
            start = end + 1

    return rows^


@no_inline
def count_squares(map: List[UInt256]) -> UInt64:
    var n = len(map)
    var squares = Counts(0)

    var top_right = List[UInt256](capacity=n)
    var bottom_right = List[UInt256](capacity=n)

    for _ in range(n):
        top_right.append(0)
        bottom_right.append(0)

    for r in range(n - 1):
        var value = map[r]
        var end = n - r

        # Prepare shifted top-right masks.
        for s in range(n):
            top_right[s] = value
            value <<= UInt256(1)

        # Prepare reusable bottom-right masks.
        for d in range(1, end):
            bottom_right[d] = map[r + d] << UInt256(d)

        # Count squares sharing the same top-right row.
        for k in range(r + 1):
            var i = r - k
            var tl = map[i] << UInt256(k)

            @always_inline
            def count_candidate[width: Int](idx: Int) {imm, mut squares}:
                var d = idx + 1

                squares += count_bits(
                    tl,
                    top_right[k + d],
                    map[i + d],
                    bottom_right[d]
                )

            vectorize[1, unroll_factor=UNROLL](
                end - 1, count_candidate
            )

    return squares.reduce_add()


def main() raises:
    var start = perf_counter_ns()
    var map = read_map("input/day03")
    var parsed = perf_counter_ns()

    var checksum: UInt64 = 0

    # Warmup.
    for _ in range(WARMUP):
        checksum += count_squares(map)

    # Benchmark.
    var t0 = perf_counter_ns()

    for _ in range(RUNS):
        checksum += count_squares(map)

    var elapsed = perf_counter_ns() - t0

    print("Squares:", checksum // UInt64(RUNS + WARMUP))
    print("Checksum:", checksum)
    print("Runs:", RUNS)
    print("Parsing:", Float64(parsed - start) / 1e3, "us")
    print("Average:", Float64(elapsed) / RUNS / 1e3, "us")
    print("Total benchmark:", Float64(elapsed) / 1e6, "ms")
