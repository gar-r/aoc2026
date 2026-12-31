package day11

import "core:strconv"
import "core:strings"

parse_expr_tree :: proc(line: string) -> (stmt: Statement, ok: bool) {
	p := Parser {
		tokens = strings.fields(line),
	}
	stmt.target = parser_next(&p)
	if !is_name(stmt.target) || parser_next(&p) != "=" {
		return {}, false
	}
	stmt.body, ok = parse_expr(&p)
	if !ok {
		return {}, false
	}
	if parser_peek(&p) == "if" {
		p.i += 1
		stmt.cond, ok = parse_expr(&p)
		if !ok {
			return {}, false
		}
	}
	if p.i < len(p.tokens) {
		return {}, false // nothing may follow the instruction
	}
	return stmt, true
}

// expr ::= operand { op operand }, left-associative.
parse_expr :: proc(p: ^Parser) -> (e: ^Expr, ok: bool) {
	e, ok = parse_operand(p)
	if !ok {
		return nil, false
	}
	for {
		op, is_op := op_from_token(parser_peek(p))
		if !is_op {
			return e, true
		}
		p.i += 1
		r, r_ok := parse_operand(p)
		if !r_ok {
			return nil, false
		}
		e = node(Bin{op, e, r})
	}
}

// operand ::= integer | name
parse_operand :: proc(p: ^Parser) -> (e: ^Expr, ok: bool) {
	tok := parser_next(p)
	if v, is_int := strconv.parse_int(tok, 10); is_int {
		return node(v), true
	}
	if is_name(tok) {
		return node(tok), true
	}
	return nil, false
}

// Names start with a letter or underscore; "if" is a keyword.
is_name :: proc(s: string) -> bool {
	if len(s) == 0 || s == "if" {
		return false
	}
	c := s[0]
	return c == '_' || c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z'
}

op_from_token :: proc(tok: string) -> (Op, bool) {
	switch tok {
	case "+":
		return .Add, true
	case "-":
		return .Sub, true
	case "<":
		return .Lt, true
	case ">":
		return .Gt, true
	}
	return .Add, false
}

parser_peek :: proc(p: ^Parser) -> string {
	if p.i >= len(p.tokens) {
		return ""
	}
	return p.tokens[p.i]
}

parser_next :: proc(p: ^Parser) -> string {
	tok := parser_peek(p)
	p.i += 1
	return tok
}

Parser :: struct {
	tokens: []string,
	i:      int,
}
