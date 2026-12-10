package common

import "base:intrinsics"
import "core:slice"

Graph_Kind :: enum {
	Directed,
	Undirected,
}

Edge :: struct($T: typeid) {
	from: T,
	to:   T,
}

Graph :: struct($T: typeid) where intrinsics.type_is_comparable(T) {
	kind:   Graph_Kind,
	edges:  [dynamic]Edge(T),
	adj:    map[T][dynamic]T,
	nodes:  map[T]struct{},
	in_deg: map[T]int,
}

graph_init :: proc(g: ^Graph($T), kind: Graph_Kind = .Undirected) {
	g.kind = kind
	g.edges = make([dynamic]Edge(T))
	g.adj = make(map[T][dynamic]T)
	g.nodes = make(map[T]struct{})
	g.in_deg = make(map[T]int)
}

graph_destroy :: proc(g: ^Graph($T)) {
	for _, neighbors in g.adj {
		delete(neighbors)
	}
	delete(g.adj)
	delete(g.edges)
	delete(g.nodes)
	delete(g.in_deg)
	g^ = {}
}

graph_clear :: proc(g: ^Graph($T)) {
	for _, neighbors in g.adj {
		delete(neighbors)
	}
	clear(&g.adj)
	clear(&g.edges)
	clear(&g.nodes)
	clear(&g.in_deg)
}

graph_add_edge :: proc(g: ^Graph($T), from, to: T) {
	// Undirected graphs are simple graphs: an edge is an unordered pair,
	// so re-adding it (either direction, or a repeated self-loop) is a no-op.
	if g.kind == .Undirected && slice.contains(g.adj[from][:], to) {
		return
	}
	g.nodes[from] = {}
	g.nodes[to] = {}
	g.in_deg[to] += 1
	if g.kind == .Undirected && from != to {
		g.in_deg[from] += 1
	}
	append(&g.edges, Edge(T){from = from, to = to})
	neighbors := g.adj[from]
	append(&neighbors, to)
	g.adj[from] = neighbors
	if g.kind == .Undirected && from != to {
		reverse := g.adj[to]
		append(&reverse, from)
		g.adj[to] = reverse
	}
}

graph_has_edge :: proc(g: ^Graph($T), from, to: T) -> bool {
	for e in g.edges {
		if e.from == from && e.to == to {
			return true
		}
		if g.kind == .Undirected && e.from == to && e.to == from {
			return true
		}
	}
	return false
}

graph_edge_count :: proc(g: ^Graph($T)) -> int {
	return len(g.edges)
}

graph_is_directed :: proc(g: ^Graph($T)) -> bool {
	return g.kind == .Directed
}

graph_in_degree :: proc(g: ^Graph($T), node: T) -> int {
	return g.in_deg[node]
}

graph_out_degree :: proc(g: ^Graph($T), node: T) -> int {
	return len(g.adj[node])
}

graph_nodes :: proc(g: ^Graph($T)) -> [dynamic]T {
	nodes := make([dynamic]T, 0, len(g.nodes))
	for node in g.nodes {
		append(&nodes, node)
	}
	return nodes
}

graph_distances :: proc(g: ^Graph($T), source: T) -> map[T]int {
	dist := make(map[T]int)
	dist[source] = 0

	queue := make([dynamic]T)
	defer delete(queue)
	append(&queue, source)

	head := 0
	for head < len(queue) {
		cur := queue[head]
		head += 1
		neighbors := g.adj[cur]
		for next in neighbors {
			if next not_in dist {
				dist[next] = dist[cur] + 1
				append(&queue, next)
			}
		}
	}
	return dist
}
