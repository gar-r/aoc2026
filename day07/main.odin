package day07

import "../common"
import "core:fmt"

run :: proc(data: common.Data) {
	instructions := parse(data)
	defer delete(instructions)

    // part 1
    shovel, missing := resolve(&instructions, "SHOVEL")
	print_resolve("SHOVEL", shovel, missing)

    // part 2
    part2(data)
}

print_resolve :: proc(name: string, coord: Coord, missing: string) {
	if missing != "" {
		fmt.printfln("%s cannot be resolved: no instruction for %s", name, missing)
	} else {
		fmt.printfln("%v", coord)
	}
}

resolve :: proc(instructions: ^map[string]Instr, src: string) -> (coord: Coord, missing: string) {
	stack: [dynamic]string
	defer delete(stack)
	append(&stack, src)
	for len(stack) > 0 {
		n := pop(&stack)
		i, ok := instructions[n]
        if !ok {
            return {}, n
        }
		c, resolved := try_resolve(instructions, n)
        if resolved {
            instructions[n] = { n, .Assign, c, "", "" }
        } else {
            append(&stack, n)       // could not resolve it; push it back
            append(&stack, i.p1)    // also push the unresolved operands
            if i.op == .Center {
                append(&stack, i.p2)
            }
        }
	}
    return instructions[src].coord, ""
}