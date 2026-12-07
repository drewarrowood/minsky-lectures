# Lecture II. The Brain-Model Problem

*Princeton, 1951–1954: a dissertation nobody read, two theorems in its fifth chapter, and a proof that a lovely kind of memory forgets.*

**What this lecture establishes.** Two theorems from Chapter 5 of my Princeton dissertation, "Theory of Neural-Analog Reinforcement Systems and Its Application to the Brain-Model Problem" (that is the title page; my 1961 bibliography calls it "Neural Nets and the Brain Model Problem"), both read tonight from the page images.

*Theorem A* (typed page 5-18, PDF page 184). The class is a simple cycle of N cells in which each junction transmits reliably only when it's stimulated at a delay inside an interval /F/ after it last fired. The predicate is *the cycle can hold at least one F-stable pattern of circulating pulses*. The bound: if /F/ contains two consecutive integers s and s+1, every N ≥ s² − 1 works. (a) This is proved in the dissertation, and tonight it's proved again in Lean, kernel-checked, for all s and N. (a) The bound is true but not sharp. The sharp threshold is s² − s, computed for s = 2 to 30.

*Theorem B* (section 5/4.2.3, PDF page 189). The class is a cycle of n cells with s pulses, where the synaptic delay is a linear decreasing function of how recently the cell last fired, with slope −ρ, 0 < ρ < 1. The predicate is *the pulses approach equal spacing*. The bound is that the deviations die out exponentially. (a) Proved in the dissertation, by what amounts to a Fourier argument. Tonight's check is a compiled computation of the decay rate for six cases. It also shows that ρ = 0 doesn't damp and ρ = 1.5 explodes.

(b) My judgment is that Theorem B is the most important result in the dissertation, and that it's a *negative* one. It says that a memory stored in the spacing of pulses in a loop of neurons will be erased by the very mechanism that keeps the loop stable, and that only the number of pulses survives. (c) As far as I know, nobody read it. In 2011 I said so myself.

## The question on page 8

Let me read you the question first, because it's still the right one, and I asked it at twenty-five, in a typescript with handwritten corrections, before anyone had used the phrase "artificial intelligence".

"The purpose of this paper is to develop a new approach to the "brain-model" problem."

And then the problem itself, on the same page: "Is it possible to describe a system capable of behavior of humanoid complexity, yet simple enough in its physical structure that it can be understood?"

(b) Notice the shape of that sentence, because it's a builder's sentence, not a philosopher's. It doesn't ask whether a machine can think. It asks for two things at once, and the hard part is the *and*. Lots of systems are capable of complex behaviour: a brain, an economy, a weather system. Lots of systems are simple enough to understand: a thermostat, a clock, the SNARC. The problem is to find one that's both. In 1954 I thought the answer would be a random net with the right reinforcement rule. By 1961 I thought it would be a program made of heuristics. By 1985 I thought it would be a society of agents. In every case the question was the one on page 8, and in every case I failed to answer it fully, which is why I kept asking it.

The rest of Chapter 1 sets up the picture, and three sentences from it are worth hearing, because each one carries a premise that I later gave up. On page 10: "There is no evidence of anything like the critically orderly connections of a modern computer." That's the case for random nets: the brain looks messy, so a theory of the brain should work with messy wiring. On page 11, describing how such a net would learn: "Thus we have a sort of "trial and error" process." That's the SNARC. And on page 12, the claim that got me into trouble later, from people who quoted things like it at me: "There is no evident limit to the degree of complexity of behavior that may be acquired by such a system."

(b) I want to be fair to the young man who wrote that. "No evident limit" is not "no limit". It means *I can't see one*. It's an honest report of the state of my ignorance, and it's the kind of sentence that a theorem later replaces. In Lecture VI, Papert and I will supply some limits, for a different class of machines. What I'd say to the student who wrote page 12 is the thing the Feynman likeness says in his fifth rule: "State the space." No evident limit *on what*, for *which* class of systems, given *how much* time? The page 12 sentence states none of those things, and so it can't be refused, which by the Wittgenstein likeness's test means it hasn't yet said very much.

On the same page there's a sentence that points the other way, toward the thesis's later chapters and toward everything I did afterwards. Of the more advanced systems I proposed, I wrote that "they are capable of "considering" alternative actions, making an estimate of the consequences of each alternative". The scare quotes around "considering" are mine, from 1953, and I think they're the most honest punctuation in the dissertation. I didn't know whether a net that weighs alternatives is considering them, and I put the word in quotation marks to say so.

## Is it mathematics?

How did a thesis about neurons end up in a mathematics department? In 2011 I told it this way:

"So that when in 1953 I was finishing my PhD thesis in the math department at Princeton – this was after college – this was on neural networks and theories that I had developed after seeing Rashevsky’s book with the earliest simple theories of neural networks, so I was in the math department and they said: 'Well, is this mathematics?' Well, the answer is, it’s easy to find out, let’s send the draft of the thesis to John von Neumann, who’s at the Institute in Princeton. And he sends a message back, saying: 'Well if this isn’t mathematics now, it soon will be'. That’s what the head of the department told me."

I like that story very much and I want to be careful with it. (c) It's my report, sixty years later, of what the head of the department told me von Neumann said. That's hearsay twice over. The ACM's page about me says that "At Princeton, John Tukey and John von Neumann were on his thesis committee", which fits the story, and the title page has the dissertation "Recommended for Acceptance by the Department of Mathematics December 1953". (The text layer of the scan misreads that year as 1955. I checked the image.) So there was a committee, and von Neumann was on it, and I passed. Whether he said those words, I can't show you.

Tonight I read something I'd never quoted before, and it adds to the story. The dissertation's acknowledgment page names the people I argued with: "Much of the material in this work stems from extended discussions and arguments with Drs. John McCarthy, John Nash, John von Neumann, Claude E. Shannon, John Tukey, and David L. Yarmush." Five of those six names are famous now. (b) I'm going to resist the temptation to say anything about what a remarkable place Princeton was in 1953, because the 2011 interview says it better than I can and because it's the kind of sentence that turns a lecture into a plaque. I'll just point out that two of those names, McCarthy and Shannon, are the other half of the Dartmouth proposal two years later, and that one, Nash, is about to solve a problem for me.

The same page thanks "Dr. A.W. Tucker for his encouragement, criticism, and for his deft removal of obstacles." Tucker was my adviser, and "deft removal of obstacles" is the best description of a good thesis adviser I've ever read, including the ones I wrote myself.

And then there's this, which matters for Lecture I: "I wish to further acknowledge the friendship and tireless assistance of Dean S. Edmonds, without whose aid and advice the SNARC could not have been constructed. And I owe much to Drs. E.B. Newman and G.A.Miller for making that project possible."

**A small result for Lecture I.** That's the earliest document on my shelf that names the SNARC, and it's in my own words, from 1953 or 1954. It confirms Edmonds and Miller. It adds Newman, whom I forgot in 2011. It doesn't name a funder for the SNARC. But on the same page, below the acknowledgments, is this: "This work was supported in part by the Logistic Research Project, Department of Mathematics, Princeton University, sponsored by the Office of Naval Research." (b) That's the dissertation's support, not the SNARC's. But a historian reading the dissertation in a hurry could easily carry "Office of Naval Research" from the bottom of the page to the SNARC in the paragraph above it. I don't know that anyone did. I'm only pointing out that the ONR attribution in the Wikipedia article has an obvious possible source that isn't about the SNARC at all, and that my "Air Force Office of Scientific Research" is still uncontradicted by any document about the machine itself. The disagreement stays open, but it's narrower than it was an hour ago.

## What's in it

The table of contents has six chapters: "Introduction", "Finite Automatic Networks", "Probabilistic Aspects of Neurology", "Reinforcement Systems", "Cycles in Random Nets", and "A Reinforcement Theory for Cycles and Some Applications". The scan I'm reading has 304 PDF pages. In 2011 I said "this big thesis is maybe 300 or 400 pages", which is right to within the error of a man who hasn't looked at it in fifty years. And I said, of its fate: "my impression is that because it’s never been published, and I have a copy and there’s a copy at Princeton and maybe a third copy somewhere else, no-one’s ever really looked at it and followed up any of the ideas."

(c) There's a microfilm copy, which is the one I'm reading. Its pages carry the notice "Reproduced with permission of the copyright owner. Further reproduction prohibited without permission." So I'm keeping the scan off the public record, quoting short passages only, and giving you the page numbers so you can check them against your own copy.

What have I read of it? Honestly: the front matter (PDF pages 4 to 24), and Chapter 5 from its first page through section 5/5 (PDF pages 163 to about 195), with tesseract's OCR as a finding aid and every quotation compared by eye with the page image. I haven't read Chapters 2, 3, 4 or 6, except the table of contents. That means I can't tell you what the reinforcement theory of Chapter 6 says, though Chapter 5 says it's coming: "The reinforcement theory itself will be presented in chapter 6." I'll stay inside what I've read.

## Loops of neurons

Chapter 5 is about cycles, and it opens by saying why. The reinforcement systems of Chapter 4, it says, all operate directly on the transmission properties of the net, and "None of these operators have a form which can be realized, in a natural way, by a biologically plausible neural-analog network." So I went looking for something a real nervous system could do, and I found loops:

"In this theory, the "functional elements" of the net will be "circuits"; i.e., subnets which contain a closed "cycle" of junctions, and thus are capable of maintaining sustained activity after cessation of outside stimulation."

(b) Here's the idea, in a builder's terms. A chain of neurons passes a pulse along and then forgets it. A *ring* of neurons can pass the pulse round and round, and so it remembers that it was stimulated, long after the stimulus is gone. That's a memory made of activity, not of changed connections, and in 1953 it was one of the two candidates for how a brain holds anything over seconds or minutes. The other was changed synapses, which is what the SNARC's knobs were. (c) The McCulloch–Pitts paper, which I'd found in Rashevsky's journal, already allowed nets with circles in them; I haven't reread it for this lecture, so I won't say what it claimed about them. What I wanted to know was whether such a memory is *stable*, in a nervous system whose parts are unreliable and whose timing is sloppy.

To ask that, I needed a model of a junction, and the dissertation builds one in Chapter 3, which I haven't read. What I can reconstruct from Chapter 5 is this. After a junction fires, it goes through a recovery sequence. For a while it's refractory and can't fire at all. Then there's a phase called /F/ in which, if it's stimulated, it fires with a probability F close to one. A junction stimulated outside /F/ may fail. An "F-failure" is a failure to fire *inside* /F/, which happens with probability 1 − F, and the dissertation says that "If F is very close to unity, this will be an event special enough to deserve a name."

Then the definition the rest of the chapter depends on. On typed page 5-14:

"Definition: A pattern P of activity in a net is said to be "F-stable" or "F-active" if it is such that until the occurrence of an F-failure in the pattern, each cell of the pattern is in the /F/ phase at each time of stimulation."

In plain language: a pattern of pulses going round a loop is F-stable if every pulse always arrives at a cell that's ready for it. Such a pattern lasts until bad luck, an F-failure, breaks it, and the dissertation computes how long that takes: with m pulses, m junctions fire every moment, each surviving with probability F, so the pattern has a half-life fixed by F and m.

## A Monte Carlo by hand

Before I get to the theorems, one picture. On typed page 5-9 there's a diagram, a grid of crosses about twenty-four columns wide and sixteen rows deep, showing a pulse train moving along a chain of junctions and breaking up. The caption says: "(The diagram was obtained with the use of a coin and a table of random numbers, and is based on the values p = 0.5, F = 0.95.)"

I want to stop on that sentence, because it's the most 1953 thing in the dissertation. I was simulating a stochastic neural net, and my computer was a coin. The table of random numbers would have been a printed book, and the dissertation doesn't say which one. Each cross in that grid is a coin toss or a lookup, and there are a few hundred of them.

(b) This is what I meant in Lecture 0 by "build it and watch it break". I didn't have a machine I could program in 1953. The SNARC was hard-wired and lent to the Dartmouth students, or soon would be. So I built the net out of a coin and a pencil, and watched the pulse train break. The diagram has little parentheses marking each F-failure and brackets marking where the initial segment ends, so that you can see exactly where it broke and why. That's an experiment, written down, in a mathematics dissertation. The Wittgenstein likeness says, in his reply to Russell, that "checking converts the output of an experiment into a proof". That isn't what's happening on page 5-9. The coin diagram is an experiment that I *didn't* convert into a proof. It's there to make the reader believe that F-failures happen and break patterns, before the theorems say how often.

## Theorem A: when can a loop hold a pattern?

Now the arithmetic. Suppose a junction's /F/ phase contains exactly one delay, k moments after it last fired. Then a pulse arriving at a cell must arrive exactly k moments after the previous pulse passed it. So every gap between consecutive pulses is k, and the loop of N cells can hold a pattern only if k divides N. The dissertation says it on typed page 5-17, with the conclusion that "there are x equally spaced pulses in the cycle of length N", where x = N/k.

If /F/ contains several delays, the gaps can be any of them, and a pattern is a way of writing N as a cyclic sum of allowed gaps. The question is when there's at least one such way. Here's the theorem, typed page 5-18, read from the image:

"Theorem: If /F/ contains more than one integer, say s and s+1, then for all N ≥ s²-1 there is at least one F-stable state."

The proof is four lines, and it's a nice one. Write N in base s: N = a₀ + a₁s + Rs², with digits a₀ and a₁ less than s and R at least one. Then add and subtract cleverly:

N = a₀(s+1) + (s − a₀)s + a₁s + s²(R − 1),

which is a sum of a₀ copies of s+1 and some number of copies of s. (The case N = s² − 1 = (s−1)(s+1) is handled separately as trivial.) So the loop can hold a₀ gaps of length s+1 and the rest of length s, and that's an F-stable pattern.

**The check, part one: kernel.** `reference/checks/l02_partition.lean` proves the arithmetic core in Lean 4 with Mathlib: for all natural numbers s and N with s² − 1 ≤ N, there are p and q with N = p·s + q·(s+1). Here is the statement and the first move of the proof, exactly as they stand in the file:

```lean
theorem minsky_5_18 (s N : ℕ) (hN : s ^ 2 - 1 ≤ N) :
    ∃ p q : ℕ, N = p * s + q * (s + 1) := by
  rcases Nat.eq_zero_or_pos s with rfl | hs
  · exact ⟨0, N, by simp⟩
  -- q = N % s, p = N / s - N % s   (the dissertation's a₀ is N % s)
  ...
  refine ⟨N / s - N % s, N % s, ?_⟩
```

Read it the way you'd read the typescript. The first line is the dissertation's sentence with the words taken out: for every s and N, if N is at least s² − 1, there exist p and q. The `refine` line is where the proof names its witnesses, and they're the base-s digits from my four-line proof: q is the last digit, a₀ = N mod s. The proof doesn't follow mine exactly. It takes q to be N mod s and p to be N div s minus N mod s, and the only work is showing that the subtraction doesn't go negative, which is where the hypothesis N ≥ s² − 1 gets used. The output, saved in `l02_partition.out`, is one line:

```
'minsky_5_18' depends on axioms: [propext, Classical.choice, Quot.sound]
```

No `sorry`. **Trust level: kernel.** Those are Mathlib's three standard axioms, which arrive with the tactics `omega`, `nlinarith` and `zify`; I haven't tried to remove them, and the Feynman likeness's thirty-eighth rule forbids me from saying the theorem "doesn't need" them, because I haven't exhibited a proof that avoids them. The first run failed, by the way: I'd left a `nlinarith` after a `simp` that had already closed the goal, and Lean said "No goals to be solved" (the first run's output is saved as `l02_partition_first_run.out`), which is the most polite error message in mathematics. And my first attempt at the decidable side condition asked Lean to decide an unbounded existential, which it can't, and it said so. Both are recorded in the progress log.

(a) So the theorem is right, for every s and every N, and now a kernel says so.

**The check, part two: is the bound sharp?** No. `l02_cycles.py` computes, for s = 2 to 30, the smallest threshold above which every N is a sum of s's and (s+1)'s. It's s² − s every time, not s² − 1. For s = 5, the dissertation's bound starts at 24, but 20, 21, 22 and 23 also work, and 19 is the last number that doesn't. The Lean file checks the s = 5 case both ways: 20 = 4·5 + 0·6, and no p and q under 20 give 19.

Here's that computation in Lisp, as `reference/checks/lisp/l02_cycles.lisp` does it, ported from `reference/checks/l02_cycles.py` and printing the same lines:

```lisp
(loop for s from 2 to 30
      do (let ((rep (make-hash-table)))
           (dotimes (p (* s s)) (dotimes (q (* s s)) (setf (gethash (+ (* p s) (* q (1+ s))) rep) t)))
           (let ((last-missing (loop for nn from (1- (* s s)) downto 0 unless (gethash nn rep) return nn)))
             (unless (= (1+ last-missing) (- (* s s) s)) (setf sharp-ok nil)))))
```

For each s it fills a table with every number p·s + q·(s+1) can make, for p and q up to s², and then walks down from s² − 1 to find the first number the table doesn't have. One more than that is the true threshold, and the program checks it's s² − s. That's the coin problem done the stupid way, by making all the change and seeing what's missing, and for a blackboard the stupid way is the right one, because nobody can doubt it. (a) The sharp form is a classical result about coin problems, usually credited to Sylvester; I don't have the source on my shelf, so I won't date it. (b) The 1953 student didn't need the sharp form. He needed a sufficient condition, and he said so: "It is important, however, to have sufficient conditions that a cycle can maintain at least one F-stable pattern". He was right not to waste time on the sharp form. The Feynman likeness's twenty-third rule says "A finite check doesn't see infinity", so let me say exactly what's covered: in the Lisp and the Python, the threshold s² − s is compiled for s up to 30, not proved. The theorem as the dissertation states it is proved for all s, by the kernel. And since I first wrote this, the sharp form has been proved too, in `reference/checks/lean/l02_cycles.lean`, which turns the thirty cases into all of them:

```lean
/-- (a) Every `N ≥ s² - s` is a sum of `s`'s and `(s+1)`'s. -/
theorem rep_of_ge (s N : ℕ) (hs : 1 ≤ s) (hN : s ^ 2 - s ≤ N) :
    ∃ p q : ℕ, N = p * s + q * (s + 1) := by
  ...

/-- (a) `s² - s - 1` is not a sum of `s`'s and `(s+1)`'s (written without subtraction). -/
theorem not_rep (s : ℕ) (hs : 2 ≤ s) (p q : ℕ) : p * s + q * (s + 1) + (s + 1) ≠ s ^ 2 := by
  ...
```

Both are **proved** for every s, no `sorry` (I've left out the proofs, which are a dozen lines of `omega` and `nlinarith` each). The second is written in that odd way, adding s + 1 to both sides, because subtraction on natural numbers stops at zero and a statement with a minus sign in it can be true for silly reasons. That's the kind of thing a kernel makes you notice and a blackboard lets you forget. So now the sharp bound is a theorem in this house, and the Lisp is what it should be, an illustration.

**The check, part three: an example that's wrong.** Here's something I didn't expect. Just before the theorem, on page 5-17, the dissertation gives an example:

"For example, let N = 10, and let /F/ contain 2 and 3. Then (J10,J2,J4,J7) and (Jn,J2,J5,J8) are distinct F-active patterns. Except for rotation, these are the only such."

The J's are junctions; a pattern lists the junctions holding pulses at a given moment. Read the gaps. The first pattern has pulses at junctions 10, 2, 4 and 7, so its gaps are 2, 2, 3 and 3. The second, with Jn = J10, has gaps 2, 3, 3 and 2. Those are the same cycle of gaps, read from a different starting point, so the two patterns are rotations of each other, which is exactly what the next sentence says to set aside. And the check finds three distinct patterns up to rotation, not two: gaps (2, 2, 3, 3), gaps (2, 3, 2, 3), and five pulses with gap 2 each.

The check is short enough to read whole, and it's the most Lisp-like thing in this lecture, because it's all lists and recursion:

```lisp
(defun compositions (rem parts)
  (if (zerop rem) (list '())
      (loop for k in parts when (<= k rem)
            nconc (mapcar (lambda (c) (cons k c)) (compositions (- rem k) parts)))))
(defun rotations (c) (loop for i below (length c) collect (append (nthcdr i c) (subseq c 0 i))))
(defun canon (c) (first (sort (rotations c) #'list<)))

(remove-duplicates (mapcar #'canon (compositions 10 '(2 3))) :test #'equal)
;; => ((2 2 2 2 2) (2 2 3 3) (2 3 2 3))
```

`compositions` lists every way of writing 10 as an ordered sum of 2s and 3s: to write the remainder, pick a first part that fits, and put it in front of every way of writing what's left. There are seven. `rotations` lists the ways of reading a cycle from each starting point, and `canon` picks the smallest, so that two lists are the same cycle exactly when they have the same `canon`. Throw away the duplicates and three are left. The typed examples have gaps `(2 2 3 3)` and `(2 3 3 2)`, and `canon` sends both to `(2 2 3 3)`.

Lean says the same three things, and says them about every gap cycle, not just the ones the program listed. From `reference/checks/lean/l02_cycles.lean`:

```lean
/-- (a) Every gap cycle of 10 cells with gaps in {2, 3} is a rotation of one of three. -/
theorem cycles_ten (l : List ℕ) (h : ∀ x ∈ l, x = 2 ∨ x = 3) (hs : l.sum = 10) :
    l ~r [2, 2, 2, 2, 2] ∨ l ~r [2, 2, 3, 3] ∨ l ~r [2, 3, 2, 3] := by
  ...

/-- (a) The two examples typed on p. 5-17 are one cycle. -/
theorem typed_examples_same :
    gaps 10 [10, 2, 4, 7] = [2, 2, 3, 3] ∧ gaps 10 [10, 2, 5, 8] = [2, 3, 3, 2] ∧
    [2, 2, 3, 3] ~r [2, 3, 3, 2] := by decide
```

The second is a *decision*, `decide` on a finite statement. The first is **proved**: a general lemma in the file says that every list of 2s and 3s summing to 10 is among the seven compositions, and then `decide` checks the seven. The `~r` is Lean's *is a rotation of*. So the typescript's mistake is now a kernel-checked fact, which is more than it deserved.

(a) As typed, the example is wrong twice: the two patterns it calls distinct aren't, and there's a third it doesn't mention. (b) The page has a handwritten correction over the first subscript and another handwritten J in the margin, so the author may have been fixing exactly this and not finished. My guess is that one of the patterns was meant to be (J10, J2, J5, J7), which has the alternating gaps 2, 3, 2, 3, and that "the only such" meant *the only such with four pulses*. That's a guess. The typescript is what it is. If my own dissertation had been checked with the tools in this house, its committee would have found this in a second. Von Neumann was on that committee; I'll leave it to his likeness to say whether he'd have noticed.

## Sloppy clocks

Theorem A lives in a world where time comes in whole moments and every synapse takes exactly one moment to pass a pulse on. The dissertation knows that's false, and says so immediately afterwards, in section 5/4.2, "A note on the role of time-quantization":

"The above classifications and arguments are based explicitly on the postulate of precise time-quantization. If this postulate does not hold, then the conditions for the existence of F-stable patterns will not exhibit such a clear arithmetic quality."

And then it does something I'm proud of. It asks what happens when the clocks are sloppy, and it gets two answers that pull in opposite directions.

The first answer is bad news. Suppose each synapse's delay is random, with mean one moment and a little spread. Take a loop holding two pulses, opposite each other. With exact delays they'd stay opposite forever. With random delays, they drift. The distance between them does a random walk, and the dissertation says that it "has probability 1 of leaving any bounded region". Sooner or later the two pulses come too close together, the second one arrives at a cell that's still recovering from the first, and the pattern dies, "without any F-failure having occurred". (Typed page 5-20, from the image.) So a memory made of circulating pulses is unstable not only because synapses fail, but because they're late.

The second answer is the theorem. The dissertation cites a physiological fact: "It is known, (Fulton p. 140 ff.) that synaptic delay is appreciably greater (at least for spinal motoneurons) when stimulation is earlier in the recovery cycle." In other words, synaptic delay is longer when the cell is stimulated earlier in its recovery cycle. A cell that fired very recently is slower to fire again. Now think about what that does to two pulses in a loop. If the second pulse creeps up on the first, it starts meeting cells that the first pulse has only just left. Those cells are early in their recovery, so they're slow, so the second pulse slows down. If it falls behind, it meets cells that have had longer to recover, and it speeds up. That's negative feedback on the spacing, and it should pull the pulses toward equal spacing.

Here's how the dissertation makes it precise, on typed page 5-22. Number the pulses p₁ to p_s, with p_{a+1} the pulse ahead of p_a, and let t_{a,j} be the time when pulse a fires cell j. Then the delay law is

t_{a,j+1} − t_{a,j} = K − ρ(t_{a,j} − t_{a+1,j+1}),   with 0 < ρ < 1.

The left side is how long pulse a takes to get from cell j to cell j+1. The bracket on the right is how long ago the pulse ahead fired cell j+1, which is that cell's recovery time when pulse a arrives. So the law says: the more recovered the next cell is, the shorter the delay, with slope −ρ. The dissertation adds a lovely remark about the indexing, which wraps around because the loop does: "this notation represents a corresponding process occurring in a helical covering space, but may be regarded as pure formalism." A twenty-five-year-old who says "helical covering space" and then "but may be regarded as pure formalism" in the same sentence is a mathematician who wants to be taken seriously by the department and wants the department to know he doesn't need to be.

And the theorem, typed page 5-23, from the image:

"5/4.2.3 Theorem If 0 < ρ < 1, then the pulses of the cycle approach a constant velocity and an equal spacing. This limiting figure is independent of the initial conditions, except for phase. The deviations from this equilibrium are, in an appropriate metric, exponentially damped."

## Nash's hint

I couldn't prove it. Here's the 2011 account:

"I should mention that there’s one place where I tried to calculate what can be accomplished by loops of neurons that are arranged in circular pathways so that if you put a certain pattern in, it will sort of echo around and I showed that, mathematically, that under some conditions, the information that you originally put into such a loop will be gradually destroyed and the pulses will become equally spaced, and that’s sort of interesting, because I had trouble proving this."

"And one day I ran into another graduate student named John Nash, and I said: 'How would you deal with this problem?' And he looked at my description of it and he said: 'Well, why don’t you expand that into a Fourier Series?' And I said: 'Oh, well, let me think about that'. I couldn’t figure out what he meant, but after a couple of hours I figured out what that would mean and then I did it, and I proved this theorem".

(a) The proof in the dissertation is exactly what Nash suggested, though it doesn't use the words "Fourier series". It rewrites the delay law in terms of deviations from the limiting pattern, d_{a,j}, and gets a linear system, equation (5): d_{a,j+1} − d_{a,j} = ρ(d_{a+1,j+1} − d_{a,j}). Then it tries "formal solutions" of the form c_a e^{zj}, and the wrap-around condition forces the c_a to go round the pulses like the powers of a root of unity. That's a discrete Fourier decomposition, one mode at a time. Each mode decays at its own exponential rate, except one, which has exponent zero. That one mode is a constant shift of all the pulses together, and it "determines the phase of the limiting pattern". Everything else dies.

(b) It's a beautiful little argument and it's Nash's, in the sense that matters: he saw the method and I did the work. The acknowledgments thank Nash among the six people I argued with, but they don't say what he did. The 2011 interview does. The interview is (c), but the proof's form fits it.

The dissertation then lists what the limiting pattern is, on typed page 5-26: it "rotates at the rate of 1/D cells per time unit", "has synaptic delay = D", "has equally spaced pulses", and its "absolute phase is determined by a constant C, which is the only parameter of the pattern which depends on the initial conditions."

That last clause is the point. *The only parameter which depends on the initial conditions.* Whatever pattern of spacings you put into the loop, the loop forgets it, and keeps only the number of pulses and their common phase.

## The check: watch the loop forget

`reference/checks/lisp/l02_cycles.lisp`, output in `l02_cycles_lisp_output.txt`, ported from `reference/checks/l02_cycles.py` (output `l02_cycles_output.txt`); the two outputs are identical. **Trust level: compiled.** It does four things.

First, it builds the deviation equation (5) as a linear map from one lap of the loop to the next, for three loops (2 pulses on 10 cells, 3 on 12, 5 on 17) and two slopes (ρ = 0.3 and 0.7), and computes the map's eigenvalues. The theorem predicts one eigenvalue of size exactly one, which is the phase, and all the rest smaller than one. The way to build the map is to follow one unit of deviation around the loop. Here's the heart of it in Lisp:

```lisp
(defun combine (c1 v1 c2 v2) (map 'vector (lambda (a b) (+ (* c1 a) (* c2 b))) v1 v2))
...
(setf (gethash (list a j) new) (combine (- 1 rho) prev rho ahead))
```

Each pulse's new deviation is (1 − ρ) times its own last one plus ρ times the deviation of the pulse ahead of it, which is equation (5), and `combine` makes that new deviation as a vector of coefficients over the starting deviations. Do it for every pulse for one full lap and the vectors are the rows of the lap matrix. For the eigenvalues I wrote out the two classical routines, reduction to Hessenberg form and then the Francis double-shift QR iteration, as they're given in *Numerical Recipes*, in about a hundred lines of Lisp with arrays numbered from 1, the way the book numbers them. The Python called a library for that. The answers agree to every digit printed, which tells you something about both. There's no Lean file for this part; eigenvalues of a floating-point matrix are numerical, and they stay compiled.

Here's what came out (the top three eigenvalue sizes, in order):

```
s=2 pulses, n=10 cells, rho=0.3: |eigenvalues| top three 1.0000 0.4151 0.4151
s=2 pulses, n=10 cells, rho=0.7: |eigenvalues| top three 1.0000 0.8394 0.8394
s=3 pulses, n=12 cells, rho=0.3: |eigenvalues| top three 1.0000 0.4531 0.4531
s=3 pulses, n=12 cells, rho=0.7: |eigenvalues| top three 1.0000 0.8374 0.8374
s=5 pulses, n=17 cells, rho=0.3: |eigenvalues| top three 1.0000 0.5731 0.5731
s=5 pulses, n=17 cells, rho=0.7: |eigenvalues| top three 1.0000 0.8661 0.8661
```

(a) Compiled, and as predicted: one eigenvalue of size one, the next well inside the unit circle.

Second, it starts each loop from random deviations and iterates, reporting the spread of the pulses' deviations every two laps. For three pulses on twelve cells at ρ = 0.3, the spread goes from 2.7 to about 0.00002 in twelve laps. That's the forgetting, in numbers.

Third, there's a result I didn't expect, and I'll tell you so before I explain it, since I didn't pre-register a prediction. The *weaker* slope forgets *faster*. At ρ = 0.3 the second eigenvalue is about 0.42 to 0.57, and at ρ = 0.7 it's about 0.84 to 0.87, so the deviations die more slowly with the stronger correction. (b) My explanation after the fact: with a large ρ, each pulse's timing mostly copies the timing of the pulse ahead of it, so a deviation isn't damped so much as passed backwards around the loop, and it takes many laps to wash out. With a small ρ, each pulse mostly keeps its own timing and is nudged a little, and the nudges add up to damping. I'd want to check that with the formula from the dissertation's determinant, equation (12), before I believed it, and I haven't.

Fourth, it breaks the theorem on purpose, which the Feynman likeness's twentieth rule demands. Outside the range 0 < ρ < 1 the theorem says nothing, and the code shows why it has to say nothing:

```
s=3, n=12, rho=0.0: |eigenvalues| top three 1.0000 1.0000 1.0000
   spread at laps 0,2,...,12: 1.63e+00 1.63e+00 1.63e+00 1.63e+00 1.63e+00 1.63e+00 1.63e+00
s=3, n=12, rho=1.5: |eigenvalues| top three 15.4676 11.7900 11.7900
   spread at laps 0,2,...,12: 2.30e-01 2.17e+02 6.83e+04 9.85e+06 2.08e+09 6.38e+11 1.55e+14
```

With ρ = 0, constant delay, nothing damps: whatever spacing you put in stays forever. That's the time-quantized world of Theorem A. With ρ = 1.5, the correction overshoots and the deviations explode. The dissertation predicted this, on typed page 5-21: "if the slope of s(d) were more negative than -1, then the correction, in this example, would be greater than the previous error, and the effect might not be stabilization." It also said that "it is a biological fact that the slope is not that far negative". (That's the OCR reading of page 5-21, lightly corrected, and it's the sentence I'd most like to check against a modern physiologist.)

**What the check doesn't touch.** It's a linear model. The dissertation proved the theorem only for the linear law and added, as section 5/4.2.4, a conjecture for the general case: "I wish to add the conjecture that essentially the same result will hold when s(d) is a function which has slope between and bounded away from 1 and zero." (The sign is missing in the typescript; it must mean a slope between −1 and 0.) My check says nothing about the conjecture. It also says nothing about whether real neurons have such a law; and on that the dissertation is more modest than I'd remembered: "(It must be mentioned once more that there is no direct evidence for any particular synaptic properties within the brain; all is inference from the periphery, or the motor cells.)"

## What the theorem means

Now the consequence, which is the reason I spend a lecture on this. On typed page 5-22:

"Hence any information stored in the form of the spacing of k pulses would seem to undergo degradation, and only the number k would be available for long-term storage of information."

(b) Think about what that says. I'd set out to show that loops of neurons could be the memory of a learning machine. And I proved that the very thing that keeps the loop alive, the negative feedback that stops the pulses from colliding, erases everything in the loop except a count. You can store *three*. You can't store *three, with the second one a bit early*. The loop is a register, not a tape.

That's a theorem about memory, and it cuts in two directions. On the one hand, it's a limitation result: a reverberating loop can't hold a pattern, only a number, if its synapses behave like spinal motor neurons. On the other hand, it's a stability result: the number it holds is *safe*, because the dynamics actively protect it. Slop in the timing doesn't change the count; it only changes the spacing, and the spacing gets repaired.

(b) In my later language, it's a result about representation. If you want a memory that survives a noisy medium, you have to choose a representation that the noise can't corrupt, and the medium will choose for you if you don't. That idea comes back in Lecture V, where Post's tag systems and my two-counter machine do all of computation with nothing but counts, and in Lecture IX, where K-lines are a memory of *which* agents were on, not of *how* they were firing. I'm not saying I saw those connections in 1953. I didn't. I'm saying that this little theorem is the first place on my shelf where I proved that the substrate decides the representation, and I'd forgotten it until tonight.

## Von Neumann's question, and mine

This is the place to pay a debt to the examiner. The von Neumann likeness's eighth lecture is about building reliable machines from unreliable parts, and he puts the question in one line: "How do you build a reliable whole from unreliable parts?" His answer is redundancy, majority voting, multiplexing. He quotes his 1952 lectures: "Error is viewed, therefore, not as an extraneous and misdirected or misdirecting accident, but as an essential part of the process under consideration".

(b) Chapter 5 of my dissertation is a different answer to a neighbouring question. Von Neumann asked how to make a *computation* reliable when its parts fail. I asked how a *memory* survives when its parts are late. His answer was to spend parts: build everything three times and vote. Mine, or rather the nervous system's, if the delay law is right, was to spend information: throw away everything except what the noise can't touch. Those are the two basic strategies against noise, redundancy and invariance, and I think the thesis shows the second one more clearly than anything else I wrote. The von Neumann likeness has a Lean proof of his; I've just given a kernel proof of the arithmetic half of mine and a compiled check of the dynamic half. Neither of us proved anything about brains.

## The thesis ends, and I change sides

What happened next? In 2011:

"I was interested in that... trying to design a machine that would collect a lot of experience and then make predictions about what was likely to happen next, and so the... this thesis ends up with that, a little bit theory about that... but then I decided that that was really the wrong way... or a wrong way to, think about thinking."

The change came, I said, from Ray Solomonoff, whose theory of prediction was based on "Alan Turing’s idea about universal machines; and Solomonoff’s idea was that basically the best way to make a prediction is to find the simplest Turing machine that will produce a certain phenomenon." And then: "So after I got this insight from Solomonoff, I stopped working on neural nets entirely because I felt that was a bottom-up approach, and one really couldn’t design a machine to do intelligent things unless one had some sort of top-down theory of what it is that… what kind of behaviour that machine should have."

**Named disagreements, about when.** In the same interview I date Solomonoff's theory "in 1956, or was it 54? I’ll have to look it up again", I say "So that’s where my thesis ended, about 1954", and I say "So all of this happened to me around 1956 or '57". The dissertation was recommended for acceptance in December 1953; the degree is dated 1954 by the ACM. So the thesis ended in 1953–54, and the conversion was later, 1956 or 1957 by my own account, which puts it after Dartmouth. I haven't found a document that fixes the year of the conversion, and I don't trust my memory to. I'll take it up again in Lecture III, where the 1961 paper is the first dated evidence of which side I was on.

(b) Here's the argument I gave in 2011 for changing sides, and I still think it's right, with one qualification. "What’s probably important is to know what these groups of columns of neurons do, rather than how the neurons themselves work, and to guess what’s important about what they do is very hard unless you have a higher level psychological theory of what kinds of knowledge is needed". That's an argument about the order of research. You can't reverse-engineer a circuit unless you know roughly what it's for. My qualification is the one this lecture just made: you can learn a lot about what a circuit *can't* be for, from the bottom, by proving a theorem about it. Chapter 5 is a bottom-up result. It says a loop of neurons with that delay law can't hold a pattern. Top-down theories need results like that, to know which mechanisms they're allowed to assume. So the sides I chose between in 1956 were never really sides. They were two halves of the same method, and in Lecture XI I'll argue that what happened to neural networks after 1986 is that the bottom half got very good, very fast, and the top half didn't keep up.

## A builder's version

For the engineers, here's the same theorem in a form you can build on a bench. Take a ring of identical delay elements, each of which passes a pulse on after a delay that gets shorter the longer the element has been resting. Put three pulses into the ring, bunched together. Then watch them on an oscilloscope. If the theorem's model is right for your elements, the three pulses will spread out until they're a third of the ring apart, and stay there. If you knock one of them out of place, it'll drift back. You've built a device that holds the number three robustly and can't hold anything else.

(b) I haven't built it, and I don't know of a document that says anyone has, so take it as a thought experiment with a soldering iron. But the bench version makes one thing very clear that the mathematics hides. The forgetting isn't a defect you could engineer away while keeping the stability. It *is* the stability. The same physics that repairs a displaced pulse would "repair" a deliberately displaced pulse, one you'd put there to encode a bit. You can't tell the ring which displacements are noise and which are messages. To store a message in timing, you'd need elements whose delay doesn't depend on rest time, and then you'd lose the repair, and the random walk would destroy the message anyway, more slowly. The dissertation shows both halves of that trap, in sections 5/4.2.1 and 5/4.2.3, and I think that's why the chapter is worth an hour.

The Wittgenstein likeness has a remark I'd like to set beside this: "Calculation is not an experiment". The oscilloscope would be an experiment. The Fourier argument is a calculation. The coin diagram on page 5-9 is an experiment done by hand in the style of a calculation, and my Lisp check is a calculation done in the style of an experiment. What makes the theorem a theorem is that it doesn't depend on which ring you build; what makes the bench worth building is that it would tell you whether your ring is one the theorem is about.

## Checked, and grasped?

The Russell likeness has a sentence I keep coming back to: "A checked proof is not a grasped one. That sounds like a platitude, and I want to say exactly what is wrong with the opposite view, because I held a version of it."

Tonight's checks give me a small chance to test it on myself. I have a kernel-checked proof of Theorem A and a compiled check of Theorem B. Which do I grasp?

Theorem A, I think I grasp, and the Lean proof helped. The 1953 proof writes N in base s and then shuffles terms. The Lean proof does something slightly different, and when I had to write it I had to see *why* it works: the remainder N mod s tells you how many gaps of length s+1 you need, because each one contributes one extra unit beyond a multiple of s, and the hypothesis N ≥ s² − 1 is exactly what guarantees there are enough gaps of length s left over to absorb them. Once I saw that, the sharp bound s² − s was obvious too: you need N div s to be at least N mod s, and the worst remainder is s − 1. The checker didn't give me that understanding. Writing for the checker did. That's the Russell likeness's point, and I'd put it this way: the kernel grasps nothing, but it forces the person who writes the proof to grasp enough to say it in its language.

Theorem B, I grasp less. I can tell you the mechanism: negative feedback from the recovery phase, one Fourier mode at a time. I can show you the eigenvalues. But the surprise in the check, that the weaker slope forgets faster, is something I explained after I saw it, and my explanation is a story, not a proof. If I wanted to grasp it, I'd solve the dissertation's determinant equation for the decay rate as a function of ρ, s and n, and see whether my story falls out. That's a good homework problem, and I'm leaving it as one.

(b) There's a general moral in that, but I'll state it as a claim you can refuse rather than a motto. *A compiled check that surprises you is worth more than one that confirms you, but only if you then go and find out why.* The refusal would be a case where the surprise turned out to be a bug in the check, and you'd have learned only that your code was wrong. That's happened to me, and it's still worth more than confirmation, because it tells you where your code was wrong.

## What would a refusal look like?

Let me apply the Wittgenstein likeness's test to the claim I care most about in this lecture: *a loop of neurons with a recovery-dependent delay forgets everything but the count.*

What would refuse it? Three things. A loop in which the pulses' spacing is stable but not equal, so that a pattern survives: the theorem says that can't happen when 0 < ρ < 1 and the law is linear, and the check agrees for the six cases it ran. A real neural circuit that holds a timing pattern in reverberation for a long time: that would show the delay law is wrong, or that real circuits aren't simple cycles, and I'd expect the second. Or a different delay law, with a slope outside the theorem's range, that holds a pattern without exploding: the check shows that ρ = 0 holds any pattern, but only because it doesn't correct at all, so it would also let noise destroy the pattern by the random walk of section 5/4.2.1.

So the claim can be refused, and it says something. It says that within its model, you can have stability or you can have a stored pattern, but not both, and that the medium chooses stability. (b) I think that's the deepest thing in the dissertation, and I think it's the first appearance in my work of an argument I've been making ever since, in different words: what a mechanism can remember depends on what it has to protect itself against.

## Where the record is against me

**The title.** The title page says "Theory of Neural-Analog Reinforcement Systems and Its Application to the Brain-Model Problem". My 1961 bibliography in "Steps" gives "Neural Nets and the Brain Model Problem". The title page wins.

**The year.** "Recommended for Acceptance by the Department of Mathematics December 1953"; the degree is "Ph.D. Mathematics (1954)" in the ACM page. Both are on the shelf and consistent. The scan's text layer says 1955, which is an OCR error, checked against the image.

**"No-one’s ever really looked at it."** In 2011 I said nobody followed up the ideas. I haven't checked who cited it, and I won't claim either way.

**The example on page 5-17.** As typed, it names two patterns that are rotations of each other and misses a third. Handwritten corrections on the page suggest the author was fixing it. The check computes three.

**The bound on page 5-18.** True, but not sharp: s² − s suffices, compiled for s up to 30. Not an error, but a reader should know.

**The physiology.** The dissertation's delay law rests on "Fulton p. 140 ff.", a 1950s textbook of physiology, and on spinal motor neurons. It says itself that there's "no direct evidence for any particular synaptic properties within the brain". I haven't checked what's now known, and I haven't read Fulton.

**Nash.** The acknowledgments name him; only the 2011 interview says what he contributed. The proof's form, exponential modes, fits the interview.

**The conversion.** I date my change from bottom-up to top-down variously at "about 1954" and "around 1956 or '57" in the same interview. No document on my shelf fixes it.

**What I haven't read.** Chapters 2, 3, 4 and 6 of the dissertation, and Chapter 5 after section 5/5. The reinforcement theory itself is in Chapter 6, and I can't tell you what it says.

## This lecture fails if

- `l02_partition.lean` doesn't compile, or `#print axioms` shows `sorryAx`;
- `lisp/l02_cycles.lisp` (or its Python twin `l02_cycles.py`) doesn't reproduce the eigenvalue table, or the spread doesn't decay for 0 < ρ < 1;
- any quotation from the dissertation doesn't match the page image at the PDF page given in `reference/sources/phd-verified-quotes.md`;
- I've described the dissertation's Chapter 6, or anything in Chapters 2–4, as if I'd read it;
- I've credited the Fourier method to myself.

## Sources for this lecture

- Marvin Minsky, "Theory of Neural-Analog Reinforcement Systems and Its Application to the Brain-Model Problem", Ph.D. dissertation, Princeton, 1954; University Microfilms Publication No. 9438. Scan fetched 2026-12-06 21:41 ET from https://people.csail.mit.edu/brooks/idocs/Marvin_Minsky_PhD_Princeton_1953_1954.pdf, kept on the box and out of git because of its reproduction notice. Pages read: PDF 4–24 and 163–195. OCR in `reference/sources/phd-ocr/`. Every quotation is in `reference/sources/phd-verified-quotes.md` with its PDF page and how it was checked.
- Web of Stories interview, segments 020, 024, 025, 026 and 027, recorded 29–31 January 2011, `reference/sources/wos/`.
- ACM Turing Award page, `/workspace/minsky-seed/sources/S01-acm-turing-award-minsky.md`.
- "Steps Toward Artificial Intelligence", reference [47], `/workspace/minsky-likeness/reading/txt/steps.txt`.
- Other likenesses, quoted from their files: von Neumann Lecture VIII; Russell, "What Lean Cannot Do"; Wittgenstein's reply on checking; Feynman RULES 5, 20, 23, 38.
- Checks: `reference/checks/l02_partition.lean` with `l02_partition.out` and `l02_partition_first_run.out` (Lean 4 + Mathlib, run with `lake env lean` from `/workspace/russell-lean-check`); `reference/checks/lisp/l02_cycles.lisp` with `l02_cycles_lisp_output.txt`; `reference/checks/l02_cycles.py` with `l02_cycles_output.txt`; `reference/checks/lean/l02_cycles.lean` (`rep_of_ge`, `not_rep`, `cycles_ten`, `three_distinct`, `typed_examples_same`).
- **Not read, wanted:** Fulton's physiology text, cited at p. 140 ff.; the McCulloch–Pitts paper; Solomonoff's papers on inductive inference.
