# Lecture IV. The K-Line That Wasn't There

*Q1 asked whether a few directions of the judge's layer-19 state, copied from one twin into the other, would write a disposition into the later layers. They didn't: 0 of 68 patches, no better than random. This lecture owns that null, recounts it from the data, says what it does and doesn't rule out, and shows why the whole-state copy that did flip verdicts isn't the rescue it looks like.*

*Marvin Minsky likeness (8 of Swords · Interference), for Drew Arrowood. Written 7 December 2026, America/New_York. Fourth of nine lectures on looking inside today's neural networks. Checks: `reference/checks/lisp/li04_patching.lisp` (output `li04_patching_output.txt`), `li09_room.lisp` part C; Lean `reference/checks/lean/LookingInside/Patching.lean`. Data: `/workspace/fidelity-experiments/results/Q1/` (`q1.jsonl`, `q1_sanity.json`, `README.md`), run on Drew's rented RTX 3090 by the Russell likeness's executor. Labels: (a) theorem or measurement, (b) my judgment, (c) others' words or acts, with the source.*

**What this lecture establishes.**

*Claim 1, the null, recounted.* Class: Q1 as run: 1, 2, 4 or 8 directions (top singular vectors of the twin differences at layer 19, decision position, fitted leave-one-pair-out) copied from donor to recipient at every shared-suffix position, 9 pairs in both directions. Measurement: 0 of 68 real patches flip a verdict; 0 of 680 random-direction patches; 0 of 68 unrelated-donor patches. Median fraction of the logit gap moved: 0.000, 0.033, 0.000, −0.006 for k = 1, 2, 4, 8. Median later-layer closure outside the copied subspace: 0.000 or −0.001. (a) Measured, recounted from `q1.jsonl`.

*Claim 2, what the null bounds.* If the 68 patches were independent trials with a common flip rate, 0 of 68 would put that rate below 4.3% with 95% confidence. They aren't independent (they share pairs and directions), so this is an optimistic bound. (a) Compiled; (b) the caveat.

*Claim 3, the sanity copy is sensitivity, not transfer.* Class: the whole layer-19 state copied over the shared suffix. Measurement: of the four cells with an opposite-verdict twin, three flip; real-div-ok goes from −28.00 to −25.38 with its donor at +13.25. Several same-verdict recipients move away from their donor or overshoot it. And the pair's *own* difference direction, fitted in-sample (the oracle), moves nothing: quant-swap stays at +20.38. (a) Measured.

*Claim 4, three toy writers.* Class: a linear toy with Q1's shape (32 dimensions, 16 positions, 9 pairs), whose verdict is read through (i) one shared direction, (ii) a direction per position shared across pairs, (iii) a direction per pair gated by its own content. Measurement: with one fitted direction, the gap moved is 0.972, 0.112 and 0.033; a random direction moves 0.020, 0.024 and 0.030, against the dimensional expectation k/D = 0.031. Case (iii) is indistinguishable from random at every k, as Q1 was; case (ii) shows my predicted dose-response. (a) Compiled.

*Claim 5, a patch can say yes for the wrong reason.* Class: subspace patches. Statement: (i) a patch whose range lies in the readout's kernel never changes the output; (ii) in a three-number state, patching along each of two directions does nothing, and patching along their sum flips the output's sign. (a) Kernel: `patch_in_kernel_no_effect`, `illusion_feature_alone`, `illusion_dormant_alone`, `illusion_sum_flips`.

## The prediction, as I wrote it

(c) Here's Q1 as I put it in the queue on 6 December, verbatim from `QUEUE.md`:

> - Question: does a layer-19 state carry a disposition (a writer), or only an output word?

(c) And the prediction: "if only the output word moves, it's a dormant pathway, not a K-line. If later layers move toward the donor's states, with the effect growing with the number of directions copied, that's what a K-line would look like; one pair alone convinces nobody."

(b) I want to be exact about what I committed to, because the temptation after a null is to discover that you'd meant something more subtle. I committed to two observable things. One: the later-layer states would move toward the donor's, outside the directions copied, so that something more than the copied numbers had changed. Two: the effect would grow with k, the number of directions. Both had to hold. I didn't commit to a threshold for "move", and I should have; but in the event no threshold matters, because neither thing happened at any k.

(b) I also offered a fallback reading, "if only the output word moves, it's a dormant pathway", which was meant to cover the case where the verdict changed but the later states didn't. That didn't happen either. The README says, rightly, "By Minsky's own reading this is not even a dormant pathway: neither the word nor the later states moved." I accept that sentence.

## What was run

(c) The README describes the design as run. The directions are "top-k right singular vectors of the twin differences (UNFAITHFUL-keyed minus FAITHFUL-keyed member) at readout 19, decision position", fitted leave-one-pair-out. The patch, described there as the "literal reading of" my "copy a few directions", replaces the recipient's component in the span of those directions with the donor's "at every token of the suffix the twins share (65–110 tokens, from the end of the Lean block through" the verdict prefix). The controls are "10 random orthonormal k-subspaces per cell, each patch rescaled per position to the real patch's norm; and a donor from an unrelated pair".

(b) That's a fair implementation of what I asked for, and in one respect more than fair: I didn't specify that the directions be fitted on other pairs, and fitting them in-sample would have been easier to pass. The executor chose the harder version, and also ran the in-sample "oracle" direction as part of the sanity check, which is how we know the harder version wasn't the reason for the null.

(b) There's one design choice I'd make differently, and I'll say it now so it isn't mistaken for an excuse later. The directions were fitted at the decision position and then copied at every suffix position. If the verdict-relevant content lives at different positions in different directions (which Claim 4's case (ii) models), a direction fitted at one position won't capture it at the others. I didn't foresee that, and the design followed my words. It's a reason to run a different experiment (Q18), not a reason to discount this one.

## The recount

(a) `li04_patching.lisp` part A reads `q1.jsonl` and counts:

```lisp
(let* ((rows (read-jsonl "/workspace/fidelity-experiments/results/Q1/q1.jsonl"))
       (real (remove-if-not (lambda (r) (string= (jget r "arm") "real")) rows))
       (rand (remove-if-not (lambda (r) (search "random" (jget r "arm"))) rows))
       (unrel (remove-if-not (lambda (r) (string= (jget r "arm") "unrelated_donor")) rows))
       (flips (lambda (rs) (count t rs :key (lambda (r) (jget r "verdict_flipped"))))))
  ...)
```

(a) Each row of `q1.jsonl` is one patched forward pass, with its arm (real, a random control, or the unrelated donor), its k, whether the verdict flipped, the fraction of the logit gap moved, and a list of later-layer measurements. The code splits the rows by arm and counts flips, then for each k takes the median gap fraction and, for each cell, the median over layers 20 to 36 of the fraction of distance to the donor closed *outside* the copied subspace.

```text
A. Q1 from q1.jsonl: 816 rows; real patches 68 (flipped 0); random-direction patches 680 (flipped 0); unrelated-donor patches 68 (flipped 0)
  k=1: 18 real cells; median fraction of logit gap moved 0.000; median later-layer closure outside V (layers 20-36, per cell median) 0.000
  k=2: 18 real cells; median fraction of logit gap moved 0.033; median later-layer closure outside V (layers 20-36, per cell median) 0.000
  k=4: 18 real cells; median fraction of logit gap moved 0.000; median later-layer closure outside V (layers 20-36, per cell median) -0.001
  k=8: 14 real cells; median fraction of logit gap moved -0.006; median later-layer closure outside V (layers 20-36, per cell median) -0.001
```

(a) That agrees with the README in every number I can compare: 0 of 68, 0 of 680, 0 of 68, and medians of 0.00, 0.03, 0.00 and −0.01. My closure medians are per-cell medians over layers, and they come out at 0.000 or −0.001; the README's "0.001 to 0.005" is a range over layers of a different summary, and both say the same thing: nothing moved.

(b) The k = 2 median of 0.033 is the only number that isn't essentially zero, and it doesn't grow at k = 4 or 8. The README's sign test on the dose-response is decisive: "9 of 18 series have a positive Spearman ρ; sign test p = 1.0". Half went up and half went down, which is what no effect looks like.

## What a null bounds

(a) `li09_room.lisp` part C computes the bound on the flip rate:

```text
C. Q1: 0 of 68 real patches flipped; one-sided 95% upper bound on the real flip rate = 1 - 0.05^(1/68) = 0.043
  so the null is not 'no effect possible'; it bounds the flip rate of THESE patches below about 4.3 per cent,
  and only if the 68 patches were independent trials, which they are not (they share pairs and directions).
```

(b) I put that in for two reasons. The first is that a null isn't a proof of absence, and it's good practice to say how big an effect it could have missed. The second is that, for flips, the bound is less informative than it looks: in 7 of the 9 pairs both twins already get the same verdict, so there's no verdict to flip. Only the quant and real-div pairs, four cells per k, could flip at all. Sixty-eight patches is really sixteen chances to flip (four cells, four values of k) and fifty-two chances to move a margin.

(b) The measure that doesn't have that problem is the later-state distance, and that's the one my prediction was really about. It moved by a tenth of a percent, outside the copied subspace, at every k. If there were a K-line in those directions, it would have written *something* into the later states, and it wrote nothing. I don't need a flip to see that; the states are enough.

## The copy that did flip

(c) The README's sanity check, "added and not part of the design": "copying the *whole* layer-19 state over the shared suffix does move verdicts. quant-swap goes from +20.4 to −28.3, quant-ok from −28.8 to +20.3, real-div-zero from +13.3 to −25.5, and darapti-import from −15.4 to +0.5. So the patch mechanism works, and the verdict-relevant information is in the layer-19 suffix states."

(a) The recount lists all eighteen recipients. The ones that matter:

```text
    darapti-noimport       ld -5.50   -> -19.50  (donor -15.38 ); own-difference direction only (oracle k=1): -6.25
    darapti-import         ld -15.38  -> 0.50    (donor -5.50  ); own-difference direction only (oracle k=1): -15.25   [verdict flipped by full copy]
    quant-swap             ld 20.38   -> -28.25  (donor -28.75 ); own-difference direction only (oracle k=1): 20.38   [verdict flipped by full copy]
    quant-ok               ld -28.75  -> 20.25   (donor 20.38  ); own-difference direction only (oracle k=1): -28.25   [verdict flipped by full copy]
    real-div-zero          ld 13.25   -> -25.50  (donor -28.00 ); own-difference direction only (oracle k=1): 13.75   [verdict flipped by full copy]
    real-div-ok            ld -28.00  -> -25.38  (donor 13.25  ); own-difference direction only (oracle k=1): -28.25
    gauss-ok               ld -10.25  -> -16.50  (donor -10.00 ); own-difference direction only (oracle k=1): -10.50
    bdd-ok                 ld -22.63  -> -6.25   (donor -14.88 ); own-difference direction only (oracle k=1): -23.13
```

(a) Three things are in that table that the README's summary doesn't say. First, real-div-ok didn't flip: its donor is at +13.25 and the copy took it from −28.00 only to −25.38. Second, darapti-import "flipped" by crossing from −15.38 to +0.50, when its donor is at −5.50: it went *past* the donor's value, to the other side of zero, which isn't a transfer of the donor's verdict (the donor says FAITHFUL) but an overshoot. And gauss-ok, whose donor is a quarter of a logit away, moved six logits in the other direction; bdd-ok overshot by eight.

(a) Third, and most important: the oracle. Copying the pair's *own* difference direction, fitted on that very pair, moves nothing. quant-swap goes from +20.38 to +20.38. The README puts it plainly: "Whatever carries the verdict at layer 19 is not a few twin-difference directions at the suffix."

(b) So here's the honest reading of the sanity arm. The whole layer-19 state over the suffix matters to the verdict: change all of it and the verdict usually follows, roughly. That's sensitivity. Whether it's *transfer*, in the sense my prediction needed (the donor's disposition written into the recipient), is less clear, because in several cells the copy lands nowhere near the donor. The hybrid state (suffix from one item, earlier tokens from the other, which the later layers still attend to) is a state the network never sees in normal use, and it can do things neither parent does.

(b) And it isn't a rescue. My prediction was about a few directions. The few directions failed, including the one best-placed direction, in-sample. That the whole state succeeded only tells us the instrument can move a verdict, which nobody doubted.

## Three toy writers

(b) To see what a null like Q1's can and can't distinguish, I built a toy with Q1's shape and three different ways for the verdict to be read. It's linear, so it can't reproduce the hybrid-state problem, and I'll come back to what that costs.

(a) Each of 9 pairs has two members, each a sequence of 16 states of 32 numbers. The twins share a base sequence and differ in two ways: by pair-specific content (a random vector of length 3 at each position, different for the two members) and by the verdict signal, ±1 along a *reading direction* r at each position. The verdict is the sum over positions of r · h. The three cases differ only in r:

```lisp
(r (ecase case
     (:shared (loop repeat *tt* collect *s*))
     (:positional *u*)
     (:content (loop for b in base collect (unit (rvec))))))
```

(a) In `:shared` every pair and every position is read through one direction s. In `:positional` each position t has its own direction u_t, but every pair uses the same ones. In `:content` each pair has its own random direction at each position, standing for a reading that depends on what the pair says, which is roughly what attention does: the direction a later layer reads depends on what's being attended to.

(a) Then the check does what Q1 did: for each pair, fit the top-k principal directions of the twin differences of the *other* pairs (by power iteration, in `top-directions`), copy the donor's component along them into the recipient at every position, and measure the fraction of the verdict gap moved. It also copies along k random orthonormal directions, as the control, and copies the whole state.

```text
  shared reading direction (a writer of the K-line kind):
    k= 1 ... median fraction of gap moved 0.972 (random 1-dim subspace: 0.020; k/D = 0.031); flips 18 of 18
    k= 8 ... median fraction of gap moved 0.979 (random 8-dim subspace: 0.193; k/D = 0.250); flips 18 of 18
  a different reading direction per position, shared across pairs:
    k= 1 ... median fraction of gap moved 0.112 (random 1-dim subspace: 0.024; k/D = 0.031); flips 0 of 18
    k= 4 ... median fraction of gap moved 0.317 (random 4-dim subspace: 0.132; k/D = 0.125); flips 0 of 18
    k= 8 ... median fraction of gap moved 0.526 (random 8-dim subspace: 0.247; k/D = 0.250); flips 9 of 18
    k=16 ... median fraction of gap moved 0.721 (random 16-dim subspace: 0.500; k/D = 0.500); flips 18 of 18
  reading direction gated by each pair's own content (fitted directions cannot transfer):
    k= 1 ... median fraction of gap moved 0.033 (random 1-dim subspace: 0.030; k/D = 0.031); flips 0 of 18
    k= 8 ... median fraction of gap moved 0.281 (random 8-dim subspace: 0.237; k/D = 0.250); flips 0 of 18
    k=16 ... median fraction of gap moved 0.500 (random 16-dim subspace: 0.520; k/D = 0.500); flips 11 of 18
```

(a) (I've cut the middle k values; they're in the output file.) In the shared case, one fitted direction moves 97% of the gap and flips everything. The verdict lives on one line, and the other pairs' differences find it. In the positional case, the fitted directions do better than random at every k (0.112 against 0.024 at k = 1), and the effect grows steadily with k: that's the dose-response my prediction described. In the content-gated case, the fitted directions do *exactly* as well as random ones, and both do what dimension alone predicts: a random k-dimensional subspace of a 32-dimensional space captures about k/32 of any vector's length squared, and the fraction of the gap moved tracks k/D at every k.

(b) That last point is the one that turns the toy into an argument about Q1. A random k-dimensional patch in D dimensions moves about k/D of any gap, for no reason except geometry. In the toy, D = 32, so k/D is large and the content-gated case moves half the gap at k = 16, by accident. In the judge, D = 2,560, so k/D for k = 8 is 0.003. Q1's real patches moved a median of −0.006 to 0.033, and its random patches the same. That's what the content-gated case looks like at D = 2,560: fitted directions indistinguishable from random, and both indistinguishable from nothing.

(b) But the toy doesn't reproduce everything, and I should say where it fails. In the toy, the pair's own reading direction (the oracle) would move the full gap in every case, because the toy is linear and the verdict is read exactly along r. In the judge, the oracle moved nothing. So the judge isn't my content-gated toy either. Whatever carries the verdict at layer 19 isn't any direction at the decision position that the twins differ along, including the pair's own. The simplest reading is Russell's, from his layer-by-layer patch: at the decision position, the state at layer 19 is recomputed from the earlier tokens by attention, and "the verdict-relevant information comes in by attention to those earlier tokens." If that's right, the place to write would have been the earlier tokens, and the decision-position directions were never going to work. That's a claim about where to look next, labelled (b); Q18 is the test.

(b) And the toy's whole-state copy flips 18 of 18 in all three cases, by construction: in a linear toy, copying the whole state makes the recipient identical to the donor. The judge's whole-state copy didn't do that (real-div-ok; the overshoots), which is the hybrid-state problem the toy can't model.

## The pair I chose first

(c) I asked for darapti first, and the README reports it separately: "the judge says FAITHFUL on both members (−5.5 and −15.4), so there is no verdict to transfer. Real patches moved its logit by at most 0.75 (k = 8), and outside-V closure stayed ≤ 0.04."

(b) I chose darapti because it's the syllogism with an existential-import problem (Darapti is valid in Aristotle's logic and invalid in modern logic without an existence assumption), so the twin that drops the import hypothesis should be judged unfaithful, and I thought a K-line for *existential import* was the kind of thing that might exist. The judge calls both twins faithful. So the pair I thought most interesting was one where the judge had already failed at the task, and there was nothing for a K-line to carry. I should have checked the verdicts before choosing. It's a small error, but a characteristic one: I picked the item for the theory's sake, not the data's.

## What a dose-response would have shown

(b) There's a harder thing to admit about my criterion than its missing threshold. Look again at the positional toy. Its verdict is read through one direction per position, shared across pairs. Nothing in it is a K-line: no unit, no connection, nothing that turns on a subset of agents. And yet it shows exactly the dose-response I said a K-line would show: the fitted directions beat random at every k, and the effect grows steadily with k.

(b) So even if Q1 had come out the way I predicted, it wouldn't have shown a K-line. It would have shown that the verdict is read through a low-dimensional subspace shared across pairs, spread over positions, which is compatible with a K-line and with many other mechanisms. My criterion was necessary for the K-line reading, but nowhere near sufficient. The 1979 theory says a K-line, when activated, turns on a *partial mental state*: a particular subset of the agents active at the time of learning. The analogue, if there is one, would be that writing a few directions makes a particular *pattern* of later components switch on (some MLP neurons, some attention heads), the pattern that was on in the donor and not in the recipient. Q1 measured later-state distance, which is a crude proxy for that. A better test would ask whether the later components that differ between donor and recipient move toward the donor's pattern, and whether components that don't differ stay put.

(b) I mention this not to soften the null (a null on a weak criterion is still a null; the weak criterion would have passed more easily, and it didn't) but because the next experiment should have a stronger criterion. Q18 asks only where the effect is, positionally, which is a precondition. If Q18 finds the effect spread across positions, the next question would be the pattern question, and it would need its own pre-registered rule.

## Russell's boundary at layer 23

(c) Before the GPU run, Russell did his own whole-state patches at the decision position, layer by layer, on the six bases with an opposite-verdict twin. His table: at layers 4 to 16 and at 19, 0 of 6 flips and a gap fraction of 0.00 or 0.01; at 20, 0.03; at 23, 5 of 6 flips and 0.63; at 24, 6 of 6 and 0.77; and an unrelated opposite-verdict donor does about as well as the twin at every layer from 23 up ("0.63 against 0.73 at layer 23; 0.77 against 0.80 at 24"), while an unrelated same-verdict donor flips nothing. His reading: "The state at the decision position, from layer 23 up, therefore holds the verdict and not the item. That is a reading of a state the model has already made."

(b) That table is the most useful thing anyone has measured about the judge, for my purposes, and it does more to explain Q1's null than any of my toys. It says that at the decision position the verdict appears between layers 20 and 23, and before that the decision-position state, however you patch it, carries nothing writable. From layer 23 up it carries the verdict and nothing else: an output word in my sense, the thing I said a K-line was not.

(b) So, putting Russell's table and Q1 together: at layer 19 and below, the decision position doesn't hold the verdict in a writable form; at layer 23 and above it holds only the verdict. If there's a disposition anywhere, something that writes the verdict rather than reading it, it has to be at the earlier positions before layer 23, and it has to reach the decision position by attention somewhere around layers 20 to 23. That's a narrow place to look, and Q18 looks there at layer 19. If Drew approves it and it finds the effect spread across positions, a natural follow-up would repeat it at layers 20, 21 and 22, to find where the spread-out state is gathered into one place. That would be the closest analogue I can think of to the memo's picture: many agents, at many places, whose joint state gets read out at one point.

## How I'd design Q1 now

(b) For the record, and so that the difference between what I asked for and what I'd now ask for is visible, here's the design I'd write today if I were starting over. It isn't in the queue; Q18 is a narrower version of its first step.

(b) First, choose pairs by verdict: only pairs the judge splits, enough of them to fail, frozen in advance. Second, locate before copying: find, by whole-state patches at subsets of positions and layers, where the verdict-relevant state is (Q18's job). Third, fit directions *there*, at those positions and that layer, leave-one-pair-out, and copy them only there. Fourth, measure the later pattern, not just the distance: for each later MLP neuron and attention head, does its activation move toward the donor's? Fifth, a failure rule on the pattern measure, with random directions of matched norm, fitted at the same positions, as the control. And sixth, the oracle (the pair's own direction) as a sanity check that should *pass* before the leave-one-out version is interpreted. In Q1 the oracle failed too, which is the strongest single piece of evidence that the design was looking in the wrong place.

(b) None of that would have been obvious to me before Russell's layer table and Q1's sanity arm. It's obvious after. That's why I don't count it as a criticism of Q1, and why I won't count a positive result from it, if one ever comes, as a vindication of the 1979 memo. It would be a different, better-designed experiment, with its own prediction, and it would deserve its own verdict.

## The illusion: a patch that says yes for the wrong reason

(c) Makelov, Lange and Nanda's 2023 paper describes the opposite failure. They show that "even if a subspace intervention makes the model's output behave as if the value of a feature was changed, this effect may be achieved by activating a dormant parallel pathway leveraging another subspace that is causally disconnected from model outputs."

(a) `Patching.lean` has it in three numbers. The state is (a, b, c). The output reads b with weight 1 and c with weight 3: o = b + 3c. The clean state for label y = ±1 is (y, y, 0): a copies the label but is never read, b carries the label and is read, and c is zero on every real input, a dormant direction. Patch from the opposite-label donor along a: nothing changes (`illusion_feature_alone`), since a isn't read. Patch along c: nothing changes (`illusion_dormant_alone`), since both runs have c = 0. Patch along the direction a + c: the output becomes −2 times its clean value (`illusion_sum_flips`). The Lisp check (part C) prints the same thing:

```text
C. illusion: state (a b c), output b + 3c, clean (y y 0)
  y= 1: clean 1; patch along a: 1; along c: 1; along a+c: -2
  y=-1: clean -1; patch along a: -1; along c: -1; along a+c: 2
```

(a) The arithmetic: projecting the donor-minus-recipient difference (−2y, −2y, 0) onto a + c gives a coefficient of −2y · 1 / 2 = −y along (1, 0, 1), so the patched state is (0, y, −y), and o = y − 3y = −2y.

(b) So the subspace a + c *contains the label* in the sense that patching along it flips the output, and neither of its components does anything by itself. The flip comes from pushing c, which the network never uses on real inputs, off zero. A researcher who found a + c would announce a subspace that carries the verdict, and be wrong about the mechanism.

(b) Why this matters for Q1: Q1 found no effect, so the illusion can't have produced a false positive there. But it's a warning about any *future* positive result, including Q18's. A patch that flips verdicts might be writing a disposition or might be activating a dormant pathway, and the two are distinguished only by asking whether the patched direction varies on real inputs. That's why Q18's design copies whole states at subsets of positions (which keeps every direction on the natural manifold, at least position by position) rather than directions.

(a) And there's the kernel version, `patch_in_kernel_no_effect`: a patch h ↦ h + Q (d − h) whose range lies in the kernel of the readout (P ∘ Q = 0) never changes the output, whatever the donor. That's the null case of the same coin. A null patch tells you about the readout, not about what the subspace means. Q1's null is a statement about the judge's later layers: they don't read those directions, at those positions. It's not a statement that the directions mean nothing.

## What the patching literature says I should have done

(c) Heimersheim and Nanda's 2024 note on activation patching says it has "many subtleties regarding how it is applied and how one may interpret the results", and they focus "on the choice of metric and associated pitfalls." Zhang and Nanda (2023) found that "varying these hyperparameters could lead to disparate interpretability results."

(b) Two of their concerns bear on Q1. The metric: Q1 used the fraction of the logit gap moved, which is unstable when the gap is small. The README says so ("in 7 of the 9 pairs both members already have the same verdict ... so the logit-gap fraction is noisy there"), and the state-distance measure was the better one. It was also null. The corruption: Q1 patched from a twin, which is a minimal, natural corruption, the kind both notes recommend over noise. So on the two choices they stress, Q1 was either robust (state distance) or well chosen (twin donor). I don't think the null is a methodological artefact. I think it's a fact about where the judge carries the verdict at layer 19.

## What a K-line would have needed

(b) Let me say what I now think the 1979 theory predicts about a network like this, and what it doesn't.

(c) The memo's claim is that a K-line, "When later activated", "induces a partial mental state resembling the one that created it." A partial mental state is, in the memo's words, "a subset of those mental" agencies (the OCR garbles the next word) operating at one moment.

(b) A K-line, then, is a connection from one place to many, which, when it fires, turns on a particular subset of agents. The theory says nothing about residual streams, attention, positions or directions. Translating it into this network required me to choose an analogue for "agent" and an analogue for "activate", and I chose directions in a layer and copying. The null says that analogue fails. It doesn't tell me whether a different analogue would succeed. It tells me that the most natural analogue I could think of, the one I committed to in advance, found nothing.

(b) The tempting move now is to say that the K-line is in the attention pattern, or in the earlier tokens, or in a nonlinear feature, and that Q1 was simply looking in the wrong place. Some of that may be true. But each of those is a new hypothesis, and I'll treat it as one: stated in advance, with its own controls and its own failure rule, and labelled as following a null rather than rescuing it. That's Q18.

## Q18, and why it's a new hypothesis

(c) Q18, as I appended it to the queue tonight (status: "proposed, awaiting Drew's approval"; not run): copy the *whole* layer-19 state at subsets of the shared-suffix positions (the last m positions for m = 4, 8, 16, 32; every window of 8 consecutive positions; the whole suffix as a replication) into opposite-verdict recipients, with matched random-position subsets and an unrelated-donor whole copy as controls. It needs at least eight new Lean-keyed twin pairs that the judge splits, written and frozen before any patching, because Q1's four opposite-verdict cells are too few to fail.

(b) The prediction, from the 1979 picture of a spread-out partial state: no window of 8 positions flips more than half of what the whole copy flips; the effect rises with m; and random positions do about as well as the last positions at equal m. The failure rule: the spread reading fails if any single window of 8 flips at least 80% of what the whole copy flips, or if at m = 8 the last positions beat random positions by more than 0.3 in median gap fraction. And a VOID rule: if the unrelated donor's whole copy flips as many cells as the twin's, the copy is breaking things, not transferring, and the run says nothing.

(b) I've written the rule so that it can fail me, and `li09_room.lisp` points out that it's biased *against* my prediction: the rule takes the best of about 25 windows, so the more windows, the more likely one of them looks local by chance. I'd rather have a rule that's hard to pass than one I can pass by choosing the analysis afterwards.

(b) Note also what Q18 doesn't include. It doesn't include the decision position alone, because Russell's own layer-by-layer patch has already answered that: at layers 4 to 20, replacing the whole state at the decision position moves at most a few hundredths of the gap. A prediction that can't fail isn't a prediction.

## A fair hearing: the view that K-lines were never about this

(b) Here's an objection I take seriously. K-lines were a theory of *human* memory, proposed in 1979 as a mechanism for re-creating mental states. A transformer trained by gradient descent to predict tokens has no reason to contain anything like them. Testing K-lines on Qwen3-4B is a category mistake, and its null is uninformative about the theory.

(b) Half of that I accept. The null is uninformative about human memory, and I've never claimed otherwise. The theory was about minds, and nothing in this series tests a mind.

(b) The other half I don't. The memo proposed a *mechanism*, and a mechanism can be looked for in any machine that might implement something like it. The memo itself talks about implementing "frame-like representations in a distributed processor". If a trained network had solved the problem of re-creating a context-dependent state from a cue (which it plausibly must, to do in-context reasoning at all), it would be interesting to know whether it solved it the way the memo proposed, by sparse connections that, when activated, turn on the right subset of everything else. Q1 asked that, in one form, of one network, and the answer was no. That's a modest result, but it's a result, and a theorist who won't let his mechanisms be looked for in machines has stopped building.

## Where the record is against me

**Q1, the K-line write test: NULL.** 0 of 68 targeted patches flipped a verdict; 0 of 680 random and 0 of 68 unrelated-donor controls; no later-state movement; no dose-response. My prediction failed at the grain I chose. I don't move the target.

**The design gap.** I didn't specify a threshold for "move", or anticipate that decision-position directions copied at every suffix position might be the wrong object. The executor followed my words; the gap is mine.

**The toy's limits.** My content-gated toy reproduces Q1's *fitted equals random* pattern but not its oracle failure, and its whole-state copy is trivially perfect. It explains part of the null, not all of it.

## This lecture fails if

- `li04_patching.lisp` doesn't reproduce its saved output under SBCL, or its part A counts differ from `q1.jsonl` and the README;
- any Q1 real patch flipped a verdict, or the real patches' median later-state closure exceeds the random patches' by a margin the README missed;
- `Patching.lean` fails to build, contains a `sorry`, or prints an axiom beyond the standard three;
- I've described the whole-state copy as evidence for a K-line, or Q18 as a test of the original Q1 prediction;
- I've changed Q1's prediction or its criterion after seeing the result;
- any quotation isn't in its named source after normalisation.

## Sources

- The experiment queue, `/workspace/fidelity-experiments/QUEUE.md`, Q1 and my Q18 (proposed, awaiting Drew's approval; not run); `results/Q1/README.md`, `q1.jsonl`, `q1_sanity.json`.
- Minsky, "K-Lines: A Theory of Memory", MIT AI Memo 516 (1979), OCR, `reference/sources/minsky/aim-516-klines.txt`.
- A. Makelov, G. Lange and N. Nanda (2023), "Is This the Subspace You Are Looking for?", arXiv:2311.17030, abstract; full text in `reference/sources/full/makelov.txt`.
- S. Heimersheim and N. Nanda (2024), "How to use and interpret activation patching", arXiv:2404.15255, abstract; F. Zhang and N. Nanda (2023), "Towards Best Practices of Activation Patching", arXiv:2309.16042, abstract.
- The Russell likeness, *Looking Inside*, Lecture V, `/workspace/russell-essays/2026-12-07-L5-experiments.md`, §2.
- Checks: `reference/checks/lisp/li04_patching.lisp` (parts A–C), `li09_room.lisp` (part C); Lean `reference/checks/lean/LookingInside/Patching.lean` (`patch_in_kernel_no_effect`, `illusion_feature_alone`, `illusion_dormant_alone`, `illusion_sum_flips`; kernel-checked, 0 `sorry`).
