package day11

Statement :: struct {
	target: string,
	body:   ^Expr,
	cond:   ^Expr, // nil when the line is unconditional
}

Expr :: union {
	int,
	string,
	Bin,
}

Bin :: struct {
	op:   Op,
	l, r: ^Expr,
}

Op :: enum {
	Add,
	Sub,
	Lt,
	Gt,
}

node :: proc(e: Expr) -> ^Expr {
	n := new(Expr)
	n^ = e
	return n
}

// A comparison yields 0 or 1.
eval :: proc(e: ^Expr, acc: int) -> int {
	switch v in e^ {
	case int:
		return v
	case string:
		return acc
	case Bin:
		l := eval(v.l, acc)
		r := eval(v.r, acc)
		switch v.op {
		case .Add:
			return l + r
		case .Sub:
			return l - r
		case .Lt:
			return int(l < r)
		case .Gt:
			return int(l > r)
		}
	}
	return 0
}

// The expression as a function of acc: a*acc + b.
linear :: proc(e: ^Expr) -> (a: int, b: int) {
	switch v in e^ {
	case int:
		return 0, v
	case string:
		return 1, 0
	case Bin:
		al, bl := linear(v.l)
		ar, br := linear(v.r)
		switch v.op {
		case .Add:
			return al + ar, bl + br
		case .Sub:
			return al - ar, bl - br
		case .Lt, .Gt:
			panic("day11: comparison in an arithmetic expression")
		}
	}
	return 0, 0
}
