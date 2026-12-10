package day09

import "core:fmt"

import "../common"

run :: proc(data: common.Data) {
	m2d := common.map2d_parse(data.lines)
	defer common.map2d_destroy(&m2d)


	if !solve(&m2d) {
		fmt.println("no solution")
		return
	}

	cost := calc_cost(m2d)
	fmt.printfln("cost: %d", cost)
}

calc_cost :: proc(m2d: common.Map2D) -> int {
	cost := 0
	for j in 0..<m2d.h {
		for i in 0..<m2d.w {
			r := common.map2d_must_get(m2d, i, j)
			if r == '.' || r == 'x' {
				continue
			}
			t, _ := trace_by_shape(r)
			cost += (1 + j + 1000 * i) * t.base_cost
		}
	}
	return cost
}
