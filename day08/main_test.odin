package day08

import "core:fmt"
import "core:mem"
import "core:testing"

// Example input from day08/input/example.dat: seed "abcde",
// password start 60, password length 8.
@(test)
test_print_pwd_leak_free :: proc(t: ^testing.T) {
	orig_allocator := context.allocator
	orig_temp := context.temp_allocator

	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, orig_allocator)
	track_temp: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track_temp, orig_temp)
	defer {
		mem.tracking_allocator_destroy(&track)
		mem.tracking_allocator_destroy(&track_temp)
	}

	context.allocator = mem.tracking_allocator(&track)
	context.temp_allocator = mem.tracking_allocator(&track_temp)

	print_pwd("abcde", 8, 60)

	// restore before reporting, so the report printing cannot
	// allocate through the trackers it is reporting on
	context.allocator = orig_allocator
	context.temp_allocator = orig_temp

	for _, entry in track.allocation_map {
		fmt.eprintfln("leaked via context.allocator: %v bytes at %v", entry.size, entry.location)
	}
	for _, entry in track_temp.allocation_map {
		fmt.eprintfln("leaked via context.temp_allocator: %v bytes at %v", entry.size, entry.location)
	}
	testing.expect_value(t, len(track.allocation_map), 0)
	testing.expect_value(t, len(track_temp.allocation_map), 0)
}
