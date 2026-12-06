package day05

import "core:testing"

@(test)
test_apply_button_append :: proc(t: ^testing.T) {
	test_cases := []struct {
		button:   Button,
		input:    int,
		expected: int,
	} {
		{ { .Append, '3', 0 }, 0, 3 },
		{ { .Append, '9', 0 }, 0, 9 },
		{ { .Append, '9', 0 }, 9, 99 },
		{ { .Append, '0', 0 }, 0, 0 },
	}

	for tc in test_cases {
		testing.expect_value(t, tc.expected, apply_button(tc.button, tc.input))
	}
}

@(test)
test_apply_button_multiply :: proc(t: ^testing.T) {
	test_cases := []struct {
		button:   Button,
		input:    int,
		expected: int,
	} {
		{ { .Multiply, '9', 0 }, 0, 0 },
		{ { .Multiply, '9', 0 }, 9, 81 },
		{ { .Multiply, '9', 0 }, 123, 1107 },
	}

	for tc in test_cases {
		testing.expect_value(t, tc.expected, apply_button(tc.button, tc.input))
	}
}

@(test)
test_apply_button_divide :: proc(t: ^testing.T) {
	test_cases := []struct {
		button:   Button,
		input:    int,
		expected: int,
	} {
		{ { .Divide, '2', 0 }, 9, 4 },
		{ { .Divide, '7', 0 }, 118, 16 },
		{ { .Divide, '7', 0 }, 16, 2 },
	}

	for tc in test_cases {
		testing.expect_value(t, tc.expected, apply_button(tc.button, tc.input))
	}
}

@(test)
test_apply_button_replace :: proc(t: ^testing.T) {
	test_cases := []struct {
		button:   Button,
		input:    int,
		expected: int,
	} {
		{ { .Replace, '1', '8' }, 101, 808 },
		{ { .Replace, '0', '8' }, 0, 8 },
		{ { .Replace, '1', '9' }, 81, 89 },
	}

	for tc in test_cases {
		testing.expect_value(t, tc.expected, apply_button(tc.button, tc.input))
	}
}

@(test)
test_apply_button_oct :: proc(t: ^testing.T) {
	test_cases := []struct {
		input:    int,
		expected: int,
	} {
		{ 0, 0 },
		{ 9, 11 },
		{ 123, 173 },
		{ 173, 255 },
	}

	for tc in test_cases {
		testing.expect_value(t, tc.expected, apply_button({ .Oct, 0, 0 }, tc.input))
	}
}

@(test)
test_apply_button_backspace :: proc(t: ^testing.T) {
	test_cases := []struct {
		input:    int,
		expected: int,
	} {
		{ 26, 2 },
		{ 2, 0 },
		{ 0, 0 },
		{ 81, 8 },
	}

	for tc in test_cases {
		testing.expect_value(t, tc.expected, apply_button({ .Backspace, 0, 0 }, tc.input))
	}
}
