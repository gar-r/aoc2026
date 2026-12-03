package day03

import "../common"

count_squares_v2 :: proc(m: common.Map2D) -> int {
	assert(m.w >= 2, "map size is too small")
	count := 0
	for j in 0 ..< m.h {
		for i in 0 ..< m.w {
			for s in 2 ..= (m.w - i) {
				d := s - 1  // adjust for zero-based indexing
				for offset in 0 ..< d {
					if (is_filled(m, i + offset, j) &&
						   is_filled(m, i + d, j + offset) &&
						   is_filled(m, i + d - offset, j + d) &&
						   is_filled(m, i, j + d - offset)) {
						count += 1
					}
				}

			}
		}
	}
	return count
}
