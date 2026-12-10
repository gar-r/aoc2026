package common

Union_Find :: struct {
	parent: []int, // parent per element; -1 = the element has no set yet
	size:   []int, // set size per root, for union by size
}

uf_init :: proc(uf: ^Union_Find, n: int) {
	uf.parent = make([]int, n)
	uf.size = make([]int, n)
	for i in 0 ..< n {
		uf.parent[i] = -1
	}
}

uf_destroy :: proc(uf: ^Union_Find) {
	delete(uf.parent)
	delete(uf.size)
	uf.parent = nil
	uf.size = nil
}

// the element becomes its own set; no effect if it already has one
uf_make_set :: proc(uf: ^Union_Find, i: int) {
	if uf.parent[i] != -1 {
		return
	}
	uf.parent[i] = i
	uf.size[i] = 1
}

uf_find :: proc(uf: ^Union_Find, i: int) -> int {
	assert(uf.parent[i] != -1, "uf_find on an element without a set")
	root := i
	for uf.parent[root] != root {
		root = uf.parent[root]
	}
	// path compression
	j := i
	for uf.parent[j] != root {
		next := uf.parent[j]
		uf.parent[j] = root
		j = next
	}
	return root
}

// join the sets of a and b; no effect if they are the same set
uf_unite :: proc(uf: ^Union_Find, a, b: int) {
	ra := uf_find(uf, a)
	rb := uf_find(uf, b)
	if ra == rb {
		return
	}
	if uf.size[ra] < uf.size[rb] {
		ra, rb = rb, ra
	}
	uf.parent[rb] = ra
	uf.size[ra] += uf.size[rb]
}

// are a and b in the same set?
uf_same :: proc(uf: ^Union_Find, a, b: int) -> bool {
	return uf_find(uf, a) == uf_find(uf, b)
}
