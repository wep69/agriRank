import csv, pathlib, numpy as np
from scipy.stats import norm
p=pathlib.Path(__file__).resolve().parent
sets=[[1,2,2],[2,3,4,4,5],[1,5]]
P=np.array([[np.mean((np.array(a)[:,None]>b)+.5*(np.array(a)[:,None]==b)) for b in sets] for a in sets]); w=np.array(list(map(len,sets)),float);w/=w.sum()
weighted=P@w; equal=P.mean(axis=1)
assert abs(weighted@w-.5)<1e-14 and abs(equal.mean()-.5)<1e-14
with (p/'effect_oracle.csv').open('w') as f:
 writer=csv.writer(f);writer.writerow(['group','weighted','unweighted']);writer.writerows(zip('ABC',weighted,equal))
point=4.;draws=np.array([1,2,3,4,4,5,5,7,9],float);q=np.quantile(draws,[.025,.975]);bias=draws.mean()-point; se=draws.std(ddof=1);z=norm.ppf(.975)
with (p/'interval_oracle.csv').open('w') as f:
 writer=csv.writer(f);writer.writerow(['method','lower','upper']);writer.writerows([['percentile',*q],['basic',2*point-q[1],2*point-q[0]],['normal',point-bias-z*se,point-bias+z*se]])
# Known exact noiseless response, breakpoint 5, coefficient 2, plateau 20.
x=np.arange(1,10);y=20-2*np.maximum(5-x,0)**2
with (p/'plateau_oracle.csv').open('w') as f:
 writer=csv.writer(f);writer.writerow(['x','y']);writer.writerows(zip(x,y))
print('Independent arithmetic fixtures produced; no R execution.')
