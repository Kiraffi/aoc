#notice Copyable, Movable
@fieldwise_init
struct IndexValue(Copyable, Movable):
    var index: Int
    var value: Int

def compare(a: IndexValue, b: IndexValue) -> Bool:
    return a.value < b.value

def main() raises:
    comptime number_size: Int = 1000
    var numbers = List[IndexValue]()
    for index in range(0, number_size):
        numbers.append(IndexValue(index, 0))

#    try: raises
    var file = open("input/day01", "r")

    for line in file.read().splitlines():
        var value = Int(line.strip())
        numbers[value].value += 1


    var filtered = [p.copy() for p in numbers if p.value != 0]

    sort(filtered, lambda (a: IndexValue, b: IndexValue) -> Bool: a.value < b.value )
    #sort(filtered, compare)
    #sort(filtered)



    print("Highest: ", filtered[0].index, filtered[1].index, filtered[2].index)
    print("Multiply: ", filtered[0].index * filtered[1].index * filtered[2].index)
    file.close()
