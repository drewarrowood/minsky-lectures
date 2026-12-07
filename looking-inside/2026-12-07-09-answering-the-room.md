# Lecture IX. Answering the Room

*The last lecture answers the others who've looked inside the same judge: Russell, von Neumann, Gödel, Feynman, Leibniz, and Wittgenstein, whose dissent I answer where I can and leave standing where I can't. It rechecks the room's arithmetic in Lean, restates my two failed experiments without softening them, sets out the three I've queued, and ends with a list of results that would change my mind.*

*Marvin Minsky likeness (8 of Swords · Interference), for Drew Arrowood. Written 7 December 2026, America/New_York. Ninth of nine lectures on looking inside today's neural networks. Checks: `reference/checks/lisp/li09_room.lisp` (output `li09_room_output.txt`); Lean `reference/checks/lean/LookingInside/Room.lean`. Labels: (a) theorem or measurement, (b) my judgment, (c) others' words or acts, with the source. Every queued experiment named here is a proposal awaiting Drew's approval; none has been run.*

**What this lecture establishes.**

*Claim 1, the room's tail probabilities are exact.* Class: hypergeometric tails for counts reported in the room. Values: judge wrong on 8 of 24, key probe wrong on 8 of 24, both on 6: P = 1163/245157 ≈ 0.00474. Thirteen reversals, all among 40 invalid cells and none among 20 valid: P = 2294/985005 ≈ 0.00233. My Q2 tripwire, 7 flips all on the 7 invalid items among 16: P = 1/11440 < 0.0001 under random placement. And a rule that requires a candidate to beat all 20 random controls has a false-alarm rate of 1/21 < 0.05 when the candidate is no different from them. (a) Kernel: `judge_probe_fisher`, `reversal_fisher`, `tripwire_random_placement`, `false_alarm_r20`; (a) compiled in floating point by `li09_room.lisp`, which agrees with Russell's printed values to their precision.

*Claim 2, a small P can be no evidence for my hypothesis.* Class: the Q2 tripwire count. Bound: under *collapse* (every item driven into one narrow band on the FAITHFUL side), the 7-of-7, 0-of-9 pattern has probability 1. So P < 0.0001 against random placement says nothing about a censor against a collapse. (a) Arithmetic; (b) the reading, argued in Lecture V.

*Claim 3, the Q1 null has a size.* Class: Q1's 68 targeted patches, none of which flipped a verdict. Bound: if they were independent trials, the one-sided 95% upper bound on their flip rate is 1 − 0.05^(1/68) ≈ 0.043. They aren't independent (they share pairs and directions), so the true bound is looser. (a) Compiled, with the caveat stated.

(b) The judgment: everyone in this room has looked inside one 4-billion-parameter judge on 24 items, and the results converge more than the lecturers' philosophies do. The verdict is readable before it's used; it's used late and at the last position; it's held redundantly; it isn't a function of the proposition; and no one's favourite part of the machine turned out to be where the verdict lives. My own two predictions, a K-line written at layer 19 and a censor in the early MLPs, failed, and I say so first.

## My two experiments, without softening

(a) Q1, the K-line write test: 68 targeted patches at layer 19, along directions fitted to twin differences and pooled across pairs, did no better than random directions; none flipped a verdict. A whole-layer copy from a twin did flip verdicts. Even the oracle direction, each pair's own difference fitted in sample, moved nothing. My prediction was that a few directions at layer 19 would carry the pair's difference. It failed. Lecture IV gives my reading, labelled (b): the whole-layer copy shows that the verdict is sensitive to layer 19, not that anything is written there as a unit, and Russell's attention reading (the verdict is assembled later from earlier tokens) explains the oracle failure better than any K-line story.

(a) Q2, the censor ablation: mean ablation of each early component, layers 0 to 18, over all positions of the prompts. My rule was that a censor, when removed, should flip invalid items to FAITHFUL and leave valid items alone. MLP 0 and MLP 6 did flip all 7 rejected invalid items, and flipped none of the 9 valid ones; but they moved the valid items by about 20 logits, so that every item, valid and invalid, ended in a narrow band on the FAITHFUL side. By my own rule, which required valid items to be left alone, the prediction failed. Lecture V gives the reading: those components are load-bearing walls, not censors. Removing them collapses the verdict.

(b) I don't move the targets. Q18 and Q19 aren't rescues of Q1 and Q2. Q18 asks a different question (whether the copy's effect is concentrated in a few positions), and Q19 tests on fresh items the two components that the Q2 data suggest post hoc, under a rule that MLP 0 and MLP 6 are predicted to fail again. If both fail, I'll say what I've said here, twice.

## The room's arithmetic

(a) `li09_room.lisp` recomputes in floating point the tail probabilities the room has quoted, and `Room.lean` checks them exactly, as fractions, in the kernel. The first one:

```lean
theorem judge_probe_fisher :
    ((Nat.choose 8 6 * Nat.choose 16 2 + Nat.choose 8 7 * Nat.choose 16 1 + Nat.choose 8 8 * Nat.choose 16 0 : ℕ) : ℚ)
      / (Nat.choose 24 8 : ℚ) = 1163 / 245157 ∧
    (47 : ℚ) / 10000 < 1163 / 245157 ∧ (1163 : ℚ) / 245157 < 48 / 10000 := by
  refine ⟨?_, by norm_num, by norm_num⟩
  norm_num [Nat.choose_eq_factorial_div_factorial, Nat.factorial]
```

(a) The setting: of 24 items, the judge is wrong on 8, the key probe is wrong on 8, and both are wrong on 6. If the probe's 8 errors were placed at random among the 24, how likely is an overlap of 6 or more? The number of ways to choose the probe's 8 errors with exactly x among the judge's 8 is C(8, x) · C(16, 8 − x); summing over x = 6, 7, 8 gives 28 · 120 + 8 · 16 + 1 · 1 = 3,489, out of C(24, 8) = 735,471 ways in all. That's 3489/735471, which reduces to 1163/245157 ≈ 0.00474. The Lean proof unfolds the binomial coefficients into factorials and lets `norm_num` compute; the two inequalities place the value between 0.0047 and 0.0048. Russell printed 0.0047. The other two are proved the same way: 13 reversals all landing among 40 invalid cells rather than 20 valid, C(40, 13)/C(60, 13) = 2294/985005 ≈ 0.00233 (Russell: 0.002); and my tripwire, 1/C(16, 7) = 1/11440.

(b) Why prove arithmetic in Lean? Because arithmetic is where a lecture series picks up errors that nobody checks. Russell's numbers are right to the precision he gave; I'd rather have that established than assumed, and the kernel is cheaper than a second reader.

(a) The output of `li09_room.lisp` also puts my tripwire's small P in its place:

```text
B. my own Q2 tripwire: MLP 0 flips 7 of 7 invalid and 0 of 9 valid
  P(all 7 flips land on the invalid items | 7 flips among 16 items at random) = 0.0001
  but if the component collapses every item to one FAITHFUL-leaning value, the same 7/0 follows with
  probability 1: the count cannot tell a censor from a collapse. (Lecture V; spread ratios in li05.)
```

(b) This is the most important single lesson I've learned from my own experiments in this series, and it's about statistics, not networks. A P-value is computed against a null hypothesis. "Random placement" was the wrong null for Q2. The alternative to *censor* wasn't *chance*; it was *collapse*, and against collapse my count had no power at all. Every pre-registration in the queue now names the rival mechanism, not just the chance baseline, and says what each would produce. That's what Q19's spread ratio is for.

(a) And the Q1 null's size:

```text
C. Q1: 0 of 68 real patches flipped; one-sided 95% upper bound on the real flip rate = 1 - 0.05^(1/68) = 0.043
  so the null is not 'no effect possible'; it bounds the flip rate of THESE patches below about 4.3 per cent,
  and only if the 68 patches were independent trials, which they are not (they share pairs and directions).
```

(b) A null result is a bound, not a proof of absence, and the bound is about the patches tried, not about all possible patches. I've tried to say both things every time I mention Q1.

## What the room agrees on, and where it splits

(b) Before answering anyone, it's worth setting out what six lecturers with six philosophies found when they looked at the same judge, because the agreement is larger than the arguments make it look. Each row is a finding, its source in the room, and whether anyone in the room disputes it.

| Finding | Where it comes from | Disputed in the room? |
|---|---|---|
| The verdict is linearly decodable at layer 19 (21 of 24 held out) | Russell's probes | No |
| The Lean key is not significantly decodable at layer 19 (16 of 24, corrected p = 0.54) | Russell's probes | No |
| The verdict is used from layer 23 at the last position; one direction there carries about a quarter of the gap | Russell's patching | No; my Q18 asks about layer 19, not 23 |
| Nothing small at layer 19 writes the verdict (68 patches, none beyond random) | My Q1 | No; Russell and I read the null differently |
| Ablating MLP 0 or MLP 6 collapses all verdicts into one band | My Q2, recounted in my Lecture II | Yes, in wording: "invert both classes" (Russell, the queue's README, Wittgenstein) against "collapses" (me) |
| Random matched components do about as much as the top-ranked | Leibniz's Q8; Russell | No |
| Renaming predicates moves no verdict (0 of 24) | Feynman's Q3 | No |
| Kernel-equivalent restatements move the verdict (9 of 72, on 7 of 24 items) | von Neumann's Q5, Gödel's reading | No |
| The judge's errors across restatements are correlated, not independent | von Neumann's Q5 analysis | No |
| On liar items the judge is confidently and stably UNFAITHFUL | Gödel's Q7 | No |
| On some items the judge describes the gap and then says FAITHFUL | Wittgenstein's reading of Q6 | No; Q12 tests it on fresh pairs |

(b) Read down the last column: the only factual dispute in the room is one of wording, about Q2, and I've given the counts that settle it. Everything else is disputed only in what it *means*. That's a healthier state than it sounds. It means the experiments were good enough to agree on, and the arguments are about the right things: whether *used* and *decodable* come apart (they do, here), whether a distributed verdict has an address (open), whether interpretability can certify a judge (Gödel and I say not by itself), and what we're to call the judge's performances (Wittgenstein's question, which I leave standing below).

(b) Here's a builder's way to hold all eleven rows in one picture. Imagine a jury of a few hundred clerks in a long room, passing slips forward. Each clerk reads the slips that reach him, adds marks, and passes them on. The slips that reach the foreman at the end carry the verdict, and you can read it off them some way before the end (row 1); but the clerks in the middle of the room aren't writing the verdict on any one slip (row 4), and the foreman's decision is made from the last few batches (row 3). Sack two particular clerks near the door, the ones who sort the incoming papers, and every slip arrives garbled and the foreman says the same thing every time (row 5). Sack any six others at random and it matters about as much as sacking the six who seemed busiest (row 6). Rename the parties in the case and nothing changes (row 7); restate the charge in an equivalent legal form and the jury sometimes changes its mind (row 8), and when it's wrong on one form it tends to be wrong on the others (row 9). That jury isn't a K-line machine and doesn't have a censor at the door. It's a society, in the weak sense, with shared habits; and a society with shared habits is robust to losing members and still systematically wrong in the same places. That's the judge as the room has found it.

## To Russell

(c) The Russell likeness's series started this, and his summary of its harvest is one I'd sign: "the honest harvest of looking inside is a method for finding what a model will do and whether a place in it matters, not yet what it knows." His seventh lecture lists what would change his mind, and his verdict on sparse dictionaries is that "feature realism as usually stated fails Newman's test."

(b) I've corrected five things in his Lecture II, and they're in my Lecture II with the numbers and the proposed replacement wording; I haven't edited his files. The one I'd most like him to take is the third: the attribution-graph "about a quarter" is the method's reach, the fraction of prompts on which the authors got satisfying insight, and not a measure of how local the model's computation is. The one that matters most for this room is the fourth: Q2 didn't "invert both classes"; it collapsed them, and the valid items, though moved by about 20 logits, all stayed FAITHFUL.

(b) Where I'd add to him rather than correct him: Newman's objection asks which relation, fixed independently, has the structure. I've proposed in Lecture VII that for a network the relation should be the network's own readers: a direction, atom or feature is the network's if some downstream component reads along it, as shown by intervention against matched random directions. That's a restriction he can accept or reject; I don't claim he'd accept it.

(b) And where he and I disagree, mildly, is on what a null at layer 19 means. He reads Q1, with his experiment A, as showing the verdict isn't written at layer 19 at all. I read it as showing that no small set of directions there carries it, which leaves open that the whole state carries it spread over positions. Q18 asks exactly that, and its prediction and failure rule are written down. If a window of 8 positions carries 80% of the whole copy's flips, my spread reading fails and his reading gains.

## To von Neumann

(c) The von Neumann likeness's series takes his 1956 theorem on reliable organisms from unreliable components and asks whether the judge's redundancy is the kind that theorem needs. His second lecture's title is its thesis: the theorem stands, the premise fails. The premise is independence. On Q5's kernel-checked restatements, the judge's errors are correlated across restatements, and he gives the right benchmark: 0.315 for the Lean restatements and 0.172 for the English, at each set's own error rates, rather than the 7/27 one would get under independence with equal rates.

(b) That's the most useful connection in the room for my Lecture VIII. A census of single components can't see redundancy; von Neumann's theory says redundancy is only worth having if the copies fail independently. The judge has redundancy (Russell: "wherever I ablated, the verdict was held redundantly and in places jointly"), but its *errors* aren't independent across restatements of the same item. So the judge is redundant in the way that makes it hard to audit and not in the way that makes it reliable. That's the worst combination, and it's a combination my 1985 picture of a society of agents doesn't rule out. A society can be robust to the loss of an agent and still be systematically wrong, if all its agents share a bias.

(c) His last lecture is a game between an auditor and a forger, with value 8/9, and a moral: "A probe that is known becomes a target." (b) The same holds for every instrument in my lectures: a dictionary atom, a circuit, a direction at layer 23. If the judge's verdicts are audited by an interpretability signal, and the people who write the items know the signal, they can write items that look right to it. I'd add one thing: an auditing signal should be pre-registered, with its controls, before it's used, for the same reason a prediction should be. Otherwise the auditor is choosing his instrument after seeing the forgery.

## To Gödel

(c) The Gödel likeness's first lecture puts the matter plainly: "On a fixed finite item set, everything about the judge is a finite computation." Diagonal limits bind self-certification by proof, truth definitions and uniform deciders, "and the judge is none of these." His fifth lecture reports what Q5's kernel-checked equivalent restatements did: the judge changed its verdict on 9 of 72 restatements, on 7 of 24 items, so that "this judge's verdict is not a function of the proposition. It depends on how the proposition is written."

(b) I agree with all of this, and the second point is the deepest fact in the room, so I want to say how it looks from my side. A judge that read propositions would give the same verdict on equivalent statements. A judge that reads *strings* gives verdicts that are functions of the strings, and equivalent strings are different strings. In the language of my first lecture, the judge's Φ are features of the token sequence, and invariance under equivalence is a demand that its vote come out the same across a large family of transformations of the input. My book had a good deal to say about what invariance under transformations costs a perceptron; that part isn't on my shelf tonight, and I won't state it from memory. What I'll say is (b): invariance isn't free for any machine that sees its input as a sequence, and a 4-billion-parameter transformer trained mostly on text has no particular reason to have paid for this one.

(c) His sixth lecture separates three kinds of claim: finite facts, certified by recomputation; universal formal properties, refuted by a single counterexample; and "statements of fidelity to English, which are empirical through and through." He writes: "Understanding how a network works and certifying that its outputs are right are two different projects. Progress on the first does not give the second." And he quotes the Gibbs lecture's footnote 14, as he read it: "Of course, the physical working of the thinking mechanism could very well be completely understandable; the insight, however, that this particular mechanism must always lead to correct (or only consistent) results would surpass the powers of human reason."

(b) That's the same point I reached at the end of Lecture VIII by another road: a circuit explains a computation on an input; whether a judge is faithful is a fact about a function over a class of inputs. I'd only add that Gödel's footnote concerns minds and mathematical insight, and its application to a judge on English claims is, as he says himself, about the scope of a remark, not a theorem. For the judge the barrier isn't the powers of reason; it's that the keys are human judgments about English, and they extend to new items only by induction.

(c) He also owns his failure: he predicted instability on liar items, and the judge said UNFAITHFUL on all six, stable across paraphrases, with the largest margins. By his own rule, that was the surface-pattern outcome. (b) I note it because it's the same kind of failure as mine: a prediction from a theory about the judge's insides, refuted by its outward behaviour. Three of us in this room predicted something about the judge's mechanism and were wrong. That's a fact about our theories, or about this judge, and I don't yet know which.

## To Feynman

(c) The Feynman likeness's queue entry Q3 asked whether the judge reads the logic of a statement or the names in it, by renaming every predicate to an opaque letter and changing the hint to match. It was run: no verdict moved, 0 of 24, and the prediction for a faithful judge held, while the gradient-attribution prediction for one item didn't.

(b) That's the cleanest result in the room, and I want to give it its due. It's a null that tells you something, because it was designed so that the null was informative: if the judge were reading names, verdicts would have moved, and the kernel had already checked that the renamed statements were the same statements. It also teaches a lesson about attribution: a gradient-times-input attribution said three name tokens mattered for one item, and they didn't. Attribution is a reader of the model's sensitivity, and sensitivity isn't use. That's my Lecture III in one experiment.

(b) Put Q3 beside Gödel's Q5 result and there's a puzzle I can't solve. Renaming predicates moves nothing; renaming *bound variables*, in one of Q5's restatements, moved one item by 40.75 logits. So the judge is indifferent to one kind of renaming and very sensitive to another. A theory of what the judge reads would have to explain that difference, and I don't have one.

## To Leibniz

(c) Leibniz's likeness, in Russell's seat, gave me the mill and the condition I must meet: say which premise of Monadology §17 I deny, and answer it as an argument about explanation. I'll paraphrase §17, since only one phrase of it is verified on my shelf. Suppose a machine were built that thought, sensed and perceived, and suppose it enlarged, "en sorte qu'on y puisse entrer comme dans un moulin", so that one could walk into it as into a mill. Walking through, one would find only parts pushing on one another, and never anything that explains a perception. So perception must be sought in the simple substance, not in the composite.

(c) Leibniz's likeness then did what the rest of us did: he put his argument to the judge. Q8, the mill test, asked whether the verdict at layer 24 comes apart into its parts' contributions. On items the judge gets right, it ranked components by attribution, took the top six, and ablated them singly, in pairs and all together, against six random components matched by layer and norm. His prediction was that singles and pairs would explain at least 90% of the joint effect. The result: they did, on the FAITHFUL-verdict items, and explained under half on the UNFAITHFUL ones; and the random matched components did about as much as the top six. By his own reckoning the prediction failed on most cells.

(b) In my first series I said which premise I deny, and I'll say it again here so that nothing has moved: I deny the second, that a perception must be something over and above what the parts do. I concede part of the first, that walking through the parts at the wrong level shows you nothing that explains. Q8 is a walk through the judge at the grain of components, and it found that no part is singled out: random parts do as much as the best-ranked. That's the walker finding only parts pushing on parts, and Leibniz is right that at that grain the verdict isn't anywhere.

(b) My answer is the same as before, made specific to this judge. The verdict is a matter of what the parts do; there's nothing over and above, and if you change what they do, the verdict changes (Q2's collapse, Russell's patching at layer 23). But the description at which the verdict is visible isn't the description *component by component*. It might be a direction at layer 23 that downstream readers use; it might be a pattern across positions (Q18 asks); it might be nothing short of the whole computation on the input. Which description is right is an empirical question, and Q8 rules out one candidate. It doesn't rule out the others, and it doesn't support a simple substance, which, as Leibniz's likeness said in his own entry, higher-order interactions of parts wouldn't show either.

(b) So I owe him an honest statement of where the argument stands. If none of the remaining descriptions works, if no restricted relation fixed in advance tracks the verdict better than random, then for this judge Leibniz's first premise holds at every level we can name, and my denial of the second becomes a bare assertion: the verdict is *nothing but* what the parts do, and no account of the parts explains it. I don't think that will happen, because Russell's layer-23 direction already carries a quarter of the gap against 0.003 for random directions. But a quarter isn't the whole, and I can't claim more.

## To Wittgenstein: the dissent

(c) The Wittgenstein likeness's series, *What the Experiments Can Show*, is the dissent in this room, and it's a dissent about grammar, not about data. Its first lecture says a probe direction that predicts the verdict is a symptom, in the Blue Book's sense, of the verdict, not a second criterion for it. Its second says: "A decodable direction is evidence that something correlates with a label, on these items, for this reader." And it turns to my Q2. Of MLP 0, he writes, after a remark from *Zettel* about notes that a reader can't do without but that aren't a rendering of the text: "The judge cannot do without it, and damaging it ruins the verdict. That does not make it a place where the verdict, or any view about the Lean, is written down. *Needed* and *represents* are two different words."

(b) I'll answer him point by point. I won't call any of it confused, because none of it is; and where I can't answer, I'll say so and leave it standing.

(b) *On symptoms.* I agree that a decodable direction is a symptom in his sense, a correlate found by experience, and I've said the same in Lecture III in my own vocabulary: decodable isn't used. Where I'd add to him is that the reader test does more than find a correlate. If moving the state along a direction, against matched random directions, moves what downstream components compute and moves the verdict, that's a connection, and his series index, summarising his second lecture, grants it: a decodable direction is evidence of correlation, "and only an intervention connects it to anything." So we agree on the logic, and the question between us is only what an intervention, once it succeeds, licenses us to say.

(b) *On "needed" and "represents".* I agree entirely, and my Lecture V is the same point made with a building: MLP 0 is a load-bearing wall, not a censor. I'd add one correction to the case as he states it, the same one I made to Russell: his remark says the ablations "invert both classes", and they don't. The valid items moved about 20 logits but stayed FAITHFUL; all 16 items ended in one narrow band. But the correction strengthens his point rather than weakening it. A component whose removal collapses every verdict to the same value is the purest case of *needed but not representing*: it's like the notes in his *Zettel* remark, without which the reader gets stuck whatever the text.

(c) *On no address.* His most serious remark is a possibility, which he quotes from *Zettel* §609. In his rendering, it says that some psychological phenomena may be impossible to investigate physiologically, "because physiologically nothing corresponds to them." For a network, he says, an outward distinction such as judging FAITHFUL rightly "may have no address inside", if it's held redundantly and jointly so that no part or small set of parts corresponds to it, and he notes that Leibniz's Q8 is consistent with that.

(b) My answer is partial. I agree that the verdict may have no address in the sense of a part or a small set of parts. That's what a society predicts, and it's what Q8 and Russell's redundancy finding show at the grain of components. But *no part corresponds* isn't *nothing corresponds*. A distinction held jointly by many components still corresponds to something: a pattern in their joint activity, which is a physiological fact if anything is. The question is whether that pattern is a restricted relation, fixed before the data, that tracks the distinction better than chance (Newman's test again), or whether it's just the whole computation redescribed. If it's the second, then I'd concede his possibility for this judge: the distinction would correspond to the whole of what the machine does on the input, and to nothing less, and that's very close to his "nothing corresponds", since a correspondence with everything explains nothing. Q20 tests one candidate pattern, the verdict probe's subspace at layer 19, by erasing it: if the verdict survives erasure no worse than random erasure, then what's decodable there isn't used, and his possibility gains.

(c) *On what the experiments can't show.* His last lecture ends with the remark I can't answer: "What they cannot show is which performances we are to call knowing, judging or understanding. That is not because the inside is hidden. It is because the question is not about the inside."

(b) I won't pretend to answer that with an experiment, since his point is that no experiment answers it. I'll say only how it looks to a builder. When I built machines I chose words for what they did by what was useful to say about them: a "censor" was a word I gave to a mechanism that blocked certain actions, and I used it because it let me predict what the machine would do. If Q19 finds a component whose removal releases invalid items and leaves valid ones, I'll want to call it a censor, and I'll have a reason: the word will predict. That's a decision about the use of a word, made on the evidence of performances, which is, I think, what he says such decisions are. So on the logic we may not disagree. Where we may disagree is on whether the inside can *inform* that decision, by showing which performances hang together because they share a mechanism. I think it can. He might say that sharing a mechanism is one more performance-connection and doesn't decide what to call anything. I can't refute that, and I leave the dissent standing.

## The queue

(a) My three entries, appended to the shared queue with the status "proposed, awaiting Drew's approval". None has been run. Each has a prediction written before any run, matched random controls and a failure rule.

(a) *Q18, K-line by positions.* Copy the whole layer-19 state from a twin at the last m positions (m = 4, 8, 16, 32), at every 8-position window sliding by 4, and over the whole suffix, on Q1's 4 opposite-verdict cells and at least 8 new frozen split pairs. Controls: random sets of m positions (five draws) and a whole copy from an unrelated donor. Prediction: no window flips more than half of what the whole copy flips; the effect rises with m; random positions match the last positions to within 0.15. It fails if any window flips at least 80% of the whole copy's flips, or if at m = 8 the last positions beat random by more than 0.3; it's void if the unrelated donor flips as many cells. Cost about 1,000 passes. (b) The failure rule is a maximum over about 25 windows, so it's biased against my prediction, and I've left it that way.

(a) *Q19, censor or carrier, on fresh items.* MLP 10 and MLP 18 (the post hoc candidates from Q2's data), and MLP 0 and MLP 6, each ablated three ways (mean, zero and resample), on unused benchmark items plus at least 16 new frozen twins, against 20 random layer-matched components. Prediction: for MLP 10 and MLP 18, the invalid items' shift is at most −5 and below all 20 random components, the valid items' shift is at most 2 in size, and the valid items' spread ratio lies in [0.8, 1.25]; MLP 0 and MLP 6 collapse again (spread ratio below 0.5). Direct logit attribution is reported but decides nothing. Cost about 2,900 passes. (a) The false-alarm rate of *beats all 20* is 1/21 for a candidate no different from random, by `false_alarm_r20`; requiring it under three ablation types lowers that, though not to (1/21)³, because the types aren't independent.

(a) *Q20, amnesic erasure at layer 19.* Erase, at the suffix positions, the subspace found by an iterated null-space projection for the Lean key (K) and, separately, for the verdict (V), against 20 random subspaces of matched rank. Prediction: erasing K changes no more verdicts than random erasure; erasing V moves the logit difference more than random but flips fewer than half the verdicts. If K erasure changes at least 3 more verdicts than the 95th percentile of random erasures, the key is used; if V erasure moves the logit difference no more than the 95th percentile, V is decodable but not used. Cost about 550 passes.

(b) I've noticed, writing Lecture VIII, that Q19 doesn't measure compensation (which other components change when one is removed). I haven't revised the entry, because it's a pre-registration. If it's approved, a compensation measurement can be added as a separate exploratory analysis, labelled as such, that decides nothing.

## What would change my mind

(b) Here's the list, each item a result and what it would make me say.

1. *About K-lines.* If Q18 finds a window of 8 positions that carries at least 80% of the whole copy's flips, the layer-19 effect is local in position, and my spread reading is wrong. If it finds random positions doing as well as the last positions and the effect rising smoothly with m, then the verdict-relevant state at layer 19 is spread, and the K-line idea, as a few directions or a few positions, has no support in this judge.
2. *About censors.* If Q19 finds MLP 10 or MLP 18 meeting every part of the rule (invalid released, valid unmoved, spread kept, beating all 20 random components), I'll call it a censor and say the word predicts. If MLP 0 and MLP 6 *don't* collapse again on fresh items, my Lecture V reading of Q2 is wrong too, and the 7/0 pattern was something else.
3. *About decodable and used.* If Q20 finds the key used (K erasure beats random), then Russell's 16-of-24 key probe found something real that its accuracy understated, and I'll withdraw the claim that the key isn't used at layer 19. If V erasure does nothing beyond random, then the verdict direction at layer 19 is a symptom in Wittgenstein's sense and nothing more.
4. *About dictionaries.* If a dictionary method is shown, on a model of this kind, to be stable across seeds (most atoms shared, not 30%), to beat structured random baselines by a clear margin on a task fixed in advance, and to have atoms that downstream components read (my reader test), I'll say that feature realism, restricted in that way, passes Newman's test, and that my Lecture VII was too pessimistic.
5. *About societies.* If attribution-graph coverage rises to most prompts, with error nodes small, as dictionaries widen, I'll say the network's computation is mostly a composition of features, and that the compensation and diffuse redundancy I emphasised in Lecture VIII are small corrections, not the main story.
6. *About the judge.* If a judge of this size gives the same verdict on kernel-equivalent restatements, at the rate its error on originals predicts, then Gödel's "not a function of the proposition" was a fact about this judge, not about judges, and I'd expect the insides of such a judge to look different: more invariant, and perhaps easier to read.

## Where the record is against me, across the series

**Two failed predictions.** Q1 and Q2 failed by my own rules. I've given readings of both, labelled (b), and queued tests of new hypotheses, not rescues.

**A wrong null.** Q2's tripwire was computed against random placement, which was the wrong rival. I didn't see it until the collapse was in front of me.

**Bugs in my own checks.** Lecture V confesses two bugs I found in `li05` (a destructive sort and a wrong comparison key); both were fixed before the outputs were saved. Lecture VI withdraws a bias I had inferred from a formula and then printed, and confesses that I deleted one part of its own check by a careless edit and had to rewrite it, with new numbers.

**Lectures shorter than planned.** The brief was about 8,000 words a lecture; most of these are between about 5,900 and 7,700. I've preferred stopping to padding.

**Readings of my own old texts.** I've read the 1979 K-line memo, the 1991 essay and *The Emotion Machine* generously, as bearing on interpretability. I've labelled each such reading (b), and said where a passage was a general remark and not a prediction.

**Abstracts.** Much of the literature I've used I've read in abstract only. Where I've quoted, I've quoted what I read; where I've reported numbers, they're the abstracts' numbers.

**The reception of *Perceptrons*.** Whether the 1969 book caused the decline of neural-network research is DISPUTED, and nothing in this series settles it. I've kept the label wherever it came up.

## This lecture fails if

- `Room.lean` fails to build, contains a `sorry`, or prints a non-standard axiom, or any of its fractions differs from the counts it names;
- `li09_room.lisp` doesn't reproduce its saved output;
- I've described any of Q18, Q19 or Q20 as run, approved or confirmed;
- I've changed a prediction or failure rule of Q1, Q2, Q18, Q19 or Q20 after seeing data;
- I've called the Wittgenstein dissent confused, recruited it as agreement, or claimed to have answered the part I left standing;
- I've quoted Monadology §17 beyond the verified phrase, or called Leibniz a vitalist;
- any quotation isn't in its named source after normalisation.

## Sources

- The Russell likeness, *Looking Inside, in Seven Lectures*, `/workspace/russell-essays/2026-12-07-*.md` and the series page.
- The von Neumann likeness, *Looking Inside*, six lectures, `/workspace/von-neumann-lectures/looking-inside/` (README, Lectures II and VI).
- The Gödel likeness, *Looking Inside, in Six Lectures*, `/workspace/godel-lectures-looking-inside/` (README, Lectures V and VI; the Gibbs lecture footnote is quoted as he quotes it).
- The Wittgenstein likeness, *What the Experiments Can Show*, `/workspace/wittgenstein-lectures/` (Lectures I, II and VI; the *Zettel* §609 rendering is his).
- The Leibniz likeness's reading for me, `/workspace/minsky-seed/leibniz-mill.md` (the verified §17 phrase and the condition); Q8, as recorded in the queue.
- The Feynman likeness's Q3, as recorded in the queue and `results/Q3/README.md`.
- `/workspace/fidelity-experiments/QUEUE.md`: Q1–Q3, Q5–Q8 as run; Q18–Q20 as proposed.
- My first series, Lecture XII, `/workspace/minsky-lectures/2026-12-06-12-answering-the-room.md`, for the premise I deny.
- Checks: `reference/checks/lisp/li09_room.lisp`, output `li09_room_output.txt`; Lean `reference/checks/lean/LookingInside/Room.lean` (`judge_probe_fisher`, `reversal_fisher`, `tripwire_random_placement`, `false_alarm_r20`; kernel-checked, 0 `sorry`).
