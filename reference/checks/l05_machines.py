"""Lecture V check (trust level: compiled). Tag systems and two-counter ('Minsky') machines.
A. Wikipedia's 2-tag example (a->ccbaH, b->cca, c->cc from 'baa') reproduced.
B. The De Mol 2-tag Collatz system (a->bc, b->a, c->aaa): for n = 1..40 its a^n words reproduce the
   modified Collatz map n -> n/2 (even), (3n+1)/2 (odd), until 1.
C. Post's (00, 1101) 3-tag system: every start word of length 1..14 run for up to 10**5 steps;
   report how many halt (reach length < 3), how many enter a cycle, how many are undecided.
D. A two-counter machine (INC r, DEC r / jump-if-zero, two registers) simulating a three-register
   program: registers (a, b, c) are packed as 2^a 3^b 5^c in counter X, with counter Y as scratch.
   Program: c := a + b (then a, b emptied). Verified for a, b in 0..4; step counts reported."""
from collections import deque
out = []
def tag(word, rules, m, halt_sym=None, maxsteps=10**5):
    w = deque(word); seen = set(); trace = [''.join(w)]
    for step in range(maxsteps):
        if len(w) < m or (halt_sym and w[0] == halt_sym): return 'halt', step, ''.join(w), trace
        x = w[0]
        for _ in range(m): w.popleft()
        w.extend(rules[x]); s = ''.join(w)
        if len(trace) < 60: trace.append(s)
        if s in seen: return 'cycle', step, s, trace
        seen.add(s)
    return 'undecided', maxsteps, ''.join(w), trace
r = tag('baa', {'a': 'ccbaH', 'b': 'cca', 'c': 'cc'}, 2, halt_sym='H')
out.append(f"A. 2-tag example from 'baa': {r[0]} after {r[1]} steps, final word {r[2]}; trace {' '.join(r[3])}")
def collatz_mod(n):
    seq = [n]
    while n != 1: n = n//2 if n % 2 == 0 else (3*n+1)//2; seq.append(n)
    return seq
ok = True
for n in range(1, 41):
    w = deque('a'*n); vals = [n]; steps = 0
    while len(w) >= 2 and steps < 10**6:
        x = w[0]; w.popleft(); w.popleft(); w.extend({'a': 'bc', 'b': 'a', 'c': 'aaa'}[x]); steps += 1
        if set(w) == {'a'}: vals.append(len(w))
    if len(w) == 1 and set(w) == {'a'} and vals[-1] != 1: vals.append(1)
    ok &= (vals == collatz_mod(n))
out.append(f"B. De Mol 2-tag system reproduces the modified Collatz sequence for n = 1..40: {ok}")
post = {'0': '00', '1': '1101'}
import itertools
counts = {'halt': 0, 'cycle': 0, 'undecided': 0}; maxlen = 0; slow = None
for L in range(1, 15):
    for bits in itertools.product('01', repeat=L):
        st, steps, final, _ = tag(''.join(bits), post, 3)
        counts[st] += 1
        if slow is None or steps > slow[1]: slow = (''.join(bits), steps, st)
out.append(f"C. Post (00,1101), all {sum(counts.values())} words of length 1..14, cap 10^5 steps: {counts}; longest run: start {slow[0]} -> {slow[2]} after {slow[1]} steps")
# D. two-counter machine
def run2(prog, X, Y=0, maxsteps=10**8):
    pc = 0; steps = 0
    while pc < len(prog) and steps < maxsteps:
        op = prog[pc]; steps += 1
        if op[0] == 'INC':
            if op[1] == 'X': X += 1
            else: Y += 1
            pc = op[2]
        elif op[0] == 'DEC':                      # ('DEC', r, next_if_nonzero, next_if_zero)
            v = X if op[1] == 'X' else Y
            if v == 0: pc = op[3]
            else:
                if op[1] == 'X': X -= 1
                else: Y -= 1
                pc = op[2]
        elif op[0] == 'HALT': break
    return X, Y, steps
# A clearer construction: generate the 2-counter program as a list of labelled instructions.
def compile_transfer(p, q):
    """Returns a 2-counter program fragment (list) that, with X = N, Y = 0 at entry, ends with
    X = N*q/p, Y = 0 and jumps to 'SUCC' if p | N; otherwise X = N, Y = 0 and jumps to 'FAIL'."""
    L = []   # each entry: (label, op, reg, target1, target2)
    # Loop: take p units from X. If X runs out after k units (0<k<p): remainder -> restore.
    for i in range(p):
        L.append((f'take{i}', 'DEC', 'X', f'take{i+1}' if i+1 < p else 'give0', 'zero0' if i == 0 else f'rem{i}'))
    for j in range(q):
        L.append((f'give{j}', 'INC', 'Y', f'give{j+1}' if j+1 < q else 'take0', None))
    # X hit zero exactly at a multiple of p: success, now move Y back to X
    L.append(('zero0', 'DEC', 'Y', 'back_inc', 'SUCC'))
    L.append(('back_inc', 'INC', 'X', 'zero0', None))
    # remainder i (1..p-1): restore: X = i ; then Y holds (N - i)/p * q ; undo: Y/q * p + i
    for i in range(1, p):
        L.append((f'rem{i}', 'INC', 'X', f'rem{i}_' + ('more' if i > 1 else 'undo'), None))
        if i > 1:
            for k in range(i-1, 0, -1):
                pass
    # simpler: put back the i units first (i INCs), then convert Y back: Y/q*p
    L2 = [x for x in L if not x[0].startswith('rem')]
    for i in range(1, p):
        for k in range(i):
            L2.append((f'rem{i}_{k}', 'INC', 'X', f'rem{i}_{k+1}' if k+1 < i else 'undo0', None))
        L2 = [(f'rem{i}', 'INC', 'X', f'rem{i}_1' if i > 1 else 'undo0', None) if x[0] == f'rem{i}_0' else x for x in L2]
    # undo: while Y >= q: Y -= q, X += p   (Y is an exact multiple of q here)
    for j in range(q):
        L2.append((f'undo{j}', 'DEC', 'Y', f'undo{j+1}' if j+1 < q else 'uput0', 'FAIL' if j == 0 else 'ERR'))
    for k in range(p):
        L2.append((f'uput{k}', 'INC', 'X', f'uput{k+1}' if k+1 < p else 'undo0', None))
    return L2
def link(fragments):
    prog = []; labels = {}
    for name, frag, succ, fail in fragments:
        for (lab, op, reg, t1, t2) in frag:
            labels[f'{name}.{lab}'] = len(prog)
            prog.append((name, op, reg, t1, t2, succ, fail))
    labels['HALT'] = len(prog)
    def res(name, t, succ, fail):
        if t is None: return None
        if t == 'SUCC': return labels[succ]
        if t == 'FAIL': return labels[fail]
        if t == 'ERR': return labels['HALT']
        return labels[f'{name}.{t}']
    final = []
    for (name, op, reg, t1, t2, succ, fail) in prog:
        if op == 'INC': final.append(('INC', reg, res(name, t1, succ, fail)))
        else: final.append(('DEC', reg, res(name, t1, succ, fail), res(name, t2, succ, fail)))
    final.append(('HALT',))
    return final
# c += a : repeat transfer 2 -> 5 until it fails; then c += b : transfer 3 -> 5 until it fails
frags = [('ta', compile_transfer(2, 5), 'ta.take0', 'tb.take0'),
         ('tb', compile_transfer(3, 5), 'tb.take0', 'HALT')]
prog = link(frags)
allok = True; rows = []
for a in range(5):
    for b in range(5):
        N = 2**a * 3**b
        X, Y, steps = run2(prog, N)
        good = (X == 5**(a+b) and Y == 0); allok &= good
        rows.append((a, b, steps))
out.append(f"D. two-counter program ({len(prog)} instructions, INC/DEC on X,Y only) computes c := a+b on 2^a 3^b 5^c for a,b in 0..4: {allok}")
out.append("   steps for (a,b) = (0,0), (1,1), (2,2), (3,3), (4,4): " + ", ".join(str(s) for (a, b, s) in rows if a == b))

# F. Break it on purpose (Feynman rule 20): corrupt one instruction of the compiled program and
#    show that the a,b in 0..4 verification notices. Bug: the remainder-restore path for p=2 forgets
#    one INC, so a failed division by 2 loses a unit of X.
import copy
bad = copy.deepcopy(prog)
# locate the first INC X that restores a remainder unit in fragment 'ta': it is the target of take1's zero branch
take1 = [i for i, ins in enumerate(prog) if ins[0] == 'DEC' and ins[1] == 'X'][1]
target = prog[take1][3]
bad[take1] = ('DEC', 'X', prog[take1][2], prog[target][2])   # skip the restoring INC
fails = 0
for a in range(5):
    for b in range(5):
        X, Y, steps = run2(bad, 2**a * 3**b, maxsteps=10**7)
        fails += not (X == 5**(a+b) and Y == 0)
out.append(f"F. deliberately broken program (remainder-restore INC skipped at instruction {take1}): {fails}/25 cases now wrong -- the verification catches it")
s = "\n".join(out); print(s); open("l05_machines_output.txt", "w").write(s + "\n")
