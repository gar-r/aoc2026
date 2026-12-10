package common

import "base:intrinsics"

Set :: struct($T: typeid) where intrinsics.type_is_comparable(T) {
    m: map[T]struct{}
}

set_init :: proc(s: ^Set($T)) {
    s.m = make(map[T]struct{})
}

set_add :: proc(s: ^Set($T), item: T) {
    s.m[item] = {}
}

set_contains :: proc(s: ^Set($T), item: T) -> bool {
    return item in s.m
}

set_remove :: proc(s: ^Set($T), item: T) {
    delete_key(&s.m, item)
}

set_clear :: proc(s: ^Set($T)) {
    clear(&s.m)
}

set_len :: proc(s: ^Set($T)) -> int {
    return len(s.m)
}

set_destroy :: proc(s: ^Set($T)) {
    delete(s.m)
    s.m = nil
}

set_union :: proc(s, t: ^Set($T)) -> (res: Set(T)) {
    set_init(&res)
    for v in s.m {
        set_add(&res, v)
    }
    for v in t.m {
        set_add(&res, v)
    }
    return
}

set_intersection :: proc(s, t: ^Set($T)) -> (res: Set(T)) {
    set_init(&res)
    for v in s.m {
        if set_contains(t, v) {
            set_add(&res, v)
        }
    }
    return
}

set_subtract :: proc(s, t: ^Set($T)) -> (res: Set(T)) {
    set_init(&res)
    for v in s.m {
        if !set_contains(t, v) {
            set_add(&res, v)
        }
    }
    return
}