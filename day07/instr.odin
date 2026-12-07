package day07

import "core:fmt"

Op :: enum {
	Assign,
	Offset,
	Center,
}

Coord :: struct {
	x, y: int,
}

Instr :: struct {
	node:   string, // source node
	op:     Op, // operator
	coord:  Coord, // coordinate
	p1, p2: string, // param nodes
}

try_resolve :: proc(instr: ^map[string]Instr, n: string) -> (Coord, bool) {
	i, ok := instr[n]
	if !ok {
		fmt.panicf("no instruction for node %s", n)
	}
	switch i.op {
	case .Assign:
		return i.coord, true
	case .Offset:
		// can be resolved if p1 exists and is already resolved
		j, jok := instr[i.p1]
		if !jok || j.op != .Assign do return {}, false
		return {i.coord.x + j.coord.x, i.coord.y + j.coord.y}, true
	case .Center:
		// can be resolved if both p1 and p2 exist and are already resolved
		j, jok := instr[i.p1]
		k, kok := instr[i.p2]
		if !jok || !kok || j.op != .Assign || k.op != .Assign do return {}, false
		return {(j.coord.x + k.coord.x) / 2, (j.coord.y + k.coord.y) / 2}, true
	}
	panic("invalid op")
}
