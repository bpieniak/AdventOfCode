package aoc

import "core:testing"
import "core:strconv"
import "core:strings"
import "core:slice"
import "core:os"
import "core:fmt"

read_file :: proc(filepath: string) -> string {
    data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
		fmt.panicf("failed to read input: %v", err)
	}

    return string(data)
}

parse_ints :: proc(input: string) -> []int {
    input := input
    result := make([dynamic]int)
	for line in strings.split_lines_iterator(&input) {
        trim := strings.trim_space(line)
		v, ok := strconv.parse_int(trim)
        if !ok {
            fmt.panicf("failed to parse int: '%s'", line)
        }

        append(&result, v)
	}

    return result[:]
}

@(test)
parse_ints_test :: proc(t: ^testing.T) {
    example := """    
    684
    405
    812
    -519
    """
    expected := []int{684,405,812,-519}

    got := parse_ints(example)
    defer delete(got)
    testing.expect(t, slice.equal(got, expected))
}