import itertools,json,numpy as np
from statistics import NormalDist
# Two equally likely independent cluster selections, each of size two.
clusters=[np.array([1.,3.]),np.array([5.,7.])]
means=[float(np.concatenate([clusters[i] for i in ids]).mean()) for ids in itertools.product(range(2),repeat=2)]
assert means==[2.,4.,4.,6.]
t0=4.; q=np.quantile(means,[.025,.975]); basic=2*t0-q[::-1]; sd=np.std(means,ddof=1); z=NormalDist().inv_cdf(.975)
rep=np.array([[1.,2.,3.,4.],[6.,4.,2.,0.]])
center=np.array([2.5,3.]); se=rep.std(axis=1,ddof=1); maxdev=np.max(np.abs((rep-center[:,None])/se[:,None]),axis=0)
assert np.allclose(maxdev,[1.161895,0.387298,0.387298,1.161895],atol=1e-6)
print(json.dumps(dict(cluster_means=means,percentile=q.tolist(),basic=basic.tolist(),normal=[t0-z*sd,t0+z*sd],max_deviation=maxdev.tolist(),critical_95=float(np.quantile(maxdev,.95))),indent=2))
