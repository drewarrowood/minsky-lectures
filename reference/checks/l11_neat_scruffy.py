"""Lecture XI check: 'Logical vs. Analogical or Symbolic vs. Connectionist or Neat vs. Scruffy' (1990/1991).
Trust label: compiled. Run: OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 python3 l11_neat_scruffy.py
A. The three disjunctive forms AvBvCvD, all pairs, all triples: distance by shared terms vs by truth table vs as S(n).
B. The 'parallel paradox': k items active at once, either superposed in one shared N-dim code or given N/k dims each.
C. Recursion: nesting depth with a capped counter (b bits) vs a stack; Dyck-1 strings.
D. Opacity: train a small net on 'at least 2 of 8 inputs on'; can a linear probe read the count from its hidden layer?
"""
import os, itertools, random
os.environ.setdefault('OMP_NUM_THREADS', '1')
import numpy as np
rng = np.random.default_rng(11); prng = random.Random(11)

# ---------- A ----------
V = 'ABCD'
forms = {n: {frozenset(c) for c in itertools.combinations(V, n)} for n in (1, 2, 3)}
def truth(n): return [sum(bits) >= n for bits in itertools.product((0, 1), repeat=4)]
def jacc(a, b): return len(a & b) / len(a | b)
for a, b in ((1, 2), (2, 3), (1, 3)):
    hd = sum(x != y for x, y in zip(truth(a), truth(b)))
    print(f"A. S({a}) vs S({b}): shared terms (Jaccard) {jacc(forms[a], forms[b]):.2f}; terms {len(forms[a])} vs {len(forms[b])}; "
          f"truth tables differ on {hd}/16 inputs; as S(n) the index differs by {abs(a-b)}")
print("A. note: each form is 'at least n true' (n=1,2,3); 'exactly n true' would be a different function, e.g. exactly-1 differs from S(1) on",
      sum(x != (sum(bits) == 1) for x, bits in zip(truth(1), itertools.product((0, 1), repeat=4))), "inputs")

# ---------- B ----------
N, M, trials = 512, 1000, 300
D = rng.choice([-1.0, 1.0], size=(M, N))
print(f"B. N={N} units, dictionary of {M} random items; k items must be held and read out at once ({trials} trials each)")
for k in (1, 2, 4, 8, 16, 32, 64):
    ok_s = ok_p = 0
    for t in range(trials):
        items = rng.choice(M, k, replace=False)
        # shared: superpose all k codes in the same N units, read out the top-k correlations
        s = (D[items] * np.where(rng.random((k, N)) < 0.2, -1, 1)).sum(0); top = np.argsort(D @ s)[-k:]   # same 20% noise per item
        ok_s += set(top) == set(items)
        # partitioned: N//k units each; item j is written into its own slice and read out alone
        w = N // k; allok = True
        for j, it in enumerate(items):
            sl = slice(j * w, (j + 1) * w)
            noisy = D[it, sl] * np.where(rng.random(w) < 0.2, -1, 1)   # 20% bit noise in every slice
            allok &= int(np.argmax(D[:, sl] @ noisy)) == it
        ok_p += allok
    print(f"B. k={k:2d}: shared code (20% noise) all-k correct {ok_s/trials:.2f}; partitioned ({N//k} units each, 20% noise) all-k correct {ok_p/trials:.2f}")

# ---------- C ----------
def dyck(depth_max, length):
    s, d = [], 0
    while len(s) < length:
        if d == 0 or (d < depth_max and prng.random() < 0.5): s.append('('); d += 1
        else: s.append(')'); d -= 1
    s += [')'] * d
    return ''.join(s)
def corrupt(s):
    i = prng.randrange(len(s)); return s[:i] + (')' if s[i] == '(' else '(') + s[i+1:]
def valid_stack(s):
    st = []
    for ch in s:
        if ch == '(': st.append(ch)
        elif not st: return False
        else: st.pop()
    return not st
def valid_capped(s, bits):
    cap = 2 ** bits - 1; d = 0
    for ch in s:
        if ch == '(': d = min(d + 1, cap)          # saturates: a unit with b bits of precision
        else:
            if d == 0: return False
            d -= 1
    return d == 0
for depth in (4, 8, 16, 64):
    strings = [dyck(depth, 4 * depth) for _ in range(400)]
    strings += [corrupt(x) for x in strings]
    truthv = [valid_stack(x) for x in strings]
    for bits in (2, 4, 8):
        acc = np.mean([valid_capped(x, bits) == t for x, t in zip(strings, truthv)])
        line = line + f"; {bits}-bit counter {acc:.3f}" if bits > 2 else f"C. max depth {depth:3d}: 2-bit counter {acc:.3f}"
    print(line + f"; stack {np.mean([valid_stack(x) == t for x, t in zip(strings, truthv)]):.3f}")


# two bracket types: a counter (any precision) can't check that ']' closes '['; a stack can
def dyck2(depth_max, length):
    s, st = [], []
    while len(s) < length:
        if not st or (len(st) < depth_max and prng.random() < 0.5):
            c = prng.choice('(['); s.append(c); st.append(c)
        else: s.append(')' if st.pop() == '(' else ']')
    while st: s.append(')' if st.pop() == '(' else ']')
    return ''.join(s)
def swap_type(s):
    idx = [i for i, ch in enumerate(s) if ch in ')]']; i = prng.choice(idx)
    return s[:i] + (']' if s[i] == ')' else ')') + s[i+1:]
def valid2_stack(s):
    st = []
    for ch in s:
        if ch in '([': st.append(ch)
        elif not st or {')': '(', ']': '['}[ch] != st.pop(): return False
    return not st
def valid2_counter(s):
    d = 0
    for ch in s:
        d += 1 if ch in '([' else -1
        if d < 0: return False
    return d == 0
strings = [dyck2(16, 64) for _ in range(400)]; strings += [swap_type(x) for x in strings]
tv = [valid2_stack(x) for x in strings]
print(f"C. two bracket types, depth 16, half the strings with one closer's type swapped: unbounded counter {np.mean([valid2_counter(x) == t for x, t in zip(strings, tv)]):.3f}; stack {np.mean([valid2_stack(x) == t for x, t in zip(strings, tv)]):.3f}")

# ---------- D ----------
n = 8
X = np.array(list(itertools.product((0, 1), repeat=n)), float); cnt = X.sum(1); y = (cnt >= 2).astype(float)
H = 16
W1 = rng.normal(0, 0.5, (n, H)); b1 = np.zeros(H); W2 = rng.normal(0, 0.5, H); b2 = 0.0
sig = lambda z: 1 / (1 + np.exp(-z))
lr = 0.5
for ep in range(4000):
    h = np.tanh(X @ W1 + b1); p = sig(h @ W2 + b2)
    g = (p - y) / len(y)
    gW2 = h.T @ g; gb2 = g.sum(); gh = np.outer(g, W2) * (1 - h ** 2)
    W1 -= lr * X.T @ gh; b1 -= lr * gh.sum(0); W2 -= lr * gW2; b2 -= lr * gb2
h = np.tanh(X @ W1 + b1); p = sig(h @ W2 + b2)
acc = np.mean((p > 0.5) == (y > 0.5))
# probe: linear regression from hidden layer to the count of 'on' inputs
A_ = np.c_[h, np.ones(len(h))]; coef, *_ = np.linalg.lstsq(A_, cnt, rcond=None)
pred = A_ @ coef; r2 = 1 - ((cnt - pred) ** 2).sum() / ((cnt - cnt.mean()) ** 2).sum()
cv = np.mean(np.std(W1, 0) / (np.abs(np.mean(W1, 0)) + 1e-9))
print(f"D. 8-input net, 16 hidden units, trained on 'at least 2 on': accuracy {acc:.3f} on all 256 inputs")
print(f"D. linear probe on the hidden layer recovers the count: R^2 = {r2:.3f}; rounded probe exact on {np.mean(np.round(pred)==cnt):.3f} of inputs")
print(f"D. first-layer weights per hidden unit: mean |std/mean| = {cv:.2f} (0 would mean every input weighted equally, i.e. S(n) visible on the surface)")
