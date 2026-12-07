"""Lecture II check (trust level: compiled). Minsky 1954, dissertation section 5/4.2.3 (PDF pp. 188-190).
Delay law (2): t[a,j+1] - t[a,j] = K - rho*(t[a,j] - t[a+1,j+1]),  0 < rho < 1,
for s pulses on a cycle of n cells, with t[a+s, j+n] = t[a,j].
In deviations (eq. 5): d[a,j+1] - d[a,j] = rho*(d[a+1,j+1] - d[a,j]),  d[a+s,j+n] = d[a,j].
Theorem 5/4.2.3: pulses approach constant velocity and equal spacing; deviations exponentially damped.
Part A: iterate eq. (5) from random initial deviations; report the spread after each lap.
Part B: the linear lap map's eigenvalues: one eigenvalue 1 (the phase), the rest inside the unit circle.
Part C: break it on purpose: rho = 0 (no damping) and rho = 1.5 (outside the theorem's range).
Part D: the p. 5-18 arithmetic: for s=2..30, every N >= s^2-1 is p*s+q*(s+1); the sharp threshold."""
import numpy as np
def lap_matrix(s, n, rho):
    # state: d[a, j] for a=1..s, j = 0..n-1 (one lap of history). Produce next lap j = n..2n-1.
    # d[a,j+1] = (1-rho) d[a,j] + rho d[a+1,j+1];  d[s+1, j+1] = d[1, j+1-n].
    dim = s*n
    idx = lambda a, j: a*n + j          # a in 0..s-1, j in 0..n-1 (window)
    M = np.zeros((dim, dim))
    # express each new value as a linear combination of the old window
    new = {}
    for j in range(n, 2*n):
        for a in reversed(range(s)):
            prev = new[(a, j-1)] if j-1 >= n else np.eye(dim)[idx(a, j-1)]
            if a+1 < s:
                ahead = new[(a+1, j)]
            else:
                jj = j - n
                ahead = new[(0, jj)] if jj >= n else np.eye(dim)[idx(0, jj)]
            new[(a, j)] = (1-rho)*prev + rho*ahead
    for a in range(s):
        for j in range(n):
            M[idx(a, j)] = new[(a, j+n)]
    return M
def spread(v, s, n):
    d = v.reshape(s, n)
    return float(np.ptp(d[:, -1] - d[:, -1].mean())) if s > 1 else 0.0
out = []
rng = np.random.default_rng(1954)
for (s, n) in [(2, 10), (3, 12), (5, 17)]:
    for rho in (0.3, 0.7):
        M = lap_matrix(s, n, rho)
        ev = np.sort(np.abs(np.linalg.eigvals(M)))[::-1]
        v = rng.normal(0, 1, s*n)
        sp = [spread(v, s, n)]
        for lap in range(12):
            v = M @ v; sp.append(spread(v, s, n))
        out.append(f"s={s} pulses, n={n} cells, rho={rho}: |eigenvalues| top three {ev[0]:.4f} {ev[1]:.4f} {ev[2]:.4f}")
        out.append("   spread of deviations at laps 0,2,4,...,12: " + " ".join(f"{x:.2e}" for x in sp[::2]))
out.append("Break it on purpose:")
for rho in (0.0, 1.5):
    s, n = 3, 12
    M = lap_matrix(s, n, rho)
    ev = np.sort(np.abs(np.linalg.eigvals(M)))[::-1]
    v = rng.normal(0, 1, s*n); sp = [spread(v, s, n)]
    for lap in range(12):
        v = M @ v; sp.append(spread(v, s, n))
    out.append(f"s=3, n=12, rho={rho}: |eigenvalues| top three {ev[0]:.4f} {ev[1]:.4f} {ev[2]:.4f}")
    out.append("   spread at laps 0,2,...,12: " + " ".join(f"{x:.2e}" for x in sp[::2]))
out.append("p. 5-18 arithmetic (N = p*s + q*(s+1)):")
ok = True; sharp = []
for s in range(2, 31):
    rep = set(p*s+q*(s+1) for p in range(0, s*s) for q in range(0, s*s))
    ok &= all(N in rep for N in range(s*s-1, s*s*s))
    last_missing = max(N for N in range(0, s*s) if N not in rep)
    sharp.append(last_missing + 1)
out.append(f"   every N in [s^2-1, s^3) representable for s=2..30: {ok}")
out.append(f"   smallest threshold that works (largest gap + 1) equals s^2 - s for all s=2..30: {all(sharp[i]==(i+2)**2-(i+2) for i in range(len(sharp)))}")
s = "\n".join(out); print(s); open('l02_cycles_output.txt', 'w').write(s + "\n")

# Part E: the dissertation's example on p. 5-17 (PDF p. 183): N = 10, /F/ = {2, 3}.
# An F-active pattern = a cyclic sequence of gaps, each in /F/, summing to N; count up to rotation.
def necklaces(N, F):
    comps = []
    def rec(rem, acc):
        if rem == 0: comps.append(tuple(acc)); return
        for k in F:
            if k <= rem: rec(rem-k, acc+[k])
    rec(N, [])
    canon = set(min(c[i:]+c[:i] for i in range(len(c))) for c in comps)
    return sorted(canon)
nk = necklaces(10, (2, 3))
def gaps(js, N=10): return tuple((js[(i+1)%len(js)]-js[i])%N or N for i in range(len(js)))
def canon(c): return min(c[i:]+c[:i] for i in range(len(c)))
extra = [f"Part E: N=10, /F/={{2,3}}: gap cycles up to rotation: {nk}",
         f"   count = {len(nk)}. The dissertation's two, as typed: (J10,J2,J4,J7) gaps {gaps((10,2,4,7))}, (Jn=J10,J2,J5,J8) gaps {gaps((10,2,5,8))}",
         f"   same necklace up to rotation? {canon(gaps((10,2,4,7)))==canon(gaps((10,2,5,8)))}"]
print("\n".join(extra)); open('l02_cycles_output.txt', 'a').write("\n".join(extra) + "\n")
