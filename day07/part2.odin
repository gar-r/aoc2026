package day07

import "../common"
import "core:fmt"

part2 :: proc(data: common.Data) {
	instructions := parse_all(data)
	defer delete(instructions)

	x, ok := solve_for(instructions, "X")
	if ok {
		print_resolve("X", x, "")
	} else {
		fmt.printfln("X cannot be determined")
	}
}

// linear equations derived from each rule:
// assign rule -> P = c	(trivial)
// offset rule -> P - Q = d
// between rule -> 2*P - Q - R = 0
solve_for :: proc(inst: [dynamic]Instr, target: string) -> (coord: Coord, ok: bool) {
	index := make(map[string]int)
	defer delete(index)

	next := 0
	for i in inst {
		add_node(&index, &next, i.node)
		add_node(&index, &next, i.p1)
		add_node(&index, &next, i.p2)
	}

	nvars := next * 2
	rows := len(inst) * 2
	stride := nvars + 1

	m := make([]f64, rows * stride)
	defer delete(m)

	for i, r in inst {
		for axis in 0..<2 {
			o := (r*2 + axis) * stride
			s := 2*index[i.node] + axis
			switch i.op {
			case .Assign: // node = coord
				m[o + s] += 1
				m[o + nvars] += f64(axis_val(i.coord, axis))
			case .Offset: // node = p1 + coord
				m[o + s] += 1
				m[o + 2*index[i.p1] + axis] -= 1
				m[o + nvars] += f64(axis_val(i.coord, axis))
			case .Center: // 2*node = p1 + p2
				m[o + s] += 2
				m[o + 2*index[i.p1] + axis] -= 1
				m[o + 2*index[i.p2] + axis] -= 1
			}
		}
	}

	gauss_jordan(m, rows, nvars)

	ti, found := index[target]
	if !found {
		return {}, false
	}
	px := find_pivot_row(m, rows, stride, 2*ti)
	py := find_pivot_row(m, rows, stride, 2*ti + 1)
	if px < 0 || py < 0 {
		return {}, false
	}
	return Coord{round_i(m[px*stride + nvars]), round_i(m[py*stride + nvars])}, true
}

// In-place Gauss-Jordan elimination with partial pivoting. Afterwards each
// variable whose column got a pivot reads variable = constant (row entry 1,
// zeros elsewhere), with free variables set to zero.
gauss_jordan :: proc(m: []f64, rows, nvars: int) #no_bounds_check {
	stride := nvars + 1
	r := 0
	for c in 0..<nvars {
		// partial pivot: largest magnitude in this column among remaining rows
		best, best_v := -1, 0.0
		for i in r..<rows {
			if v := abs(m[i*stride + c]); v > best_v {
				best = i
				best_v = v
			}
		}
		if best_v < 1e-7 {
			continue // no pivot in this column: free variable
		}
		if best != r {
			for k in 0..<stride {
				t := m[r*stride + k]
				m[r*stride + k] = m[best*stride + k]
				m[best*stride + k] = t
			}
		}
		inv := 1 / m[r*stride + c]
		for k in c..<stride {
			m[r*stride + k] *= inv
		}
		for i in 0..<rows {
			if i == r {
				continue
			}
			f := m[i*stride + c]
			if f == 0 {
				continue
			}
			for k in c..<stride {
				m[i*stride + k] -= f * m[r*stride + k]
			}
		}
		r += 1
		if r == rows {
			break
		}
	}
}

find_pivot_row :: proc(m: []f64, rows, stride, col: int) -> int {
	for i in 0..<rows {
		if abs(m[i*stride + col]) > 0.5 {
			return i
		}
	}
	return -1
}

add_node :: proc(index: ^map[string]int, next: ^int, n: string) {
	if n != "" {
		if _, ok := index[n]; !ok {
			index[n] = next^
			next^ += 1
		}
	}
}

axis_val :: proc(c: Coord, axis: int) -> int {
	if axis == 0 {
		return c.x
	}
	return c.y
}

round_i :: proc(v: f64) -> int {
	if v >= 0 {
		return int(v + 0.5)
	}
	return int(v - 0.5)
}
