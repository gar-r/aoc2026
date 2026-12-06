package day05

import "../common"
import "core:fmt"

run :: proc(data: common.Data) {
	buttons := parse_input(data.lines[0])
	defer delete(buttons)

    numbers: common.Set(int)
    common.set_init(&numbers)
    common.set_add(&numbers, 0)

	generate_numbers(buttons[:], &numbers, 0, 0, 3)
	fmt.printfln("part 1: %d", sum_numbers(numbers))

    common.set_clear(&numbers)
    generate_numbers_2(buttons[:], &numbers, 0)
	fmt.printfln("part 2: %d", sum_numbers(numbers))
}

sum_numbers :: proc(numbers: common.Set(int)) -> int {
    sum := 0
    for n in numbers.m {
        sum += n
    }
    return sum
}

generate_numbers :: proc(buttons: []Button, numbers: ^common.Set(int), n, l, max: int) {
	if l == max {
		return
	}
	for b in buttons {
        nn := apply_button(b, n)
        common.set_add(numbers, nn)
        generate_numbers(buttons, numbers, nn, l+1, max)
	}
}

generate_numbers_2 :: proc(buttons: []Button, numbers: ^common.Set(int), n: int) {
	if n > 9999 {
		return
	}

	// bfs over reachable numbers (numbers itself is the 'visited' set)
	f := make([dynamic]int)
	defer delete(f)

	append(&f, n)
	common.set_add(numbers, n)

	for i := 0; i < len(f); i += 1 {
		current := f[i]
		for b in buttons {
			next := apply_button(b, current)
			if next > 9999 || common.set_contains(numbers, next) {
				continue
			}
			common.set_add(numbers, next)
			append(&f, next)
		}
	}
}
