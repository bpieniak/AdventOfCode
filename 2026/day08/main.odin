package main

import "core:math"
import "core:strconv"
import "core:strings"
import "core:fmt"
import "core:testing"
import "../lib/aoc"

main :: proc() {
    input := aoc.read_file("./day08/input.txt")

    fmt.println("part1: ", part1(input))
    fmt.println("part2: ", part2(input))
}

part1 :: proc(input: string) -> string {
    p := parse(input)
    return password(p.seed, p.start, p.length)
}

part2 :: proc(input: string) -> string {
    p := parse(input)
    return password(p.seed, p.start + 100000000000000, p.length)
}

password :: proc(seed: string, start, length: int) -> string {
    res := make([]byte, length, context.temp_allocator)
    for k in 0..<length {
        res[k] = char_at(seed, start - 1 + k)
    }
    return string(res)
}

char_at :: proc(seed: string, p: int) -> byte {
    // Step s appends s+1 chars (str[s..2s] reversed) starting at offset L + s(s+1)/2,
    // so its j-th char equals str[2s - j]. Map p back until it lands inside the seed.
    L := len(seed)
    p := p
    for p >= L {
        q := p - L
        s := int(math.sqrt(f64(2 * q)))
        for s * (s + 1) / 2 > q do s -= 1
        for (s + 1) * (s + 2) / 2 <= q do s += 1
        j := q - s * (s + 1) / 2
        p = 2 * s - j
    }
    return seed[p]
}


Input :: struct {
        seed:   string,
        start:  int,
        length: int,
}

parse :: proc(text: string) -> (res: Input) {
        text := text
        idx := 0
        for line in strings.split_lines_iterator(&text) {
                if len(strings.trim_space(line)) == 0 do continue
                v := value_of(line)
                switch idx {
                case 0: res.seed = v
                case 1: res.start, _ = strconv.parse_int(v)
                case 2: res.length, _ = strconv.parse_int(v)
                }
                idx += 1
        }
        return
}
// Returns the trimmed text after the first ':'
value_of :: proc(line: string) -> string {
        i := strings.index_byte(line, ':')
        return strings.trim_space(line[i + 1:])
}

EXAMPLE :: """
Seed: abcde
Password start: 60
Password length: 8
"""

@(test)
part1_test :: proc(t: ^testing.T) {
    got := part1(EXAMPLE)
    testing.expect(t, got == "dceacbed")
}

@(test)
part2_test :: proc(t: ^testing.T) {
    got := part2(EXAMPLE)
    testing.expect(t, got == "edebcaac")
}