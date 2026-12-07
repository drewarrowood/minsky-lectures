"""Lecture XII check: self-models ('Matter, Mind and Models', 1965/1968). Trust label: compiled.
A. 'it is possible to construct a Turing machine that can print out an entire description of itself and also
   execute an arbitrarily complicated computation': a program that prints its own source exactly and computes.
B. 'a program can use itself as its own model': a program that predicts its own output on a hypothetical input
   by interpreting its own description, then checks the prediction against an actual run.
C. The limit: a 'contrary' program that asks a self-predictor what it will do and does the opposite. Every
   predictor in a family is wrong about its own contrary (diagonal argument).
D. Interpreting vs executing: cost of running a computation through an interpreter that can inspect each step.
"""
import subprocess, sys, time, textwrap, os

# ---------- A ----------
quine = 's = %r\nimport sys\nsys.stdout.write(s %% s)\nprint("# fib(30) =", (lambda f: f(f, 30))(lambda f, n: n if n < 2 else f(f, n-1) + f(f, n-2)))\n'
src = quine % quine
path = '/tmp/l12_quine.py'; open(path, 'w').write(src)
out = subprocess.run([sys.executable, path], capture_output=True, text=True).stdout
printed, extra = out[:len(src)], out[len(src):]
print(f"A. program of {len(src)} characters prints its own source exactly: {printed == src}; and also computes: {extra.strip()}")

# ---------- B ----------
# a tiny register language; the program below is a description the machine can also interpret
PROG = [('set', 'a', 0), ('set', 'b', 1), ('jz', 'n', 6), ('add', 'a', 'b'), ('swap', 'a', 'b'), ('dec', 'n'), ('jmp', 2)]
PROG[6] = ('jmp', 2); PROG[2] = ('jz', 'n', 7)
def run(prog, regs, trace=None, limit=10**6):
    pc = steps = 0; r = dict(regs)
    while pc < len(prog) and steps < limit:
        op = prog[pc]; steps += 1
        if trace is not None: trace.append((pc, op[0]))
        if op[0] == 'set': r[op[1]] = op[2]; pc += 1
        elif op[0] == 'add': r[op[1]] = r[op[1]] + r[op[2]]; pc += 1
        elif op[0] == 'swap': r[op[1]], r[op[2]] = r[op[2]], r[op[1]]; pc += 1
        elif op[0] == 'dec': r[op[1]] -= 1; pc += 1
        elif op[0] == 'jz': pc = op[2] if r[op[1]] == 0 else pc + 1
        elif op[0] == 'jmp': pc = op[1]
    return r, steps
def machine(n, consult_self_model_on=None):
    """The machine answers n -> fib(n). Asked a hypothetical, it consults a model of itself: its own program."""
    if consult_self_model_on is not None:
        predicted, _ = run(PROG, {'n': consult_self_model_on})
        return predicted['a']
    actual, _ = run(PROG, {'n': n})
    return actual['a']
ok = all(machine(0, consult_self_model_on=h) == machine(h) for h in range(25))
print(f"B. machine predicts its own answer on 25 hypothetical inputs by interpreting its own description; prediction == actual run: {ok}")
tr = []; run(PROG, {'n': 5}, trace=tr)
print(f"B. it can also examine a recorded run step by step: n=5 took {len(tr)} steps; first steps {tr[:5]}")

# ---------- C ----------
def contrary(predictor):
    """Asks the predictor what *this* program will output (0 or 1) and outputs the other."""
    def prog():
        return 1 - predictor(prog)
    return prog
def sim_predictor(depth_limit):
    def p(prog, _d=[0]):
        if _d[0] >= depth_limit: return 0          # out of budget: guess 0
        _d[0] += 1
        try: return prog()
        finally: _d[0] -= 1
    return p
predictors = {'always 0': lambda prog: 0, 'always 1': lambda prog: 1,
              'simulate, depth 1': sim_predictor(1), 'simulate, depth 5': sim_predictor(5), 'simulate, depth 50': sim_predictor(50)}
for name, P in predictors.items():
    c = contrary(P); actual = c(); predicted = P(c)
    print(f"C. predictor '{name}': predicts its contrary outputs {predicted}; the contrary actually outputs {actual}; right: {predicted == actual}")
print("C. for every predictor P, contrary(P) does 1 - P(contrary(P)); no P is right about it (diagonal argument)")

# ---------- D ----------
def fib_direct(n):
    a, b = 0, 1
    for _ in range(n): a, b = b, a + b
    return a
N = 3000; reps = 30
t0 = time.perf_counter()
for _ in range(reps): x = fib_direct(N)
t1 = time.perf_counter()
for _ in range(reps): y, st = run(PROG, {'n': N})
t2 = time.perf_counter()
for _ in range(3): tr = []; run(PROG, {'n': N}, trace=tr)
t3 = time.perf_counter()
print(f"D. fib({N}) same answer: {x == y['a']}; interpreted / executed time: {((t2-t1)/reps)/((t1-t0)/reps):.1f}x; "
      f"interpreted with a full step trace: {((t3-t2)/3)/((t1-t0)/reps):.1f}x; steps traced {len(tr)}")
