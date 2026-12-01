def main() raises:
    comptime number_size: Int = 1000
    var numbers = List[Int]()
    for _ in range(0, number_size):
        numbers.append(0)

#    try: raises
    var file = open("input/day01", "r")

    for line in file.read().splitlines():
        var value = Int(line.strip())
        numbers[value] += 1

    var highest: List[Int] = [-1, -1, -1]
    # carry over highest 3
    for number_index in range(0, len(numbers)):
        var curr_index = number_index
        if numbers[curr_index] > 0:
            for highest_index in range(0, len(highest)):
                var value = numbers[curr_index]
                var index = highest[highest_index]
                if index == -1:
                    highest[highest_index] = curr_index
                    break
                elif numbers[index] < value:
                    var old_highest = highest[highest_index]
                    highest[highest_index] = curr_index
                    curr_index = old_highest

    #sort(numbers)

    print("Highest: ", highest[0], ", ", highest[1], ", ", highest[2])
    print("Multiply: ", highest[0] * highest[1] * highest[2])
    file.close()
