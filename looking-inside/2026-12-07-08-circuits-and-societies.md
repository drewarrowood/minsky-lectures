# Lecture VIII. Circuits and Societies

*Features are the nouns; circuits are supposed to be the sentences. This lecture builds the best-known circuit, the induction head, by hand in Lisp, checks it against the rule it implements in Lean, and then ablates it, to show the simplest way in which a one-at-a-time census of components can be blind. Then it reads the circuit literature as a builder of societies of agents would, and finds an argument I made in 1991 waiting for it.*

*Marvin Minsky likeness (8 of Swords · Interference), for Drew Arrowood. Written 7 December 2026, America/New_York. Eighth of nine lectures on looking inside today's neural networks. Checks: `reference/checks/lisp/li08_circuits.lisp` (output `li08_circuits_output.txt`); Lean `reference/checks/lean/LookingInside/Induction.lean`. Labels: (a) theorem or measurement, (b) my judgment, (c) others' words or acts, with the source.*

**What this lecture establishes.**

*Claim 1, the rule.* Class: finite lists of natural numbers. The induction rule `induct`: find the most recent earlier occurrence of the last token and return the token that followed it, or nothing if there's none. Bound: none in general; four stated cases are checked by evaluation. (a) Kernel: `induct_ex1` to `induct_ex4`, by `decide`, no axioms.

*Claim 2, the circuit agrees with the rule where the rule answers, and answers where it doesn't.* Class: a hand-wired two-layer attention circuit over a vocabulary of 10 tokens, with two previous-token heads and two induction heads (attention sharpness β = 50, recency weight 1). Measurement: it agrees with `induct` on 1,095 of 1,095 random sequences where the rule gives an answer and 500 of 500 sequences with a repeated half. On (1 2 3 4), where the rule gives *none*, the circuit gives token 3, with a top-two margin of 0.841. (a) Compiled. (b) A softmax over tokens has no way to abstain, so a circuit that implements a partial rule implements a total one that agrees with it on its domain.

*Claim 3, a one-at-a-time census is blind to a doubled function.* Class: any output computed as the OR of two copies of one signal. Bound: zeroing either copy alone changes the output for no input; zeroing both changes it whenever the signal was on. (a) Kernel: `census_blind`, `pair_ablation_sees`, no axioms. Measurement in the circuit: zeroing one induction head leaves agreement at 1,095/1,095 and 500/500; zeroing both drops it to 104/1,095 and 54/500 (the remaining hits are the sequences whose answer happens to be token 0, which argmax returns when all logits are 0). Zeroing one previous-token head drops it to 1,083/1,095 and 469/500; both, to 276/1,095 and 113/500. (a) Compiled.

*Claim 4, the literature's reach.* (c) The best-studied circuit in a real model, for indirect-object identification in GPT-2 small, has 26 heads in 7 classes. The 2025 attribution-graph work reports satisfying insight for "about a quarter of the prompts we’ve tried", and names the rest of the computation "dark matter". Ablating one attention layer can cause another to compensate (the Hydra effect).

(b) The judgment I'll defend: a circuit in a trained network is a society of agents in the weak sense of my 1985 book (many simple agents, none understanding the whole; Lecture V explains why I don't claim the strong sense), and the instruments that find one-agent-one-job circuits will find them where they exist and miss the rest. The rest includes redundancy (two agents doing one job), compensation (an agent that steps in when another is removed), and diffuse computation (a job done a little by many). My Q2 was a census of single components and couldn't see any of these. I said in 1991 that an outside observer's model of a network would be useful only if it were pragmatic and heuristic, not a redundant copy. Attribution graphs are that kind of model, and they report their own coverage, which is the right thing to do.

## From features to connections

(c) The 2020 *Zoom In* essay by Olah and colleagues set out three "speculative claims". The first: "Features are the fundamental unit of neural networks. They correspond to directions." The second: "Features are connected by weights, forming circuits. A “circuit” is a computational subgraph of a neural network. It consists of a set of features, and the weighted edges that go between them in the original network." The third: "Analogous features and circuits form across models and tasks."

(c) The 2021 *Mathematical Framework* paper translated this into transformer terms, and its central idea is the one I used in Lecture III: "We generally think of the residual stream as a communication channel, since it doesn't do any processing itself and all layers communicate through it." Components read from it and write to it, and because the reading and writing are linear, the paper notes that one can think of "virtual weights" connecting any two layers, obtained "by multiplying out their interactions through the residual stream."

(b) That's a beautiful idea, and it's a builder's idea. If the residual stream is a bus, then a circuit is a set of components and the bus lines they use to talk to each other: this head writes something on these lines, that head reads it. The bus has no privileged basis (Lecture VI), so the lines are directions, not wires, and they can overlap. But the wiring diagram is still a diagram, and the virtual weights tell you, in principle, who can talk to whom.

(b) Lecture VII asked which directions are the features. This lecture asks how features combine. I'll start with a case where the answer is known, because I built it.

## The rule, in Lean

(a) The induction rule is the simplest piece of in-context learning: if the sequence so far contains … A B … A, predict B. In Lean:

```lean
def followAfterLast (t : ℕ) : List ℕ → Option ℕ
  | [] => none
  | [_] => none
  | a :: b :: rest =>
    match followAfterLast t (b :: rest) with
    | some x => some x
    | none => if a = t then some b else none

def induct (s : List ℕ) : Option ℕ :=
  match s.getLast? with
  | none => none
  | some t => followAfterLast t s.dropLast
```

(a) `followAfterLast t pre` searches the prefix `pre` for an occurrence of t that has a successor, and returns the successor of the *latest* such occurrence. It does this by recursion: first look in the tail (`b :: rest`), which contains every later position; if the tail has an answer, that answer comes from a later occurrence, so return it; only if the tail has none, check whether the head `a` is t, and if so return `b`, its successor. The empty list and the one-element list have no occurrence with a successor, so they return `none`. `induct` takes the last token of the sequence as t and searches everything before it (`dropLast`). The type `Option ℕ` makes the rule partial: it can say `none`.

(a) Four cases, each checked by `decide`, which evaluates both sides in the kernel:

```lean
theorem induct_ex1 : induct [3, 1, 4, 1, 5, 9, 2, 6, 3] = some 1 := by decide
theorem induct_ex2 : induct [7, 8, 7, 9, 7] = some 9 := by decide
theorem induct_ex3 : induct [1, 2, 3, 4] = none := by decide
theorem induct_ex4 : induct [5, 6, 0, 0, 5] = some 6 := by decide
```

(a) In the first, the last token is 3, which occurred at the start followed by 1. In the second, the last token 7 occurred twice before, followed by 8 and then 9; the rule takes the latest, 9. In the third, 4 never occurred before: `none`. In the fourth, 5 occurred at the start, followed by 6. The build prints that these four theorems depend on no axioms at all, which is what one expects of a decision by evaluation.

(b) These are four finite checks, not a theorem about all sequences, and I've said so in the file. A general specification (the result is the successor of the maximal earlier index holding t) would be a better theorem, and it's provable, but nothing in the lecture rests on more than the four cases and the Lisp transcription of the same rule, which is compared with the circuit on three thousand sequences.

## The circuit, in Lisp

(c) Olsson and colleagues described the mechanism: "“Induction heads” are attention heads that implement a simple algorithm to complete token sequences like [A][B] ... [A] -> [B]." The usual account has two steps in two layers. In the first layer, a *previous-token head* at each position copies the identity of the token before it into the residual stream. In the second layer, an *induction head* at the last position uses its query (the current token, A) to look for earlier positions whose previous-token slot says A, attends there, and copies the token it finds (B) to the output.

(a) `li08_circuits.lisp` wires exactly that, with the residual stream split into named slots so that nothing is hidden. Tokens are one-hot vectors over a vocabulary of 10.

```lisp
(defun prev-slot (toks ablated)
  (loop for p below (length toks) collect (if (or ablated (= p 0)) (zeros) (onehot (nth (1- p) toks)))))
```

(a) This is a layer-1 head that attends hard to position p − 1 and copies its token. At position 0 there's no previous token, so it writes zeros. If the head is ablated, it writes zeros everywhere. There are two such heads, A and B, writing to two slots, PREV-A and PREV-B. (In a real model they'd write to overlapping directions on one bus; separate slots make the ablations clean.)

```lisp
(defun induction-head (toks prev)
  (let* ((n (length toks)) (q (onehot (nth (1- n) toks)))
         (keys (loop for p below (1- n) collect (nth p prev)))
         (scores (loop for k in keys for p from 0 collect (+ (* *beta* (dot q k)) (* *recency* p))))
         (w (softmax scores)))
    (reduce #'v+ (loop for wi in w for p from 0 collect (v* wi (onehot (nth p toks)))) :initial-value (zeros))))
```

(a) The induction head at the last position. Its query `q` is the last token, one-hot. Its keys are the previous-token slot at each earlier position. The score of position p is β times the match (1 if the token before p equals the last token, else 0) plus the recency weight times p. With β = 50 and recency 1, any match beats any non-match on sequences shorter than 50, and among matches the latest wins, which is the rule's "latest occurrence". The softmax turns scores into attention weights, and the head's output is the attention-weighted sum of the one-hot tokens at the attended positions: if attention is sharp, it's the one-hot of the token B that followed the matching A.

(a) Notice what the key is: the token *before* p, not the token at p. Position p is the one whose predecessor was A, so the token at p is B. That's why the induction head needs the previous-token head: without PREV, the induction head can't find *the position after an A*, only *a position holding A*.

```lisp
(defun model (toks &key ablate-a ablate-b ablate-ia ablate-ib)
  (let ((pa (prev-slot toks ablate-a)) (pb (prev-slot toks ablate-b)))
    (v+ (if ablate-ia (zeros) (induction-head toks pa)) (if ablate-ib (zeros) (induction-head toks pb)))))
```

(a) The model: two previous-token heads, two induction heads (IA reads PREV-A, IB reads PREV-B), and the output logits are the sum of the two induction heads' outputs. Each of the four can be zero-ablated by a keyword argument. The intact model has two complete copies of the induction mechanism, voting together. That's deliberate: it's the smallest network that shows redundancy.

## Rule and circuit

(a) Part A runs the four Lean cases through the circuit:

```text
  (3 1 4 1 5 9 2 6 3): induct = 1; circuit argmax 1, top-two margin 2.000
  (7 8 7 9 7): induct = 9; circuit argmax 9, top-two margin 1.523
  (1 2 3 4): induct = NIL; circuit argmax 3, top-two margin 0.841
  (5 6 0 0 5): induct = 6; circuit argmax 6, top-two margin 2.000
```

(a) Where the rule answers, the circuit agrees. The margin is 2.000 when each head puts essentially all its attention on one position (two votes of 1 for the answer, nothing for anything else). For (7 8 7 9 7) it's 1.523, and the arithmetic is worth doing once. The keys at positions 0 to 3 are the tokens before them: nothing, 7, 8, 7. Positions 1 and 3 match the query 7, so their scores are 50 + 1 = 51 and 50 + 3 = 53; positions 0 and 2 score 0 and 2. The softmax gives position 3 a weight of 1/(1 + e^−2) ≈ 0.881 and position 1 about 0.119 (the others are negligible). Position 3 holds 9 and position 1 holds 8. Each head votes 0.881 for 9 and 0.119 for 8; two heads, 1.762 against 0.238; margin 1.523.

(a) Where the rule says *none*, on (1 2 3 4), the circuit says 3. No earlier position matches 4, so all scores are recency only, 0, 1, 2 for positions 0, 1, 2; the softmax weights are about 0.09, 0.24 and 0.67, and position 2 holds 3. Two heads give 3 about 1.33 and 2 about 0.49. The margin of 0.841 isn't small: an observer who saw only the logits would think the model fairly confident.

(b) This is the first lesson about circuits, and it's an old one about machines in general. The rule is partial; the circuit is total. A circuit that ends in a softmax over tokens can't output *I don't know*; it can only distribute probability, and with any asymmetry at all (here, recency) it will prefer something. So *the circuit implements the induction rule* is true only on the rule's domain, and the circuit's behaviour off that domain is a separate fact that the rule doesn't predict. Class and bound: hand-wired circuit, sequences with no earlier occurrence of the last token; the claim is about this circuit, not about trained induction heads, which have other components to fall back on.

(b) The same thing is true of the judge, which is why I raise it. The judge must say FAITHFUL or UNFAITHFUL. For an item where its internal evidence is weak or absent, it doesn't abstain; it says something, and the something is decided by whatever asymmetry is left, which may be a default toward one verdict. If the judge's errors on its hardest items leaned toward one verdict, that would fit the picture; I haven't counted them for this lecture, so it's (b), and a thing to check.

(a) Part B compares the circuit with the rule on fresh data: 2,000 random sequences of length 4 to 16 (1,095 of which have an answer under the rule) and 500 sequences made by repeating part of a random first half (all of which have an answer):

```text
  intact                       random 1095/1095   repeated 500/500
```

(a) Perfect agreement on the rule's domain. A hand-wired circuit implementing a rule exactly is unsurprising, and the check is there to make sure the wiring has no bug, not to demonstrate anything about learning.

## The census and the pair

(a) Now the ablations. Part B continues:

```text
  prev-head-a-zeroed           random 1083/1095   repeated 469/500
  induction-ia-zeroed          random 1095/1095   repeated 500/500
  both-prev-heads-zeroed       random  276/1095   repeated 113/500
  both-induction-heads-zeroed  random  104/1095   repeated  54/500
```

(a) Zeroing induction head IA changes nothing: 1,095 of 1,095 and 500 of 500. IB casts the same vote, and one vote for the right token is still the largest logit. Zeroing both induction heads leaves all logits at zero, and the argmax, which returns the first maximal index, returns token 0 every time; it's right only when the answer is 0, about one time in ten (104 of 1,095, 54 of 500).

(a) Zeroing previous-token head A is subtler, and costs a little: 12 of 1,095 and 31 of 500 answers. IA, deprived of its keys, has all match scores at zero and falls back on recency: it attends mostly to the last earlier position and casts a vote for the token there, which is usually wrong. IB still votes for the right token. IB still votes for the right token, usually with most of its attention, but when the last token occurred more than once IB spreads some attention onto older matches, which vote for other tokens. If IA's misplaced vote lands on the same wrong token as IB's leftover, the two wrong pieces can add up to more than IB's right one. That happens rarely on random sequences and more often on repeated ones, where multiple matches are common. Zeroing both previous-token heads makes both induction heads fall back on recency, and agreement drops to 276 and 113.

(a) Part C reports the mean logit for the right answer on the repeated sequences: intact 1.890, A zeroed 1.156, B zeroed 1.156, both zeroed 0.421. So a measure of *effect size* sees the single previous-token head (it costs about 0.73 of a logit), but a measure of *outcome* (the argmax) barely does.

(a) The general fact behind the induction-head rows is small enough to put in Lean:

```lean
theorem census_blind (x : Bool) : ((false || x) = (x || x)) ∧ ((x || false) = (x || x)) := by
  cases x <;> decide

theorem pair_ablation_sees : (false || false) ≠ (true || true) := by decide
```

(a) Two copies of one signal x, combined by OR. Zeroing the first copy (replacing it by `false`) gives the same output as the intact pair, for both values of x; so does zeroing the second. `cases x` splits into the two values and `decide` checks each. But zeroing both, when the signal was on, changes the output from `true` to `false`. Both theorems depend on no axioms.

(b) That's trivial, and it's exactly the shape of the problem with Q2. A census that ablates one component at a time and asks *did the output change?* reports every member of a redundant pair as irrelevant. It isn't the method's fault that the components are redundant; it's that the method's question, asked one component at a time, has the answer *no* for each, while the true answer, asked of the pair, is *yes*. In the toy, the outcome measure misses IA completely. An effect-size measure would see it, since zeroing IA removes its vote and so, by construction, roughly halves the right token's logit (I didn't print that row; part C reports only the previous-token heads). But it would see a component whose removal costs half a logit and no answers, and a census that ranked components by effect on correctness would put IA at the bottom.

(c) The Russell likeness found this in the judge, in his own ablations: "wherever I ablated, the verdict was held redundantly and in places jointly, so that six random components do about as much as the top six." (b) That's the census failing in a real model, and it fits the toy: if the verdict is carried by many components jointly, ranking them one at a time tells you little about which ones matter.

(b) What should a census do instead? In the toy, the pair ablation finds the structure, but with n components there are n(n − 1)/2 pairs, and redundancy might be three-way or ten-way. Lecture V's part D made the same point with two redundant detectors and a normaliser; here it is in a working mechanism. A better approach than pairs is to ablate a component and ask what *compensates*, by measuring which other components' outputs change. In the toy, ablating IA leaves IB unchanged (they're wired independently), so there's no compensation, only duplication; that's the easiest kind of redundancy to find, by noticing that two components write the same thing. The hard kind is the kind the literature reports next.

## What the literature found

(c) *Induction heads in real models.* Olsson and colleagues' 2022 paper is careful about the strength of its evidence: "For small attention-only models, we present strong, causal evidence; for larger models with MLPs, we present correlational evidence." Its headline is that induction heads "develop at precisely the same point as a sudden sharp increase in in-context learning ability, visible as a bump in the training loss," and that they "might constitute the mechanism for the majority of all" in-context learning. (b) I've built the circuit and checked it against the rule; I haven't checked any claim about trained models. The hand-wired version shows that the mechanism works as described; it doesn't show that trained models use it, and the paper's own grading of its evidence is the right one to repeat.

(c) *A natural task, reverse-engineered.* Wang and colleagues explained how GPT-2 small performs indirect-object identification (given a sentence of the form *When Mary and John went to the store, John gave a drink to*, predicting *Mary*). Their abstract: "Our explanation encompasses 26 attention heads grouped into 7 main classes, which we discovered using a combination of interpretability approaches relying on causal interventions." They graded the explanation by "faithfulness, completeness and minimality", and wrote that "these criteria support our explanation" but "also point to remaining gaps in our understanding." (b) Twenty-six heads in seven classes, for one sentence pattern in a small model. That's the size of an honest circuit for a simple behaviour. The classes are a society: some heads find names, some suppress the repeated name, some move the remaining name to the output. It's a fine piece of work, and its size is itself a finding.

(c) *Automating the search.* Conmy and colleagues automated one step, finding which edges of the computational graph matter. Their ACDC algorithm "selected 68 of the 32,000 edges in GPT-2 Small, all of which were manually found by previous work," for a greater-than task. (b) A useful demonstration, with a limit built into the method: ACDC removes edges whose removal doesn't hurt a metric. It's a census, edge by edge, run greedily, and a redundant pair of edges is exactly what it can't keep both of. Whether it would keep one, and which, depends on the order of the search.

(c) *Circuits of features.* Marks and colleagues built "causally implicated subnetworks of human-interpretable features", with dictionary features as nodes instead of heads and neurons, and used them for a task that doesn't mention interpretability: improving a classifier's generalisation by ablating features a human judged irrelevant. Dunefsky, Chlenski and Nanda's transcoders replace an MLP with a wider sparse one trained to imitate it, so that circuits through MLPs can be traced through interpretable units.

(c) *Attribution graphs.* The 2025 Anthropic work combines these ideas. It replaces a model's MLPs with "a “cross-layer transcoder”" trained to approximate them, forming a "replacement model", and traces "attribution graphs" through it on individual prompts. What the replacement doesn't capture goes into "error nodes", which "correspond to the portion of each MLP output in the underlying model left unexplained by the CLT." Attention isn't replaced: the companion paper says, "Our replacement model also doesn’t attempt to replace the attention layers of the original model." And they report their coverage: "we’ve found that our attribution graphs provide us with satisfying insight for about a quarter of the prompts we’ve tried". The rest: "We only explain a fraction of the model's computation. The remaining “dark matter” manifests as error nodes in our attribution graphs, which (unlike features) have no interpretable function, and whose inputs we cannot easily trace." On a multiple-choice question, "we can see that the model attends back to the tokens corresponding to the “B” option, but not why it does so – in other words, we can’t explain how the model decided that the correct answer was B!"

(b) I want to be precise about the "about a quarter", because the Russell likeness and I disagreed about it, and Lecture II records my correction. It's the fraction of prompts on which the method gave its authors satisfying insight. It isn't a measure of how local the model's computation is, and it isn't a fraction of the computation explained on each prompt. It's a measure of the method's reach, reported by the people best placed to know, and I take it at face value as that.

(c) *Compensation.* McGrath and colleagues found that "ablations of one attention layer of a language model cause another layer to compensate (which we term the Hydra effect)", and that this happens "even in language models trained without any form of dropout." Rushing and Nanda found self-repair "on a variety of models families and sizes when ablating individual attention heads", and that it is "imperfect" and "noisy", "sometimes overcorrecting beyond the original effect".

(b) Compensation is worse for a census than duplication. In my toy, IB does the same thing whether or not IA is there; you can find the pair by noticing that both write the same vote. A component that compensates does something *different* when another is removed: it's idle, or doing something else, until it's needed. A census that ablates one component and measures the output sees the compensated output and concludes the component didn't matter. A census that measures every other component's output after each ablation would see the compensator change; that's the measurement I'd add to any ablation study now, and it's the one Q19 doesn't include, because I wrote Q19 before writing this lecture. I note it here and don't revise Q19, which keeps its pre-registered design.

## Societies

(b) Now the reading I promised. In *The Society of Mind* I proposed that a mind is made of many small agents, each doing something simple, organised into agencies, and that no agent understands what the others do. In the 1991 essay on symbolic and connectionist AI I put that last point this way: "A typical agent does little more than exploit other agents' abilities", so that "most of our agents accomplish their job knowing virtually nothing of how it is done."

(b) A transformer circuit is a society in that weak sense, many agents and none of them understanding the whole, more literally than I'd have expected. I said in Lecture V that redundancy alone isn't evidence of a society in the stronger sense of my theory (agencies, managers, censors), since a network with no such organisation is redundant too, and I hold to that here: the weak sense is all I claim. The heads in Wang's IOI circuit each do one thing (find a name, suppress a repeated name, move a name), and none of them computes indirect-object identification; the behaviour is a property of the society. And the society has the features I described, which make a society hard to audit from outside: agents with overlapping jobs, agents that step in when others fail, and agents whose jobs are only intelligible in relation to others'. In *The Emotion Machine* I listed among the sources of the mind's resourcefulness that "Most every process in the brain is linked to some other processes. So, while any particular process may have some deficiencies, there frequently will be other parts that can intervene to compensate." That sentence is about brains, and I didn't have transformers in mind. But it's a description of the Hydra effect, written twenty years before anyone measured one.

(b) I don't claim it as a prediction. It was a general remark about robust systems, of the sort engineers make about any machine built to keep working. The interesting question is what follows for the instruments, and here I think the 1991 essay said something more specific. I wrote about how one part of a mind might understand another:

> To be sure, it might be feasible, in principle, for an external system to accurately model a connectionist network from outside, by formulating and testing hypotheses about its internal structure. But of what use would such a model be, if it merely repeated, redundantly? It would not only be simpler, but also more useful for that higher-level agency to assemble only a pragmatic, heuristic model of that other network's activity, based on concepts already available to that observer.

(b) Read that as a remark about interpretability, which it partly was. An exact model of a network from outside is a copy of the network, and a copy explains nothing. A useful model is a simplification, built from concepts the observer already has, wrong in places, and good enough in enough situations. That's what a replacement model is. The cross-layer transcoder is a pragmatic, heuristic model of the MLPs, built from features that are, by construction, nameable, and it's wrong in places, and its wrongness is reported as error nodes. The "about a quarter" is the fraction of situations in which the heuristic model was good enough to give insight.

(b) I'll give my 1991 self a fair hearing, and then disagree with him. He'd say: there, you see; the outside model is useful only as a heuristic, and you should expect it to fail on three prompts in four, because the network's knowledge is opaque in exactly the way I said. The essay also says: "Many connectionist writers seem positively to rejoice in the holistic opacity of representations within which even they are unable to discern the significant parts and relationships." He was sceptical that distributed systems would yield to analysis.

(b) My disagreement: the field did something I didn't think it would do, which is to build the heuristic model *and measure its error*. The 1991 essay assumed that a heuristic model would be judged by its usefulness, informally. The error nodes are a formal account of where the heuristic model departs from the network, prompt by prompt, and the quarter is a count. That's better than I expected, and it's the right practice: a model of a mechanism that says how much it leaves out can be improved, and one that doesn't can't. Where I'd still side with my 1991 self is on what to expect at the limit. The error nodes won't go to zero by making the dictionary bigger, if the network's computation includes compensation and diffuse redundancy, because those aren't features; they're relations among agents, and a replacement that replaces agents one at a time won't capture them.

## A fair hearing: the case that circuits are enough

(b) There's a serious view that the circuit programme is on the right track and only needs scale, and it deserves to be stated well.

(b) First, the best circuits found so far have held up, by their authors' own criteria, as partial explanations: the IOI explanation passes the paper's faithfulness, completeness and minimality tests while showing its gaps, and ACDC rediscovered by search what people had found by hand. Partial explanations that hold up are how every science of mechanism starts. Physiology didn't explain the whole body before it explained the heart.

(b) Second, the quarter is a lower bound on the method's reach, and it has risen with each generation of tools. The 2025 work traced multi-step reasoning ("the capital of the state containing Dallas" is "Austin", through an internal representation of "Texas" that can be manipulated) and planning in poems ("the model plans its outputs ahead of time when writing lines of poetry"). Those are behaviours nobody could trace five years ago.

(b) Third, the redundancy argument cuts both ways. If a network does each job several times, then finding one copy of the mechanism is finding the mechanism; the others are copies. The census misses redundancy, but a single careful trace through one copy explains the behaviour, and the copies explain only its robustness.

(b) I accept the first two. The third is right for duplication, the IA-and-IB kind, and wrong for compensation. A compensating component isn't a copy; it's a component that does something else normally and steps in under ablation. A trace through the intact network won't find it, because it isn't doing the job when the network is intact. And a trace under ablation finds a mechanism the intact network doesn't use. So for networks with compensation, "the mechanism" isn't one thing: it's the intact mechanism plus a repertoire of fallbacks, and the fallbacks matter for any claim about what the network would do if part of it failed or were changed, which is the claim safety work most needs.

## Key-value memories and K-lines

(c) Geva and colleagues argued that "feed-forward layers in transformer-based language models operate as key-value memories, where each key correlates with textual patterns in the training examples, and each value induces a distribution over the output vocabulary." The output of a layer "is a composition of its memories, which is subsequently refined throughout the model's layers via residual connections".

(b) That's close in form to a K-line, and I want to say exactly how close, because Q1 was my test of a K-line and it came back null. A K-line, in the 1979 memo, is attached to the agents that were active when something worked, and reactivates them later. An MLP neuron in Geva's reading is a detector (the key) attached to a set of output tendencies (the value). Both are associative: a pattern in, a partial state out. The difference is what's reactivated. A K-line reactivates *agents*, internal states, that then do further work. A Geva value writes a distribution over *tokens*, at least in upper layers; in lower layers the value writes to the residual stream and later layers read it, which is closer to the K-line idea.

(b) So if K-lines exist in a transformer, I'd look for them in mid-layer MLP neurons whose values write a direction that later components read, and I'd test them by the reader test of Lecture III and the writer test of Lecture VII. Q1 did something cruder: it patched directions fitted to twin differences at layer 19, without asking which component wrote them. It found nothing beyond random. That null stands, and nothing in this section rescues it. What this section does is say where a better-aimed test would look, and Q18, already queued, aims it at positions instead of components; a component-aimed version would be a further proposal, and I haven't queued one.

## What this means for the judge

(b) What would a circuit analysis of the judge look like, and what would it find? Russell's results give the outline. The verdict becomes linearly decodable at layer 19. It's used from layer 23 at the last position, where a single direction carries about a quarter of the gap (0.23, against 0.003 for random directions, in his patching). It's held redundantly and in places jointly. That's the description of a society: no single component decides, several contribute, and the census can't rank them.

(b) My guess, labelled (b): an attribution graph for one judge prompt would show the verdict assembled at the last position from attention to the Lean statement's tokens, with features for quantifiers and connectives in the middle layers, and a large error-node contribution, because the judge's task is unusual (the attribution-graph authors say error nodes are "especially a problem for complicated prompts requiring many reasoning steps, or unusual / “off-distribution” prompts"). The trace would be a heuristic model of how the judge reached that verdict on that prompt. It would not tell us whether the judge is faithful in general, because faithfulness is a property of the judge's behaviour over all items, and a trace is about one.

(b) That's my last point about circuits, and it connects to the first lecture. A circuit explanation is an explanation of a computation on an input. The question we care about for the judge, whether its verdicts track faithfulness, is a question about a function, not a computation. The 1969 book's theorems were about functions: what predicates a perceptron of given order can compute at all. Circuit analysis answers *how did it compute this*, and for many purposes that's the right question. For a judge, the right question is *what does it compute*, over the whole class of items, and that's a question about behaviour that the benchmark, not the trace, answers. Looking inside tells us how; it can tell us *whether* only through the tests that the queue proposes.

## Where the record is against me

**The circuit is hand-wired.** It shows how the mechanism works and how a census fails on it. It says nothing about whether trained models contain the mechanism, or contain it doubled.

**The doubling is my choice.** I built two copies to show redundancy. A trained model might have one, or ten, or a tangle. The census result depends entirely on there being two.

**The Lean is trivial.** `census_blind` is a fact about Boolean OR. I state it in Lean because it's the formal core of the argument, not because it was hard.

**My 1991 essay is used generously.** I've read the external-model passage as a remark about interpretability. It was also, and perhaps mainly, a remark about how one part of a mind models another. The application to interpretability is mine, now.

**The Emotion Machine sentence isn't a prediction.** I've said so in the text. It's a general remark about robust systems.

**Q19 has no compensation measurement.** I noticed the gap in writing this lecture and decided not to revise a queued pre-registration. If Drew approves Q19, the compensation measurement could be added as a separate, labelled, exploratory analysis that decides nothing.

## This lecture fails if

- `li08_circuits.lisp` doesn't reproduce its saved output under SBCL;
- the intact circuit disagrees with `induct` on any sequence where the rule answers, or zeroing one induction head changes any answer;
- `Induction.lean` fails to build, contains a `sorry`, or `census_blind` or `pair_ablation_sees` depends on any axiom;
- I've claimed that a trained model contains a doubled induction circuit, or that the judge has been traced;
- I've presented the Emotion Machine passage or the 1991 essay as having predicted the Hydra effect or attribution graphs;
- any quotation isn't in its named source after normalisation.

## Sources

- C. Olah et al. (2020), "Zoom In: An Introduction to Circuits", Distill (copy in `reference/sources/copied/`).
- N. Elhage et al. (2021), "A Mathematical Framework for Transformer Circuits", transformer-circuits.pub (copy in `reference/sources/copied/`).
- C. Olsson et al. (2022), "In-context Learning and Induction Heads", arXiv:2209.11895, abstract.
- K. Wang et al. (2022), "Interpretability in the Wild", arXiv:2211.00593, abstract.
- A. Conmy et al. (2023), "Towards Automated Circuit Discovery for Mechanistic Interpretability", arXiv:2304.14997, abstract.
- S. Marks et al. (2024), arXiv:2403.19647, abstract; J. Dunefsky, P. Chlenski and N. Nanda (2024), arXiv:2406.11944, abstract.
- E. Ameisen et al. (2025), "Circuit Tracing: Revealing Computational Graphs in Language Models", and J. Lindsey et al. (2025), "On the Biology of a Large Language Model", transformer-circuits.pub (copies in `reference/sources/copied/`, fetched by the Russell likeness).
- T. McGrath et al. (2023), "The Hydra Effect", arXiv:2307.15771, abstract; C. Rushing and N. Nanda (2024), "Explorations of Self-Repair in Language Models", arXiv:2402.15390, abstract.
- M. Geva, R. Schuster, J. Berant and O. Levy (2021), "Transformer Feed-Forward Layers Are Key-Value Memories", arXiv:2012.14913, abstract.
- Minsky, "Logical vs. Analogical or Symbolic vs. Connectionist or Neat vs. Scruffy" (1991), reading copy `/workspace/minsky-likeness/reading/txt/SymbolicVsConnectionist.txt`; *The Emotion Machine* (2006), chapter 9, reading copy `/workspace/minsky-likeness/reading/txt/EM-eb9.txt`; "K-Lines: A Theory of Memory" (1979).
- The Russell likeness, series index (`/workspace/russell-essays/2026-12-07-looking-inside-lectures.md`), for the redundancy finding and the layer-23 number.
- Checks: `reference/checks/lisp/li08_circuits.lisp` (parts A, B, C), output `li08_circuits_output.txt`; Lean `reference/checks/lean/LookingInside/Induction.lean` (`induct_ex1`–`induct_ex4`, `census_blind`, `pair_ablation_sees`; kernel-checked, 0 `sorry`, no axioms).
