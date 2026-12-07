"""Lecture VI check, part 2 (compiled; small retinas only -- Feynman rule 23: a finite check doesn't see infinity).
The 1967 transcription (S09, flagged by the seed as partly a summary) says: 'the predicate "X has a single
connected component OR X contains a hole" has order 2, using the Euler relation'. Test it on small retinas:
least order k of masks for which psi = [X connected OR X has a hole] is a linear threshold function.
Conventions: black 4-connected; a hole is a white 8-component not touching the border; empty X counts as
not connected. Also: least order for [Euler number of X <= 0] (= components - holes <= 0) on the same retinas."""
import itertools, numpy as np
from scipy.optimize import linprog
from collections import deque
def comps(g, val, nbrs):
    H, W = g.shape; seen = np.zeros_like(g, bool); out = []
    for i in range(H):
        for j in range(W):
            if g[i, j] == val and not seen[i, j]:
                q = deque([(i, j)]); seen[i, j] = True; border = False
                while q:
                    a, b = q.popleft(); border |= a in (0, H-1) or b in (0, W-1)
                    for da, db in nbrs:
                        x, y = a+da, b+db
                        if 0 <= x < H and 0 <= y < W and g[x, y] == val and not seen[x, y]:
                            seen[x, y] = True; q.append((x, y))
                out.append(border)
    return out
N4 = ((1, 0), (-1, 0), (0, 1), (0, -1)); N8 = N4 + ((1, 1), (1, -1), (-1, 1), (-1, -1))
def feats(H, W, bn=None, wn=None):
    cells = [(i, j) for i in range(H) for j in range(W)]
    figs = []
    for bits in itertools.product([0, 1], repeat=H*W):
        g = np.array(bits, dtype=np.uint8).reshape(H, W)
        c = len(comps(g, 1, bn)); h = sum(1 for b in comps(g, 0, wn) if not b)
        figs.append((bits, c, h))
    return cells, figs
def least_order(H, W, pred, bn, wn, kmax=5):
    cells, figs = feats(H, W, bn, wn); n = H*W
    for k in range(0, kmax+1):
        masks = [m for r in range(k+1) for m in itertools.combinations(range(n), r)]
        A = []; b = []
        for bits, c, h in figs:
            f = [1.0 if all(bits[i] for i in m) else 0.0 for m in masks]
            s = 1 if pred(c, h) else -1
            A.append([-s*x for x in f] + [s]); b.append(-1)
        r = linprog(np.zeros(len(masks)+1), A_ub=A, b_ub=b, bounds=[(None, None)]*(len(masks)+1), method='highs')
        if r.status == 0: return k
    return f'>{kmax}'
out = []
for name, bn, wn in (('black 4-connected / white 8-connected', N4, N8), ('black 8-connected / white 4-connected', N8, N4)):
    for (H, W) in ((2, 3), (3, 3), (3, 4)):
        k1 = least_order(H, W, lambda c, h: c == 1 or h >= 1, bn, wn)
        k2 = least_order(H, W, lambda c, h: c - h <= 0, bn, wn)
        out.append(f"[{name}] {H}x{W} retina: least order for [connected OR hole] = {k1}; for [Euler number <= 0] = {k2}")
s = "\n".join(out); print(s); open("l06_euler_output.txt", "w").write(s + "\n")
