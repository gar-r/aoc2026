package day04

import "core:testing"

@(test)
test_barcode_match :: proc(t: ^testing.T) {

    test_cases := []struct{
        pattern: string,
        barcode: string,
        expected: bool,
    } {
        { "rgb", "rg", false },
        { "rgb", "rgb", true },
        { "r?b", "rob", true },
        { "r?b", "rog", false },
        { "??b", "rob", true },
    }

    for tc in test_cases {
        testing.expect_value(t, tc.expected,
            barcode_match(tc.pattern, tc.barcode)
        )
    }
}

@(test)
test_barcode_generate :: proc(t: ^testing.T) {

    test_cases := []struct{
        segment: string,
        length: int,
        expected: string,
    }{
        { "r", 3, "rrr" },
        { "rg", 7, "rgrgrgr" },
        { "rog", 3, "rog" },
        { "rog", 7, "rogrogr" },
        { "rog", 9, "rogrogrog" },
    }

    for tc in test_cases {
        barcode := barcode_generate(tc.segment, tc.length)
        defer delete(barcode)
        testing.expect_value(t, tc.expected, barcode)
    }
}