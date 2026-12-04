package day04

import "../common"
import "core:reflect"
import "core:slice"
import "core:testing"

@(test)
test_generate_segments :: proc(t: ^testing.T) {

	test_cases := []struct {
		pattern:  string,
		expected: []string,
	} {
		{"r", {"r"}},
		{"rogrogr", {"rogrogr"}},
		{"?r", {"rr", "or", "gr"}},
		{"?r?", {"rrr", "rro", "rrg", "orr", "oro", "org", "grr", "gro", "grg"}},
		{"r?", {"rr", "ro", "rg"}},
	}

	charset: common.Set(rune)
	defer common.set_destroy(&charset)
	common.set_init(&charset)
	common.set_add(&charset, 'r')
	common.set_add(&charset, 'o')
	common.set_add(&charset, 'g')

	for tc in test_cases {
		segments := make([dynamic]string)
		generate_segments(tc.pattern, "", &charset, &segments)
		slice.sort(segments[:])
		slice.sort(tc.expected[:])
		testing.expectf(
			t,
			slice.equal(tc.expected[:], segments[:]),
			"expected: %v, got: %v",
			tc.expected,
			segments,
		)

		// cleanup
		for s in segments do delete(s)
		delete(segments)
	}
}
