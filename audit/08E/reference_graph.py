from itertools import combinations
edges=list(combinations(range(4),2))
for mask in range(64):
 rejected={e for i,e in enumerate(edges) if mask&(1<<i)}
 allowed=set(edges)-rejected
 groups=[{i} for i in range(4)]+[set(e) for e in allowed]
 assert all(any(set(e)<=g for g in groups)==(e in allowed) for e in edges)
print("64 graph criteria verified; not a test of R implementation")
