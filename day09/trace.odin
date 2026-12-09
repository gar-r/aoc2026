package day09

import "../common"

empty := '.'
block := 'x'

coord :: struct {
	x, y: int,
}

directions :: []coord{{1, 0}, {-1, 0}, {0, 1}, {0, -1}}

trace :: struct {
	shape:       rune,
	base_cost:   int,
	connections: []coord,
}

traces := []trace {
	{'┌', 5, {{1, 0}, {0, 1}}},
	{'└', 11, {{1, 0}, {0, -1}}},
	{'┐', 7, {{-1, 0}, {0, 1}}},
	{'┘', 13, {{-1, 0}, {0, -1}}},
	{'─', 3, {{-1, 0}, {1, 0}}},
	{'│', 2, {{0, -1}, {0, 1}}},
}

trace_by_shape :: proc(r: rune) -> (trace, bool) {
	for t in traces {
		if t.shape == r {
			return t, true
		}
	}
	return {}, false
}

has_connector :: proc(t: trace, c: coord) -> bool {
	for conn in t.connections {
		if conn == c {
			return true
		}
	}
	return false
}

opposite :: proc(c: coord) -> coord {
	return {-c.x, -c.y}
}
