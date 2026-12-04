package day04

import "../common"
import "core:fmt"
import "core:strings"

run :: proc(data: common.Data) {
	run_v1(data) // naive brute-force solution, only works for part 1

    // part 2: one giant barcode
	barcode := strings.concatenate(data.lines)
	defer delete(barcode)

	fmt.printfln("min cost v2: %d", min_cost_v2(barcode))
}

// v2
min_cost_v2 :: proc(barcode: string) -> int {

	n := unique_symbols(barcode) // the pattern cannot be shorter

	size: for i in n ..< len(barcode) {
		collision_map := make(map[int]rune)
		defer delete(collision_map)

		for c, j in barcode {
            if c == '?' do continue // wildcard, skip
			idx := j % i
			v, exists := collision_map[idx]
			if exists && v != c {
				continue size // pattern not possible, check bigger
			}
            collision_map[idx] = c
		}

		// pattern is possible at this size,
		// this is also min cost
		return i
	}

	return len(barcode) // barcode itself
}

unique_symbols :: proc(barcode: string) -> int {
	charset := make_charset(barcode)
	defer common.set_destroy(&charset)
	return len(charset.m) - 1   // -1: don't count '?'
}

make_charset :: proc(pattern: string) -> common.Set(rune) {
	res: common.Set(rune)
	common.set_init(&res)
	for c in pattern {
		common.set_add(&res, c)
	}
	return res
}
