package main

import "core:fmt"
import "core:slice"
import "core:testing"
import "../lib/aoc"

main :: proc() {
	input := aoc.read_file("./day01/input.txt")
	defer delete(input)

	fmt.printfln("part1: %v", part1(input))
	fmt.printfln("part2: %v", part2(input))
}

part1 :: proc(input: string) -> int {
    freqs := frequencies(input)
	defer delete(freqs)

    // sort descending
    slice.sort_by(freqs, proc(a, b: Frequency) -> bool {
        if a.count != b.count do return a.count > b.count
        return a.value < b.value
    })

	return freqs[0].value * freqs[1].value * freqs[2].value
}

part2 :: proc(input: string) -> int {
    freqs := frequencies(input)
	defer delete(freqs)

    // sort ascending
    slice.sort_by(freqs, proc(a, b: Frequency) -> bool {
        if a.count != b.count do return a.count < b.count
        return a.value < b.value
    })

	return freqs[0].value * freqs[1].value * freqs[2].value
}

Frequency :: struct {
	value: int,
	count: int,
}

frequencies :: proc(input: string) -> []Frequency {
	ints := aoc.parse_ints(input)
	defer delete(ints)

	counts := make(map[int]int)
	defer delete(counts)
	for i in ints {
		counts[i] += 1
	}

	freqs := make([]Frequency, len(counts))
	i := 0
	for value, count in counts {
		freqs[i] = {value, count}
		i += 1
	}
	return freqs
}

EXAMPLE :: `57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76`

@(test)
test_part1 :: proc(t: ^testing.T) {
	testing.expect_value(t, part1(EXAMPLE), 186276)
}

@(test)
test_part2 :: proc(t: ^testing.T) {
	testing.expect_value(t, part2(EXAMPLE), 193050)
}
