package main

import "core:slice"
import "core:strings"
import "core:fmt"
import "core:testing"
import "../lib/aoc"

colors :: "roygbv"

main :: proc() {
    input := aoc.read_file("./day04/input.txt")
    input = strings.trim_space(input)

    fmt.println("part1: ", part1(input))
    fmt.println("part2: ", part2(input))
}

part1 :: proc(input: string) -> int {
    result: int

    input := input
    for line in strings.split_lines_iterator(&input) {
        trim := strings.trim_space(line)
        result += min_instructions(trim)
    }
    return result
}

part2 :: proc(input: string) -> int {
    barcode, was_allocated := strings.remove_all(input, "\n")
    defer if was_allocated do delete(barcode)

    return min_instructions(barcode)
}

// For each barcode, find the smallest period p (from 1 up to the barcode's length)
// such that the repeated pattern fits every known color.
min_instructions :: proc(barcode: string) -> int {
    n := len(barcode)
    slot_buff := make([]rune, n)
    defer delete(slot_buff)

    for p in 1..<n+1 {
        slot := slot_buff[:p]
        slice.zero(slot)
        ok := true

        for c, i in barcode {
            if c == '?' do continue

            k := i % p
            if slot[k] == 0 {
                slot[k] = c
            } else if slot[k] != c {
                ok = false
                break
            }
        }

        if ok do return p
    }

    return n // unreachable; p = n always works
}

@(test)
min_instructions_test :: proc(t: ^testing.T) {
    test_case :: struct {barcode: string, instructions: int}

    cases := []test_case{
        {"o??v???y", 5},
        {"??bg?v??", 4},
        {"??b?????", 1},
        {"rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r", 16},
    }

    for tc in cases {
        got := min_instructions(tc.barcode)
        testing.expect(t, got == tc.instructions, fmt.tprintf("expected '%d', got '%d'", tc.instructions, got))
    }
}