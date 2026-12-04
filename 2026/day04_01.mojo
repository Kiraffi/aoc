
def fill(mut str: List[UInt8], ch: UInt8, index: Int, mul: Int) -> Bool:
    var off = index % mul
    
    while off < len(str):
        var c = chr(Int(str[off])) 
        if(c != '?' and str[off] != ch):
            return False
        str[off] = ch
        off += mul
    return True

def can_fit(str: List[UInt8], mul: Int) raises -> Bool:
    var str_copy = str.copy()
    for ind in range(len(str)):
        if chr(Int(str[ind])) != '?':
            if not fill(str_copy, str[ind], ind, mul):
                return False
            
    # can raise
    #var s1 = String(from_utf8=str)
    #var s2 = String(from_utf8=str_copy)

    #print(mul, ":", s1, "=", s2)
    return True

def main() raises:
    var count: Int = 0

    with open("input/day04", "r") as file:
        for line in file.read().splitlines():
            var byts = List[UInt8](line.as_bytes())
            var added = False
            for n in range(1, len(byts)):
                if can_fit(byts, n):
                    count += n
                    added = True
                    break
            if not added:
                count += len(byts)

    print("Count: ", count)
