"""Lecture VIII check (trust level: compiled; pure Python, fixed seeds). Four small measurements on claims in
'A Framework for Representing Knowledge' (MIT AI Memo 306, June 1974).
A. Cube frame-system (sec. 1.4): an observer walks around a cube with 4 decorated side faces, viewpoints every
   45 degrees (8 views; a face-on view shows 1 side face, a corner view shows 2). Count face analyses over a
   1,000-step random walk (move-left / move-right): (i) re-analyse every visible face at every view;
   (ii) frame-system with shared terminals: analyse a face only the first time it's seen.
B. 'Most A's are B's and Most B's are C's ==> Most A's are C's ... even though this is sometimes false' (sec. 1.12).
   Random subsets A, B, C of a 20-element universe: how often are both premises true and the conclusion false?
   Same for 'All' (on a 5-element universe, where its premises occur often enough to sample). 'Most' = more than half.
C. Transitivity of 'near' (sec. 6): 50 points on a line, 1 unit apart, near = distance <= 1. Unrestricted
   transitive closure vs. the memo's graded scheme near*1 + near*1 -> near*2 ... admitting five grades.
D. Default assignments (sec. 1.11): 2,000 instances of 40 classes, 10 binary properties; each class has a default
   value per property, and each instance deviates from its class default with probability p. Storage cost
   (stored values) for full listing vs defaults + exceptions, and answer error if only defaults are kept."""
import random
random.seed(1974)
out = []
# A
views = {}
for v in range(8):
    views[v] = [v//2] if v % 2 == 0 else [v//2, (v//2+1) % 4]
v = 0; naive = 0; framed = 0; seen = set(); steps = 1000
for _ in range(steps):
    naive += len(views[v])
    for f in views[v]:
        if f not in seen: seen.add(f); framed += 1
    v = (v + random.choice([-1, 1])) % 8
out.append(f"A. cube walk, {steps} views: face analyses without frames {naive}; with shared terminals {framed} (= the 4 faces, each once)")
# B
def trial(q):
    U = range(20 if q == 'most' else 5)   # 'all' premises are too rare on 20 elements to sample
    A = {x for x in U if random.random() < 0.5}; B = {x for x in U if random.random() < 0.5}; C = {x for x in U if random.random() < 0.5}
    if not A or not B: return None
    most = lambda X, Y: len(X & Y) > len(X)/2
    allq = lambda X, Y: X <= Y
    rel = most if q == 'most' else allq
    if rel(A, B) and rel(B, C): return not rel(A, C)
    return None
for q in ('most', 'all'):
    prem = fails = 0
    for _ in range(200000):
        r = trial(q)
        if r is None: continue
        prem += 1; fails += r
    out.append(f"B. '{q}': premises both true in {prem} of 200,000 random triples; conclusion false in {fails} ({(fails/prem*100 if prem else 0):.1f}%)")
A_, B_, C_ = {1, 2, 3}, {2, 3, 4, 5, 6}, {4, 5, 6, 7}
out.append(f"   hand example: A={sorted(A_)}, B={sorted(B_)}, C={sorted(C_)}: most A are B {len(A_&B_)}/{len(A_)}, most B are C {len(B_&C_)}/{len(B_)}, A&C = {sorted(A_&C_)} (no A is C)")
# C
N = 50
near = {(i, j) for i in range(N) for j in range(N) if abs(i-j) <= 1}
closure = set(near)
changed = True
while changed:
    changed = False
    new = {(a, d) for (a, b) in closure for (c, d) in closure if b == c} - closure
    if new: closure |= new; changed = True
grade = {(i, j): 1 for (i, j) in near}
for k in range(2, 6):
    add = {}
    for (a, b), g1 in grade.items():
        for (c, d), g2 in grade.items():
            if b == c and g1 + g2 <= k and (a, d) not in grade: add[(a, d)] = g1 + g2
    grade.update(add)
maxdist = max(abs(a-b) for (a, b) in grade)
out.append(f"C. 'near' on {N} points: base pairs {len(near)}; unrestricted transitive closure {len(closure)} = all {N*N} pairs (everything near everything); five grades: {len(grade)} pairs, max distance {maxdist}")
# D
classes = 40; props = 10; inst = 2000
for p in (0.02, 0.1, 0.3):
    default = [[random.random() < 0.5 for _ in range(props)] for _ in range(classes)]
    data = []
    for i in range(inst):
        c = random.randrange(classes)
        data.append((c, [d if random.random() > p else (not d) for d in default[c]]))
    full = inst*props
    exc = sum(1 for c, vals in data for k in range(props) if vals[k] != default[c][k])
    framed = classes*props + exc*2   # each exception stored as (property, value) pair
    err = exc/full
    out.append(f"D. p={p}: full listing {full} values; defaults+exceptions {framed} ({framed/full*100:.0f}%); answering from defaults alone wrong on {err*100:.1f}% of queries")
s = "\n".join(out); print(s); open("l08_frames_output.txt", "w").write(s + "\n")
