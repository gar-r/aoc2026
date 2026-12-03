package day03

import "../common"

count_squares :: proc(m: common.Map2D) -> int {
	assert(m.w >= 2, "map size is too small")
    count := 0
	for j in 0 ..< m.h {
		for i in 0 ..< m.w {
			for s in 2 ..= (m.w - i) {
				if is_square(m, i, j, s) {
                    count += 1
                }
			}
		}
	}
    return count
}

is_square :: proc(m: common.Map2D, x, y, size: int) -> bool {
	d := size - 1
	return(
		is_filled(m, x, y) &&
		is_filled(m, x + d, y) &&
		is_filled(m, x + d, y + d) &&
		is_filled(m, x, y + d) \
	)
}