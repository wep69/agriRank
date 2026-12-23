import numpy as np, csv, pathlib
from scipy.stats import norm
rng=np.random.default_rng(1203);M=400;B=399;n=20
rows=[]
# Two independent equal-size groups; contrast of relative effects equals superiority minus .5.
for delta in (0,.5,1):
 truth=norm.cdf(delta/np.sqrt(2))-.5; covered=reject=valid=0
 for i in range(M):
  a=rng.normal(delta,1,n);b=rng.normal(0,1,n);t=(a[:,None]>b).mean()-.5
  aa=a[rng.integers(n,size=(B,n))];bb=b[rng.integers(n,size=(B,n))]
  draws=(aa[:,:,None]>bb[:,None,:]).mean(axis=(1,2))-.5
  se=draws.std(ddof=1)
  if se<=0:continue
  c=np.quantile(abs((draws-t)/se),.95); lo,hi=t-c*se,t+c*se;covered+=lo<=truth<=hi;reject+=lo>0 or hi<0;valid+=1
 for metric,count in [('coverage',covered),('reject_zero',reject)]:
  rate=count/valid;rows.append([delta,M,B,valid,truth,metric,rate,np.sqrt(rate*(1-rate)/valid)])
p=pathlib.Path(__file__).resolve().parent/'pilot-results.csv'
with p.open('w') as f:
 w=csv.writer(f);w.writerow(['delta','M','B','valid','truth','metric','rate','mcse']);w.writerows(rows)
print('Pilot completed:',len(rows),'summary rows; independent Python implementation.')
