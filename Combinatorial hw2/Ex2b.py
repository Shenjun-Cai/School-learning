#Student name: Siyuan LIAO, Shenjun CAI
#Student ID: 999019805, 999019474

def read_input():
    # read the input and convert to a list
    n, m = map(int, input().split())
    edges = [tuple(map(int, input().split())) for _ in range(m)]
    return n,edges

def Approximation(n,edges):
    cover = set()
    current_edges = edges.copy()
    while current_edges: # O(E)
        u,v = current_edges[0]
        cover.add(u)
        cover.add(v)
        new_edges = []
        for edge in current_edges:
            a,b = edge
            if a not in (u,v) and b not in (u,v):
                new_edges.append(edge)
        current_edges = new_edges
    cover_list = [1 if i in cover else 0 for i in range(n)]  # O(V)
    return len(cover), cover_list

def main():
    n,edges = read_input()
    cover_size, cover_list = Approximation(n,edges)
    print(f"({cover_size}, {cover_list})")

if __name__ == "__main__":  
    main()