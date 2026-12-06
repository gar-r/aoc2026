package day05

import "core:strconv"
import "core:strings"

parse_input :: proc(s: string) -> [dynamic]Button {
    parts := strings.split(s, " ")
    res := make([dynamic]Button)
    for p in parts {
        append(&res, parse_button(p))
    }
    return res
}

parse_button :: proc(s: string) -> Button {
    t, _ := strings.replace_all(s, "[", "")
    t, _ = strings.replace_all(t, "]", "")
    t = strings.to_lower(t)
    if t == "oct" {
        return Button { .Oct, 0, 0 }
    }
    if t == "bksp" {
        return Button { .Backspace, 0, 0 }
    }
    if strings.contains(s, "->") {
        ops := strings.split(t, "->")
        p1 := ops[0][0]
        p2 := ops[1][0]
        return Button { .Replace, p1, p2 }
    }
    if t[0] == '/' {
        return Button { .Divide, t[1], 0 }
    }
    if t[0] == '*' {
        return Button { .Multiply, t[1], 0 }
    }
    return Button { .Append, t[0], 0 }
}
