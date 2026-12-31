package day11

import "core:testing"

// The line shapes of input/example.dat, with the trees they must produce.
@(test)
test_parse_expr_tree :: proc(t: ^testing.T) {
	acc := "acc"
	cases := [3]Case{
		{"acc = acc + 48 if acc < 460",  bin(.Add, ref(acc), lit(48)),  bin(.Lt, ref(acc), lit(460))},
		{"acc = 1538 - acc",             bin(.Sub, lit(1538), ref(acc)), nil},
		{"acc = acc + -8 if acc > 1554", bin(.Add, ref(acc), lit(-8)),  bin(.Gt, ref(acc), lit(1554))},
	}
	for c in cases {
		stmt, ok := parse_expr_tree(c.line)
		testing.expect(t, ok)
		testing.expect_value(t, stmt.target, acc)
		testing.expect(t, same_expr(stmt.body, c.body))
		testing.expect(t, same_expr(stmt.cond, c.cond))
	}

	for line in BAD_LINES {
		_, ok := parse_expr_tree(line)
		testing.expect(t, !ok)
	}
}

BAD_LINES :: []string{
	"",                         // blank
	"acc",                      // no assignment
	"acc =",                    // empty right-hand side
	"acc == 5",                 // comparison is not an assignment
	"acc = if acc < 460",       // keyword as operand
	"acc = acc +",              // dangling operator
	"acc = acc + 1 2",          // trailing token
	"acc = acc * 2",            // not an instruction of the puzzle
	"acc = acc + 1 if",         // empty condition
	"acc = acc + 1 if acc <",   // incomplete condition
}

Case :: struct {
	line: string,
	body: ^Expr,
	cond: ^Expr, // nil when the line is unconditional
}

// Structural equality of two trees; either may be nil.
same_expr :: proc(a, b: ^Expr) -> bool {
	if a == nil || b == nil {
		return a == b
	}
	switch x in a^ {
	case int:
		y, ok := b^.(int)
		return ok && x == y
	case string:
		y, ok := b^.(string)
		return ok && x == y
	case Bin:
		y, ok := b^.(Bin)
		return ok && x.op == y.op && same_expr(x.l, y.l) && same_expr(x.r, y.r)
	}
	return false
}

// Expected trees for the table above.
lit :: proc(v: int) -> ^Expr { return node(v) }
ref :: proc(name: string) -> ^Expr { return node(name) }
bin :: proc(op: Op, l, r: ^Expr) -> ^Expr { return node(Bin{op, l, r}) }
