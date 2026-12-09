package day09

import "../common"

set_all_constrained :: proc(m2d: common.Map2D) {
	for {
		count := set_constrained(m2d)
		if count == 0 {
			return
		}
	}
}

set_constrained :: proc(m2d: common.Map2D) -> int {
	count := 0
	for j in 0 ..< m2d.h {
		for i in 0 ..< m2d.w {
			r := common.map2d_must_get(m2d, i, j)
			if r == '.' {
				t, ok := constrained(m2d, {i, j})
				if ok {
					common.map2d_must_set(m2d, i, j, t.shape)
					count += 1
				}
			}
		}
	}
	return count
}

// we consider the coord constrained, if exactly one 'trace' can fit
constrained :: proc(m2d: common.Map2D, c: coord) -> (trace, bool) {
	res: ^trace
	for &t in traces {
		if can_fit(m2d, c, t) {
			if res == nil {
				res = &t
			} else {
				return {}, false // more than one fit, fail
			}
		}
	}
	if res == nil do return {}, false
	return res^, true
}

// a 'trace' can fit to coord c, if all connectors connect the opposing
// connector of compatible a neighbour or point to an empty cell
can_fit :: proc(m2d: common.Map2D, c: coord, t: trace) -> bool {
	res := true
	for dir in directions {
		nb := coord{c.x + dir.x, c.y + dir.y}
		t_faces := has_connector(t, dir)
		nb_faces := can_connect(m2d, dir, nb)
		if t_faces {
			res = res && (nb_faces || is_empty(m2d, nb))
		}
		if nb_faces {
			res = res && t_faces
		}
	}
	return res
}

can_connect :: proc(m2d: common.Map2D, conn, nb: coord) -> bool {
	r, in_bounds := common.map2d_get(m2d, nb.x, nb.y)
	if !in_bounds {
		return false
	}
	t, ok := trace_by_shape(r)
	if !ok {
		return false
	}
	return has_connector(t, opposite(conn))
}

is_empty :: proc(m2d: common.Map2D, c: coord) -> bool {
	r, ok := common.map2d_get(m2d, c.x, c.y)
	return ok && r == empty
}
