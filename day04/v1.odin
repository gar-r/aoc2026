package day04

import "core:strings"
import "core:fmt"
import "../common"

run_v1 :: proc(data: common.Data) {
    total_cost := 0
    for line in data.lines {
        total_cost += min_cost(line)
    }
	fmt.printfln("total cost: %d", total_cost)
}

min_cost :: proc(pattern: string) -> int {
	charset := make_charset(pattern)
	defer common.set_destroy(&charset)
	segment := strings.builder_make()
	defer strings.builder_destroy(&segment)
	for c in pattern {
		strings.write_rune(&segment, c)
		// generate segment candidates resolving wildcards
		candidates := make([dynamic]string)
		defer {
			for s in candidates do delete(s)
			delete(candidates)
		}
		generate_segments(strings.to_string(segment), "", &charset, &candidates)

		// check candidates
		for candidate in candidates {
			b := barcode_generate(candidate, len(pattern))
			defer delete(b)
			if barcode_match(pattern, b) {
				return strings.builder_len(segment)
			}
		}
	}
	return -1 // pattern == segment always satisfies barcode_match, so this shouldn't happen
}