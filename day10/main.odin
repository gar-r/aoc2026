package day10

import "core:fmt"
import "core:strings"

import "../common"

run :: proc(data: common.Data) {
	regions := parse_regions(data)
	defer {
		for &m in regions {
			common.map2d_destroy(&m)
		}
		delete(regions)
	}
	// part 1
	fmt.printfln("result: %v", solve(regions[:]))

	// part 2
	p2, ok := solve_broadcast(regions[:], verbose = true)
	if !ok {
		fmt.println("broadcast: no solution")
		return
	}
	fmt.printfln("broadcast: %v", p2)
}

parse_regions :: proc(data: common.Data) -> [dynamic]common.Map2D {
	regions: [dynamic]common.Map2D
	start := 0
	for line, i in data.lines {
		if strings.trim_space(line) == "" {
			if start < i {
				append(&regions, common.map2d_parse(data.lines[start:i]))
			}
			start = i + 1
		}
	}
	// A file without a trailing blank line still has a final region.
	if start < len(data.lines) {
		append(&regions, common.map2d_parse(data.lines[start:]))
	}
	return regions
}

parse_graph :: proc(m2d: common.Map2D) -> common.Graph(Node) {
	g: common.Graph(Node)
	common.graph_init(&g, .Undirected)
	for j in 0 ..< m2d.h {
		for i in 0 ..< m2d.w {
			r := common.map2d_must_get(m2d, i, j)
			if r == '#' do continue
			node := Node { r, {i, j} }
			nbs := get_neighbors(m2d, {i, j})
			defer delete(nbs)
			for nb in nbs {
				common.graph_add_edge(&g, node, nb)
			}
		}
	}
	return g
}

get_neighbors :: proc(m2d: common.Map2D, pos: Pos) -> [dynamic]Node {
	res: [dynamic]Node
	for dir in Dirs {
		x := pos.x + dir.x
		y := pos.y + dir.y
		r, ok := common.map2d_get(m2d, x, y)
		if ok && r != '#' {
			append(&res, {r, {x, y}})
		}
	}
	return res
}

collect :: proc(m2d: common.Map2D, label: rune) -> [dynamic]Node {
	res: [dynamic]Node
	for j in 0 ..< m2d.h {
		for i in 0 ..< m2d.w {
			r := common.map2d_must_get(m2d, i, j)
			if r == label {
				append(&res, {r, {i, j}})
			}
		}
	}
	return res
}

// bfs for min distances
solve :: proc(regions: []common.Map2D) -> i128 {
	res: i128 = 1
	for m2d, ri in regions {
		g := parse_graph(m2d)
		defer common.graph_destroy(&g)
		robots := collect(m2d, '@')
		defer delete(robots)
		ss := collect(m2d, 'S')
		defer delete(ss)
		instructions := 0
		for rob in robots {
			dist := common.graph_distances(&g, rob)
			min := -1
			for s in ss {
				if d, ok := dist[s]; ok {
					if min < 0 || d < min {
						min = d
					}
				}
			}
			if min < 0 {
				panic("cannot reach shelter")
			}
			instructions += min
			delete(dist)
		}
		res = res * i128(instructions)
	}
	return res
}

Node :: struct {
	label: rune,
	pos:   Pos,
}

Dirs :: []Pos{{-1, 0}, {0, 1}, {1, 0}, {0, -1}}

Pos :: struct {
	x, y: int,
}
