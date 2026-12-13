comptime FILE_NAME = "input/day11"

comptime AccType = Int64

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
struct NumberRange(Copyable, Movable, Comparable):
    var left: AccType
    var right: AccType

    def __lt__(self, other: Self) -> Bool:
        return self.left < other.left or (self.left == other.left and self.right < other.right)

    def __eq__(self, other: Self) -> Bool:
        return self.left == other.left and self.right == other.right

    def is_valid(self) -> Bool:
        return self.left <= self.right

    def count(self) -> AccType:
        return self.right - self.left + 1


def handle_applied(expr: Expression, r: NumberRange) -> NumberRange:
    var result = r.copy()

    # Reverse the arithmetic.
    if expr[0] & OP_SUB != 0:
        result.left = expr[1] - r.right
        result.right = expr[1] - r.left
    else:
        result.left -= expr[1]
        result.right -= expr[1]

    # Keep numbers satisfying the condition.
    if expr[0] & OP_GT != 0:
        result.left = max(result.left, expr[2] + 1)
    elif expr[0] & OP_LT != 0:
        result.right = min(result.right, expr[2] - 1)

    return result^


def handle_skipped(expr: Expression, r: NumberRange) -> NumberRange:
    var result = r.copy()

    # Keep numbers not satisfying the condition.
    if expr[0] & OP_GT != 0:
        result.right = min(result.right, expr[2])
    elif expr[0] & OP_LT != 0:
        result.left = max(result.left, expr[2])

    return result^


def merge_ranges(mut numbers: List[NumberRange]) -> List[NumberRange]:
    sort(numbers)

    var result = List[NumberRange]()

    for r in numbers:
        if len(result) == 0:
            result.append(r.copy())
            continue

        var last = len(result) - 1

        if r.left <= result[last].right + 1:
            result[last].right = max(result[last].right, r.right)
        else:
            result.append(r.copy())

    return result^


def main() raises:
    var expressions = parse()

    var numbers = List[NumberRange]()
    numbers.append(NumberRange(2026, 2026))

    for i in range(len(expressions)):
        var expr = expressions[len(expressions) - i - 1]
        var new_numbers = List[NumberRange]()

        for r in numbers:
            var applied = handle_applied(expr, r)

            if applied.is_valid():
                new_numbers.append(applied^)

            if expr[0] & OP_IF != 0:
                var skipped = handle_skipped(expr, r)

                if skipped.is_valid():
                    new_numbers.append(skipped^)

        numbers = merge_ranges(new_numbers)

        print("Instruction:", i, "Ranges:", len(numbers))

    var count = AccType(0)

    for r in numbers:
        count += r.count()

    print("Unique numbers:", count)