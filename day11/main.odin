package day11

import "core:fmt"

import "../common"

run :: proc(data: common.Data) {

	statements := parse_statements(data)

	acc := 2026

	// part 1
	fmt.printfln("result: %d", run_program(statements[:], acc))

	// part 2
	fmt.printfln("result: %d", preimage_count(statements[:], acc))
}

run_program :: proc(statements: []Statement, start: int) -> int {
	acc := start
	for s in statements {
		if s.cond == nil || eval(s.cond, acc) != 0 {
			acc = eval(s.body, acc)
		}
	}
	return acc
}

parse_statements :: proc(data: common.Data) -> [dynamic]Statement {
	res: [dynamic]Statement
	for line, i in data.lines {
		if line == "" {
			continue
		}
		s, ok := parse_expr_tree(line)
		if !ok {
			panic(fmt.tprintf("day11: cannot parse line %d: %q", i + 1, line))
		}
		append(&res, s)
	}
	return res
}
