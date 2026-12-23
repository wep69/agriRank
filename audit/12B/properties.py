import numpy as np
from scipy.stats import rankdata
rng=np.random.default_rng(1202)
def direct(gs):
 p=np.array([[np.mean((a[:,None]>b)+.5*(a[:,None]==b)) for b in gs] for a in gs]);w=np.array([len(a) for a in gs],float);w/=w.sum();return p@w,p.mean(1)
def ranks(gs):
 return np.array([[(rankdata(np.r_[a,b])[:len(a)].sum()-len(a)*(len(a)+1)/2)/(len(a)*len(b)) for b in gs] for a in gs])
for i in range(1000):
 g=[rng.integers(-3,6,n) for n in (5,7,9)];w=np.array([5,7,9])/21;a,b=direct(g);P=ranks(g)
 assert np.allclose(P@w,a) and np.allclose(P.mean(1),b)
 assert np.isclose(a@w,.5) and np.isclose(b.mean(),.5)
 assert np.allclose(direct([7+3*x for x in g]),(a,b))
 assert np.allclose(direct([-x for x in g]),(1-a,1-b))
 assert np.allclose(direct([rng.permutation(x) for x in g]),(a,b))
 assert np.allclose(direct([np.tile(x,2) for x in g]),(a,b))
print('1000 independent property scenarios passed; Python implementation only.')
