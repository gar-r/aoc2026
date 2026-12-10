package common

import "core:slice"
import "core:testing"

@(test)
test_graph_directed :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)

	testing.expect(t, graph_has_edge(&g, 1, 2))
	testing.expect(t, !graph_has_edge(&g, 2, 1))
	testing.expect_value(t, graph_edge_count(&g), 1)
	testing.expect(t, graph_is_directed(&g))
}

@(test)
test_graph_undirected :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)

	testing.expect(t, graph_has_edge(&g, 1, 2))
	testing.expect(t, graph_has_edge(&g, 2, 1))
	testing.expect_value(t, graph_edge_count(&g), 1)
	testing.expect(t, !graph_is_directed(&g))
}

@(test)
test_graph_self_loop :: proc(t: ^testing.T) {
	undirected: Graph(int)
	graph_init(&undirected)
	defer graph_destroy(&undirected)
	graph_add_edge(&undirected, 7, 7)
	testing.expect(t, graph_has_edge(&undirected, 7, 7))

	directed: Graph(int)
	graph_init(&directed, .Directed)
	defer graph_destroy(&directed)
	graph_add_edge(&directed, 7, 7)
	testing.expect(t, graph_has_edge(&directed, 7, 7))
}

@(test)
test_graph_string_nodes :: proc(t: ^testing.T) {
	g: Graph(string)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)

	graph_add_edge(&g, "alpha", "beta")

	testing.expect(t, graph_has_edge(&g, "alpha", "beta"))
	testing.expect(t, !graph_has_edge(&g, "beta", "alpha"))
}

@(test)
test_graph_clear_and_destroy :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 2, 3)

	graph_clear(&g)
	testing.expect_value(t, graph_edge_count(&g), 0)
	testing.expect_value(t, len(g.adj), 0)
	testing.expect_value(t, len(g.nodes), 0)
	testing.expect_value(t, len(g.in_deg), 0)
	testing.expect(t, graph_is_directed(&g))

	graph_add_edge(&g, 4, 5)
	testing.expect_value(t, len(g.nodes), 2)
	testing.expect_value(t, graph_in_degree(&g, 5), 1)

	graph_destroy(&g)
	testing.expect_value(t, graph_edge_count(&g), 0)
	testing.expect(t, g.edges == nil)
	testing.expect(t, g.adj == nil)
	testing.expect(t, g.nodes == nil)
	testing.expect(t, g.in_deg == nil)
}

@(test)
test_graph_duplicate_edges :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 1, 2)

	testing.expect_value(t, graph_edge_count(&g), 1)
	testing.expect_value(t, len(g.adj[1]), 1)
	testing.expect(t, graph_has_edge(&g, 1, 2))
}

@(test)
test_graph_undirected_reverse_duplicate :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 2, 1)

	testing.expect_value(t, graph_edge_count(&g), 1)
	testing.expect_value(t, len(g.adj[1]), 1)
	testing.expect_value(t, g.adj[1][0], 2)
	testing.expect_value(t, len(g.adj[2]), 1)
	testing.expect_value(t, g.adj[2][0], 1)
}

@(test)
test_graph_undirected_reverse_duplicate_degrees :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 2, 1)

	testing.expect_value(t, graph_in_degree(&g, 1), 1)
	testing.expect_value(t, graph_out_degree(&g, 1), 1)
	testing.expect_value(t, graph_in_degree(&g, 2), 1)
	testing.expect_value(t, graph_out_degree(&g, 2), 1)
}

@(test)
test_graph_undirected_duplicate_self_loop :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)

	graph_add_edge(&g, 7, 7)
	graph_add_edge(&g, 7, 7)

	testing.expect_value(t, graph_edge_count(&g), 1)
	testing.expect_value(t, len(g.adj[7]), 1)
	testing.expect_value(t, g.adj[7][0], 7)
	testing.expect_value(t, graph_in_degree(&g, 7), 1)
	testing.expect_value(t, graph_out_degree(&g, 7), 1)
}

@(test)
test_graph_adjacency_directed :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)

	testing.expect_value(t, len(g.adj[1]), 1)
	testing.expect_value(t, g.adj[1][0], 2)
	testing.expect_value(t, len(g.adj[2]), 0)
}

@(test)
test_graph_adjacency_undirected :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)

	testing.expect_value(t, len(g.adj[1]), 1)
	testing.expect_value(t, g.adj[1][0], 2)
	testing.expect_value(t, len(g.adj[2]), 1)
	testing.expect_value(t, g.adj[2][0], 1)
}

@(test)
test_graph_adjacency_self_loop_once :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)

	graph_add_edge(&g, 7, 7)

	testing.expect_value(t, len(g.adj[7]), 1)
	testing.expect_value(t, g.adj[7][0], 7)
}

@(test)
test_graph_adjacency_duplicates :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 1, 2)

	testing.expect_value(t, len(g.adj[1]), 2)
}

@(test)
test_graph_distances_directed :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)
	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 2, 3)

	d := graph_distances(&g, 1)
	defer delete(d)
	testing.expect_value(t, len(d), 3)
	testing.expect_value(t, d[1], 0)
	testing.expect_value(t, d[2], 1)
	testing.expect_value(t, d[3], 2)

	reverse := graph_distances(&g, 3)
	defer delete(reverse)
	testing.expect_value(t, len(reverse), 1)
	testing.expect_value(t, reverse[3], 0)
}

@(test)
test_graph_distances_undirected :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)
	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 2, 3)

	d := graph_distances(&g, 1)
	defer delete(d)
	testing.expect_value(t, d[3], 2)

	reverse := graph_distances(&g, 3)
	defer delete(reverse)
	testing.expect_value(t, reverse[1], 2)
}

@(test)
test_graph_distances_shortest :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)
	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 1, 3)
	graph_add_edge(&g, 2, 4)
	graph_add_edge(&g, 3, 4)

	d := graph_distances(&g, 1)
	defer delete(d)
	testing.expect_value(t, d[4], 2)
}

@(test)
test_graph_distances_unreachable_and_absent_source :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)
	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 3, 4)

	d := graph_distances(&g, 1)
	defer delete(d)
	testing.expect_value(t, len(d), 2)
	testing.expect(t, 3 not_in d)
	testing.expect(t, 4 not_in d)

	missing := graph_distances(&g, 99)
	defer delete(missing)
	testing.expect_value(t, len(missing), 1)
	testing.expect_value(t, missing[99], 0)
}

@(test)
test_graph_distances_duplicates_and_cycles :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)
	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 2, 3)
	graph_add_edge(&g, 3, 1)

	d := graph_distances(&g, 1)
	defer delete(d)
	testing.expect_value(t, d[1], 0)
	testing.expect_value(t, d[2], 1)
	testing.expect_value(t, d[3], 2)
}

@(test)
test_graph_distances_string_nodes :: proc(t: ^testing.T) {
	g: Graph(string)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)
	graph_add_edge(&g, "a", "b")
	graph_add_edge(&g, "b", "c")

	d := graph_distances(&g, "a")
	defer delete(d)
	testing.expect_value(t, len(d), 3)
	testing.expect_value(t, d["c"], 2)
}

@(test)
test_graph_nodes_empty :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)

	nodes := graph_nodes(&g)
	defer delete(nodes)
	testing.expect_value(t, len(nodes), 0)
}

@(test)
test_graph_nodes_directed_includes_sink :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)

	nodes := graph_nodes(&g)
	defer delete(nodes)
	testing.expect_value(t, len(nodes), 2)
	testing.expect(t, slice.contains(nodes[:], 1))
	testing.expect(t, slice.contains(nodes[:], 2))
}

@(test)
test_graph_nodes_undirected :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)

	nodes := graph_nodes(&g)
	defer delete(nodes)
	testing.expect_value(t, len(nodes), 2)
	testing.expect(t, slice.contains(nodes[:], 1))
	testing.expect(t, slice.contains(nodes[:], 2))
}

@(test)
test_graph_nodes_duplicates_and_self_loop :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 7, 7)

	nodes := graph_nodes(&g)
	defer delete(nodes)
	testing.expect_value(t, len(nodes), 3)
	testing.expect(t, slice.contains(nodes[:], 1))
	testing.expect(t, slice.contains(nodes[:], 2))
	testing.expect(t, slice.contains(nodes[:], 7))
}

@(test)
test_graph_nodes_string :: proc(t: ^testing.T) {
	g: Graph(string)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)

	graph_add_edge(&g, "a", "b")

	nodes := graph_nodes(&g)
	defer delete(nodes)
	testing.expect_value(t, len(nodes), 2)
	testing.expect(t, slice.contains(nodes[:], "a"))
	testing.expect(t, slice.contains(nodes[:], "b"))
}

@(test)
test_graph_nodes_snapshot_is_independent :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)

	graph_add_edge(&g, 1, 2)

	nodes := graph_nodes(&g)
	testing.expect_value(t, len(nodes), 2)
	delete(nodes)

	again := graph_nodes(&g)
	defer delete(again)
	testing.expect_value(t, len(again), 2)
}

@(test)
test_graph_degree_directed :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)
	graph_add_edge(&g, 1, 2)

	testing.expect_value(t, graph_out_degree(&g, 1), 1)
	testing.expect_value(t, graph_in_degree(&g, 2), 1)
	testing.expect_value(t, graph_in_degree(&g, 1), 0)
	testing.expect_value(t, graph_out_degree(&g, 2), 0)
}

@(test)
test_graph_degree_undirected :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)
	graph_add_edge(&g, 1, 2)

	testing.expect_value(t, graph_in_degree(&g, 1), 1)
	testing.expect_value(t, graph_out_degree(&g, 1), 1)
	testing.expect_value(t, graph_in_degree(&g, 2), 1)
	testing.expect_value(t, graph_out_degree(&g, 2), 1)
}

@(test)
test_graph_degree_self_loop :: proc(t: ^testing.T) {
	directed: Graph(int)
	graph_init(&directed, .Directed)
	defer graph_destroy(&directed)
	graph_add_edge(&directed, 7, 7)
	testing.expect_value(t, graph_in_degree(&directed, 7), 1)
	testing.expect_value(t, graph_out_degree(&directed, 7), 1)

	undirected: Graph(int)
	graph_init(&undirected)
	defer graph_destroy(&undirected)
	graph_add_edge(&undirected, 7, 7)
	testing.expect_value(t, graph_in_degree(&undirected, 7), 1)
	testing.expect_value(t, graph_out_degree(&undirected, 7), 1)
}

@(test)
test_graph_degree_duplicates :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)
	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 1, 2)

	testing.expect_value(t, graph_out_degree(&g, 1), 2)
	testing.expect_value(t, graph_in_degree(&g, 2), 2)
}

@(test)
test_graph_degree_fan_in_out :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)
	graph_add_edge(&g, 1, 2)
	graph_add_edge(&g, 1, 3)
	graph_add_edge(&g, 2, 3)

	testing.expect_value(t, graph_out_degree(&g, 1), 2)
	testing.expect_value(t, graph_in_degree(&g, 3), 2)
	testing.expect_value(t, graph_out_degree(&g, 3), 0)
	testing.expect_value(t, graph_in_degree(&g, 1), 0)
}

@(test)
test_graph_degree_absent_node :: proc(t: ^testing.T) {
	g: Graph(int)
	graph_init(&g)
	defer graph_destroy(&g)
	graph_add_edge(&g, 1, 2)

	testing.expect_value(t, graph_in_degree(&g, 99), 0)
	testing.expect_value(t, graph_out_degree(&g, 99), 0)
}

@(test)
test_graph_degree_string :: proc(t: ^testing.T) {
	g: Graph(string)
	graph_init(&g, .Directed)
	defer graph_destroy(&g)
	graph_add_edge(&g, "a", "b")

	testing.expect_value(t, graph_in_degree(&g, "b"), 1)
	testing.expect_value(t, graph_out_degree(&g, "a"), 1)
}
