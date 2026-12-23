"""Independent algebraic checks, not an execution of the R implementation."""
import itertools, json
import numpy as np
from scipy.stats import rankdata
rng=np.random.default_rng(20261209)
for i in range(100):
    x=rng.integers(0,8,rng.integers(5,40)); y=rng.integers(0,8,rng.integers(5,40))
    n,m=len(x),len(y)
    q=(x[:,None]>y).astype(float)+.5*(x[:,None]==y)
    r=rankdata(np.r_[x,y]); u=(r[:n]-rankdata(x))/m; v=1-(r[n:]-rankdata(y))/n
    assert np.allclose(u,q.mean(axis=1)) and np.allclose(v,q.mean(axis=0))
    assert np.isclose(u.mean(),v.mean())
for sizes in [(2,2),(2,2,2),(3,2,4),(2,3,2,2)]:
    g=np.array(list(itertools.product(*map(range,sizes))))
    for k in range(2,len(sizes)+1):
        for factors in itertools.combinations(range(len(sizes)),k):
            rest=[j for j in range(len(sizes)) if j not in factors]
            count=0
            for st in itertools.product(*(range(sizes[j]) for j in rest)):
                for pairs in itertools.product(*(list(itertools.combinations(range(sizes[j]),2)) for j in factors)):
                    c=np.ones(len(g),int)
                    for j,v in zip(rest,st): c*=g[:,j]==v
                    for j,(u,v) in zip(factors,pairs): c*=(g[:,j]==u).astype(int)-(g[:,j]==v).astype(int)
                    assert c.sum()==0 and np.abs(c).sum()==2**k
                    for omit in factors:
                        nuisance=np.prod(g[:,[j for j in range(len(sizes)) if j!=omit]]+1,axis=1)
                        assert c@nuisance==0
                    count+=1
            assert count>0
print(json.dumps({"placement_cases":100,"interaction_layouts":4,"result":"passed independent algebraic checks","R_execution":False},indent=2))
