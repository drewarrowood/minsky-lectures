# Run with OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 (the shared box is heavily loaded; threaded BLAS stalls).
"""Lecture VII check (trust level: compiled; numpy/scipy, fixed seeds).
A. Rosenblatt's S-A-R shape with FIXED random A-units (the 'random perceptrons' of Perceptrons 0.8, family 4):
   each A-unit is a threshold of s randomly chosen retina points with random +-1 weights and a random threshold;
   only the A->R weights are free. Parity on n = 6 points: is it representable (LP feasibility) with N A-units?
   Fraction of 20 random draws that are feasible, for fan-in s = 2, 4, 6 and N = 8 .. 256.
B. The elementary perceptron error-correction rule on XOR with raw inputs (order 1): the weight vector
   revisits a state, so the rule cycles forever; with the order-2 mask added, it converges.
C. Multi-layer net trained by back-propagation (modern form: sigmoid hidden layer, cross-entropy, full batch):
   parity on n = 2..8 points, 2n hidden units, 10 seeds each: how many reach 100% on all 2^n inputs.
D. Connectedness on a 4x4 retina (all 65,536 figures, black 4-connected, empty = not connected):
   the same kind of net, 64 hidden units, trained on a random 70% and tested on the other 30%.
   Compare with a single-layer perceptron (order 1) and with an order-2 feature perceptron."""
import itertools, numpy as np
from scipy.optimize import linprog
from collections import deque
out = []
rng = np.random.default_rng(1958)
n = 6
X = np.array(list(itertools.product([0, 1], repeat=n)), dtype=float)
y = (X.sum(1) % 2 == 1)
def a_units(N, s):
    U = []
    for _ in range(N):
        idx = rng.choice(n, size=s, replace=False); w = rng.choice([-1, 1], size=s)
        th = rng.integers(-s, s+1) + 0.5
        U.append((idx, w, th))
    return np.array([[1.0 if (x[idx] @ w) > th else 0.0 for (idx, w, th) in U] for x in X])
def feasible(F, y):
    sgn = np.where(y, 1, -1)
    A = -(sgn[:, None] * np.hstack([F, -np.ones((len(F), 1))])); b = -np.ones(len(F))
    r = linprog(np.zeros(F.shape[1]+1), A_ub=A, b_ub=b, bounds=[(None, None)]*(F.shape[1]+1), method='highs')
    return r.status == 0
rows = []
for s in (2, 4, 6):
    cells = []
    for N in (8, 16, 32, 64, 128, 256):
        ok = sum(feasible(a_units(N, s), y) for _ in range(20))
        cells.append(f"N={N}:{ok}/20")
    rows.append(f"fan-in {s}: " + " ".join(cells))
out.append("A. parity on 6 points, fixed random A-units, only output weights free (feasible draws):\n   " + "\n   ".join(rows))
# B
def perceptron_rule(F, y, maxepochs=1000):
    w = np.zeros(F.shape[1]+1); seen = set(); Fb = np.hstack([F, np.ones((len(F), 1))])
    for ep in range(maxepochs):
        errs = 0
        for f, t in zip(Fb, y):
            pred = (f @ w) > 0
            if pred != t:
                w = w + (1 if t else -1) * f; errs += 1
            key = tuple(w)
            if key in seen and errs: pass
        if errs == 0: return 'converged', ep+1
        k = tuple(w)
        if k in seen: return 'cycle (weight vector repeats at end of epoch)', ep+1
        seen.add(k)
    return 'no convergence', maxepochs
X2 = np.array([[0, 0], [0, 1], [1, 0], [1, 1]], dtype=float); y2 = np.array([0, 1, 1, 0], bool)
r1 = perceptron_rule(X2, y2); r2 = perceptron_rule(np.hstack([X2, (X2[:, 0]*X2[:, 1])[:, None]]), y2)
out.append(f"B. perceptron rule on XOR, raw inputs: {r1[0]} after {r1[1]} epochs; with the order-2 mask x1*x2 added: {r2[0]} after {r2[1]} epochs")
# C
def train_mlp(Xt, yt, H, seed, epochs=3000, lr=0.05):
    g = np.random.default_rng(seed)
    P = [g.normal(0, 1, (Xt.shape[1], H)), g.normal(0, 1, H), g.normal(0, 1/np.sqrt(H), H), np.zeros(1)]
    M = [np.zeros_like(p) for p in P]; V = [np.zeros_like(p) for p in P]
    Xc = Xt*2-1
    for ep in range(1, epochs+1):
        h = np.tanh(Xc @ P[0] + P[1]); z = h @ P[2] + P[3][0]; p = 1/(1+np.exp(-np.clip(z, -30, 30)))
        d = (p - yt)/len(yt)
        dh = np.outer(d, P[2]) * (1-h**2)
        G = [Xc.T @ dh, dh.sum(0), h.T @ d, np.array([d.sum()])]
        for i in range(4):
            M[i] = 0.9*M[i] + 0.1*G[i]; V[i] = 0.999*V[i] + 0.001*G[i]**2
            P[i] -= lr * (M[i]/(1-0.9**ep)) / (np.sqrt(V[i]/(1-0.999**ep)) + 1e-8)
    return lambda Xq: (np.tanh((Xq*2-1) @ P[0] + P[1]) @ P[2] + P[3][0]) > 0
import time; T0 = time.time()
cells = []
for m in range(2, 9):
    Xm = np.array(list(itertools.product([0, 1], repeat=m)), float); ym = (Xm.sum(1) % 2 == 1).astype(float)
    ok = sum(int((train_mlp(Xm, ym, 2*m, seed)(Xm) == (ym > 0.5)).all()) for seed in range(10))
    cells.append(f"n={m}:{ok}/10")
out.append("C. back-propagation, 2n tanh hidden units, parity, seeds reaching 100%: " + " ".join(cells))
# D
Hh, Ww = 4, 4
def connected(bits):
    g = np.array(bits).reshape(Hh, Ww); pts = list(zip(*np.nonzero(g)))
    if not pts: return False
    seen = {pts[0]}; q = deque([pts[0]])
    while q:
        a, b = q.popleft()
        for da, db in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            x, z = a+da, b+db
            if 0 <= x < Hh and 0 <= z < Ww and g[x, z] and (x, z) not in seen: seen.add((x, z)); q.append((x, z))
    return len(seen) == len(pts)
XD = np.array(list(itertools.product([0, 1], repeat=16)), float); yD = np.array([connected(b) for b in XD.astype(int)])
perm = rng.permutation(len(XD)); cut = int(0.7*len(XD)); tr, te = perm[:cut], perm[cut:]
base = max(yD[te].mean(), 1-yD[te].mean())
sub = rng.choice(tr, size=8000, replace=False)   # train on 8,000 of the 45,875 training figures (CPU budget)
f = train_mlp(XD[sub], yD[sub].astype(float), 64, 0, epochs=1500, lr=0.01)
acc_sub = (f(XD[sub]) == yD[sub]).mean()
acc_tr = acc_sub; acc_te = (f(XD[te]) == yD[te]).mean()
def lsq_threshold_acc(F):
    Fb = np.hstack([F, np.ones((len(F), 1))]); t = np.where(yD, 1.0, -1.0)
    w, *_ = np.linalg.lstsq(Fb[tr], t[tr], rcond=None)
    return ((Fb[tr] @ w > 0) == yD[tr]).mean(), ((Fb[te] @ w > 0) == yD[te]).mean()
o1 = lsq_threshold_acc(XD)
pairs = list(itertools.combinations(range(16), 2)); F2 = np.hstack([XD, np.array([XD[:, i]*XD[:, j] for i, j in pairs]).T])
o2 = lsq_threshold_acc(F2)
out.append(f"D. connectedness, 4x4, {int(yD.sum())} of 65536 figures connected; test-set majority baseline {base:.3f}\n   order-1 linear (least squares): train {o1[0]:.3f} test {o1[1]:.3f}\n   order-2 features (least squares): train {o2[0]:.3f} test {o2[1]:.3f}\n   back-propagation, 64 hidden units, 8,000 training figures: train {acc_tr:.3f} test {acc_te:.3f}")
s = "\n".join(out); print(s); open("l07_rosenblatt_output.txt", "w").write(s + "\n")
