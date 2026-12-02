package day02

import "core:slice"
import "core:fmt"
import "../common"

run :: proc(data: common.Data) {
    arr := []rune { 'r', 'o', 'y', 'g', 'b', 'v' }
    prog := data.lines[0]

    // part 1
    total := distance(arr, prog)
    fmt.printfln("total distance: %d", total)

    // part 2
    max := max_distance(arr, prog)
    fmt.printfln("max distance: %d", max)
}

distance :: proc(arr: []rune, prog: string) -> int {
    idx := 0
    total := 0
    for c in prog {
        dst := 1
        for {
            idx = next(arr, idx)
            if arr[idx] == c {
                total = total + dst
                break
            }
            dst = dst + 1
        }
    }
    return total
}

max_distance :: proc(arr: []rune, prog: string) -> int {
    idx := 0
    total := 0
    freq := make_freq_map(prog)
    defer delete(freq)

    for i:=0; i<len(prog); i+=1 {   // we have exactly len(prog) moves
        step := step_ideal(arr, &freq, idx)
        total += step
        idx = (idx + step) % len(arr)
    }
    return total
}

step_ideal :: proc(arr: []rune, freq: ^map[rune]int, idx: int) -> int {
    dst := len(arr)          // biggest possible step (same letter)
    i := idx
    for dst > 0 {
        c := arr[i]
        n, ok := freq[c]
        if ok && n > 0 {
            freq[c] -= 1    // we used it up
            return dst
        }
        dst -= 1
        i = prev(arr, i)
    }
    panic("no ideal step")
}

make_freq_map :: proc(prog: string) -> map[rune]int {
    freq: map[rune]int
    for c in prog {
        freq[c] += 1
    }
    return freq
}

next :: proc(arr: []rune, idx: int) -> int {
    return (idx+1) % len(arr)
}

prev :: proc(arr: []rune, idx: int) -> int {
    if idx == 0 {
        return len(arr) - 1
    }
    return idx - 1
}