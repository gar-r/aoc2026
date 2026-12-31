package day11

import "core:slice"
import "core:testing"

// The 12 lines of input/example.dat.
EXAMPLE :: []string {
	"acc = acc + 48 if acc < 460",
	"acc = 1538 - acc",
	"acc = 2109 - acc if acc > 1055",
	"acc = acc + 513",
	"acc = acc + -8 if acc > 1554",
	"acc = 3937 - acc",
	"acc = 4773 - acc if acc > 2385",
	"acc = acc + 1 if acc > 2380",
	"acc = 4765 - acc if acc < 2382",
	"acc = acc + -1 if acc < 2384",
	"acc = 4769 - acc if acc < 2385",
	"acc = acc + -359",
}

@(test)
test_preimages_example :: proc(t: ^testing.T) {
	testing.expect_value(t, preimage_count(parse_lines(EXAMPLE), 2026), 40)
}

// Small programs with hand-checked answers: negative values and both branches.
@(test)
test_preimages_small :: proc(t: ^testing.T) {
	cases := [4]Program_Case {
		{[]string{"acc = acc + 1"}, 2026, []int{2025}},
		{[]string{"acc = 0 - acc"}, 2026, []int{-2026}},
		{[]string{"acc = acc + 48 if acc < 460"}, 500, []int{452, 500}},
		{[]string{"acc = 100 - acc if acc > 0"}, -5, []int{-5, 105}},
	}
	for c in cases {
		got := expand(preimages(parse_lines(c.lines), c.target), -INF, INF)
		testing.expect(t, slice.equal(got, c.want))
	}
}

// preimages must agree with running the program on every x in a window.
@(test)
test_preimages_match_run :: proc(t: ^testing.T) {
	statements := parse_lines(EXAMPLE)
	for target in -100 ..= 100 {
		want: [dynamic]int
		for x in -600 ..= 600 {
			if run_program(statements, x) == target {
				append(&want, x)
			}
		}
		got := expand(preimages(statements, target), -600, 600)
		testing.expect(t, slice.equal(got, want[:]))
	}
}

Program_Case :: struct {
	lines:  []string,
	target: int,
	want:   []int,
}

parse_lines :: proc(lines: []string) -> []Statement {
	res: [dynamic]Statement
	for line in lines {
		s, ok := parse_expr_tree(line)
		if !ok {
			panic(line)
		}
		append(&res, s)
	}
	return res[:]
}

// The values of the intervals inside [lo, hi].
expand :: proc(set: []Interval, lo, hi: int) -> []int {
	res: [dynamic]int
	for i in set {
		for x in max(i.lo, lo) ..= min(i.hi, hi) {
			append(&res, x)
		}
	}
	return res[:]
}
