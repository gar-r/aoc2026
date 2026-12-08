package day08

import "core:fmt"

import "../common"

run :: proc(data: common.Data) {

	seed := "abcde"
	pwd_len := 8
	pwd_start := 60

	// part 1
	print_pwd(seed, pwd_len, pwd_start)

	// part 2
	pwd_start += 100000000000000
	pwd := crack_pwd(seed, pwd_start, pwd_len)
	defer delete(pwd)
	fmt.printfln("password: %s", pwd)
}

// naive approach for p1 (builds the entire string)
build_buf :: proc(seed: string, min_len: int) -> [dynamic]u8 {
	buf := make([dynamic]u8, 0, min_len)
	for k in 0 ..< len(seed) {
		append(&buf, seed[k])
	}

	i := 0
	for len(buf) < min_len {
		// append the reverse of buf[i..2i]
		for j := 2 * i; j >= i; j -= 1 {
			append(&buf, buf[j])
		}
		i += 1
	}
	return buf
}

print_pwd :: proc(seed: string, pwd_len, pwd_start: int) {
	buf := build_buf(seed, pwd_start + pwd_len)
	defer delete(buf)

	from := pwd_start - 1
	to := pwd_start + pwd_len - 1
	fmt.printfln("password: %s", string(buf[from:to]))
}
