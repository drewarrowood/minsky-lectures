# Lecture XII. Answering the Room

*"Matter, Mind and Models" and "Why People Think Computers Can't": what a machine can know about itself, checked on a program that prints itself, one that predicts itself, and one that can't be predicted. Then the answers I owe the people in this course's other rooms, in the order the seed gave them: Gödel, Russell, Leibniz, and Wittgenstein, whose dissent I answer and leave standing.*

**A note on the texts.** "Matter, Mind and Models" appeared in the *Proceedings of the IFIP Congress* of 1965, volume 1, pages 45 to 49, and was reprinted in *Semantic Information Processing* in 1968. The version on my shelf carries both facts, and its header gives only the 1968 book, so the two dates disagree on the same page; I'll use 1965 for first publication. It also says it "has some editorial simplifications made in 1995", and its closing note says the paper "was repeatedly revised since about 1954". "Why People Think Computers Can't" appeared in *AI Magazine* in the fall of 1982. For the dissent I've read, on the shelf, the Blue Book's page 61 in English and §§281, 359 and 360 of the *Philosophische Untersuchungen* in German; translations from the German are mine.

**What this lecture establishes.** The 1965 paper makes three definite claims about machines that model themselves, and each can be checked.

*Claim 1, a machine can contain a complete description of itself and still compute.* The paper says it's "possible to construct a Turing machine that can print out an entire description of itself and also execute an arbitrarily complicated computation". Class: programs. Predicate: *prints its own source exactly and also computes something else.* Measurement: a 296-character Lisp program prints its own source exactly, then prints fib(30) = 832040 (the Python version of the check does the same in 279 characters). (a) Compiled; that it's always possible is the recursion theorem, paraphrased.

*Claim 2, a program can use itself as its own model.* Predicate: *the machine predicts its own answer to a hypothetical question by interpreting its own description, and the prediction matches what it actually does.* Measurement: right on all 25 hypothetical inputs; and it can examine a recorded run step by step. (a) Compiled, and nearly trivial, which is the paper's point.

*Claim 3, no machine can predict everything about itself.* Class: any predictor of a program's output, including one that simulates the program. Predicate: *the predictor is right about a program that asks it what it will do and does the opposite.* Bound: never. Measurement: five predictors, from *always 0* to *simulate to depth 50*; each is wrong about its own contrary program. (a) Theorem, a diagonal argument, paraphrased; measurement compiled.

*Claim 4, interpreting costs, and the cost buys inspection.* The paper links consciousness, tentatively, to running interpretively rather than compiled. Measurement: the same computation run through a step-by-step interpreter is about 109 times slower than run directly, and 172 times slower with a full step trace kept; the trace has 15,003 steps you can examine. (a) Compiled; the link to consciousness is (b).

## Models, and why the relation has three places

The paper begins by saying what it's for. It "attempts to explain why people become confused by questions about the relation between mental and physical events." And it distinguishes two reasons a question might produce confused answers: "this may be because the question is ultimately meaningless or at least unanswerable, but it may also be because an adequate answer requires a powerful analytical apparatus." It's "the author's view that many important questions about the relation between mind and brain are of that second kind".

(b) I want to flag that sentence before the Wittgenstein section, because it's where he and I part, in my own first paragraph. He thought many such questions were of the first kind, products of a misunderstanding of the grammar of our words. I said they were of the second kind, questions that need better tools. I'll come back to it. I didn't claim, then or now, to have shown which.

Then the definition I'd still keep: "To an observer B, an object A* is a model of an object A to the extent that B can use A* to answer questions that interest him about A. The model relation is inherently ternary. Any attempt to suppress the role of the intentions of the investigator B leads to circular definitions or to ambiguities about 'essential features' and the like."

(b) That's the most useful sentence in the paper, and it's been the background of this whole course. A perceptron of order 2 is a model of connectedness for some questions and not others; a frame is a model of a living room to the extent you can use it to answer questions about this one; a probe on a hidden layer is a model of a network to the extent it predicts what the network will do. Every time someone asks whether a machine *really* has a model of something, the answer is: a model for whom, for which questions? The three-place relation doesn't settle any dispute. It makes the disputes answerable.

## Models of models

Then the paper turns the relation on the self. A man M answers questions about the world with an internal model W*. But "broader question about the nature of the world" have to be answered "by making general statements about W*". "If W** contains a model M* of M then M* can contain a model W** of W*; and, going one step further, W** may contain a model M** of M*. Indeed, this must be the case if M is to answer general questions about himself." Ordinary questions, how tall he is, are answered by M*; "very broad questions about his nature, e.g., what kind of a thing he is, etc., are answered, if at all, by descriptive statements made by M** about M*."

(The first clause, as printed on my shelf, has W** where the sense needs W*: *if W\* contains a model M\* of M*. I think it's a typesetting slip in the 1995 version and I'm quoting it as printed.)

And then a passage I'm glad I wrote, because it says where the theory stops: "Unfortunately, I cannot supply these details yet, and I expect serious problems in eventually clarifying them." "the notion 'contained in' is not sufficiently sophisticated to describe the kinds of relations between parts of program-like processes and second that the intuitive notion of 'model' used herein is likewise too unsophisticated to support developing the theory in technical detail."

(b) That's honest and it's still true. The paper gives a picture, models nested in models, and says the picture isn't a theory. The checks tonight make one part of the picture precise, the part that's about programs: a program can contain a description of itself (Check A), use it to answer questions about itself (Check B), and fail to answer some (Check C). That's the technical core of *a machine with a model of itself*, and it took the recursion theorem and the diagonal argument to make it exact. The rest of the picture, the bipartite world-model and the belief in dualism, is psychology, and it's (b).

## The dumbbell, and the belief in dualism

"A man's model of the world has a distinctly bipartite structure: One part is concerned with matters of mechanical, geometrical, physical character, while the other is associated with things like goals, meanings, social matters, and the like." "Hence, a man's model of himself is bipartite, one part concerning his body as a physical object and the other accounting for his social and psychological experience." When we see an object start to move, "we expect to find either a physical force or a psychological purpose".

The paper is careful that the split is approximate: a person's W* "is not really two clearly disjoint parts but usually has more than one overlapping, indistinctly bounded models." And it has a line about infants that I'm fond of: "An infant is not a monist: It simply hasn't enough structure in its M* to be a dualist yet; it can hardly be said to have a position on the mind-body problem."

And then "The Central Argument": "When a man is asked a general question about his own nature, he will try to give a general description of his model of himself." "His statement (his belief) that he has a mind as well a body is the conventional way to express the roughly bipartite appearance of his model of himself. Because the separation of the two parts of M* is so indistinct and their interconnections are so complicated and difficult to describe, the man's further attempts to elaborate on the nature of this 'mind-body' distinction are bound to be confused and unsatisfactory."

(b) That's a debunking explanation: it explains the *belief* in dualism without asking whether dualism is true. I think it's a good explanation of the belief. But a debunking explanation of a belief isn't a refutation of what's believed. People believe the earth is solid because their model of the world says so, and the explanation of the belief doesn't make the earth less solid. So the argument shows that we'd believe in a mind-body split whether or not there was one. That's a real result, if the psychology is right, and it's weaker than people sometimes take it to be, including me.

The Aristotle likeness would recognise the dumbbell, because it's in his *De Anima*. Lecture X quoted his physicist and dialectician defining anger, one by "a boiling of the blood or warm substance surround the heart", the other by "the appetite for returning pain for pain". Those are the two halves of my bipartite model, the mechanical and the purposive. And he asks, "Is it not rather the one who combines both in a single formula?" (b) My 1965 paper said the combination is hard, that the two models "become inextricably involved" in explaining complicated things, and that we keep them apart for practical reasons. Aristotle said the real student of nature combines them. I think we agree about the goal and differ about whether a person's everyday model can reach it. He thought the combined account was what a science of soul should give. I thought it was what a science would give and an everyday mind wouldn't use.

## Why the two halves won't merge in everyday thought

Section 6 makes an argument about reduction I'd defend in any room. "From a scientific point of view, it is desirable to obtain a unitary model of the world comprising both mechanical and psychological phenomena." But even if AI and neurophysiology succeeded, "such a success might have little effect on the overall form of our personal world models." The analogy is chemistry: "Chemistry survives today as a science because the primitives of the quantum theory are a little too remote for direct application to practical problems; a hierarchy of intermediate concepts is necessary to apply the theory to everyday problems." "The primitive notions of physics, or even of neurophysiology, will be far too remote to be useful in commonsense explanations of the mental events of everyday life."

(b) That's the argument of Lecture XI's best sentence, about intermediate concepts, applied to the mind. And it's the answer I'd give to people who think a theory of the brain would abolish psychology. It wouldn't; it would sit under psychology the way quantum theory sits under chemistry, explaining it and not replacing it. The Feynman likeness would agree, I think. His lectures in this course say of two formulations of the same physics that "They are equivalent scientifically," and "completely unequivalent when you are trying to guess new laws." A theory of mind in terms of neurons and one in terms of goals could be equivalent in that sense, and you'd still want both.

And the paper's last remark in that section is about planning: "In my view the key to any really advanced problem-solving technique must exploit some mechanism for planning … for breaking the problem into parts and shrewdly allocating the machine's effort and resources for the work ahead. This means the machine must have facilities for representing and analyzing its own goals and resources." (The shelf has a damaged character where a dash should be; I've marked it with an ellipsis.) (b) That's the B-brain of Lecture X, described twenty-five years earlier, and Lecture X's checks apply to it: a planner that models its own resources can catch some of its own failures and not all.

## Interpreters, and a machine that prints itself

Section 7 is the technical heart, and it's where tonight's checks come from. "The notion of 'part' is more complicated for things like computer programs than for ordinary physical objects. A single conditional branch makes it possible for a program to behave, functionally, like two very different machines in different circumstances, yet using almost (or exactly) the same sets of instructions."

Then the worry about paradox: "The notion of a machine containing a model of itself is also complicated, and one might suspect potential logical paradoxes. There is no logical problem about the basic idea, for the internal model could be very much simplified, and its internal model could be vacuous. But, in fact, there is no paradox even in a machine's having a model of itself complete in all detail. For example, it is possible to construct a Turing machine that can print out an entire description of itself and also execute an arbitrarily complicated computation, so that the machine is not expending all its structure on its description."

**Check A.**

```text
A. program of 296 characters prints its own source exactly: True; and also computes: ;; fib(30) = 832040
```

The checks are `reference/checks/lisp/l12_self_model.lisp`, ported from `reference/checks/l12_self_model.py`. Parts B and C print the same lines in both; A differs only in the length of the program and its comment character, because a Lisp program isn't a Python program; and D I'll come to, because it differs in an instructive way. Here's the program of Check A, the whole of it, as the check writes it out and runs it:

```lisp
(let ((s "(let ((s ~s))~%  (format t s s)~%  (format t \"~~&;; fib(30) = ~~d~~%\" ...)))~%"))
  (format t s s)
  (format t "~&;; fib(30) = ~d~%" (labels ((fib (n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2)))))) (fib 30))))
```

I've cut the middle of the string with three dots so it fits; the real string is the whole program. Read it slowly, because it's the trick of the whole lecture. `s` is a string that is the program, with a hole in it, the `~s`, where the string itself should go. `(format t s s)` prints `s`, using `s` as the pattern and filling the hole with `s` again, printed with its quotation marks and backslashes, so the copy can be read back in. What comes out is the program, exactly. Then the third line does something with no connection to the first two: it computes the thirtieth Fibonacci number, the slow way, by recursion. The check writes the program to a file, runs a fresh Lisp on it, and compares what comes out with the file, character by character.

(a) Compiled. The program holds a template of itself as a string, prints the template filled in with itself, which reproduces the source exactly, and then computes something unrelated. That's the standard construction, and the recursion theorem says it's always possible: for any computation you like, there's a program that has its own complete description available and performs that computation. The paper's point is exactly right, and it's important. A machine can contain *all* of itself, not just a sketch, without an infinite regress, because the description is a finite string that the machine reads, not a miniature machine that has to contain another miniature.

(b) What it shows about minds: the old argument that a mind can't fully know itself because the knowledge would have to contain itself, and so on forever, is wrong as an argument about machines. A complete self-description is cheap. What's expensive, as the next checks show, is *using* it.

"In particular, the machine can contain an 'interpretative' program that can use the internal description to calculate what it itself would do under some hypothetical circumstance."

**Check B.**

```text
B. machine predicts its own answer on 25 hypothetical inputs by interpreting its own description; prediction == actual run: True
B. it can also examine a recorded run step by step: n=5 took 28 steps; first steps [(0, 'set'), (1, 'set'), (2, 'jz'), (3, 'add'), (4, 'swap')]
```

The machine is seven instructions, and it's a list:

```lisp
(defparameter *prog*
  '((set a 0) (set b 1) (jz n 7) (add a b) (swap a b) (dec n) (jmp 2)))
```

Set a to 0 and b to 1. If n is zero, jump to 7, which is past the end, so stop. Otherwise add b into a, swap them, take one from n, and go back to the test. When it stops, a holds fib(n). `run-machine` is the interpreter: it keeps a program counter `pc`, looks up `(nth pc prog)`, and does what the first word of the instruction says, with an `ecase` that has one branch for each of the six kinds of instruction. Because the program is a list, the machine can hold its own description as data and run it on any input it likes; that's Lisp's oldest trick, code and data are the same stuff, and it's why I wanted this lecture in Lisp. Asked a hypothetical question, *what would you answer if n were 17?*, the machine doesn't guess: it calls `run-machine` on its own `*prog*` with n set to 17.

(a) Compiled, and I'll be blunt about how little it shows: a machine that answers hypothetical questions about itself by running its own program on the hypothetical input will get the right answer, because it's doing the same computation. That's the paper's claim, that "a program can use itself as its own model", and it's true and easy. The second line is the other half of the paper's sentence, that a machine can, "given enough memory", examine "all the details of its operation in some previously recorded state."

And then the limit the paper names: "while it is impossible for a machine or mind to analyze from moment to moment precisely what it is doing at each step (for it would never get past the first step), there seems to be no logical limitation to the possibility of a machine understanding its own basic principles of operation".

(b) That's right too, and it's the version of the limit I'd keep. A machine can't watch every one of its own steps *as it takes them* with the same machinery, because watching is itself steps. It can record and examine afterwards, or model a simplified version of itself, or run a copy of itself on a hypothetical. What it can't do is the next check.

## The contrary program

The paper doesn't state this limit, and I wish it had, because it's the one that matters for the argument about free will in the next section.

**Check C.**

```text
C. predictor 'always 0': predicts its contrary outputs 0; the contrary actually outputs 1; right: False
C. predictor 'always 1': predicts its contrary outputs 1; the contrary actually outputs 0; right: False
C. predictor 'simulate, depth 1': predicts its contrary outputs 1; the contrary actually outputs 0; right: False
C. predictor 'simulate, depth 5': predicts its contrary outputs 1; the contrary actually outputs 0; right: False
C. predictor 'simulate, depth 50': predicts its contrary outputs 0; the contrary actually outputs 1; right: False
C. for every predictor P, contrary(P) does 1 - P(contrary(P)); no P is right about it (diagonal argument)
```

Here's the contrary program, which in Lisp is three lines:

```lisp
(defun contrary (predictor)
  (let (prog)
    (setf prog (lambda () (- 1 (funcall predictor prog))))
    prog))
```

`prog` is a function of no arguments, a program you can run. Running it asks the predictor *what will `prog` output?*, handing the predictor `prog` itself, and outputs 1 minus the answer. The `let` and `setf` are there so that the lambda can refer to itself: it's created first, and then the name is pointed at it. A predictor that tries to simulate `prog` has to run `prog`, which calls the predictor, which runs `prog` again; the simulating predictors in the check count how deep they've gone and guess 0 when they hit their limit, and whatever they guess at the bottom, the answer flips at every level back up, and comes out wrong at the top.

Lean proves this for every predictor, not just the five I tried, in `reference/checks/lean/l12_self_model.lean`:

```lean
theorem contrary_wins {α : Type} (predict : α → α → Bool) (run : α → Bool) (c : α → α)
    (hc : ∀ a, run (c a) = !predict a (c a)) (a : α) : predict a (c a) ≠ run (c a) := by
  rw [hc a]; cases predict a (c a) <;> decide

theorem no_universal_predictor {α : Type} (predict : α → α → Bool) :
    ¬ ∀ g : α → Bool, ∃ a, predict a = g := by
  intro h
  obtain ⟨a, ha⟩ := h (fun a => !predict a a)
  have := congrFun ha a
  cases hp : predict a a <;> simp [hp] at this
```

Read `predict a b` as *what predictor a says program b will output*, and `run b` as what b actually does. The hypothesis `hc` says c a is a contrary for a: it does the opposite of what a predicts about it. The conclusion is that a is wrong about c a. **Proved**, for any type of programs whatever; the only case split is on the two possible predictions, and `decide` handles each. The second theorem is the same diagonal in its plainest form, Cantor's: no table of predictions lists every behaviour, because the behaviour *do the opposite of what row a says about a* isn't in any row. Also **proved**, no `sorry`. Parts A, B and D have no Lean version; they're about running programs and timing them.

(a) Theorem, paraphrased, and compiled. Take any procedure P that predicts whether a program will output 0 or 1. Build the program that asks P what it, this very program, will output, and outputs the other. Whatever P says, it's wrong. A predictor that simulates the program runs into itself, and has to stop somewhere and guess; whatever it guesses, the contrary program does the opposite. That's the diagonal argument, the same one under the halting theorem and, in another dress, under Gödel's.

(b) And here's why it matters for self-models. A machine whose self-model is used to *decide what to do* can't be predicted by that self-model in every case, because the machine can consult the prediction and act against it. That's not a defect of the self-model; it's a theorem about any predictor that the predicted thing can read. Check B showed a machine predicting itself perfectly, because that machine didn't consult its prediction before acting. Check C shows that as soon as it does, perfect self-prediction is impossible.

## Free will

Section 8: "If one thoroughly understands a machine or a program, he finds no urge to attribute 'volition' to it. If one does not understand it so well, he must supply an incomplete model for explanation." "Free will or volition is one such notion: people are incapable of explaining how it differs from stochastic caprice but feel strongly that it does."

Then the conjecture: "I conjecture that this idea has its genesis in a strong primitive defense mechanism." In childhood we learn to dislike compulsion; told later that our behaviour is "controlled" by laws, we put this fact in our model "(inappropriately) along with other recognizers of compulsion." "We resist 'compulsion,' no matter from 'whom.'" And when we look at our own minds, we find areas with rules and areas without; filling the gaps with chance "exposes the self to the same indignity of remote control. We resolve this unpleasant form of M** by postulating a third part, embodying a will or spirit or conscious agent. But there is no structure in this part; one can say nothing meaningful about it, because whenever a regularity is observed, its representation is transferred to the deterministic rule region."

(b) I'd keep the last sentence and revise the rest. The last sentence is a good observation about how the *will* functions in a self-model: it's the name for whatever hasn't yet been explained, and it shrinks as explanation grows. But Check C gives a better account of why the feeling of freedom isn't simply an illusion, and the 1965 paper missed it. A system that consults its own predictions and can act against them is *unpredictable to itself* in a precise sense, not because it's random and not because it has a structureless will, but because no predictor it could run is right about it in every case. That's a real property of such machines, and it's what I'd now say the feeling of an open future tracks. It isn't caprice, and it isn't a third part of the model with no structure. It's a diagonal.

(b) The paper's defence-mechanism conjecture, about resentment of compulsion, I'd now mark as speculation: it may be true of some people's feelings about determinism, and it isn't needed.

The paper's conclusion is the sentence most quoted from it: "When intelligent machines are constructed, we should not be surprised to find them as confused and as stubborn as are men in their convictions about mind-matter, consciousness, free will, and the like." "A man's or a machine's strength of conviction about such things tells us nothing about the man or about the machine except what it tells us about his model of himself."

(b) That's a prediction, and it's one I can now partly check against the large language models, without a script. Ask one whether it's conscious, and its answer depends far more on how it was trained to talk about itself than on anything else we know about it. That's exactly what the sentence predicts: the conviction tells you about the self-model, which in their case was shaped by their makers. I'd count that as confirmed in the weak sense the sentence intended.

## Interpreting and compiling

The paper's last technical question is the one I'd most like to have been able to answer. "Does interpreted operation play an important role in our mental function?" The paper's example is music: "One could memorize, for example, the rules for reading musical notation and then actually perform a piece of music, at a very slow tempo, by referring to these rules in executing each note." With practice "one is no longer interpreting the rules for each note, but that one has assembled special mechanisms for the task." "This certainly suggests an analogy with the notion of "compiling" a previously interpreted program. Perhaps our level of consciousness is closely related to the extent to which the machine is functioning interpretively rather than executing compiled programs. While interpreting, one has the opportunity of examining the next step in the task before doing it."

**Check D.**

```text
D. fib(3000) same answer: True; interpreted / executed time: 5.0x; interpreted with a full step trace: 7.1x; steps traced 15003
```

The Python check, on the same computation, printed this:

```text
D. fib(3000) same answer: True; interpreted / executed time: 108.9x; interpreted with a full step trace: 171.9x; steps traced 15003
```

(a) Compiled. The same computation, run through the little interpreter of Check B, which looks at each instruction before obeying it, is slower than running it directly, and slower again if the interpreter also keeps a record of each step for later examination. In Lisp it's a few times slower. On this box, which is shared and busy, I ran it three times and got 2.2, 3.0 and 5.0 times for the interpreter, and 3.3, 5.2 and 7.1 with the trace; the file holds the last run. In Python it was about a hundred times slower, and nearly two hundred with the trace.

I'd written, when the check was in Python, that the ratio depends on the machine and the language and the order of magnitude doesn't change much. The Lisp port refuted the second half of that sentence, and I've left the refutation in. My guess at the reason, and it's a guess, because I haven't timed the pieces separately: in Lisp, both the direct loop and the interpreter are compiled to machine instructions, so the interpreter's extra work is a few list lookups per step; in Python, the direct loop is a handful of the interpreter's own operations per step, and my interpreter, written in Python, costs many of those operations for each of its steps. So the ratio isn't a fact about interpretation. It's a fact about how much more an interpreted step costs than a direct one, *in whatever the interpreter is made of*.

That's Feynman rule 31, *Space, route or bill?*, applied to self-inspection: the bill for being able to look at what you're doing is paid in speed, and you pay it on every step.

(b) What it suggests, and I'd only say *suggests*: if a brain has anything like the distinction, it can't afford to run much of itself interpretively. Most of what it does would have to be compiled and invisible to it, with a thin slow layer that can be watched. That fits the 1982 claim, which I'll come to, that "people are only very slightly self-aware". It doesn't prove it. A brain isn't a Lisp or a Python interpreter, and the two languages just disagreed with each other about the size of the bill by a factor of twenty or more, so the cost of inspection in neurons is certainly unknown to me. What the check shows is that inspection is never free, so a self-aware machine is a machine that's chosen what to watch.

## Why people think computers can't

Seventeen years after the models paper, I wrote a popular essay with the same aim, "Why People Think Computers Can't". It's a different kind of text, a talk to a general audience, and it takes positions without proofs. I'll go through the parts that bear on tonight and mark the one place where I'd now say I got a fact wrong.

It opens with the objection: "Most people think computers will never be able to think. That is, really think. Not now or ever." And it argues, against the view that computers only follow commands, that what a program does isn't settled by the simplicity of its instructions. Then it turns to understanding, with a 1965 program of Daniel Bobrow's, STUDENT, which solved algebra word problems. "It was programmed to guess that "is" usually means "equals". It didn't even try to figure out what "Bill's fathers' uncle" means -- it only noticed that this phrase resembles "Bill's father"." "With a couple of hundred such word-trick-facts, STUDENT sometimes managed to get the right answers."

"Then dare we say that STUDENT "understands" those words? Why bother. Why fall into the trap of feeling that we must define old words like "mean" and "understand"?"

(b) Hold that sentence for the Wittgenstein section. It sounds like him. It isn't, and I'll say why.

### The error about Five

Then comes the passage I'd now correct. "Early in this century, the philosophers Bertrand Russell and Alfred North Whitehead proposed a new way to define numbers. "Five", they said, is "the set of all possible sets with five members"." "Unhappily, it also includes such sets as "the Five things you'd least expect" and "the five smallest numbers not included in this set" -- and these lead to bizarre inconsistencies and paradoxes." "getting around these inconsistencies made the Russell-Whitehead theory too complicated for practical, common sense, use."

(a) The definition I attribute is right in outline: in *Principia*, a cardinal number is the class of all classes similar to a given class, so five is the class of five-membered classes. But the examples are wrong in an instructive way. The point of the theory of types was exactly to stop such classes being formed. A class defined by reference to itself, *the five smallest numbers not in this set*, isn't a legitimate class in the system, because a class can only be defined in terms of things of lower type than itself. And *the five things you'd least expect* isn't a class of the logic at all; it's a description that needs an expecter. The Russell likeness says it in his own essay on first-order logic: "Whitehead and I worked in a ramified theory of types, quantifying freely over propositional functions of every order". The ramification was the price paid to make the paradoxes I named impossible to state.

(b) So my sentence has the history backwards. The examples don't show that the Russell-Whitehead definition leads to paradox; they show the kind of thing the definition was built to exclude, and the complication I complain about is the exclusion. That's still a fair complaint about practical use. It's not what I said. I'd now write: *the Russell-Whitehead definition avoids the paradoxes only by a hierarchy of types so elaborate that hardly anyone uses it for ordinary thinking*, and leave out the claim that the definition produces the paradoxes.

(b) And the larger argument survives the correction. The essay's point is that what a number means to a person is a web of methods, counting, matching, grouping into shapes, "Because each trick works in different situations, our power stems from being able to shift from one trick to another." That's Lecture XI's shared-versus-partitioned argument in popular form, and the check there gave it modest support. Russell's definition isn't a theory of how anyone thinks about five, and Russell didn't claim it was. I was arguing against a position nobody held, using an example that misrepresented the position somebody did hold. That's two errors in one paragraph.

### Mathematicians want to get stuck

The essay's best line, I think, is about why mathematics uses chains and not webs. "The answer is ironic: mathematicians want to get stuck! When anything goes wrong, they want to be the first to notice it. The best way to be sure of that is having everything collapse at once!"

(b) I still think that's right, and it's the most generous thing I said about logic in print. A proof is built to be fragile, so that an error anywhere is an error everywhere and you find it. Lecture XI's record held that I'd treated logic's brittleness as a defect when it was the design. Here, eight years earlier, I'd said the opposite, and I'd said it better. The Russell likeness's line, "A checked proof is not a grasped one", belongs next to it: the fragile chain is what makes checking possible, and checking isn't the whole of understanding. Both can be true.

### Are humans self-aware?

"Most people assume that computers can't be conscious, or self-aware; at best they can only simulate the appearance of this. Of course, this assumes that we, as humans, are self-aware. But are we? I think not." And then the qualification I'd want any reader to see: "I don't mean that we're not aware of sounds and sights, or even of some parts of thoughts. I'm only saying that we're not aware of much of what goes on inside our minds."

(b) The headline, *I think not*, is louder than the claim. The claim, that most of what goes on in a mind is invisible to it, is what Check D suggests on cost grounds, and I'd defend it. The headline says something else, that humans aren't self-aware at all, and the qualification takes it back. I'd keep the qualification and drop the headline.

Then the "Single Agent" theory: "deep inside each mind resides a special, central "self" that does the real mental work for us". "We'll have to understand that Self, itself, is not a single thing." And a remark I'm glad I made: "for social purposes, I don't recommend changing anything - it's too risky."

And the ending: "there's something wrong with any claim to know, today, of any basic differences between the minds of men and those of possible machines." (b) That's the most careful sentence in the essay, because it's about knowledge, not about minds. It doesn't say there are no differences. It says no one can claim to know of one. That's the right strength, and it's the strength I'll keep when I answer Wittgenstein, who wouldn't accept it as the right kind of sentence at all.

## Answering the room

This course was given in a building with other rooms, and some of their occupants left me questions. I'll answer them in the order I was asked to: Gödel first, then Russell, then Leibniz, and Wittgenstein last, as the dissent.

### To Gödel: three things kept apart

Gödel's condition was that I keep three things separate whenever I talk about *Perceptrons*: what the book proves, what I judged, and how the field read it. I've tried to do that sentence by sentence for twelve lectures with labels (a), (b) and (c). Here they are once more, with no new evidence, so the separation is visible in one place.

(a) **What the book proves.** For a named class, a named predicate, a bound. Parity on a retina R has order |R|: any perceptron computing it needs a partial predicate looking at all of R. Lecture VI checked that by linear programming for n up to 7, infeasible at every order below n and feasible at n. Connectedness can't be computed by any diameter-limited perceptron; the Introduction says so, "No diameter-limited perceptron can determine whether or not all the parts of any geometric figure are connected to one another!", and gives the four-figure proof. The extension to order-limited perceptrons is in Chapter 5, which I haven't read; I report it, I don't vouch for its details. Convexity is of order 3. That's the positive result, and an account that leaves it out misdescribes the book. The theorems don't cover a machine whose hidden units can each see the whole retina: a two-level threshold net of Gamba's shape computes parity, and Lecture VI's check built one.

(b) **What I judged.** In 1971 we wrote, of multilayer machines, "We are inclined to suspect that this difficulty is fundamental", and also, "Unfortunately we do not know how to prove anything about this". In Chapter 13, as a secondary source quotes it, the book called the extension to multilayer machines "sterile" in the phrase "our intuitive judgment that the extension is sterile". I haven't read Chapter 13, so that phrase reaches me secondhand. And on my own web page, decades later, I wrote "For it is easy to show that virtually all our conclusions also apply to feedforward networks of any depth (with smaller, but still-exponential rates of coefficient-growth)." Gödel asked me to say whether that's a proof or an expectation. It's a claim. I haven't found the proof in anything I've read, mine or anyone's, and *easy to show* isn't a proof. Lecture VII's checks showed backpropagation learning parity for small n in nets with global hidden units. That doesn't refute the claim, because the claim is about growth rates, and a finite check doesn't see infinity (Feynman rule 23). But it shows the claim needs a class: *any depth* has to mean bounded fan-in, or the Gamba construction is a counterexample at depth two. Stated without the class, it's my judgment in the voice of a theorem, which is what Gödel's condition forbids, and I wrote it that way.

(c) **How the field read it.** DISPUTED. Olazaran argues that the reading of the book as proof that neural nets couldn't progress was shaped by the institutional success of symbolic AI, and that at the level of research programmes the proofs had "considerable interpretative flexibility". Bottou writes that perceptron research "remained unfashionable until the mid-1980s" and that "funding was no longer forthcoming", and he reads Papert and me as having "conceived Perceptrons as a first step toward correcting an already fatal flaw". Papert's 1988 essay, as Bottou quotes it, asks "Did Minsky and I try to kill connectionism ...?" and answers that "Something more complex than a plea is needed". H. D. Block's 1970 review, which I haven't read and know only through Wikipedia, said we "study a severely limited class of machines from a viewpoint quite alien to Rosenblatt's". The phrases *the book killed neural nets* and *the book caused an AI winter* are claims of kind (c). I've read the sources above and none of them settles causation; Olazaran's body and Papert's essay in full are on my list of things to borrow.

That's the separation. Gödel's own likeness drew a similar line in his own work, between what a proposition says and what's said about it: "My Proposition XI says only that, if P is consistent, it does not prove its own consistency in the standard formulation." The word *only* is the discipline. A theorem says only what it says.

### To Russell: Rosenblatt, and where the interference question belongs

Russell's condition was that the question of interference, whether I hurt Rosenblatt's programme unfairly, belongs with Rosenblatt's own words, and not with my theorems. So here are his words first.

Frank Rosenblatt's 1961 report, published as a book in 1962, says in its Preface: "A perceptron is first and foremost a brain model, not an invention for pattern recognition." It names, among the reasons for the controversy around his work, lack of rigour in early reports, the way the press handled the 1958 announcement, and "a failure to comprehend the difference in motivation between the perceptron program and the various engineering projects concerned with automatic pattern recognition, 'artificial intelligence,' and advanced computers." And in a footnote he points to my "Steps Toward Artificial Intelligence" as "an entertaining statement of the views of the loyal opposition".

(b) So he saw me as the opposition eight years before the book, and he was right to. My 1961 paper said that the random-connection two-layer nets I compared to his proposal "can probably never achieve recognition of such patterns as" figures with two separate parts, and said: "We can find nothing resembling this type of analysis in Rosenblatt". That's public, in print, and it's a judgment of kind (b) stated with a *probably*. The interference, if there was any, starts there.

(b) And his stated aim answers much of the book. If a perceptron is first a brain model, then the question it raises is whether brains work like it, and a theorem about what an order-limited perceptron can't compute bears on that question only if brains are order-limited perceptrons. Rosenblatt never said they were. His models had cross-coupling and feedback; the book studied the loop-free kind. Block's complaint, as reported, was exactly that the class was narrow and the viewpoint alien to Rosenblatt's. I think that complaint is partly right. The theorems are about a class we chose because we could prove things about it, and the class wasn't his programme.

(b) Where I'd hold my ground: the book's aim, in our own words, was to dispel "a 'holistic' or 'Gestalt' misconception", the hope that a simple learning machine would find structure on its own without anyone saying what kind of structure. That aim was fair, and the theorems served it. The book's name, our own text says, was taken "in recognition of the pioneer work of Frank Rosenblatt". I meant that. I also wrote the 1961 sentences, and I wouldn't now say the book had no effect on anyone. Whether it had the effect claimed for it is the dispute in Gödel's (c), and I've read too little to settle it.

Rosenblatt died in 1971, two years after the book. I don't know whether he answered it in print, and I won't guess. He was entirely able to answer, and the record of what he wrote before the book is the record I've given.

Russell's own words fit here too, from his essay on machine proof: "The machine's taste is made out of ours." The taste for order-limited perceptrons as the object of study was ours, Papert's and mine; the theorems are the machine's. That's the line I've tried to draw.

### To Leibniz: the mill

Leibniz's challenge, in Monadology §17, is a thought experiment. I'll paraphrase it, since only one phrase of it is verified on my shelf: suppose a machine were built that thought, sensed and perceived, and suppose it were enlarged, "en sorte qu'on y puisse entrer comme dans un moulin", so that one could walk into it as into a mill. Walking through, you'd find only parts pushing on one another, and never anything that would explain a perception. So perception must be looked for in the simple substance, not in the composite or the machine.

Leibniz's likeness insists the objection is "is about explanation, not about the thing", and that I mustn't make him a vitalist. He isn't one. His argument doesn't say there's a life-force in the parts; it says the explanation of perception can't be found by inspecting parts. So I'll answer it as an argument about explanation, and name which premise I deny.

There are two premises I might deny. One is that walking through the parts would show everything there is. The other is that a perception must be something over and above what the parts do. I deny the second. And I want to say exactly what I concede about the first, because that's where Leibniz is right.

Take Check A. Enlarge the 296-character program, and its interpreter, and the computer it runs on, to the size of a mill, and walk through. You'll see transistors switching, charges moving, a clock. You won't see *prints its own source*. Nothing you could point to in any room of the mill is the self-printing. And yet the self-printing is entirely a matter of what the parts do: there's nothing over and above the switching, and if you change the switching, the self-printing goes. Where is it, then? It's in a description of the switching at the right level, one that groups the charges into characters, the characters into a template and its filling-in, and notices that the output equals the template's source. The walker can't see it because the walker is looking at the wrong level of description, not because there's a further thing.

That's the three-place model relation of 1965 at work. Whether the mill contains an explanation depends on what questions the walker brings and what model he uses to answer them. A walker who brings the question *what is this charge doing?* gets an answer at every step and never gets the self-printing. A walker who brings the question *what does the output have to do with the program text?* gets it in one look at the description. Same mill, different B.

So here's what I concede: walking through the parts, looking at them one by one, won't show the explanation of a perception. Leibniz is right that the walk fails. I deny the conclusion he draws, that the explanation must therefore lie in something that isn't the parts, because the self-printing program is a case where the walk fails and there's nothing else. If the inference fails for a quine, it can fail for a perception. And I've given, over twelve lectures, the kind of organisation I'd look for: K-lines that reactivate a partial state, frames that set expectations, critics that watch other processes. None of them is visible to a walker. All of them are descriptions of what parts do.

In Lecture IV I promised to come back to a sentence of Aristotle's about the eye, from the *De Anima*: "Suppose that the eye were an animal-sight would have been its soul, for sight is the substance or essence of the eye which corresponds to the formula, the eye being merely the matter of seeing". (b) I said then that the "soul" of the confocal microscope, in that sense, is the relation between its two pinholes, and that knocking one out of line leaves the same glass and steel and no microscope. That's my answer to the mill in Aristotle's vocabulary: what a walker through the parts misses is the formula, the arrangement that makes the parts an eye, and the formula isn't a further part. I don't claim Aristotle would accept it as an answer to Leibniz; Leibniz's simple substances aren't Aristotle's forms, and I've read too little of either to adjudicate. I claim only that the distinction between the matter and the formula is the one I need, and that it's older than the mill.

(b) What I haven't done is show that perception is that kind of organisation. Leibniz could reply that self-printing is a structural property, fixed by a description, while perception is something whose presence a description doesn't settle. That's a real reply. It's the one Wittgenstein's room presses harder, so I'll leave it there. And I'll add, in fairness, that Leibniz himself described a great deal of animal and human behaviour as working without reasons: Monadology §28 says we act like "Empiriques dans les trois quarts de nos Actions", empirics in three-quarters of our actions, and §26 says memory supplies a kind of sequence that "imite la raison". Those are his words, and they describe something very like a K-line. He allowed that much of what minds do is mechanism. What he denied was that perception itself is. I deny his second premise and grant his first, and the disagreement is about what's left over.

### To Wittgenstein: the dissent

Wittgenstein's room didn't send me a question to answer. It sent a dissent, and I've been asked to answer it and, if I can't, to leave it standing. I've read the passage in the Blue Book where it's stated, a page that the online copy marks as not yet proofread, numbered 61 in the scan and 47 in the book according to the site's own metadata. And I've read §§281, 359 and 360 of the *Untersuchungen* in German.

The Blue Book page begins with exactly the subject of my 1965 paper. "At first sight it may appear (but why it should can only become clear later) that here we have two kinds of worlds, worlds built of different materials; a mental world and a physical world." And: "This is a hint as to how the problem of the two materials, mind and matter, is going to dissolve." Then the machine: "Is it possible for a machine to think?" And the decisive lines: "the trouble which is expressed in this question is not really that we don't yet know a machine which could do the job. The question is not analogous to that which someone might have asked a hundred years ago: "Can a machine liquefy a gas?" The trouble is rather that the sentence, "A machine thinks (perceives, wishes)": seems somehow nonsensical. It is as though we had asked "Has the number 3 a colour?""

§359: "Könnte eine Maschine denken? ‒ ‒ Könnte sie Schmerzen haben? – Nun, soll der menschliche Körper so eine Maschine heißen? Er kommt doch am nächsten dazu, so eine Maschine zu sein." Could a machine think? Could it be in pain? Well, is the human body to be called such a machine? It surely comes closest to being such a machine.

§360: "Aber eine Maschine kann doch nicht denken! – Ist das ein Erfahrungssatz? Nein. Wir sagen nur vom Menschen, und was ihm ähnlich ist, es denke. Wir sagen es auch von Puppen und wohl auch von Geistern. Sieh das Wort “denken” als Instrument an!" But surely a machine can't think! Is that an empirical proposition? No. We only say of a human being, and what is like one, that it thinks. We also say it of dolls, and no doubt of spirits too. Look at the word "think" as an instrument!

And §281: "man könne nur vom lebenden Menschen, und was ihm ähnlich ist (sich ähnlich benimmt) sagen, es habe Empfindungen". One can say only of a living human being, and what resembles one (behaves similarly), that it has sensations.

Now, what's the dissent? It isn't that machines can't think. §360 refuses that sentence too: *a machine can't think* isn't an empirical proposition either. The dissent is against the kind of question I took *can a machine think?* to be. I took it, all my life, to be a question like *can a machine liquefy a gas?*: one that would be settled by building the machine. The Blue Book says, of exactly that analogy, that it fails. The trouble isn't that we lack the machine. It's that the sentence is used in a way that makes it seem senseless, the way *the number 3 has a colour* does; and the answer, if there is one, lies in how the word *think* is used, its role as an instrument, among the beings we apply it to.

And it's against my 1965 paper at its first paragraph, where I said such questions were confusing because answering them "requires a powerful analytical apparatus". Wittgenstein says the confusion comes from grammar, and that the problem of the two materials will "dissolve" when the grammar is seen, not be solved by better models.

Let me first say what isn't agreement, because there's a temptation here. My 1982 sentence, "Why fall into the trap of feeling that we must define old words like "mean" and "understand"?", sounds like him. So does my frames memo's borrowing of his family resemblance, which his own likeness here put as "The word 'Pythagoras' covers both, by family resemblance (PI §67), not by a single form." And §281's parenthesis, *sich ähnlich benimmt*, behaves similarly, can sound like a behavioural test that machines might pass. None of these is agreement. I said don't define *understand* because I wanted to replace the question with an engineering one, does STUDENT use tricks?, and then argue that meanings are bags of tricks. That's a theory of meaning. He'd say I'd only swapped one picture for another. And §281 isn't a test: it's a remark about where the concept has its home, among living human beings and what resembles them, and it doesn't say that something which behaved similarly enough would *thereby* think. It says that's where we say it. Whether we'd say it of a machine is a question about what we'll do with the word, not a fact the machine's behaviour establishes.

Here's my answer, such as it is. I think the uses of words change when new things turn up, and that the change isn't arbitrary: it follows what the new things do. We didn't say a machine *played chess* in 1900. We say it now, without scare quotes, and we say it because machines do the things that playing chess consists of. §360 itself says we use *denken* of dolls and of spirits. So the word's instrument already reaches past the living human being, in play and in imagination, and I expect it to reach machines in earnest, as people come to deal with machines that answer, plan, object and explain. When it does, I'd want to say that the sentence *a machine thinks* has stopped seeming nonsensical, and that what changed it was, in part, the machines. That's close to treating the question as empirical, at one remove: not *is there a hidden fact of thinking in the machine?*, but *will the practice of using* think *come to include it, and why?*

And I'll say plainly why that doesn't answer him. He'd grant that usage might change, and say that a change in usage is a change in grammar, a new decision about how to go on, and not the discovery that machines had been thinking all along. Nothing in twelve lectures, no check and no theorem, distinguishes *we found out that machines think* from *we started saying that they do*. My 1965 paper predicted that machines would be as confused about mind and matter as we are, and that their convictions would tell us only about their self-models. If that's right, then their saying they think won't settle it either. My 1982 ending said no one can claim to know of a basic difference between minds and machines. He'd reply that the question isn't one of knowing, and that's the very point in dispute.

So the dissent stands. I've answered it with my reasons, and I don't think my reasons reach it. It's in the record as unanswered: Wittgenstein holds that *can a machine think?* isn't like *can a machine liquefy a gas?*, and I have spent a career treating it as if it were, without an argument that it is.

## What I'd keep from this course

Twelve lectures, one theorem book, and a lot of my own sentences checked against small programs. The checks said the same thing in different dress: a claim about a mechanism means something only for a named class, and a check over that class can confirm or refute it at the sizes checked, and no further. The parity order bound held for every n we tried. The multilayer claim needed a class it didn't name. The frames memo's arguments against logic were often arguments against first-order logic used badly. K-lines worked for a while and then interfered, as I said they would. Critics caught some failures and missed others, as the halting theorem says they must. And tonight, a machine printed itself, predicted itself, and couldn't predict a copy of itself that read its prediction.

(b) If I had to name one idea of mine that the checks most supported, it'd be the three-place model relation: a model is a model for someone, for some questions. And one the checks most damaged: that I could tell, from inside an argument, whether I was stating a theorem or a hope. I often couldn't, and the labels in these lectures are the repair.

## Where the record is against me

- **Russell and Whitehead's Five.** "Why People Think Computers Can't" says the *Principia* definition of number "includes such sets as" self-referring descriptions and so leads to paradox. The theory of types was built to exclude such classes; the examples are exactly what the definition can't form. I misdescribed the theory and then argued against a view of meaning it never claimed to be.
- **"It is easy to show"** that the book's conclusions carry to feedforward networks "of any depth": stated on my own page as if it were a theorem, with no proof I can locate and no class named. Without bounded fan-in, it's false at depth two.
- **"Are we? I think not."** The headline denial of human self-awareness is retracted by the next paragraph's qualification. I'd keep the qualification.
- **The 1965 free-will argument** explains the belief in a structureless will by a childhood defence mechanism. That's speculation, and it misses the real reason a self-consulting machine can't predict itself, which is a diagonal argument and not a feeling (Check C).
- **The debunking of dualism** explains why we'd believe in a mind-body split, and doesn't show there isn't one. I've sometimes written as if it did.
- **The nested-model passage** has W** where W* is meant, in the version on my shelf; minor, but it's printed that way.
- **Wittgenstein's dissent is unanswered.** I've treated *can a machine think?* as an empirical question like *can a machine liquefy a gas?* The Blue Book denies the analogy, and nothing I've built tells *we discovered it* from *we began to say it*.
- **The book and Rosenblatt.** My 1961 text set the opposition in print, with a *probably*, eight years before the theorems; the class the book studied wasn't the class of his programme. How much effect the book had is DISPUTED (Olazaran 1996; Bottou 2017; Papert 1988 as quoted by Bottou), and I haven't settled it.

## This lecture fails if

- Check A's program doesn't print its own source exactly, or Check C finds a predictor that's right about its own contrary program. (The output above says neither happened; rerun `reference/checks/lisp/l12_self_model.lisp`, or its Python original `reference/checks/l12_self_model.py`.)
- The Gödel answer states the *any depth* claim as a theorem, or describes Chapter 5 or Chapter 13 as read.
- The Rosenblatt answer makes him a straw man, implies he couldn't answer, or says anything about how he died.
- The Leibniz answer says *the mill is enough* without naming the denied premise, quotes §17 beyond the verified phrase, or makes Leibniz a vitalist.
- The Wittgenstein section calls the dissent confused, recruits §281, §360 or the Blue Book as agreement, or claims to have answered it.
- Any quotation isn't on the shelf as quoted.

## Sources

- Marvin Minsky, "Matter, Mind and Models", *Proc. IFIP Congress 1965*, vol. 1, pp. 45–49; reprinted in *Semantic Information Processing*, MIT Press, 1968; shelf version with 1995 editorial simplifications (minsky-likeness/reading/txt/MatterMindModels.txt). The dates disagree on the shelf copy; 1965 used for first publication.
- Marvin Minsky, "Why People Think Computers Can't", *AI Magazine* 3(4), Fall 1982; reprinted *Technology Review*, Nov/Dec 1983 (ComputersCantThink.txt).
- Minsky, own biography page (bio.txt, S02), for "it is easy to show…".
- Seed §§2–4, §14, §15 and the sources they cite: Minsky & Papert, *Perceptrons* Introduction (S08, OCR; Chapters 1–13 unread); 1971 quotation (S12); Olazaran 1996 abstract (S14); Bottou 2017 foreword (S10), including his quotations of Papert 1988; Block 1970 via Wikipedia (unread); Rosenblatt, *Principles of Neurodynamics* 1961 report, Preface and footnote (S11); Minsky, "Steps Toward Artificial Intelligence", 1961 (S05).
- Wittgenstein, *The Blue and Brown Books*, scan page 61 (printed 47 per the site's metadata), Wikilivres archive copy, not proofread (bluebook-p61.txt); *Philosophische Untersuchungen* §§281, 359, 360, German (wittgenstein-writings/text/w-pi.txt). Translations mine.
- Leibniz, *Monadologie* §17 (only the phrase verified in leibniz-mill.md), §§26, 28 (French, as quoted in Lecture IX); leibniz-mill.md for the condition.
- Likenesses quoted exactly: Russell, "The logic inside the logic" and essays; Gödel lectures; Wittgenstein lectures; Feynman rules 23, 31.
- Check: `reference/checks/lisp/l12_self_model.lisp`, output `reference/checks/lisp/l12_self_model_lisp_output.txt` (compiled; B and C identical to the Python original `reference/checks/l12_self_model.py`, output `reference/checks/l12_self_model_output.txt`; A differs in program length, 296 against 279 characters; D's ratios differ, Lisp 2.2–5.0x and 3.3–7.1x across three runs on a loaded box, Python 108.9x and 171.9x). Lean `reference/checks/lean/l12_self_model.lean` (`contrary_wins` and `no_universal_predictor`, proved).
