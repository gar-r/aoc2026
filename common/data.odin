package common

import "core:strings"
import "core:os"

Data :: struct {
    raw:    []byte,
    lines:  []string,
}

Data_Error :: enum {
    None,
    FileUnreadable,
    AllocationFailed,
}

load_data :: proc(
    path: string,
    allocator := context.allocator,
    loc := #caller_location) -> (result: Data, err: Data_Error) {

    data, data_err := os.read_entire_file(path, context.allocator)
    if data_err != nil {
        return {}, .FileUnreadable
    }

    lines, lines_err := strings.split_lines(string(data), allocator, loc)
    if lines_err != nil {
        delete(data)
        return {}, .AllocationFailed
    }

    return {
        lines = lines,
        raw = data,
    }, .None
}

destroy_data :: proc(d: ^Data) {
    delete(d.lines)
    delete(d.raw)
}