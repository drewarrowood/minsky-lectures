"""Find a balanced-family certificate (Farkas dual) that [connected OR hole] on the 3x3 retina
is not of order <= 2. Black 4-connected, white 8-connected; hole = white 8-component not
touching the border; empty figure not connected. Output: integer weights y on figures
(bitmask, bit 3*r+c), for MinskyPerceptrons/ConnectedOrHole.lean."""
import itertools, numpy as np
from fractions import Fraction
from scipy.optimize import linprog
H = W = 3
cells = [(r, c) for r in range(H) for c in range(W)]
N4 = [(1,0),(-1,0),(0,1),(0,-1)]; N8 = N4 + [(1,1),(1,-1),(-1,1),(-1,-1)]
def comps(S, nb):
    S = set(S); out = []
    while S:
        s = S.pop(); comp = {s}; st = [s]
        while st:
            a, b = st.pop()
            for da, db in nb:
                q = (a+da, b+db)
                if q in S: S.remove(q); comp.add(q); st.append(q)
        out.append(comp)
    return out
def psi(m):
    X = [cells[i] for i in range(9) if m >> i & 1]
    Wh = [cells[i] for i in range(9) if not m >> i & 1]
    conn = len(comps(X, N4)) == 1
    hole = any(all(0 < r < H-1 and 0 < c < W-1 for r, c in C) for C in comps(Wh, N8))
    return conn or hole
lab = [psi(m) for m in range(512)]
cols = [(T, P) for k in range(3) for T in itertools.combinations(range(9), k)
        for r in range(len(T)+1) for P in itertools.combinations(T, r)]
A = []; 
for T, P in cols:
    row = []
    for m in range(512):
        ok = all(((m >> t) & 1) == (t in P) for t in T)
        row.append((1 if lab[m] else -1) * (1 if ok else 0))
    A.append(row)
A = np.array(A, float)
Aeq = np.vstack([A, [1.0 if lab[m] else 0.0 for m in range(512)]])
beq = np.zeros(len(A)+1); beq[-1] = 1
# minimise support size heuristically: minimise sum of y
r = linprog(np.ones(512), A_eq=Aeq, b_eq=beq, bounds=[(0, None)]*512, method='highs')
print("LP status", r.status)
y = r.x
sup = [m for m in range(512) if y[m] > 1e-9]
# exact: nullspace of the balance system restricted to the LP's support
import sympy
M = sympy.Matrix([[int(A[i, m]) for m in sup] for i in range(len(A))])
ns = M.nullspace()
print("nullspace dim on support", len(ns))
v = ns[0]
den = sympy.ilcm(*[x.q for x in v]); v = v * den
g = sympy.igcd(*[int(x) for x in v]); v = v / g
if v[0] < 0: v = -v
yi = {m: int(v[j]) for j, m in enumerate(sup)}
assert all(x > 0 for x in yi.values()), yi
ok = all(sum((1 if lab[m] else -1) * yi[m] * all(((m >> t) & 1) == (t in P) for t in T) for m in sup) == 0
         for T, P in cols)
print("exact integer check", ok, "positive weight", sum(v for m, v in yi.items() if lab[m]))
print("POS", [(m, yi[m]) for m in sup if lab[m]])
print("NEG", [(m, yi[m]) for m in sup if not lab[m]])
