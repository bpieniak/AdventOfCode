package main

import "core:fmt"
import "core:testing"
import "../lib/aoc"

main :: proc() {
    input := aoc.read_file("./day09/input.txt")

    fmt.println("part1: ", part1(input))
    fmt.println("part2: ", part2(input))
}

Dir  :: enum { Up, Right, Down, Left }
Dirs :: bit_set[Dir]

OPPOSITE := [Dir]Dir{ .Up = .Down, .Right = .Left, .Down = .Up, .Left = .Right }
DX := [Dir]int{ .Up = 0, .Right = 1, .Down = 0, .Left = -1 }
DY := [Dir]int{ .Up = -1, .Right = 0, .Down = 1, .Left = 0 }

Shape :: struct { ch: byte, conns: Dirs, cost: int }

SHAPES := [?]Shape{
    {'|', {.Up, .Down},    2},
    {'-', {.Left, .Right}, 3},
    {'F', {.Down, .Right}, 5},
    {'7', {.Down, .Left},  7},
    {'L', {.Up, .Right},   11},
    {'J', {.Up, .Left},    13},
}

Options :: bit_set[0..<len(SHAPES); u8]
ALL_SHAPES :: Options{0, 1, 2, 3, 4, 5}

part1 :: proc(input: string) -> int {
    g := aoc.parse_grid_mut(input)
    defer aoc.delete_grid(g)
    grid := g.rows
    h, w := len(grid), len(grid[0])

    opts := make([][]Options, h)
    defer { for row in opts do delete(row); delete(opts) }
    for y in 0..<h {
        opts[y] = make([]Options, w)
        for x in 0..<w do opts[y][x] = options_for(grid[y][x])
    }

    for changed := true; changed; {
        changed = false
        for y in 0..<h do for x in 0..<w {
            if card(opts[y][x]) <= 1 do continue

            for i in opts[y][x] {
                if !fits(opts, x, y, SHAPES[i].conns) {
                    opts[y][x] -= {i}
                    changed = true
                }
            }
        }
    }

    total := 0
    for y in 0..<h do for x in 0..<w {
        if card(opts[y][x]) != 1 do continue
        for i in opts[y][x] do total += SHAPES[i].cost * (1 + y + 1000 * x)
    }
    return total
}

part2 :: proc(input: string) -> int {
    return 0
}

options_for :: proc(c: byte) -> Options {
    switch c {
    case '#': return {}
    case '.': return ALL_SHAPES
    }
    for s, i in SHAPES do if s.ch == c do return {i}
    fmt.panicf("unknown tile: %c", c)
}

fits :: proc(opts: [][]Options, x, y: int, conns: Dirs) -> bool {
    for d in Dir {
        nx, ny := x + DX[d], y + DY[d]
        n := Options{}
        if ny >= 0 && ny < len(opts) && nx >= 0 && nx < len(opts[ny]) do n = opts[ny][nx]

        can_connect, can_skip := false, n == {}
        for i in n {
            if OPPOSITE[d] in SHAPES[i].conns do can_connect = true
            else do can_skip = true
        }

        if d in conns ? !can_connect : !can_skip do return false
    }
    return true
}

EXAMPLE_SMALL :: """
...#..
......
F...F.
L..7..
......
...#..
"""

EXAMPLE_LOOP :: """
F-7
|#|
L-J
"""

EXAMPLE :: """
..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........
"""

@(test)
part1_test :: proc(t: ^testing.T) {
    testing.expect_value(t, part1(EXAMPLE_SMALL), 290521)
    testing.expect_value(t, part1(EXAMPLE_LOOP), 50104)
    testing.expect_value(t, part1(EXAMPLE), 1853455)
}
