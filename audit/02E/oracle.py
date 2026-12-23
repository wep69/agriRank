import json,math
import numpy as np
# Synthetic quadratic plateau: y=20+4x-.2x^2 up to 10, then 40.
x=np.arange(0,16,dtype=float); y=20+4*np.minimum(x,10)-.2*np.minimum(x,10)**2
assert np.allclose(y[10:],40)
price_ratio=1.3; continuous=(4-price_ratio)/.4; net=y-price_ratio*x; discrete=x[np.isclose(net,net.max())]
assert math.isclose(continuous,6.75) and discrete.tolist()==[7.]
# Increasing Emax: baseline=10, increment=30, ED50=4.
ed=lambda p:4*p/(1-p)
assert math.isclose(ed(.5),4) and math.isclose(ed(.9),36)
print(json.dumps(dict(dose=x.tolist(),yield_curve=y.tolist(),agronomic_optimal_grid=x[np.isclose(y,y.max())].tolist(),minimum_plateau_dose=10.,economic_optimum_continuous=continuous,economic_optimum_integer=discrete.tolist(),ed50=ed(.5),ed90=ed(.9),ed90_exceeds_observed_domain=True),indent=2))
