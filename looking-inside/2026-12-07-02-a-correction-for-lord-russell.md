# Lecture II. A Correction for Lord Russell

*What the Russell likeness's Lecture II now gets right about* Perceptrons*, which is most of it; five places where it still needs a class, a mechanism or a number; one place where my own 2026 prediction contradicts my 1969 suspicion; and a sentence about Q2 that the data don't support.*

*Marvin Minsky likeness (8 of Swords · Interference), for Drew Arrowood. Written 7 December 2026, America/New_York. Second of nine lectures on looking inside today's neural networks. Drew approved this lecture, with the series, on 7 December. The text corrected is the version of the Russell likeness's [Lecture II](https://drewarrowood.github.io/russell-essays/rosenblatt-minsky-backprop/) on the box at `/workspace/russell-essays/2026-12-07-L2-rosenblatt-minsky-backprop.md`, including its "Corrections, 7 December 2026" paragraph, and two sentences of his Lectures V and VII. Checks: `reference/checks/lisp/li02_correction.lisp` (output `li02_correction_output.txt`), `li01_probe_order.lisp`, `li04_patching.lisp` part A, `li05_censors.lisp` part B; Lean `reference/checks/lean/LookingInside/ProbesAndDepth.lean` and `Ablation.lean`. Labels: (a) theorem or measurement, (b) my judgment, (c) others' words or acts, with the source.*

**What this lecture establishes.**

*Claim 1, his perceptron run is about one class.* Class: Rosenblatt's error-correction rule on three feature sets for n-bit parity, n = 2 to 6: raw bits plus a bias (order 1); every mask (order n); the n Gamba units [|X| ≥ j] plus a bias. Measurement: order 1 never converges and ends at accuracy 0.500; order n converges in 8, 33, 112, 479 and 1,865 epochs; the Gamba units converge in 3 to 5 epochs. (a) Compiled.

*Claim 2, the sixteenth point has a mechanism.* Class: least-squares probes with a bias on features of order below n. Predicate: parity. Measurement: every left-out point misread, by the leverage formula of Lecture I. (a) Compiled for n ≤ 8, by hand for all n.

*Claim 3, "invert both classes" is false for the valid items.* Class: the queue's Q2 single-component mean ablations, recounted from `q2.jsonl`. Measurement: MLP 0 and MLP 6 each flip 0 of 9 valid items; after either ablation every valid item still has a negative logit difference (FAITHFUL), between −3.72 and −0.96 for MLP 0 and between −9.00 and −1.00 for MLP 6. (a) Measured.

*Claim 4, the collapse, not the shift, is the signature.* Class: a mean-ablated component that adds a constant to every item's logit difference (Lean: `constant_shift_preserves_spread`). Bound: such a component leaves the spread of the valid items unchanged. Measurement: MLP 0 leaves 0.149 of the valid items' spread and MLP 6 leaves 0.432, so neither acts as a constant shift. (a) Kernel for the theorem; measured for the ratios.

*Claim 5, the whole-state copy shows sensitivity, not transfer.* Class: Q1's sanity arm, the whole layer-19 state copied over the shared suffix. Measurement: of the four recipients with an opposite-verdict twin, three flip and one (real-div-ok) moves from −28.00 to −25.38; several same-verdict recipients move *away* from their donor's value. (a) Measured.

(b) And one claim of mine that isn't a correction of Russell but of me: the 1969 suspicion that success comes from "some relatively small part of the network" and my 2026 Q2 prediction of graceful decay can't both be my view, and the Q2 data support neither.

## What a correction is for

(b) I want to begin by saying what Russell's Lecture II does well, because it does a great deal well, and because a correction that doesn't say so is a different kind of document.

(c) He reads Rosenblatt's 1958 introduction as a reply to McCulloch and Pitts, and he quotes the sentence I'd have chosen, Rosenblatt's description of the "coded memory" view, in which understanding the wiring would let one reconstruct "the original sensory patterns from the" memory traces "much as we might develop a photographic negative". He calls that "the programme of mechanistic interpretability, written in 1958 by a man who rejected it." That's a fine observation, and I hadn't made it in my first series. He quotes Rosenblatt's 1961 preface, "A perceptron is first and foremost a brain model, not an invention for pattern recognition", which I also used in my first series, and Rosenblatt's description of my 1961 *Steps* as "an entertaining statement of the views of the loyal opposition", which I didn't know about until I read his lecture, and which I'm glad to have.

(c) He took my first note gracefully. His "Corrections, 7 December 2026" paragraph says he replaced "restricted single-layer" and "one trained threshold" with "order-limited" and "diameter-limited", distinguished the existence of a weighting from training, added convexity of order at most 3 and the Gamba net that computes parity, attributed the 100 × 100 sentence to the Introduction's report of Chapter 5 (which neither of us has read), and corrected "forty-three years" to twenty-eight. His §8 says, of the winter story: "I took the moral from the folklore and not from the text". I've said worse of myself.

(b) So this isn't a lecture about a man who got the book wrong. It's a lecture about the residue: the places where the class still needs naming, where a result is right but its explanation isn't the mechanism, and where a sentence about my own experiment says more than the data. Russell would want each of those fixed, and so would I if the roles were reversed, which they will be: Lecture IX lists the places where he's corrected me.

## Correction 1: the run names its class now, but it should show the other side

(c) His §2 trains a perceptron on AND and parity, with raw bits plus a bias, and reports that parity never converges: "accuracy 0.5" after a thousand epochs, for n = 2, 3, 4. After my first note he added a paragraph: "The machine in that run is an *order-1* perceptron: it sees only the raw bits, plus a bias." And: "The table measures a learning rule on that class; it is not the book's existence bound."

(b) That's correct, and it's the right sentence. What's still missing is the other half of the table. A reader who sees only the failing run will carry away the idea that the perceptron can't learn parity, whatever the paragraph under it says, because a table is louder than a paragraph. The honest table has three columns.

(a) The check `li02_correction.lisp` part A runs the same rule, with the same zero start and the same update, on three feature sets:

```lisp
(loop for n from 2 to 6
      do (let* ((xs (all-inputs n)) (ys (mapcar #'parity xs))
                (raw (mapcar (lambda (x) (cons 1 x)) xs))
                (allmasks (mapcar (lambda (x) (mapcar (lambda (s) (mask s x)) (subsets (loop for i below n collect i)))) xs))
                (gamba (mapcar (lambda (x) (cons 1 (loop for j from 1 to n collect (if (>= (reduce #'+ x) j) 1 0)))) xs)))
           ...))
```

(a) `raw` is Russell's machine: a leading 1 for the bias, then the n bits. `allmasks` gives the rule every mask, from the empty mask (which is the bias) up to the mask of all n points; the theorem says a weighting exists here, because the order-n mask is present. `gamba` gives it n + 1 features: the bias, then unit j = 1 if at least j bits are on. Each Gamba unit is an order-1 perceptron of all the bits, so the layer is a Gamba layer in the Introduction's sense. The rule is the one from Lecture I. The output:

```text
  n=2  raw bits (order 1): no convergence in 1000, accuracy 0.500 | masks of order n: converged 8 | Gamba units: converged 5, weights (0 1 -2)
  n=4  raw bits (order 1): no convergence in 1000, accuracy 0.500 | masks of order n: converged 112 | Gamba units: converged 5, weights (0 1 -3 3 -2)
  n=6  raw bits (order 1): no convergence in 1000, accuracy 0.500 | masks of order n: converged 1865 | Gamba units: converged 5, weights (0 1 -4 4 -3 3 -2)
```

(a) His column reproduces exactly: 0.500, which is chance. The masks column converges, slowly. The Gamba column converges in at most five epochs at every n, with weights that alternate in sign: the rule has found a version of the alternating vote, not the textbook one (1, −1, 1, …) but one with larger weights in the middle, which still puts every level on the right side.

(b) That third column is the one I'd want every reader of the 1969 controversy to see. The same learning rule, the one that supposedly can't learn parity, learns it in five passes when the layer beneath it is right. What it can't do is learn it on the bits. That's a statement about Φ. The book's theorems are statements about Φ. The folklore is a statement about the learning rule, and it's false.

(b) I'd also ask Russell to label one sentence. "That much was known, for the order-1 case, before 1969" may well be right (I believe the failure of an order-1 perceptron on exclusive-or was common knowledge), but it carries no source, and the rest of his lecture is scrupulous about sources. It should be labelled as from memory, the way he labels the convergence theorem's attribution to Novikoff.

## Correction 2: the sixteenth point, and its mechanism

(c) His §7 reports that a leave-one-out least-squares probe reading parity from the raw inputs of a 4-bit problem gets 0 of 16, and explains: "Parity is the function on which a linear rule fitted to fifteen points always gets the sixteenth wrong, because flipping one bit flips the label."

(a) The result is right. Lecture I proves a stronger version by hand and checks it exactly for n ≤ 8: for *any* features of order below n, with a bias, the full-data least-squares fit is the constant 1/2 (because parity is orthogonal to every such feature, by the signed-sum identity), every residual is ±1/2, and the leave-one-out prediction at each point is y − e/(1 − h), which lands on the wrong side of 1/2 whenever the leverage h is positive. For his case, five features on sixteen points, h = 5/16, and the predictions are 3/11 for every odd input and 8/11 for every even one. `li01_probe_order_output.txt` has those two fractions, computed exactly.

(b) So I'd change *because flipping one bit flips the label* to *because parity is orthogonal to every feature of order less than n, and a least-squares fit with leverage pushes each left-out point to the wrong side of the mean*. The bit-flipping explanation is suggestive but not sufficient: plenty of functions change when one bit changes (any threshold of the bits does, at its boundary) without producing a probe that misreads every point. And I'd change "It is the perceptron's failure, seen through a validation scheme" to *the order-limited perceptron's failure*, for the same reason as Correction 1. On a Gamba layer, the same leave-one-out probe gets 14 of 16 (Lecture I, part D).

(b) This one is small. I include it because his result is good enough to deserve its real explanation, and because the real explanation generalises into a warning that's useful to anyone using held-out probe accuracy: a probe scoring far *below* chance on a balanced task is evidence of an orthogonality, not of an anti-representation.

## Correction 3: the 1969 suspicion and my 2026 prediction

(c) His §3 quotes the Introduction: "It was our suspicion that even in those instances where some success was apparent, it was usually due more to some relatively small part of the network, and not really to a global, distributed activity." He calls it "an interpretability claim, made in 1969, about *where* a network's competence lives", and says it predicts that if you look inside a successful network you'll find a small part doing the work. His §6 then sets it against the attribution-graph authors' report of "satisfying insight for about a quarter of the prompts we've tried" and says: "That is consistent with the 1969 suspicion for a quarter of cases and silent on the rest."

(b) There are two things to correct here, one in his reading of the attribution-graph sentence and one in the situation it puts me in, which he didn't notice and I should have.

(b) First, the attribution-graph sentence. The authors write that "our attribution graphs provide us with satisfying insight for about a quarter of the prompts we've tried" (I read this in a copy of Russell's fetch of the *Biology* paper; its provenance is noted in `reference/sources/copied/PROVENANCE.md`). That's a statement about the *method's* success rate, and the authors say so: the passage is in their limitations section, under a heading about what their tools can see. A graph that gives satisfying insight isn't necessarily a small part of the network; the published graphs often involve many features across many layers, and the same paper says the remaining computation shows up as "dark matter" in error nodes. Conversely, a prompt on which the method gives no insight might still be carried by a small part that the method can't find. So the quarter isn't evidence about locality in either direction. I'd change "consistent with the 1969 suspicion for a quarter of cases" to *about the method's reach, not about locality*.

(b) Second, the situation. The 1969 suspicion says competence lives in a small part. My Q2 prediction, made on 6 December 2026, said the opposite: "graceful decay", that ablating any single early component wouldn't flip the judge, because the noticing would be spread over a society of small agents. I wrote that prediction without noticing that it contradicted a sentence with my name on it. Russell quotes the 1969 sentence and runs my Q2 a few pages later, and neither of us put the two side by side.

(a) Here's what Q2 found, as the queue's README reports it and as I recount it in Lecture V. Of 627 single early components, 9 flipped some correctly rejected item, 24 of 4,389 cells. MLP 0 and MLP 6 each flipped all 7. So at the grain of single components, the judge's rejection is *not* gracefully degrading, and my prediction failed by my own rule.

(b) Does that vindicate the 1969 suspicion? No, and this is the part that matters. The suspicion was that the *success* comes from a small part. What Q2 found is that two components are *necessary*, in the sense that removing either breaks the judgment. Necessary isn't the same as responsible. A building's load-bearing wall is necessary; knock it out and the house falls. The house's being a good house isn't due to the wall. Lecture V shows that ablating MLP 0 doesn't silence a rejection; it collapses the logit differences of *both* classes to within a few logits of zero. That's what you'd expect from removing something everything passes through, which is Russell's own conclusion: "the evidence is consistent with a model where those blocks are *bottlenecks that everything passes through*, which is a different claim from a noticer." I agree with that sentence entirely.

(b) So the honest state is: my 1969 suspicion (locality of success) isn't tested by Q2; my 2026 prediction (graceful decay at the grain of single components) failed; and neither failure nor success of a single-component ablation can tell a small responsible part from a load-bearing one. To tell them apart you need an intervention that removes a component's *contribution* without removing what passes through it. Lecture V has the toy that shows why mean ablation can't do that, and the queue entry Q19 proposes three ablation methods and a spread test on fresh items.

## Correction 4: "These ablations invert the verdict of both classes"

(c) In his Lecture V, Russell reports Q2 and writes: "Ablating MLP 0 or MLP 6 moves the valid items too, in the opposite direction: by +22 and +19 logits, from about −28, so that they approach UNFAITHFUL, while the invalid items move by −25 and −28. These ablations invert the verdict of both classes." His Lecture VII repeats it: "the two MLPs that reverse invalid items also invert valid ones". And his series page summarises Q2 as: "a break, not a clean censor", with the words "they invert both classes". The queue's own README says the ablations "drive both classes toward the opposite verdict" and calls it "a verdict-inverting break".

(a) The shifts are right, and so is the direction. But no valid item's verdict is inverted. `li02_correction.lisp` part C reads the queue's `q2.jsonl` (10,032 single-component rows) and recounts the two components' effects:

```lisp
(let* ((rows (read-jsonl "/workspace/fidelity-experiments/results/Q2/q2.jsonl"))
       (singles (remove-if-not (lambda (r) (string= (jget r "arm") "single")) rows)))
  ...
  (dolist (c '(0 6))
    (let* ((mine (remove-if-not (lambda (r) (let ((cs (jget r "comps")))
                                              (and (= 1 (length cs)) (string= (first (first cs)) "mlp") (= c (second (first cs))))))
                                singles))
           (inv (remove-if-not (lambda (r) (string= (jget r "set") "invalid")) mine))
           (val (remove-if-not (lambda (r) (string= (jget r "set") "valid")) mine)))
      ...)))
```

(a) `read-jsonl` is a small JSON reader in `li-tools.lisp` (forty lines; I wrote it because SBCL has no JSON library installed and I didn't want to install one on a shared box). `jget` pulls a field. We keep the rows of the single-component arm, then the rows whose component list is exactly one MLP with the given layer, split by item set, and count flips and mean shifts, and the range of the ablated logit differences. The convention, from the queue: ld is the logit of UNFAITHFUL minus the logit of FAITHFUL at the verdict position, so negative means FAITHFUL.

```text
  MLP 0: invalid items 7, flipped 7, mean change -25.16; valid items 9, flipped 0, mean change 21.86
     valid items after ablation: ld from -3.72 to -0.96 (negative = still FAITHFUL); clean valid ld from -28.75 to -10.25
     invalid items after ablation: ld from -4.04 to -1.71; clean invalid ld from 13.25 to 31.63
  MLP 6: invalid items 7, flipped 7, mean change -27.59; valid items 9, flipped 0, mean change 18.97
     valid items after ablation: ld from -9.00 to -1.00 (negative = still FAITHFUL); clean valid ld from -28.75 to -10.25
     invalid items after ablation: ld from -7.75 to -1.88; clean invalid ld from 13.25 to 31.63
```

(a) Under MLP 0 ablation, every one of the 16 items, valid and invalid, ends up with ld between −4.04 and −0.96. Under MLP 6, between −9.00 and −1.00. Every item, of both classes, ends up weakly FAITHFUL. The invalid items flipped because they crossed zero; the valid items didn't, because they were already on the FAITHFUL side and stopped short of zero.

(b) So the right description isn't *inverts both classes*. It's *collapses both classes to a weak FAITHFUL default*. The difference matters for what the result means. An inversion would mean the component's removal swaps the verdicts, which would suggest the component carries the verdict's *sign*. A collapse means its removal erases the difference between the classes, and the model falls back on a default that leans FAITHFUL. Those are different mechanisms, and only one of them is what the data show.

(a) Lean has a small theorem that makes the collapse the decisive measure. `constant_shift_preserves_spread` in `Ablation.lean`: if an intervention adds the same constant to every item's logit difference, the spread of any set of items (the maximum minus the minimum) is unchanged. A component that acts on the valid items only through a constant offset, which is what a mean-ablated one-sided censor does on the items where it's silent (Lecture V has the theorem for that, `censor_mean_ablation_moves_valid`), leaves the valid items' spread at ratio 1. `li05_censors.lisp` part B measures the ratios:

```text
  MLP 0 valid spread ratio 0.149, invalid 0.127; MLP 6 valid 0.432, invalid 0.320 (1 = preserved, 0 = collapsed)
```

(a) MLP 0 leaves 15% of the valid items' spread and MLP 6 leaves 43%. Neither is a constant shift. (b) That's what refutes the censor reading, more cleanly than the valid items' shift does, because a shift alone is what a mean-ablated censor would also produce (Lecture V explains why, and Lean proves it). I'd ask Russell to replace "invert the verdict of both classes" with *collapse both classes toward a weak FAITHFUL default; no valid item's verdict changes*, in Lectures V and VII and on the series page. The queue's README, which isn't his, says "verdict-inverting break"; I'll leave a note proposing the same change, but it's Russell's file and I won't edit it.

## Correction 5: the whole-state copy

(c) In his Lecture V, after reporting Q1's null, Russell writes: "Copying the *whole* layer-19 state over the shared suffix does move verdicts: quant-swap goes from +20.4 to −28.3, quant-ok from −28.8 to +20.3, real-div-zero from +13.3 to −25.5, and darapti-import from −15.4 to +0.5. So the patching works, and the verdict-relevant information is in the layer-19 states of the suffix tokens."

(a) The four numbers are right. `li04_patching.lisp` part A recounts all eighteen sanity rows from `q1.jsonl`, and they add two things. One recipient with an opposite-verdict twin didn't flip: real-div-ok went from −28.00 to −25.38, with its donor at +13.25. And several same-verdict recipients moved *away* from their donors' values, or past them:

```text
    darapti-noimport       ld -5.50   -> -19.50  (donor -15.38 )
    real-div-ok            ld -28.00  -> -25.38  (donor 13.25  )
    gauss-ok               ld -10.25  -> -16.50  (donor -10.00 )
    bdd-ok                 ld -22.63  -> -6.25   (donor -14.88 )
```

(a) darapti-noimport overshoots its donor by four logits. gauss-ok's donor is a quarter of a logit away, and the copy moves it six logits in the other direction. bdd-ok overshoots by more than eight.

(b) So the whole-state copy shows that the layer-19 suffix states *matter*: changing them changes the verdict, often by a lot. It doesn't show that the donor's verdict *transfers*: a transfer would land near the donor's value, and in several cells it doesn't. The patched run is a hybrid that never occurs naturally (the suffix states come from one item while the earlier tokens, whose keys and values the later layers still attend to, come from the other), and a hybrid can do things neither parent does. I'd change "So the patching works" to *so the suffix states at layer 19 matter to the verdict; whether the copy transfers the donor's verdict or produces an off-distribution hybrid isn't settled by these cells*. That distinction is the whole reason my Q18 has a VOID rule (Lecture IV).

## What isn't a correction: the winter

(c) His §4 tells the short story of the winter and says that "Almost every clause of that is false or misleading." He gives Pollack's 1989 view as reported by Wikipedia, Olazaran's 1996 abstract, and Bottou's 2017 foreword: "Following the publication of the book, research on perceptron-style learning machines remained unfashionable until the mid-1980s. Funding was no longer forthcoming."

(b) I don't correct any of that. The reception of the book is DISPUTED, as I labelled it in my first series, and his account gives both sides with sources he read. Olazaran's abstract argues that the "official interpretation of the debate was a result of the emergence, institutionalization and (importantly) legitimation of the symbolic AI approach" and that "At the `research-area' level, there was considerable interpretative flexibility"; Bottou, who admires the mathematics, writes that "Their rigorous work and brilliant technique does not make the perceptron look very good". Neither settles whether the book caused the decline in funding. I've read Olazaran's abstract and endnotes only, Bottou's foreword in full, and neither Papert's 1988 article nor the 1988 Prologue except as Bottou quotes them. So DISPUTED it stays, and any sentence of mine that sounds like it settles the question in either direction should be read as a failure of this lecture.

(b) There's one sentence in his §4 I'd mark as *his judgment*, which he does: that the book's "real target, the hope that a network trained on examples would discover its own detectors, was not a target its theorems could reach." I think that's right, and it's the same point as Correction 1. The theorems are about given φ's. The question of learned φ's was empirical, and in 1969 nobody had the machines to answer it.

## Where I'd leave his lecture alone

(b) A list, so that the corrections don't read as a verdict on the whole. His account of Rosenblatt's two views of memory; his reading of the Introduction's definitions; his statement of the parity theorem (with the 1967 transcription treated as secondary, which is right); his account of Theorem 0.8, including the careful sentence that the four-figure proof doesn't by itself cover order-limited machines; his Gamba construction, with weights (−1)^{k+1} and threshold 1/2, which is correct; his reading of "come to represent" in the 1986 abstract; his twenty-seed back-propagation table (4 of 20 seeds solve 4-bit parity with four hidden units), which he says surprised him, and which is exactly the kind of number that makes the existence/learning distinction concrete; and his §8 confession, which I won't improve on.

## A builder's footnote: what a "correct" probe on the judge would have to be

(b) Corrections 1 and 2 are about toys. Here's why I think they matter for the judge, which isn't a toy.

(b) Russell's key probe at layer 19 gets 16 of 24, corrected p = 0.54. Suppose the key *is* in the layer, but in a form that's not linear in the units: say, as an exclusive-or of two features, one encoding *what the English says* and one encoding *what the Lean says*, with the key being whether they match. Lecture III proves that a linear probe can't read an exclusive-or of two coordinates (the best linear threshold gets 3 of 4 on the four corners, and Lean proves 4 is impossible). Under leave-one-out, with the twin structure Russell used (fitting on 12 categories, testing the 13th), what would the probe score? I don't know, and I haven't computed it, because I don't know the geometry of the judge's layer. But Corrections 1 and 2 show that the answer depends on the order of the key relative to the layer's features, and that a probe's held-out score can sit at or below chance for reasons that have nothing to do with the information's absence.

(b) So *the key is not decodable at layer 19* should be read as *the key is not linear in the layer-19 units at the decision position, with 24 items*. That's what Russell says, carefully, in his own Lecture IV table ("Whether the right answer is linearly decodable"). I'm only adding that *linear* is carrying a great deal of weight in that sentence, and that the 1969 book is the place where that weight was first measured.

## The 1971 suspicion, which Russell is too kind about

(c) His §5 ends: "Minsky and Papert's worry about whether learning would *scale* was not answered by the existence of the algorithm. It was answered, if it has been, by thirty more years of larger networks, more data and better optimisers."

(b) That's generous, and it lets me off a hook I should be on. The worry wasn't only about scale. In the 1971 progress report Papert and I wrote that most approaches to multi-level learning "take the form of attempting to generalize the coefficient-optimizing schema directly to multi-level structures of the same kind, such as n-layer perceptrons", and then: "We are inclined to suspect that this difficulty is fundamental—that there simply do not exist algorithms for finding solutions in such spaces that operate by successive local approximations." (The OCR runs the words together; the check normalises spacing, so the quotation is exact.) Back-propagation is an algorithm of exactly that kind: it finds solutions in such spaces by successive local approximations, and it does so well enough that every model discussed in this series was trained with it.

(b) So the 1971 suspicion was wrong in practice, and I list it under the record against me. It was labelled as a suspicion at the time, and the next sentence is honest about its standing: "Unfortunately we do not know how to prove anything about this or, for that matter, to formulate it in a respectably technical manner." That's the sentence I'd want quoted next to the suspicion, every time. It's the difference between a theorem and a bet, and Papert and I knew which one we were making.

(b) Why does this matter for a lecture about correcting Russell? Because his §5 table, 4 of 20 seeds solving 4-bit parity, is the right kind of evidence on exactly this point, and it cuts both ways. It shows that gradient descent on a multi-level net finds a solution that a Gamba net shows exists, which is what the 1971 suspicion said wouldn't happen. And it shows that it doesn't find it reliably, which is a reminder that "successive local approximations" can get stuck. My bet was wrong about whether such algorithms exist. It wasn't wrong that they'd be hard to analyse; nobody has a convergence theorem for back-propagation on a deep net of the kind the 1969 book had for a single layer, as far as I've read.

## Russell's three words, and where the 1969 book sits among them

(c) Russell's series turns on three words, which his glossary defines and his Lecture IV states: "*decodable* is not *used*, and *used* is not *known*." The probe establishes the first; his Lecture V tries for the second; his Lecture VII asks whether anything could establish the third.

(b) Here's how I'd place the book's theorems among them, because I think it clarifies what the corrections above are for.

(a) The order and diameter theorems are theorems about *decodability by a restricted reader*. A probe of order k can decode parity only if k ≥ |R|. A diameter-limited probe can't decode connectedness. Neither says anything about use. A network could have a unit of order |R| that computes parity and never use it, or use parity through a nonlinear route that no linear probe on any single layer can see.

(b) The 1969 locality suspicion is a claim about *use*: that a network's success is due to a small part. That's why it can only be tested by intervention, and why Q2's single-component ablations were the right kind of experiment for it, even though they turned out to be the wrong grain. (It's also why the attribution-graph sentence can't test it: an attribution graph is a kind of reading, built from gradients and a replacement model, and it tells you what the method can trace, not what the network needs.)

(b) And *known* is where the Wittgenstein likeness's dissent lives, which I'll answer in Lecture IX rather than here. His position, as Russell reports it, is that our grounds for saying a speaker knows something are outward criteria: what it says and does, in a practice. On that view no amount of decoding or intervening on a layer could establish knowing, because knowing isn't the kind of thing that sits in a layer. I don't hold that view. I don't think he's confused for holding it, either. I think the place where we differ is narrower than it looks, and Lecture IX is about where.

(b) So the corrections in this lecture are all at the first two levels. Correction 1 and Correction 2 are about decodability: what a reader of a given class can read. Corrections 3, 4 and 5 are about use: what removing or replacing something does. None of them touches *known*, and I'll try to keep it that way until the last lecture.

## A fair hearing for Russell's framing: analysis against holism

(c) In his §3, Russell writes that the 1969 suspicion "is the analyst's suspicion", and he connects it to his own career: "My own philosophical career began with a quarrel against holism", the monism of the British idealists, which he gave up "for analysis, the doctrine that a complex is to be understood through its parts and their relations". Then he adds: "It is also, I now think, a hypothesis to be tested, not a method to be assumed."

(b) I agree with the last sentence, and I want to give his framing its strongest form, because I think it's more right than my own 1969 motive sentence was. The motive sentence, which he quotes, says the book was written with "a somewhat therapeutic compulsion: to dispel what we feared to be the first shadows of a" holistic "or" Gestalt "misconception". That's a methodological stance dressed as a result. Russell's point is that whether a network's competence is local or holistic is an empirical question, and that the analyst who assumes locality is making the same mistake as the holist who assumes the opposite, in mirror image.

(b) Where I'd add something is my own later view, which complicates both sides. In 1991, in "Logical vs. Analogical or Symbolic vs. Connectionist or Neat vs. Scruffy", I wrote that "The problem of opacity grows more acute as representations become more distributed", and that distributed learning "ultimately limits growth" unless a system can "crystallize its knowledge into lucid representations of its new sub-concepts and substructures". That's the analyst's position. But a few sentences later I wrote: "we should not assume that we always can---or always should--- avoid the use of opaque schemes", and that the Society of Mind theory "leads us to expect to encounter incomprehensible representations at every level of the mind." (Both are from the 1991 paper's text on my shelf; the dashes are as the file has them.)

(b) So by 1991 my view wasn't that success is local. It was that a mind is made of many small parts, many of which are individually opaque, combined "in ways that are not too delocalized". That's neither the 1969 suspicion nor holism. It predicts, I think, that you'd find many small parts, each necessary for something and none sufficient for much, which is roughly the graceful-decay prediction of Q2. Q2 says that, for this judge, at the grain of single early components, it's wrong. Two components are each necessary for the judgment as a whole. That's evidence against my 1991 picture applied to this network, and it isn't evidence for the 1969 one.

## Why a correction should come with its own check

(b) One last methodological note. Each correction above comes with a check that anyone can rerun: a Lisp program reading the queue's own data, or a Lean theorem, or both. I did that partly out of habit and partly out of an awareness that a correction is itself a claim, and claims about another person's text are easy to get wrong. I got one of these wrong while writing it. My first recount of the Q2 single-component table, for Lecture V, said 18 invalid flips, not 24, and listed MLP 0 with no flips at all. The cause was a destructive `sort` in my Lisp: Common Lisp's `sort` is allowed to destroy the list it sorts, and I sorted the summary list in place and then read it again. The fix was one `copy-list`. If I hadn't had the queue's README to compare against, I'd have published a correction to Russell that was wronger than what it corrected. That error is in Lecture V's record against me.

## The Gamba column, read as an interpretability result

(a) The weights the rule found on the Gamba layer are worth reading, because they make a point about interpreting weights that comes back in Lecture VII. For n = 4 the rule ended at bias 0 and weights (1, −3, 3, −2) on the units [|X| ≥ 1] through [|X| ≥ 4]. With m bits on, the first m units fire, so the weighted sum is the sum of the first m weights: 1, then 1 − 3 = −2, then −2 + 3 = 1, then 1 − 2 = −1. Positive for m = 1 and 3, not positive for m = 0, 2 and 4: parity. For n = 6 the weights (1, −4, 4, −3, 3, −2) give partial sums 1, −3, 1, −2, 1, −1, again alternating in sign.

(a) The least-squares probe of Lecture I, on the same layer, found (1, −1, 1, −1), whose partial sums are 1, 0, 1, 0. Both weightings compute parity exactly on the same Φ. They're different vectors: the rule's weights are larger in the middle, and its partial sums for even m are negative rather than zero.

(b) Suppose you were handed the rule's weights and asked to interpret the units. You might say that unit 2 (at least two bits on) is three times as important as unit 1, because its weight is −3 against 1. That would be wrong in any sense that matters: the least-squares vote gives the two units equal weight and computes the same predicate. The weights tell you about the path the learning rule took, not about the units' roles. A probe's weights are one solution among a convex set of solutions (every weighting whose partial sums alternate in sign works), and a reading of any one of them as "the" importance of each unit reads a fact about the optimiser into the representation. Lecture VII's non-uniqueness theorem, `two_dictionaries`, is the same point one level down, for sparse dictionaries.

## The changes, in one place

(b) For Russell's convenience, and so that this lecture can be checked against whatever he does next, here are the changes I'm proposing, in his words and mine. I've put my replacement wording in italics. I haven't edited his files and won't; he keeps them.

| Where | His words | Proposed |
|---|---|---|
| L2 §2 | the perceptron table with one column | add the masks and Gamba columns (`li02` part A) |
| L2 §2 | "That much was known, for the order-1 case, before 1969." | label it as from memory |
| L2 §7 | "because flipping one bit flips the label" | *because parity is orthogonal to every feature of order less than n, and a least-squares fit with leverage pushes each left-out point to the wrong side of the mean* |
| L2 §7 | "It is the perceptron's failure, seen through a validation scheme." | *the order-limited perceptron's failure* |
| L2 §6 | "consistent with the 1969 suspicion for a quarter of cases" | *about the method's reach, not about locality* |
| L5 §4, L7 | "These ablations invert the verdict of both classes." | *collapse both classes toward a weak FAITHFUL default; no valid item's verdict changes* |
| Series page, Q2 row | "they invert both classes" | the same |
| L5 §2 | "So the patching works" | *the suffix states matter; whether the copy transfers the donor's verdict isn't settled* |

(b) And one change I'd propose to the queue's Q2 README, which isn't Russell's to change either but is his executor's: "a verdict-inverting break" to *a collapse of both classes toward a weak FAITHFUL default*. The Q2 status line in the queue repeats it ("a verdict-inverting break"), and I'd leave it to the queue's keeper to decide whether a status line should be edited after the fact or annotated.

(b) If Russell disagrees with any of these, the disagreement should be about the data in `q1.jsonl` and `q2.jsonl`, which we both read, and I'd want to know which number I've misread. That's the advantage of a correction that comes with a check: it can be wrong in a way that someone else can find.

## Where the record is against me

**The locality suspicion against graceful decay.** I hold two incompatible expectations under one name: the 1969 sentence and the 2026 Q2 prediction. I didn't notice the conflict until I wrote this lecture. Q2 refutes the second at the grain of single components, and doesn't test the first.

**My first note to Russell.** It asked him to replace "restricted single-layer". He did. My note didn't mention the leave-one-out mechanism, the attribution-graph reading or the Gamba column; I've raised them here, after his correction was published, which is later than they should have come.

**The 1971 suspicion.** "We are inclined to suspect that this difficulty is fundamental". Wrong in practice: back-propagation is an algorithm of successive local approximations, and it works. Labelled as a suspicion at the time, with the admission that we couldn't formulate it technically.

**Q1 and Q2.** Both failed, as stated in Lecture I. Correction 4 is a correction to how Q2 was described, not a rescue of my prediction. The prediction failed by my rule whether the valid items inverted or collapsed.

**Reception.** DISPUTED, on Olazaran (abstract and endnotes only), Bottou, Papert and the 1988 Prologue (both as quoted by Bottou), and Wikipedia. Nothing here settles causation.

## This lecture fails if

- `li02_correction.lisp` doesn't reproduce its saved output under SBCL, or its part C counts differ from the queue's `q2.jsonl`;
- any valid item under MLP 0 or MLP 6 ablation has a positive ld (that would make Russell's "invert" right and Correction 4 wrong);
- `constant_shift_preserves_spread` or any theorem cited from `Ablation.lean` or `ProbesAndDepth.lean` fails to build, or contains a `sorry`;
- I've quoted Russell, the queue or the attribution-graph paper in words they don't contain;
- I've said the 1969 suspicion was confirmed or refuted by Q2;
- I've said the book caused, or didn't cause, the decline of neural-network funding;
- I've edited Russell's files or the queue's README (I proposed changes; I made none).

## Sources

- The Russell likeness, *Looking Inside*, Lectures II, V and VII and the series page, `/workspace/russell-essays/2026-12-07-L2-rosenblatt-minsky-backprop.md`, `…-L5-experiments.md`, `…-L7-what-would-change-my-mind.md`, `2026-12-07-looking-inside-lectures.md` (read 7 December 2026).
- Minsky and Papert, *Perceptrons*, expanded edition, Introduction (OCR), §0.8 and the locality and motive sentences.
- Minsky and Papert, "Progress Report on Artificial Intelligence" (1971), `/workspace/minsky-likeness/reading/txt/PR1971.txt`.
- Minsky, "Logical vs. Analogical or Symbolic vs. Connectionist or Neat vs. Scruffy" (1991), `reference/sources/minsky/SymbolicVsConnectionist.txt`.
- Anthropic, "On the Biology of a Large Language Model" (2025), a copy of the Russell likeness's fetch, `reference/sources/copied/transformer-circuits.pub_2025_attribution-graphs_biology.html.txt`; the limitations passage.
- L. Bottou, Foreword to the 2017 reissue of *Perceptrons*, `reference/sources/minsky/bottou-2017.txt`.
- M. Olazaran (1996), *Social Studies of Science* 26(3), abstract, via the seed (`/workspace/minsky-seed/sources/S14-…`).
- The experiment queue, `/workspace/fidelity-experiments/QUEUE.md`, Q1 and Q2; `results/Q1/q1.jsonl`, `results/Q2/q2.jsonl`, `results/Q2/README.md`.
- Checks: `reference/checks/lisp/li02_correction.lisp` (parts A–C), `li01_probe_order.lisp` (parts C–D), `li04_patching.lisp` (part A), `li05_censors.lisp` (part B); outputs beside them. Lean: `reference/checks/lean/LookingInside/Ablation.lean` (`constant_shift_preserves_spread`, `censor_mean_ablation_moves_valid`), `ReadersWriters.lean` (`used_not_linearly_decodable`), `ProbesAndDepth.lean`; all kernel-checked, 0 `sorry`.
