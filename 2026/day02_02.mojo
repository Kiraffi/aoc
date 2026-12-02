struct Color(Equatable, ImplicitlyCopyable, Copyable, Movable, Intable):
    var value: Int
    comptime RED = Color(0)
    comptime ORANGE = Color(1)
    comptime YELLOW = Color(2)
    comptime GREEN = Color(3)
    comptime BLUE = Color(4)
    comptime VIOLET = Color(5)
    comptime COUNT = Color(6)

    def __init__(out self, value: Int):
        self.value = value

    def __eq__(self, other: Self) -> Bool:
        return self.value == other.value

    def __ne__(self, other: Self) -> Bool:
        return not (self == other)

    def __int__(self) -> Int:
        return self.value

def main() raises:
#    
    var file = open("input/day02", "r")

    var colors = List[Color]()

    var color_counts = [0 for _ in range(Color.COUNT.value)]

    for ch in file.read_bytes():
        match chr(Int(ch)):
            case 'r':
                color_counts[Int(Color.RED)] += 1 
            case 'o':
                color_counts[Int(Color.ORANGE)] += 1 
            case 'y':
                color_counts[Int(Color.YELLOW)] += 1 
            case 'g':
                color_counts[Int(Color.GREEN)] += 1 
            case 'b':
                color_counts[Int(Color.BLUE)] += 1 
            case 'v':
                color_counts[Int(Color.VIOLET)] += 1 
    file.close()

    var distance = 0
    var previous = Color.RED
    var current = Color.RED


    while any(color_counts):
        if color_counts[Int(current)] > 0:
            if previous != current:
                var diff = (Int(Color.COUNT) + Int(previous) - Int(current)) % Int(Color.COUNT)
                distance += Int(Color.COUNT) - diff
                previous = current
                color_counts[Int(current)] -= 1    
            distance += Int(Color.COUNT) * color_counts[Int(current)]
            color_counts[Int(current)] = 0
        current = Color((Int(current) + Int(Color.COUNT) - 1) % Int(Color.COUNT))


    print ("Distance traveled: ", distance)
#    except e:
#        print("\nre-raised error:", e)
    