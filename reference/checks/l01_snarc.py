"""Lecture I check (trust level: compiled; a toy, NOT a reconstruction of the SNARC circuit).
What it keeps from the 2011 description (Web of Stories 137): each 'neuron' passes a signal
with a probability set by a 'volume control'; a capacitor remembers recent firing and drains;
a reward button moves every recently-fired control 'a little bit', more if it fired more
recently; reward only, no punishment. 40 units = 20 junctions x 2 exits.
Task: a corridor maze of L junctions; the right exit advances, the wrong one sends the rat back
one junction. Question asked: how does learning depend on the capacitor's drain time (tau)
relative to the number of decisions before reward (L)?"""
import numpy as np, json
def run(L, tau, trials=80, eta=0.25, cap=400, seed=0):
    rng=np.random.default_rng(seed)
    right=rng.integers(0,2,L)
    p=np.full((L,2),0.5)                 # the 'potentiometers'
    steps=[]
    for t in range(trials):
        trace=np.zeros((L,2)); pos=0; n=0
        decay=np.exp(-1/tau)
        while pos<L and n<cap:
            fire=rng.random(2)<p[pos]
            a = int(np.flatnonzero(fire)[0]) if fire.sum()==1 else int(rng.integers(0,2))
            trace*=decay; trace[pos,a]+=1.0  # capacitor charges when the unit carries the impulse
            pos = pos+1 if a==right[pos] else max(pos-1,0)
            n+=1
        if pos==L:                        # reward button: the chain moves every engaged clutch
            p += eta*np.minimum(trace,1.0)*(1-p)
            p = np.clip(p,0.02,0.98)
        steps.append(n)
    return steps
res={}
print("Mean steps to goal over trials 71-80 (20 seeds; cap 400). Optimal = L.")
print("  L  | tau=0.5 | tau=2 | tau=8 | tau=32 | no learning")
for L in (2,5,10,20):
    row=[]
    for tau in (0.5,2,8,32):
        row.append(np.mean([np.mean(run(L,tau,seed=s)[-10:]) for s in range(20)]))
    base=np.mean([np.mean(run(L,1,eta=0.0,seed=s)[-10:]) for s in range(20)])
    res[L]=row+[base]
    print(f" {L:3d} | "+" | ".join(f"{v:6.1f}" for v in row)+f" | {base:6.1f}")
json.dump(res,open('l01_snarc_result.json','w'),indent=1)
