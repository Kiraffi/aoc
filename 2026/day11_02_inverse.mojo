from std.collections import Set

comptime FILE_NAME = "input/day11"

comptime AccType = Int128





comptime OP_ADD = 1
comptime OP_SUB = 2  # first bit determines add or sub
comptime OP_IF =  4  # second bit determines if
comptime OP_GT =  8  # third bit greater than
comptime OP_LT = 16  # fourth bit less than


# op, value0, if-value
comptime Expression = Tuple[Int, AccType, AccType]
comptime Expressions = List[Expression]

def parse_number(s: StringSpan) -> AccType:
    var result = AccType()

    var is_number = lambda(b: Int) -> Bool: b >= ord('0') and b <= ord('9') 

    var s1 = s
    var sign = False
    match s1[byte=0]:
        case '-':
            sign = True
            s1 = s[byte=1:]

        case '+':
            s1 = s[byte=1:]

    for b in s1.bytes():
        if not is_number(Int(b)):
            break
        var number = Int(b) - ord('0')
        result = result * AccType(10) + AccType(number)
    if sign:
        result = -result    
    return result



def parse() raises -> Expressions:
    var exprs = Expressions()

    with open(FILE_NAME, "r") as file:
        for line in file.read().splitlines():
            var r_side = line.split(" = ")[1]
            var ifs = line.split(" if ")
            var expr = Expression()
            ref expr_type = expr[0]
            if r_side[byte=0] == 'a':
                expr_type = OP_ADD
                expr[1] = parse_number(r_side[byte=6:])
            else:
                expr_type = OP_SUB
                expr[1] = parse_number(r_side)

            if len(ifs) == 2:
                expr_type |= OP_IF
                expr_type |= OP_GT if ifs[1][byte=4] == '>' else OP_LT
                expr[2] = parse_number(ifs[1][byte=6:])
            
            #print(line,"vs:",expr)
            exprs.append(expr)

    return exprs^

@fieldwise_init
struct NumberRange(Copyable, Movable, Writable):
    var left: AccType
    var right: AccType
    var orig_left: AccType
    var orig_right: AccType
    var flipped: Bool


def handle_add_sub(expr: Expression, mut value: NumberRange):
    if expr[0] & OP_SUB != 0:
        value.left = expr[1] - value.left
        value.right = expr[1] - value.right
        value.flipped = ~value.flipped
    elif expr[0] & OP_ADD != 0:
        value.left += expr[1]
        value.right += expr[1]
    #print("add_sub: ", expr[0], value.left, value.right)

def main() raises:

    var expressions = parse()
    var marks = List[NumberRange]()

    comptime Start_number = AccType(1000000000)

    marks.append(NumberRange(-Start_number,Start_number, -Start_number, Start_number, False))
    #var acc = AccType(2026)

    for expr in expressions:
        #print(expr)
        var index = 0
        while index < len(marks):
            if len(marks) > 100000:
                print(len(marks))
                break


            if expr[0] & OP_GT != 0:
                if marks[index].left <= expr[2] and marks[index].right <= expr[2]:
                    index += 1
                    continue
                elif marks[index].left > expr[2] and marks[index].right > expr[2]:
                    pass

                elif marks[index].left <= expr[2] and marks[index].right > expr[2]:
                    var new_mark = marks[index].copy()
                    var offset = expr[2] - new_mark.right 
                    new_mark.orig_right += -offset if new_mark.flipped else offset
                    new_mark.right += offset
                    marks.append(new_mark^)

                    var old_offset = expr[2] + 1 - marks[index].left
                    marks[index].orig_left += -old_offset if marks[index].flipped else old_offset                    
                    marks[index].left += old_offset

                elif marks[index].left > expr[2] and marks[index].right <= expr[2]:
                    var new_mark = marks[index].copy()
                    var offset = expr[2] - new_mark.left 
                    new_mark.orig_left += -offset if new_mark.flipped else offset
                    new_mark.left += offset
                    marks.append(new_mark^)

                    var old_offset = (expr[2] + 1) - marks[index].right
                    marks[index].orig_right += -old_offset if marks[index].flipped else old_offset                    
                    marks[index].right += old_offset

            elif expr[0] & OP_LT != 0:
                if marks[index].left >= expr[2] and marks[index].right >= expr[2]:
                    index += 1
                    continue
                elif marks[index].left < expr[2] and marks[index].right < expr[2]:
                    pass

                elif marks[index].left >= expr[2] and marks[index].right < expr[2]:
                    var new_mark = marks[index].copy()
                    var offset = expr[2] - new_mark.right 
                    new_mark.orig_right += -offset if new_mark.flipped else offset
                    new_mark.right += offset
                    marks.append(new_mark^)


                    var old_offset = (expr[2] - 1) - marks[index].left
                    marks[index].orig_left += -old_offset if marks[index].flipped else old_offset                    
                    marks[index].left += old_offset

                elif marks[index].left < expr[2] and marks[index].right >= expr[2]:
                    var new_mark = marks[index].copy()
                    var offset = expr[2] - new_mark.left 
                    new_mark.orig_left += -offset if new_mark.flipped else offset
                    new_mark.left += offset
                    marks.append(new_mark^)

                    var old_offset = (expr[2] - 1) - marks[index].right
                    marks[index].orig_right += -old_offset if marks[index].flipped else old_offset                    
                    marks[index].right += old_offset
            
            handle_add_sub(expr, marks[index])
            index += 1

    
    comptime Target = 2026

    var results = Set[AccType]()

    for r in marks:
        #print(r.left, r.right, r.flipped)
        if r.left <= Target and r.right >= Target and r.flipped == False:
            var offset = Target - r.right
            results.add(r.orig_right + offset)
        elif r.left >= Target and r.right <= Target and r.flipped == True:
            var offset = Target - r.right
            results.add(r.orig_right - offset)

    #when its List we can sort and join
    #sort(results)
    #print(", ".join(results))
    print("Unique numbers:", len(results))
        
    #print("Accumulator:", acc)