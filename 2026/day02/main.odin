#+feature dynamic-literals
package main

import "core:strings"
import "core:fmt"
import "core:testing"
import "../lib/aoc"

positions := map[rune]int{
    'r' = 0,
    'o' = 1,
    'y' = 2,
    'g' = 3,
    'b' = 4,
    'v' = 5,
}
pattern_len :: 6

main :: proc() {
    input := aoc.read_file("./day02/input.txt")
    input = strings.trim_space(input)

    fmt.println("part1: ", part1(input))
    fmt.println("part2: ", part2(input))
}

part1 :: proc(input: string) -> int {
    distance: int

    curr_pos := 0
    for c in input {
        next_pos_idx, ok := positions[c]
        if !ok do fmt.panicf("wrong command: '%v'", c)

        distance += (next_pos_idx - curr_pos - 1) %% pattern_len + 1
        curr_pos = next_pos_idx
    }

    return distance

}

part2 :: proc(input: string) -> int {
    counts: [6]int
    for c in input {
        idx, ok := positions[c]
        if !ok do fmt.panicf("wrong command: '%v'", c)
        counts[idx] += 1
    }

    distance, cur := 0, 0
    for _ in input {
        // best move first: same color (6), then cur+5 (5), cur+4 (4), ...
        for d := 6; d >= 1; d -= 1 {
            next := (cur + d) % 6
            if counts[next] > 0 {
                counts[next] -= 1
                distance += d
                cur = next
                break
            }
        }
    }
    return distance
}


@(test)
part1_test :: proc(t: ^testing.T) {
    test_case :: struct {program: string, distance: int}

    cases := []test_case{
        {"obbvb", 16},
        {"roygbv", 11},
        {"vbgyor", 30},
        {"vvvvvv", 35},
    }

    for tc in cases {
        got := part1(tc.program)
        testing.expect(t, got == tc.distance, fmt.tprintf("expected '%d', got '%d'", tc.distance, got))
    }
}

@(test)
part2_test :: proc(t: ^testing.T) {
    test_case :: struct {program: string, distance: int}

    cases := []test_case{
        {"rybryb", 32},
        {"vrvbvg", 33},
        {"groovyyoyo", 55},
        {"roygbvroygbvroygbv", 103},
    }

    for tc in cases {
        got := part2(tc.program)
        testing.expect(t, got == tc.distance, fmt.tprintf("expected '%d', got '%d'", tc.distance, got))
    }
}