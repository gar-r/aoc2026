package day09

import "../common"

State :: struct {
	m2d:  common.Map2D,
	uf:   common.Union_Find,
	dots: int, // remaining empty cells
}

// snapshot for undoing search branches
Snapshot :: struct {
	raw:  []rune,
	uf:   common.Union_Find,
	dots: int,
}

solve :: proc(grid: ^common.Map2D) -> bool {
	s: State
	s.m2d = grid^
	common.uf_init(&s.uf, grid.w * grid.h)
	defer common.uf_destroy(&s.uf)

	for r in grid.raw {
		if r == empty {
			s.dots += 1
		}
	}

	for j in 0 ..< s.m2d.h {
		for i in 0 ..< s.m2d.w {
			r := common.map2d_must_get(s.m2d, i, j)
			if r != empty && r != block {
				common.uf_make_set(&s.uf, cell_index(s.m2d, {i, j}))
			}
		}
	}
	for j in 0 ..< s.m2d.h {
		for i in 0 ..< s.m2d.w {
			r := common.map2d_must_get(s.m2d, i, j)
			if r != empty && r != block {
				t, _ := trace_by_shape(r)
				join_neighbours(&s, {i, j}, t)
			}
		}
	}

	return search(&s)
}

// DFS, fewest candidate pieces first
search :: proc(s: ^State) -> bool {
	if !propagate(s) {
		return false
	}
	if s.dots == 0 {
		return is_single_cycle(s)
	}

	c, cands, count := most_constrained(s)

	snap := save(s)
	defer free_snapshot(&snap)

	for k in 0 ..< count {
		if k > 0 {
			restore(s, &snap)
		}
		place_piece(s, c, cands[k])
		if search(s) {
			return true
		}
	}
	restore(s, &snap)
	return false
}

// the empty cell with the fewest candidate pieces
most_constrained :: proc(s: ^State) -> (coord, [6]trace, int) {
	best: coord
	best_cands: [6]trace
	best_count := 7
	for j in 0 ..< s.m2d.h {
		for i in 0 ..< s.m2d.w {
			if common.map2d_must_get(s.m2d, i, j) != empty {
				continue
			}
			cands, count := candidates(s, {i, j})
			if count < best_count {
				best = coord{i, j}
				best_cands = cands
				best_count = count
			}
		}
	}
	return best, best_cands, best_count
}

closes_loop :: proc(s: ^State, c: coord, t: trace) -> bool {
	idxs: [2]int
	found := 0
	for conn in t.connections {
		nb := coord{c.x + conn.x, c.y + conn.y}
		if can_connect(s.m2d, conn, nb) {
			idx := cell_index(s.m2d, nb)
			if found == 1 && common.uf_same(&s.uf, idxs[0], idx) {
				return true
			}
			idxs[found] = idx
			found += 1
		}
	}
	return false
}

is_single_cycle :: proc(s: ^State) -> bool {
	roots: common.Set(int)
	common.set_init(&roots)
	defer common.set_destroy(&roots)

	for j in 0 ..< s.m2d.h {
		for i in 0 ..< s.m2d.w {
			r := common.map2d_must_get(s.m2d, i, j)
			if r == empty || r == block {
				continue
			}
			common.set_add(&roots, common.uf_find(&s.uf, cell_index(s.m2d, {i, j})))
		}
	}
	return common.set_len(&roots) == 1
}

join_neighbours :: proc(s: ^State, c: coord, t: trace) {
	idx := cell_index(s.m2d, c)
	for conn in t.connections {
		nb := coord{c.x + conn.x, c.y + conn.y}
		if can_connect(s.m2d, conn, nb) {
			common.uf_unite(&s.uf, idx, cell_index(s.m2d, nb))
		}
	}
}

cell_index :: proc(m2d: common.Map2D, c: coord) -> int {
	return c.y * m2d.w + c.x
}

save :: proc(s: ^State) -> Snapshot {
	snap := Snapshot {
		raw = make([]rune, len(s.m2d.raw)),
		uf = common.Union_Find {
			parent = make([]int, len(s.uf.parent)),
			size = make([]int, len(s.uf.size)),
		},
		dots = s.dots,
	}
	copy(snap.raw, s.m2d.raw)
	copy(snap.uf.parent, s.uf.parent)
	copy(snap.uf.size, s.uf.size)
	return snap
}

restore :: proc(s: ^State, snap: ^Snapshot) {
	copy(s.m2d.raw, snap.raw)
	copy(s.uf.parent, snap.uf.parent)
	copy(s.uf.size, snap.uf.size)
	s.dots = snap.dots
}

free_snapshot :: proc(snap: ^Snapshot) {
	delete(snap.raw)
	delete(snap.uf.parent)
	delete(snap.uf.size)
}
