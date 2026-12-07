# Lecture VII. Dictionaries

*If a layer stores more features than it has dimensions, perhaps the features can be recovered by learning an overcomplete dictionary in which every activation is a sparse sum. This lecture trains one in Lisp on data whose true features are known, measures it against a random dictionary, proves in Lean that reconstruction and sparsity don't fix a dictionary, and then weighs the literature, which in two years went from "it is possible to resolve superposition" to a leading team deprioritising the method.*

*Marvin Minsky likeness (8 of Swords · Interference), for Drew Arrowood. Written 7 December 2026, America/New_York. Seventh of nine lectures on looking inside today's neural networks. Checks: `reference/checks/lisp/li07_dictionaries.lisp` (output `li07_dictionaries_output.txt`); Lean `reference/checks/lean/LookingInside/Dictionaries.lean`. Labels: (a) theorem or measurement, (b) my judgment, (c) others' words or acts, with the source.*

**What this lecture establishes.**

*Claim 1, the trivial symmetry.* Class: dictionaries of n atoms in any real vector space, with codes. Bound: permuting the atoms and rescaling each by a nonzero factor, with the codes changed to match, reproduces every input exactly. So any statement about "the" features of a dictionary is a statement up to at least this symmetry. (a) Kernel: `relabel_rescale_same_reconstruction`.

*Claim 2, the non-trivial ambiguity.* Class: two dictionaries for the plane, D₁ = {e₁, e₂} and D₂ = {e₁, e₁ + e₂}, on the three data points e₁, e₂, e₁ + e₂. Bound: both reconstruct all three points exactly, with the same total number of nonzero code entries, 4; and D₂ isn't a relabelled rescaling of D₁. So exact reconstruction plus the count of active atoms doesn't choose between them. (a) Kernel: `two_dictionaries`, `not_rescaling`. (a) Arithmetic, not in Lean: the tie also holds for the sum of absolute code values with atoms as written (4 and 4), and breaks in favour of D₁ once atoms are normalised to unit length (4 against 2 + 2√2 ≈ 4.83). Which dictionary the objective prefers depends on the exact form of the penalty, and on how often each data point occurs.

*Claim 3, the toy.* Class: a sparse autoencoder (SAE) trained by SGD in Lisp, on 4-dimensional data built from 8 known feature directions, each on with probability 0.08. Measurement: with 8 atoms, two seeds recover the true features with mean best |cos| 0.934 and 0.955 (6 and 8 of 8 above 0.9), against 0.814 (4 of 8) for a random dictionary of the same width; two seeds agree with each other at 0.938 (6 of 8), against 0.817 (3 of 8) for random against seed 2. With 16 atoms, recovery is 0.952 and 0.937, against 0.874 for random, and only 9 of 16 atoms have a counterpart above 0.9 in the other seed (random: 5 of 16). (a) Compiled, two seeds per width.

*Claim 4, the chance level depends on dimension.* Class: random unit atoms against random unit targets. Measurement: the mean best |cos| a random dictionary achieves by chance is 0.814 in 4 dimensions with 8 atoms, 0.352 in 64 dimensions with 128 atoms, and 0.151 in 512 dimensions with 1,024. (a) Compiled. (b) A low-dimensional toy flatters the random baseline, so the toy's margins over random understate what a real SAE must beat in some ways and overstate it in others; I say which below.

(b) The judgment I'll defend: a dictionary is a choice of Φ, in the 1969 sense, made by an objective that doesn't mention the network's computation. Reconstruction and sparsity together make the choice less arbitrary than it might be, but they don't make it unique, and the literature now says, with numbers, that different seeds, random baselines and random models get much of the way there. The question isn't whether dictionaries find structure (they do), but whether the structure they find is the network's or the objective's. The way to tell is to ask whether the network *uses* it, which is the reader test of Lecture III, applied to atoms.

## Where we've got to

(b) Lecture VI ended with a picture and a problem. The picture: a layer of width d may store many more than d features, as nearly orthogonal directions, relying on sparsity so that few are active at once, and a nonlinearity to clean up the interference. The problem: if so, neither the units of the layer nor any d directions in it are the features. The natural Φ for the layer, the one in which readers have low order and inputs are sparse, is larger than the layer.

(c) The 2023 paper from Anthropic that made the method famous states the plan. Its predecessor had named three strategies for features "hidden by superposition", and the second was "using dictionary learning to find an overcomplete feature basis in a model exhibiting superposition". The 2023 paper uses "a weak dictionary learning algorithm called a sparse autoencoder" on a one-layer transformer's 512-neuron MLP, "with expansion factors ranging from 1× (512 features) to 256× (131,072 features)." Cunningham and colleagues, posting the same autumn, reported that such autoencoders "learn sets of sparsely activating features that are more interpretable and monosemantic than directions identified by alternative approaches, where interpretability is measured by automated methods", and concluded: "This work indicates that it is possible to resolve superposition in language models using a scalable, unsupervised method."

(b) That's the promise. I'll build the instrument first, then test it in a case where I know the answer, then look at what the literature found when people tested it in cases where they didn't.

## The instrument, in Lisp

(c) A sparse autoencoder takes an activation vector x in ℝ^d and computes a code f = ReLU(E x + c), with E a W × d encoder matrix and W, the width, larger than d. It reconstructs x̂ = D f, with D a d × W decoder whose columns, the *atoms*, are kept at unit length. It's trained to make x̂ close to x while keeping f sparse, with loss ‖x − x̂‖² + λ Σ_j f_j. The L1 penalty λ Σ f_j is the standard surrogate for *few atoms active*.

(a) `li07_dictionaries.lisp` sets up a case where the true features are known. There are G = 8 true directions in d = 4 dimensions, drawn at random and fixed:

```lisp
(defparameter *d* 4) (defparameter *g* 8)
(seed 77)
(defparameter *truth* (loop repeat *g* collect (unit (loop repeat *d* collect (gauss)))))
(defun sample ()
  (let ((x (make-list *d* :initial-element 0d0)))
    (dolist (f *truth* x)
      (when (< (rand01) 0.08) (setf x (v+ x (v* (+ 0.5 (rand01)) f)))))))
```

(a) Line by line. `*truth*` is a list of eight lists of four numbers, each a Gaussian vector scaled to unit length by `unit`. `sample` starts from the zero vector and walks the true features; each is switched on with probability 0.08, and when it's on, it's added in (`v+`) at a magnitude between 0.5 and 1.5 (`v*` scales a vector). The `dolist` returns x when it's done, which is why x appears as the third element of its first argument: in Common Lisp, `(dolist (var list result) ...)` evaluates `result` at the end. So a sample is a sum of, on average, 0.64 true features, and most samples have zero or one. That's the sparse regime of Lecture VI, eight features in four dimensions, which the counting bound says can't all be orthogonal. Indeed the largest |cos| between two true features, printed on the first line of the output, is 0.889: two of them are nearly the same direction.

(a) The training loop is plain SGD with a hand-written gradient, one sample at a time:

```lisp
(let* ((x (sample))
       (pre (loop for j below width collect (+ (aref c j) (loop for i below *d* for xi in x sum (* (aref e j i) xi)))))
       (f (mapcar (lambda (p) (max 0d0 p)) pre))
       (xh (loop for i below *d* collect (loop for j below width for fj in f sum (* (aref dd i j) fj))))
       (r (v- xh x)))
  (let ((df (loop for j below width for fj in f
                  collect (if (> fj 0) (+ (* 2 (loop for i below *d* for ri in r sum (* (aref dd i j) ri))) lam) 0d0))))
    ...))
```

(a) `pre` is E x + c, one number per atom. `f` applies the ReLU. `xh` is D f, the reconstruction, and `r` is the residual x̂ − x. The derivative of the loss with respect to atom j's activation is 2 D_jᵀ r (the reconstruction term) plus λ (the sparsity term), and it's zero where the ReLU is off; that's `df`. The elided lines use it to update the decoder (each atom moves against the residual in proportion to its activation), the bias c and the encoder, and then rescale every decoder column back to unit length. The renormalisation matters: without it, the model could shrink the codes and grow the atoms and make the L1 penalty as small as it liked, a cheat that Claim 2 will make precise.

(a) Two numbers measure reconstruction, on 2,000 fresh samples: the fraction of variance unexplained (FVU), Σ‖x − x̂‖² / Σ‖x − x̄‖², and the mean number of atoms active per sample. Then the comparison with the truth:

```lisp
(defun best-cos (v vs) (loop for w in vs maximize (abs (dot v w))))
(defun summarize (label from to)
  (let ((bs (mapcar (lambda (v) (best-cos v to)) from)))
    (format nil "~a mean best |cos| ~a, ~d of ~d above 0.9" label (f3 (/ (reduce #'+ bs) (length bs)))
            (count-if (lambda (b) (> b 0.9)) bs) (length bs))))
```

(a) `best-cos` asks: of the atoms in `vs`, which points most nearly along v (or against it; the sign of an atom is arbitrary, which is the rescaling symmetry with c = −1), and how nearly? `summarize` does this for every vector in `from` against the list `to`, and reports the mean and the count above 0.9. *Recovery* is `summarize` from the true features to the learned atoms. *Agreement* is from one seed's atoms to another's. And the baseline is the same comparison with a random dictionary of the same width. This is the step a lecture can't skip: a number like 0.93 means nothing until you know what a dictionary that learned nothing would get.

## What the toy says

(a) The output, both widths:

```text
Ground truth: 8 features in 4 dimensions; largest |cos| between true features 0.889
width 8:
  seed 1: FVU 0.003, mean active atoms 1.71
  seed 2: FVU 0.004, mean active atoms 1.55
  recovery of true features, seed 1:  mean best |cos| 0.934, 6 of 8 above 0.9
  recovery of true features, seed 2:  mean best |cos| 0.955, 8 of 8 above 0.9
  recovery by a RANDOM dictionary:    mean best |cos| 0.814, 4 of 8 above 0.9
  agreement seed 1 -> seed 2:         mean best |cos| 0.938, 6 of 8 above 0.9
  agreement random -> seed 2:         mean best |cos| 0.817, 3 of 8 above 0.9
width 16:
  seed 1: FVU 0.003, mean active atoms 2.39
  seed 2: FVU 0.003, mean active atoms 2.01
  recovery of true features, seed 1:  mean best |cos| 0.952, 7 of 8 above 0.9
  recovery of true features, seed 2:  mean best |cos| 0.937, 6 of 8 above 0.9
  recovery by a RANDOM dictionary:    mean best |cos| 0.874, 4 of 8 above 0.9
  agreement seed 1 -> seed 2:         mean best |cos| 0.902, 9 of 16 above 0.9
  agreement random -> seed 2:         mean best |cos| 0.874, 5 of 16 above 0.9
```

(a) Reconstruction is nearly perfect in every run: FVU of 0.003 or 0.004, meaning 99.6% of the variance is reproduced. That's the number the method optimises, and it's the least informative number in the table. In four dimensions, any four atoms in general position reconstruct anything exactly; the sparsity penalty is what forces more than that.

(a) Recovery beats random, by a margin. At width 8, the learned atoms have a near-copy (|cos| > 0.9) of 6 and 8 of the 8 true features; a random dictionary has a near-copy of 4. At width 16, learned 7 and 6, random 4. The mean best |cos| goes from 0.814 (random) to 0.934–0.955 (learned) at width 8.

(a) But it doesn't recover everything, and it isn't stable. Seed 1 at width 8 misses two true features; seed 2 at width 16 misses two. And at width 16 the two seeds agree on only 9 of their 16 atoms, at the 0.9 level, against 5 of 16 by chance. The extra atoms in a wider dictionary aren't more copies of the true eight; they're something else, and they're a different something else in each seed. The mean active atoms rises from about 1.6 at width 8 to 2.0–2.4 at width 16, although the true number of active features per sample is 0.64 on average: the wider dictionary explains each sample with more atoms than generated it.

(b) What I take from my own toy, labelled as a toy: a sparse autoencoder does find the generating directions when they exist, are sparse, and are few relative to its width; it beats a random dictionary; it misses some of them; and when it's given more atoms than there are features, the extra atoms are seed-dependent. Each of these four things has a large-model counterpart in the literature, which I'll come to.

## The chance level, and why my toy flatters it

(a) Look again at the random baseline: 0.814 at width 8, 0.874 at width 16. Those are high numbers for a dictionary that learned nothing. Part B of the check shows why: they're mostly an effect of the dimension.

```text
B. how good is a random dictionary by chance? mean over 200 random unit 'true' vectors of the best |cos| with W random unit atoms
  d=   4 atoms=    8: mean best |cos| 0.814; fraction above 0.9: 0.275
  d=   4 atoms=   16: mean best |cos| 0.881; fraction above 0.9: 0.450
  d=  64 atoms=  128: mean best |cos| 0.352; fraction above 0.9: 0.000
  d=  64 atoms= 1024: mean best |cos| 0.415; fraction above 0.9: 0.000
  d= 512 atoms= 1024: mean best |cos| 0.151; fraction above 0.9: 0.000
  d= 512 atoms= 8192: mean best |cos| 0.174; fraction above 0.9: 0.000
```

(a) In four dimensions, a random direction is never far from one of eight random atoms; in 512 dimensions it's far from all of 8,192. (The 0.814 for d = 4, W = 8 matches the toy's random-dictionary line to three places because it's the same chance level, measured on different targets.)

(b) So the right reading of my toy is: in four dimensions the random baseline is very strong, and the learned dictionary beats it only by about 0.1 in mean best |cos|. In a real layer of thousands of dimensions, a random dictionary would recover nothing by this measure, and beating it would be trivial. That's why the large-model literature uses *different* random baselines, ones that keep some of the structure, and why the interesting finding there is that those baselines do nearly as well. A random dictionary in high dimensions is a straw man; a dictionary trained on a random network, or with random atoms and learned codes, isn't.

## Two theorems about ambiguity

(a) The first Lean theorem is the obvious symmetry, stated so that nobody can forget it:

```lean
theorem relabel_rescale_same_reconstruction {n : ℕ} {E : Type*} [AddCommGroup E] [Module ℝ E]
    (D : Fin n → E) (z : Fin n → ℝ) (σ : Equiv.Perm (Fin n)) (c : Fin n → ℝ)
    (hc : ∀ i, c i ≠ 0) :
    ∑ i, (z (σ i) / c (σ i)) • (c (σ i) • D (σ i)) = ∑ i, z i • D i := by
  rw [Equiv.sum_comp σ (fun i => (z i / c i) • (c i • D i))]
  refine sum_congr rfl fun i _ => ?_
  rw [smul_smul, div_mul_cancel₀ _ (hc i)]
```

(a) Read it as a statement about a dictionary D of n atoms in any real vector space E and a code z. Build a new dictionary by permuting the atoms (σ) and rescaling atom i by c_i ≠ 0, and a new code by permuting the same way and dividing by c_i. The new reconstruction, the left side, equals the old one, the right side. The proof is three rewrites: `Equiv.sum_comp` says a sum over a permuted index is the same sum; then for each term, `smul_smul` turns (z/c)•(c•D) into ((z/c)·c)•D, and `div_mul_cancel₀` uses c ≠ 0 to cancel. It's trivial, and it says: the *order* of the atoms means nothing, and the *scale* of an atom trades against the scale of its code. That's why SAEs normalise their atoms: to remove the scale half of the symmetry by fiat. The sign stays (c = −1 is a unit-length rescaling), which is why `best-cos` uses |cos|.

(a) The second pair is the one with content:

```lean
theorem two_dictionaries :
    -- D₁ = (e₁, e₂): codes (1,0), (0,1), (1,1)
    ((1 : ℝ) • e1 + (0 : ℝ) • e2 = e1) ∧ ((0 : ℝ) • e1 + (1 : ℝ) • e2 = e2) ∧
    ((1 : ℝ) • e1 + (1 : ℝ) • e2 = e1 + e2) ∧
    -- D₂ = (e₁, e₁ + e₂): codes (1,0), (-1,1), (0,1)
    ((1 : ℝ) • e1 + (0 : ℝ) • (e1 + e2) = e1) ∧ ((-1 : ℝ) • e1 + (1 : ℝ) • (e1 + e2) = e2) ∧
    ((0 : ℝ) • e1 + (1 : ℝ) • (e1 + e2) = e1 + e2) ∧
    -- total nonzeros 1 + 1 + 2 = 4 and 1 + 2 + 1 = 4
    (nnz ![(1 : ℤ), 0] + nnz ![(0 : ℤ), 1] + nnz ![(1 : ℤ), 1] = 4) ∧
    (nnz ![(1 : ℤ), 0] + nnz ![(-1 : ℤ), 1] + nnz ![(0 : ℤ), 1] = 4) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, by decide, by decide⟩ <;>
    simp [e1, e2]

theorem not_rescaling : ∀ c : ℝ, e1 + e2 ≠ c • e1 ∧ e1 + e2 ≠ c • e2 := by
  intro c
  constructor <;> intro h <;> simp [e1, e2, Prod.ext_iff] at h
```

(a) The data are three points in the plane: e₁, e₂ and e₁ + e₂. Dictionary D₁ is the standard basis; it codes the three points as (1, 0), (0, 1) and (1, 1). Dictionary D₂ keeps e₁ and replaces e₂ by e₁ + e₂; it codes them as (1, 0), (−1, 1) and (0, 1). The six equations say each code reconstructs its point exactly, and `simp` checks them after unfolding e₁ and e₂ into coordinate pairs. The last two conjuncts count nonzero code entries (`nnz`, defined over integer codes so that `decide` can count them): 1 + 1 + 2 = 4 for D₁, 1 + 2 + 1 = 4 for D₂. And `not_rescaling` says D₂'s second atom isn't a multiple of either of D₁'s atoms, so D₂ isn't D₁ relabelled and rescaled: `simp` reduces the equation e₁ + e₂ = c • e₁ to the pair 1 = c and 1 = 0, the second of which is false.

(b) So on these data, two genuinely different dictionaries are equally good by reconstruction (both exact) and by sparsity counted as active atoms (both 4). One says the data are built from "horizontal" and "vertical"; the other says they're built from "horizontal" and "diagonal", with the vertical point as a diagonal minus a horizontal. Neither is more correct; they're two Φ's for the same three points.

(a) The arithmetic for the L1 penalty, which is what SAEs actually use, isn't in Lean but is short. With the atoms as written, the sum of absolute code values is 1 + 1 + 2 = 4 for D₁ and 1 + 2 + 1 = 4 for D₂: tied again. Normalise D₂'s diagonal atom to unit length, u = (e₁ + e₂)/√2, as SAEs do; the codes become (1, 0), (−1, √2) and (0, √2), and the total is 1 + (1 + √2) + √2 = 2 + 2√2 ≈ 4.83. Now D₁ wins, 4 to 4.83.

(b) That's a small fact with a large moral. Whether the objective prefers one decomposition to another depends on details that have nothing to do with the network: whether you count active atoms or sum their magnitudes, whether atoms are normalised, and, most of all, how often each data point occurs. Suppose the diagonal point e₁ + e₂ were common and the vertical point e₂ rare. Then D₂ codes the common point with one atom and D₁ needs two, and D₂ wins on any sparsity measure, however you count. The dictionary that wins is the one whose atoms match the *frequent* combinations. (c) The 2024 paper on scaling SAEs to Claude 3 Sonnet reports exactly this dependence in a large model: "representation in our dictionaries is closely tied with the frequency of the concept in the training data."

(b) And there's a second moral, from Lecture VI. When features 1 and 3 of the pentagon were on together, the hidden vector equalled that of feature 5 at strength 0.618, and I said a sparse dictionary would report feature 5. The two-dictionaries theorem is the same phenomenon from the other side: sparsity picks the shortest description, and the shortest description of a co-occurrence may be a single atom that isn't one of the generating features. If two features co-occur often enough, a sparse dictionary will give the pair an atom of its own. The 2023 paper describes dictionaries as "a process of feature splitting that reflects something deep about the geometry of superposition": wider dictionaries split one atom into several finer ones. The converse also happens, and the frequency finding says when.

## What the literature found, in order

(b) I'll go through the large-model results in roughly the order they appeared, because the order is itself part of the story: a method announced as resolving a problem, tested, and found wanting by the standards its own proponents set. I've read the abstracts of all of these and the full text of two posts; where I quote, the words are from those.

(c) *2023, the case for.* Besides Cunningham and colleagues, the Anthropic paper of the same autumn reported that "Sparse autoencoders produce interpretable features that are effectively invisible in the neuron basis", with the example of a feature for Hebrew script that wasn't among the top examples of any neuron. (b) That's the strongest single kind of evidence for the method: a reading the units don't offer, found without supervision, and checked against inputs.

(c) *2024, scale and incompleteness.* The scaling paper trained dictionaries of about 1M, 4M and 34M features on a middle layer of Claude 3 Sonnet. It found features for the Golden Gate Bridge, for brain sciences, for code type signatures, many of them multilingual, and showed that clamping some of them changed behaviour. And it reported its own limit plainly: "even in the 34M SAE we see evidence that the set of features we uncovered is an incomplete description of the model’s internal representations." The example: the model can list all the London boroughs, but "we could only find features corresponding to about 60% of the boroughs in the 34M SAE." (b) I count this as honest reporting, and as the first sign that what a dictionary finds is set by its width and the data's frequencies, not only by the model.

(c) *January 2025, seeds.* Paulo and Belrose trained SAEs that differed only in their random seed. In one with 131K latents on a Llama 3 8B MLP, "only 30% of the features were shared across different seeds." They concluded that the features an SAE finds "should be viewed as a pragmatically useful decomposition of activation space, rather than an exhaustive and universal list of features" the model uses. (b) My toy at width 16 shows the same thing in miniature: 9 of 16 atoms shared at the 0.9 level, the others seed-dependent. My toy at width 8, where width equals the true number of features, shows less of it: 6 of 8 shared, and the misses are the true features that one seed failed to find.

(c) *January 2025, random networks.* Heap and colleagues asked whether the usual quality measures can tell a trained transformer from a randomly initialised one. Over Pythia models of many sizes, "SAEs trained on randomly initialized transformers produce auto-interpretability scores and reconstruction metrics that are similar to those from trained models." Their conclusion: "high aggregate auto-interpretability scores do not, by themselves, guarantee that learned, computationally relevant features have been recovered", and they "argue for routine randomized baselines". (b) This is the result that matters most for my argument, because it separates the objective from the model. A random transformer has no learned features, but its activations still have structure, inherited from the token embeddings and the geometry of random maps, and a sparse dictionary finds that structure and makes it look interpretable. If the dictionary's scores don't distinguish the two, the scores are measuring the dictionary.

(c) *February 2025, usefulness.* Kantamneni, Engels, Rajamanoharan, Tegmark and Nanda tested whether SAE features help on a task that doesn't mention interpretability: probing for concepts under data scarcity, class imbalance, label noise and covariate shift. They report that "we are unable to design ensemble methods combining SAEs with baselines that consistently outperform ensemble methods solely using baselines", and that the apparent advantages for spotting spurious correlations could be matched "with simple non-SAE baselines as well." They end with "the need to rigorously evaluate interpretability methods on downstream tasks with strong baselines."

(c) *March 2025, a team changes course.* Google DeepMind's interpretability team posted negative results on detecting harmful intent out of distribution. Their summary: "Dense linear probes perform nearly perfectly, including out of distribution," while sparse probes on SAE latents did worse, and "Linear probes trained only on the SAE reconstruction are also significantly worse than linear probes on the residual stream OOD, suggesting that SAEs are discarding information relevant to the target concept". They wrote that they "are deprioritising fundamental SAE research for the moment", that they "do not think that SAEs are useless", but "also do not think that SAEs will be a game-changer for interpretability, and speculate that the field is over-invested in them."

(c) *February 2026, sanity checks.* Korznikov and colleagues did, at scale, the thing my toy does in four dimensions: they built a synthetic setup with known true features, and found SAEs recover 9% of them while explaining 71% of the variance, so that they "fail at their core task even when reconstruction is strong." On real activations they introduced random baselines that fix the atoms or the activation patterns at random values, and found that "our baselines match fully-trained SAEs in interpretability (0.87 vs 0.90), sparse probing (0.69 vs 0.72), and causal editing (0.73 vs 0.72)." Their conclusion: "SAEs in their current state do not reliably decompose models' internal mechanisms."

(b) My toy's recovery rate is much better than their 9%, and I want to be clear about why that's no comfort. My setup is the easiest case there is: eight features, four dimensions, generating directions drawn at random (so mostly well separated), magnitudes bounded away from zero, independent activation, and a dictionary width that matches or doubles the truth. Theirs is designed to be like a language model's activations: many more features, power-law frequencies, correlations. The method works in the case its derivation assumes and degrades in the case that matters. That isn't a paradox; it's what one should expect of a method whose objective is reconstruction plus sparsity, and whose success at the real task (finding the model's features) was never part of the objective.

## Newman's objection, and a builder's reply

(c) In his seventh lecture, the Russell likeness turned an old objection to his own philosophy against the dictionaries. In 1928 Max Newman pointed out that the claim *we know only the structure of the world* says almost nothing, since any collection with enough members can be given relations of any structure. Russell's test, distilled from that: when someone says a system has a structure, "ask which relation, fixed independently of the claim, has that structure." His verdict on what he calls feature realism, the claim that an SAE's latents are the model's own vocabulary: "feature realism as usually stated fails Newman's test." He names the conditions under which a restricted version would pass: dictionaries "tied to the model's computation, stable across seeds, and better than random baselines on a task fixed in advance."

(b) I agree with the verdict, and my two theorems are a small formal instance of it: reconstruction and sparsity, the relations the SAE objective fixes, don't fix the dictionary, so a dictionary that satisfies them is "a structure" in Newman's sense, and the question is which further relation picks it out. I'll give a builder's answer to that question, because I think it's more specific than "tied to the model's computation".

(b) The relation should be the network's own readers. A layer is read by the layers after it, through fixed weights: attention keys, queries and values, MLP input weights, the unembedding. Those readers are part of the network, fixed before anyone trains a dictionary, and they're what the network uses. So the test of a dictionary atom is the reader test of Lecture III, applied to it: does some downstream component read along this atom, in the sense that moving the activation along it (with controls) changes what that component computes, while moving it along a matched random direction doesn't? An atom that passes is a feature the network uses, whatever the objective that found it. An atom that fails is a regularity of the data, however interpretable it looks.

(c) Two lines of work have moved toward this. Transcoders, in Dunefsky, Chlenski and Nanda's description, "faithfully approximate a densely activating MLP layer with a wider, sparsely-activating MLP layer"; that is, they're trained to reproduce what a component *computes* from its input, not just to reconstruct the input. Sparse feature circuits, in Marks and colleagues' phrase, are "causally implicated subnetworks of human-interpretable features". (b) Both answer Newman partly: the transcoder by tying the dictionary to a computation it must reproduce, the circuits by requiring that features be shown to matter by intervention. Neither, as far as I've read, adds the random-direction control at the level of single atoms that I'd want, and neither is immune to the seed result. That's the subject of the next lecture.

(b) There's a fair objection to my reply: the network's readers are themselves linear maps of the layer, and a linear map from ℝ^d reads at most d independent directions. A downstream MLP with 10,000 neurons reads 10,000 directions, but they span at most d. So *what the readers read* is itself a choice of overcomplete directions, and the readers' directions might not be sparse in any dictionary. Granted. But the readers' directions are fixed by the network, not by my objective, and that's the point of Newman's test: the relation has to be fixed independently of the claim. If the readers' directions turn out not to be sparse in any dictionary, then the right conclusion is that the layer has no sparse Φ, and that's a finding, not a failure of method.

## A fair hearing: what dictionaries are good for anyway

(b) I don't want to leave the impression that the method has failed. The people who've tested it hardest say otherwise, and they've earned a hearing.

(c) The same DeepMind post that announced the change of course says: "There is qualitative evidence that SAEs are clearly doing something", with "far more structure than you would expect by random chance". It reports that sparse SAE probes "enabled us to quickly identify spurious correlations in our dataset, which we cleaned up." Paulo and Belrose call the decomposition "pragmatically useful". Kantamneni and colleagues say: "we cannot discount SAEs' utility on other tasks". And Templeton and colleagues' steering results, which I haven't checked, show that some features have causal effects that match their labels.

(b) Here's the case I'd make for dictionaries, if I were their advocate. First, they're a hypothesis generator. An analyst facing a 2,560-dimensional vector has nothing to look at; a dictionary gives her a short list of candidate features to test, and the testing can be done with the controls I keep insisting on. That a hypothesis generator sometimes generates false hypotheses isn't a criticism of it. Second, they find things nobody thought to probe for. A probe needs a label; a dictionary doesn't. The Hebrew-script feature is something no one would have probed for. Third, they make the space of a layer *browsable*, and browsing is how most discoveries start.

(b) I accept all three, and I note that none of them is the claim that was made in 2023. "It is possible to resolve superposition" is a claim about recovering the model's features. *It's a good hypothesis generator* is a claim about the method's usefulness to an analyst. The second is defensible; the first, on the evidence of Paulo and Belrose, Heap, and Korznikov, isn't established. The honest position is to use dictionaries the way one uses a probe: as a reader that proposes, to be followed by an intervention that tests.

## K-lines in a dictionary

(b) In Lecture VI I said my 1979 K-line theory predicts superposition: agents participate in many K-lines, so no agent means one thing. What does it say about dictionaries?

(b) A K-line, in the memo, is a record of which agents were active when something worked, and a way to reactivate them. In a superposed layer, "which agents were active" would be a sparse set of dictionary features, and the K-line would be a direction (or a set of directions) that, written into the layer, turns that set on. So a K-line isn't an atom; it's a *combination* of atoms, written as a unit. A dictionary trained on activations where some combination is frequent would, by the frequency argument above, tend to give that combination its own atom. So a well-trained dictionary might contain K-lines as atoms, mixed in with features. And it wouldn't tell you which atoms were which.

(b) That's an interesting prediction, and I want to be careful with it. It would mean that a dictionary's atoms are of two kinds: features, which are read by downstream components in many combinations, and frequent combinations, which might be written as units by some upstream component. The reader test of the last section distinguishes readers' features; a *writer* test (is there an upstream component whose output moves the layer along this atom, and only this atom?) would distinguish K-line-like atoms. Q1 was in effect a writer test at layer 19, without a dictionary, and it found nothing that wrote a pair's difference as a unit. I don't propose a dictionary version of Q1: with 24 prompts of a few hundred tokens each, there are a few thousand activation vectors at layer 19, in 2,560 dimensions, which is far too little to train a dictionary wider than the layer, and I haven't found a published dictionary for this model and layer that I've checked. If Drew wanted it, the first step would be to find or train one on a large general corpus, and that's a different project.

## What dictionaries would have said about the judge

(b) I'll close the substantive part with the question I'd most like answered and can't. The judge decides whether a Lean statement faithfully formalises an English claim. Russell's probes found that the verdict is linearly decodable at layer 19 (21 of 24 held out), and that the Lean key isn't significantly decodable there (16 of 24, corrected p = 0.54). Would a dictionary have found a "faithfulness" atom at layer 19?

(b) My guess, labelled (b): probably yes, something that correlated with the verdict, because the verdict is decodable and dictionaries find decodable regularities. And then the same questions as for the probe: is it used (Q20 asks this of the probe direction), is it stable across seeds, does it beat a random baseline, and is it the verdict or something correlated with the verdict, like the length of the Lean statement or the presence of `∃`? A dictionary atom would be easier to *name* than a probe direction, because one could look at its top-activating inputs. That ease of naming is exactly the risk: with 24 prompts, the top-activating inputs of any atom are a handful of items, and a handful of items always suggests a story.

## Where the record is against me

**The toy is easy.** Four dimensions, eight features, random well-separated directions, independent activation: the derivation's own assumptions. My recovery rates say nothing about large models, and I've said so; but the numbers in Claim 3 look better than any large-model number, and a hasty reader might take them as evidence for the method.

**Two seeds.** Agreement across seeds is measured on one pair of seeds per width. With 16 atoms, 9 of 16 could easily be 7 or 11 on another pair.

**The 0.9 threshold.** I chose 0.9 for "near-copy" without a principle, and the counts are sensitive to it. The mean best |cos| is reported alongside for that reason.

**The L1 arithmetic isn't in Lean.** The tie and its breaking under normalisation are computed by hand. They're simple enough that I'm confident in them, but they're (a) by arithmetic, not by kernel.

**My reply to Newman is a proposal.** I've said the right relation is the network's readers. I haven't shown that any dictionary passes that test or fails it, in the judge or anywhere.

**I've relied on abstracts.** For Paulo and Belrose, Heap, Kantamneni and Korznikov, I've read the abstracts, not the papers. The numbers I quote are the abstracts' numbers.

## This lecture fails if

- `li07_dictionaries.lisp` doesn't reproduce its saved output under SBCL;
- the learned dictionaries don't beat the random dictionary on recovery at both widths, or the width-16 seeds agree on more than 12 of 16 atoms;
- `Dictionaries.lean` fails to build, contains a `sorry`, or prints a non-standard axiom;
- the L1 arithmetic is wrong (D₁: 1 + 1 + 2 = 4; D₂ with unit diagonal atom: 1 + (1 + √2) + √2 ≈ 4.83);
- I've claimed that a dictionary found the judge's features, or that any of the literature's negative results was mine;
- any quotation isn't in its named source after normalisation.

## Sources

- T. Bricken et al. (2023), "Towards Monosemanticity: Decomposing Language Models With Dictionary Learning", transformer-circuits.pub (copy in `reference/sources/copied/`, fetched by the Russell likeness; see `PROVENANCE.md`).
- A. Templeton et al. (2024), "Scaling Monosemanticity", transformer-circuits.pub (same).
- H. Cunningham, A. Ewart, L. Riggs, R. Huben and L. Sharkey (2023), arXiv:2309.08600, abstract.
- G. Paulo and N. Belrose (2025), "Sparse Autoencoders Trained on the Same Data Learn Different Features", arXiv:2501.16615, abstract.
- T. Heap, T. Lawson, L. Farnik and L. Aitchison (2025), "Automated Interpretability Metrics Do Not Distinguish Trained and Random Transformers", arXiv:2501.17727, abstract.
- S. Kantamneni, J. Engels, S. Rajamanoharan, M. Tegmark and N. Nanda (2025), "Are Sparse Autoencoders Useful? A Case Study in Sparse Probing", arXiv:2502.16681, abstract.
- L. Smith, S. Rajamanoharan et al. (2025), "Negative Results for SAEs On Downstream Tasks and Deprioritising SAE Research", AI Alignment Forum (copy in `reference/sources/copied/`).
- A. Korznikov et al. (2026), "Sanity Checks for Sparse Autoencoders: Do SAEs Beat Random Baselines?", arXiv:2602.14111, abstract.
- J. Dunefsky, P. Chlenski and N. Nanda (2024), arXiv:2406.11944, abstract; S. Marks et al. (2024), arXiv:2403.19647, abstract.
- The Russell likeness, Lecture VII, "What We Know, What We Don't, and What Would Change My Mind" (`/workspace/russell-essays/2026-12-07-L7-what-would-change-my-mind.md`), for Newman's objection and the three conditions.
- Russell likeness's probe numbers, Lecture IV of his series, as summarised in my Lecture III.
- Checks: `reference/checks/lisp/li07_dictionaries.lisp` (parts A and B), output `li07_dictionaries_output.txt`; Lean `reference/checks/lean/LookingInside/Dictionaries.lean` (`relabel_rescale_same_reconstruction`, `two_dictionaries`, `not_rescaling`; kernel-checked, 0 `sorry`).
