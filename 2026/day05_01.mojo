from std.collections import Set

struct Op:
    comptime OP_NUM = 0
    comptime OP_MUL = 1
    comptime OP_DIV = 2
    comptime OP_REPLACE = 3
    comptime OP_OCT = 4
    comptime OP_BACK = 5
    comptime OP_COUNT = 6

comptime NumType = Int64

comptime OpType = Tuple[NumType, NumType, NumType]


def print_op(op: OpType, depth: NumType) -> String:
    var s = ""
    for _ in range(depth):
        s += "    "

    match(op[0]):
        case Op.OP_NUM:     s += "OP_NUM:"
        case Op.OP_MUL:     s += "OP_MUL:"
        case Op.OP_DIV:     s += "OP_DIV:"
        case Op.OP_REPLACE: s += "OP_REPLACE:"
        case Op.OP_OCT:     s += "OP_OCT:"
        case Op.OP_BACK:    s += "OP_BACK:"


    return s + String(op[1]) + ", " + String(op[2])

def oct(v: NumType) -> NumType:
    var result:NumType = 0
    var number:NumType = v
    var mul:NumType = 1

    while number > 0:
        var reminder =  number % 8
        result += reminder * mul
        number //= 8
        mul *= 10
    return result

def replace(v: NumType, a: NumType, b: NumType) -> NumType:
    if v == 0 and a == 0:
        return b
    
    var result:NumType = 0
    var number:NumType = v
    var mul:NumType = 1

    while number > 0:
        var reminder = number % 10
        if reminder == a:
            reminder = b
        result += reminder * mul
        mul *= 10
        number //= 10
    return result



def parse(op: OpType, value: NumType, depth: NumType) -> NumType:
    var new_value = value
    match(op[0]):
        case Op.OP_NUM: new_value = value * 10 + op[1]
        case Op.OP_MUL: new_value = value * op[1]
        case Op.OP_DIV: new_value = value // op[1]
        case Op.OP_REPLACE: new_value = replace(value, op[1], op[2])
        case Op.OP_OCT: new_value = oct(value)
        case Op.OP_BACK: new_value = value // 10

    #print(print_op(op, depth), "| ", "orig:", value, ", new:", new_value)

    return new_value


def walk(ops: List[OpType], value: NumType, depth: NumType, mut set: Set[NumType]):
    set.add(value)
    if depth >= 3:
        return 

    for op in ops:
        var v = parse(op, value, depth)
        if v != value:
            walk(ops, v, depth + 1, set)


def main() raises:

    var ops: List[OpType] = []
    var asU8 = lambda (s: String) -> UInt8: UInt8(ord(s))
    var parse_num = lambda (val: UInt8) -> NumType: NumType(val) - NumType(ord("0"))
    with open("input/day05", "r") as file:
        for line in file.read().splitlines():
            var byts = List[UInt8](line.bytes())
            var start = 0
            while start < len(byts) and start >= 0:
                #byts.index throws....
                start = byts.try_index(asU8("["), start).or_else(-1)
                if start == -1:
                    break
                
                var end = byts.try_index(asU8("]"), start).or_else(-1)
                if end == -1:
                    break
                
                var content = byts[start + 1: end]
                if len(content) > 1:
                    match chr(Int(content[0])):
                        case '*': ops.append((NumType(Op.OP_MUL), parse_num(content[1]), NumType(0)))
                        case '/': ops.append((NumType(Op.OP_DIV), parse_num(content[1]), NumType(0)))
                        case 'o': ops.append((NumType(Op.OP_OCT), NumType(0), NumType(0)))
                        case 'b': ops.append((NumType(Op.OP_BACK), NumType(0), NumType(0)))
                        case _: ops.append((NumType(Op.OP_REPLACE), parse_num(content[0]), parse_num(content[3])))
                else:
                    ops.append((NumType(Op.OP_NUM), parse_num(content[0]), NumType(0)))

                start = start + 1

    var set = Set[NumType]()
    walk(ops, 0, 0, set)

    var sums: NumType = 0
    for s in set:
        sums += s

    print("Sum:", sums)

    
