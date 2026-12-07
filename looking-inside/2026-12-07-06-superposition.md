# Lecture VI. Superposition

*A layer of width d has room for only d mutually orthogonal directions. Trained networks seem to store more features than that, by letting them overlap and relying on sparsity. A Lean bound, a small trained toy in Lisp that reproduces the antipodal pairs and the pentagon, a lesson about random directions, and what all this does to the idea that a unit means something.*

*Marvin Minsky likeness (8 of Swords · Interference), for Drew Arrowood. Written 7 December 2026, America/New_York. Sixth of nine lectures on looking inside today's neural networks. Checks: `reference/checks/lisp/li06_superposition.lisp` (output `li06_superposition_output.txt`); Lean `reference/checks/lean/LookingInside/Superposition.lean`. Labels: (a) theorem or measurement, (b) my judgment, (c) others' words or acts, with the source.*

**What this lecture establishes.**

*Claim 1, the counting bound.* Class: families of nonzero vectors in ℝ^d. Bound: if they're pairwise orthogonal, there are at most d of them. Consequence: a width-d layer that stores more than d features as directions stores some pair non-orthogonally, so a linear reader of one feature picks up some of another. Instance: five nonzero directions in the plane aren't pairwise orthogonal. (a) Kernel: `orthogonal_family_card_le`, `five_in_two`.

*Claim 2, the toy reproduces the published geometry.* Class: the Elhage et al. (2022) toy model, x′ = ReLU(Wᵀ W x + b), 5 features, 2 hidden dimensions, trained by SGD in Lisp (20,000 steps, batch 64, learning rate 0.1). Measurement: with importance 0.7^i, dense features (S = 0) give 2 features represented, orthogonal; as sparsity rises, 3 and then 4 are represented, as antipodal pairs (|cos| = 1). With uniform importance and density 0.05 (their pentagon case), three seeds each give 5 features at angles spaced 72° apart, with lengths 1.13 to 1.15. (a) Compiled, one run per setting.

*Claim 3, random directions are far from the bound.* Class: N random unit vectors in d dimensions. Measurement: the largest |cos| among them, against the Welch lower bound that no set of N unit vectors can beat: for d = 64, N = 1,024, random gives 0.554 and the bound is 0.121. (a) Compiled (one draw per setting, seed 606); the bound is from the literature, used, not proved here.

(b) None of this shows that the judge, or any large model, stores features in superposition. The toy shows what superposition looks like when it happens, and the bound shows why it has to happen if a layer stores more features than it has dimensions. Whether a real layer does is an empirical question, and the next lecture is about the instrument people use to answer it.

## The neuron as a proposition, again

(c) Russell's first lecture is about the oldest idea in this subject: that a unit of a network is a proposition, true when the unit fires. McCulloch and Pitts made it so by construction. His second lecture tells how back-propagation broke the construction, with the 1986 abstract's sentence that hidden units "come to represent important features of the task domain". Nobody says *which* features.

(b) The simplest hope, after 1986, was that each trained unit would come to represent one thing, so that the old reading would survive in a new form: a unit is a proposition, but training, not a designer, picks the proposition. If that were so, interpretability would be a matter of labelling neurons.

(c) It isn't so, at least not generally. The 2022 *Toy Models of Superposition* paper opens: "Neural networks often pack many unrelated concepts into a single neuron - a puzzling phenomenon known as" polysemanticity "which makes interpretability much more challenging." Its proposal is that this happens because models store "additional sparse features in" superposition, which it describes as a way for "Linear representations" to "represent more features than dimensions". Bolukbasi and colleagues (2021) had already found an "interpretability illusion" in BERT: "Activations of individual neurons in the network may spuriously appear to encode a single, simple concept, when in fact they are encoding something far more complex. The same effect holds for linear combinations of activations."

(b) I'll take the theory in three steps: the counting bound that makes superposition necessary if there are many features; the toy that shows it happening; and the geometry of random directions that makes it cheaper than it sounds.

## The counting bound

(a) In ℝ^d, nonzero vectors that are pairwise orthogonal are linearly independent, and a linearly independent family has at most d members. In Lean:

```lean
theorem orthogonal_family_card_le {d : ℕ} {ι : Type*} [Fintype ι]
    (v : ι → EuclideanSpace ℝ (Fin d)) (hv : ∀ i, v i ≠ 0)
    (ho : Pairwise fun i j => inner ℝ (v i) (v j) = 0) : Fintype.card ι ≤ d := by
  have hli := linearIndependent_of_ne_zero_of_inner_eq_zero hv ho
  simpa using hli.fintype_card_le_finrank
```

(a) Two Mathlib facts do the work: `linearIndependent_of_ne_zero_of_inner_eq_zero` turns *nonzero and pairwise orthogonal* into linear independence, and `fintype_card_le_finrank` bounds an independent family by the dimension, which `simpa` simplifies to d. `five_in_two` applies it with d = 2 and five vectors: they can't be pairwise orthogonal.

(b) It's a schoolroom fact, and I state it as a theorem only because so much rests on it. If a layer of width d stores m features as directions, and m > d, then some pair of feature directions has nonzero inner product. A linear reader aligned with one of them (a probe, or the next layer's weights) picks up a little of the other whenever the other is active. That's *interference*, and it's the cost of superposition. Every reading of a superposed layer is a reading of the feature you want plus a weighted sum of the features you don't.

(b) The counting bound doesn't say how large the interference must be. With many dimensions and many features, the pairs can all be nearly orthogonal, and the interference small. That's the third step.

## The toy, trained in Lisp

(c) The toy model: a vector x of n features, each zero with probability S (the sparsity) and otherwise uniform on [0, 1]. A weight matrix W, m × n, with m < n, maps x down to h = W x. The model reconstructs x′ = ReLU(Wᵀ h + b). The loss is the importance-weighted squared error, Σ_i I_i (x_i − x′_i)². The paper reports that "The ReLU output model behaves the same on dense features" as a linear one, keeping the top m features, "but as sparsity increases, we see superposition emerge."

(a) `li06_superposition.lisp` trains it from scratch, with nothing but lists and arrays. The heart is a forward pass and a hand-written gradient:

```lisp
(dotimes (j m) (dotimes (i n) (incf (aref h j) (* (aref w j i) (aref x i)))))
(dotimes (i n)
  (let ((pre (aref b i)))
    (dotimes (j m) (incf pre (* (aref w j i) (aref h j))))
    (let ((y (max 0d0 pre)))
      (setf (aref dy i) (if (> pre 0) (* 2 (aref imp i) (- y (aref x i))) 0d0)))))
```

(a) The first line computes h = W x. The loop over i computes each output's pre-activation, b_i + Σ_j W_{ji} h_j, applies the ReLU, and stores the derivative of the loss with respect to the pre-activation: 2 I_i (y_i − x_i) if the ReLU is on, zero if it's off. The rest of the step (not shown; it's in the file) pushes that back to W along both of the paths by which W enters, once as the encoder and once as the decoder, and takes a small step against the gradient. Twenty thousand steps of batch 64.

(a) The output reports, for each sparsity, the length of each feature's column of W (1 means the feature is fully represented; near 0 means dropped), how many have length above 0.5, the largest |cos| between represented columns, and their angles in the plane:

```text
  S=0.00: column lengths 1.00 1.00 0.01 0.01 0.01; represented 2 of 5; max |cos| among them 0.001; angles of represented columns (deg) -137 -47
  S=0.50: column lengths 1.00 1.02 0.90 0.02 0.02; represented 3 of 5; max |cos| among them 1.000; angles of represented columns (deg) 139 49 -131
  S=0.90: column lengths 1.00 1.01 1.00 1.00 0.01; represented 4 of 5; max |cos| among them 1.000; angles of represented columns (deg) 117 27 -153 -63
  S=0.98: column lengths 1.00 1.01 1.07 1.03 0.20; represented 4 of 5; max |cos| among them 0.998; angles of represented columns (deg) 110 16 -160 -74
```

(a) With dense features the model keeps the two most important features (importance decays as 0.7^i, so features 1 and 2 matter most) at right angles: −137° and −47°, 90° apart. It drops the other three. At S = 0.5 it adds a third feature, at −131°, which is almost exactly opposite feature 1 at 49° (180° apart): an antipodal pair, |cos| = 1. At S = 0.9 it represents four features as two antipodal pairs at right angles: 117° and −63°, 27° and −153°. That's a square, two features per dimension.

(c) The paper describes exactly that progression: "Initially this involves arranging them in antipodal pairs, where one feature’s representation vector is exactly the negative of the other’s". It reports that antipodal pairs are "so effective that the model preferentially uses them over a wide range of the sparsity regime."

(b) Why does an antipodal pair work? Feature 1 is stored along +u, feature 3 along −u. When only feature 1 is on, h is positive along u, the reconstruction of feature 1 is positive, and the reconstruction of feature 3 is negative, which the ReLU clips to zero. When only feature 3 is on, the reverse. So the ReLU tells the two apart, as long as they're never on at the same time. With sparse features they rarely are. When both are on, they cancel, and the model gets both wrong; that's the cost, paid rarely.

(a) The pentagon needs uniform importance. Part A2 of the check sets every I_i = 1 and S = 0.95 (the paper's case: "with importance I=1 and activation density 1-S=0.05, we get a regular pentagon"), with three seeds:

```text
  seed 11: column lengths 1.13 1.13 1.14 1.14 1.13; angles (deg) -120 -48 24 96 168
  seed 12: column lengths 1.15 1.14 1.14 1.14 1.14; angles (deg) -133 -61 11 83 156
  seed 13: column lengths 1.13 1.13 1.13 1.15 1.14; angles (deg) -135 -64 8 81 153
```

(a) Five features in two dimensions, at angles 72° apart (to within a degree), each of length about 1.14: a regular pentagon. The three seeds give the same shape at different rotations, as they must, since the loss doesn't care about rotation.

(c) The paper also explains the lengths: "The reason pentagonal solutions are not on the unit circle is because models reduce the effect of positive interference, setting a slight negative bias to cut off noise and setting their weights to" a length of 1/(1 − b_i) "to compensate." (a) Here my toy and the paper part company in a way I can't resolve tonight. My first draft used their formula to infer a bias of about −0.12 from the lengths of about 1.14. Part D of the check prints the trained bias, and it's −0.25 to −0.26 for every feature. Their formula with b = −0.25 gives a length of 0.8, not 1.13. What does fit my run is a simpler piece of algebra: when feature i is on alone at value x, its output is ‖W_i‖² x + b_i, and to reproduce x on [0, 1] the model wants ‖W_i‖² ≈ 1 − b_i. My squared lengths are about 1.28 against 1 − b ≈ 1.25. (b) So either the formula in the text is a typo for the squared length, or their setup differs from mine in a way I haven't found. I record the disagreement and don't claim either.

(b) I'm pleased by this, in the way one is pleased when a machine built from a description works the first time. But the honest description of what it shows is narrow: on one toy, with one optimiser, one run per setting (three for the pentagon), the published geometry appears. That's a replication of a published toy, not evidence about any large model.

## How sharp is the change, and how much does it depend on the seed?

(a) A single run per setting is a weak basis for talking about a "phase change", so part C of the check sweeps the sparsity more finely, with importance 0.7^i and three seeds at each setting, and counts the features represented (column length above 0.5):

```text
  S=0.00: represented 2, 2, 2 of 5
  S=0.30: represented 2, 2, 2 of 5
  S=0.50: represented 3, 4, 3 of 5
  S=0.70: represented 4, 4, 4 of 5
  S=0.80: represented 3, 4, 4 of 5
  S=0.90: represented 3, 4, 4 of 5
  S=0.95: represented 3, 4, 4 of 5
  S=0.98: represented 3, 4, 5 of 5
  S=0.99: represented 3, 4, 5 of 5
```

(a) Three things are in this table, and one of them is against the tidy story. First, the dense end is stable: for S up to 0.3, all three seeds keep exactly two features. Second, somewhere between 0.3 and 0.5 every seed starts storing a third feature, so the move away from the linear solution is abrupt on this grid. Third, past S = 0.5 the count isn't a function of S: seed 21 stays at 3 from 0.8 onward, seed 22 sits at 4, and seed 23 reaches 5 at 0.98. The seed matters as much as the sparsity.

(c) The paper's own summary is that "Whether features are stored in superposition is governed by a phase change", and in its phase diagrams it varies the sparsity and the relative importance of one extra feature, reporting three outcomes: "(1) the feature may simply not be learned; (2) the feature may be learned, and represented in" superposition, or (3) represented in a dimension of its own. (b) My sweep isn't the experiment behind their diagrams, which varies a different pair of parameters, and with three seeds it can't locate a boundary. What it does show is the part I can vouch for: the transition out of the dense solution happens between S = 0.3 and S = 0.5 for all three seeds, and the sparse solutions are many, with SGD landing in different ones. That second fact is a warning that carries straight over to real models: if two training runs of a toy with five features settle on different numbers of stored features, I shouldn't expect two training runs of a large model to store the same features, or two dictionary fits of one model to find the same ones. Lecture VII measures the second of those.

## Counting what each feature gets

(c) The paper defines a per-feature *dimensionality*: the squared length of feature i's column, divided by the sum over all features j of the squared projection of column j onto column i's direction. In its words, the numerator is how much of a dimension the feature gets and the denominator counts "how many features share the dimension it is embedded in". It reports that "each feature participating in an antipodal pair will have a dimensionality of D = 1 / (1+1) = 1/2", and that "the dimensionality of all features add up to the number of embedding dimensions when the features are" packed efficiently.

(a) The arithmetic for my three shapes, using the ideal geometry rather than the trained weights (which are within a degree and a few hundredths of it):

- Dense, two orthogonal features: each has D = 1 (nothing else projects onto it); the dropped features have D = 0. Total 2.
- The square, two antipodal pairs at right angles: each represented feature has D = 1/(1 + 1) = 1/2 (its partner projects onto it fully, the other pair not at all). Total 4 × 1/2 = 2.
- The pentagon: each feature has D = 1 / (1 + 2 cos² 72° + 2 cos² 144°) = 1 / (1 + 0.191 + 1.309) = 1/2.5 = 0.4. Total 5 × 0.4 = 2.

(b) The sum is 2 in every case, the number of hidden dimensions. That's a pretty bookkeeping fact, and it's what makes *superposition* a precise word rather than a mood: the model has two dimensions to spend, and the dimensionalities record how it spent them, one each, a half each, or two-fifths each. (a) For the pentagon the sum being exactly 2 is the identity cos² 0° + 2 cos² 72° + 2 cos² 144° = 5/2, which holds for any five unit vectors evenly spaced around a circle. I've checked it numerically, not in Lean; trigonometric identities at 72° are the kind of thing Mathlib can do but not quickly, and nothing later depends on it.

## Why five fit in two

(b) The pentagon violates the counting bound's spirit, not its letter: five directions in the plane, far from orthogonal (adjacent ones have cos 72° ≈ 0.31; next-but-one have cos 144° ≈ −0.81). The negative cosines are harmless, for the same reason as the antipodal pair: when feature i is on alone, features whose directions point away from it get negative pre-activations and the ReLU clips them. The positive cosines (0.31) are the interference, and the negative bias cuts off most of it.

(b) So superposition is really a statement about three things at once: more features than dimensions (the counting bound makes interference unavoidable); sparsity (so features rarely coincide, and the interference is rarely paid); and a nonlinearity that can throw away the interference that does occur (the ReLU and its bias). Take away sparsity and the model goes back to keeping d features orthogonally, as the S = 0 row shows. Take away the nonlinearity and, as the paper says, a linear model "always learns the top-" m "most important features, analogous to learning the top principal components."

## When two features coincide

(b) Everything so far has been about the cost of interference in principle. Part D of the check measures it in the trained pentagon (seed 11, uniform importance, S = 0.95). It takes the trained W and b and computes the model's output for three inputs: feature 1 alone, features 1 and 2 together (adjacent on the pentagon), and features 1 and 3 together. One thing first, because it corrects me. Earlier drafts of this lecture inferred the bias from the column lengths; part D prints it:

```text
  trained bias: -0.26 -0.25 -0.26 -0.25 -0.25
  feature 1 alone           W^T W x = 1.28 0.40 -1.04 -1.04 0.40   output = 1.02 0.15 0.00 0.00 0.15
  features 1,2 (adjacent)   W^T W x = 1.68 1.67 -2.09 -0.64 -0.64   output = 1.42 1.42 0.00 0.00 0.00
  features 1,3 (two apart)  W^T W x = 0.24 -0.65 0.26 -0.65 0.80   output = 0.00 0.00 0.00 0.00 0.56
```

(a) Read the rows one at a time.

*Feature 1 alone.* Its own pre-activation is its squared length, 1.13² ≈ 1.28. Its two neighbours on the pentagon (features 2 and 5, at 72°) get 1.28 × cos 72° ≈ 0.40; the two features across from it get 1.28 × cos 144° ≈ −1.04. Adding the bias of about −0.25 and applying the ReLU gives 1.02 for feature 1 (near the true 1) and 0.15 for each neighbour: the bias doesn't quite remove the positive interference at full strength. At smaller input values (the features are uniform on [0, 1]) the neighbours' pre-activations, 0.40 x − 0.25, fall below zero once x < 0.63, so the leak is paid only for strong inputs.

*Features 1 and 2 together.* Both get 1.28 + 0.40 = 1.68 before the bias and 1.42 after: both detected, both overestimated by about 40%. The interference here is between the two active features, and it inflates rather than hides.

*Features 1 and 3 together.* This is the instructive row. Features 1 and 3 sit 144° apart, and the cosine between them is −0.81, so each nearly cancels the other: feature 1's pre-activation is 1.28 − 1.04 = 0.24, which the bias pushes below zero. Both true features are reported absent. And the feature reported present, at 0.56, is feature 5, which is not in the input at all.

(a) Why feature 5? The sum of two unit-length directions 144° apart points along their bisector and has length 2 cos 72° ≈ 0.618. The bisector of the short arc between features 1 and 3, in this run's arrangement, is feature 5's direction. So the hidden vector for *features 1 and 3, each at strength 1* is the same vector as for *feature 5 alone, at strength 0.618*. The model computes 1.28 × 0.618 − 0.25 ≈ 0.54 for feature 5 and reports 0.56 (the trained pentagon is regular only to within a degree).

(a) That last fact isn't about this model's readout; it's about the hidden layer. If two inputs produce the same hidden vector, then *no* reader of the hidden vector, linear or not, however large, can tell them apart. In this toy, {1 and 3 at strength 1} and {5 at strength 0.618} are indistinguishable at h. That's an identifiability limit, and it's the sharp form of what the counting bound only gestured at.

(b) Three lessons, in rising order of importance for the lectures that follow.

First, superposition errs in two different ways: it inflates co-active neighbours, and it confuses co-active non-neighbours with something else. A probe trained on single-feature inputs would be wrong in both ways on multi-feature inputs, and its training accuracy would never show it.

Second, the error isn't noise. It's deterministic and structured: whenever 1 and 3 coincide at full strength, the model reports 5. If 1 and 3 were *the premise is vacuous* and *the conclusion is existential*, and 5 were *the argument is valid*, you'd have a model that is systematically wrong on one kind of input and right everywhere else, which is the shape of a lot of what Russell's experiments and mine found in the judge. I label that analogy (b) and don't lean on it; the judge isn't a two-dimensional toy.

Third, and this is the one I care about: a dictionary method (Lecture VII) that decomposes h into active features has the same identifiability limit. Given h for {1, 3}, the sparsest explanation is {5 at 0.618}: one feature beats two. A sparse dictionary applied to this input would *also* report feature 5. So when sparse dictionaries report a feature active in a large model, the report is *the sparsest combination of dictionary directions that reproduces this vector*, and that's a different thing from *the features the model was given*. Usually they coincide, because the inputs really are sparse. When they don't, no method that reads only h can tell.

## Random directions are nearly orthogonal, but not very

(b) The third step is geometric, and it's the one that makes superposition matter in a large model. In two dimensions you can fit five features at most with tolerable interference. In 2,560 dimensions, the width of the judge's residual stream, how many can you fit?

(a) The Welch bound gives a floor: for any N unit vectors in d dimensions, the largest |cos| between two of them is at least √((N − d) / (d (N − 1))). No arrangement can do better. Part B of the check compares that floor with what random unit vectors actually achieve:

```text
  d= 16 N=   64: random max |cos| 0.801; Welch lower bound 0.218
  d= 16 N=  256: random max |cos| 0.834; Welch lower bound 0.243
  d= 64 N=  256: random max |cos| 0.553; Welch lower bound 0.108
  d= 64 N= 1024: random max |cos| 0.554; Welch lower bound 0.121
```

(a) Random directions are far worse than the best arrangement. In 64 dimensions, 1,024 random directions have a worst pair at |cos| 0.554, where the bound allows 0.121. (In 16 dimensions the worst pair rises from 0.801 to 0.834 as N goes from 64 to 256, as it should. In 64 dimensions it barely moves from 256 to 1,024 directions, 0.553 to 0.554, though more directions can only make the true expected maximum larger; a maximum over pairs from one draw is noisy, and I report one draw each.)

(b) Two lessons. First, there's room to spare: a trained network can arrange its features much better than random, so N features in d dimensions with small interference is possible for N much larger than d. The bound grows only like 1/√d as N grows, so in 2,560 dimensions, the floor for any N is about 0.02. Second, random directions are a poor model of a trained layer's features, but they're the right *null* for any claim about a direction. The typical |cos| between two random directions in d dimensions is about √(2/(π d)), which for d = 2,560 is 0.016. A direction found by a method should be compared with that, and with the k/D fraction of Lecture IV.

## What superposition does to probes

(b) Now connect this to Lectures I and III. A probe is a perceptron on the layer's units. If the layer stores features in superposition, then:

(b) *A probe for one feature reads others too.* Its weight vector, aligned with feature f's direction, has inner product ≈ cos θ with feature g's direction. When g is on and f is off, the probe sees cos θ times g's magnitude. With sparse features this is rare; with a dense correlated feature it's systematic, and the probe's "accuracy" on f partly measures g.

(b) *A neuron is a probe too.* A neuron is a unit of the layer, so it's a fixed linear reader of the residual stream (through its input weights) followed by a nonlinearity. If features are in superposition, a neuron aligned with no feature in particular will respond to several, which is polysemanticity. The paper: "Both monosemantic and polysemantic neurons can form." It also makes a distinction that matters here: "Only some representations have a privileged basis" that "encourages features to align with basis directions". The residual stream has no privileged basis (nothing in the architecture prefers its coordinates); MLP neurons, with their nonlinearity applied coordinate by coordinate, do. So neuron-level interpretation is more plausible inside an MLP than on the residual stream, and directional interpretation is the only kind that makes sense on the residual stream.

(b) *The linear representation hypothesis is about directions, not neurons.* Park, Choe and Veitch (2023) describe it as "the idea that high-level concepts are represented linearly as directions in some representation space", and they argue that the right inner product for measuring directions isn't the Euclidean one, but "a particular (non-Euclidean) inner product that respects language structure". (b) That's a useful warning about my Claim 3: "nearly orthogonal" depends on the inner product, and the one that matters is the one the network's readers effectively use, which may not be the one I computed.

## What superposition does to Q1

(b) Here's how I now read Q1 in the light of superposition, labelled as a reading, since nothing in Q1 measured it.

(b) Q1 fitted the top singular directions of the twin differences, pooled over other pairs. If each pair's difference is a different sparse feature (existential import for darapti, quantifier order for quant, division by zero for real-div), stored as nearly orthogonal directions in superposition, then the top singular directions of the pooled differences point at whichever features have the largest differences across the training pairs, and the left-out pair's own feature is nearly orthogonal to all of them. Copying along them copies essentially nothing of the left-out pair's difference. That's the content-gated toy of Lecture IV, and it predicts exactly Q1's *fitted equals random* result.

(b) But superposition doesn't explain the oracle failure, where the pair's *own* difference direction, fitted in-sample, moved nothing. If the difference were stored as one direction at the decision position, the oracle would have moved it. Superposition explains why other pairs' directions don't transfer; Russell's attention reading (the verdict is assembled from earlier tokens, not stored at the decision position) explains why even the pair's own direction doesn't. I need both.

## The order of a superposed reader

(b) I said in Lecture I that a probe is a perceptron in the 1969 sense, with the layer playing the part of the Φ-functions, and that the book's theorems are about what can be computed by a weighted vote over a given Φ. Superposition changes which Φ the theorems should be applied to, and it's worth saying exactly how.

(a) In the toy, the hidden layer has two units and the network's actual readers are the five output units, each a threshold on a linear function of h. Each reader is a perceptron of order 2 over the two hidden units in the trivial sense (it looks at both), and order 1 over the five *features* if they're taken as the Φ (it looks at one). Neither description is wrong. The book would ask which is the natural set of predicates, and the answer the toy gives is: the features, because that's the basis in which the readers are simple and the inputs are sparse.

(b) That's the point of view of Lecture VII. A sparse dictionary is an attempt to find the Φ in which the network's readers have low order: a basis much larger than the layer, in which each input is the sum of a few directions and each downstream computation reads a few of them. If such a basis exists and can be found, the 1969 theory applies in it unchanged: one can ask what order a computation needs over the dictionary features, and the parity and connectedness results set lower bounds. If it doesn't exist, because the natural decomposition isn't sparse, or isn't linear, or isn't unique, then the theory has nothing to say about the layer, because the theory needs its Φ given. And the identifiability limit of the last section shows a third possibility: the basis may exist, the readers may have low order in it, and still some inputs are ambiguous at h, so any reading of those inputs from h alone, however clever, is a guess.

(b) I find this clarifying about my old book. *Perceptrons* never claimed that a network's Φ could be read off its units. It assumed the Φ and asked what the vote could do. The 1980s rediscovery of hidden units seemed to make that assumption obsolete, since the units were now learned and had no designer's meaning. Superposition makes the assumption relevant again, in an odd way: there may well be a natural set of Φ, but it isn't the set of units, and finding it is an empirical problem of a kind the book never considered.

## Computation in superposition

(c) Storage isn't the whole claim. The paper says that "at least in certain limited cases, models can perform computation while in superposition", and gives an example: models "can put simple circuits computing the absolute value function in superposition." From this it draws a larger hypothesis: that the "neural networks we observe in practice are in some sense noisily simulating larger, highly sparse networks".

(b) I haven't tested computation in superposition in Lisp; my toy only stores and reconstructs. But the hypothesis is worth stating carefully, because it's the bridge from this lecture to the next two. If a large model is noisily simulating a larger sparse one, then the right object of interpretation is the larger network: its units are the features, its connections are the circuits, and each of its units is used rarely. Lecture VII is about attempts to recover the larger network's units. Lecture VIII is about attempts to recover its connections. And the hypothesis carries its own failure condition: if the recovered units don't compose into connections that reproduce the model's behaviour, then either the recovery failed or there's no larger sparse network to recover. Lecture VIII reports how much of the behaviour current methods reproduce, and the answer is *some*.

(b) There's an old idea here that I want to own as mine, with the label it deserves. In *The Society of Mind* I wrote that a mind is a society of small agents, each of which does something simple; my picture was that only some of them are engaged in any one moment's work. A network that is "noisily simulating larger, highly sparse networks" is, structurally, a society of that kind run on shared hardware: many agents, few active at once (that's the paper's sparsity, not a claim from my book), sharing the same wires and paying for it in occasional interference. I said nothing then about how such a society would be implemented in a neural net, and nothing about superposition. So this is (b), a resemblance I notice now, and not a prediction I made then.

## K-lines and superposition

(b) There's a connection to my own work that I didn't see until I trained the toy. A K-line, in the memo, is attached to a subset of agents and, when activated, turns on that subset. Many K-lines share agents: the memo's whole point is that a new memory is built from parts of old ones. So in the memo's picture, the agents themselves are polysemantic: each agent participates in many K-lines, and no agent means one thing.

(c) In my first series I compared localist storage with a Willshaw associative net, which the memo cites, and found that the net "recalls perfectly up to 200 pairs and makes 0.26 wrong bits per recall at 500, 6.92 at 1,000" on 256 units with 8 active units per pattern. (b) That's superposition in another form: many patterns stored in one weight matrix, interference rising with the number stored, and sparsity (8 of 256 active) keeping it low until the matrix fills. The toy model and the Willshaw net are two versions of the same bargain, and the memo, without the vocabulary, was proposing to make that bargain.

(b) So if I'm honest, the 1979 theory predicts superposition rather than monosemantic units, and it predicts that reading K-lines off units would fail. What it doesn't predict is how to find them. A K-line is a sparse set of agents; in a superposed layer it would be a sparse combination of feature directions; and finding a sparse combination of overlapping directions is exactly the problem sparse dictionaries try to solve. That's the next lecture.

## A fair hearing: the view that superposition is a toy's artefact

(b) The paper itself is careful about this, and I want to give its caution its due. It says of its geometric results: "In some ways, the structure described in this section seems" too elegant to be true "and we think there's a good chance it's at least partly idiosyncratic to the toy model we're investigating." The polytopes, pentagons and phase changes may not survive in large models.

(b) There's a stronger version of the doubt. Large models may not store "features" as discrete directions at all. The notion of a feature is defined, in the toy, by the data generator: there *are* five features, because we made five. In a language model there's no generator to consult. Superposition may be the wrong picture, and the right one might be manifolds, or continuous families of directions, or something with no simple geometry.

(b) I agree with the caution about polytopes. I'm less moved by the stronger doubt, for a reason the counting bound makes precise. Whatever a large model stores, if it can read off more distinct things (linearly) from a layer than the layer has dimensions, then the directions it reads along can't all be orthogonal, and interference is unavoidable. That much isn't a toy's artefact; it's linear algebra. What's open is whether *distinct things read off linearly* is a good description of what the model does, and that's an empirical question that the toy can't answer.

## A builder's version

(b) Here's superposition as a wiring problem, which is how I'd have understood it in 1955. You have five lamps to drive and two wires to drive them with. If any combination of lamps might be needed at once, you can't do it: two wires carry two independent signals. But suppose you know that at most one lamp is ever lit. Then you can encode which lamp by a pair of voltages on the two wires (a direction in the plane), and at each lamp put a detector that lights only if the voltage pair points close enough to its own direction (a threshold on the inner product, which is what the ReLU and bias do). Five lamps, five directions 72° apart, and a threshold set so that a neighbour's direction (cos 0.31) doesn't light you. That's the pentagon.

(b) Now suppose two lamps are occasionally lit together. The voltage pair is their sum, which points between them, and both detectors may fail, or a third may light by mistake. The cost of the scheme is those occasional errors, and whether it's worth paying depends on how often lamps coincide, which is the sparsity. A telephone engineer would recognise this as a kind of multiplexing, and would ask the same question an interpretability researcher should ask: when you see a voltage on the wires, how do you know which lamp it's for? You don't, from the wires alone. You need the detectors, which is to say, the readers.

## Where the record is against me

**Part B was rewritten tonight.** While adding parts C and D to `li06`, I overwrote the end of the file by mistake, deleting the code for part B and the line that saves the output. I rewrote part B (same design: N random unit vectors, worst pair against the Welch bound) with a stated seed, 606, reran the whole file, and replaced the four numbers in this lecture with the new ones. The old seed isn't recoverable, so the earlier numbers (0.759, 0.859, 0.563, 0.518) can't be reproduced and are withdrawn. The Welch bounds are unchanged, being formulas. Parts A, A2, C and D reproduced exactly.

**Few runs per setting.** Parts A and A2 are one SGD run per setting (three for the pentagon); part C adds three seeds on a nine-point grid. That's enough to show the dense solution is stable and that the sparse solutions vary with the seed, and not enough to locate any boundary.

**The bias inference, withdrawn.** My first draft inferred a bias of about −0.12 from the column lengths and the paper's formula. The printed bias is −0.25. I've withdrawn the inference and recorded that my run doesn't fit the formula as written.

**The hallucinated feature.** Part D is one input pair on one trained model. The identifiability argument (two inputs with the same h can't be told apart) is general; the particular confusion of {1, 3} with 5 depends on the arrangement this seed found.

**Superposition and Q1.** My reading of Q1 through superposition is an interpretation, not a measurement. Nothing in Q1 tested whether the twin differences are superposed features.

**K-lines and polysemanticity.** The claim that the 1979 memo "predicts superposition" is my reading of my own memo, made after the fact; the memo doesn't use the idea and couldn't have.

## This lecture fails if

- `li06_superposition.lisp` doesn't reproduce its saved output under SBCL (SGD in double floats with the series' seeded generator; the output should be bit-identical on the same machine);
- the dense case represents more than 2 features, or the uniform-importance case fails to produce five columns about 72° apart;
- part D's printed bias isn't about −0.25, or the {1, 3} input doesn't produce feature 5 as its only positive output;
- `Superposition.lean` fails to build, contains a `sorry`, or prints a non-standard axiom;
- I've said the toy shows that any large model, or the judge, stores features in superposition;
- I've attributed the pentagon or the antipodal pairs to my own discovery (they're the paper's);
- any quotation isn't in its named source after normalisation.

## Sources

- N. Elhage et al. (2022), "Toy Models of Superposition", arXiv:2209.10652, abstract and full text (`reference/sources/full/toy_model.txt`).
- T. Bolukbasi et al. (2021), "An Interpretability Illusion for BERT", arXiv:2104.07143, abstract.
- K. Park, Y. J. Choe and V. Veitch (2023), "The Linear Representation Hypothesis and the Geometry of Large Language Models", arXiv:2311.03658, abstract.
- D. Rumelhart, G. Hinton and R. Williams (1986), abstract, as quoted by the Russell likeness, Lecture II.
- Minsky, "K-Lines: A Theory of Memory" (1979), `reference/sources/minsky/aim-516-klines.txt`; and my first series, Lecture IX (`/workspace/minsky-lectures/2026-12-06-09-k-lines.md`), for the Willshaw-net numbers.
- L. Welch (1974), the bound on the maximum cross-correlation of unit vectors: used from my reading, not opened tonight.
- Checks: `reference/checks/lisp/li06_superposition.lisp` (parts A, A2, B, C, D), output `li06_superposition_output.txt`; Lean `reference/checks/lean/LookingInside/Superposition.lean` (`orthogonal_family_card_le`, `five_in_two`; kernel-checked, 0 `sorry`).
