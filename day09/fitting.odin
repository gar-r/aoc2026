package day09

import "../common"

// place every piece that is constrained to a single outcome
propagate :: proc(s: ^State) -> bool {
	for {
		count := 0
		for j in 0 ..< s.m2d.h {
			for i in 0 ..< s.m2d.w {
				if common.map2d_must_get(s.m2d, i, j) != empty {
					continue
				}
				cands, n := candidates(s, {i, j})
				if n == 0 {
					return false
				}
				if n == 1 {
					place_piece(s, {i, j}, cands[0])
					count += 1
				}
			}
		}
		if count == 0 {
			return true
		}
	}
}

candidates :: proc(s: ^State, c: coord) -> ([6]trace, int) {
	cands: [6]trace
	count := 0
	for t in traces {
		if !can_fit(s.m2d, c, t) {
			continue
		}
		if closes_loop(s, c, t) && s.dots > 1 {
			continue
		}
		cands[count] = t
		count += 1
	}
	return cands, count
}

place_piece :: proc(s: ^State, c: coord, t: trace) {
	common.map2d_must_set(s.m2d, c.x, c.y, t.shape)
	s.dots -= 1
	common.uf_make_set(&s.uf, cell_index(s.m2d, c))
	join_neighbours(s, c, t)
}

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
