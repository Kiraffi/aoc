comptime FILE_NAME = "input/day12"

comptime T_DIR = 1
comptime B_DIR = 2
comptime L_DIR = 4
comptime R_DIR = 8

comptime Recursion_amount = 9

comptime NameList = List[String]
comptime NameIndex = Dict[String, Int]

comptime CountType = Int128


def is_opposite(dir: Int, dir2: Int) -> Bool:
    var diror = dir | dir2
    return diror == (T_DIR | B_DIR) or diror == (L_DIR | R_DIR) 

def get_opposite(dir: Int) -> Int:
    if (dir & (T_DIR | L_DIR)) != 0:
        return dir << 1
    return dir >> 1 

def get_dir_str(dir: Int) -> String:
    if dir == T_DIR: return "T"
    if dir == B_DIR: return "B"
    if dir == L_DIR: return "L"
    if dir == R_DIR: return "R"
    return "UNKNOWN_DIR"

def get_dir_index(dir:Int) -> Int:
    if dir == T_DIR: return 0
    if dir == B_DIR: return 1
    if dir == L_DIR: return 2
    if dir == R_DIR: return 3
    return -1

@fieldwise_init
struct Room(Copyable, Movable, Writable):
    var name: String
    var mundane: List[String]
    var recursive: List[String]
    var width: Int
    var height: Int
    var lt: Array[CountType, Recursion_amount]
    var lr: Array[CountType, Recursion_amount]
    var lb: Array[CountType, Recursion_amount]
    var tr: Array[CountType, Recursion_amount]
    var tb: Array[CountType, Recursion_amount]
    var br: Array[CountType, Recursion_amount]

    def get_len(self, dir: Int, rec: Int) -> CountType:
        if dir & T_DIR != 0:
            if dir & B_DIR != 0: return self.tb[rec]
            if dir & L_DIR != 0: return self.lt[rec]
            if dir & R_DIR != 0: return self.tr[rec]
        if dir & B_DIR != 0:
            if dir & T_DIR != 0: return self.tb[rec]
            if dir & L_DIR != 0: return self.lb[rec]
            if dir & R_DIR != 0: return self.br[rec]
        if dir & L_DIR != 0:
            if dir & T_DIR != 0: return self.lt[rec]
            if dir & B_DIR != 0: return self.lb[rec]
            if dir & R_DIR != 0: return self.lr[rec]
        if dir & R_DIR != 0:
            if dir & T_DIR != 0: return self.tr[rec]
            if dir & B_DIR != 0: return self.br[rec]
            if dir & L_DIR != 0: return self.lr[rec]

        print("not valid dir:", dir)
        return -1


    # pretty print
    def write_to(self, mut writer: Some[Writer]):
        writer.write(self.name,
            ", TL:", self.lt,
            ", TB:", self.tb,
            ", TR:", self.tr,
            ", LR:", self.lr,
            ", LB:", self.lb,
            ", BR:", self.br,
            "\n"
        )
        writer.write("\n".join(self.mundane), "\n")
        writer.write("\n".join(self.recursive), "\n")
        #writer.write("    values: ", self.values, "\n")
        #writer.write(")")
#def main():
#    var pos = Vec3(1.0, 2.0, 3.0)

comptime Rooms = List[Room]

def new_room() -> Room:
    return Room("", List[String](), List[String](), 0, 0, 
        Array[CountType, Recursion_amount](fill=-1), 
        Array[CountType, Recursion_amount](fill=-1),
        Array[CountType, Recursion_amount](fill=-1),
        Array[CountType, Recursion_amount](fill=-1),
        Array[CountType, Recursion_amount](fill=-1),
        Array[CountType, Recursion_amount](fill=-1)
    )

def get_value(room: Room, map: List[List[Int]], x: Int, y: Int) -> Int:
    if x < 0 or x >= len(map[0]) or y < 0 or y >= len(map):
        return -1

    var c = room.mundane[y][byte=x] 
    if c == "#":
        return -1

    return map[y][x]



def flood_fill(mut room: Room, x: Int, y: Int) -> Array[Int, 4]:
    var w = room.mundane[0].byte_length()
    var h = len(room.mundane)
    var flood_map = List[List[Int]]()
    for _ in range(h):
        flood_map.append(List[Int](length = w, fill = -1))

    flood_map[y][x] = 1
    var changed = True
    while changed:
        changed = False
        for yy in range(h):
            for xx in range(w):
                if room.mundane[yy][byte=xx]  == "#":
                    continue
                for d in [(0, -1), (0, 1), (-1, 0), (1, 0)]:
                    var old_value = flood_map[yy][xx]
                    var v = get_value(room, flood_map, xx + d[0], yy + d[1])
                    if v != -1:
                        if old_value == -1 or v + 1 < old_value:
                            flood_map[yy][xx] = v + 1
                            changed = True


    #print("\n".join(room.mundane))
    #for row in room.mundane:
    #    var s = ""
    #    for c in row:
    #        s += String(c).ascii_rjust(2, "0") + " "
    #    print(s)
#
    #print("")
    #for row in flood_map:
    #    var s = ""
    #    for c in row:
    #        s += String(c).ascii_rjust(2, "0") + " "
    #    print(s)
#
    #print("")

    return [
        flood_map[0               ][room.width // 2],
        flood_map[room.height - 1 ][room.width // 2],
        flood_map[room.height // 2][0],
        flood_map[room.height // 2][room.width - 1]
    ]



def fill(mut room: Room):
    debug_assert(room.mundane[0               ][byte=room.width // 2] == '.')
    debug_assert(room.mundane[room.height - 1 ][byte=room.width // 2] == '.')
    debug_assert(room.mundane[room.height // 2][byte=0] == '.')
    debug_assert(room.mundane[room.height // 2][byte= room.width - 1] == '.')
    var v0 = flood_fill(room, 0,               room.height // 2) #start from left
    var v1 = flood_fill(room, room.width // 2, 0) #start from top
    var v2 = flood_fill(room, room.width - 1,  room.height // 2) #start from right
    room.lt[0] = CountType(v0[0])
    room.lr[0] = CountType(v0[3])
    room.lb[0] = CountType(v0[1])

    room.tr[0] = CountType(v1[3])
    room.tb[0] = CountType(v1[1])
    room.br[0] = CountType(v2[1])




def parse() raises -> Tuple[Rooms, NameList, NameIndex]:
    var rooms = Rooms()
    var names = NameList()
    var name_to_index = NameIndex() 
    var curr_room: Room

    with open(FILE_NAME, "r") as file:

        var lines = file.read().splitlines()
        var line_index = 0
        while line_index < len(lines) - 1:
            var w = 0
            var h = 0
            curr_room = new_room()
            curr_room.name = String(lines[line_index][byte=6])
            name_to_index[curr_room.name] = len(names)
            names.append(curr_room.name)

            line_index += 2
            while lines[line_index].byte_length() > 0:
                curr_room.recursive.append(String(lines[line_index]))
                w = max(w, lines[line_index].byte_length())
                line_index += 1
                h += 1
            line_index += 1
            while lines[line_index].byte_length() > 0:
                curr_room.mundane.append(String(lines[line_index]))
                line_index += 1
            curr_room.width = w
            curr_room.height = h
            fill(curr_room)
            #print(curr_room)
            rooms.append(curr_room^)

            line_index += 2

    return (rooms^, names^, name_to_index^)


def print_room_connections(var rooms: Rooms, rec: Int):
    var dirs = [T_DIR, B_DIR, L_DIR, R_DIR]

    for r in rooms:
        for r2 in rooms:
            print(r.name, " - ", r2.name)
            for d in dirs:
                for d2 in dirs:
                    if d == d2:
                        continue
                    var r_len = r.get_len(d | d2, rec)
                    if r_len <= 0:
                        continue


                    for d3 in dirs:
                        var opposite = get_opposite(d2)
                        # our opposite direction.
                        if d3 == opposite:
                            continue
                        var r2_len = r2.get_len(opposite | d3, rec)
                        if r2_len <= 0:
                            continue
                        var s = get_dir_str(d)
                        s += "1"
                        s += get_dir_str(d2)
                        s += " "
                        s += get_dir_str(opposite)
                        s += "2"
                        s += get_dir_str(d3)
                        s += " = "
                        s += String(r_len + r2_len)
                        print(s)



def flood_fill_room(mut rooms: Rooms, room_index: Int, names: NameList, name_to_index:NameIndex, start_x: Int, start_y: Int, start_dir: Int, rec: Int) raises -> Tuple[CountType, CountType, CountType, CountType]:
    ref room = rooms[room_index]
    comptime RoomFloodMap = List[List[Array[CountType, 4]]]
    var flood_map = RoomFloodMap()
    for _ in range(room.height):
        flood_map.append(List[Array[CountType, 4]]())
        ref row = flood_map[len(flood_map) - 1]
        for _ in range(room.width):
            row.append([-1, -1, -1, -1])
    
    #x, y, dir, length
    var floods = List[Tuple[Int, Int, Int, CountType]]()
    floods.append((start_x, start_y, start_dir, CountType(0)))

    var top = CountType(-1)
    var left = CountType(-1)
    var right = CountType(-1)
    var bottom = CountType(-1)
    var update_l = lambda(old_value: CountType, new_value: CountType) -> CountType: new_value if (old_value == -1 or new_value < old_value) else old_value

    var index = 0
    while index < len(floods):
        var data = floods[index].copy()
        index += 1
        var x = data[0]
        var y = data[1]
        var data_l = data[3]
        if x == -1 and y == room.width // 2:
            left = update_l(left, data_l)
        if x == room.width and y == room.width // 2:
            right = update_l(right, data_l)
        if x == room.height // 2 and y == -1:
            top = update_l(top, data_l)
        if x == room.height // 2 and y == room.height:
            bottom = update_l(bottom, data_l)

        if x < 0 or y < 0 or x >= room.width or y >= room.height:
            continue 
        var opposite_dir = get_opposite(data[2])
        for d in [(T_DIR, 0, -1), (B_DIR, 0, 1), (L_DIR, -1, 0), (R_DIR, 1, 0)]:
            if opposite_dir == d[0]: continue
            var tmp_room_name = room.recursive[y][byte=x]
            var tmp_room_index = name_to_index[String(tmp_room_name)]
            ref tmp_room = rooms[tmp_room_index]

            var l = tmp_room.get_len(opposite_dir | d[0], rec)
            if l == -1: continue
            var d_index = get_dir_index(d[0])
            var new_l = l + data_l
            if flood_map[y][x][d_index] != -1 and flood_map[y][x][d_index] <= new_l:
                continue
            flood_map[y][x][d_index] = new_l
            floods.append((x + d[1], y + d[2], d[0], new_l))

    #for row in flood_map:
    #    print(row)
    return (top, bottom, left, right)



    #print("top:", top, "bottom:", bottom, "left:", left, "right:", right)








def try_room(rooms: Rooms, room: Room, names: NameList, name_to_index:NameIndex, rec: Int) raises:
    
    var index = 0
    print("Room:", room.name)
    print("Top row Top to left, top to bottom, top to right")
    for x in room.recursive[0]:
        var room_index = name_to_index[String(x)]
        ref tmp_room = rooms[room_index]
        var l0 = tmp_room.get_len(T_DIR | L_DIR, rec)
        var l1 = tmp_room.get_len(T_DIR | B_DIR, rec)
        var l2 = tmp_room.get_len(T_DIR | R_DIR, rec)
        if index != room.width // 2:
            debug_assert(l0 == -1 and l1 == -1 and l2 == -1)
        print(index, ":", l0, l1, l2)
        index += 1

    index = 0
    print("Bottom row bot to left, bot to top, bot to right")
    for x in room.recursive[room.height - 1]:
        var room_index = name_to_index[String(x)]
        ref tmp_room = rooms[room_index]
        var l0 = tmp_room.get_len(B_DIR | L_DIR, rec)
        var l1 = tmp_room.get_len(B_DIR | T_DIR, rec)
        var l2 = tmp_room.get_len(B_DIR | R_DIR, rec)
        if index != room.width// 2:
            debug_assert(l0 == -1 and l1 == -1 and l2 == -1)
        print(index, ":", l0, l1, l2)
        index += 1



    index = 0
    print("Left col left to top, left to right, left to down")
    for r in room.recursive:
        var x = r[byte=0]
        var room_index = name_to_index[String(x)]
        ref tmp_room = rooms[room_index]
        var l0 = tmp_room.get_len(L_DIR | T_DIR, rec)
        var l1 = tmp_room.get_len(L_DIR | R_DIR, rec)
        var l2 = tmp_room.get_len(L_DIR | B_DIR, rec)
        if index != room.height // 2:
            debug_assert(l0 == -1 and l1 == -1 and l2 == -1)
        print(index, ":", l0, l1, l2)
        index += 1

    index = 0
    print("Right col right to top, right to left, right to down")
    for r in room.recursive:
        var x = r[byte=room.width - 1]
        var room_index = name_to_index[String(x)]
        ref tmp_room = rooms[room_index]
        var l0 = tmp_room.get_len(R_DIR | T_DIR, rec)
        var l1 = tmp_room.get_len(R_DIR | L_DIR, rec)
        var l2 = tmp_room.get_len(R_DIR | B_DIR, rec)
        if index != room.height // 2:
            debug_assert(l0 == -1 and l1 == -1 and l2 == -1)
        print(index, ":", l0, l1, l2)
        index += 1
    pass

def main() raises:

    var data = parse()
    var rooms = data[0].copy()
    var names = data[1].copy()
    var name_to_index = data[2].copy()
    #print("parsed")
    #print_room_connections(rooms^)
    #for r in rooms:
    #    try_room(rooms, r, names, name_to_index)
    try_room(rooms, rooms[0], names, name_to_index, 0)
    #flood_fill_room(rooms, rooms[0], names, name_to_index, 0,   9, R_DIR)
    #flood_fill_room(rooms, rooms[0], names, name_to_index, 18,  9, L_DIR)
    #flood_fill_room(rooms, rooms[0], names, name_to_index, 9,   0, B_DIR)
    #flood_fill_room(rooms, rooms[0], names, name_to_index, 9,  18, T_DIR)
    for j in range(Recursion_amount - 1):
        for i in range(len(rooms)):
            var v0 = flood_fill_room(rooms, i, names, name_to_index, 0,                  rooms[i].height // 2, R_DIR, j)
            var v1 = flood_fill_room(rooms, i, names, name_to_index, rooms[0].width - 1, rooms[i].height // 2, L_DIR, j)
            var v2 = flood_fill_room(rooms, i, names, name_to_index, 9,                  0,                    B_DIR, j)

            rooms[i].lt[j + 1] = v0[0] #top
            rooms[i].lb[j + 1] = v0[1] #bottom
            rooms[i].lr[j + 1] = v0[3] #right

            rooms[i].tr[j + 1] = v1[0] #top
            rooms[i].br[j + 1] = v1[1] #bottom

            rooms[i].tb[j + 1] = v2[1] #bottom
        try_room(rooms, rooms[0], names, name_to_index, j + 1)

    var t = name_to_index["T"]
    var final = flood_fill_room(rooms, t, names, name_to_index, 0, rooms[t].height // 2, R_DIR, Recursion_amount - 1)
    print("Left to right", final[3] - 1)

