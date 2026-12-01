package day01

import "core:slice"
import "core:strconv"
import "core:fmt"

import "../common"

run :: proc(data: common.Data) {

    // make a frequency map
    freq: map[string]int
    defer delete(freq)
    for line in data.lines {
        freq[line] += 1
    }

    // put the entries in a slice
    entries := make([dynamic]entry, 0, len(freq))
    defer delete(entries)
    for k, v in freq {
        append(&entries, entry{ value=k, freq=v })
    }

    // part 1: top 3
    slice.sort_by(entries[:], proc(i, j: entry) -> bool {
        if i.freq != j.freq {
            return i.freq > j.freq    // descending!
        }
        return i.value > j.value
    })
    print_first_n(entries[:], 3)

    // part 2: bottom 3
    slice.sort_by(entries[:], proc(i, j: entry) -> bool {
        if i.freq != j.freq {
            return i.freq < j.freq
        }
        return i.value > j.value
    })
    print_first_n(entries[:], 3)
}

print_first_n :: proc(entries: []entry, n: int) {
    result := 1
    for i:=0; i<n; i=i+1 {
        e := entries[i]
        v, ok := strconv.parse_int(e.value)
        if !ok {
            fmt.printfln("cannot parse: %s", e.value)
            return
        }
        fmt.printfln("%d: %d", i, v)
        result = result * v
    }
    fmt.printfln("result: %d", result)
}

entry :: struct {
    freq: int,
    value: string,
}