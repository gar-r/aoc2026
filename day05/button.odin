package day05

ButtonType :: enum {
	Append,
	Multiply,
	Divide,
	Replace,
	Oct,
	Backspace,
}

Button :: struct {
	type: ButtonType,
	p1:   byte,
	p2:   byte,
}

apply_button :: proc(b: Button, n: int) -> int {
	switch b.type {
	case .Append:
		// append digit in b.p1 to n
		return n * 10 + int(b.p1 - '0')
	case .Multiply:
		// multiply n with b.p1
		return n * int(b.p1 - '0')
	case .Divide:
		// divide n with b.p1
		return n / int(b.p1 - '0')
	case .Replace:
		// replace all b.p1 digits in n with b.p2
		from := int(b.p1 - '0')
		to := int(b.p2 - '0')
		result := 0
		place := 1
		rest := n
		for {
			digit := rest % 10
			if digit == from {
				digit = to
			}
			result += digit * place
			place *= 10
			rest /= 10
			if rest == 0 {
				break
			}
		}
		return result
	case .Oct:
		// convert n to its octal representation
		result := 0
		place := 1
		rest := n
		for rest > 0 {
			result += (rest % 8) * place
			place *= 10
			rest /= 8
		}
		return result
	case .Backspace:
		// clear the rightmost digit from n
		return n / 10
	}
	return 0
}
