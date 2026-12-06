from std.collections import Set

comptime FILE_NAME = "input/day06"
comptime ValueType = Int
comptime DataValueType = List[ValueType]
comptime DataType = Dict[ValueType, DataValueType]

comptime RowType = List[ValueType]
comptime MapType = List[RowType] 


def parse() raises -> DataType:
    var map = DataType()
    with open(FILE_NAME, "r") as file:
        for line in file.read().splitlines():
            var l = line.replace("-", " ").replace(",", " ")
            var splits = l.split()
            var ind = ValueType(splits[0])
            
            if ind not in map:
                map[ind] = DataValueType()
            
            for s in splits[1:]:
                var sint = ValueType(s)
                if sint not in map[ind]:
                    map[ind].append(sint)

                if sint not in map:
                    map[sint] = DataValueType()
                if ind not in map[sint]:
                    map[sint].append(ind)

    return map^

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
            if len(data[e]) == 3:
                found = True
                map[0].append(e)
                remove_link(data, edge, e)
                edge = e
                #print(edge, e, data[edge])
                break
            if len(data[e]) == 2:
                map[0].append(e)
                remove_link(data, edge, e)
                break

def fill_row(mut data: DataType, mut map: MapType) raises:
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

    while len(data[map[len(map) - 1][0]]) == 1:
        fill_row(data, map)

def main() raises:

    var data = parse()

    var map = MapType()

    for item in data.items():
        if len(item.value) == 2:
            build_grid(data, map, item.key)
            break

    ref row = map[len(map) / 2]
    var cell = row[len(row) / 2]

    print("Mid value:", cell)

    
