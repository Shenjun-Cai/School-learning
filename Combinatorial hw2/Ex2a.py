#Student name: Siyuan LIAO, Shenjun CAI
#Student ID: 999019805, 999019474

def read_input():
    # read the input and convert to a list
    n, m = map(int, input().split())
    edges = [tuple(map(int, input().split())) for _ in range(m)]
    return n,edges


def has_uncoverable_edge(remaining_edges, remaining_vertices_set):
    # To check if the remaining edges cannot be coverd by the remaining vertices
    for u, v in remaining_edges:
        if u not in remaining_vertices_set and v not in remaining_vertices_set:
            return True
    return False

def lower_bound(remaining_edges):
    # To calculate how many vertices we need at least to cover the remaining edges
    cover_size = 0
    edges = list(remaining_edges) 
    while edges:
        # calculate the degree of each vertice in the remaining edges and rank them
        degree = {}
        for u, v in edges:
            degree[u] = degree.get(u, 0) + 1
            degree[v] = degree.get(v, 0) + 1
        # choose the vertice of the biggest degree
        max_degree = -1
        selected_vertex = None
        for vertex, d in degree.items():
            if d > max_degree:
                max_degree = d
                selected_vertex = vertex
        cover_size += 1
        # update the remaining edges
        edges = [edge for edge in edges if selected_vertex not in edge]
    return cover_size

def backtrack(vertex_set, current_cover, remaining_edges, start_idx, best_cover):
    # feasibility prune
    remaining_vertice = set(vertex_set[start_idx:])
    if has_uncoverable_edge(remaining_edges , remaining_vertice):
        return
    # the case that all the edges are covered
    if not remaining_edges:
        if len(current_cover) < len(best_cover) or not best_cover:
            best_cover.clear()
            best_cover.update(current_cover)
        return
    # optimality prune
    if len(current_cover) + lower_bound(remaining_edges) >= len(best_cover) and  best_cover:
        return
    # the case that no result
    if start_idx >= len(vertex_set):
        return
    v = vertex_set[start_idx]
    # the case that choose v
    new_remaining = [edge for edge in remaining_edges if v not in edge]
    current_cover.add(v)
    backtrack(vertex_set, current_cover, new_remaining, start_idx + 1, best_cover)
    current_cover.remove(v)
    # the case that not choose v
    backtrack(vertex_set, current_cover, remaining_edges, start_idx + 1, best_cover)

def main():
    n,edges = read_input()
    vertex_set = list(range(n))
    best_cover = set()
    backtrack(vertex_set, set(), edges, 0, best_cover)
    cover_list = [1 if i in best_cover else 0 for i in range(n)]
    print(f"({len(best_cover)}, {cover_list})")

if __name__ == "__main__":
    main()