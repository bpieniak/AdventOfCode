package main

import "core:strings"
import "core:fmt"
import "core:testing"
import "../lib/aoc"

main :: proc() {
    input := aoc.read_file("./day03/input.txt")
    input = strings.trim_space(input)

    fmt.println("part1: ", part1(input))
    fmt.println("part2: ", part2(input))
}

part1 :: proc(input: string) -> int { return count_squares(input, rotated = false) }
part2 :: proc(input: string) -> int { return count_squares(input, rotated = true) }

count_squares :: proc(input: string, rotated: bool) -> (result: int) {
    grid := aoc.parse_grid(input)
    defer delete(grid)

    high, width := len(grid), len(grid[0])

    for y in 0..<high do for x in 0..<width {
        if !tree(grid, x, y) do continue

        for dx in 1..<width do for dy in 0..<(rotated ? high : 1) {
            if tree(grid, x+dx, y+dy) && tree(grid, x+dx-dy, y+dy+dx) && tree(grid, x-dy, y+dx) {
                result += 1
            }
        }
    }
    return
}

tree :: proc(grid: [][]byte, x, y: int) -> bool {
    return y >= 0 && y < len(grid) &&
        x >= 0 && x < len(grid[y]) &&
        grid[y][x] == '#'
}


@(test)
part1_test :: proc(t: ^testing.T) {
    test_case :: struct {program: string, distance: int}

    cases := []test_case{
        {"""
#.#.#
.....
#.#.#
.....
#.#.#
""", 5},
    }

    for tc in cases {
        got := part1(tc.program)
        testing.expect(t, got == tc.distance, fmt.tprintf("expected '%d', got '%d'", tc.distance, got))
    }
}

@(test)
part2_test :: proc(t: ^testing.T) {
    test_case :: struct {input: string, expected: int}

    cases := []test_case{
        {"#...#\n.....\n.....\n.....\n#...#", 1},
        {".#...\n....#\n.....\n#....\n...#.", 1},
        {"..#..\n.....\n#...#\n.....\n..#..", 1},
        {"....#..\n.......\n#......\n.......\n......#\n.......\n..#....", 1},
        {"#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#", 6},
        {"..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..", 6},
        {"#.###\n.##.#\n##.##\n.#.#.\n.##.#", 5},
        {"#######\n#######\n#######\n#######\n#######\n#######\n#######", 196},
    }

    for tc in cases {
        got := part2(tc.input)
        testing.expect(t, got == tc.expected, fmt.tprintf("expected '%d', got '%d'", tc.expected, got))
    }
}
