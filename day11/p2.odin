package day11

// Unbounded interval ends; clamped back after arithmetic.
INF :: 1 << 62

// Inclusive integer range [lo, hi].
Interval :: struct {
	lo: int,
	hi: int,
}

// Number of starting values for which the program ends at target.
preimage_count :: proc(statements: []Statement, target: int) -> int {
	n := 0
	for i in preimages(statements, target) {
		n += i.hi - i.lo + 1
	}
	return n
}

// Starting values that end at target, as sorted disjoint intervals; found by undoing the statements from the end.
preimages :: proc(statements: []Statement, target: int) -> []Interval {
	set: [dynamic]Interval
	append(&set, Interval{target, target})
	for i := len(statements) - 1; i >= 0; i -= 1 {
		old := set
		set = unstep(old, statements[i])
		delete(old)
	}
	return set[:]
}

// The set before one statement: where the guard fails values pass through, where it holds they are the preimage under the body.
unstep :: proc(set: [dynamic]Interval, s: Statement) -> (res: [dynamic]Interval) {
	a, b := linear(s.body)
	if s.cond == nil {
		return preimage(set[:], a, b)
	}
	d, lt := guard(s.cond)
	yes := Interval{-INF, d}
	no := Interval{d + 1, INF}
	if !lt {
		yes = Interval{d, INF}
		no = Interval{-INF, d - 1}
	}
	inv := preimage(set[:], a, b)
	if lt {
		// The two parts lie on either side of d: the preimage below, the rest above.
		append_clipped(&res, inv[:], yes)
		append_clipped(&res, set[:], no)
	} else {
		append_clipped(&res, set[:], no)
		append_clipped(&res, inv[:], yes)
	}
	delete(inv)
	return res
}

// The guard as acc <= d when lt, else acc >= d.
guard :: proc(cond: ^Expr) -> (d: int, lt: bool) {
	c := cond^.(Bin)
	al, bl := linear(c.l)
	ar, br := linear(c.r)
	if al - ar != 1 {
		panic("day11: unsupported guard")
	}
	lt = c.op == .Lt
	d = br - bl
	if lt {
		d -= 1
	} else {
		d += 1
	}
	return
}

// The x with a*x + b in set; a reflection reverses the order.
preimage :: proc(set: []Interval, a, b: int) -> (res: [dynamic]Interval) {
	assert(a == 1 || a == -1)
	if a == 1 {
		for i in set {
			append(&res, clamp(Interval{i.lo - b, i.hi - b}))
		}
	} else {
		for j := len(set) - 1; j >= 0; j -= 1 {
			i := set[j]
			append(&res, clamp(Interval{b - i.hi, b - i.lo}))
		}
	}
	return res
}

// Keeps unbounded ends unbounded after arithmetic.
clamp :: proc(i: Interval) -> Interval {
	return Interval{max(i.lo, -INF), min(i.hi, INF)}
}

// Appends the part of list inside r; an interval touching the last one joins it.
append_clipped :: proc(res: ^[dynamic]Interval, list: []Interval, r: Interval) {
	for i in list {
		lo := max(i.lo, r.lo)
		hi := min(i.hi, r.hi)
		if lo > hi {
			continue
		}
		n := len(res^)
		if n > 0 && res^[n - 1].hi + 1 >= lo {
			res^[n - 1] = Interval{min(res^[n - 1].lo, lo), max(res^[n - 1].hi, hi)}
		} else {
			append(res, Interval{lo, hi})
		}
	}
}
