package main

import "core:strconv"
import "core:strings"
import "core:fmt"
import "core:testing"
import "../lib/aoc"

main :: proc() {
    input := aoc.read_file("./day05/input.txt")
    input = strings.trim_space(input)

    fmt.println("part1: ", part1(input))
    fmt.println("part2: ", part2(input))
}

part1 :: proc(input: string) -> int {
    split, err := strings.split(input, " ")
    if err != nil do fmt.panicf("failed to split input '%s'", input)
    defer delete(split)

    buttons := make([]Button, len(split)+1)
    defer delete(buttons)

    for butt_str, i in split {
        buttons[i] = parse_button(butt_str)
    }
    buttons[len(split)] = button_noop{}

    result: int
    seen_results := map[int]struct{}{}
    defer delete(seen_results)

    for i in 0..<len(buttons) do for j in 0..<len(buttons) do for k in 0..<len(buttons) {
        num := 0
        num = press_button(buttons[i], num)
        num = press_button(buttons[j], num)
        num = press_button(buttons[k], num)

        if _, ok := seen_results[num]; !ok {
            seen_results[num] = struct{}{}
            result += num
        }
    }

    return result
}

part2 :: proc(input: string) -> int {
    split, err := strings.split(input, " ")
    if err != nil do fmt.panicf("failed to split input '%s'", input)
    defer delete(split)

    buttons := make([]Button, len(split))
    defer delete(buttons)

    for butt_str, i in split {
        buttons[i] = parse_button(butt_str)
    }

    seen_results := make([]bool, 10_000) // values 0 -> 9999
    defer delete(seen_results)

    frontier := make([dynamic]int) // numbers new this round
    defer delete(frontier)
    frontier_temp := make([dynamic]int)
    defer delete(frontier_temp)
    append(&frontier, 0)

    result: int

    for len(frontier) != 0 {
        for num in frontier {
            for b in buttons {
                new_num := press_button(b, num)
                if new_num > 9999 do continue

                if present := seen_results[new_num]; !present {
                    seen_results[new_num] = true
                    result += new_num
                    append(&frontier_temp, new_num)
                }
            }
        }

        frontier, frontier_temp = frontier_temp, frontier
        clear(&frontier_temp)
    }

    return result
}

Button :: union{
    button_append,
    button_multiply,
    button_divide,
    button_replace,
    button_octal,
    button_backspace,
    button_noop
}
button_append :: struct{value: int}
button_multiply :: struct{value: int}
button_divide :: struct{value: int}
button_replace :: struct{valueA: int, valueB: int}
button_octal:: struct{}
button_backspace:: struct{}
button_noop:: struct{}

parse_button :: proc(input: string) -> Button {
    s := strings.trim(strings.trim_space(input), "[]")

    switch s {
    case "oct":  return button_octal{}
    case "bksp": return button_backspace{}
    }

    if from, sep, to := strings.partition(s, "->"); sep != "" {
        return button_replace{must_int(from), must_int(to)}
    }

    switch s[0] {
    case '*': return button_multiply{must_int(s[1:])}
    case '/': return button_divide{must_int(s[1:])}
    case:     return button_append{must_int(s)}
    }
}

must_int :: proc(s: string) -> int {
    i, ok := strconv.parse_int(s)
    if !ok do fmt.panicf("failed to parse int '%v'", s)
    return i
}


press_button :: proc(button: Button, number: int) -> int {
    switch b in button {
    case button_append:
        return number*10 + b.value
    case button_multiply:
        return number * b.value
    case button_divide:
        return number / b.value
    case button_replace:
        s, was_allocation := strings.replace_all(fmt.tprint(number), fmt.tprint(b.valueA), fmt.tprint(b.valueB))
        defer if was_allocation do delete(s)
        return must_int(s)
    case button_octal:
        result, place := 0, 1
        for x := number; x > 0; x /= 8 {
            result += (x % 8) * place
            place *= 10
        }
        return result
    case button_backspace:
        return number / 10
    case button_noop:
        return number
    }

    return 0
}

@(test)
test_parse_button :: proc(t: ^testing.T) {
    testing.expect(t, parse_button("[9]") == button_append{9})
    testing.expect(t, parse_button("[*9]") == button_multiply{9})
    testing.expect(t, parse_button("[/9]") == button_divide{9})
    testing.expect(t, parse_button("[9->1]") == button_replace{9, 1})
    testing.expect(t, parse_button("[oct]") == button_octal{})
    testing.expect(t, parse_button("[bksp]") == button_backspace{})
}

@(test)
test_part1 :: proc(t: ^testing.T) {
    got := part1("[9] [*9] [/2] [1->9] [oct] [bksp]")
    testing.expect(t, got == 4268)
}
@(test)
test_part2 :: proc(t: ^testing.T) {
    got := part2("[9] [*9] [/2] [1->9] [oct] [bksp]")
    testing.expect(t, got == 35332647)
}