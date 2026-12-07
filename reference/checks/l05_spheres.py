"""Lecture V check, part 2 (trust level: compiled; numerical evidence, not proof).
Two theorems about functions on the sphere, tested on random smooth functions:
 E1. Borsuk-Ulam (n=2): for f=(T,H): S^2 -> R^2 there is x with f(x) = f(-x).
 E2. Kakutani (1942): for one f: S^2 -> R there is an orthonormal triple u,v,w with f(u)=f(v)=f(w).
     (The clip in WoS 070 gives Kakutani's theorem with two functions -- temperature and humidity --
      at three points; the statement on the shelf (wiki-Kakutanis_theorem_geometry.txt) has ONE f.)
 E3. Contrast: TWO functions equal at an orthonormal triple. Not a theorem (4 conditions, SO(3) has
     3 dimensions), so we expect it to fail for most functions."""
import numpy as np
from scipy.optimize import minimize
rng = np.random.default_rng(1950)
def rand_fn(deg=4):
    C = rng.normal(size=(deg+1,)*3)
    idx = [(i, j, k) for i in range(deg+1) for j in range(deg+1-i) for k in range(deg+1-i-j)]
    def f(x):
        return sum(C[i, j, k] * x[0]**i * x[1]**j * x[2]**k for (i, j, k) in idx)
    return f
def sph(a): t, p = a; return np.array([np.sin(t)*np.cos(p), np.sin(t)*np.sin(p), np.cos(t)])
def rot(v):
    th = np.linalg.norm(v)
    if th < 1e-12: return np.eye(3)
    k = v/th; K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]])
    return np.eye(3) + np.sin(th)*K + (1-np.cos(th))*K@K
def best(obj, dim, starts=25):
    b = None
    for _ in range(starts):
        r = minimize(obj, rng.uniform(-3, 3, dim), method='Nelder-Mead', options={'xatol': 1e-10, 'fatol': 1e-14, 'maxiter': 6000})
        if b is None or r.fun < b.fun: b = r
    return b.fun
res = {'E1': [], 'E2': [], 'E3': []}
for trial in range(8):
    T, H = rand_fn(), rand_fn()
    scale = np.std([T(sph(rng.uniform(0, 6.3, 2))) for _ in range(200)])
    res['E1'].append(best(lambda a: ((T(sph(a))-T(-sph(a)))**2 + (H(sph(a))-H(-sph(a)))**2)/scale**2, 2))
    def tri(v, fs):
        R = rot(v); u, w, z = R[:, 0], R[:, 1], R[:, 2]
        return sum((g(u)-g(w))**2 + (g(w)-g(z))**2 for g in fs)/scale**2
    res['E2'].append(best(lambda v: tri(v, [T]), 3))
    res['E3'].append(best(lambda v: tri(v, [T, H]), 3))
lines = []
for k, name in [('E1', 'Borsuk-Ulam, 2 functions, antipodal pair'), ('E2', 'Kakutani, 1 function, orthonormal triple'), ('E3', 'NOT a theorem: 2 functions, orthonormal triple')]:
    v = np.array(res[k])
    lines.append(f"{k} {name}: best normalized residual, 8 random degree-4 functions: median {np.median(v):.2e}, max {v.max():.2e}, count below 1e-8: {(v < 1e-8).sum()}/8")
s = "\n".join(lines); print(s); open("l05_spheres_output.txt", "w").write(s + "\n")
