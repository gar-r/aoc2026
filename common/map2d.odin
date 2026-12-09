package common

import "core:fmt"

Map2D :: struct {
	raw: []rune,
	w:   int,
	h:   int,
}

map2d_empty :: proc(w, h: int, fill: rune = '.') -> Map2D {
	assert(w > 0 && h > 0, "width and height must be >0")
	data := make([]rune, w * h)
	for &c in data {
		c = fill
	}
	return Map2D{raw = data, w = w, h = h}
}

map2d_parse :: proc(lines: []string) -> Map2D {
	end := len(lines)
	for end > 0 && len(lines[end - 1]) == 0 {
		end -= 1
	}
	assert(end > 0, "line count must be >0")

	w := 0
	for _ in lines[0] {
		w += 1
	}
	m := map2d_empty(w, end)

	for line, j in lines[:end] {
		i := 0
		for c in line {
			map2d_set(m, i, j, c)
			i += 1
		}
	}
	return m
}

@(private)
map2d_index :: proc(m: Map2D, x, y: int) -> int {
	return y * m.w + x
}

map2d_within_bounds :: proc(m: Map2D, x, y: int) -> bool {
	return x >= 0 && x < m.w && y >= 0 && y < m.h
}

map2d_get :: proc(m: Map2D, x, y: int) -> (rune, bool) {
	if !map2d_within_bounds(m, x, y) {
		return 0, false
	}
	return m.raw[map2d_index(m, x, y)], true
}

map2d_must_get :: proc(m: Map2D, x, y: int) -> rune {
	assert(map2d_within_bounds(m, x, y), "map2d out of bounds")
	return m.raw[map2d_index(m, x, y)]
}

map2d_set :: proc(m: Map2D, x, y: int, val: rune) -> bool {
	if !map2d_within_bounds(m, x, y) {
		return false
	}
	m.raw[map2d_index(m, x, y)] = val
	return true
}

map2d_must_set :: proc(m: Map2D, x, y: int, val: rune) {
	assert(map2d_within_bounds(m, x, y), "map2d out of bounds")
	m.raw[map2d_index(m, x, y)] = val
}

map2d_print :: proc(m: Map2D) {
	for j in 0 ..< m.h {
		for i in 0 ..< m.w {
			r, _ := map2d_get(m, i, j)
			fmt.print(r)
		}
		fmt.println()
	}
}

map2d_destroy :: proc(m: ^Map2D) {
	delete(m.raw)
	m.w = 0
	m.h = 0
	m.raw = nil
}
