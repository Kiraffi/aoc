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


    for ch in file.read_bytes():
        match chr(Int(ch)):
            case 'r':
                colors.append(Color.RED) 
            case 'o':
                colors.append(Color.ORANGE) 
            case 'y':
                colors.append(Color.YELLOW) 
            case 'g':
                colors.append(Color.GREEN) 
            case 'b':
                colors.append(Color.BLUE) 
            case 'v':
                colors.append(Color.VIOLET) 
    file.close()

    var current_index = 0
    for c in colors:
        current_index += 1
        while c != Color(current_index % Int(Color.COUNT)):
            current_index += 1
        

    print ("Distance traveled: ", current_index)
#    except e:
#        print("\nre-raised error:", e)
    