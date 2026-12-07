"""Lecture X check: B-brains and Critics (The Emotion Machine drafts, §4-9 and §7-3). Trust label: compiled.
A. A B-brain that only watches A's states: on finite-state A-brains (random maps on N states), Brent's
   cycle detection always catches the loop. How late, relative to the loop's start + length?
B. The road-crossing example: a repetition Critic vs a progress Critic on three A-brain traces, plus a
   maze where the right path first moves away from the goal.
C. A B-brain on 2-counter machines: 'stuck if not halted within T'. How many of those flagged runs halt later?
D. A Critic-Selector on root finding: Newton alone, bisection alone, and 'Newton; if the residual stops
   shrinking, switch to bisection'.
"""
import random, math
from collections import deque
rng = random.Random(10)

# ---------- A ----------
def brent(f, x0):
    power = lam = 1; tort = x0; hare = f(x0); steps = 1
    while tort != hare:
        if power == lam: tort = hare; power *= 2; lam = 0
        hare = f(hare); lam += 1; steps += 1
    mu = 0; tort = hare = x0
    for _ in range(lam): hare = f(hare)
    while tort != hare: tort = f(tort); hare = f(hare); mu += 1
    return mu, lam, steps
worst = 0; caught = 0; trials = 2000
for t in range(trials):
    N = rng.randint(10, 5000); table = [rng.randrange(N) for _ in range(N)]
    mu, lam, steps = brent(lambda s: table[s], rng.randrange(N))
    caught += 1; worst = max(worst, steps / (mu + lam))
print(f"A. {trials} random finite-state A-brains (10..5000 states): loop caught in {caught}/{trials}; "
      f"detection step <= {worst:.2f} x (loop start + loop length); B stores 2 states")

# ---------- B ----------
def repetition_critic(actions, k=12):
    run = 1
    for i in range(1, len(actions)):
        run = run + 1 if actions[i] == actions[i-1] else 1
        if run > k: return i
    return None
def progress_critic(dist, k=6):
    best = dist[0]; since = 0
    for i, d in enumerate(dist[1:], 1):
        if d < best: best = d; since = 0
        else: since += 1
        if since >= k: return i
    return None
traces = {
    'crossing the road (30 steps)': (['step'] * 30, list(range(30, 0, -1))),
    'same shelf, glasses not there': (['look shelf 3'] * 30, [5] * 30),
    'pacing back and forth': (['step', 'turn'] * 15, [5, 4, 4, 5] * 7 + [5, 4]),
}
for name, (acts, dist) in traces.items():
    r = repetition_critic(acts); p = progress_critic(dist)
    print(f"B. {name:32s} repetition critic fires at {r}; progress critic fires at {p}")
# maze: goal behind a wall; the shortest path first moves away (Manhattan distance grows)
W, H = 21, 11
wall = {(10, y) for y in range(0, 9)}       # vertical wall, gap at the bottom rows 9-10
start, goal = (9, 0), (11, 0)
def bfs(s, g):
    prev = {s: None}; q = deque([s])
    while q:
        c = q.popleft()
        if c == g: break
        for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)):
            n = (c[0]+dx, c[1]+dy)
            if 0 <= n[0] < W and 0 <= n[1] < H and n not in wall and n not in prev:
                prev[n] = c; q.append(n)
    path = [g]
    while prev[path[-1]] is not None: path.append(prev[path[-1]])
    return path[::-1]
path = bfs(start, goal)
dist = [abs(x-goal[0]) + abs(y-goal[1]) for x, y in path]
print(f"B. maze detour: shortest path {len(path)-1} moves, Manhattan distance to goal goes {dist[0]} -> max {max(dist)} -> 0; "
      f"progress critic (k=6) fires at move {progress_critic(dist)}; with true path distance it fires at {progress_critic(list(range(len(path)-1, -1, -1)))}")

# ---------- C ----------
def random_program(n):
    prog = []
    for i in range(n):
        if rng.random() < 0.5: prog.append(('INC', rng.randrange(2), rng.randrange(n + 1)))
        else: prog.append(('JZDEC', rng.randrange(2), rng.randrange(n + 1), rng.randrange(n + 1)))
    return prog
def run(prog, T, c0=0):
    pc, c = 0, [c0, 0]; seen = set()
    for t in range(T):
        if pc >= len(prog): return 'halt', t
        cfg = (pc, c[0], c[1])
        if cfg in seen: return 'loop', t
        seen.add(cfg)
        ins = prog[pc]
        if ins[0] == 'INC': c[ins[1]] += 1; pc = ins[2]
        else:
            if c[ins[1]] == 0: pc = ins[3]
            else: c[ins[1]] -= 1; pc = ins[2]
    return 'running', T
for label, inputs in (("input r0 = 0", lambda: 0), ("input r0 random in 0..300", lambda: rng.randint(0, 300))):
    counts = {'halt': 0, 'loop': 0, 'running': 0}; later = {'halt': 0, 'loop': 0, 'running': 0}; halt_times = []
    P = 3000
    for _ in range(P):
        prog = random_program(7); c0 = inputs()
        r, t = run(prog, 200, c0)
        counts[r] += 1
        if r == 'running':
            r2, t2 = run(prog, 20000, c0); later[r2] += 1
            if r2 == 'halt': halt_times.append(t2)
    print(f"C. {P} random 7-instruction 2-counter programs, {label}, B-brain budget 200 steps: halted {counts['halt']}, "
          f"exact repeat caught {counts['loop']}, flagged stuck {counts['running']}")
    print(f"C.   of those flagged stuck: halted by step 20000 {later['halt']} "
          f"(latest at step {max(halt_times) if halt_times else '-'}), repeat found later {later['loop']}, still running {later['running']}")
print("C. no budget is right for every input: the halting theorem (Lecture V) says no B-brain decides 'will A ever finish' for all A")

# ---------- D ----------
def make_problem():
    kind = rng.choice(['smooth', 'flat', 'kinked'])
    r = rng.uniform(-2, 2)
    if kind == 'smooth': f = lambda x, r=r: (x - r) * (1 + 0.3 * (x - r) ** 2)
    elif kind == 'flat':  f = lambda x, r=r: math.atan(8 * (x - r)) * 0.01 + 0.0 * x     # Newton overshoots far from r
    else:                 f = lambda x, r=r: math.copysign(abs(x - r) ** 0.3, x - r)       # Newton oscillates/diverges
    return kind, f, r
def newton(f, x, steps, tol=1e-9):
    evals = 0
    for i in range(steps):
        h = 1e-7; fx = f(x); d = (f(x + h) - fx) / h; evals += 2
        if abs(fx) < tol: return x, evals, True
        if d == 0 or not math.isfinite(d): return x, evals, False
        x = x - fx / d
        if not math.isfinite(x) or abs(x) > 1e6: return x, evals, False
    return x, evals, abs(f(x)) < tol
def bisect(f, a, b, tol=1e-9, maxit=200):
    fa = f(a); evals = 1
    for i in range(maxit):
        m = (a + b) / 2; fm = f(m); evals += 1
        if abs(fm) < tol or (b - a) < 1e-12: return m, evals, abs(fm) < 1e-6 or (b - a) < 1e-12
        if (fa < 0) == (fm < 0): a, fa = m, fm
        else: b = m
    return m, evals, False
def selector(f, x0):
    evals = 0; x = x0; last = abs(f(x)); evals += 1
    for i in range(30):
        x2, e, ok = newton(f, x, 1); evals += e
        if ok and abs(f(x2)) < 1e-9: return x2, evals, True, 'newton'
        r2 = abs(f(x2)) if math.isfinite(x2) else float('inf'); evals += 1
        if not (r2 < 0.7 * last):        # Critic: residual stopped shrinking -> switch Way to Think
            m, e2, ok2 = bisect(f, -3, 3); return m, evals + e2, ok2, 'switched'
        x, last = x2, r2
    m, e2, ok2 = bisect(f, -3, 3); return m, evals + e2, ok2, 'switched'
stats = {}
for _ in range(1500):
    kind, f, r = make_problem(); x0 = rng.uniform(-3, 3)
    for name, fn in (('newton', lambda: newton(f, x0, 60)), ('bisection', lambda: bisect(f, -3, 3)),
                     ('selector', lambda: selector(f, x0)[:3])):
        x, e, ok = fn(); ok = ok and abs(x - r) < 1e-4
        s = stats.setdefault((name, kind), [0, 0, 0]); s[0] += 1; s[1] += ok; s[2] += e
for name in ('newton', 'bisection', 'selector'):
    parts = []
    tot = [0, 0, 0]
    for kind in ('smooth', 'flat', 'kinked'):
        n, ok, e = stats[(name, kind)]; parts.append(f"{kind} {ok}/{n} ({e/n:.0f} evals)")
        tot = [tot[0]+n, tot[1]+ok, tot[2]+e]
    print(f"D. {name:9s}: " + "; ".join(parts) + f"; all {tot[1]}/{tot[0]}, mean evals {tot[2]/tot[0]:.0f}")
