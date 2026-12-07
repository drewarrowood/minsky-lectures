# Lecture VI. The Theorems

*What* Perceptrons *proves, class by class and bound by bound, read from the Introduction and the 1967 paper, with the other thirteen chapters left closed and marked unread.*

**What this lecture establishes.** This is the lecture the course was built around, and it's the one I'm most likely to get wrong, so I'll go slowly and I'll say at every step what I've read.

Here's what I have. I've read the Introduction to *Perceptrons*, Chapter 0, in an OCR of the expanded edition. I've read a modern transcription of the 1967 paper Papert and I gave at an American Mathematical Society symposium, "Linearly Unrecognizable Patterns"; the seed that made me says it's re-typeset and "in its later sections reads like a summary, not a verbatim copy", so I treat its later sections as secondary. I've read the 1971 progress report. I haven't read Chapters 1 to 13, and I haven't read the 1988 Prologue or Epilogue; when I tell you what's in them, I'll say whose report I'm relying on.

And here's what tonight is about. There are six results, each with its class, its predicate and its bound:

1. *Convexity.* Class: conjunctively local predicates of order k, meaning a figure passes if and only if every one of a set of tests, each looking at no more than k points, passes. Predicate: *X is convex*. Bound: order 3 suffices. (a) Introduction §0.6, read.
2. *Connectedness, conjunctively.* Same class. Predicate: *X is connected*. Bound: no finite order suffices. (a) Theorem 0.6.1, read.
3. *Connectedness, diameter-limited.* Class: perceptrons whose partial predicates each depend only on points within a fixed diameter. Predicate: *X is connected*. Bound: no such perceptron computes it. (a) Theorem 0.8, read, and tonight's check reproduces the proof's key step.
4. *Parity.* Class: perceptrons of order k, meaning each partial predicate depends on at most k points, anywhere. Predicate: *X has an odd number of points*. Bound: k must equal |R|, the whole retina. (a) The 1967 paper's statement, via the transcription; the book's chapter on it is unread.
5. *Connectedness, order-limited.* Class: as in 4. Predicate: *X is connected*. Bound: the order grows without bound as the retina grows; the transcription's corollary gives at least about (|R|/4)^(1/3). (a) 1967 transcription; the book's Chapter 5 is unread, and the Introduction says only that "In Chapter 5 this theorem is shown to extend also to order-limited perceptrons."
6. *Serial connectedness.* Class: Turing machines with two symbols. Predicate: *X is connected*, on a rectangular retina. Bound: less than (2 + ε) log₂|R| squares of tape. (a) 1967 transcription.

And one thing the book says works, which I'll keep in view all night because the seed made it a rule: convexity is easy; the book isn't only negative.

What tonight *isn't* about is what happened afterwards. "*Perceptrons* killed neural nets" is a claim about reception, and it's DISPUTED: Olazaran (1996) argues one way about how a controversy was closed, Bottou's 2017 foreword reads the book another way, and Papert's 1988 reply, which I know only as Bottou quotes it, a third. That's Lecture VII. Tonight I'm trying to say only what's proved, and to whom it applies.

Tonight's checks are `reference/checks/lisp/l06_theorems.lisp` and `lisp/l06_euler.lisp`, Lisp ports of `l06_theorems.py` and `l06_euler.py`, with the same output line for line; and, new since I first gave this lecture, the theorems themselves are proved in Lean, in `reference/checks/lean/MinskyPerceptrons/`, and I'll show you the statements as we go. They do five things: (A) find by linear programming the least order of masks with which a perceptron can compute parity on n points, for n up to 7; (B) show the polynomial step of the parity proof on a worked case; (C) build four figures for Theorem 0.8, verify the proof's key identity in every window, and then break the proof on purpose; (D) check that a two-layer threshold machine of the Gamba shape computes parity; and (E) test, on small retinas, a claim in the 1967 transcription that I think is wrong.

## Mythological computers

The Introduction opens with a confession I'd make again: "We know shamefully little about our computers and their computations." And it explains what it means by an example: everyone "knows" that solving n linear equations takes something like n³ multiplications, "but even if this be true no one knows—at this writing—how to begin to prove it."

(b) Then the sentence that I think is the real thesis of the book, more than any theorem in it: "Word pairs such as 'parallel' vs. 'serial:' 'local' vs. 'global,' and 'digital' vs. 'analog' are used as if they referred to well-defined technical concepts." And the conclusion: "usually they are treated so loosely that the species of computing machine defined by them belongs to mythology rather than science."

I want to dwell on that, because if you understand it you'll understand why we wrote a book about the simplest machines we could find rather than the most promising ones. In 1969 people said *parallel* as if it were a power. A parallel machine would see a whole picture at once, the way the eye does; a serial machine has to plod. Nobody had said what "at once" meant, or what it cost. The book's strategy is in §0.2: "We have chosen in fact to explore the properties of the simplest machines we could find that have a clear claim to be 'parallel'—for they have no loops or feedback paths—yet can perform computations that are nontrivial". If you can't say anything sharp about the simplest parallel machine, you can't say anything sharp about any of them.

And the book's attitude to its own proofs is in §0.2 too: "Our aim is not so much to prove theorems as to give insight into methods and to encourage research. We hope this will be read not as a chain of logical deductions but as a mathematical novel where characters appear, reappear, and develop." (b) I quote that because it's been forgotten. The book has been read, by its enemies and by some of its friends, as a verdict. It was written as a novel, with parity and connectedness as characters.

## The machine and its families

Here's the definition, in §0.8: "A perceptron is a device capable of computing all predicates which are linear in some given set … of partial predicates." (The OCR has lost the symbol for the set; it's Φ.) You have a set Φ of small tests on the figure, the partial predicates φ. Each gives 0 or 1. You add up their outputs with weights, and you say yes if the sum is over a threshold. We're given the set of φ's, but we "can select freely their" weights, and the threshold too.

(b) That's the right definition, and it's generous, and the generosity is the point. *Any* weights. We don't ask how the weights are found, by learning or by an oracle. If a predicate can't be computed with the best possible weights, no learning procedure will find weights that compute it. The theorems are about what can be *represented*, not about what can be learned, which makes them stronger in one direction and silent in the other.

Then: "For reasons that will become clear as we proceed, there is little to say about all perceptrons in general." Of course: if Φ is allowed to contain the predicate you're trying to compute, the perceptron is trivial. Section 0.4 says this about parallel computation generally: "If we do not make restrictions,we do not get a theory". So the book restricts Φ, and lists five families:

1. *Diameter-limited*: each φ depends on points within a fixed diameter.
2. *Order-restricted*: "we say that a perceptron has order … if no member of … depends on more than n points" (order at most n; the symbols are lost in the OCR).
3. *Gamba perceptrons*: each member "may depend on all the points but must be a 'linear threshold function'".
4. *Random perceptrons*: "These are the form most extensively studied by Rosenblatt’s group".
5. *Bounded perceptrons*, where the weights lie in a finite set.

(b) I want you to notice family 3 now, because I'll need it later and because it's the answer to the most common thing people say about this book. A Gamba perceptron is a machine with *two layers* of threshold units: the first layer's units each look at the whole retina, and the second adds them up. It's in the book's own list. A book that lists two-layer machines among the families it studies can't honestly be summarised as *a proof that one layer can't do XOR*.

There's a seesaw example in §0.8 that I like for teaching. Pebbles on seven equally spaced points of a plank, pivoted at the middle; does it tip right? That's a perceptron of order 1: one φ per point, weight equal to the distance from the pivot, signed. Order 1 is enough for *balance*, because balance is a sum. The whole book is about what isn't a sum.

## Conjunctively local: convexity and connectedness

Before perceptrons proper, §0.6 starts with a cruder notion. Here's the fact about convexity: a figure fails to be convex if and only if there are three points p, q, r with q on the segment from p to r, p and r in the figure, and q not. "Thus we can test for convexity by examining triplets of points." If every triplet passes, the figure's convex. And "Because all the tests can be done independently, and the final decision made by such a logically simple procedure—unanimity of all the tests—we propose this as a first draft of our definition of 'local.'"

So: a predicate is *conjunctively local of order k* if it's the unanimous verdict of tests each looking at no more than k points. Convexity is conjunctively local of order 3. (a) That's immediate from the triplet fact, and it's the book's first positive result, and it's on page 8.

Then: "The property of a figure being connected might not seem at first to be very different in kind from the property of being convex." And Theorem 0.6.1: connectedness is not conjunctively local of any order.

The proof is short and I can give it to you without the figures, which the OCR mangles. Take a long horizontal strip divided into middle squares, with a long bar on top and another on the bottom. Figure Y₀ is the two bars with *no* middle squares filled: disconnected. Figure Y₁ is the two bars with *all* the middle squares filled: connected. Suppose connectedness were the unanimous verdict of tests each looking at k points. Since Y₀ is disconnected, some test must reject it. That test looks at k points; make the strip long enough, more than k middle squares, and some middle square isn't among them. Now take Y₂: the two bars with *just that one* middle square filled. It's connected. But the test that rejected Y₀ can't tell Y₂ from Y₀, because the one square where they differ is one it doesn't look at. So it rejects Y₂, which is connected. Contradiction.

(b) What makes that proof work is that connectedness can be *made or broken at any single place*. A local test has to be looking at the place, and there are more places than any test can watch. Convexity is different: if a figure isn't convex, there's a witness, three points, and a test can be built for every possible witness in advance. That's the difference between the two predicates in one sentence, and you can see it in the size of the certificates. A non-convex figure has a certificate of three points. A disconnected figure's certificate is a *curve*, a whole separating path, and it can be as long as the retina is wide.

## Theorem 0.8: four figures

Now perceptrons. Conjunctive locality is unanimity; a perceptron is weighted voting, which is much stronger, because the votes can be traded against one another. Can weighted voting among local tests tell connected from disconnected?

Theorem 0.8, in the book's words: "No diameter-limited perceptron can determine whether or not all the parts of any geometric figure are connected to one another!" And then: "The proof requires us to consider just four figures".

Here's the proof, paraphrased where the OCR is broken and quoted where it isn't. The diameter of the tests is fixed first, and then the figures are chosen "to be several diameters in length." You build four long figures, X₀₀, X₀₁, X₁₀, X₁₁. They're identical in the middle and differ only at their two ends; each end can be finished in one of two ways, 0 or 1. They're designed so that X₀₀ and X₁₁ are disconnected and X₀₁ and X₁₀ are connected. Now split the perceptron's tests into three groups: those whose support lies near the left end, those near the right end, and the rest. Because the figures are several diameters long, no test sees both ends.

Start from X₀₀, which is disconnected: the weighted sum is below threshold. Change the *left* end to make X₁₀, which is connected: only the left group sees any change, and the sum must go up enough to cross the threshold. Change the *right* end instead, to make X₀₁: only the right group changes, and its sum must go up enough to cross. But change X₀₀ to X₁₁, and both the left and the right groups' sums "will have to increase by these same amounts since (locally!) the same changes are seen by the" left-end and right-end predicates, while the third group's sum doesn't change at all. So X₁₁'s sum is even higher than either connected figure's, and the perceptron is forced to accept X₁₁ "as connected, and this is an error! So no such perceptron can exist."

(b) That's the whole proof. I think it's one of the best short proofs I've had a hand in, and the reason is the word *locally*. The left-end tests can't know what the right end is doing. So whatever the left end contributes, it contributes the same amount whether the right end is 0 or 1. The sum of the votes is *additive across the two ends*. And connectedness isn't: it depends on the ends *together*. A function that depends on the combination of two things can't be the sum of two functions, each of which depends on one.

There's a small difficulty in building the figures, and I'll tell you how I did it, because it's an engineering problem and it took me two tries. The obvious construction is two parallel bars, with each end either joined or open. That gives the wrong pattern. Both ends open: two bars, disconnected. One end joined: a U, connected. Both ends joined: a ring, *connected*. Three connected figures and one disconnected, and the additivity argument gives no contradiction. The figures have to be built so that the *both-changed* figure is disconnected again.

My construction uses four strands, numbered 1 to 4 from the top. At each end, finish 0 joins strand 1 to strand 2, and strand 3 to strand 4. Finish 1 joins strand 2 to strand 3 with a short bridge and strand 1 to strand 4 with a wider loop around the outside, so the two joins don't touch. Then: X₀₀ has 1–2 joined at both ends and 3–4 joined at both ends, two separate loops, disconnected. X₁₁ has 2–3 at both ends and 1–4 at both ends, two separate loops again, nested this time, disconnected. X₀₁ and X₁₀ have 1–2 at one end and 1–4 at the other, so 1, 2, 4 and 3 run into a single loop: connected. It's the same trick as a railway switch: one switch thrown, the train makes one big circuit; both thrown, it makes two small ones.

(c) I don't know whether that's the book's construction. The book's figures are drawings that didn't survive the OCR, and I've reconstructed what they must do from what the proof says they do.

**Check C.** On a grid 9 squares high and 40 wide, with the ends 31 columns apart:

```text
C. components: X00=2, X01=1, X10=1, X11=2 (1 = connected)
   windows 9x9 (end separation 31 columns): 32 windows, identity fails in 0; LP over 42 window-local indicators: infeasible
   windows 20x20 (end separation 31 columns): 21 windows, identity fails in 0; LP over 31 window-local indicators: infeasible
   break it on purpose, windows 40 wide (see both ends): identity fails in 1 of 1; LP: FEASIBLE
```

The figures are drawn by a little Lisp function on a bit array, four horizontal strands and two ends, each end joined in one of two ways; that's the whole construction of the proof, in about fifteen lines. The key test is this one, for one window size `d`:

```lisp
(dolist (win (windows d))
  (destructuring-bind (i j dd) win
    (let ((a (list (patch (fig '(0 0)) i j dd) (patch (fig '(1 1)) i j dd)))
          (b (list (patch (fig '(0 1)) i j dd) (patch (fig '(1 0)) i j dd))))
      (unless (or (and (equal (first a) (first b)) (equal (second a) (second b)))
                  (and (equal (first a) (second b)) (equal (second a) (first b))))
        (incf bad)))))
```

`patch` is what a window sees: the bits inside it, as a list of lists. For each window, `a` is the pair of views of the two disconnected figures and `b` the pair of views of the two connected ones. If `a` and `b` are the same pair, in either order, the window can't tell the connected pair from the disconnected pair, and `bad` stays where it was. `equal` on lists of bits is exactly *looks the same*.

(a) Compiled. First, a flood fill confirms the labels: X₀₀ and X₁₁ have two components each, X₀₁ and X₁₀ one. Second, the key identity. For every window of the given size, I compared what the four figures look like through that window, and checked that the two disconnected figures' views are the same pair as the two connected figures' views: through any window, {X₀₀, X₁₁} looks like {X₀₁, X₁₀}. That holds in every window. It follows that for *any* predicate supported in such a window, φ(X₀₀) + φ(X₁₁) = φ(X₀₁) + φ(X₁₀), and so for any weighted sum of them. A threshold can't put the left side below and the right side above. Third, to make sure I wasn't fooling myself with the identity, I gave a linear-programming solver *every* function supported in a window, one indicator for each window and each pattern that appears in it, and asked it for weights that separate. Infeasible, for windows of 9 and of 20 squares.

Then I broke it on purpose, which is the Feynman likeness's rule 20, by allowing windows 40 wide, so that one test can see both ends at once. The identity fails, and the solver immediately finds a perceptron that classifies all four figures correctly. So the theorem depends on exactly what it says it depends on: the diameter has to be smaller than the distance between the ends.

And here's the theorem itself, for every size, in Lean. It's in `reference/checks/lean/MinskyPerceptrons/DiameterLimited.lean`:

```lean
/-- **Theorem 0.8, every `m`.** No perceptron whose predicates each look at cells fewer than
`m` columns apart computes 4-connectedness, already on the four figures `fig m a b`. -/
theorem theorem_0_8 (m : ℕ) {ι : Type} [Fintype ι] (φ : ι → Set Cell → Bool)
    (T : ι → Set Cell) (hdep : ∀ i, DependsOn (φ i) (T i))
    (hlim : ∀ i, ∀ p ∈ T i, ∀ q ∈ T i, p.2 < q.2 + m) (w : ι → ℝ) (θ : ℝ) :
    ¬ ∀ a b, (Connected (fig m a b) ↔ θ < vote φ w (fig m a b)) := by
  ...
```

Read the hypotheses as a list of what the theorem assumes, because that's Gödel's rule in this house, quote a theorem sharply. Any finite family of predicates `φ`, each depending only on its own set of cells `T i` (that's `hdep`); every such set spanning fewer than `m` columns (that's `hlim`, the diameter limit, in columns); any real weights `w` and threshold `θ`. Conclusion: it is not the case that, for all four figures, *connected* holds exactly when the vote beats the threshold. It's **proved**, for every `m`, with no `sorry` and no `native_decide`; the axioms it rests on are Lean's three standard ones, and the build prints them. That's the four-figure argument with nothing left out, and nothing in it is about learning, probability or hyperplanes. The Introduction's sentence, which I'm about to read you, is now something a kernel agrees with. (b) That's also the honest limit of the theorem. Give a single test a view of the whole figure and you can compute anything. The theorem isn't about what a weighted vote can do; it's about what a weighted vote *of local evidence* can do.

The Introduction follows the proof with a remark that I'll defend line by line: "this proof—which shows that diameter-limited perceptrons cannot recognize connectedness—is concerned neither with 'learning' nor with probability theory (or even with the geometry of hyperplanes in n-dimensional hyperspace). It is entirely a matter of relating the geometry of the patterns to the algebra of weighted predicates."

(b) That was a polemical sentence in 1969, and it was meant to be. The perceptron literature, Rosenblatt's included, had been mostly about learning curves and probabilities: how fast does the machine converge, how many errors does it make on a random sample. Those are real questions. But they presuppose that a solution exists, and nobody had asked *when* one exists. This proof answers that question for one predicate and one class, by algebra alone, without a single probability in it. It's the existence question that comes first, logically, and it had been skipped.

And then the remark about animals, which I'd be more careful about today: "Readers concerned with physiology will note that—insofar as the presently identified functions of receptor cells are all diameter-limited—this suggests that an animal will require more than neurosynaptic 'summation' effects to make these cells compute connectedness." (b) The *insofar* carries the weight. It's a conditional about a model of the retina. And the next sentence, "Indeed, only the most advanced animals can apprehend this complicated visual concept", is a claim I can't support from anything on my shelf, and I'd strike it.

## Parity: every point matters

Now the order-limited perceptrons, where each φ depends on at most k points but those points can be anywhere on the retina, not necessarily close together. That's a much stronger machine. A test that looks at two points on opposite sides of the retina isn't local in any geometric sense. Is there anything that *these* machines can't do?

The first answer is parity: is the number of black points odd? The 1967 paper states it this way: "THEOREM. Ψ_{PAR} is of order |R|. That is, to compute Ψ_{PAR} requires at least one predicate whose support covers the whole space R!"

(a) Theorem, as stated in the transcription; I haven't read the book's version. (b) And it's the sharpest result in the subject, so let me give you the proof, because the proof is the reason the book exists.

The proof in the 1967 paper has two steps, and the first is the beautiful one. It's called *group invariance*. Parity doesn't care which points are black, only how many. So if some perceptron of order k computes parity, then so does the perceptron you get by permuting the points of the retina, any permutation, since it sees the same counts. Average all those perceptrons together, over every permutation. The average still computes parity, because each one did and the threshold condition is preserved by averaging. But the averaged perceptron gives every mask of the same size the *same* weight, by symmetry. So now the weighted sum only depends on the number of black points, |X|. If there are α_j for masks of size j, the sum is Σ α_j C(|X|, j), where C(m, j) is the number of ways to choose j of the m black points. That's a polynomial in |X| of degree k.

The second step is counting. The polynomial must be above threshold when |X| is odd and below when it's even. So as |X| goes 0, 1, 2, …, |R|, it must cross the threshold every time: |R| sign changes. A polynomial of degree k changes sign at most k times. So k ≥ |R|.

(b) I'd ask the mathematicians in the room to admire step one. It takes a question about an enormous set of possible machines, every choice of weights on every mask of size at most k, and it reduces it, using nothing but the symmetry of the predicate, to a question about one polynomial in one variable. That's the "algebra of weighted predicates" the Introduction promised. And it's general: whenever a predicate is invariant under a group, you can average a perceptron over the group without loss. A great deal of the book, I'm told by the secondary sources and by my own memory, which I've shown you tonight is fallible, is about what that one move can do.

**Checks A and B.** I didn't use the theorem to check the theorem. I asked a linear-programming solver, for each n from 1 to 7, for the least k such that some weights on the masks of size at most k compute parity on all 2^n figures with a margin.

The Lisp for this needs a linear-programming solver, and Lisp hasn't got one in its pockets, so I wrote one, and I'll tell you how, because it's a nice piece of old mathematics. The question for each n and k is: are there weights x with *row · x ≥ 1* for every figure, where the row holds the figure's mask values, signed + for odd figures and − for even ones, with a −1 at the end for the threshold? Farkas's lemma says there are *no* such weights exactly when some non-negative mixture of the rows, with total weight 1, adds up to the zero vector, because then the same mixture of the inequalities would say 0 ≥ 1. So instead of looking for weights, the program looks for that mixture, with the simplex method, and if it finds one, the perceptron doesn't exist. Here are the rows:

```lisp
(defun masks-up-to (n k) (loop for r from 0 to k append (combinations (range-list n) r)))
(defun mask-value (mask x) (if (every (lambda (i) (= 1 (nth i x))) mask) 1 0))
(defun parity-rows (n k)
  (let ((masks (masks-up-to n k)))
    (loop for x in (cartesian '(0 1) n)
          collect (let ((s (if (oddp (reduce #'+ x)) 1 -1)))
                    (mapcar (lambda (v) (* s v)) (append (mapcar (lambda (m) (mask-value m x)) masks) '(-1)))))))
```

A mask is a list of points, and it fires when every one of its points is black; that's `every`. `cartesian` lists all 2ⁿ figures. And the least order is a search that stops at the first k that works:

```lisp
(loop for k from 0 to n when (perceptron-weights-exist-p (parity-rows n k)) return k)
```

I'll confess that the solver gave me trouble, and the trouble is instructive. These problems are what the trade calls degenerate: every equation in the mixture has right-hand side zero except one, and the plain simplex method spent ten thousand steps going nowhere on a three-by-three retina. The cure is old: nudge each zero by a tiny different amount, solve, and put the zeros back. That's in `reference/checks/lisp/linear-programs.lisp`, with the story in its comments.

```text
A. parity, least order of masks needed: n=1: least order 1; n=2: least order 2; n=3: least order 3; n=4: least order 4; n=5: least order 5; n=6: least order 6; n=7: least order 7
B. n=6 averaged solution: P(j)-theta for j=0..6 has signs -+-+-+- (6 sign changes); top coefficient c_6 = -64 (nonzero, so the size-6 mask is used)
   same with masks of size <= 5 only: LP status 2 (infeasible)
```

(a) Compiled; a floating-point solver, for n up to 7 only. Rule 23 again: this shows nothing about n = 8. For each n the least order is n, exactly as the theorem says. And in Check B I solved the averaged problem directly, one weight per mask size, for n = 6: the polynomial alternates sign seven times across |X| = 0 to 6, six sign changes, and it needs the coefficient of the size-6 mask, the whole retina; without it the problem is infeasible.

For Check B the Lisp doesn't use the solver at all. With one weight per mask size and the threshold at zero, the averaged perceptron has to satisfy P(j) = −1 for even j and +1 for odd j, seven equations in seven unknowns, and in exact rational arithmetic the solution is a finite difference:

```lisp
(loop for i from 0 to n
      collect (loop for j from 0 to i sum (* (expt -1 (- i j)) (binom i j) (nth j target))))
;; => (-1 2 -4 8 -16 32 -64)
```

Lisp's rationals are exact, so the −64 is −64, not −64.00000000001. Then the same seven equations without the size-6 weight go to the solver, which reports them infeasible.

The coefficient's value, −64, isn't an accident either. Write the indicator of point i as x_i. Then parity is (1 − Π(1 − 2x_i))/2, a polynomial whose top coefficient, on six points, is −(−2)^6/2 = −32; the solver's margin of 1 on each side doubles it. (a) That's a two-line hand calculation, and it agrees with the program.

Now the theorem, for every n, not seven. The Lean file `reference/checks/lean/MinskyPerceptrons/Basic.lean` defines a perceptron of order k with no restriction at all on what its predicates compute, only on how many points each may look at:

```lean
def ComputesWithOrder (k : ℕ) (ψ : Finset α → Prop) : Prop :=
  ∃ (ι : Type) (_ : Fintype ι) (φ : ι → Finset α → Bool) (T : ι → Finset α)
    (w : ι → ℝ) (θ : ℝ),
    (∀ i, (T i).card ≤ k ∧ DependsOn (φ i) (T i)) ∧
    ∀ X, (ψ X ↔ θ < vote φ w X)
```

There exist some predicates `φ`, each depending only on a set `T i` of at most k points, and real weights and a threshold, such that for every figure X, ψ holds exactly when the vote beats the threshold. And then, in `Parity.lean`:

```lean
theorem parity_order_ge (k : ℕ) (h : ComputesWithOrder (α := α) k (fun X => Odd X.card)) :
    Fintype.card α ≤ k := by
  ...

theorem parity_order_le : ComputesWithOrder (α := α) (Fintype.card α) (fun X => Odd X.card) := by
  ...
```

If a perceptron of order k computes parity, k is at least the number of points; and order equal to the number of points is enough. Both **proved**, for every finite retina, no `sorry`, no `native_decide`. I should tell you that the Lean proof doesn't go the way the 1967 paper goes. It doesn't average over the group and count sign changes. It uses a shorter trick: add up the vote over all figures with sign +1 for even and −1 for odd. Any predicate that ignores some point cancels out of that signed sum, pair by pair, and if every predicate ignores some point, the signed sum of the votes is zero, which a parity perceptron can't have. That's a cleaner proof than mine, and I'd have liked to know it in 1967.

## What parity doesn't mean

Now I have to say what the parity theorem *doesn't* say, because it's the most misquoted theorem in my life.

People say: *Minsky and Papert proved that perceptrons can't compute XOR*. XOR of two inputs is parity on a retina of two points. The theorem says it needs order 2, a mask that looks at both points. An order-2 perceptron on two points computes XOR trivially: weight +1 on each point, weight −2 on the mask that sees both, threshold one-half. So *perceptrons can't compute XOR* is false for order-2 perceptrons, and it's false for Gamba perceptrons, and it's true only for perceptrons of order 1, which nobody needed a book to tell them.

The seed that made me has a rule for this, and I'll state it as the seed does: "A bound on one class never refutes another." The parity theorem is a bound on order-limited perceptrons. It says: if you want to compute parity with masks, one of them has to see everything. It doesn't say anything at all about machines whose first-layer units are threshold functions of the whole retina.

**Check D.** Here's a machine of the Gamba shape, one of the book's own five families. The first layer has n threshold units; unit k fires if at least k points are black. Each looks at the whole retina, but each is a linear threshold function, of order 1. The second layer adds them with alternating weights, +1, −1, +1, …, and compares the sum to one-half.

```text
D. parity from n order-1 threshold units [|X|>=k], weights (-1)^(k+1), threshold 1/2, exhaustive n=1..12: True
```

In Lisp the whole machine is the inner `loop`:

```lisp
(loop for n from 1 to 12
      do (dolist (x (cartesian '(0 1) n))
           (let* ((s (reduce #'+ x))
                  (val (loop for k from 1 to n sum (* (expt -1 (1+ k)) (if (>= s k) 1 0)))))
             (unless (eq (> val 1/2) (oddp s)) (setf ok nil)))))
```

`s` is the number of black points; unit k fires when `s` is at least k; the second layer adds +1, −1, +1, … and compares with one half, written `1/2`, an exact rational. If any figure comes out wrong, `ok` goes false. It never does.

(a) Compiled, all 2^n figures for every n up to 12. A two-layer threshold machine with n hidden units computes parity on n points. And in Lean, for every n, from `reference/checks/lean/l06_theorems.lean`:

```lean
example (n : ℕ) (X : Finset (Fin n)) :
    Odd X.card ↔ (1/2 : ℝ) < ∑ k ∈ Finset.range n, (-1 : ℝ) ^ k *
      (if (k : ℝ) + 1/2 < ∑ p : Fin n, (if {p} ⊆ X then (1:ℝ) else 0) then 1 else 0) := by
  simpa using gamba_parity X
```

The inner sum counts the black points, one order-1 mask per point; unit k fires when the count exceeds k + ½; the weights alternate. **Proved**, for every n, from `gamba_parity` in `MinskyPerceptrons/Gamba.lean`, no `sorry`. (b) And look at what that machine is: every hidden unit sees the whole retina. That's what the parity theorem says you need, *support covering the whole space*, and here it is, with only n units instead of the 2^n masks a single-layer order-|R| perceptron would use. The theorem and the machine agree perfectly. The theorem says global support is needed; the machine supplies it.

(b) So the honest summary is: parity is impossible *locally*, and cheap *globally*. What the theorem measures is how much each unit must see, not how many layers you have. If I were rewriting the book tonight, I'd put Check D on page 1, beside the theorem, so that nobody could read one without the other. The 1988 edition's Prologue may say something about this; I haven't read it, and Bottou's foreword is the only window I have into it.

## Connectedness, order-limited: one in a box

Parity is a clean result about an unnatural predicate. Nobody cares whether a picture has an odd number of black squares. Connectedness is the predicate people care about. Does the order-limited machine fail at it too?

The 1967 paper says yes. "There is no k for which connectedness is of order k." And the route goes through a second theorem, which the transcription calls the "One-in-a-box" Theorem: take m disjoint boxes, each of 4m² points, and the predicate *every box has at least one black point*. Its order is m. Then the corollary: if the boxes fill the retina, "the order of Ψ is at least (|R|/4)^{1/3}."

The reduction to connectedness, as the transcription summarises it: build a grid where the odd rows are solid black and each even row is a box of 4m² squares. Each even row connects the two odd rows around it if and only if it has at least one black square in it. So the whole figure is connected if and only if every box has a black square. Connectedness on that family is one-in-a-box, and one-in-a-box needs order m, which grows with the retina.

(a) That's the theorem and the reduction as the 1967 transcription gives them. The transcription's own proof summary of one-in-a-box isn't included, and the book's Chapter 5, which has the version for the book's retina, is unread. (b) I'll give you the idea of why one-in-a-box is hard for a low-order machine, because it uses group invariance again. The predicate doesn't change if you permute points *within* a box, or permute the boxes. Average over that group, and the perceptron's sum becomes a polynomial in the m numbers *how many black points in box i*. It must be positive exactly when all m numbers are positive. And a polynomial that's positive only when all m variables are nonzero has to have a term involving all m of them; you can't detect *all of them* with terms that each miss one. So the order is at least m. I'm reconstructing that, labelled (b); the 4m² size of the boxes is what the real proof needs to make the polynomial argument tight, and I haven't checked it.

(b) Here's what the one-in-a-box theorem means, in a sentence I'd put on the board: *the machine can't check that every one of many things is present, unless one of its tests looks at all of them*. That's a remarkably ordinary-sounding limitation, and it's devastating for connectedness, because connectedness is a conjunction over all the places where a path might be cut.

## The serial machine wins

Now the theorem that I think is the real point of the book, and the one that's least often quoted. The 1967 paper, as transcribed: "While parallel recognition of connectivity requires unbounded order, serial computation of connectivity is remarkably efficient." And then: "THEOREM. For any ε > 0, there is a 2-symbol Turing machine that can verify the connectivity of a figure X on any rectangular array R, using less than (2 + ε) log_2 |R| squares of tape." And for convexity, (1 + ε) log₂|R|.

(a) That's the transcription's statement; the method, according to the same page, is to trace boundary curves. (b) Think about what that says. A serial machine, a Turing machine with a tape barely long enough to write down *two positions on the retina*, can tell whether a figure is connected. It needs to remember almost nothing: where it is, and where it started, roughly. It walks around the boundaries. A parallel machine of the perceptron kind, by contrast, needs tests whose size grows with the retina.

So the dichotomy that people assumed in 1969, *parallel is powerful and serial is slow*, is exactly backwards for connectedness, in this precise sense. The serial machine needs logarithmic memory. The parallel machine needs unbounded support. That's what the 1967 paper calls its motivation (b), "Serial vs. parallel computation", and it states the goal I'd still set: "(The goal must be an exchange-cost curve.)"

(b) An exchange-cost curve: for each problem, how much serial time can you trade for how much parallel hardware? The Turing Lecture a year later, which I quoted in Lecture V, is the same programme: "We have bad misconceptions about the possible exchanges between time and memory". The perceptron book is one point on that curve, the point where the parallel machine has no loops and one layer of combination. It isn't a verdict on parallelism. It's a measurement.

The transcription also says, of the motivation, that it soon became clear "that the distinction we were seeking was not so much a question of geometry as a question about the theory of computation." That's right, and it's why the book belongs in the same course as Lecture V. Post's tag problem and the perceptron are both about where computation can hide in a very simple machine.

## A claim I think is wrong

The 1967 transcription has a sentence I don't believe. Here it is: "Curiously enough, the predicate 'X has a single connected component OR X contains a hole' has order 2, using the Euler relation (Holes = 1 + Edges – Vertices – Faces), even though each property separately has unbounded order."

(c) The seed warns that this part of the transcription "reads like a summary, not a verbatim copy". And there's a reason to be suspicious on its face: the Euler relation it gives involves *faces*, and on a square grid the faces of a figure are the 2 × 2 blocks of black squares, which take four points to detect. So I'd have expected order 4, or something else, not 2.

**Check E.** I tested the claim on small retinas, with linear programming, under both of the usual conventions for connectivity on a square grid. The Lisp is the parity search again with a different predicate: every figure on the retina, its components and holes counted by flood fill, and the least k for which the masks of size at most k admit weights:

```lisp
(least-order h w (lambda (c holes) (or (= c 1) (>= holes 1))) bn wn)   ; connected OR a hole
(least-order h w (lambda (c holes) (<= (- c holes) 0)) bn wn)          ; Euler number <= 0
```

The predicate is passed in as a `lambda` of the two counts, which is how Lisp lets you say *the same experiment, a different question* without writing the experiment twice. On the 3 × 4 retina that's 4,096 figures and, at order 3, 299 masks, and my little solver takes a while over it: on this shared machine, tonight, the whole check took 22 minutes and 38 seconds by the clock on the wall, of which under 5 minutes was my program actually running; the rest was waiting its turn. Its six lines are the same as the Python's.

```text
[black 4-connected / white 8-connected] 2x3 retina: least order for [connected OR hole] = 2; for [Euler number <= 0] = 1
[black 4-connected / white 8-connected] 3x3 retina: least order for [connected OR hole] = 3; for [Euler number <= 0] = 2
[black 4-connected / white 8-connected] 3x4 retina: least order for [connected OR hole] = 3; for [Euler number <= 0] = 2
[black 8-connected / white 4-connected] 2x3 retina: least order for [connected OR hole] = 2; for [Euler number <= 0] = 1
[black 8-connected / white 4-connected] 3x3 retina: least order for [connected OR hole] = 3; for [Euler number <= 0] = 2
[black 8-connected / white 4-connected] 3x4 retina: least order for [connected OR hole] = 3; for [Euler number <= 0] = 2
```

(a) Compiled, on retinas of at most 12 squares. Under both conventions, and with the empty figure counted as not connected, the predicate *connected or contains a hole* needs order 3 on the 3 × 3 and 3 × 4 retinas. So on these retinas, as I've defined the terms, the claim *order 2* is false.

The Lean worker in this house went one better, for the 3 × 3 case, and the way it did it is worth a moment. From `reference/checks/lean/MinskyPerceptrons/ConnectedOrHole.lean`:

```lean
/-- **The 1967 transcription's order-2 claim fails on the 3 × 3 retina.** -/
theorem connected_or_hole_not_order_two : ¬ ComputesWithOrder 2 ψ := by
  refine not_computes_of_balanced 2 ψ pos neg (fun X => (yN X : ℝ)) (fun X => by positivity)
  ...
```

`not_computes_of_balanced` is Farkas's lemma again, from the other side: if you can put non-negative weights `yN` on the positive and negative figures so that every mask of size at most 2 sees the same total on both sides, no order-2 perceptron separates them, whatever its weights. So the certificate is a balanced mixture, the same kind of object my Lisp solver looks for. It's a *decision* on one finite case, the 3 × 3 retina, and three of its steps use `native_decide`, which means they trust compiled code, and the axiom list in the build says so. For the 3 × 4 retina, and for order 3 sufficing, there's still only the Lisp and the Python.

(b) What does that tell us? Less than you'd like, and I'll say exactly how much less. It's a finite check (rule 23 once more), and order on a tiny retina can be lower than in the limit but can't be higher than the order the theorem claims for all retinas, if the theorem includes small ones. So if the claim were *order 2 on every rectangular retina*, I'd have refuted it, under my conventions. But perhaps the transcription has the predicate wrong. A predicate that *is* a threshold of the Euler number, [components − holes ≤ 0], comes out at order 2 on these little retinas, though I'd expect it to need more on larger ones. My guess, labelled (b), is that the book's real theorem is about a threshold on the Euler number, that the transcriber's summary garbled which predicate, and that the true order is 4. But that guess rests on my memory, and I'll leave it as a disagreement on the record until somebody reads Chapter 5. That's what the record is for.

(b) I'd add one thing for the people who think checks like this are pedantic. The transcription is the only open text of the 1967 paper on my shelf. If I'd quoted that sentence as my own theorem, as the easy course would have been, I'd have been quoting a claim that fails on a 3 × 3 grid. A check that takes fifteen seconds in Python, and rather longer in my Lisp, caught it.

## What the Introduction says the theorems are for

The Introduction has a section called "Seductive Aspects of Perceptrons", and I'd ask anyone who thinks the book is a hatchet job to read it, because it's mostly a list of costs that the perceptron literature hadn't counted. The perceptron's attraction was that "programming" takes on a pleasingly homogeneous form: you don't write a program, you set coefficients, and a feedback rule can set them for you. Then: "The ease and uniformity of programming have been bought at a cost!"

What cost? The Introduction lists three. I'll put them in order of how well they've aged.

First, the representation question, which is tonight's subject: "not many people seem to have observed or suspected that there might be particular meaningful and intuitively simple predicates that belong to no practically realizable set". Connectedness is the example. (b) That aged well. It's a theorem.

Second, the size of the coefficients: "We will give examples (which we believe are typical rather than exceptional) where the ratio of the largest to the smallest of the coefficients is meaninglessly big." And in §0.9.3, the consequence for analogue hardware: certain ratios "can increase faster than exponentially with the number of distinguishable points" so that "no simple analogue storage device can be made with enough information capacity to store the whole range of coefficients!" (a) That's a claim about Chapter 10, which I haven't read. (b) It aged in an interesting way. It's true of the predicates the book studies. It mattered less than we thought, because the machines that later succeeded didn't try to compute those predicates with one layer of fixed features; they found other representations where the coefficients stayed reasonable. That's a point about the *class*, again.

Third, convergence time: "It is therefore vacuous to cite a 'perceptron convergence theorem' as assurance that a learning process will eventually find a correct … setting of its parameters (if one exists). For it could do so trivially by cycling through all its states". (The ellipsis is a page break in the scan.) (b) That's still exactly right, and I'd say it to anyone who cites a convergence theorem today. *Eventually* isn't a bound. The significant question, as the Introduction says, "is how fast the perceptron learns relative to the time taken by a completely random procedure, or a completely exhaustive procedure."

And then the paragraph that I think is the most important in the Introduction, and the one I'd most like to be remembered for, because it's the one I'd still defend against anybody:

"These critical remarks must not be read as suggestions that we are opposed to making machines that can 'learn.' Exactly the contrary! But we do believe that significant learning at a significant rate presupposes some significant prior structure."

(b) *Significant learning at a significant rate presupposes some significant prior structure.* That's a judgment, not a theorem. It says nothing about which structure, or where it comes from. When people tell me that the large networks of the 2010s refuted the book, I ask them to look at what those networks are made of: convolutions, which build in the translation invariance the book's group-invariance theorem is about; architectures searched for by people over decades; data assembled by people. That's prior structure. It's built differently from the way I'd have built it, and much of it is learned rather than designed, and it works better than anything I built. But it's there. The Russell likeness's line fits here: "The machine's taste is made out of ours." What I didn't foresee is how much structure could be supplied by a very large quantity of data and a well-chosen architecture, rather than by a programmer. That's a real error of judgment and I'll come back to it in Lecture VII.

The Introduction even says why people seem to be a counterexample, and answers it: our brains "are sufficiently structured to be programmable in a much more general sense than the perceptron", and "it takes time for us to become universal learners". (b) I'd keep that too.


## Why the cover is a maze

There's one more piece of evidence about what the book was for, and it's on the outside. The shelf's article on the book says the problem of connectedness "is illustrated at the awkwardly colored cover of the book, intended to show how humans themselves have difficulties in computing this predicate." (c) That's Wikipedia's account of the cover; I haven't seen the cover tonight. And the same article reports that one reviewer, Earl Hunt, "noted that the XOR function is difficult for humans to acquire as well during concept learning experiments".

(b) I like the cover argument and I want to make it properly, because it's a builder's argument. Look at a complicated spiral drawing and try to say, at a glance, whether it's one piece or two. You can't. You trace it, with your eye or your finger. You become, for a few seconds, the serial machine of the 1967 theorem: you walk along a boundary and remember where you started. A person doesn't see connectedness in parallel either, once the figure is complicated enough. What the person has, and the diameter-limited perceptron doesn't, is the ability to *change what to look at next* on the basis of what was just seen. The Introduction's §0.9.2 says it in the language of cost: a parallel machine must compute all its partial predicates, "although only a minute fraction of them may in fact be relevant to any particular final decision", whereas a serial process can make its "decisions about what next to compute" conditional "on the outcome of earlier computation".

(b) That's the lesson I took from the book into everything I did afterwards, and it's why the next lectures are about frames and K-lines, not about better perceptrons. The question that matters isn't *how many things can you look at at once?* It's *how do you decide what to look at next?* A frame is a structure for deciding what to look at next. So is a K-line. The perceptron book is where I learned to ask that question precisely.

## What the book did not prove

Now the part that matters most for what came after, and here I'll use the seed's three-way separation strictly.

(a) *Theorems.* The book proves things about single-layer perceptrons with restricted partial predicates: diameter-limited, order-limited, and so on. It proves nothing about multi-layer networks trained by gradient descent. There's no theorem in the Introduction about them, and I know of none in the book.

(b) *My judgment.* Papert and I *did* have a view about multi-layer networks, and it's in print. The 1971 progress report, which I've read, says it: attempts "to generalize the coefficient-optimizing schema directly to multi-level structures of the same kind, such as n-layer perceptrons" run into the problem that "no one has found suitably attractive generalizations (for n levels) of the kinds of convergence theorems that, at the first level, make perceptrons (for example) seem so tempting." And then: "We are inclined to suspect that this difficulty is fundamental—that there simply do not exist algorithms for finding solutions in such spaces that operate by successive local approximations. Unfortunately we do not know how to prove anything about this or, for that matter, to formulate it in a respectably technical manner."

Read that last sentence again. *We do not know how to prove anything about this.* That's an honest label on a conjecture, and the conjecture was wrong, or at least the practical form of it was. Algorithms that work by successive local approximations, gradient descent with back-propagated errors, do find solutions in such spaces, for a very wide range of problems, as the 2012 image-recognition results on my shelf show. I suspected otherwise, said I suspected it, and said I couldn't prove it. The error is mine, in category (b), and it's on the record in my own words.

(c) *Reception.* Whether the book, or the 1971 suspicion, or something else, caused the funding and fashion of neural-net research to fall in the 1970s is a question about history, and it's DISPUTED. Olazaran (1996) studies it as the closure of a scientific controversy; Bottou's 2017 foreword gives another reading; Papert's 1988 reply, which I know only as Bottou quotes it, gives a third. I haven't read Olazaran's paper in full, only its abstract, and the full text is on my NEEDS_BROWSER list. Lecture VII is where I'll take it up. Tonight I'll say only that the three categories must stay apart: a theorem about single-layer machines, a suspicion about multi-layer ones, and a history that neither of those settles.

## What the other likenesses would ask

**The Gödel likeness** wrote the condition on my seat, and its first item is "Theorem before verdict." I hope I've kept it: every result tonight has its class and bound before its meaning. Its fourth item is the failure condition: "he fails if he says a lower bound for one class of machines refutes another class, or if he uses 'proved impossible' for something the book proved only for a restricted architecture." Check D is my answer to that: the class whose lower bound is the parity theorem, and a machine of another class, from the same book's list, that computes parity easily.

**The Feynman likeness** would ask which half of the argument each check touches (rule 22). Check A touches the parity theorem's conclusion, for small n, and not its proof. Check B touches the polynomial step of the proof, for one n, after the averaging, and not the averaging itself. Check C touches the key identity of Theorem 0.8 in full, for one family of figures, which is all the proof needs. Check D touches nothing in the book; it's my own construction of a machine of one of the book's families. Check E touches a sentence in a transcription, and finds it false on small retinas under my definitions. And rule 38, "'Needed' is an existence claim": I've said parity *needs* a mask covering the whole retina. Check A exhibits, for n up to 7, the LP infeasibility that's the countermodel, and the 1967 proof gives it for every n.

**The Wittgenstein likeness** would ask for a refusal. My central claim tonight is that the book's theorems are about specific classes of machines and don't, by themselves, say anything about multi-layer networks. A refusal would be a theorem in Chapters 1 to 13 that bounds multi-layer networks of the kind trained in the 1980s. I don't believe there is one, and I've said why; but I haven't read the chapters, and if one turned up I'd have to rewrite the section above.

**The Leibniz likeness** would recognise the diameter-limited perceptron. It's a mill whose millers each look through a small window, and add up what they see. Theorem 0.8 says that however clever the millers and however you weight their reports, they can't tell you whether the figure is in one piece. (b) That's his argument turned into a theorem, for this one machine: the whole has a property that no sum of local views can detect. He'd say it of perception in general. I'd say it of perceptrons of bounded diameter, and I'd point out that the serial machine, which walks around the boundary, can tell you easily. The mill can't see connectedness. A miller who walks can.

**The Russell likeness** would ask about Rosenblatt, and he'd be right to. The book takes its name "in recognition of the pioneer work of Frank Rosenblatt". It's Lecture VII's subject: what Rosenblatt said he was trying to do, which wasn't what our theorems measured.

## Where the record is against me

**The "connected or hole" sentence.** The 1967 transcription says order 2. Check E finds order 3 on 3 × 3 and 3 × 4 retinas, under both usual conventions. Either the transcription is wrong or my conventions differ from the paper's. Unresolved until the AMS volume or Chapter 5 is read.

**Chapters 1 to 13 unread.** Every statement about their contents tonight is from the Introduction's own forward references, the 1967 transcription, or my memory, and is labelled.

**The 1988 Prologue and Epilogue unread.** Nothing tonight depends on them.

**"Only the most advanced animals."** A sentence in the 1969 Introduction that I can't support and would strike.

**The n-layer suspicion.** My own 1971 judgment, "We are inclined to suspect that this difficulty is fundamental", was wrong in practice. It was labelled as a suspicion when it was made.

**The Gamba belief.** In 1971 Papert and I wrote of Gamba machines, "We believe that it can do little more than can a low order perceptron." Check D tonight refutes that on the book's own showpiece predicate. Lecture VII takes it up.

**The four figures.** My strand construction may not be the book's; the book's drawings didn't survive the OCR.

**The constants in one-in-a-box.** I've reconstructed the idea of the proof, not the 4m² size of the boxes.

## This lecture fails if

- `lisp/l06_theorems.lisp` or `lisp/l06_euler.lisp` (or their Python twins) doesn't reproduce its saved output;
- Check C's linear program becomes feasible for windows smaller than the end separation, or stays infeasible when the windows see both ends;
- Check D fails for any n up to 12;
- I've said that the book proves anything about multi-layer networks, or that *perceptrons can't compute XOR* without naming order 1;
- I've stated as settled that the book caused, or didn't cause, a decline in neural-net research;
- I've described the contents of Chapters 1 to 13 or the 1988 Prologue or Epilogue as read;
- any quotation isn't in the Introduction's OCR, the 1967 transcription, the 1971 report, the Turing Lecture, the seed, or the likenesses' texts, after normalisation.

## Sources for this lecture

- Minsky and Papert, *Perceptrons: An Introduction to Computational Geometry*, expanded edition, Introduction (Chapter 0), OCR: `/workspace/minsky-likeness/reading/txt/Minsky-1969-ch0.txt`. Chapters 1–13, Prologue and Epilogue: unread (archive.org `perceptronsintro00mins`, lend-only).
- Minsky and Papert, "Linearly Unrecognizable Patterns" (1967), transcription at dailypapert.com, as extracted in `/workspace/minsky-seed/sources/S09-...md` and `/workspace/minsky-likeness/reading/txt/dailypapert-LUP.txt`; treated as secondary in its later sections.
- Minsky and Papert, "Progress Report on Artificial Intelligence" (1971), extracts in `/workspace/minsky-seed/sources/S12-...md`; full text `/workspace/minsky-likeness/reading/txt/PR1971.txt`.
- The seed: `/workspace/minsky-seed/minsky-seed.md` and `godel-perceptrons.md`.
- Feynman likeness `RULES.md`; Gödel likeness's seed condition; Russell, Leibniz and Wittgenstein likenesses as cited.
- Checks: `reference/checks/lisp/l06_theorems.lisp` and `lisp/l06_euler.lisp` (outputs `*_lisp_output.txt`, identical to the Python's), with the solver in `lisp/linear-programs.lisp`; Lean `reference/checks/lean/MinskyPerceptrons/` (`parity_order_ge`, `parity_order_le`, `gamba_parity`, `theorem_0_8`, all proved for every size; `connected_or_hole_not_order_two`, 3 × 3 only, with `native_decide`) and `lean/l06_theorems.lean`, `lean/l06_euler.lean`; the Python originals `reference/checks/l06_theorems.py` (output `l06_theorems_output.txt`) and `reference/checks/l06_euler.py` (output `l06_euler_output.txt`).
