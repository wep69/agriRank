"""Independent numerical references; does not execute or certify the R code."""
import json
import numpy as np
from scipy.optimize import least_squares
from scipy.special import expit
from scipy.spatial import Delaunay
from pathlib import Path
x=np.linspace(0,8,17)
z=x/8
# All six models on exact deterministic curves, nonlinear fit with direct
# least squares rather than the package's profiled linear coefficients.
def shape(z,p,m):
    r=np.exp(p[0]); loc=p[1] if len(p)>1 else 0
    if m=='mitscherlich':return -np.expm1(-r*z)
    if m=='emax':return z/(r+z)
    if m=='log_logistic':
        with np.errstate(divide='ignore'):return expit(r*(np.log(z)-loc))
    if m=='logistic':return expit(r*(z-loc))
    if m=='gompertz':return np.exp(-np.exp(np.minimum(700,-r*(z-loc))))
    return expit(r*(z-loc))**(1/np.exp(p[2]))
params={'mitscherlich':[np.log(3.2)],'emax':[np.log(.25)],'log_logistic':[np.log(2),np.log(.4)],'logistic':[np.log(8),.375],'gompertz':[np.log(6),.45],'richards':[np.log(8),.45,np.log(1.4)]}
res={}
for m,p in params.items():
    p=np.array(p); true=np.r_[2.,8.,p]; y=true[0]+true[1]*shape(z,p,m)
    f=least_squares(lambda v:v[0]+v[1]*shape(z,v[2:],m)-y,true+0.03,max_nfev=10000,xtol=1e-13,gtol=1e-13,ftol=1e-13)
    err=float(np.max(np.abs(f.fun))); assert f.success and err<1e-6,(m,err)
    res[m]={'max_abs_prediction_error':err,'converged':bool(f.success)}
obs=np.array([[0.,0.],[2.,0.],[0.,2.]])
grid=np.array([[0.,0.],[1.,1.],[2.,2.],[1.5,.6]])
inside=(Delaunay(obs).find_simplex(grid)>=0).tolist(); assert inside==[True,True,False,False]
doses=np.arange(8); y=2+3*np.minimum(doses,4)
opt={str(r):doses[np.isclose(y-r*doses,np.max(y-r*doses))].tolist() for r in (0,4)}
assert opt=={'0':[4,5,6,7],'4':[0]}
result={'scope':'Independent Python mathematical reference; no R execution','curves':res,'hull_membership':inside,'price_scenario_optima':opt}
Path(__file__).with_name('numeric_reference.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
