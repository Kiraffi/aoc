comptime FILE_NAME = "input/day11"

comptime AccType = Int128


comptime OP_ADD = 0
comptime OP_SUB = 1 # first bit determines add or sub
comptime OP_IF = 2  # second bit determines if
comptime OP_GT = 4  # third bit greater than
comptime OP_LT = 8  # fourth bit less than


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
            
            print(line,"vs:",expr)
            exprs.append(expr)

    return exprs^


def main() raises:

    var expressions = parse()
    var acc = AccType(2026)

    for expr in expressions:
        print(expr)
        if expr[0] & OP_GT != 0:
            if acc <= expr[2]:
                continue
        elif expr[0] & OP_LT != 0:
            if acc >= expr[2]:
                continue
        if expr[0] & OP_SUB != 0:
            acc = expr[1] - acc
        else:
            acc += expr[1]
        print(acc)
    
    print("Accumulator:", acc)