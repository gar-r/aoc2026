package day10

import "core:container/priority_queue"
import "core:fmt"

import "../common"

// Part 2 — broadcast mode. One instruction string drives every robot of a
// region: a robot moves whenever it can (crystal → stays), shelters are not
// sticky. The exact shortest string comes from A* over the joint state.

MAX_ROBOTS :: 16
Dir_Letters: [4]u8 = {'L', 'D', 'R', 'U'} // ASCII letter per direction index (index into Dirs)

Region :: struct {
	w:       int,
	h:       int,
	step:    [4][]u16, // step[d][c]: where a robot at c lands after instruction d (c itself when blocked)
	shelter: []bool,   // per cell
	robots:  []u16,    // start cells, scan order
	dist:    [][]int,  // dist[i][c]: distance from c to the nearest shelter in robot i's component, -1 if unreachable
}

State :: [MAX_ROBOTS]u16 // joint position; slots at or past len(robots) stay 0

build_region :: proc(m2d: common.Map2D) -> Region {
	n := m2d.w * m2d.h
	assert(n <= 65536, "region too large for u16 cell indices")

	r: Region
	r.w = m2d.w
	r.h = m2d.h
	for d in 0 ..< 4 {
		r.step[d] = make([]u16, n)
	}
	r.shelter = make([]bool, n)
	robots := make([dynamic]u16, 0, MAX_ROBOTS)
	open := make([]bool, n)
	defer delete(open)

	shelters: [dynamic]u16
	defer delete(shelters)

	for j in 0 ..< m2d.h {
		for i in 0 ..< m2d.w {
			c := j * m2d.w + i
			ch := common.map2d_must_get(m2d, i, j)
			if ch == '#' {
				continue // crystals keep step = 0; no robot ever reads it
			}
			open[c] = true
			if ch == 'S' {
				r.shelter[c] = true
				append(&shelters, u16(c))
			}
			if ch == '@' {
				append(&robots, u16(c))
			}
			for dir, d in Dirs {
				dest := u16(c)
				if nb, ok := common.map2d_get(m2d, i + dir.x, j + dir.y); ok && nb != '#' {
					dest = u16((j + dir.y) * m2d.w + (i + dir.x))
				}
				r.step[d][c] = dest
			}
		}
	}
	r.robots = robots[:] // the backing array is what region_destroy deletes
	if len(r.robots) > MAX_ROBOTS {
		panic(fmt.tprintf("day10: region has %v robots, more than MAX_ROBOTS=%v", len(r.robots), MAX_ROBOTS))
	}

	comp := make([]int, n)
	defer delete(comp)
	for c in 0 ..< n {
		comp[c] = -1
	}
	nc := 0
	for c in 0 ..< n {
		if !open[c] || comp[c] >= 0 {
			continue
		}
		flood := make([dynamic]u16, 0, n)
		append(&flood, u16(c))
		comp[c] = nc
		for len(flood) > 0 {
			cur := pop(&flood)
			for d in 0 ..< 4 {
				nb := r.step[d][cur]
				if nb != cur && comp[nb] < 0 {
					comp[nb] = nc
					append(&flood, nb)
				}
			}
		}
		delete(flood)
		nc += 1
	}
	// Broadcast blocking between robots is undefined by the puzzle; refuse
	// rather than mis-model.
	for a in 0 ..< len(r.robots) {
		for b in a + 1 ..< len(r.robots) {
			if comp[r.robots[a]] == comp[r.robots[b]] {
				panic(fmt.tprintf("day10: robots share a corridor, broadcast mode unsupported: %v and %v",
					cell_pos(&r, r.robots[a]), cell_pos(&r, r.robots[b])))
			}
		}
	}

	// Per robot: multi-source BFS from the shelters of its component.
	r.dist = make([][]int, len(r.robots))
	for c, i in r.robots {
		table := make([]int, n)
		for cell in 0 ..< n {
			table[cell] = -1
		}
		queue := make([dynamic]u16, 0, n)
		for s in shelters {
			if comp[s] == comp[c] {
				table[s] = 0
				append(&queue, s)
			}
		}
		if len(queue) == 0 {
			panic(fmt.tprintf("day10: robot at %v cannot reach a shelter", cell_pos(&r, c)))
		}
		for head := 0; head < len(queue); head += 1 {
			cur := queue[head]
			for d in 0 ..< 4 {
				nb := r.step[d][cur]
				if nb != cur && table[nb] < 0 {
					table[nb] = table[cur] + 1
					append(&queue, nb)
				}
			}
		}
		delete(queue)
		r.dist[i] = table
	}
	return r
}

region_destroy :: proc(r: ^Region) {
	for d in 0 ..< 4 {
		delete(r.step[d])
	}
	delete(r.shelter)
	delete(r.robots)
	for table in r.dist {
		delete(table)
	}
	delete(r.dist)
	r^ = {}
}

cell_pos :: proc(r: ^Region, c: u16) -> Pos {
	return {int(c) % r.w, int(c) / r.w}
}

start_state :: proc(r: ^Region) -> State {
	s: State
	for c, i in r.robots {
		s[i] = c
	}
	return s
}

// Every robot on a shelter.
is_goal :: proc(r: ^Region, s: State) -> bool {
	for _, i in r.robots {
		if !r.shelter[s[i]] {
			return false
		}
	}
	return true
}

// Admissible and consistent: robot i needs at least dist[i][s[i]] instructions
// that move it, and one instruction moves any robot at most one step.
heuristic :: proc(r: ^Region, s: State) -> int {
	m := 0
	for _, i in r.robots {
		if r.dist[i][s[i]] > m {
			m = r.dist[i][s[i]]
		}
	}
	return m
}

// Applies an instruction string to every robot; true iff all end on shelters.
simulate :: proc(r: ^Region, path: []u8) -> bool {
	s := start_state(r)
	for d in path {
		for _, i in r.robots {
			s[i] = r.step[d][s[i]]
		}
	}
	return is_goal(r, s)
}

Visit :: struct {
	g:    int,
	prev: State,
	dir:  u8,
}

Heap_Entry :: struct {
	f: int,
	g: int,
	s: State,
}

// Lowest f first; on ties prefer the deeper entry (closer to the goal).
heap_less :: proc(a, b: Heap_Entry) -> bool {
	if a.f != b.f {
		return a.f < b.f
	}
	return a.g > b.g
}

// Shortest broadcast string that leaves every robot on a shelter. `path` is
// direction indices, allocated with context.allocator; the caller deletes it.
// ok is false (path nil) when no such string exists.
search :: proc(r: ^Region) -> (instructions: int, path: []u8, ok: bool) {
	start := start_state(r)
	visits := make(map[State]Visit)
	defer delete(visits)

	q: priority_queue.Priority_Queue(Heap_Entry)
	if err := priority_queue.init(&q, heap_less, priority_queue.default_swap_proc(Heap_Entry)); err != .None {
		panic("day10: out of memory")
	}
	defer priority_queue.destroy(&q)

	visits[start] = {g = 0}
	push :: proc(q: ^priority_queue.Priority_Queue(Heap_Entry), e: Heap_Entry) {
		if err := priority_queue.push(q, e); err != .None {
			panic("day10: out of memory")
		}
	}
	push(&q, {f = heuristic(r, start), g = 0, s = start})

	for priority_queue.len(q) > 0 {
		e, _ := priority_queue.pop_safe(&q)
		if e.g > visits[e.s].g {
			continue // stale heap entry
		}
		if is_goal(r, e.s) {
			// Walk back through the visits to recover the instruction string.
			path = make([]u8, e.g)
			s := e.s
			for i := e.g - 1; i >= 0; i -= 1 {
				v := visits[s]
				path[i] = v.dir
				s = v.prev
			}
			return e.g, path, true
		}
		for d in 0 ..< 4 {
			ns: State
			for _, i in r.robots {
				ns[i] = r.step[d][e.s[i]]
			}
			ng := e.g + 1
			if old, seen := visits[ns]; seen && old.g <= ng {
				continue
			}
			visits[ns] = {g = ng, prev = e.s, dir = u8(d)}
			push(&q, {f = ng + heuristic(r, ns), g = ng, s = ns})
		}
	}
	return 0, nil, false
}

// Product of the per-region minima (like part 1). false if any region has no
// solution. verbose prints each region's count and instruction string.
solve_broadcast :: proc(regions: []common.Map2D, verbose := false) -> (i128, bool) {
	res: i128 = 1
	for m2d, ri in regions {
		r := build_region(m2d)
		defer region_destroy(&r)
		n, path, ok := search(&r)
		defer delete(path)
		if !ok {
			return 0, false
		}
		if verbose {
			letters := make([]u8, n)
			defer delete(letters)
			for d, i in path {
				letters[i] = Dir_Letters[d]
			}
			fmt.printfln("broadcast region %d: %d %s", ri + 1, n, string(letters))
		}
		res *= i128(n)
	}
	return res, true
}
