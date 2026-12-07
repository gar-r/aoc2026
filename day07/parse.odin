package day07

import "core:strconv"
import "core:strings"
import "../common"

parse :: proc(data: common.Data) -> map[string]Instr {
	res := make(map[string]Instr)
	for line in data.lines {
		i := parse_line(line)
		res[i.node] = i
	}
	return res // return map by node
}

parse_all :: proc(data: common.Data) -> [dynamic]Instr {
	res: [dynamic]Instr
	for line in data.lines {
		append(&res, parse_line(line))
	}
	return res // every instruction, duplicates included
}

parse_line :: proc(s: string) -> Instr {
	p := strings.split(s, " is ")
	defer delete(p)
	node := p[0]
	instr := p[1]
	q := strings.split(instr, " ")
	defer delete(q)
	if strings.contains(instr, "between") {
		return Instr{node, .Center, {}, q[1], q[3]}
	} else if strings.contains(instr, "from") {
		c := parse_coord(q[0])
		return Instr{node, .Offset, c, q[2], ""}
	} else if strings.contains(instr, "at") {
		c := parse_coord(q[1])
		return Instr{node, .Assign, c, "", ""}
	} else {
		panic("invalid input")
	}
}

parse_coord :: proc(s: string) -> Coord {
	p := strings.split(s, ",")
	defer delete(p)
	x, _ := strconv.parse_int(p[0])
	y, _ := strconv.parse_int(p[1])
	return Coord{x, y}
}
