"""Lecture IX check: K-lines (AI Memo 516, June 1979). Trust label: compiled.
Run single-threaded: OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 python3 l09_klines.py
A. Cross-exclusion persistence: a group of units with self-excitation and mutual inhibition,
   forced on for a few steps then released. Does the forced state persist? Does it with weak inhibition?
   And the 'drop out' rule: two units of one group driven equally.
B. Accumulating K-node: box, chair, table instances in cross-exclusion feature groups; conflicting
   groups cancel; what's left is the common, non-conflicting part.
C. K-recursion: connections needed when a new memory attaches to currently active K-nodes
   rather than to every active P-agent.
D. Localist K-nodes vs a distributed Willshaw net (cited in the memo's references): recall errors
   as memories are added, same number of units.
"""
import os, itertools, random
os.environ.setdefault('OMP_NUM_THREADS', '1')
import numpy as np

# ---------- A ----------
def run_group(n=5, w_self=1.2, w_inh=1.0, force=None, drive=None, T=60, force_steps=5):
    x = np.zeros(n)
    for t in range(T):
        inp = np.zeros(n)
        if force is not None and t < force_steps: inp[force] = 2.0
        if drive is not None: inp += drive
        net = w_self * x - w_inh * (x.sum() - x) + inp - 0.5   # 0.5 = threshold
        x = np.clip(net, 0, 1)
    return x

def run_from(x0, w_self, w_inh, force=None, drive=None, T=60, force_steps=5):
    x = np.array(x0, float); n = len(x)
    for t in range(T):
        inp = np.zeros(n)
        if force is not None and t < force_steps: inp[force] = 2.0
        if drive is not None: inp += drive
        x = np.clip(w_self * x - w_inh * (x.sum() - x) + inp - 0.5, 0, 1)   # 0.5 = threshold
    return x

for ws in (1.6, 0.4):
    x = run_from([0]*5, ws, 1.0, force=2)
    print(f"A. persistence, self-excitation {ws}: unit 2 forced on for 5 steps, then released; after 60 steps {np.round(x,2).tolist()}")
for inh in (1.0, 0.0):
    x = run_from([1, 0, 0, 0, 0], 1.6, inh, force=2)
    print(f"A. reset, inhibition {inh}: unit 0 on and persisting; force unit 2 for 5 steps; after 60 steps {np.round(x,2).tolist()}")
x = run_from([0]*5, 1.6, 1.0, drive=np.array([0, 0.8, 0.8, 0, 0]))
print(f"A. drop-out: units 1 and 2 driven equally (0.8), strong inhibition: {np.round(x,2).tolist()}")
x = run_from([0]*5, 1.6, 1.0, drive=np.array([0, 0.9, 0.8, 0, 0]))
print(f"A. unequal drive (0.9 vs 0.8): {np.round(x,2).tolist()}")
x = run_from([0, 0, 0.001, 0, 0], 1.6, 1.0, drive=np.array([0, 0.8, 0.8, 0, 0]))
print(f"A. equal drive, unit 2 starts 0.001 ahead: {np.round(x,2).tolist()}")
print("A. so plain cross-exclusion never 'drops out': it picks a winner or hangs at a symmetric half-state;"
      " the memo's drop-out needs an extra conflict detector that silences the group")

# ---------- B ----------
groups = {'material': ['wood', 'cardboard', 'metal'], 'legs': ['0', '3', '4'],
          'top': ['flat', 'curved'], 'rigid': ['yes', 'no'], 'height': ['low', 'knee', 'waist'],
          'use': ['storage', 'sitting', 'eating']}
instances = {
    'box':   {'material': 'cardboard', 'legs': '0', 'top': 'flat', 'rigid': 'yes', 'height': 'knee', 'use': 'storage'},
    'chair': {'material': 'wood', 'legs': '4', 'top': 'flat', 'rigid': 'yes', 'height': 'knee', 'use': 'sitting'},
    'table': {'material': 'wood', 'legs': '4', 'top': 'flat', 'rigid': 'yes', 'height': 'waist', 'use': 'eating'},
}
def accumulate(names):
    out = {}
    for g in groups:
        vals = {instances[n][g] for n in names}
        out[g] = vals.pop() if len(vals) == 1 else None    # conflict -> the whole group drops out
    return out
for names in (['box'], ['box', 'chair'], ['box', 'chair', 'table']):
    acc = accumulate(names)
    kept = {g: v for g, v in acc.items() if v}
    print(f"B. 'reach higher' K-node accumulating {names}: kept {kept}; dropped {[g for g,v in acc.items() if not v]}")
# superposition instead of cancellation (a K-node that just ORs its instances)
union = {g: sorted({instances[n][g] for n in instances}) for g in groups}
print(f"B. superposition (no cancellation) of all three: {union}")
# a test object: a rigid flat-topped metal crate, 0 legs, low; does it fit?
crate = {'material': 'metal', 'legs': '0', 'top': 'flat', 'rigid': 'yes', 'height': 'low', 'use': 'storage'}
acc = accumulate(['box', 'chair', 'table'])
print(f"B. metal crate matches the abstraction: {all(crate[g]==v for g,v in acc.items() if v)}; "
      f"a cushion (rigid=no, top=curved) matches: {all({'top':'curved','rigid':'no'}.get(g, v)==v for g,v in acc.items() if v)}")

# ---------- C ----------
rng = random.Random(9)
P, Kbase = 5000, 50
# base memories: each a random set of 40 P-agents; later memories: each combines 2 earlier memories plus 5 new P-agents
mem_p = [set(rng.sample(range(P), 40)) for _ in range(Kbase)]
direct_edges = sum(len(m) for m in mem_p); recursive_edges = direct_edges
for i in range(950):
    parts = rng.sample(range(len(mem_p)), 2)
    fresh = set(rng.sample(range(P), 5))
    m = set().union(*(mem_p[j] for j in parts)) | fresh
    mem_p.append(m)
    direct_edges += len(m)              # K-line wired to every active P-agent
    recursive_edges += 2 + len(fresh)   # K-line wired to the 2 active K-nodes and the 5 new P-agents
print(f"C. 1000 memories: K-lines to P-agents {direct_edges} connections; K-recursion {recursive_edges} "
      f"({recursive_edges/direct_edges:.1%}); mean P-agents per late memory {np.mean([len(m) for m in mem_p[-100:]]):.0f}")
# recall check: expanding a recursive K-node reproduces exactly the same P-set (by construction), depth:
print("C. recursive expansion reproduces the direct P-set by construction (same union); cost is depth of expansion, not wiring")

# ---------- D ----------
N, k = 256, 8          # units, active units per pattern
nrng = np.random.default_rng(3)
def pattern(): v = np.zeros(N, bool); v[nrng.choice(N, k, replace=False)] = True; return v
for M in (50, 200, 500, 1000, 2000):
    A = [pattern() for _ in range(M)]; B = [pattern() for _ in range(M)]
    W = np.zeros((N, N), bool)
    for a, b in zip(A, B): W |= np.outer(b, a)
    errs = 0
    for a, b in zip(A, B):
        s = W[:, a].sum(1); out = s >= k
        errs += int((out != b).sum())
    load = W.mean()
    kline_ok = M <= N   # localist: one dedicated K-node per memory; at most N of them out of N units
    print(f"D. M={M:5d}: Willshaw net {N}x{N}, matrix load {load:.2f}, mean wrong bits per recall {errs/M:.2f}; "
          f"localist K-nodes ({N} available) store it exactly: {kline_ok}")
