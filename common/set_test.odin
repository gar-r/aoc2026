package common

import "core:testing"

@(test)
test_set_basic :: proc(t: ^testing.T) {

    // init the set
    s: Set(string)
    set_init(&s)
    defer set_destroy(&s)

    // add a few items
    set_add(&s, "foo")
    set_add(&s, "bar")
    set_add(&s, "baz")

    testing.expect(t, set_contains(&s, "foo"))
    testing.expect(t, set_contains(&s, "bar"))
    testing.expect(t, set_contains(&s, "baz"))

    // remove one
    set_remove(&s, "baz")
    testing.expect(t, !set_contains(&s, "baz"))

    set_clear(&s)
    testing.expect_value(t, 0, len(s.m))
}

@(test)
test_set_operations :: proc(t: ^testing.T) {

    s1: Set(int)
    s2: Set(int)
    set_init(&s1)
    set_init(&s2)
    defer set_destroy(&s1)
    defer set_destroy(&s2)

    set_add(&s1, 5)
    set_add(&s1, 6)

    set_add(&s2, 1)
    set_add(&s2, 5)

    i := set_intersection(&s1, &s2)
    defer set_destroy(&i)
    testing.expect(t, set_contains(&i, 5))

    u := set_union(&s1, &s2)
    defer set_destroy(&u)
    testing.expect(t, set_contains(&u, 1))
    testing.expect(t, set_contains(&u, 5))
    testing.expect(t, set_contains(&u, 6))

    d := set_subtract(&s1, &s2)
    defer set_destroy(&d)
    testing.expect(t, set_contains(&d, 6))
    testing.expect(t, !set_contains(&d, 5))
}
