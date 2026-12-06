package day06

import "core:fmt"
import "core:strings"
import "../common"

run :: proc(data: common.Data) {
    g := build_graph(data)
    defer common.graph_destroy(&g)
    corners := find_corners(&g)

    dists: [4]map[string]int
    defer {
        for m in dists {
            delete(m)
        }
    }
    for c, i in corners {
        dists[i] = common.graph_distances(&g, c)
    }

    middle: string
    largest := -1
    for node in dists[0] {
        d := min(dists[0][node], dists[1][node], dists[2][node], dists[3][node])
        if d > largest {
            largest = d
            middle = node
        }
    }

    fmt.printfln("part 1: %s", middle)
}

find_corners :: proc(g: ^common.Graph(string)) -> [4]string {
    result: [4]string
    idx := 0
    nodes := common.graph_nodes(g)
    defer delete(nodes)
    for n in nodes {
        if common.graph_out_degree(g, n) == 2 {
            result[idx] = n
            idx += 1
        }
    }
    return result
}

build_graph :: proc(data: common.Data) -> common.Graph(string) {
    g: common.Graph(string)
    common.graph_init(&g, .Undirected)
    for d in data.lines {
        parts := strings.split(d, "-")
        src := parts[0]
        dst_list := strings.split(parts[1], ",")
        for dst in dst_list {
            common.graph_add_edge(&g, src, dst)
        }
    }
    return g
}