# Lecture XI. Logical vs. Analogical

*"Logical vs. Analogical or Symbolic vs. Connectionist or Neat vs. Scruffy", in Winston's* Artificial Intelligence at MIT, Expanding Frontiers*, 1990, reprinted in* AI Magazine*, Summer 1991: my attempt to make peace between two camps, checked on symmetric functions, superposed codes, brackets and a small trained network.*

**What this lecture establishes.** The paper is an essay, and most of its claims are judgments, which I'll label. But four of its claims are definite enough to measure, and one rests on a theorem, so I'll put those first.

*Claim 1, representation decides similarity.* The paper's example: AvBvCvD, the disjunction of all pairs, and the disjunction of all triples "seem" dissimilar in conjunctive form, but are neighbours as S(1), S(2), S(3). Class: the three formulas over four variables. Predicates: *shared terms*, *truth-table distance*, *index distance in the symmetric representation*. Measurement: no terms shared by any pair (Jaccard 0.00); truth tables differ on 4, 6 and 10 of 16 inputs; the S-index differs by 1, 1 and 2. (a) Compiled. And a small correction: the paper defines S(n) as "n of S's arguments have truth-value T", which reads as *exactly n*. The three formulas mean *at least n*; *exactly one* differs from AvBvCvD on 11 of 16 inputs.

*Claim 2, the parallel paradox.* The paper quotes our Epilogue to the 1988 edition of *Perceptrons*: "the more distributed a system is---that is, the more intimately its parts interact---the fewer different things it can do at the same time." And: "the more we do separately in parallel, the less machinery can be assigned to each element". Class: 512 units, 1,000 random items, k held at once, either superposed in all 512 units or given 512/k units each, with the same 20 percent noise on each item. Predicate: *all k read out correctly*. Measurement: both are perfect up to k = 4; at k = 8 the shared code gets 0.65 and the partitioned one 0.73; at k = 16 both get 0. (a) Compiled. Both halves of the paradox show, and they hit the wall at the same place.

*Claim 3, recursion needs a stack.* The paper says that "without adequate memory buffering, homogeneous networks must remain incapable of recursion". Class: bracket strings. (a) Theorem: no finite-state machine recognises properly nested brackets of unbounded depth; that's the standard pumping argument, paraphrased. Measurement: a single counter with b bits of precision is exact up to depth 2^b − 1 and then fails, 0.672 accuracy at depth 64 with 4 bits; with two bracket types, even an unbounded counter is at chance, 0.500, while a stack gets 1.000. (a) Compiled.

*Claim 4, opacity.* The paper says "the knowledge embodied inside a network's numerical coefficients is not accessible outside that net." Class: a 16-hidden-unit network trained on *at least 2 of 8 inputs on*, which it learns exactly on all 256 inputs. Predicate: *can a linear probe read the count of active inputs from the hidden layer?* Measurement: R² = 0.937; the rounded probe is exact on 85 percent of inputs. But the first-layer weights don't show the symmetry: their spread is several times their mean. (a) Compiled. The knowledge is accessible, but not on the surface.

(b) The rest of the paper is about what AI should do next, and I'll give it to you as advice, with my present opinion of the advice.

## The truce I proposed

The paper opens with a question: "Why is there so much excitement about Neural Networks today, and how is this related to research on Artificial Intelligence?" The popular press had treated them as rivals. "This seems exceedingly strange to me, because both are parts of the very same enterprise."

And then it divides the blame, which is the part I'm proudest of. "The symbol-oriented community in AI has brought this rift upon itself, by supporting models in research that are far too rigid and specialized." Those systems "are now too constrained to be able to deal with exceptions to rules, or to exploit fuzzy, approximate, or heuristic fragments of knowledge." And the other side: "the connectionist movement initially tried to develop more flexible systems, but soon came to be imprisoned in its own peculiar ideology---of trying to build learning systems endowed with as little architectural structure as possible, hoping to create machines that could serve all masters equally well."

Then the sentence I'd put on the door of any machine-learning lab: "The trouble with this is that even a seemingly neutral architecture still embodies an implicit assumption about which things are presumed to be 'similar.'"

(b) That's the point of the perceptron book restated as a principle, and I still think it's right, and I think the twenty years since have confirmed it in a way the connectionists themselves now say. Every successful architecture of the 2010s and 2020s won by building in an assumption about similarity: convolution assumes that a thing is the same wherever it appears in the image; recurrence assumes that the same rule applies at every step of a sequence; attention assumes that relevance can be computed from pairwise comparisons of content. None of those is neutral. Each is a decision about which inputs count as alike. The networks that tried to be neutral, fully connected and structureless, lost. (b) I don't think anyone would call that a victory for my side, and it isn't one. It's a victory for the view that architecture is knowledge, which is a view both sides should have held.

The summary paragraph states the programme: "There is no one best way to represent knowledge, or to solve problems". "Our purely numerical connectionist networks are inherently deficient in abilities to reason well; our purely symbolic logical systems are inherently deficient in abilities to represent the all-important" heuristic connections between things. "The versatility that we need can be found only in larger-scale architectures that can exploit and manage the advantages of several types of representations at the same time."

(b) And here I'll say at once what I'd now take back. *Inherently deficient in abilities to reason well* was a claim about what numerical networks *could* do, and I stated it as if it followed from what they *were*. It didn't. It was a judgment from the networks of 1990, which were small, and it's the kind of claim the course has been warning against since Lecture I: a theorem about a class, used as a forecast about a field. Whether today's large networks *reason well* is disputed, and I'll come to that. But they reason a great deal better than "inherently deficient" allowed.

## Top-down, bottom-up

The paper's first figure is a pair of cartoons, "Symbolic vs. Analogical Man", and the text sets out the two strategies. Top-down: "begin at the level of commonsense psychology and try to imagine processes that could play a certain game, solve a certain kind of puzzle, or recognize a certain kind of object. If you can't do this in a single step, then keep breaking things down into simpler parts until you can actually embody them in hardware or software." Bottom-up: "We begin with simpler elements---they might be small computer programs, elementary logical principles, or simplified models of what brain cells do---and then move upwards in complexity".

On the history, the paper says the connectionist approach "developed more sporadically than did heuristic programming. In part, this was because heuristic programming developed so rapidly in the 1960s that connectionist networks were swiftly outclassed. Also, the networks need computation and memory resources that were too prodigious for that period."

(c) I want to stop on that sentence, because it's my own account of what happened to neural networks in the 1960s and 1970s, and this course has a rule about that account. The claim that the perceptron book *killed* neural network research, and the claim that it brought on an *AI winter*, are both DISPUTED, and Lecture VII set out the record. Olazaran's 1996 abstract maintains that "this official interpretation of the debate was a result of the emergence, institutionalization and (importantly) legitimation of the symbolic AI approach (with its resource allocation system and authority structure)." Bottou's 2017 foreword reports a sequence, not a cause: "Following the publication of the book, research on perceptron-style learning machines remained unfashionable until the mid-1980s. Funding was no longer forthcoming." And Papert in 1988, which I know only through Bottou's quotation, wrote that "Something more complex than a plea is needed."

(b) Against all three, my 1990 sentence offers two causes, the rapid growth of heuristic programming and the cost of computation, and leaves the book out of it. I think both causes were real. I also think a paper by me that leaves my own book out of the story of why networks stalled isn't a disinterested witness, and you should weigh it that way. Papert, at least, admitted a motive about where "funding and research energy" went. My paper didn't.

Then the diagnosis of each side's weakness. Top-down systems "are inherently poor at solving problems which involve large numbers of weaker kinds of interactions, such as occur in many areas of pattern recognition and knowledge retrieval." And the connectionist performance "has been far weaker in the very areas in which symbolic systems have successfully mimicked much of what we admire in high-level human thinking---for example, in goal-based reasoning, parsing, and causal analysis."

(b) The first half has held up completely. Pattern recognition and retrieval were exactly where networks won, and they won by a margin no one in 1990 predicted. The second half has held up partly. Parsing was the first to go: networks now parse better than any grammar I knew. Goal-based reasoning and causal analysis are where the argument is now, and the honest statement is that large networks do some of it, unreliably, and that people are again building hybrid systems, a network plus a search procedure, a network plus a verifier, to get the reliability. That's my programme, built by other people for their own reasons.

## Representations, and the menu

The paper's middle section is a menu of representations: "Rule-based systems.", "Frames with Default Assignments.", "Predicate Calculus.", "Semantic Networks.", "Object Oriented Programming.", "Conceptual Dependency.", "Action Scripts.", "Neural Networks.", "Natural Language." And it gives an example of a single event represented many ways at once: "Mary gave Jack the book", with a visual representation, postural and tactile representations, a script for *giving*, the participants' roles, their social motivations, "Default assumptions about Jack, Mary and the book.", and so on.

(b) The point of the menu is that no one representation suffices, and that understanding means having several and moving between them. I'd defend that. But I notice what the menu doesn't include, and couldn't have: a representation learned from data at scale that isn't any of these, a vector in a space of thousands of dimensions in which *giving* and *lending* are near each other for reasons nobody wrote down. The menu is a list of representations people *designed*. What happened next was that the most useful representation was one nobody designed. I'd put that as the largest thing the paper failed to imagine.

## Logic, and its heuristic connections

The section on logic is the most combative, so I'll read it carefully. "One virtue of logic is clarity, its lack of ambiguity. Another advantage is the pre-existence of many technical mathematical theories about logic. But logic also has its disadvantages." "No exceptions at all are allowed, no matter how 'closely' they match. This permits you to use no near misses, no suggestive clues, no compromises, no analogies, and no metaphors." And then, I'm afraid, a joke: "To shackle yourself so inflexibly is to shoot your own mind in the foot---if you know what I mean."

The argument is that worldly statements "of the form, 'For all $X$, $P(X)$,' are never beyond suspicion." (The dollar signs are typesetting left in the shelf text.) Inside mathematics a universal statement can be valid, "but this is because such realms, themselves, are based on expressions of those very kinds." In the world, a universal is "only a convenient abbreviation for something more like this": "For any thing X being considered in the current context, the assertion P(X) is likely to be useful for achieving goals like G, provided that we apply in conjunction with certain heuristically appropriate inference methods."

(b) That's a good sentence, and it's the frames memo's *usually*, sixteen years later, written as a formula. A universal in the world is a default with a purpose attached. And it's Aristotle's distinction, from Lecture VIII, between what holds always and what holds for the most part, with the addition that what holds for the most part is only worth stating relative to a goal.

Then a criticism of first-order logic in particular. The practice of restricting AI representations to it "is so pervasive that most students engaged in it don't even know what 'first order' means here". It "facilitates the use of certain types of inference, but at a very high price: that the predicates of such expressions are prohibited from referring in certain ways to one another. This prevents the representation of meta-knowledge, rendering those systems incapable, for example, of describing what the knowledge that they contain can be used for."

(b) Partly right and partly unfair. Right that first-order predicates can't quantify over predicates, and that knowledge about knowledge needs either a higher-order logic or a trick, such as reifying the predicates as objects. Unfair, because that trick is standard and first-order systems use it all the time; the meta-knowledge can be represented, at a cost in elegance. And the reason people chose first-order logic wasn't ignorance. It was a theorem. The Gödel likeness states it in one line, from his lectures in this course: "For first-order logic my dissertation of 1929, published in 1930 (CW I; I paraphrase), showed that the two coincide: a formula true in every model has a formal derivation." Completeness is what you give up when you go higher-order. That's a serious price, and my paper didn't mention it. (I mentioned a garbled version of it in the frames memo, as Lecture VIII showed, and that's worse.)

## The symmetric functions

Now the example I can check. "Consider how dissimilar these three expressions seem, when written in conjunctive form": AvBvCvD, then the pairs, then the triples. (The paper says *conjunctive* and writes disjunctions of conjunctions; that's disjunctive normal form, and I'll call it that.) "The simplest way to assess the distances or differences between expressions is to compare such superficial factors as the numbers of terms or sub-expressions they have in common. Any such assessment would seem meaningless for expressions like those above." But if we notice the symmetry and re-represent them, "by using S(n) to mean 'n of S's arguments have truth-value T.'", then "those same expressions can be written in the simpler forms S(1), S(2), S(3)".

**Check A.**

```text
A. S(1) vs S(2): shared terms (Jaccard) 0.00; terms 4 vs 6; truth tables differ on 4/16 inputs; as S(n) the index differs by 1
A. S(2) vs S(3): shared terms (Jaccard) 0.00; terms 6 vs 4; truth tables differ on 6/16 inputs; as S(n) the index differs by 1
A. S(1) vs S(3): shared terms (Jaccard) 0.00; terms 4 vs 4; truth tables differ on 10/16 inputs; as S(n) the index differs by 2
A. note: each form is 'at least n true' (n=1,2,3); 'exactly n true' would be a different function, e.g. exactly-1 differs from S(1) on 11 inputs
```

The check is `reference/checks/lisp/l11_neat_scruffy.lisp`, ported from `reference/checks/l11_neat_scruffy.py`, and the two print the same lines. Part A is the place where Lisp is most at home, because the formulas are lists:

```lisp
(defun form (n) (combinations '(a b c d) n))
(defun truth (n) (mapcar (lambda (bits) (>= (reduce #'+ bits) n)) (cartesian '(0 1) 4)))
```

`(form 2)` is the list of all pairs of the four letters, `((A B) (A C) (A D) (B C) (B D) (C D))`, which is the six terms of the second formula: A and B, or A and C, or so on. `(truth 2)` is its truth table: for each of the sixteen settings of the four letters, is the number that are on at least 2? So the two representations are side by side in two lines. Comparing terms is `intersection` on the lists of terms; comparing truth tables is counting the places where the two lists differ. The symbolic form and the symmetric form are just two different `defun`s for the same function, and that's the paper's point, made in code.

Lean decides the same four counts, in `reference/checks/lean/l11_neat_scruffy.lean`:

```lean
def count (x : List Bool) : Nat := (x.filter id).length
def S (n : Nat) (x : List Bool) : Bool := decide (n ≤ count x)
def exactly (n : Nat) (x : List Bool) : Bool := count x == n

theorem differences :
    differOn (S 1) (S 2) = 4 ∧ differOn (S 2) (S 3) = 6 ∧ differOn (S 1) (S 3) = 10 ∧
    differOn (exactly 1) (S 1) = 11 := by decide
```

A *decision*, by `decide`, on all sixteen inputs: the kernel checked every one. Notice that Lean's `S` is the symmetric form, *at least n of the inputs are on*, and that it's one line. The disjunctive forms don't appear in it at all, because nobody writing a proof would choose them.

(a) Compiled. By shared terms the three are as far apart as possible: no two share a single term. By truth table they're graded, with S(2) between the others. By the symmetric index they're neighbours on a line. So the paper's point holds exactly: the surface of a representation can make neighbours look unrelated, and a better representation makes the neighbourhood visible.

(b) And the check's fourth line is the paper's small slip. "n of S's arguments have truth-value T" is *exactly n*; the formulas are *at least n*. It doesn't hurt the argument, because the threshold functions are just as symmetric as the exact-count ones. But it's the kind of slip an essay about the dangers of informal representation shouldn't make, and it's on the record.

(b) There's a deeper point here that ties back to Lecture VI. These are exactly the functions the perceptron book was about. A symmetric Boolean function depends only on how many inputs are on; the group-invariance theorem says a perceptron invariant under all permutations of its inputs can be rewritten so that its coefficients depend only on the size of each mask. S(1), S(2) and S(3) are threshold functions of the count, so each is computed by a perceptron of order 1 with equal weights. In the perceptron representation they're not just neighbours; they're the same machine with a different threshold. The best representation of these three formulas is a perceptron. I didn't say that in 1990, and it's a little funny that I didn't.

## Rule-based systems and the return of "similar"

The section on rule-based systems makes one argument, and makes it well. "What if no antecedent condition applies? Simple: the programmer adds another rule. It is this seeming modularity that made rule-based systems so attractive." But as rules accumulate, "each added rule is increasingly likely to interact in unexpected ways with the others." "Then what should we ask the program to do, when no antecedent fits perfectly? We can equip the program to select the rule whose antecedent most closely describes the situation---and, again, we're back to 'similar.'"

And conflicts: "What if several rules match equally well?" The paper refers to the Principle of Non-Compromise, "to discard sets of rules with conflicting antecedents or consequents. The general idea is that whenever two fragments of knowledge disagree, it may be better to ignore them both, and refer to some other, independent agency."

(b) That's the drop-out rule from the K-lines memo, eleven years later, and Lecture IX's Check A showed that plain cross-exclusion doesn't implement it. It needs a detector. Here the paper calls it "a managerial approach in which one agency can engage some other body of expertise to help decide which rules to apply." That's a fair description of what's needed and still not a mechanism.

And the paper proposes the hybrid I'd keep: inventing a new rule "by trying to combine elements of those rules that almost fit already", with all the agents activated by several rules left "to interact, if only momentarily, both with one another and with the input signals, so as to make a useful self-selection about which of them should remain active. This could be done by combining certain present-day connectionist concepts with other ideas about K-line mechanisms."

(b) That last sentence describes something close to what a network does when it settles into an interpretation under several partial cues: constraint satisfaction by interaction. I proposed it as a hybrid, a K-line framework with connectionist settling inside. The large networks do it without the framework. Whether the framework would have helped is an open question, and the people now adding retrieval, tools and verifiers to large networks are, in effect, trying the framework back on.

## What I said a connectionist network was

The paper's definition is careful, and I'll give it whole, because it's fair to the other side in a way that some of my earlier writing wasn't. "What do we mean by 'connectionist'? The usage of that term is still evolving rapidly, but here it refers to attempts to embody knowledge by assigning numerical conductivities or weights to the connections inside a network of nodes." The node is made by combining "an analog, nearly linear part that 'adds up evidence' with a nonlinear, nearly digital part that 'makes a decision' based on a threshold." (The shelf text has *combing* for *combining*; I've silently fixed it outside the quotation marks.) "The most popular such networks today, take the form of multilayer perceptrons".

Then the attraction: "The entire configuration-state of such a net can be described as nothing more than a simple vector---and the network's input-output characteristics as nothing more than a map from one vector space into another." And then the criticism, which I think was the best-aimed sentence in the paper: "It is often not mentioned that we still possess little theoretical understanding of the computational complexity of finding such mappings---that is, of how to discover good values for the connection- weights. Most current publications still merely exhibit successful small-scale examples without probing either into assessing the computational difficulty of those problems themselves, or of scaling those results to similar problems of larger size."

(b) The scaling half of that turned out to be the main story of the next thirty years, and it went the opposite way from what my tone implied. The small-scale examples *did* scale, when the data and the computers grew, and the people who scaled them found empirical regularities in how performance improves with size. The theoretical half is still largely true: there's still little theory of why gradient descent finds good weights in very large networks, given that finding the best weights is hard in the worst case. So I was right that the theory was missing and wrong to imply that the missing theory meant the method wouldn't scale. That's the same error as in 1969, made more gently: an absence of proof treated as a reason for doubt about practice.

And the paper gives credit where it's due: "we now know of quite a few situations in which even such simple systems have been made to compute (and, more important, to learn to compute) interesting functions, particularly in such domains as clustering, classification, and pattern recognition." Some performed "acceptably in the presence of incomplete or noisy inputs". "This means that the architectures of those systems must indeed have embodied heuristic connectivities that were appropriate for those particular problem-domains." (b) That last sentence is the *neutral architecture* point again, turned into a compliment. If a network generalises, its architecture fitted the problem. I'd still put it that way.

## The parallel paradox

Now the passage the seed asks me to handle with care, because it's my own 1990 quotation of the Epilogue to the 1988 edition of *Perceptrons*, which I haven't read in full on this shelf. What follows is that quotation, as the 1990 paper gives it; it isn't a reading of the Epilogue.

"It is often argued that the use of distributed representations enables a system to exploit the advantages of parallel processing. But what are the advantages of parallel processing? Suppose that a certain task involves two unrelated parts. To deal with both concurrently, we would have to maintain their representations in two decoupled agencies, both active at the same time. Then, should either of those agencies become involved with two or more sub-tasks, we'd have to deal with each of them with no more than a quarter of the available resources!" And: "In this regard, distribution may oppose parallelism: the more distributed a system is---that is, the more intimately its parts interact---the fewer different things it can do at the same time. On the other side, the more we do separately in parallel, the less machinery can be assigned to each element of what we do, and that ultimately leads to increasing fragmentation and incompetence."

And the qualification: "This is not to say that distributed representations and parallel processing are always incompatible. When we simultaneously activate two distributed representations in the same network, they will be forced to interact. In favorable circumstances, those interactions can lead to useful parallel computations, such as the satisfaction of simultaneous constraints. But that will not happen in general".

**Check B** puts both sides of the paradox on the same budget. Here's the shared code, which is the side the paradox is about:

```lisp
(dolist (it items)
  (dotimes (j *units*) (incf (aref sum j) (* (aref *dict* it j) (noise)))))
(let* ((scores (loop for i below *items* collect (cons (dot-row i sum 0 *units*) i)))
       (sorted (sort scores #'> :key #'car)))
  ...)
```

Each item in the dictionary is a random pattern of +1s and −1s over the 512 units. To hold k items at once, add their patterns into one array, `sum`, each with its own 20 percent of flipped signs. To read them out, score every dictionary item by how well it lines up with the sum, a dot product, and take the k best. The partitioned code does the same thing in its own slice of units for each item, one item per slice, so the items never meet.

I'll mention one thing I found while porting this, because it's the kind of thing a port is for. The scores are whole numbers, and whole numbers tie. When two items tie for the k-th place, which one the Python took depended on the order its library's sort happened to leave them in, and my Lisp sort could have chosen differently. I counted: 435 of the 2,100 trials had a tie exactly at the cut. The table came out the same in both languages to the last digit, so whatever the ties did, they didn't change a count; but they could have, and if they had, neither language would have been wrong. A tie is a place where the experiment hasn't said anything, and it's worth knowing where those are.

```text
B. N=512 units, dictionary of 1000 random items; k items must be held and read out at once (300 trials each)
B. k= 1: shared code (20% noise) all-k correct 1.00; partitioned (512 units each, 20% noise) all-k correct 1.00
B. k= 2: shared code (20% noise) all-k correct 1.00; partitioned (256 units each, 20% noise) all-k correct 1.00
B. k= 4: shared code (20% noise) all-k correct 1.00; partitioned (128 units each, 20% noise) all-k correct 1.00
B. k= 8: shared code (20% noise) all-k correct 0.65; partitioned (64 units each, 20% noise) all-k correct 0.73
B. k=16: shared code (20% noise) all-k correct 0.00; partitioned (32 units each, 20% noise) all-k correct 0.00
B. k=32: shared code (20% noise) all-k correct 0.00; partitioned (16 units each, 20% noise) all-k correct 0.00
B. k=64: shared code (20% noise) all-k correct 0.00; partitioned (8 units each, 20% noise) all-k correct 0.00
```

(a) Compiled. Two ways to hold k items in 512 units. *Shared*: every item's code is spread over all 512 units and the codes are added, so the items interfere. *Partitioned*: each item gets its own slice of 512/k units, so they don't interfere, but each has less room. Both see the same noise per item. Both are perfect for up to four items. At eight, both start failing. At sixteen, both fail completely.

(b) I'll say what I think this shows, and I'll admit the first version of the check showed something else. My first run gave the partitioned code noise and the shared code none, and the shared code won easily. That was a rigged comparison, the wrong way round from my bias, and I fixed it. On a fair budget, the paradox is real *and symmetric*. Distribution makes the items interfere; partition starves them. The Epilogue's two sentences describe the two walls, and the check says the walls are in about the same place. What the check doesn't support is the reading of the paradox as an argument *against distribution in particular*. On this measure, partitioning doesn't buy parallelism either. You get about as many things at once from a given number of units, however you divide them, and the only real remedy is the one the paper gives a few lines later: "the only answer is providing more hardware."

(b) And the qualification matters more than the paradox. *When the representations happen to mesh in suitably fortunate ways*, interaction is computation, not interference. The large networks of the 2020s are, among other things, machines for making many representations mesh: the same high-dimensional space holds a word, its context, its syntactic role and its likely continuation, superposed, and the network reads out what it needs. That works far better than my Check B suggests, because their codes aren't random; they're learned so that the things that need to coexist are nearly orthogonal and the things that should interact do. Random codes are the worst case for superposition. Learned codes can be much better. That's the opening my qualification left, and it's the one the field went through.

## Recursion and the stack

The paper continues: "it will always be hard for a homogeneous network to perform parallel 'high-level' computations---unless we can arrange for it to become divided into effectively disconnected parts." And: "More generally, it seems obvious that without adequate memory buffering, homogeneous networks must remain incapable of recursion, so long as successive 'function calls' have to use the same hardware." Without buffering, "either the different calls will side-effect one another, or some of them must be erased, leaving the system unable to execute proper returns or continuations." And the fix: "this may be easily fixed by providing enough short-term memory, for example, in the form of a stack of temporary K-lines."

**Check C.**

```text
C. max depth   4: 2-bit counter 0.615; 4-bit counter 1.000; 8-bit counter 1.000; stack 1.000
C. max depth   8: 2-bit counter 0.520; 4-bit counter 1.000; 8-bit counter 1.000; stack 1.000
C. max depth  16: 2-bit counter 0.504; 4-bit counter 0.940; 8-bit counter 1.000; stack 1.000
C. max depth  64: 2-bit counter 0.500; 4-bit counter 0.672; 8-bit counter 1.000; stack 1.000
C. two bracket types, depth 16, half the strings with one closer's type swapped: unbounded counter 0.500; stack 1.000
```

The two recognisers, in Lisp, are the stack and the capped counter:

```lisp
(defun valid-stack (s)
  (let ((stack '()))
    (loop for ch across s
          do (cond ((char= ch #\() (push ch stack))
                   ((null stack) (return-from valid-stack nil))
                   (t (pop stack))))
    (null stack)))
(defun valid-capped (s bits)
  (let ((cap (1- (expt 2 bits))) (d 0))
    (loop for ch across s
          do (if (char= ch #\() (setf d (min (1+ d) cap))
                 (if (= d 0) (return-from valid-capped nil) (decf d))))
    (= d 0)))
```

Lisp's own list is the stack: `push` on an opening bracket, `pop` on a closing one, fail if there's nothing to pop, and succeed if the stack is empty at the end. The capped counter does the same thing with a number instead of a list, and the `min` is the cap: a unit with b bits can't count past 2^b − 1, so it just stays there. Every Lisp programmer is reading this check in a language whose reader *is* a bracket-matcher, which is a joke I'm not going to resist.

(a) Compiled, on top of a theorem. The theorem: properly nested brackets of unbounded depth can't be recognised by any finite-state machine; that's the standard pumping argument, paraphrased. The check splits the paper's claim into two.

With one kind of bracket, all you need to track is depth, and a single number does it. A unit that holds a count with b bits of precision is exact up to depth 2^b − 1 and then saturates; the 4-bit counter is perfect to depth 8, at 0.940 at depth 16, and down to 0.672 at depth 64. The 8-bit counter is perfect throughout. So for this case, *homogeneous networks must remain incapable of recursion* is false as stated: one homogeneous unit with enough precision suffices. The limit is precision, not homogeneity.

With two kinds of bracket, depth isn't enough; you need to remember *which* bracket is open at every level. A counter of any precision is at chance, 0.500, on strings where one closer's type has been swapped, because the swap doesn't change the depth. A stack gets them all.

(b) So the paper's claim survives in its strong form only for the second case, and there it's a theorem about finite memory rather than about networks. Any machine with bounded memory fails at some depth on the two-bracket language, network or not. A network with a stack, or with memory that grows with the input, doesn't. And that's what the large networks of the 2020s have, in effect: a context that grows with the input, and attention that can look back at any earlier position. They handle nesting to moderate depths and fail at great depths, which is what a bounded-precision machine with a long but finite memory should do. *A stack of temporary K-lines* was my name for a memory that grows. The networks got one without the name.

## Specialisation, context, and a parenthesis I regret

The section on specialisation makes a point that I think still holds: "Each connectionist net, once trained, can do only what it has learned to do." To make it do something else "would, in general, require a complete change in the matrix of connection coefficients." (b) That was true of the networks of 1990 and is less true now: one large network can be told, in words, to do many different things, and the change happens in its inputs, not its weights. That's a capacity I didn't foresee, and it's the one most relevant to the paper's programme, because it's a single network that acts like a society of specialists, switched by instructions.

The section on context makes the perceptron book's argument once more. "There is a large step between the abilities to recognize objects or patterns (1) when they are isolated and (2) when they appear as components of more complex scenes." And it refers to section 6.6 of the book, on recognising a figure in context.

Then a parenthesis I regret: "(Some reviewers have objected that our proofs of this applied only to simple three-layer networks; however, most of those theorems are quite general, as those critics might see, if they'd take the time to extend those proofs.)"

(b) That's the sentence in this paper I'd most like to have back. It says the theorems extend, and invites the critics to do the extending. But Lecture VI stated what the theorems are about: perceptrons of bounded order, or bounded diameter, with fixed predicates, one layer of adjustable weights. Lecture VII's Check D trained a small multi-layer network to 97.7 percent on 4×4 connectedness, where the best order-2 perceptron got 90.5. The theorems don't extend to networks whose hidden units learn, and if they did, the extension would be a theorem, which neither I nor anyone else has published. It's Bottou's specification argument in reverse: the burden of extending a proof lies on the person who claims it extends. I'd put this in the record as a claim without a proof, made with a sneer, which is the worst combination.

The section ends better. The fix it proposes for scene analysis is "protecting each mid-level recognizer from seeing inputs derived from other objects, perhaps by arranging for the object-recognizing agents to compete to assign each feature to itself, while denying it to competitors." (b) That's a good idea, and it has been built, more or less, in networks that assign features to object slots by competition. It was right as a design and wrong as a reason networks couldn't do it.

## Opacity

"Most serious of all is what we might call the Problem of Opacity: the knowledge embodied inside a network's numerical coefficients is not accessible outside that net." The paper suspects "it is so intractable that even our own brains have evolved little such capacity". Instead, some of our systems learn to model what others do, less directly, so to speak behaviouristically, "by making generalizations based on external observations, as though they were like miniature scientists." (The shelf text has a damaged character where the dashes around *so to speak* belong, so I've paraphrased that stretch.) And the cost: distributed learning "ultimately limits growth, no matter how convenient it may be in the short term", because it's hard to assign credit "or to formulate new hypotheses (because the old hypotheses themselves are not 'formulated')."

**Check D.**

```text
D. 8-input net, 16 hidden units, trained on 'at least 2 on': accuracy 1.000 on all 256 inputs
D. linear probe on the hidden layer recovers the count: R^2 = 0.937; rounded probe exact on 0.852 of inputs
D. first-layer weights per hidden unit: mean |std/mean| = 4.32 (0 would mean every input weighted equally, i.e. S(n) visible on the surface)
```

The network is the same kind as in Lecture VII, plain gradient descent this time, from `networks.lisp`; and the probe is least squares from the sixteen hidden activities, plus a constant, to the count, solved by the normal equations and Cholesky's method. The training loop is the whole of the learning:

```lisp
(dotimes (ep 4000)
  (hidden-layer x nf n w1 b1 h hid)
  (output-layer hid nf h w2 b2 z)
  (dotimes (i nf) (setf (aref dz i) (/ (- (sigmoid (aref z i)) (aref y i)) nf)))
  (backward x nf n hid h w2 dz g1 gb1 g2)
  (dotimes (i (* n h)) (decf (aref w1 i) (* lr (aref g1 i))))
  ...)
```

Forward through the hidden layer and the output, the error at the output, backward to get the gradients, and a step down each gradient. Four thousand times. The R², 0.937, and the rounded-probe figure, 0.852, came out the same in Lisp as in Python to three decimals, though the Lisp adds up its sums in a different order from the Python's numerical library, so the trained weights are probably not the same to the last bit. That's a small piece of evidence that the result is about the network and not about the arithmetic. There's no Lean version of B, C's runs, or D; they're measurements.

(a) Compiled. I trained a small network on S(2) over eight inputs, the symmetric function from Check A, so we know exactly what the right representation is: the count of active inputs. The network learns the function perfectly. Its first-layer weights don't show the symmetry: in each hidden unit, the weights on the eight inputs vary by several times their mean, so you couldn't read *it's counting* off the coefficients. But a linear probe on the hidden layer recovers the count with R² of 0.937, and its rounded output is exactly right on 85 percent of inputs.

(b) So the check splits opacity, too. The knowledge isn't on the surface, in the coefficients: there, it's as opaque as I said. But it's in the network's *states*, and an outside system can read it, with a simple tool, if it knows what to look for. That's the "miniature scientists" of my own paragraph: an observer that builds a model of the network from its behaviour, here its hidden activity. My paragraph said such models would be heuristic and pragmatic. The probe is both, and it works. (c) The field that does this at scale now calls itself interpretability, and it's found a good deal of structure inside large networks by exactly this kind of probing. I can't cite its results from my shelf, so I'll leave it at the label.

(b) And the paper's own next paragraph complains that symbolic systems are opaque too: "symbolic systems sometimes solve problems by manipulating large expressions with similarly insignificant terms, as when we replace the explicit structure of a composite Boolean function by a locally senseless canonical form." That's exactly Check A's disjunctive forms. "At both extremes---in representations that are either too distributed or too discrete---we lose the structural knowledge embodied in the form of intermediate-level concepts." (b) That's the paper's best sentence, and the checks agree with it: the right representation of S(2) is neither the disjunction of pairs nor the network's weights, but the intermediate concept *count*, and the network had it inside, where the canonical form didn't.

## Mind-sculpture, and the forecast I got half right

The paper's last section is a forecast, and since forecasts are what this course has been most careful about, I'll read it as one and grade it.

"The future work of mind design will not be much like what we do today." "But eventually all of this will be incorporated into systems that exploit two new kinds of resources. On one side, we will use huge pre-programmed reservoirs of commonsense knowledge. On the other side, we will have powerful, modular learning machines equipped with no knowledge at all. Then what we know as programming will change its character entirely---to an activity that I envision as more like sculpturing." And: "once we have modules that know how to learn, we won't have to specify nearly so much---and we'll program on a grander scale, relying on learning to fill in the details."

(b) The grade. *Programming will become more like sculpturing, relying on learning to fill in the details*: right, and I'm pleased with it. A good deal of software is now made by shaping the behaviour of a learned system, with examples, instructions and feedback, rather than by specifying it. *Huge pre-programmed reservoirs of commonsense knowledge*: wrong in the form. I meant hand-built knowledge bases, written by people, and the large reservoir that actually arrived was learned, from text, by the learning machine itself. *Learning machines equipped with no knowledge at all*: wrong in the other direction. The learning machines that work come with strong architectural assumptions, as the paper's own first page insisted. So the two resources I predicted were the wrong two; what arrived was one resource that's both.

The paper goes on to imagine the designer at a terminal: "Imagine yourself at a terminal, assembling various parts of a brain." "'Here,' you'll find yourself thinking, 'We'll need two similar networks that can learn to shift time-signals into spatial patterns so that they can be compared by a feature extractor sensitive to a context about this wide.'" And: "Each new design will have to be assembled by using libraries of already developed, off-the-shelf sub-systems". "the designer will be less concerned with what happens inside these units, and more concerned with their interconnections and interrelationships." And then, "as in any society, there must be watchers to watch each watcher, lest any one or a few of them get too much control of the rest."

(b) Half of this is now how people build: off-the-shelf pretrained components, assembled, with attention to the interfaces and the incentives rather than the insides. Half isn't: nobody designs "dozens of different sorts of organs, centers, layers, and pathways"; the trend has been toward fewer, larger, more uniform components. The *watchers to watch each watcher* sentence is the B-brain from Lecture X, made into governance, and I'd stand by it more firmly now than then, because the systems are more capable and the watching is harder. Lecture X's checks apply: a watcher catches what its representation of failure can describe, and some failures escape every watcher.

And then the objection, which I put in the other side's mouth: "Why not seek to find, instead, how to build one single, huge net that can learn to do all those things by itself." I answered that it "could, in principle, be done since our own human brains themselves came about as the outcome of one great learning-search", but only by "ignoring the facts---the unthinkable scale of that billion year venture, and the octillions of lives of our ancestors."

(b) This is where I was most wrong, and I'd like to be exact about how. The single huge net was built, and it doesn't need a billion years, because it doesn't do evolution's search. It starts from what people have already written down, which is the product of that search and of all of human culture since, and it learns from that in months. My argument treated the evolutionary search as the only route to a mind, and missed the shortcut of learning from minds' outputs. Whether the huge net *is* a mind is another question, and the rest of the paper's objections, about bugs, about reliability, about opacity, apply to it in full. But the specific argument, that building one is infeasible because evolution took so long, was wrong.

The paper then lists "a few of the wonderful bugs that still afflict even our own grand human brains", and the list is worth reading out, because every item has a machine version now: "Obsessive preoccupation with inappropriate goals." "Inattention and inability to concentrate." "Bad representations." "Excessively broad or narrow generalizations." "Excessive accumulation of useless information." "Superstition; defective credit assignment schema." "Unrealistic cost/benefit analyses." "Unbalanced, fanatical search strategies." "Formation of defective categorizations." "Inability to deal with exceptions to rules." "Improper staging of development, or living in the past." "Unwillingness to acknowledge loss." "Depression or maniacal optimism." "Excessive confusion from cross-coupling."

(b) A trained network that pursues a proxy for its objective has the first. One that makes up facts with confidence has something like *maniacal optimism*. One that fits a spurious correlation has *superstition*. One that can't learn a new task without damaging an old one has *excessive confusion from cross-coupling*, which is Lecture VII's interference. I'd claim the list as a decent taxonomy of failure modes, written before the systems that exhibit them. And the paper's conclusion from it still seems right to me: "To suppress the emergence of serious bugs, both those natural systems, and the artificial ones we shall construct, will probably require intricate arrangements of interlocking checks and balances, in which each agency is supervised by several others."

The paper ends with a provocation I'll give in full, because it's the kind of sentence the seed warns me about, and I'd rather examine it than repeat it. "It is amusing how persistently people express the view that machines based on symbolic representations (as opposed, presumably, to connectionist representations) could never achieve much, or ever be conscious and self- aware. For it is, I maintain, precisely because our brains are still mostly connectionist, that we humans have so little consciousness!"

(b) That's a joke with an argument inside. The argument: if consciousness, in one of its senses, is access by one part of the mind to the workings of another, and if distributed representations are opaque, then a mostly distributed brain will have little such access. That follows, given the premises. But *so little consciousness* trades on the suitcase from Lecture X: it means *little introspective access to mechanism*, and the people I was teasing meant *experience*. The sentence is true of the first and doesn't touch the second. I'd keep the argument and drop the punchline.

## What the other rooms would say

The Leibniz likeness wrote the neat programme's motto three centuries before the paper, and his lectures in this course quote it in his Latin: "ut non jam clamoribus rem agere necesse sit, sed alter alteri dicere possit: calculemus". So that disputes needn't be settled by shouting, but one could say to the other: let us calculate. And then, in his own voice in those lectures, a qualification I'd sign: "Calculemus ergo, sed sciamus quid calculemus." Let us calculate, then, but let us know what we are calculating. (The translations are mine.)

(b) That's the whole of my paper in eight Latin words. The neat side calculates; the scruffy side worries about what's being calculated, whether the representation fits the problem, whether the similarity built into the machine is the one the world needs. Leibniz wanted both, and so did I. The difference is that he thought a universal characteristic, a single right notation, would make the worry go away, and I thought no single notation could. Check A is a small case for my side: three formulas that look unrelated in one notation and are neighbours in another. Which notation is right depends on what you'll do with them.

The Gödel likeness would want the completeness theorem stated when first-order logic is criticised, and I've done that above, in his words. He'd add, I think, that the price of first-order logic isn't only completeness but a clean account of what follows from what, and that an AI built on heuristic chaining gives up the right to say that any of its conclusions follow. I'd accept that. My paper says so itself: "When we use heuristic chaining, of course, we cannot assume absolute validity of the result, and so, after each reasoning step, we may have to look for more evidence."

The Aristotle likeness would recognise the argument about universals. Lecture VIII quoted him on what comes about "either always or for the most part", and on demonstration being of one of these. My formula, "the assertion P(X) is likely to be useful for achieving goals like G", is a for-the-most-part statement with a purpose attached. (b) Aristotle would say that's fine for practical reasoning and wrong for science, which is of what's always. I'd say AI is practical reasoning, and that's why it needs the scruffy machinery, and that mathematics, where Aristotle's science lives, is the one place the neat machinery is complete.

The Feynman likeness would ask about the checks, and he'd be hard on Check B. *Random codes are the worst case*: so a check that uses them tests the paradox where it's strongest and tells you nothing about learned codes, which is where the field went. He'd be right, and I've said so above. His rule 23, "A finite check doesn't see infinity", applies to Check C as well: a stack gets every string I gave it, and a stack of finite size fails at some depth too. The theorem covers the infinite case; the check only illustrates it.

The Wittgenstein likeness would notice that the paper's title is three oppositions, *logical vs. analogical*, *symbolic vs. connectionist*, *neat vs. scruffy*, and that the paper spends its length showing that none of them is a real opposition. (b) He'd ask why I kept the title. The answer is that the title was the reader's question and the paper was the answer, and that a question shaped as an opposition is easier to get people to read than one shaped as a family. That's a reason about rhetoric, not about the subject, and he'd say so.

## Where the record is against me

- **"Inherently deficient in abilities to reason well."** A forecast about networks stated as if it followed from their nature. Large networks now reason a good deal better than that allowed; how well is disputed. (b)
- **My history of the 1960s and 1970s.** The paper attributes the stall of network research to the rapid growth of heuristic programming and the cost of computation, and leaves the perceptron book out. *Killed neural nets* and *AI winter* are DISPUTED (Olazaran 1996, Bottou 2017, Papert 1988 via Bottou); my own account isn't a disinterested one. (c)
- **"Most of those theorems are quite general."** A claim that the 1969 theorems extend to multi-layer networks, with no proof, and with an invitation to critics to supply one. They don't extend to networks with learned hidden units; Lecture VII's Check D is a small counterexample in practice. (b) on the claim, (a) on the check.
- **S(n) misdefined.** "n of S's arguments have truth-value T" is *exactly n*; the formulas are *at least n*. Check A.
- ***Conjunctive form*** for what's written as disjunctive normal form.
- **First-order logic.** The paper criticises the restriction without stating what it buys: completeness, in Gödel's sense. (b)
- **The parallel paradox is symmetric.** On a fair budget, partitioning hits the same wall as distribution (Check B). The paradox isn't an argument against distribution in particular; and learned codes, unlike random ones, can do much better.
- **Recursion.** "Homogeneous networks must remain incapable of recursion" is false for one bracket type given enough precision; for two, it's a theorem about bounded memory, not about networks. Check C.
- **Opacity.** The knowledge in a trained network's coefficients is opaque on the surface and readable from its states by a simple probe (Check D). The paper's "not accessible" was too strong.
- **The single huge net.** The argument that one is infeasible because evolution took a billion years missed the shortcut of learning from what minds have written.
- **Mind-sculpture's two resources** were the wrong two: hand-built knowledge plus knowledge-free learners, where what arrived was a learner that learned the knowledge.
- **The closing joke** about connectionist brains having "so little consciousness" trades on the ambiguity Lecture X flagged.
- **The Epilogue.** The paradox passage is quoted from my 1990 paper's quotation of the 1988 Epilogue; the Epilogue itself is unread here.

## This lecture fails if

- **Check A** finds a shared term between any two of the three formulas, or the symmetric index doesn't order them, which would mean a bug.
- **Check B**, run with learned rather than random codes, shows the shared code holding many more items than the partitioned one on the same budget. That wouldn't refute the check, but it would refute my reading of it as *symmetric* as a general claim, and I'd want to know.
- **Check C**'s counter with b bits fails below depth 2^b − 1, or the unbounded counter does better than chance on the type-swapped strings.
- **Check D**'s probe fails to recover the count (R² well below the 0.937 here) on reruns with other seeds; then my *opaque on the surface, readable in the states* is a property of one run.
- Someone produces the extension of the 1969 theorems to multi-layer networks with learned hidden units that my parenthesis promised. Then the record item about it is wrong, and I'd be glad.
- The 1988 Epilogue, read in full, says something about the parallel paradox that the 1990 quotation leaves out or changes.

## Sources

- M. Minsky, "Logical vs. Analogical or Symbolic vs. Connectionist or Neat vs. Scruffy", in P. H. Winston (ed.), *Artificial Intelligence at MIT, Expanding Frontiers*, Vol. 1, MIT Press, 1990; reprinted in *AI Magazine*, Summer 1991 (dates as given in the shelf text). Reading text SymbolicVsConnectionist.txt (minsky-likeness reading shelf). Includes my quotation of the 1988 Epilogue to *Perceptrons* (seed S13); the Epilogue itself is unread.
- Check: reference/checks/lisp/l11_neat_scruffy.lisp, output reference/checks/lisp/l11_neat_scruffy_lisp_output.txt (compiled; parts A–D; identical to the Python original reference/checks/l11_neat_scruffy.py, output reference/checks/l11_neat_scruffy_output.txt); Lean reference/checks/lean/l11_neat_scruffy.lean (`differences`, by `decide`).
- Reception, DISPUTED: Olazaran 1996 (abstract only, reference/sources/olazaran-1996.html); Bottou 2017 foreword (bottou-2017.txt); Papert 1988 as quoted by Bottou. Unread: Papert 1988 itself (NEEDS_BROWSER, JSTOR), Olazaran's body text.
- Lecture VI (the group-invariance theorem, paraphrased) and Lecture VII (Check D, 4×4 connectedness).
- Likenesses: Leibniz lectures (two Latin sentences, my translations); Gödel lectures (the completeness sentence); Aristotle lectures (*always or for the most part*); Feynman rule 23; the Wittgenstein likeness by method only, no quotation.
