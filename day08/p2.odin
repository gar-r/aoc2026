package day08

import "core:strings"

block :: struct {
	block_number, block_start, block_end: int,
}

crack_pwd :: proc(seed: string, pwd_start, pwd_len: int) -> string {
    buf := make([]u8, pwd_len)
    defer delete(buf)
    for i in 0..<pwd_len {
        buf[i] = char_at(pwd_start - 1 + i, seed)
    }
    return strings.clone(string(buf))
}

/*
    [block_start, block_end) => reverse previous source range
    source range [k-1 .. 2k-2]

    P(31) --> block 7: [26..33), source: [6..12]
              offset = 31 - 26 = 5
              seed idx = 12 - 5 = 7
    P(7)  --> block 2, spans [6..8), source range [1..2]
              offset = 7 - 6 = 1
              seed idx = 2 - 1 = 1
    P(1)  --> 1 < 5 --> seed[1] = 'b'
*/
char_at :: proc(p: int, seed: string) -> u8 {
    if p < len(seed) {
        return seed[p]
    }
	block := block_data(p, seed)
    offset := p - block.block_start
    seed_idx := 2 * block.block_number - 2 - offset
	return char_at(seed_idx, seed)
}

block_data :: proc(p: int, seed: string) -> block {
	total_length := len(seed)
	block_number := 0 // block number also equals block length
	for {
		if p < total_length {
			return {
                block_number = block_number,
                block_start = total_length - block_number,
                block_end = total_length,
            }
		}
		block_number += 1
		total_length += block_number
	}
}
