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

parse_grid :: proc(input: string) -> [][]byte {
    lines := strings.split_lines(input)
    defer delete(lines)

    grid := make([][]byte, len(lines))
    for line, i in lines {
        grid[i] = transmute([]byte)line
    }

    return grid
}

Grid :: struct {
    buf:  []byte,
    rows: [][]byte,
}

parse_grid_mut :: proc(input: string) -> Grid {
    buf := make([]byte, len(input))
    copy(buf, input)

    view := strings.trim_right(string(buf), "\r\n")
    lines := strings.split_lines(view)
    defer delete(lines)

    rows := make([][]byte, len(lines))
    for line, i in lines {
        rows[i] = transmute([]byte)line
    }

    return Grid{buf, rows}
}

delete_grid :: proc(g: Grid) {
    delete(g.rows)
    delete(g.buf)
}


print_grid :: proc{print_grid_rows, print_grid_struct}

print_grid_rows :: proc(rows: [][]byte) {
    width := 0
    for row in rows do width = max(width, len(row))
    label := len(fmt.tprint(max(len(rows) - 1, 0))) // digits in the largest row number

    fmt.printf("%*s ", label, "")
    for x in 0..<width do fmt.print(x % 10)
    fmt.println()

    for row, y in rows {
        fmt.printfln("%*d %s", label, y, string(row))
    }
}

print_grid_struct :: proc(g: Grid) {
    print_grid_rows(g.rows)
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
@(test)
parse_grid_mut_test :: proc(t: ^testing.T) {
    g := parse_grid_mut("ab\ncd\n") 
    defer delete_grid(g)

    testing.expect_value(t, len(g.rows), 2)
    g.rows[1][0] = 'X'
    testing.expect_value(t, string(g.rows[1]), "Xd")
}
