package day03

import "core:fmt"
import "../common"

run :: proc(data: common.Data) {
	m := common.map2d_parse(data.lines)
	defer common.map2d_destroy(&m)

    count := count_squares(m)
    fmt.printfln("square count: %d", count)

    count2 := count_squares_v2(m)
    fmt.printfln("square count v2: %d", count2)
}

is_filled :: proc(m: common.Map2D, x, y: int) -> bool {
	v, ok := common.map2d_get(m, x, y)
    return ok && v == '#'
}
