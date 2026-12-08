package day08

import "core:fmt"
import "core:mem"
import "core:testing"

// char_at must reproduce, position by position, the string that the
// part 1 solver materializes. build_buf is the oracle.
SEEDS :: []string{"ab", "abcde", "bvkfpthd"}

// 1-based password starts, as given by the puzzle input and used by
// print_pwd: the password occupies 0-based [pwd_start-1, pwd_start-1+len).
PWD_STARTS :: []int{3, 31, 60, 1392}

// crack_pwd must agree with print_pwd's convention and must not leak.
@(test)
test_crack_pwd_matches_materialized :: proc(t: ^testing.T) {
	for seed in SEEDS {
		oracle := build_buf(seed, 5000)
		defer delete(oracle)

		orig_allocator := context.allocator
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, orig_allocator)
		defer mem.tracking_allocator_destroy(&track)
		context.allocator = mem.tracking_allocator(&track)

		for start in PWD_STARTS {
			pwd := crack_pwd(seed, start, 8)
			expected := string(oracle[start - 1 : start - 1 + 8])
			testing.expect_value(t, pwd, expected)
			delete(pwd)
		}

		context.allocator = orig_allocator

		for _, entry in track.allocation_map {
			fmt.eprintfln("leaked via context.allocator: %v bytes at %v", entry.size, entry.location)
		}
		testing.expect_value(t, len(track.allocation_map), 0)
	}
}

@(test)
test_char_at_matches_materialized :: proc(t: ^testing.T) {
	for seed in SEEDS {
		oracle := build_buf(seed, 5000)
		defer delete(oracle)

		for p in 0 ..< len(oracle) {
			testing.expect_value(t, char_at(p, seed), oracle[p])
		}
	}
}

// Part 2 scale: ~10^14 positions must resolve in a handful of hops.
@(test)
test_char_at_p2_scale :: proc(t: ^testing.T) {
	seed := "bvkfpthd"
	start := 1392 + 100000000000000

	pwd: [16]u8
	for j in 0 ..< 16 {
		pwd[j] = char_at(start - 1 + j, seed)

		// every byte of the string comes from the seed alphabet
		found := false
		for k in 0 ..< len(seed) {
			if pwd[j] == seed[k] {
				found = true
			}
		}
		testing.expect(t, found)
	}
	fmt.printfln("p2 password: %s", string(pwd[:]))
}
