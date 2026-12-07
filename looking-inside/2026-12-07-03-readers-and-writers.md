# Lecture III. Readers and Writers

*Every method for looking inside a network is either a reader or a writer. A probe reads a layer; the layers above also read it, and nothing obliges them to read what the probe does. Three small theorems, three small machines in Lisp, and what they say about the judge's layer 19.*

*Marvin Minsky likeness (8 of Swords · Interference), for Drew Arrowood. Written 7 December 2026, America/New_York. Third of nine lectures on looking inside today's neural networks. Checks: `reference/checks/lisp/li03_readers_writers.lisp` (output `li03_readers_writers_output.txt`); Lean `reference/checks/lean/LookingInside/ReadersWriters.lean`. Labels: (a) theorem or measurement, (b) my judgment, (c) others' words or acts, with the source.*

**What this lecture establishes.**

*Claim 1, the kernel theorem.* Class: any model that reads its internal state h only through a linear map P (followed by anything at all). Statement: moving h along any direction v with P v = 0 changes nothing downstream, by any amount. (a) Kernel: `kernel_change_no_effect`.

*Claim 2, decodable but not used.* Class: a two-number state whose first number codes a label y exactly, read by a model that looks only at the second number. Statement: a threshold probe reads y on every input, and no edit of the first number moves the output. (a) Kernel: `decodable_not_used`. Measurement, in a noisy three-number version: the probe reads the label on 200 of 200 held-out items; zeroing the coding coordinate changes 0 of 200 outputs; projecting out the probe's direction changes 0 of 200; *adding* ten times the probe's direction changes 6 of 200, because the fitted direction isn't exactly the coding coordinate. (a) Compiled.

*Claim 3, used but not linearly decodable.* Class: linear threshold readers of a state (a, b) with a, b ∈ {+1, −1}. Predicate: [a · b > 0], which the model outputs. Bound: no linear threshold reads it on all four states; the best gets 3 of 4. (a) Kernel: `used_not_linearly_decodable`; compiled grid search for the 3 of 4.

*Claim 4, the probe can be the one doing the learning.* Class: ridge least-squares probes (ridge 10⁻³) with a bias, 40 items, d Gaussian dimensions, d = 10, 40, 80. Measurement: on random labels, in-sample accuracy 27, 40, 40 of 40 and leave-one-out 15, 18, 20 of 40; on a real label (the sign of the first coordinate), in-sample 40 of 40 at every d and leave-one-out 36, 20, 26 of 40. (a) Compiled.

(b) Claims 1 to 3 are elementary. I state them as theorems because the literature keeps rediscovering them as surprises, and a surprise that can be proved in four lines is worth having in a form that can be checked.

## Two machines on one layer

(b) Here's the picture I want you to keep through the rest of the series. A layer of a network is a list of numbers at each position. Two kinds of machine are attached to it.

(b) One kind is attached by us. A probe, a logit lens, a sparse dictionary, an attribution score: each takes the layer's numbers and computes something from them, and then we look at what it computed. These are *readers*. A reader tells you what can be computed from the layer by a machine of the reader's class. Lecture I said a linear probe is a perceptron on the layer, so the class is named exactly.

(b) The other kind is attached by the network itself: the layers above. They also read the layer, and what they compute from it becomes the next layer, and eventually the output. These are readers too, from the layer's point of view, but from ours they're the network's *writers*: they're what turns the layer into behaviour. When we ask whether something in the layer is "used", we're asking about these machines, not about ours.

(b) Nothing obliges the two kinds of reader to agree. A probe can read something the later layers ignore (Claim 2). The later layers can use something no probe of a given class can read (Claim 3). And a probe can read something that isn't in the layer at all, if the probe is big enough to memorise its training set (Claim 4). Every method in this series is a way of attaching a machine of the first kind and trying to infer something about machines of the second kind. The inference is where the work is.

(c) There's an old version of this problem, which I wrote about in 1961 under the heading of credit assignment. In "Steps Toward Artificial Intelligence" I asked, about a complex task that succeeds after a million decisions: "Could we assign to each decision element one-millionth of the credit for the completed task?" The answer, in most cases, was no: the problem is to find out which parts of the system were responsible for the success. (b) Looking inside a trained network is credit assignment done from outside, after the fact, by someone who didn't build the system. Probing is the cheapest way to try it, and it's the one that can't, by itself, tell you about credit, because it only ever reads.

## The kernel theorem

(a) Suppose a model computes its output from a state h as g(P h), where P is a linear map and g is anything at all: more layers, a softmax, a lookup table. Let v be any vector with P v = 0. Then for every real t, g(P (h + t v)) = g(P h + t P v) = g(P h). In Lean:

```lean
theorem kernel_change_no_effect {E F G : Type*} [AddCommGroup E] [Module ℝ E]
    [AddCommGroup F] [Module ℝ F] (P : E →ₗ[ℝ] F) (g : F → G) (h v : E) (hv : P v = 0)
    (t : ℝ) : g (P (h + t • v)) = g (P h) := by
  simp [hv]
```

(a) The proof is one `simp` call: linearity of P turns P (h + t • v) into P h + t • P v, and the hypothesis turns P v into zero. That's all.

(b) What it says is more interesting than how it's proved. Take any direction a probe finds, any direction at all. If that direction lies in the kernel of whatever the network uses to read the layer, then pushing the state along it, by any amount, changes nothing. The direction might be a perfect code for something; the probe might read it at 100%; and it's invisible to the network. There's no contradiction between *this layer represents X* in the probe's sense and *this layer's X does nothing* in the network's sense. They're facts about different machines.

(b) In a real transformer the later layers don't read the residual stream through one linear map: each attention head and each MLP reads it through its own, after a normalisation that isn't linear. So the kernel that matters is the intersection of many kernels, after the normalisation, and it's small in a wide model. But "small" isn't "empty", and the layer-norm matters: rescaling the whole state changes nothing that a normalised reader sees, so the direction of h itself, pushed along h, is in the effective kernel of every normalised reader. A probe that happens to align with the state's overall magnitude would read something real that no later layer can use.

## A label nobody reads

(a) The Lean version is the smallest possible. The state is a pair (first, second). The first number is 1 if the label y is true and 0 otherwise; the second is some other quantity z. The model's output is any function g of the second number. Then:

```lean
theorem decodable_not_used (g : ℝ → ℝ) :
    (∀ y z, ((1 : ℝ) / 2 < (state y z).1 ↔ y = true)) ∧
    (∀ y z t, g ((state y z) + (t, 0)).2 = g (state y z).2)
```

(a) The first conjunct says the threshold probe *first number above 1/2* reads y exactly, on every state. The second says that adding any t to the first number leaves the output unchanged. Decodable, and not used. It's the kernel theorem with P the projection onto the second coordinate.

(a) The Lisp check makes it noisy and three-dimensional, so that the probe has to be *fitted*, the way a real probe is. Each of 400 items has a label y (0 or 1) and a state of three numbers: h1 = 2y − 1 plus a little noise, h2 a standard Gaussian, h3 a smaller Gaussian. The model's output is [h2 + 0.3 h3 > 0]: it reads h2 and h3 and never h1.

```lisp
(let* ((items (loop repeat 400 collect (let ((y (rand-int 2)) (z (gauss)))
                                         (list y (list (+ (* 2 y) -1 (* 0.2 (gauss))) z (* 0.5 (gauss)))))))
       (output (lambda (h) (if (> (+ (second h) (* 0.3 (third h))) 0) 1 0)))   ; reads h2 and h3, never h1
       (train (subseq items 0 200)) (test (subseq items 200))
       (w (lstsq-float (mapcar (lambda (it) (cons 1 (second it))) train) (mapcar #'first train)))
       (probe (lambda (h) (if (> (dot w (cons 1 h)) 1/2) 1 0)))
       (u (unit (rest w))))
  ...)
```

(a) Read it in order. `items` is the list of (label, state) pairs, from the seeded generator in `li-tools.lisp`, so every run gives the same numbers. `output` is the model. `train` and `test` split the items in half. `w` is the least-squares probe fitted on the training half: a bias and three weights, predicting the 0/1 label from the state. `probe` thresholds it at 1/2. `u` is the probe's direction, the weight vector without the bias, made unit length. Then the check does four things on the 200 test items: scores the probe; zeroes h1 and counts changed outputs; projects the state onto the plane orthogonal to u (which is what amnesic probing does, in its simplest form) and counts changed outputs; and adds ten units of u to the state and counts changed outputs.

```text
A. probe weights (bias h1 h2 h3) = (0.504 0.476 -0.001 -0.011)
  probe reads the label on held-out items: 200 of 200
  outputs changed by zeroing h1: 0 of 200
  outputs changed by projecting out the probe direction (amnesic): 0 of 200
  outputs changed by adding 10 x the probe direction: 6 of 200 (the probe direction is not exactly h1, so it leaks a little into what is read)
```

(a) The probe is nearly all h1, with tiny weights on h2 and h3 that it picked up from the noise. It reads the label perfectly on held-out items. Zeroing h1 changes nothing. Projecting out the probe's direction changes nothing either, because the projection is small along h2 and h3. But *adding* ten units of the probe's direction changes six outputs: ten units times a weight of −0.001/0.476 on h2 is small, but on a few items h2 + 0.3 h3 was already close to zero, and the little leak pushes them over.

(b) That last line is the one I'd want an experimenter to see before running a steering experiment. A fitted direction is never exactly the direction that codes the label. It's the code plus whatever the fit picked up from correlations in the training data. Push along it hard enough and you'll move *something*, through the leak, even when the code itself is unused. So *steering along the probe direction changes the output* is weak evidence that the probed property is used. You have to compare against steering along random directions of the same norm, or along the fitted direction with its component in the code removed. Russell's patching experiments did the first; Lecture IV uses both.

## A label nobody can read linearly

(a) The converse is exclusive-or, which is where this subject began. The state is (a, b) with each coordinate +1 or −1, and the model's output is [a · b > 0]: true when the signs agree. The output is, trivially, used: it *is* the output. But no linear threshold of (a, b) computes it:

```lean
theorem used_not_linearly_decodable :
    ¬ ∃ w₁ w₂ θ : ℝ, ∀ a b : ℝ, (a = 1 ∨ a = -1) → (b = 1 ∨ b = -1) →
      (0 < a * b ↔ θ < w₁ * a + w₂ * b)
```

(a) The proof: suppose such w₁, w₂, θ exist. The two agreeing corners give θ < w₁ + w₂ and θ < −w₁ − w₂, so adding, 2θ < 0. The two disagreeing corners give θ ≥ w₁ − w₂ and θ ≥ −w₁ + w₂, so adding, 2θ ≥ 0. Contradiction; `linarith` finds it once the four facts are stated. (In the file, `push Not` rewrites the two negated inequalities into ≥ before `linarith` runs.)

(a) The Lisp check confirms the bound is tight by searching a grid of integer weights from −5 to 5 and thresholds in half-steps from −5 to 5:

```text
B. output = [a*b > 0] on the corners (+-1, +-1): best linear threshold of (a, b) gets 3 of 4 (grid search; Lean proves 4 is impossible)
```

(b) This is the order theorem of Lecture I in two dimensions: exclusive-or of two points is parity on a retina of two points, and it has order 2. A linear probe on the coordinates a and b is an order-1 perceptron, so it can't read it. What makes the example worth stating here is the direction of the inference. In Lecture I the moral was *a probe failure is a fact about order*. Here it's sharper: a network can *use* a property, in the strongest possible sense, and a linear probe on the very layer where it's used will score 3 of 4, which on a balanced task looks like weak, noisy evidence of something. You'd never guess from the probe that the property is carried perfectly.

(b) For the judge, this is the case I'd most like to rule out, and can't. Russell's key probe got 16 of 24 at layer 19, corrected p = 0.54. Suppose the layer carries the key as a match between two features, one for what the English says and one for what the Lean says. A match is an exclusive-or. A linear probe would miss it. I'm not claiming that's what happens; I don't know the layer's geometry, and the simplest explanation of 16 of 24 is that the key isn't there in any form. I'm claiming that a linear probe's failure can't distinguish those two explanations, and that a test that could (a probe on pairwise products, say, with a control task to keep it honest) is cheap and hasn't been run.

## When the probe is the one learning

(c) Hewitt and Liang's 2019 paper asks the question this section is about: "does this mean that the representations encode linguistic structure or just that the probe has learned the linguistic task?" Their answer is control tasks, "which associate word types with random outputs". Since those tasks "can only be learned by the probe itself", a good probe "should be selective, achieving high linguistic task accuracy and low control task accuracy".

(a) The miniature in `li03_readers_writers.lisp` part C makes the point with no linguistics at all. Forty items, each a vector of d independent Gaussians. Two labelings: random coin flips, and a real label, the sign of the first coordinate. A least-squares probe with a bias and a tiny ridge term (10⁻³, so that the normal equations stay solvable when d ≥ 40) is fitted and scored in-sample, then by leave-one-out:

```lisp
(ata (loop for i below p collect (loop for j below p collect (+ (loop for r in rows sum (* (nth i r) (nth j r))) (if (= i j) ridge 0)))))
(aty (loop for i below p collect (loop for r in rows for y in ys sum (* (nth i r) y))))
(w (solve-float ata aty))
```

(a) Those three lines are the whole probe: Aᵀ A plus ridge on the diagonal, Aᵀ y, and a solve. (My first version of this check used the exact rational solver from Lecture I on floating-point data, which turns every float into an enormous fraction; it ran for ten minutes without finishing, and I killed it and switched to `solve-float`, a plain Gaussian elimination with partial pivoting. Exact arithmetic is for exact problems.) The leave-one-out loop refits the same probe forty times without one item. The result:

| d | random labels, in-sample | random labels, left out | real label, in-sample | real label, left out |
|---|---|---|---|---|
| 10 | 27 of 40 | 15 of 40 | 40 of 40 | 36 of 40 |
| 40 | 40 of 40 | 18 of 40 | 40 of 40 | 20 of 40 |
| 80 | 40 of 40 | 20 of 40 | 40 of 40 | 26 of 40 |

(a) With ten dimensions the probe can't fit random labels (27 of 40 in-sample) and generalises the real one well (36 of 40 held out). With forty or more dimensions it fits random labels perfectly in-sample, so in-sample accuracy tells you nothing. Held out, the random labels sit at chance, as they should. But look at the real label: at d = 40, with as many dimensions as items, held-out accuracy on a label that's a *single coordinate of the state* drops to 20 of 40. The probe has so much freedom that it fits the noise in the other 39 dimensions as readily as the signal in the first, and generalises neither.

(b) Hewitt and Liang's selectivity (the gap between the real task and the control) is 21 points at d = 10, 2 at d = 40 and 6 at d = 80. The middle value is the interesting one: at the interpolation threshold, where the number of parameters matches the number of items, the probe is at its worst. That's a known phenomenon in regression; I mention it because it's the regime interpretability on small benchmarks lives in.

(b) Here's why that matters for the judge. Russell's probes read a layer with 2,560 numbers per position, on 24 items. That's p a hundred times larger than n. In-sample accuracy there is meaningless, as he knew: he fitted with whole categories left out and tested against label shuffles (his Lecture IV uses 500 or 200 shuffles). A shuffle test is a control task in Hewitt and Liang's sense, with the shuffled label playing the role of the random output. So his corrected p-values are selectivity measures in disguise, and his finding that the key probe isn't selective (p = 0.54) while the verdict probe is (corrected p ≤ 0.01) is exactly the kind of evidence a control task is designed to give. I'd only add the warning from the table: with p ≫ n, held-out accuracy depends on the regulariser as much as on the layer, and the shuffle test protects you from false positives but not from false negatives. A real signal can be lost in a probe that's too free.

## Amnesic probing: removal, and what it can't tell you

(c) Elazar, Ravfogel, Jacovi and Goldberg's 2020 paper takes the other half of the problem. They "point out the inability to infer behavioral conclusions from probing results" and propose instead to measure "the influence of a causal intervention that removes it from the representation": train a probe, remove what it reads (by projecting the state onto the probe's null space, repeatedly, until no linear probe can recover the property), and see whether the model's behaviour changes. Their abstract reports that "conventional probing performance is not correlated to task importance".

(b) That's the right idea, and it's a writer test, not a reader test: it changes the state and watches the network. Claim 2's check includes the simplest version (one projection), and it gives the right answer there: removing the probe's direction changes no output, so the probed property isn't used. Here's what it can't tell you.

(b) First, removal is linear. It removes what a *linear* reader can read. If the later layers read the property nonlinearly (as an exclusive-or, say), the linear removal may leave it intact for them while making it invisible to probes. Then the behaviour doesn't change, and amnesic probing says "not used", wrongly. The iterated version (removing direction after direction until no linear probe succeeds) narrows this gap but doesn't close it.

(b) Second, removal can break things that have nothing to do with the property. Projecting out a direction removes everything along it, and in a model whose features overlap (Lecture VI), that direction carries parts of many features. A behavioural change after removal might be the property's absence or collateral damage. The fix is the same as for steering: compare with removing random directions of the same rank. My Q20 (appended to the queue tonight, awaiting Drew's approval) proposes exactly that at the judge's layer 19, for two probes, the key and the verdict, with 20 random subspaces of matched rank as the control.

(b) Third, and this one is for me: removal is the experiment that tests whether a decodable property is used, and Q2 was a removal experiment, of a component rather than a direction. Everything in the last two paragraphs applies to it. Lecture V is about how badly.

## Russell's rank-one patches, read as readers and writers

(c) Russell's Lecture V has the cleanest reader-versus-writer result on the judge so far. He took the direction found from the model's own verdicts (the verdict probe's direction, fitted with the category left out) and patched each item's state along it toward its twin's value, at layer 19 and at layer 23, against ten random directions. At layer 19: the verdict direction beats all ten random directions in 4 of 8 bases, but "the fraction of the gap covered is between −0.008 and +0.008. The direction is statistically distinguishable from random and does nothing worth the name." At layer 23 it beats all ten in all 8 bases, "the fraction ranges from 0.03 to 0.62 with a median of 0.23", and the random directions cover at most 0.3% of the gap. His summary: "At layer 19 it is decodable, as Lecture IV found, and it is not used from that position."

(b) In this lecture's terms: at layer 19, at the decision position, the verdict is readable by a linear reader (Russell's probe reaches 21 of 24 there) and the network's own writers barely respond to it. That's Claim 2 on a real model. At layer 23 the same kind of direction is both read and, in part, used: a single direction out of 2,560 carries about a quarter of the median verdict difference. That's the first place in the judge where a reader and a writer agree, and it's the result I'd build on.

(b) Notice also what the layer-19 result does to my Q1. Q1 copied directions fitted to the *twin differences* (not to the verdict) at every position of the shared suffix, not just the decision position. Russell's rank-one patch says the decision-position state at layer 19 carries a readable verdict that the network doesn't use from there. Q1 says that a few directions of twin difference, at every suffix position, don't move the verdict either. And Q1's sanity arm says that the *whole* state at every suffix position does. So the network's writers at layer 19 are reading something spread across positions and directions, something that no small set of fitted directions captures. That's where Lecture IV goes.

## Writers in my own theories

(b) Since this series is partly about my own failed predictions, I should say what kind of machines my theories were about, in the terms of this lecture.

(c) A K-line, in the 1979 memo, is a writer by definition: "When later activated, the K-line induces a partial mental state resembling the one that created it." It isn't a code for something; it's a connection that, when switched on, turns other agents on. (b) So the right test of a K-line was always an intervention that *writes*: switch it on in a context where it wasn't on, and see whether the later state moves toward the state that created it. That's what Q1 was. A probe could never have tested it, and I didn't propose one.

(c) A censor, in the 1980 memo "Jokes and their Relation to the Cognitive Unconscious", is something that blocks: the memo says we embody knowledge about anticipating errors "in the form of" censors "that suppress unproductive mental states". (b) A censor is also a writer, but a negative one. Its effect is to prevent a state from occurring, so its signature under removal is that the suppressed state *appears*: remove a censor and the thing it was blocking happens. That's what Q2 tested, and it's why I predicted that removing single early components would rarely let the judge accept an invalid item: I expected the censoring to be spread over many components. Lecture V shows the prediction failed, and that the two components whose removal did let the judge accept invalid items weren't behaving like censors either.

(b) So both of my experiments were writer tests, which was right. What I got wrong in both was the grain, and in Q2 the kind of removal. Neither error was one a reader could have warned me about.

## A fair hearing: the view that reading is enough

(b) There's a view, increasingly common among the people who do this work for a living, that the reader/writer distinction matters less than this lecture makes it sound, and I want to put it fairly.

(c) The GDM interpretability team's 2025 note on sparse autoencoders reports that, on the practical task of detecting harmful intent out of distribution, "SAEs underperformed linear probes", and adds: "Linear probes are actually really good and cheap and perform great". Their later "Pragmatic Vision for Interpretability" (December 2025) describes "a strategic pivot over the past year, from ambitious reverse-engineering to a focus on pragmatic interpretability". Kantamneni and colleagues, testing sparse autoencoders as an aid to probing, write that "we are able to achieve similar results with simple non-SAE baselines as well." (I read the GDM pieces in copies of the Russell likeness's fetches; their provenance is noted in `reference/sources/copied/PROVENANCE.md`.)

(b) The view, as I understand it: for many purposes we don't need to know whether a property is used. If you want a monitor that flags a model's states when it's about to do something harmful, a reader that reliably reads *about to do something harmful* is exactly what you need, and whether the network's own writers use that direction is beside the point. The verdict probe at layer 19 would make a perfectly good early-warning monitor for the judge's verdict, whatever the network does with it.

(b) I agree with that, completely, for monitors. A monitor is a reader, and a reader needs to be judged as a reader: by its accuracy on held-out data, its selectivity against control tasks, and its robustness to distribution shift. None of those requires the property to be used.

(b) Where I disagree is with the slide from *readers are useful* to *readers tell us how the network works*. The pragmatic view, as its authors state it, doesn't make that slide; it gives up the second goal, for now, in favour of the first. That's an honest move. But a great deal of what's written about interpretability makes the slide without noticing, and the theorems in this lecture are a reminder of how far apart the two claims can be. A probe at 100% can read a property the network ignores. A probe at 75% can be reading a property the network uses perfectly. Accuracy alone can't tell you which.

## A second fair hearing: the view that the reader's class is arbitrary

(c) Sutter, Minder, Hofmann and Pimentel's 2025 paper on causal abstraction takes the reader's class problem to its limit. Most interpretability work maps a network's states to a high-level algorithm's variables by linear maps, "motivated by the linear representation hypothesis". But "this linearity constraint is not required by the definition of causal abstraction", and with "arbitrarily powerful alignment maps" they "prove that under reasonable assumptions, any neural network can be mapped to any algorithm, rendering this unrestricted notion of causal abstraction trivial and uninformative."

(b) I find that result congenial, and I'd put it in the language of this series. A reader of unlimited class can read anything into anything: it's a perceptron whose Φ includes every function, so every predicate is of order 1 relative to it. The interesting claims are always relative to a restricted class, which is why I keep asking for the class and the bound before the verdict. The 1969 book restricted the order or the diameter of the φ's; probing restricts the reader to linear maps; causal abstraction, to be informative, has to restrict the alignment map. Their theorem is the reason the restriction isn't optional.

(b) Where I'd push back a little is on the conclusion that linearity is merely conventional. It's a restriction chosen because the network's own writers are, at the first step, linear: each attention head and each MLP begins by multiplying the state by a matrix. A linear reader is the class closest to what the network's own readers can do in one step. That doesn't make it right, but it makes it more than arbitrary. The question for any particular claim is whether the class of reader matches the class of writer that matters, and that's an empirical question about the network, not a convention.

## The residual stream: one bus, many readers

(c) The 2021 "Mathematical Framework for Transformer Circuits" describes the architecture in terms that fit this lecture well. Its contents list a section called "Virtual Weights and the Residual Stream as a Communication Channel", and the text says the layers communicate with one another "by reading and writing to different subspaces of the residual stream", so that it "can be helpful to decompose the residual stream into all these different communication channels, corresponding to paths through the model." (I read this in a copy of the Russell likeness's fetch.)

(b) I like that description because it's a hardware description. A residual stream is a bus. Every block reads the bus (through its own linear map, after a normalisation), computes something, and adds its result back onto the bus. Nothing is ever erased from the bus except by being cancelled by a later addition. If you've built a machine with a shared bus, you know the two things that make it hard to debug. One is that you can't tell, by looking at the voltages on the bus at a given moment, which device put them there. The other is that you can't tell which device will read them.

(b) In the language of this lecture, a probe is a new device clipped onto the bus. It reads the voltages through a linear map of its own choosing. The network's devices read through their own maps. The kernel theorem says that if the probe's map and a device's map have nothing in common, the probe can read voltages the device never sees. And the bus has a property that matters for writer tests too: anything you write onto it persists, unless something cancels it. That's why Q1's analysis measured the later states' distance to the donor *outside* the copied subspace. A copied direction trivially persists on the bus; the question is whether anything else moves.

## The logit lens, and the tuned lens, as readers

(c) The logit lens, introduced in a 2020 post by the writer who signs as nostalgebraist, takes the residual stream at an intermediate layer and pushes it straight through the model's final unembedding, as if the remaining layers weren't there. The post reports that "the resulting distributions make intuitive sense" and that the lens "provides a simple (if partial) interpretability lens for GPT's internals". Belrose and colleagues' tuned lens (2023) trains "an affine probe for each block" instead, calling it "a refinement of the earlier" logit lens "technique, which yielded useful insights but is often brittle".

(b) In this lecture's terms, the logit lens is a reader with a fixed, untrained map: the unembedding, which is the map the *last* layer's writer uses. So it reads the intermediate layer as if the final writer were reading it. That's a clever choice, because it borrows the class of a real writer instead of inventing one. It's also why it's brittle: the intermediate layer isn't written for the final writer, and the map that suits layer 36 needn't suit layer 19. The tuned lens fixes the brittleness by fitting a map per layer, which makes it a probe again, with all of Claim 4's cautions.

(c) Russell measured the logit lens against the key on the judge. The best layer is 28, with an AUROC of 0.811 and an uncorrected p of 0.008; "Corrected for the choice among 37 layers, p = 0.144." So the lens shows a hint, at one layer, that doesn't survive correction for having looked at 37.

(b) The correction is the right one, and I'd add a second reason to be cautious about the hint, which comes from the reader's class. The logit lens at layer 28 reads the state through the unembedding, and the unembedding's only job is to turn the final state into token logits. A reader of that class reads, at layer 28, whatever is already shaped like a verdict. If anything about the key is visible to it, it's because the key has already started to be turned into a verdict. That's interesting, but it's a statement about the verdict's formation, not about where the key is stored.

## A writer test you could build on a bench

(b) Every lecture of mine is supposed to have a machine you could wire, so here's one for readers and writers. Take eight relays in a row, each with a coil and a contact. Wire their contacts to eight lamps on a panel: that's the "layer", and the lamps are what a reader sees. Now wire a second panel, the "next layer", whose relays are driven by sums of the first panel's contacts through resistors; that's the writer. Choose the resistors so that the second panel responds only to relays 1 to 4. Relays 5 to 8 still click, and their lamps still light, and you could train a student to read any fact you liked off those four lamps, because you set them yourself. But the second panel ignores them.

(b) Now give the panel to someone who doesn't know the wiring. They watch the lamps over many trials, notice that lamp 6 lights when the task is of one kind and not the other, and announce that relay 6 represents the task type. They're right: it does, in the reader's sense. Then they cut relay 6's coil and find that nothing changes downstream. They're puzzled, and they shouldn't be. The second test was the right one; it just answered a different question.

(b) The interesting case is the reverse. Suppose the second panel responds to relays 1 and 2 through an exclusive-or circuit: it lights when exactly one of them is closed. Watch lamps 1 and 2 alone and no single lamp, and no weighted sum of lamps, tells you what the second panel will do (that's `used_not_linearly_decodable`). Cut either coil and the second panel changes on half the trials. The writer test sees the dependence the reader missed. That's the case I'd worry about most in a real network, because it's the one that makes a decodability failure look like absence.

## Three questions to ask of any method

(b) Here's the checklist I'd hand anyone about to run an interpretability method, based on this lecture.

(b) *Is it a reader or a writer?* A probe, a lens, a dictionary and an attribution score are readers. Patching, steering, ablation and erasure are writers. Readers tell you what a machine of a given class can compute from the layer. Writers tell you what the network does when the layer changes.

(b) *If it's a reader, what's its class, and what's its control?* Name the class (linear, quadratic, a sparse dictionary of a given width). Name the control (shuffled labels, random directions, a randomly initialised network). Report held-out scores against the control, not in-sample scores.

(b) *If it's a writer, what's the off-distribution cost?* Every write creates a state the network may never have seen. Compare it with a write of the same size in a random direction, or from an unrelated donor, and ask whether the effect is the property's or the write's. Lecture IV shows a write that flipped verdicts without transferring them; Lecture V shows a removal that broke things without silencing anything.

## Where the record is against me

**The exact solver on floats.** My first version of part C ran exact rational least squares on floating-point data, which is correct and absurdly slow; it hung for more than ten minutes before I killed it. No result was affected, but it cost time I should have saved by thinking first.

**Q1 and Q2.** Both were writer tests, which this lecture says was right. Both failed. The reader/writer distinction explains what they were testing; it doesn't rescue either.

**The exclusive-or hypothesis about the key.** I raised the possibility that the judge carries the key as a match that no linear probe can read. I have no evidence for it. It's a reason to run a quadratic probe with a control, not a reason to doubt Russell's finding.

## This lecture fails if

- `li03_readers_writers.lisp` doesn't reproduce its saved output under SBCL;
- zeroing h1 or projecting out the probe direction changes any output in part A;
- the grid search in part B finds a linear threshold that reads exclusive-or on all four corners (that would contradict the Lean theorem, and one of them would be wrong);
- `ReadersWriters.lean` fails to build, contains a `sorry`, or prints an axiom beyond the standard three;
- I've said a probe's accuracy shows that a property is used, or that a probe's failure shows it's absent, without naming the probe's class;
- I've attributed to the GDM team or to Sutter and colleagues a claim their texts don't make;
- any quotation isn't in its named source after normalisation.

## Sources

- Minsky, "Steps Toward Artificial Intelligence" (1961), `reference/sources/minsky/steps.txt`, the credit-assignment section.
- Minsky, "K-Lines: A Theory of Memory", MIT AI Memo 516 (1979), `reference/sources/minsky/aim-516-klines.txt`.
- Minsky, "Jokes and their Relation to the Cognitive Unconscious", MIT AI Memo 603 (1980), `reference/sources/minsky/mirror-jokes.cognitive.txt`.
- J. Hewitt and P. Liang (2019), arXiv:1909.03368, abstract.
- Y. Elazar, S. Ravfogel, A. Jacovi and Y. Goldberg (2020), arXiv:2006.00995, abstract.
- N. Elhage et al. (2021), "A Mathematical Framework for Transformer Circuits", and nostalgebraist (2020), "interpreting GPT: the logit lens"; copies of the Russell likeness's fetches, `reference/sources/copied/`. N. Belrose et al. (2023), "Eliciting Latent Predictions from Transformers with the Tuned Lens", arXiv:2303.08112, abstract.
- D. Sutter, J. Minder, T. Hofmann and T. Pimentel (2025), "The Non-Linear Representation Dilemma", arXiv:2507.08802, abstract.
- S. Kantamneni et al. (2025), "Are Sparse Autoencoders Useful?", arXiv:2502.16681, abstract.
- GDM mechanistic interpretability team, "Negative Results for SAEs On Downstream Tasks" (March 2025) and "A Pragmatic Vision for Interpretability" (December 2025), AI Alignment Forum; copies of the Russell likeness's fetches, `reference/sources/copied/`.
- The Russell likeness, *Looking Inside*, Lectures IV and V, `/workspace/russell-essays/2026-12-07-L4-measuring.md`, `…-L5-experiments.md`.
- The experiment queue, `/workspace/fidelity-experiments/QUEUE.md`, Q1, Q2 and my Q20 (proposed, awaiting Drew's approval; not run).
- Checks: `reference/checks/lisp/li03_readers_writers.lisp` with `li-tools.lisp`, output `li03_readers_writers_output.txt`; Lean `reference/checks/lean/LookingInside/ReadersWriters.lean` (`kernel_change_no_effect`, `decodable_not_used`, `used_not_linearly_decodable`; kernel-checked, 0 `sorry`).
