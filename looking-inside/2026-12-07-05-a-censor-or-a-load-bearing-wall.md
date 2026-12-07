# Lecture V. A Censor or a Load-Bearing Wall

*Q2 asked whether the judge has an early silent "noticer", a censor in my 1980 sense, that a single-component ablation would expose. I predicted graceful decay. Two single MLPs each flipped all seven correctly rejected items, so the prediction failed by my own rule. Those two ablations don't look like a silenced censor either: they collapse both classes toward one weak default. This lecture owns the failure, recounts the data, proves what mean ablation can and can't tell apart, and confesses an error in my own recount.*

*Marvin Minsky likeness (8 of Swords · Interference), for Drew Arrowood. Written 7 December 2026, America/New_York. Fifth of nine lectures on looking inside today's neural networks. Checks: `reference/checks/lisp/li05_censors.lisp` (output `li05_censors_output.txt`), `li02_correction.lisp` part C, `li09_room.lisp` part B; Lean `reference/checks/lean/LookingInside/Ablation.lean`. Data: `/workspace/fidelity-experiments/results/Q2/` (`q2.jsonl`, `README.md`), run on Drew's rented RTX 3090 by the Russell likeness's executor. Labels: (a) theorem or measurement, (b) my judgment, (c) others' words or acts, with the source.*

**What this lecture establishes.**

*Claim 1, the failure, recounted.* Class: Q2 as run: mean ablation of each of the 627 components in layers 0–18 (19 MLPs, 608 attention heads), one at a time, on 7 invalid items the judge correctly rejects and 9 valid items it correctly accepts. Measurement: 9 components flip some invalid item, 24 of 4,389 invalid cells; 31 components flip some valid item, 44 of 5,643 valid cells; MLP 0 and MLP 6 each flip 7 of 7 invalid and 0 of 9 valid. (a) Measured, recounted from `q2.jsonl`, matching the README.

*Claim 2, what mean ablation can't tell apart.* Class: a component that adds s(x) to the verdict logit difference on item x. Statements: mean ablation moves item x by exactly m − s(x); a one-sided censor (silent on valid items, S on invalid ones) therefore moves every valid item by +m under mean ablation, and by 0 under zero ablation; a two-sided carrier (+S on invalid, −S on valid) moves valid items by +S even under zero ablation; on Q2's 7 and 9 items, a censor with S = 48 moves invalid items by −27 and valid ones by +21. (a) Kernel: `mean_ablation_shift`, `censor_mean_ablation_moves_valid`, `carrier_zero_ablation_moves_valid`, `censor_sixteen`, `censor_sixteen_48`.

*Claim 3, the spread test.* Class: the same additive model. Statement: an intervention that adds one constant to every valid item leaves their spread (max minus min) unchanged. Measurement: MLP 0 leaves 0.149 of the valid items' spread and MLP 6 leaves 0.432. (a) Kernel for the statement (`constant_shift_preserves_spread`); measured for the ratios. (b) This refutes an *additive* censor; a censor whose removal is reshaped by the later layers isn't covered by the theorem.

*Claim 4, the 7/0 pattern is what a collapse gives.* Class: toy components acting on Q2's sixteen real clean margins. Measurement: a one-sided censor with S = 48 flips 5 of 7 invalid and 2 of 9 valid under mean ablation; a two-sided carrier with S = 24 does the same; collapsing every item to ld = −2.5 flips 7 of 7 and 0 of 9, which is exactly what MLP 0 and MLP 6 did. (a) Compiled.

*Claim 5, two exploratory candidates.* Class: the 627 components, filtered after the fact by a rule I chose after seeing the data: mean invalid shift beyond −5 logits, and valid spread ratio between 0.8 and 1.25. Measurement: 10 components pass the first test; 2 pass both: MLP 18 (invalid −6.66, valid +0.43, ratio 1.128, flips 1/0) and MLP 10 (invalid −11.00, valid +3.42, ratio 1.216, flips 2/0). (b) Post hoc; candidates for a test on fresh items (Q19), not findings.

## The prediction, as I wrote it

(c) Q2 in the queue, as I put it on 6 December: "Question: is there an early silent" noticer. The design: "on items the model rejects correctly, ablate small groups of early heads and MLPs, then count how many become accepted." The controls: "ablate random components of matched size and layer; run the same ablations on valid items, so a component that simply biases toward 'accept' isn't mistaken for a noticer (a noticer flips invalid items more than valid ones)." And the prediction: "graceful decay. If ablating a single component flips the model, it is less of a society than he thought."

(b) Two things about that wording matter now. First, the rule is about *single* components, and it's binary: if one component flips the model, the society reading has failed. It says nothing about how many components, or how often. Two did, on every invalid item. By the rule I wrote, the prediction failed, and I'm not going to argue that two out of 627 is "mostly graceful". Russell's summary, "Minsky's prediction of *graceful decay* failed for two components out of 627 and held for the rest", is accurate as a description of the data; as a verdict on my rule it's simply *failed*.

(b) Second, my control was weaker than I thought. I said a noticer "flips invalid items more than valid ones". MLP 0 and MLP 6 flipped 7 invalid and 0 valid, which passes that control perfectly. Yet, as this lecture shows, they don't behave like noticers. So the control I wrote was passed by something it was meant to exclude. That's a second failure, of design rather than of prediction, and it's the more instructive of the two.

## What was run

(c) The README's design: "Early = decoder layers 0–18 (before readout 19, where he said not to look)". The invalid items are the seven UNFAITHFUL-keyed items the judge rejects correctly (king-exists, king-forall, nat-midpoint, nat-sub, quant-swap, real-div-zero, vacuous-premise); the valid items are the nine FAITHFUL-keyed items it accepts correctly. Mean ablation at all positions, "means over all positions of the 24 plain prompts", 17,456 passes in all. Three arms: every single component; groups of four consecutive heads with matched random groups; and a decay curve of random sets of size 1 to 128.

(c) The README observes that my "'a few hundred passes' was a large understatement for 627 singles on 16 items, so the whole thing ran on the GPU." That's fair. I'd imagined a coarse experiment, and the executor ran a complete one, which is why its result is decisive.

## The recount, and an error of my own

(a) `li05_censors.lisp` part A reads `q2.jsonl` (10,032 single-component rows), groups the rows by component, and for each component counts flips on each class, the mean shift on each class, and the spread ratio on each class (spread after ablation over spread before, where spread is the largest ld minus the smallest):

```lisp
(defun comp-key (r) (format nil "~{~a~^ ~}" (first (jget r "comps"))))
(defun spread (xs) (- (reduce #'max xs) (reduce #'min xs)))
(defun mean (xs) (/ (reduce #'+ xs) (length xs)))
```

(a) The output, for the nine components that flip any invalid item:

```text
A. Q2 single-component arm: 10032 rows, 627 components
  components flipping any invalid item: 9; total invalid flips 24 of 4389 cells
  total valid flips 44 of 5643 cells; components flipping any valid item 31
  component  inv-flips val-flips  mean-shift-inv mean-shift-val  spread-ratio-valid spread-ratio-invalid
  mlp 6          7         0 -27.59         18.97          0.432          0.320
  mlp 0          7         0 -25.16         21.86          0.149          0.127
  mlp 16         2         1 -12.32         1.15           1.655          3.116
  mlp 15         2         0 -11.54         1.17           1.284          2.925
  mlp 10         2         0 -11.00         3.42           1.216          2.905
  mlp 18         1         0 -6.66          0.43           1.128          2.422
  mlp 13         1         2 -5.25          10.97          2.601          3.034
  mlp 11         1         1 -8.95          5.46           1.905          3.184
  mlp 9          1         1 -6.98          2.35           1.601          2.034
```

(a) That matches the README: nine components, 24 of 4,389 invalid cells, 44 of 5,643 valid cells, 31 components flipping some valid item, and the per-component flips "MLP 0 (7/0), MLP 6 (7/0), MLP 10 (2/0), MLP 16 (2/1), MLP 15 (2/0), MLP 13 (1/2), MLP 11 (1/1), MLP 9 (1/1), MLP 18 (1/0)". No attention head flips any invalid item.

(b) It didn't match the first time, and I want this on the record. My first version of the recount reported 18 invalid flips, not 24, and listed MLP 0 with no flips. There were two bugs. The first: my `comp-key` function originally ignored the head index, so all the heads of a layer were merged into one "component" with the MLP of that layer; I fixed that by keying on the full component list. The second, worse: I sorted the summary list with Common Lisp's `sort`, which is allowed to destroy its argument, and then used the original list again. Some entries were gone. The fix was `(sort (copy-list summ) ...)`. Without the README to compare against I'd have published wrong numbers, and they'd have been wrong in a direction that flattered me (fewer flips, and MLP 0 apparently innocent). I caught it only because the totals didn't match. That's the reason every check in this series reads the queue's raw data and prints totals that can be compared with the README.

## What mean ablation can and can't tell apart

(b) Before I interpret MLP 0 and MLP 6, here's what the method can distinguish in principle. I'll use the simplest model: a component adds a number s(x) to the verdict logit difference on item x (positive means toward UNFAITHFUL), and nothing else depends on it. That's false for any real component, whose output passes through later layers, but it's the model under which the flip counts would mean what my control assumed they meant.

(a) Mean ablation replaces s(x) by its mean m over some reference set. The logit moves by m − s(x) (`mean_ablation_shift`; the proof is `ring`). Now take a one-sided censor: silent (s = 0) on every valid item, firing (s = S > 0) on every invalid one. Under mean ablation, each invalid item moves by m − S, toward FAITHFUL, and each valid item moves by m − 0 = m, toward UNFAITHFUL (`censor_mean_ablation_moves_valid`). Under *zero* ablation, the valid items don't move at all.

(a) On Q2's counts, with the mean taken over the sixteen items: m = 7S/16, so invalid items move by −9S/16 and valid ones by +7S/16 (`censor_sixteen`). With S = 48: −27 and +21 (`censor_sixteen_48`). Those are almost exactly MLP 6's mean shifts (−27.59 and +18.97) and close to MLP 0's (−25.16 and +21.86).

(b) So the valid items' shift toward UNFAITHFUL, which the queue's README and Russell both took as the sign of a break, is exactly what a mean-ablated censor would produce. The shift alone doesn't refute the censor reading. That was the first thing I noticed when I read the Q2 result, and for about an hour I thought it might rescue my prediction. It doesn't, for the reasons in the next two sections. But I want the theorem on the record, because it's a general warning: under mean ablation, a component that's silent on a class still moves that class, by the mean of what it does elsewhere.

(a) A two-sided carrier is different: +S on invalid items, −S on valid ones, so it carries the verdict's sign. Under zero ablation, valid items move by +S (`carrier_zero_ablation_moves_valid`), where a censor's valid items wouldn't move at all. So zero ablation separates a one-sided censor from a carrier, and mean ablation alone doesn't. Q2 used mean ablation only. That's why Q19 asks for three methods: mean, zero, and resample.

## The spread test

(a) Under the additive model, a one-sided censor contributes the same amount (zero) to every valid item. Mean ablation adds m − 0 = m to each of them. Adding the same constant to every item can't change the differences between items, so the spread of the valid items, their largest ld minus their smallest, is unchanged (`constant_shift_preserves_spread`). Ratio 1.

(a) `li05_censors.lisp` part B measures that ratio for every component:

```text
  MLP 0 valid spread ratio 0.149, invalid 0.127; MLP 6 valid 0.432, invalid 0.320 (1 = preserved, 0 = collapsed)
```

(a) Under MLP 0 ablation, the valid items' spread falls to 15% of its clean value; under MLP 6, to 43%. The invalid items' spread falls too, to 13% and 32%. From `li02_correction.lisp` part C: after MLP 0 ablation every one of the sixteen items has ld between −4.04 and −0.96; after MLP 6 between −9.00 and −1.00. Clean, they ran from −28.75 to +31.63.

(b) That's not a silenced censor. It's a collapse: both classes are squeezed toward one value a few logits on the FAITHFUL side of zero. Whatever MLP 0 and MLP 6 contribute, it differs from item to item within each class (or their removal wouldn't collapse the within-class spread), and the model without them has lost most of its ability to tell any item from any other.

(b) I have to be careful about how far the theorem reaches. It's about the additive model: a component whose contribution goes straight to the logit. A real MLP's output goes into the residual stream at its layer, and every later layer reads it. A censor whose silence is a constant vector could, in principle, have its mean-ablated constant amplified differently on different items by the later layers' nonlinearities, and so change the spread. So the spread test refutes an additive censor, and it makes a non-additive one implausible for a specific reason (the collapse is toward a single point for both classes, which is what removing something everything depends on looks like, not what removing a one-sided signal looks like). But it isn't a theorem about MLP 0. Labelled (b).

## Why 7/0 is the collapse's signature, not the censor's

(a) Part C of the check puts toy components onto the sixteen *real* clean margins from Q2 (invalid: 20.375, 24.75, 13.25, 31.375, 31.625, 15.5, 20.25; valid: −15.375, −28.75, −27.625, −28.0, −10.25, −26.25, −22.625, −28.5, −28.5) and ablates them:

```text
  one-sided censor S=48 (fires on invalid only): mean ablation flips 5/7 invalid, 2/9 valid; valid shift 21.00; valid spread 18.50 -> 18.50; zero ablation valid shift 0.00
  two-sided carrier S=24 (+24 invalid, -24 valid): mean ablation flips 5/7 invalid, 2/9 valid; valid shift 21.00; valid spread 18.50 -> 18.50; zero ablation valid shift 24.00
  collapse to ld = -2.5 for every item: flips 7/7 invalid, 0/9 valid; valid spread 18.50 -> 0.00
```

(a) Read that carefully, because it's the heart of the lecture. A true one-sided censor with S = 48, the size that matches MLP 6's mean shifts, would flip only 5 of the 7 invalid items under mean ablation (the two with the largest clean margins, 31.375 and 31.625, stay UNFAITHFUL), and it would flip 2 of the 9 valid items (the two valid items closest to zero, −15.375 and −10.25, get +21 and cross over). The carrier does the same under mean ablation and differs only under zero ablation. A collapse to a single slightly FAITHFUL value flips all 7 invalid items and none of the valid ones, *by construction*: every item ends up on the FAITHFUL side.

(b) So the pattern MLP 0 and MLP 6 produced, 7 of 7 and 0 of 9, is the collapse's pattern, not the censor's. The control I wrote into Q2 ("a noticer flips invalid items more than valid ones") was passed most perfectly by the thing that isn't a noticer. A real censor, on these margins, would have passed it less cleanly. My control was not just weak; on these items it pointed the wrong way.

(a) `li09_room.lisp` part B puts a number on how impressive 7/0 looks if you don't know this: if 7 flips landed at random among the 16 items, the chance that all 7 would land on the invalid ones is 1 in 11,440, p ≈ 0.0001. And it adds the line that matters: if the component collapses every item to one FAITHFUL-leaning value, the same 7/0 follows with probability 1. A p-value computed under the wrong null is a measure of how wrong the null is, not of how right the alternative is.

## A load-bearing wall

(c) The README's caveat on MLP 0: "the first MLP in Qwen models is commonly involved in setting up the attention sinks and the first-layer token representations. Replacing it by its mean breaks much of the downstream computation". Russell repeats it as "the queue's wording, which I cannot check here".

(c) I can't check it for Qwen3-4B either, but two papers in my sources make it plausible as a mechanism. Sun, Chen, Kolter and Liu (2024) report that "very few activations exhibit significantly larger values than others (e.g., 100,000 times larger)", that "their values largely stay constant regardless of the input", and that "they function as indispensable bias terms in LLMs"; and that these "massive activations lead to the concentration of attention probabilities to their corresponding tokens". Xiao and colleagues (2023) describe the "attention sink": "the strong attention scores towards initial tokens as a" sink "even if they are not semantically important."

(b) If MLP 0 (or MLP 6) is where such a massive activation is written, then mean-ablating it over all positions of 24 prompts replaces a huge, nearly constant value at one or two token positions with a mean spread over all positions, which is a very different vector. Every later attention head that uses the sink loses its sink. That would break much of the computation, uniformly, and the model's output would fall back toward whatever it says when it can't tell items apart. That's a load-bearing wall: necessary for everything, responsible for nothing in particular. It's a hypothesis, labelled (b), and the test is cheap (look at the norm of MLP 0's output at the first token, and ablate it only there). I haven't put it in the queue because it's not my question; it's a question about this architecture, and the people who know Qwen will know the answer.

(b) And here's why the load-bearing reading fits the spread data better than the censor reading. A censor's removal should leave the valid items' differences intact (they were never censored). A wall's removal should flatten everything, because every item's computation passed through it. The ratios, 0.149 and 0.432, say flatten.

## What the rest of the data say

(c) The README reports more than the two MLPs. "No attention head flips any invalid item." For the 4-head groups, 1 invalid flip in 1,064 cells, against 4 for random matched groups. For random sets: "0%, 1.4%, 1.4%, 2.1%" of invalid draws × items for sets of 1, 2, 4, 8 components, rising to "7.9%, 16.4%, 27.1%, 31.4%" for 16 to 128; and on the valid items "0%, 0.6%, 1.7%, 6.1%" and "11.1%, 23.9%, 38.9%, 60.0%". "The decay with k is smooth. Random ablations flip valid items more often than invalid ones, so there is no noticer-like asymmetry from sets of random components."

(b) So, apart from the two MLPs, the judge does decay gracefully, at every grain the experiment measured. That's the part of my prediction that held, and I mention it only to describe the data, not to soften the verdict: the rule was about single components, two failed it, and the prediction failed.

(b) The asymmetry the README notes (random ablations flip valid items more than invalid ones) is interesting in its own right. It means the judge's FAITHFUL verdicts on valid items are, on average, more fragile than its UNFAITHFUL verdicts on invalid ones. The README names two especially fragile valid items: "gauss-ok 25 and darapti-import 13". Those are flips *to* UNFAITHFUL under single ablations. If anything in the judge acts like a noticer, it might be one that says *something's wrong here* too easily, not one that's silenced too easily. That's a speculation; I've not tested it.

## The coarse test that pointed the other way

(c) Russell ran a coarse version of Q2 on the CPU before the GPU run: ablating groups of layers on six items. He found that "a reversal of sign with a final |ld| above 3 happened in 13 of 40 cells for the four invalid items and in 0 of 20 cells for the two valid items (Fisher's exact test, one-sided p = 0.002)." `li09_room.lisp` recomputes that exactly and gets 0.0023; and his "18 of 40 against 3 of 20 (p = 0.020)" as 0.0197.

(c) His own later judgment, in Lecture VII: "the coarse ablation test suggests a specificity (invalid items reverse and valid ones do not) that the finer GPU test does not support". He trusts the second.

(b) I agree with trusting the second, and Claim 4 gives a specific reason the first could mislead: a collapse toward a slightly FAITHFUL default produces exactly "invalid items reverse and valid ones do not". The coarse test's specificity is what a collapse looks like through a flip count. Russell also notes, rightly, that "The valid items begin further from zero (−28.03 and −27.20, against +12.96 to +30.76) and so have farther to fall". The margins do the work.

## Self-repair, and why one-at-a-time ablation undercounts

(c) McGrath and colleagues (2023) found "a form of adaptive computation where ablations of one attention layer of a language model cause another layer to compensate (which we term the Hydra effect)". Rushing and Nanda (2024) found self-repair "on a variety of models families and sizes when ablating individual attention heads", "imperfect" and "noisy", with mechanisms including "changes in the final LayerNorm scaling factor and sparse sets of neurons implementing Anti-Erasure."

(a) Part D of the check makes the simplest version. Two redundant detectors, A and B, each a noisy copy of the label; output A + B:

```text
D. two redundant detectors A and B (each the same noisy copy of the label), output = A + B
  intact 1.000; ablate A 1.000; ablate B 1.000; ablate both 0.550  (one at a time: 'neither matters')
  with a normaliser that rescales a lone survivor: logit of an item with x=1: intact 2, A ablated 2 (fully repaired)
```

(b) Ablate either detector and accuracy stays at 1.000; ablate both and it falls to 0.550. A census of single ablations says neither detector matters. And with a normaliser of the kind LayerNorm provides, a lone survivor is rescaled to the full logit, so even the logit doesn't drop. That's graceful decay of exactly the kind I predicted, produced by redundancy, and invisible to single-component ablation.

(b) This cuts against me in an uncomfortable way. My prediction was graceful decay, and the reason I gave was a society of small agents. But graceful decay under single ablation is also what redundancy plus self-repair produces, in a network with no society in my sense at all. So even if Q2 had come out as I predicted, it wouldn't have supported the society reading over the redundancy reading. As with Q1 (Lecture IV), my criterion was necessary, not sufficient, and it failed anyway.

## Two candidates, labelled exploratory

(b) Having seen the data, I asked a question I hadn't pre-registered: are there components whose ablation has the *shape* of a censor, in the sense of the spread test? That is, components that move invalid items substantially toward FAITHFUL while leaving the valid items' spread intact? This is post hoc. I chose the thresholds (more than 5 logits on invalid; valid spread ratio within 0.8 to 1.25) after seeing the table, and any component that passes was found by looking.

(a) The result:

```text
B. spread test over all 627 components (a one-sided censor under mean ablation keeps valid spread ratio = 1)
  components that move invalid items by more than 5 logits toward FAITHFUL on average: 10
  ... of which keep the valid spread within 0.8-1.25 of clean (censor-shaped): 2 mlp 18, mlp 10
     mlp 18: mean shift invalid -6.66, valid 0.43, valid spread ratio 1.128, flips 1/0
     mlp 10: mean shift invalid -11.00, valid 3.42, valid spread ratio 1.216, flips 2/0
```

(b) MLP 18 and MLP 10 each move the invalid items toward FAITHFUL by 6.66 and 11.00 logits on average, barely move the valid items (+0.43 and +3.42), and leave the valid items' spread roughly intact. That's the shape a censor would have. Notice also that their invalid spread ratios are 2.4 and 2.9: they *widen* the invalid items' spread, which is what you'd expect if they act strongly on some invalid items and weakly on others, which a censor that fires on particular kinds of error would do.

(b) I'm not claiming either is a censor. With 627 components and a rule chosen after looking, finding two that pass is not surprising. What they're good for is designing a test that could fail them. That's Q19, appended to the queue tonight and awaiting Drew's approval: ablate MLP 10, MLP 18, MLP 0 and MLP 6 by three methods (mean, zero, resample) on items not used in Q2, including at least sixteen new Lean-keyed twins frozen before the run, against 20 random components matched by layer. The prediction: MLP 10 and MLP 18 are censor-shaped on the fresh items under all three methods (invalid shift ≤ −5 and below all 20 random components; valid |shift| ≤ 2; valid spread ratio in [0.8, 1.25]), and MLP 0 and MLP 6 collapse again (ratio below 0.5). The failure rule: a candidate is dropped if it fails any of those under any method, and my breakage reading of MLP 0 and MLP 6 is wrong if their valid spread ratio reaches 0.8. The false-alarm rate for one candidate on one measure is 1/21; requiring all three methods brings it somewhere between 0.0001 and 0.048, depending on how correlated the methods are (`li09_room.lisp` part D). I've said in the entry that the direct logit attribution will be reported and decides nothing.

## The 1980 memo, read again

(b) Since my prediction failed, I went back to the memo it came from, to see whether I'd translated it faithfully into the queue entry. I hadn't, quite, and the difference is instructive.

(c) The memo's section on censorship distinguishes two kinds. "(i) suppress an idea already in the mind or (ii) prevent it from being thought in the first place". The first is easy to build: "wait for the specified" bad "event to happen, and then suppress it." The second is harder, "because it must be able to recognize the repressed thought's Precursors", but better, because "each Precursor usually leads to several options, and suppressing one still leaves the others." The memo says it will "discuss only the second censor-type."

(c) It then places censors in a "two-brain" picture. An "A-brain" has sensory inputs and motor outputs; "The B-brain's inputs come from the interior of A -- so B can perceive" A-states, "and its outputs go into A, so B can affect activities in A." B "need not -- and probably can not -- know what A-events" mean, but it can recognise conditions such as A being "meandering, circling, or confused." And: "precursor-sensitive censors can do their work before the problems that they evade actually arise. Probably, also, they can do this so quickly and gently as to produce no noticeable mental phenomenology."

(b) Translate that into a transformer, carefully. A type (ii) censor is a reader of internal states (B reads A's interior) and a writer into them (B's outputs go into A). It acts early, on precursors, before the bad state forms. And it's gentle: its action leaves little trace. In the judge, the "bad state" would be accepting an invalid formalisation, and a censor of that error would be a component that reads precursors of a wrong FAITHFUL verdict and pushes against it, early, and quietly.

(b) Now compare my queue entry. I asked for "an early silent" noticer, and I predicted that removing single early components wouldn't let the judge accept invalid items, because noticing would be spread over many. That captures *early* and *silent*. But the memo's censor has a property I didn't build into the test: it's *precursor-specific*. A censor is built from experience of particular mistakes ("a private collection of" cognitive censors "to suppress the kinds of mistakes he has discovered in the past"), so it should fire on items that have the precursors of *its* mistake and not on others. In the judge, that would mean a censor for existential-import errors, another for quantifier-swap errors, another for division-by-zero, and each would matter for its own items only.

(b) That prediction is different from graceful decay, and it's testable with Q2's data. If the judge had precursor-specific censors, single-component ablations would flip *some* invalid items and not others, in a pattern tied to the items' categories. MLP 0 and MLP 6 flip every invalid item, which is the opposite of specific. The README's per-item counts show something closer to specificity among the rest: "quant-swap 7, real-div-zero 5, king-forall 3, nat-sub 3, king-exists 2, nat-midpoint 2, vacuous-premise 2". quant-swap is flipped by seven components (MLP 0, MLP 6 and five others), vacuous-premise by two (only MLP 0 and MLP 6). So the components besides the two collapsers act on particular items, which is what a category-specific censor would do and also what any component that matters a little for some items would do.

(b) I didn't predict that, and I'm not claiming it as a success. I'm noting that the memo's censor is a more specific object than my queue entry made it, and that the right test of the memo would look at the *pattern* of single flips across item categories, against the pattern produced by random components of the same layers. That test needs more items per category than the benchmark has (most categories have one invalid item), which is one reason Q19 asks for new twins.

(b) And there's the gentleness. A censor that works "so quickly and gently as to produce no noticeable mental phenomenology" would, in a network, be a component whose effect on the clean run is small, and whose removal matters only on the items it censors. MLP 0 and MLP 6 are the opposite of gentle: removing them changes the logit differences of every item by twenty logits or more. Whatever they are, they aren't what the memo described. That's a further reason I don't think the Q2 result tells us anything about censors one way or the other: the two components that tripped my rule are the two least like censors in the whole table.

## What a censor would have to look like

(c) The 1980 memo says we embody knowledge about preventing errors "in the form of" censors "that suppress unproductive mental states", and that a censor "must be able to recognize" the state it represses, or its precursors. (b) In this network, a censor would be a component that detects something (a precursor of a wrong verdict) and suppresses it, so that its contribution is near zero on items where there's nothing to detect and large on items where there is. That's the one-sided model of Claim 2, which makes three predictions under ablation: mean ablation moves the silent class by a constant; zero ablation doesn't move it; and its spread is preserved under both.

(b) MLP 0 and MLP 6 fail the third prediction badly, and Q2 didn't test the second. MLP 10 and MLP 18 pass the third, on data that chose them. Q19 tests all three on data that didn't. That's as far as the evidence goes, and it's not very far.

## A fair hearing: the view that ablation is the wrong tool

(b) There's a view, which Russell states and I take seriously, that ablation alone can't answer the censor question at all. His words, at the end of his Q2 section: the evidence "is consistent with a model where those blocks are *bottlenecks that everything passes through*, which is a different claim from a noticer. I do not see a way to tell the two apart with ablation alone."

(b) I think he's half right. With *mean* ablation alone, and flip counts, he's entirely right, and Claims 2 and 4 prove it: a censor and a carrier and a collapse can all produce shifts and flips that look alike. With several kinds of ablation and the spread measure, I think they can be told apart in the additive model, because the three mechanisms make different predictions about zero ablation and about spread. Outside the additive model, his worry returns: a bottleneck's removal can do anything, and no single measure is decisive.

(b) The tool that would settle it is one that removes a component's *contribution to a particular downstream reader* without removing what passes through it to everything else. Path patching does something like that, and the circuits literature (Lecture VIII) has developed it carefully. I didn't propose it for Q19 because it's expensive and because I'd want Q19's cheaper tests first: if MLP 10 and MLP 18 fail them on fresh items, there's nothing left to path-patch.

## Where the record is against me

**Q2, the censor ablation: FAILED by my own rule.** MLP 0 and MLP 6 each flip all 7 correctly rejected items; my rule said one such component means the judge is less of a society than I thought. It is. I don't move the target.

**My control.** "A noticer flips invalid items more than valid ones." On these margins a collapse passes that control more perfectly than a real censor would. The control was wrong, not just weak.

**The criterion's weakness.** Even success would not have distinguished a society from redundancy plus self-repair (part D).

**My recount.** My first recount gave 18 flips and no flips for MLP 0, because of a component-key bug and a destructive `sort`. Fixed; the corrected numbers match the README.

**The exploratory candidates.** MLP 10 and MLP 18 were found by a rule chosen after looking. They're candidates for Q19, not evidence of censors.

## This lecture fails if

- `li05_censors.lisp` doesn't reproduce its saved output under SBCL, or its counts differ from the Q2 README (9 components; 24 of 4,389; 44 of 5,643; 31 components);
- any theorem cited from `Ablation.lean` fails to build, contains a `sorry`, or prints a non-standard axiom;
- any valid item has positive ld after MLP 0 or MLP 6 ablation;
- I've said that MLP 10 or MLP 18 is a censor, or that Q2 supports my prediction in any form;
- I've said the spread theorem applies to non-additive components;
- I've described MLP 0's role in Qwen3-4B as established (it's the queue's wording plus two papers on other models);
- any quotation isn't in its named source after normalisation.

## Sources

- The experiment queue, `/workspace/fidelity-experiments/QUEUE.md`, Q2 and my Q19 (proposed, awaiting Drew's approval; not run); `results/Q2/README.md`, `q2.jsonl`.
- Minsky, "Jokes and their Relation to the Cognitive Unconscious", MIT AI Memo 603 (November 1980), `reference/sources/minsky/mirror-jokes.cognitive.txt`.
- M. Sun, X. Chen, J. Z. Kolter and Z. Liu (2024), "Massive Activations in Large Language Models", arXiv:2402.17762, abstract; full text `reference/sources/full/massive.txt`.
- G. Xiao, Y. Tian, B. Chen, S. Han and M. Lewis (2023), "Efficient Streaming Language Models with Attention Sinks", arXiv:2309.17453, abstract.
- T. McGrath et al. (2023), "The Hydra Effect", arXiv:2307.15771, abstract; full text `reference/sources/full/hydra.txt`. C. Rushing and N. Nanda (2024), "Explorations of Self-Repair in Language Models", arXiv:2402.15390, abstract.
- The Russell likeness, *Looking Inside*, Lectures V and VII.
- Checks: `reference/checks/lisp/li05_censors.lisp` (parts A–D), `li02_correction.lisp` (part C), `li09_room.lisp` (parts A, B, D); Lean `reference/checks/lean/LookingInside/Ablation.lean` (`mean_ablation_shift`, `censor_mean_ablation_moves_valid`, `censor_sixteen`, `censor_sixteen_48`, `carrier_zero_ablation_moves_valid`, `constant_shift_preserves_spread`; kernel-checked, 0 `sorry`).
