package day04

import "../common"
import "core:fmt"
import "core:strings"
import "core:unicode/utf8"

generate_segments :: proc(
	pattern: string,
	segment: string = "",
	charset: ^common.Set(rune),
	res: ^[dynamic]string,
) {
	if len(pattern) == 0 {
		append(res, strings.clone(segment))
		return
	}

	c, size := utf8.decode_rune_in_string(pattern)
	if c == '?' {
		for x in charset.m { 	// generate permutations with the allowed charset
			next_seg := strings.concatenate({segment, fmt.tprint(x)})
			defer delete(next_seg)
			generate_segments(pattern[size:], next_seg, charset, res)
		}
	} else {
		next_seg := strings.concatenate({segment, fmt.tprint(c)})
		defer delete(next_seg)
		generate_segments(pattern[size:], next_seg, charset, res)
	}

}
