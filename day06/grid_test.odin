package day06

import "core:testing"
import "../common"

// The 3x3 example manual from the puzzle statement, which unfolds to:
//
//	4--9--2
//	|  |  |
//	1--6--5
//	|  |  |
//	3--8--7
EXAMPLE_LINES :: []string{"7-8", "6-9,8", "1-4,6", "5-7,6,2", "9-2,4", "3-1", "8-3"}

example_grid :: proc() -> (g: common.Graph(string), corners: [4]string, dists: [4]map[string]int) {
	data: common.Data
	data.lines = make([]string, len(EXAMPLE_LINES))
	defer delete(data.lines)
	for line, i in EXAMPLE_LINES {
		data.lines[i] = line
	}

	g = build_graph(data)
	corners = find_corners(&g)
	for c, i in corners {
		dists[i] = common.graph_distances(&g, c)
	}
	return
}

manhattan :: proc(a, b: coord) -> int {
	dx := a.x - b.x
	dy := a.y - b.y
	if dx < 0 {
		dx = -dx
	}
	if dy < 0 {
		dy = -dy
	}
	return dx + dy
}

@(test)
test_fit_grid :: proc(t: ^testing.T) {
	g, corners, dists := example_grid()
	defer {
		for m in dists {
			delete(m)
		}
		common.graph_destroy(&g)
	}

	fits := fit_grid({corners, dists})
	defer {
		for m in fits {
			delete(m)
		}
	}

	// Each of the 8 orientations must place the 9 lights bijectively onto
	// the 3x3 lattice, with graph distance equal to Manhattan distance.
	seen := make(map[coord]struct{})
	defer delete(seen)
	for fit in fits {
		clear(&seen)
		for _, c in fit {
			testing.expect(t, c.x >= 0 && c.x <= 2)
			testing.expect(t, c.y >= 0 && c.y <= 2)
			seen[c] = {}
		}
		testing.expect_value(t, len(seen), 9)

		// The middle light sits at the center in every orientation.
		testing.expect_value(t, fit["6"].x, 1)
		testing.expect_value(t, fit["6"].y, 1)

		for u in fit {
			du := common.graph_distances(&g, u)
			defer delete(du)
			for v, d in du {
				testing.expect_value(t, d, manhattan(fit[u], fit[v]))
			}
		}
	}
}

@(test)
test_oriented_coord :: proc(t: ^testing.T) {
	g, corners, dists := example_grid()
	defer {
		for m in dists {
			delete(m)
		}
		common.graph_destroy(&g)
	}

	fits := fit_grid({corners, dists})
	defer {
		for m in fits {
			delete(m)
		}
	}

	// The part 2 worked example: with lights 1, 2, 3 pinned at (11,20),
	// (10,22) and (12,20), light 7 must land at (12,22).
	c, ok := oriented_coord(fits, PINS_EXAMPLE, "7")
	testing.expect(t, ok)
	testing.expect_value(t, c.x, 12)
	testing.expect_value(t, c.y, 22)

	// With the real puzzle's pins, the 3x3 example admits no orientation.
	_, ok2 := oriented_coord(fits, PINS, "7")
	testing.expect(t, !ok2)
}
