package day06

coord :: struct {
	x, y: int,
}

grid_data :: struct {
	corners: [4]string,
	dists:   [4]map[string]int,
}

fit_grid :: proc(gd: grid_data) -> (res: [8]map[string]coord) {
	span := calc_span(gd)
	fitted_corners := fit_corners(gd, span)

	for fc, i in fitted_corners {
		a := fc[0]
		b := fc[1]
		coords := make(map[string]coord)
		// x = (d(a,n) − d(b,n) + span) / 2
		// y = d(a,n) − x
		for n, d in gd.dists[a] {
			x := (d - gd.dists[b][n] + span) / 2
			y := d - x
			coords[n] = {x, y}
		}
		res[i] = coords
	}
	return
}

// transform target node once the grid is flipped, rotated and translated
// so that every pinned light sits at its stated position
oriented_coord :: proc(fits: [8]map[string]coord, pins: []pin, target: string) -> (res: coord, ok: bool) {
	matches := 0
	for fit in fits {
		t := coord{
			x = pins[0].pos.x - fit[pins[0].node].x,
			y = pins[0].pos.y - fit[pins[0].node].y,
		}
		aligned := true
		for p in pins[1:] {
			if fit[p.node].x + t.x != p.pos.x || fit[p.node].y + t.y != p.pos.y {
				aligned = false
				break
			}
		}
		if aligned {
			matches += 1
			res = {fit[target].x + t.x, fit[target].y + t.y}
		}
	}
	ok = matches == 1
	return
}

fit_corners :: proc(gd: grid_data, span: int) -> (res: [8][2]int) {
	idx := 0
	for i in 0 ..< 4 { 	// for each corner
		for j in 0 ..< 4 {
			b := gd.corners[j]
			dist := gd.dists[i][b]
			if span == dist { 	// adjacent corner
				res[idx] = [2]int{i, j}
				idx += 1
			}
		}
	}
	return
}

calc_span :: proc(gd: grid_data) -> int {
	// The two adjacent corners are the closest ones from any corner; the
	// diagonal is twice as far, so the minimum of the three is the span.
	span := gd.dists[0][gd.corners[1]]
	for i in 2 ..< 4 {
		dist := gd.dists[0][gd.corners[i]]
		if dist < span {
			span = dist
		}
	}
	return span
}
