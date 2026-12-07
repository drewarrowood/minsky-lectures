"""Lecture VI check (trust level: compiled; LPs solved by scipy/HiGHS, exact-arithmetic recheck where stated).
A. Parity order (1967 paper, III; Perceptrons Ch. 3, unread): for |R| = n = 1..7, the least k such that
   parity is a linear threshold function of the masks of size <= k. LP: find a, theta with margin 1.
B. The polynomial step of the 1967 proof: after group-averaging, P(j) = sum_i a_i C(j,i) must change sign
   n times on j = 0..n, so deg P >= n. We exhibit, for n = 6, the averaged solution and its sign changes.
C. Theorem 0.8 (Perceptrons Introduction, read): four figures X00, X01, X10, X11 on a 9 x W grid built from
   four strands whose ends are joined in one of two ways. Labels by flood fill: X00, X11 disconnected,
   X01, X10 connected. Key step of the proof: for every window of diameter < the end separation,
   the multiset {X00|w, X11|w} equals {X01|w, X10|w}; so any sum of window-local predicates satisfies
   S(X00) + S(X11) = S(X01) + S(X10), and no threshold separates. Checked for every window, then by LP
   over ALL functions supported in such windows (one indicator per window and local pattern).
   Break it on purpose: with windows as wide as the figure, the LP becomes feasible.
D. Gamba shape (seed check_gamba_parity, re-derived): parity on n points from n order-1 threshold units
   [|X| >= k] with weights (-1)^(k+1): exhaustive for n = 1..12."""
import itertools, numpy as np
from math import comb
from scipy.optimize import linprog
from collections import deque, Counter
out = []
def parity_lp(n, k):
    pts = range(n); masks = [m for r in range(k+1) for m in itertools.combinations(pts, r)]
    X = list(itertools.product([0, 1], repeat=n)); A = []; b = []
    for x in X:
        feats = [1.0 if all(x[i] for i in m) else 0.0 for m in masks]
        s = 1 if sum(x) % 2 else -1          # want s * (a.f - theta) >= 1
        A.append([-s*f for f in feats] + [s]); b.append(-1)
    r = linprog(np.zeros(len(masks)+1), A_ub=A, b_ub=b, bounds=[(None, None)]*(len(masks)+1), method='highs')
    return r.status == 0, r
rows = []
for n in range(1, 8):
    kmin = next(k for k in range(n+1) if parity_lp(n, k)[0])
    rows.append(f"n={n}: least order {kmin}")
out.append("A. parity, least order of masks needed: " + "; ".join(rows))
# B: symmetric (group-averaged) form: coefficient c_i per mask size; P(j) = sum_i c_i C(j,i)
n = 6
A = []; b = []
for j in range(n+1):
    s = 1 if j % 2 else -1
    A.append([-s*comb(j, i) for i in range(n+1)] + [s]); b.append(-1)
r = linprog(np.zeros(n+2), A_ub=A, b_ub=b, bounds=[(None, None)]*(n+2), method='highs')
c = r.x[:n+1]; th = r.x[n+1]
P = [sum(c[i]*comb(j, i) for i in range(n+1)) - th for j in range(n+1)]
signs = ''.join('+' if p > 0 else '-' for p in P)
out.append(f"B. n=6 averaged solution: P(j)-theta for j=0..6 has signs {signs} ({sum(1 for a, b2 in zip(signs, signs[1:]) if a != b2)} sign changes); top coefficient c_6 = {c[6]:.3g} (nonzero, so the size-6 mask is used)")
A5 = [row[:n] + [row[-1]] for row in A]
r5 = linprog(np.zeros(n+1), A_ub=A5, b_ub=b, bounds=[(None, None)]*(n+1), method='highs')
out.append(f"   same with masks of size <= 5 only: LP status {r5.status} ({'infeasible' if r5.status == 2 else 'FEASIBLE?!'})")
# C: four figures
H, W = 9, 40
def figure(left, right):
    g = np.zeros((H, W), dtype=np.uint8)
    c0, c1 = 4, W-5
    for row in (1, 3, 5, 7): g[row, c0:c1+1] = 1
    def end(col, state, outward):
        if state == 0:
            g[1:4, col] = 1; g[5:8, col] = 1
        else:
            g[3:6, col] = 1
            oc = col + 2*outward
            g[1:8, oc] = 1; g[1, min(col, oc):max(col, oc)+1] = 1; g[7, min(col, oc):max(col, oc)+1] = 1
    end(c0, left, -1); end(c1, right, +1)
    return g
def components(g):
    seen = np.zeros_like(g, dtype=bool); comp = 0
    for i in range(H):
        for j in range(W):
            if g[i, j] and not seen[i, j]:
                comp += 1; q = deque([(i, j)]); seen[i, j] = True
                while q:
                    a, b2 = q.popleft()
                    for da, db in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        x, y = a+da, b2+db
                        if 0 <= x < H and 0 <= y < W and g[x, y] and not seen[x, y]:
                            seen[x, y] = True; q.append((x, y))
    return comp
F = {(l, r): figure(l, r) for l in (0, 1) for r in (0, 1)}
lab = {k: components(v) for k, v in F.items()}
out.append(f"C. components: X00={lab[(0,0)]}, X01={lab[(0,1)]}, X10={lab[(1,0)]}, X11={lab[(1,1)]} (1 = connected)")
def windows(D):
    for i in range(0, max(1, H-D+1)):
        for j in range(0, W-D+1):
            yield (i, j, D)
def check_identity(D):
    bad = 0; nw = 0
    for (i, j, d) in windows(D):
        nw += 1
        pat = {k: F[k][i:i+d, j:j+d].tobytes() for k in F}
        if Counter([pat[(0, 0)], pat[(1, 1)]]) != Counter([pat[(0, 1)], pat[(1, 0)]]): bad += 1
    return nw, bad
def lp_windows(D):
    feats = {k: [] for k in F}; cols = []
    for (i, j, d) in windows(D):
        pats = sorted(set(F[k][i:i+d, j:j+d].tobytes() for k in F))
        for p in pats:
            for k in F: feats[k].append(1.0 if F[k][i:i+d, j:j+d].tobytes() == p else 0.0)
    A = []; b = []
    for k in F:
        s = 1 if lab[k] == 1 else -1
        A.append([-s*f for f in feats[k]] + [s]); b.append(-1)
    m = len(feats[(0, 0)])
    r = linprog(np.zeros(m+1), A_ub=A, b_ub=b, bounds=[(-1e6, 1e6)]*(m+1), method='highs')
    return m, r.status
for D in (9, 20):
    nw, bad = check_identity(D); m, st = lp_windows(D)
    out.append(f"   windows {D}x{D} (end separation {W-9} columns): {nw} windows, identity fails in {bad}; LP over {m} window-local indicators: {'infeasible' if st == 2 else 'FEASIBLE'}")
nw, bad = check_identity(W); m, st = lp_windows(W)
out.append(f"   break it on purpose, windows {W} wide (see both ends): identity fails in {bad} of {nw}; LP: {'infeasible' if st == 2 else 'FEASIBLE'}")
# D: Gamba
ok = True
for n in range(1, 13):
    for x in itertools.product([0, 1], repeat=n):
        s = sum(x); val = sum(((-1)**(k+1)) * (1 if s >= k else 0) for k in range(1, n+1))
        ok &= ((val > 0.5) == (s % 2 == 1))
out.append(f"D. parity from n order-1 threshold units [|X|>=k], weights (-1)^(k+1), threshold 1/2, exhaustive n=1..12: {ok}")
s = "\n".join(out); print(s); open("l06_theorems_output.txt", "w").write(s + "\n")
