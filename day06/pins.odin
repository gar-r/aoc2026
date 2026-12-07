package day06

pin :: struct {
	node: string,
	pos:   coord,
}

// The pinned lights from part 2 of the puzzle statement.
PINS :: []pin{
	{node = "1", pos = {47, 30}},
	{node = "2", pos = {29, 59}},
	{node = "3", pos = {56, 35}},
}

// The pins of the statement's worked example (the 3x3 manual from part 1).
PINS_EXAMPLE :: []pin{
	{node = "1", pos = {11, 20}},
	{node = "2", pos = {10, 22}},
	{node = "3", pos = {12, 20}},
}
