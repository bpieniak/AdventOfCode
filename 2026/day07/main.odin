package main

import "core:log"
import "core:strconv"
import "core:strings"
import "core:fmt"
import "core:testing"
import "../lib/aoc"

main :: proc() {
    input := aoc.read_file("./day07/input.txt")

    fmt.println("part1: ", part1(input))
    fmt.println("part2: ", part2(input))
}

part1 :: proc(input: string) -> string {
    instructions := parse_instructions(input)
    defer delete(instructions)

    location := find_location(instructions, "SHOVEL")

    return fmt.tprintf("%d,%d", location.x, location.y)
}

part2 :: proc(input: string) -> string {
    return ""
}

Coordinates :: distinct [2]int
Point :: string

Instruction :: union{instruction_at, instruction_between, instruction_from}

instruction_at :: struct{
    at: Coordinates,
}

instruction_between :: struct{
    a, b: Point
}

instruction_from :: struct{
    p: Point,
    from: Coordinates
}

find_location :: proc(instructions: map[Point]Instruction, p: Point) -> Coordinates {
    instruction, ok := instructions[p]
    assert(ok, fmt.tprintf("no instruction for '%s'", p))

    switch i in instruction {
        case instruction_at:
            return i.at
        case instruction_between:
            p1 := find_location(instructions, i.a)
            p2 := find_location(instructions, i.b)
            return Coordinates{(p1.x+p2.x)/2, (p1.y+p2.y)/2}
        case instruction_from:
            p := find_location(instructions, i.p)
            return Coordinates{p.x + i.from.x, p.y + i.from.y}
    }

    return {}
}

parse_instructions :: proc(input: string) -> map[Point]Instruction {
    result := make(map[Point]Instruction)

    input := input
    for line in strings.split_lines_iterator(&input) {
        if line == "" do continue
        p, instr := parse_instruction(line)
        result[p] = instr
    }

    return result
}

parse_instruction :: proc(input: string) -> (Point, Instruction) {
    space_split, err := strings.split(input, " ")
    if err != nil do panic("failed to space split")
    defer delete(space_split)

    p := space_split[0]

    // A is at 10606,13707
    if space_split[1] == "is" && space_split[2] == "at" {
        coords := must_read_coords(space_split[3])
        return p, instruction_at{coords}
    }

    // B is +17,-161 from A
    if space_split[1] == "is" && space_split[3] == "from" {
        coords := must_read_coords(space_split[2])
        return p, instruction_from{space_split[4], coords}
    }

    // D is between E and B
    if space_split[1] == "is" && space_split[2] == "between" {
        return p, instruction_between{space_split[3], space_split[5]}
    }

    return "", nil
}

must_read_coords :: proc(s: string) -> Coordinates {
    split_nums, err := strings.split(s, ",")
    if err != nil do panic("failed to space split")
    defer delete(split_nums)

    assert(len(split_nums) == 2)

    x, x_ok := strconv.parse_int(split_nums[0])
    assert(x_ok)
    y, y_ok := strconv.parse_int(split_nums[1])
    assert(y_ok)

    return Coordinates{x,y}
}

@(test)
must_read_coords_test :: proc(t: ^testing.T) {
    testing.expect(t, must_read_coords("10606,13707") == Coordinates{10606,13707})
    testing.expect(t, must_read_coords("+17,-161") == Coordinates{17,-161})
    testing.expect(t, must_read_coords("+0,-0") == Coordinates{0,0})
}

EXAMPLE :: """
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
"""

@(test)
part1_test :: proc(t: ^testing.T) {
    got := part1(EXAMPLE)
    testing.expect(t, got == "10185,13797")
}