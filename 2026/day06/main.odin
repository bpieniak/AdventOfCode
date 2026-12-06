package main

import "core:slice"
import "core:strings"
import "core:fmt"
import "core:testing"
import "../lib/aoc"

main :: proc() {
    input := aoc.read_file("./day06/input.txt")

    fmt.println("part1: ", part1(input))

    part2_coords := make(map[string]coordinate)
    defer delete(part2_coords)
    part2_coords["1"] = {47,30}
    part2_coords["2"] = {29,59}
    part2_coords["3"] = {56,35}


    fmt.println("part2: ", part2(input,part2_coords,"2026"))
}

part1 :: proc(input: string) -> string {
    g := parse_graph(input)
    defer delete_graph(g)

    corners := find_corners(g)
    defer delete(corners)

    dists := make([]map[string]int, len(corners))
    defer delete(dists)
    defer for d in dists do delete(d)
    
    for c, i in corners {
        dists[i] = bfs(g, c)
    }

    return find_center(g, dists)
}

part2 :: proc(input: string, anchors: map[string]coordinate, node: string) -> string {
    g := parse_graph(input)
    defer delete_graph(g)

    corners := find_corners(g)
    defer delete(corners)
    assert(len(corners) == 4, "expected a complete grid with 4 corners")

    // corner A is local (0,0); corner B is a neighbouring corner, local (W,0).
    dist_a := bfs(g, corners[0])
    defer delete(dist_a)

    corner_b, W := "", max(int)
    for c in corners[1:] {
        if dist_a[c] < W {
            corner_b, W = c, dist_a[c]
        }
    }

    dist_b := bfs(g, corner_b)
    defer delete(dist_b)

    o, offset, found := find_orientation(dist_a, dist_b, W, anchors)
    assert(found, "no orientation matches the anchors")

    res := orient(o, local_coord(dist_a, dist_b, W, node)) + offset
    return fmt.tprintf("%d,%d", res.x, res.y)
}

// find orientation so world = orient(o, local) + offset.
find_orientation :: proc(
    dist_a, dist_b: map[string]int, W: int, anchors: map[string]coordinate,
) -> (o: Orientation, offset: coordinate, found: bool) {
    for cand in all_orientations() {
        first, ok := true, true
        for id, target in anchors {
            p := orient(cand, local_coord(dist_a, dist_b, W, id))
            if first {
                offset, first = target - p, false
            } else if p + offset != target {
                ok = false
                break
            }
        }
        if ok do return cand, offset, true
    }
    return
}

coordinate :: distinct [2]int

// Position in the frame where corner A is (0,0) and corner B is (W,0).
// d1 = x + y and d2 = (W - x) + y, solved for x and y.
local_coord :: proc(dist_a, dist_b: map[string]int, W: int, node: string) -> coordinate {
    d1, ok1 := dist_a[node]
    d2, ok2 := dist_b[node]
    fmt.assertf(ok1 && ok2, "unknown node '%v'", node)
    assert((d1 - d2 + W) % 2 == 0, "distances don't fit a complete grid")

    return {(d1 - d2 + W) / 2, (d1 + d2 - W) / 2}
}

Orientation :: struct {
    swap: bool,
    sign: coordinate,
}

orient :: proc(o: Orientation, p: coordinate) -> coordinate {
    q := o.swap ? coordinate{p.y, p.x} : p
    return q * o.sign
}

all_orientations :: proc() -> (res: [8]Orientation) {
    i := 0
    for swap in ([2]bool{false, true}) {
        for sx in ([2]int{1, -1}) {
            for sy in ([2]int{1, -1}) {
                res[i] = {swap, {sx, sy}}
                i += 1
            }
        }
    }
    return
}

graph :: distinct map[string][dynamic]string

parse_graph :: proc(input: string) -> graph {
    g := make(graph)

    input := input
    for line in strings.split_lines_iterator(&input) {
        line_trim := strings.trim_space(line)
        if line_trim == "" do continue

        line_split, err := strings.split(line_trim, "-")
        if err != nil do panic("failed to split '-'")
        defer delete(line_split)

        assert(len(line_split) == 2, "invalid line_split len")

        connected_to, err2 := strings.split(line_split[1], ",")
        if err2 != nil do panic("failed to split ','")
        defer delete(connected_to)

        add_connections(&g, line_split[0], connected_to)
    }

    return g
}

delete_graph :: proc(g: graph) {
    for _, arr in g {
        delete(arr)
    }
    delete(g)
}

add_connections :: proc(g: ^graph, from: string, to: []string) {
    for v in to {
        add_edge_undirected(g, from, v)
    }
}

add_edge_undirected :: proc(g: ^graph, v1, v2: string) {
    add_edge(g, v1, v2)
    add_edge(g, v2, v1)
}

add_edge :: proc(g: ^graph, from, to: string) {
    _, slot, _, err := map_entry(g, from)
    assert(err == nil, "allocation err")
    if !slice.contains(slot[:], to) do append(slot, to)
}

find_corners :: proc(g: graph) -> []string {
    corners := make([dynamic]string)
    for node, neighbours in g {
        if len(neighbours) == 2 {
            append(&corners, node)
        }
    }
    return corners[:]
}

bfs :: proc(g: graph, src: string) -> map[string]int {
    dist := make(map[string]int, len(g))
    dist[src] = 0

    queue := make([dynamic]string)
    defer delete(queue)
    append(&queue, src)

    for len(queue) > 0 {
        u := pop_front(&queue)

        for v in g[u] {
            if _, exists := dist[v]; exists do continue

            dist[v] = dist[u] + 1
            append(&queue, v)
        }
    }
    return dist
}

find_center :: proc(g: graph, dists: []map[string]int) -> string {
    best, best_max := "", max(int)
    for n in g {
        m := 0
        for d in dists {
            m = max(m, d[n])
        }
        if m < best_max {
            best, best_max = n, m
        }
    }
    return best
}

EXAMPLE :: """
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
"""

@(test)
test_part1 :: proc(t: ^testing.T) {
    got := part1(EXAMPLE)
    testing.expect(t, got == "6")
}

@(test)
test_part2 :: proc(t: ^testing.T) {
    test_coords := make(map[string]coordinate)
    defer delete(test_coords)
    test_coords["1"] = {11,20}
    test_coords["2"] = {10,22}
    test_coords["3"] = {12,20}

    got := part2(EXAMPLE, test_coords, "7")
    testing.expect(t, got == "12,22")
}
