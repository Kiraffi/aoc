from std.collections import Set
from std.time import perf_counter_ns

comptime FILE_NAME = "input/day06"
comptime ValueType = Int
comptime DataValueType = List[ValueType]
comptime DataType = List[DataValueType]

comptime RowType = List[ValueType]
comptime MapType = List[RowType] 

def get_number(arr: List[UInt8], mut index: Int) -> ValueType:
    var result: ValueType = 0
    while index < len(arr) and arr[index] >= UInt8(ord("0")) and arr[index] <= UInt8(ord("9")):
        result = ValueType(result * 10 + Int(arr[index]) - ord("0"))
        index += 1
    return result 

def parse() raises -> DataType:
    var map = DataType()
    
    for _ in range(3000):
        map.append(DataValueType())

    with open(FILE_NAME, "r") as file:
        var data = file.read_bytes()
        var data_index = 0
        while data_index < len(data):
            var ind = ValueType(get_number(data, data_index))
            while data[data_index] != UInt8(ord("\n")):
                data_index += 1
                var sint = ValueType(get_number(data, data_index))
                if sint not in map[ind]:
                    map[ind].append(sint)

                if ind not in map[sint]:
                    map[sint].append(ind)
            data_index += 1

    return map^

#remove conenction between two nodes
def remove_link(mut map: DataType, v0: ValueType, v1: ValueType) raises:
    _ = map[v0].pop(map[v0].index(v1))
    _ = map[v1].pop(map[v1].index(v0))

def add_row(mut map: MapType):
    map.append(RowType())

def build_first_row(mut data: DataType, mut map: MapType, start_corner: ValueType) raises:

    var edge = data[start_corner][0]
    add_row(map)
    map[0].append(start_corner)
    map[0].append(edge)

    remove_link(data, start_corner, edge)

    var found = True
    while found:
        found = False
        # needs var to make owned type, cant use immmutable ref: for e or mutable ref: for ref e
        for var e in data[edge]:
            #we found neighbour edge or corner piece, only continue if edge (len == 3)
            var connections = len(data[e])
            if connections == 2 or connections == 3:
                found = connections == 3
                map[0].append(e)
                remove_link(data, edge, e)
                edge = e
                break

def build_rest_of_rows(mut data: DataType, mut map: MapType) raises:
    while len(data[map[len(map) - 1][0]]) == 1:
        add_row(map)
        ref curr_row = map[len(map) - 1]
        ref prev_row = map[len(map) - 2]
        for i, v in enumerate(prev_row):
            var cell: ValueType = data[v][0] 
            curr_row.append(cell)
            remove_link(data, v, cell)
            if i > 0:
                remove_link(data, curr_row[i], curr_row[i - 1])

def build_grid(mut data: DataType, mut map: MapType, start_corner: ValueType) raises:
    build_first_row(data, map, start_corner)
    build_rest_of_rows(data, map)




def main() raises:
    var start = perf_counter_ns()

    var data = parse()
    var parsed = perf_counter_ns()

    var map = MapType()

    for i, item in enumerate(data):
        if len(item) == 2:
            build_grid(data, map, i)
            break

    var id1 = (0, 0)
    var id2 = (0, 0)
    var id3 = (0, 0)
    var id2026 = (0, 0)
    for y in range(len(map)):
        for x in range(len(map[y])):
            match map[y][x]:
                case 1: id1 = (x, y)
                case 2: id2 = (x, y)
                case 3: id3 = (x, y)
                case 2026: id2026 = (x, y)

    #print("id1:", id1)
    #print("id2:", id2)
    #print("id3:", id3)
    #print("id2026:", id2026)

    var eq  = lambda(v1: Tuple[Int, Int], v2: Tuple[Int, Int]) -> Bool: v1[0] == v2[0] and v1[1] == v2[1]
    var add = lambda(v1: Tuple[Int, Int], v2: Tuple[Int, Int]) -> Tuple[Int, Int]: (v1[0] + v2[0], v1[1] + v2[1])
    var sub = lambda(v1: Tuple[Int, Int], v2: Tuple[Int, Int]) -> Tuple[Int, Int]: (v1[0] - v2[0], v1[1] - v2[1])

    #var mid_point = (len(map[0]), len(map))

    var orig_id1 = (47, 30)
    var orig_id2 = (29, 59)
    var orig_id3 = (56, 35)

    var vecoffset12 = sub(orig_id2, orig_id1)
    var vecoffset13 = sub(orig_id3, orig_id1)
    var id1id2offset = sub(id2, id1)
    var id1id3offset = sub(id3, id1)
    var id1id2026offset = sub(id2026, id1)

    var mat: Array[Array[Int, 4], 8] = [
        [ 1,  0,  0,  1],
        [ 1,  0,  0, -1],
        [-1,  0,  0,  1],
        [-1,  0,  0, -1],
        [ 0,  1,  1,  0],
        [ 0,  1, -1,  0],
        [ 0, -1,  1,  0],
        [ 0, -1, -1,  0],
    ]

    var mul_mat = lambda(mat: Array[Int, 4], coords: Tuple[Int, Int]) -> Tuple[Int, Int]:
        (
            mat[0] * coords[0] + mat[1] * coords[1],
            mat[2] * coords[0] + mat[3] * coords[1]
        )


    var found = False
    for m in mat:
        if eq(vecoffset12, mul_mat(m, id1id2offset)) and eq(vecoffset13, mul_mat(m, id1id3offset)):
            #print(vecoffset12, " vs ", mul_mat(m, id1id2offset))
            #print(vecoffset13, " vs ", mul_mat(m, id1id3offset))
            id2026 = add(orig_id1, mul_mat(m, id1id2026offset))
            print("id2026: ", id2026[0], ",", id2026[1], sep="")
            found = True
            break

    if not found:
        print("We didnt find an answer")

    var end_t = perf_counter_ns()

    print("Parsing:", Float64(parsed - start) / 1e3, "us")
    print("Process:", Float64(end_t - parsed) / 1e3, "us")
    print("Total benchmark:", Float64(end_t - start) / 1e3, "us")

