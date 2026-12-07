"""Lecture III check (trust level: compiled). Two claims from "Steps Toward Artificial Intelligence" (1961).
Part A, the Mesa Phenomenon (section I-C): a hill-climber on the same space with two different
'heuristic connections' (success functions). Target: a hidden 30-bit string.
  E_smooth(x) = number of bits that match (each bit gives information).
  E_mesa(x)   = number of leading 5-bit blocks that match exactly (flat until a whole block is right).
  Climber: flip one random bit; keep it if E does not decrease. Budget 200,000 evaluations.
Part B, Planning by islands (section IV-D): "In a graph with 10 branches descending from each node, a
20-step search might involve 10**20 trials ... the insertion of just four lemmas or sequential subgoals
might reduce the search to only 5*10**4 trials". Arithmetic, then a runnable small case: a hidden path
of length L in a tree of branching b, found by blind depth-first enumeration vs. with an island test
every k steps (an oracle that says whether the path so far is on the way to a subgoal)."""
import random, itertools, math
out = []
# ---- Part A
def run_climber(E, n=30, budget=200_000, seed=0, strict=False):
    rng = random.Random(seed); target = [rng.randint(0, 1) for _ in range(n)]
    x = [rng.randint(0, 1) for _ in range(n)]; best = E(x, target)
    for t in range(1, budget+1):
        i = rng.randrange(n); x[i] ^= 1
        e = E(x, target)
        if (e > best) or (e == best and not strict): best = e
        else: x[i] ^= 1
        if x == target: return t
    return None
def E_smooth(x, tg): return sum(a == b for a, b in zip(x, tg))
def E_mesa(x, tg, B=5):
    k = 0
    for j in range(0, len(x), B):
        if x[j:j+B] == tg[j:j+B]: k += 1
        else: break
    return k
cases = [("smooth (bits matched)", E_smooth, False),
         ("mesa, 5-bit blocks", lambda x, tg: E_mesa(x, tg, 5), False),
         ("mesa, 10-bit blocks", lambda x, tg: E_mesa(x, tg, 10), False),
         ("mesa, 15-bit blocks", lambda x, tg: E_mesa(x, tg, 15), False),
         ("smooth, strict climber (no sideways moves)", E_smooth, True),
         ("mesa 5-bit, strict climber (no sideways moves)", lambda x, tg: E_mesa(x, tg, 5), True)]
for name, E, strict in cases:
    res = [run_climber(E, seed=s, strict=strict) for s in range(20)]
    solved = [r for r in res if r is not None]
    med = sorted(solved)[len(solved)//2] if solved else None
    out.append(f"A. climber, E = {name}: solved {len(solved)}/20 within 200,000 evaluations; median evaluations {med}")
# ---- Part B arithmetic
blind = 10**20; islands = 5 * 10**4
out.append(f"B. 10 branches, 20 steps: 10**20 = {blind:.1e}; with 4 subgoals -> 5 segments x 10**4 = {5*10**4:.1e}; "
           f"ratio {blind/islands:.1e}; Steps' remark: even 10**6 failed plans leave a factor of {blind/(islands*10**6):.0e}")
# ---- Part B runnable case
def search(b, L, k, seed):
    rng = random.Random(seed); path = [rng.randrange(b) for _ in range(L)]
    trials = 0
    if k is None:                       # blind enumeration of complete paths, in a fixed order
        for cand in itertools.product(range(b), repeat=L):
            trials += 1
            if list(cand) == path: return trials
    else:                               # find each segment of length k by enumeration, checked by the island test
        pos = 0
        while pos < L:
            seg = min(k, L-pos)
            for cand in itertools.product(range(b), repeat=seg):
                trials += 1
                if list(cand) == path[pos:pos+seg]: break
            pos += seg
        return trials
for (b, L, k) in [(4, 10, 2), (4, 10, 5), (10, 6, 2), (10, 6, 3)]:
    tb = [search(b, L, None, s) for s in range(5)]
    ti = [search(b, L, k, s) for s in range(5)]
    out.append(f"B. b={b}, L={L}: blind mean trials {sum(tb)/5:,.0f} (worst {b**L:,}); islands every {k}: mean {sum(ti)/5:,.0f} (worst {math.ceil(L/k)*b**k:,})")
s = "\n".join(out); print(s); open("l03_steps_output.txt", "w").write(s + "\n")
