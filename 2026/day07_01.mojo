from std.collections import Set

comptime FILE_NAME = "input/day07"
comptime ValueType = Int
comptime DataValueType = List[ValueType]
comptime DataType = Dict[ValueType, DataValueType]

comptime RowType = List[ValueType]
comptime MapType = List[RowType] 

comptime Coord = Tuple[Int, Int]
#op, from, coord
comptime Op = Tuple[Int, Int, Coord]

comptime Op_At = 1
comptime Op_From = 2
comptime Op_Between = 3

comptime OpDict = Dict[Int, Op]
comptime NameDict = Dict[String, Int]

def try_add_name(mut names: NameDict, name: String) raises -> Int:
    if String(name) not in names:
        names[String(name)] = len(names)
    return names[name]
    
def parse_coord(s: String) raises -> Coord:
    var splits = s.split(',')
    return (Int(splits[0]), Int(splits[1]))

def get_between(a: Coord, b: Coord) -> Coord:
    return ((a[0] + b[0]) // 2, (a[1] + b[1]) // 2)

def add_vector(a: Coord, b: Coord) -> Coord:
    return ((a[0] + b[0]), (a[1] + b[1]))


def parse() raises -> Tuple[OpDict, NameDict]:
    var ops = OpDict()
    var names = NameDict()
    with open(FILE_NAME, "r") as file:
        for line in file.read().splitlines():
            var splits = line.split()
            var name = String(splits[0])
            var name_index = try_add_name(names, name)
            
            match splits[2][byte=0]:
                case 'a':
                    ops[name_index] = (Op_At, 0, parse_coord(String(splits[3])))
                case 'b':
                    ops[name_index] = (
                        Op_Between,
                        0,
                        (
                            try_add_name(names, String(splits[3])),
                            try_add_name(names, String(splits[5]))
                        )
                    )
                case _:
                    ops[name_index] = (
                        Op_From,
                        try_add_name(names, String(splits[4])),
                        parse_coord(String(splits[2]))
                    )
    return (ops^, names^)


def main() raises:

    var data = parse()
    ref ops = data[0]
    ref names = data[1]
    var shovel_name_index = names["SHOVEL"]
    while ops[shovel_name_index][0] != Op_At:
        for ref item in ops.items():
            match Int(item.value[0]):
                case == Op_From:
                    #print("from: ", item.value[1])
                    if item.value[1] not in ops:
                        continue
                    var a = ops[item.value[1]]
                    if a[0] == Op_At:
                        item.value[0] = Op_At
                        item.value[2] = add_vector(item.value[2], a[2])
                case == Op_Between:
                    if item.value[2][0] not in ops:
                        continue
                    if item.value[2][1] not in ops:
                        continue
                    var a = ops[item.value[2][0]]
                    var b = ops[item.value[2][1]]
                    if a[0] == Op_At and b[0] == Op_At:
                        item.value[0] = Op_At
                        item.value[2] = get_between(a[2], b[2])
                case _:
                    pass
    
    print("SHOVEL:", ops[shovel_name_index][2][0], ",", ops[shovel_name_index][2][1], sep = "")

    
