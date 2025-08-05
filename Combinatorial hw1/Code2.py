#999019474 Shenjun Cai

def read():
    """
    read the standard input
    """
    n,m = map (int,input().split())  # take the input as a pair
    user_input = []  # create a list to store the input pairs
    for _ in range (m):
        a,b = map (int,input().split())
        user_input.append((a,b)) # add the input pairs to the list one by one
    return n,user_input

def create_graph(n,input):
    """
    according to the input, create a graph
    """
    graph = [[0]*n for _ in range(n)]
    for a,b in input:
        graph[a-1][b-1] = 1 # we need to -1 because number starts at 1 but index starts at 0
        # we create a graph to show if graph[i][j] == 1 ,then i+1 is before j+1
    return graph

def forward_point(graph):
    """
    Cauculate the number of forward points of each point
    """
    n = len(graph)
    forward = [0] * n  # forward[i] == j means i+1 has j forward points
    for i in range(n):
        for j in range(n):
            if graph[i][j] == 1:
                forward[j] += 1
    return forward

def create_permutation(graph):
    """
    according to the graph, create a permutation satisfying the condition if possible
    """
    n = len(graph)
    forward = forward_point(graph)
    permutation = []
    queue = [i for i in range(n) if forward[i] == 0]
    while queue:
        node = queue.pop(0) # take the first node in queue out
        permutation.append(node+1) # here is node+1 because we -1 when we create the graph
        for post_node in range(n):
            if graph[node][post_node] == 1:
                forward[post_node] -=1 # this step is to -1 from the number of the preceding nodes of all post-nodes
                if forward[post_node] == 0:
                    queue.append(post_node)
    if len(permutation) != n: # this means that it is possible to create a permutation satisfying the conditions
        return []
    return permutation

# the code you provided in the moodle for Trotter-Johnson ordering 
def trotter_johnson_rank_recursive(perm:list) -> int:
    """
    Calculates the rank of perm for numbers {1,..,len(perm)} for the Trotter-Johnson order recursively
    """
    rank=0
    n=len(perm)
    if n>1:
        k=0
        while perm[k]!=n:
            k=k+1               #We find where n is in the permutation
        high_perm = []          
        if k<n-1:
            high_perm = perm[k+1:]
        rec_perm = perm[:k]+high_perm  #The numbers at the right of n will be moved one place to the left
        rec_rank = trotter_johnson_rank_recursive(rec_perm) #We recursively calculate the rank of the new permutation
        if rec_rank%2:                  #According to whether the recursive permutation was odd or even, we know if the position of n counts from the leftmost position or the rightmost position
            rank = n*rec_rank + k
        else:
            rank = n*rec_rank + (n-1-k)
    return rank

def main():
    n,input = read()
    graph = create_graph(n,input)
    permutation = create_permutation(graph)
    if not permutation:
        print("it is impossible to satisfy")
    else:
        print(f"{trotter_johnson_rank_recursive(permutation)}")

if __name__ == "__main__":
    main()



