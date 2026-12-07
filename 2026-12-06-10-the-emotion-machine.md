# Lecture X. The Emotion Machine

*Emotions as ways of using resources, the Critic-Selector model, and the B-brain that watches an A-brain: what a monitor can and can't know about the machine it watches, checked on loops, counters, a maze and a root finder.*

**A note on the text.** *The Emotion Machine* was published in 2006, and the published book is one of the things I haven't read on this shelf; the lending copy needs a browser. What I have are the draft chapters from my website mirror, the Introduction and Chapters 1 through 9. They differ from the book in places I can't list. Everything I quote below is from the drafts, and the drafts run some words together, *withred paint* and the like; I've left them as they are.

**What this lecture establishes.** Most of the book is a model of mind, not a theorem, and I'll label it (b). But one piece of it is a claim about monitoring, and that piece does have theorems behind it, so it goes first.

*Claim 1, a B-brain that watches a finite A-brain can always catch a loop.* Class: deterministic A-brains with finitely many states, here random maps on 10 to 5,000 states. Predicate: *B detects that A has entered a cycle.* Bound: Brent's method stores two states and detects every cycle; in 2,000 random A-brains it caught all 2,000, never later than 2.92 times the loop's start plus its length. (a) Compiled for the measurement; that cycle detection always succeeds on finite deterministic systems is a theorem, and an easy one.

*Claim 2, no B-brain can tell, for every A-brain, whether A will ever finish.* Class: two-counter machines, which Lecture V showed are universal. Predicate: *will A halt?* Bound: no program decides it for all of them; that's the halting theorem, paraphrased, through the universality result I gave in Lecture V. Measurement: a B-brain that says *stuck* after 200 steps is never wrong on 3,000 random seven-instruction programs started at zero; given random inputs up to 300, it flags 1,273 runs as stuck, and 79 of those finish later, the last at step 860. (a) Theorem paraphrased; measurement compiled.

*Claim 3, a Critic is only as good as its representation of progress.* The draft's own example: a B-brain that complains you've moved your legs the same way a dozen times will stop you in the middle of the road. Measurement: a repetition critic fires on crossing the road and on searching the same shelf; a progress critic fires only on the shelf and on pacing. But in a maze where the right path first moves away from the goal, a progress critic that uses straight-line distance fires at move 6 of a 20-move shortest path; using true path distance it never fires. (a) Compiled.

*Claim 4, switching ways to think pays, a little, and costs, a little.* Class: 1,500 root-finding problems, a third smooth, a third flat, a third with a kink at the root. Measurement: Newton's method alone solves 574; bisection solves all 1,500 at 35 evaluations on average; a selector that tries Newton and switches to bisection when the residual stops shrinking solves all 1,500 at 30 evaluations. On smooth problems the selector needs 14 evaluations to bisection's 32; on flat ones it needs 31 to bisection's 28. (a) Compiled.

(b) The rest, emotions as resource selections, the six levels, the self, is a design for a mind, and I'll present it as one, with its places of contact with these checks marked.

## Why I wrote it

The Introduction opens with a line from Nora Joyce to her husband: "Why don't you write books people can read?" I took it as a warning, and the book is written in short sections, with imaginary interlocutors, a Citizen, a Student, a Critic, who interrupt.

The aim is stated as a reversal of physics. Physics explains the familiar by a few laws: "Newton, Maxwell, Einstein, andSchrödinger" (run together in the draft). "So naturally, psychologists triedto imitate physicists—by searching for compact sets of laws to explain whathappens inside our brains." The book argues that "this quest will fail because nosimple such set of laws exists", because the brain has hundreds of parts, each built from inherited genes, so that each part works in a way that depends "ona somewhat different set of laws". So: "instead of searching for simple explanations, weneed to find more complicated ways to explain our most familiar mentalevents."

(b) I'd put this as an engineer's attitude rather than a theory. When a system was built by accretion, the right explanation of what it does is an inventory of its parts and their interactions, not a law. The Feynman likeness would object, and I'll come to his objection. But I want to note that this is exactly the opposite of what Lecture VI did. There, I gave you theorems about a class of machines, with a single predicate and a bound. Here I'm saying that the mind isn't a class of that kind, and that the theorem-shaped explanation is the wrong shape. Both can be right, about different things. A theorem tells you what no machine of a kind can do. An inventory tells you what one machine does.

## Emotions as resource selections

The book's central proposal is simple to state. A brain contains many parts called resources, and "the state called 'Anger'" appears "to arouse resources that make us react with unusual speed and strength—whilesuppressing resources that we otherwise use to plan and act more" prudently. "Fear" engages resources "in ways that causeyou to retreat."

And then the general form, which the Introduction gives twice, once for emotions and once for thinking:

"Each of our major 'emotional states' resultsfrom turning certain resources on while turning certain others off—and thuschanging some ways that our brains behave."

"Each of our major Ways to Think results fromturning certain resources on while turning certain others off—and thus changingsome ways that our brains behave."

The Citizen objects: "It seems strange that you've given thesame description both for emotions and for regular thinking." The answer: the traditional view adds emotions to thought as colour to a drawing, but "this book will argue, instead, that many of our emotional states result whencertain particular Ways to Think start to" suppress some resources. Infatuation, for instance, is portrayed as a condition "in which we suppress some resources thatwe might otherwise use to recognize faults in somebody else."

(b) What I like about this, still: it makes emotion a *control* phenomenon rather than a *content* phenomenon. An emotion isn't a feeling added to a thought. It's a change in which parts of the machine are allowed to run. That puts emotions in the same category as a debugger's breakpoints, a scheduler's priorities, or an operating system's modes, and it makes a prediction you can check in people: an emotional state should be detectable by what it *prevents*. Angry people should be worse at planning, not just hotter; infatuated people should be worse at finding faults, not just warmer. I believe there's evidence of that kind, but I can't cite it from my shelf.

(b) What I'd now say against it. *Turning resources on and off* is so general that it fits anything. Any change in any machine can be described as some parts becoming more active and others less. To be a theory, the account needs a list of the resources and a rule for which emotion switches which, and the drafts give examples, not lists. That's the frames Apology again: the property described, the process left out.

The Aristotle likeness has a passage on anger that I'd put next to mine, because it's the oldest version of the same argument. In *De Anima*, Book I, in the translation on the shelf, he says that a physicist and a dialectician would define anger differently: "the latter would define e.g. anger as the appetite for returning pain for pain, or something like that, while the former would define it as a boiling of the blood or warm substance surround the heart." (The translation has *surround*.) And he asks which of them is the real student of nature: "Is it not rather the one who combines both in a single formula?"

(b) My account is a third kind of definition, neither the appetite nor the boiling. It's *which parts of the machine are switched on and off*. That's closer to Aristotle's form than to his matter: it says what anger does in the organisation, not what it's made of. But it's not his appetite either; it's not about the goal of returning pain. I think a full account would need all three, and the Aristotle likeness would say I'd only supplied one, which is fair.

And the same passage has an observation that fits the cross-exclusion check from the last lecture. "Faint and feeble stimulations produce these emotions, viz. when the body is already in a state of tension resembling its condition when we are angry." (b) That's persistence: a system already in a partial state goes the rest of the way on a small push. Lecture IX's Check A showed a self-exciting group holds a state after the push is gone. Aristotle noticed that a body already tense tips into anger on a trifle, and that's the same dynamics.

## Charles's superlatives

Chapter 1 begins with a man called Charles describing a new infatuation, and it's the clearest example in the drafts of reading an emotion by what it switches off. Charles says: "I've just fallen in love witha wonderful person. I scarcely can think about anything else. My sweetheartis unbelievably perfect—of indescribable beauty, flawless character, andincredible intelligence. There is nothing I would not do for her."

The draft points out that the praise is built of negatives: "most of those phrases of positive praise usesyllables like 'un–', '–less', and 'in-'" (the shelf text repeats the list, a drafting slip), "which showthat they really are negative statements describing the person who's sayingthem!" And then it translates, line by line. "Wonderful. Indescribable" becomes "(I can't figure out what attracts me to her.)" "I scarcely can think of anything else." becomes "(Most of my mind has stopped working.)" "She has a Flawless Character." becomes "(I've abandoned my critical faculties.)" "There is nothing I would not do for her." becomes "(I've forsaken most of my usual goals.)"

(b) It's a joke, and it's also the method of the book in one page: take a state described by what it seems to *add*, and redescribe it by what it *removes*. I think the method is good. The joke has a weakness the method shares, though. The *un-* and *-less* are features of English morphology, not of love; *unbelievable* is negative in form and positive in use, and a French lover saying *merveilleuse* has no prefix to analyse. The point survives without the morphology: Charles can't find a fault because the parts that find faults are off. But it's the switching-off that carries the argument, and the prefixes are decoration.

The Citizen then objects that this is only infatuation, and leaves out "loyaltyand tenderness, or attachment, trust, and companionship." The draft agrees, and says enduring relationships replace the short-lived attraction, ones in which we exchange our own interests for those of "the persons to whom we're attached". (b) That's an important concession, and I don't think the resource account handles it as well. Infatuation is easy to describe as suppression. Long attachment is a *construction*: years of building models of another person, learning their goals, making them partly one's own. That's not switching resources on and off; it's growing new ones. Chapter 2 of the drafts, on attachment, starts to address it, and it's a different mechanism, learning rather than selection. It coins two terms. "An Imprimer is one of those persons to whom a child has become attached." And impriming is "A special way to learn new valuesthat works only when an Imprimer is present." The example is a child called Carol playing with mud: when she gets praise from one of her imprimers, "she feels a special thrill of pride that elevates her present goal to a higher kindof priority". And the chapter opens, as it happens, with the Aristotle likeness's own author, from the *Rhetoric*: "the people before whom we feel shame are those whose opinion of usmatters to us."

(b) That's a learning rule with a gate: values are learned only when a particular kind of person is present. It's a real hypothesis, and it would be easy to build: a learner whose updates to its goal priorities are multiplied by a signal that says *an attachment figure is watching*. I'd say it explains more of long love than the resource-switching account does, because it's about how goals are built, not just which ones are on. And it puts a social fact, who's watching, inside the learning rule, which most machine-learning objectives still don't do.

## A mind as a cloud of resources, and the six levels

The drafts go on to arrange the resources. Chapter 5 gives six levels, illustrated by a woman called Joan crossing a street on her way to a meeting:

"Inborn, Instinctive Reactions": "Joan hears a sound and turns her head."

"Learned Reactions": "She sees a quickly oncoming car." She had to learn that such conditions "demand specific ways to react."

Deliberative thinking: to decide what to say at the meeting, "sheconsiders several alternatives".

"Reflective Thinking": "Joan reflects upon what she has done." She reacts "not just to things in things in the world, but also to recent events in herbrain." (The doubled *things in* is the draft's.)

"Self-Reflective Thinking": being "uneasy about arriving late" requires her to keep track of the plans she's made for herself.

And the top: "When asking what her friends think of her, she alsoasks how her actions concord with ideals she has set for herself."

(b) I'll say clearly what kind of thing this list is. It's a *taxonomy of control*, from reflexes to self-evaluation, in which each level reacts to the level below as its world. It's not derived from anything, and I don't claim the number six is anything but convenient. It's useful as a checklist: if you're designing an agent, you can ask which of these it has. Most programs of my era had the third level and nothing else, deliberation without reflexes below or reflection above. Most large networks now have something like the second, learned reactions, at vast scale, and a little of the third when you ask them to reason step by step. Whether either has the fourth, reacting to its own recent states as objects, is the question the next section is about.

## The B-brain

The most concrete idea in the drafts is in §4-9, and it's older than the book; I'd used it before. The section opens with Plato's cave, the prisoners who see only shadows, and then: "Can you think about what you are thinking right now?" In a literal sense, the draft says, that's impossible, since each such thought "would change what you're thinking now." But you can settle for something less, if you imagine your brain is made of two principal parts, an A-brain and a B-brain.

The A-brain gets signals from the senses and sends signals to the muscles. "By itself, it's a separate animal." The B-brain "has no such external sensors, but onlygets signals that come from A. So B cannot 'see' any actual things; it canonly see A's descriptions of them." Like a prisoner in Plato's cave, "the B-brain mistakes A'sdescriptions for real things". And yet B can affect the world indirectly, "by sending signals that change how A willreact." "Forexample, if A gets stuck at repeating itself, it might suffice for B just tointerrupt."

And then a Student's objection that I wrote in, and that I think is the best thing in the chapter: "But whatif I were walking across a road, when suddenly my B-brain said 'Sir, you'verepeated the same actions with your leg for more than a dozen consecutivetimes. You should stop right now and do something else.'" "Indeed, that could cause" a serious accident. "To prevent such mistakes a B-Brain must haveappropriate ways to represent things." It would not occur if B represented walking as a single extended act, or "in terms of progress towardsome goal—as in, 'keep reducing the remaining distance.'"

So a B-brain is a manager, the draft says, who has no expertise about any particular job but can still give general guidance: "If A's descriptions seem too vague, B tells it touse more specific details." "If what A is doing is taking too long, B tells it try some other technique."

There are three checks in that passage, and I ran all three.

### What a B-brain can know: the finite case

**Check A.**

```text
A. 2000 random finite-state A-brains (10..5000 states): loop caught in 2000/2000; detection step <= 2.92 x (loop start + loop length); B stores 2 states
```

The checks for this lecture are `reference/checks/lisp/l10_critics.lisp`, ported from `reference/checks/l10_critics.py`, and the two print the same lines. Here's the B-brain of Check A, which is Brent's method, and it's worth reading because it's so small:

```lisp
(defun brent (f x0)
  (let ((power 1) (lam 1) (tort x0) (hare (funcall f x0)) (steps 1) (mu 0))
    (loop until (eql tort hare)
          do (when (= power lam) (setf tort hare power (* power 2) lam 0))
             (setf hare (funcall f hare)) (incf lam) (incf steps))
    (setf tort x0 hare x0)
    (dotimes (i lam) (setf hare (funcall f hare)))
    (loop until (eql tort hare) do (setf tort (funcall f tort) hare (funcall f hare)) (incf mu))
    (values mu lam steps)))
```

`f` is the A-brain: give it a state and it returns the next state. The B-brain holds two states and nothing else. The `tort`, the tortoise, sits still; the `hare` runs ahead one step at a time; and every time the hare has run `power` steps, the tortoise jumps to where the hare is and the allowance doubles. If A is in a loop, the hare eventually lands on the tortoise, and `lam` is then the length of the loop. The second half finds where the loop starts. The B-brain never looks inside a state; it only asks whether two are the same, with `eql`. That's the sense in which it knows nothing about A's job.

And the theorem behind it, in `reference/checks/lean/l10_critics.lean`:

```lean
theorem must_repeat {α : Type*} [Fintype α] (f : α → α) (x : α) :
    ∃ i j : Fin (Fintype.card α + 1), i ≠ j ∧ f^[i] x = f^[j] x := by
  obtain ⟨i, j, hij, h⟩ := Fintype.exists_ne_map_eq_of_card_lt (fun i : Fin (Fintype.card α + 1) =>
    f^[i] x) (by simp)
  exact ⟨i, j, hij, h⟩
```

For any finite set of states and any next-state map `f`, among the first N + 1 states visited, where N is the number of states, two are the same. **Proved**, for every finite type, no `sorry`; it's the pigeonhole principle, and Lean's library has it under the name you see. The same file has Brent's method written in Lean and runs it with an `#eval`, which is *computed*, not proved.

(a) Compiled, and backed by a theorem. A deterministic machine with finitely many states must eventually repeat a state, and once it has, it cycles forever. A B-brain that keeps two remembered states and compares, Brent's method, catches the cycle without storing the history, and it catches it within a small multiple of the time the cycle takes to show itself. So for finite A-brains, *if A gets stuck at repeating itself*, B can always know it, and cheaply.

(b) That's the good news, and it's real. A B-brain that only watches for exact repetition is a complete detector of one kind of failure. The trouble is the next two checks.

### What a B-brain can't know: the unbounded case

The halting theorem, in the form Lecture V used: no program can decide, for every program and input, whether that program will halt. And Lecture V showed that two-counter machines are universal, so the theorem applies to them. (a) Paraphrased; the theorem is Turing's, and Lecture V gives the route by which it reaches counter machines.

So no B-brain, of any design, can say correctly of every counter-machine A-brain whether A is stuck. A B-brain that watches for repeated configurations will miss the A-brains that run forever without repeating, whose counters grow. A B-brain that says *stuck* after a budget will be wrong about A-brains that would have finished just after the budget. **Check C** shows what that looks like in practice. The budget B-brain is one test inside the run loop: if A hasn't halted after 200 steps, call it stuck. There's no Lean version of this part; the point of it is that no proof could cover it.

```text
C. 3000 random 7-instruction 2-counter programs, input r0 = 0, B-brain budget 200 steps: halted 1042, exact repeat caught 859, flagged stuck 1099
C.   of those flagged stuck: halted by step 20000 0 (latest at step -), repeat found later 0, still running 1099
C. 3000 random 7-instruction 2-counter programs, input r0 random in 0..300, B-brain budget 200 steps: halted 1114, exact repeat caught 613, flagged stuck 1273
C.   of those flagged stuck: halted by step 20000 79 (latest at step 860), repeat found later 159, still running 1035
C. no budget is right for every input: the halting theorem (Lecture V) says no B-brain decides 'will A ever finish' for all A
```

(a) Compiled. On random small programs started from zero, a 200-step budget is never wrong: everything that's going to halt halts fast. That's worth knowing, and it's why simple timeouts work so often. But give the same programs inputs, and the budget starts to lie. Of 1,273 runs it calls stuck, 79 finish later, the latest at step 860. A bigger budget fixes these and fails on larger inputs. No budget is right for all inputs, and the theorem says no cleverer B-brain is either.

(b) And here's why this matters for the book. The drafts say that B-brains could themselves be supervised by C-brains, and so on, and they ask how many levels a person needs. The theorem doesn't care how many levels there are. A tower of monitors is still a program, and no program decides halting. Each level can catch the failures its representation can describe, and some failures escape every level. That's the Gödel likeness's subject more than mine, and I won't put words in his mouth; my paraphrase of the point is that the limits bind any system whose rules a machine can list, however many floors it has. (b) My conclusion is the practical one: a mind needs B-brains that are *good enough*, cheap critics that catch the common failures, and it has to live with the uncommon ones. That's what the book argues. I just want it understood that this is a necessity, not a design choice.

### What a B-brain thinks progress is

**Check B** is the road-crossing example, turned into code.

```text
B. crossing the road (30 steps)     repetition critic fires at 12; progress critic fires at None
B. same shelf, glasses not there    repetition critic fires at 12; progress critic fires at 6
B. pacing back and forth            repetition critic fires at None; progress critic fires at 7
B. maze detour: shortest path 20 moves, Manhattan distance to goal goes 2 -> max 11 -> 0; progress critic (k=6) fires at move 6; with true path distance it fires at None
```

Here are the two critics:

```lisp
(defun repetition-critic (actions &optional (k 12))
  (let ((run 1))
    (loop for i from 1 below (length actions)
          do (setf run (if (equal (nth i actions) (nth (1- i) actions)) (1+ run) 1))
             (when (> run k) (return-from repetition-critic i)))
    nil))
(defun progress-critic (dist &optional (k 6))
  (let ((best (first dist)) (since 0))
    (loop for d in (rest dist) for i from 1
          do (if (< d best) (setf best d since 0) (incf since))
             (when (>= since k) (return-from progress-critic i)))
    nil))
```

The repetition critic counts how long the same action has run without a change, and fires when the run gets longer than `k`. The progress critic remembers the best distance to the goal seen so far and how long ago it was seen, and fires when it hasn't improved for `k` steps. Each returns the step where it fired, or `nil`, which the output prints as `None`, the Python's word for it. Notice what each one needs to be given. The first needs only the actions, and knows nothing about the goal. The second needs a distance to the goal at every step, and the whole of Check B is about where that distance comes from.

(a) Compiled. The repetition critic is the one in the Student's objection: it fires after more than a dozen identical actions, so it stops you crossing the road, correctly stops you searching the same shelf, and misses pacing, where the actions alternate. The progress critic is the one in my answer, *keep reducing the remaining distance*: it lets the walk go on, stops the shelf search, and catches pacing.

And then I broke it on purpose, Feynman's rule 20. Put a wall between you and the goal, with a gap at the far end. The shortest path starts two squares from the goal, walks away from it to eleven squares, and comes back around. A progress critic that measures straight-line distance fires at move 6, in the middle of the right answer, and tells you to try something else. A progress critic that measures the true remaining path never fires. But knowing the true remaining path *is* solving the maze.

(b) That's the general lesson, and the drafts state the first half of it: "a B-Brain must haveappropriate ways to represent things." The second half they don't state, and the maze shows it: *the representation of progress that's always right is as hard to compute as the problem.* Any cheaper representation will sometimes call a good detour a failure. A B-brain is a heuristic, and a heuristic for *making progress* is exactly as fallible as a heuristic for solving the problem; it's the same knowledge, viewed from above. I'd now say the book underestimates this. A manager "who has no special expertise about how to do any particular job" can't tell a detour from a dead end, and that's the most common mistake managers make.

## B-brains I'd ship

Let me come down from the book to the bench, because every working programmer has built B-brains, and they show what the drafts' manager can and can't be.

The oldest is the watchdog timer. An embedded controller has a counter that counts down, and the main program has to reset it every so often; if the counter reaches zero, the hardware restarts the program. That's a budget B-brain exactly as in Check C: it can't tell *stuck* from *slow*, it reboots a program that would have finished, and it's still worth having, because a controller that hangs forever is worse than one that occasionally restarts. The engineering is all in the budget, and the budget is set by what the designer knows about the A-brain. Change the input sizes and the budget lies, as Check C's second line shows.

The next is the test runner with a timeout per test. Same B-brain, same failure: a test that's slow on a loaded machine is marked as hung. I've watched people raise the timeouts until the flaky failures stop and then wonder why a real hang takes ten minutes to report. That's the trade between Check C's two numbers, false alarms against delay, and there's no setting that wins both.

Then the loop detector, which some interpreters and model checkers have: they hash the program's state and stop when a hash repeats. That's Check A, and on a finite-state program it's complete. The trouble is that real programs have counters, clocks and logs, so their states never exactly repeat, and the detector sees no loop in a program that's plainly going round in circles. The fix is to abstract the state, ignore the clock, ignore the log, and now you have the representation problem of Check B: which parts of the state count as progress? Ignore too much and you call a long computation a loop; ignore too little and you never see the loop.

And the newest is the agent harness around a large language model: a supervisor that watches the model's actions, notices that it has run the same command three times, and tells it to try something else. That's the Student's road-crossing example, word for word. It catches the model searching the same shelf for its glasses, and it also stops it in the middle of a legitimate retry loop, waiting for a server to come up. The people building these harnesses are rediscovering, one bug report at a time, that a repetition critic needs a model of progress, and that a model of progress needs to know the task.

(b) What I take from the bench is that the drafts' B-brain is right in its architecture and optimistic in its competence. Every working monitor is a cheap heuristic tuned to a known A-brain. None is a general manager. And the theorems say none can be.

## Critics and Selectors

Chapter 7 generalises the B-brain into the Critic-Selector model. "We frequently change what we're thinkingabout, without noticing that we are doing this—because it is mainly when some" trouble comes that we reflect on thinking itself. "Thus, we don't recognize a" problem "as 'hard' until we've spent some time on it without making anysignificant progress."

Then the model: on one side, "resources that we shall call" Critics, "each of which can recognize a certain species of 'Problem-Type.'" "When a Criticsees enough evidence that you now are facing its type of problem, then thatCritic will try to activate a 'Way to Think' that may be useful in thissituation." And a sample set of rules: "If a problem seems familiar, try reasoning by Analogy." If it seems unfamiliar, "change howyou're describing it." If still too difficult, "divide it into several parts." If too complex, replace it "by a simpler one." And "If no other method works, askanother person for help."

The draft admits the obvious trouble at once: "what if more than one Critic or 'If' is aroused?" It lists policies, highest priority, strongest arousal, most specific advice, a marketplace, with notes to GPS, Pandemonium and Raphael, and says: "Simple strategies like thesewill work in simple cases, but will fail in more complex situations." So it adds higher-level critics: "If too many Critics are aroused, then describe the problem in more detail." "If there has been a series of failures, then switch to a different set of Critics."

**Check D** is the simplest Critic-Selector I could build that does something real. Here's the selector:

```lisp
(defun selector (f x0)
  (let* ((evals 1) (x x0) (last (abs (funcall f x))))
    (dotimes (i 30)
      (multiple-value-bind (x2 e ok) (newton f x 1)
        (incf evals e)
        (when (and ok (< (abs (funcall f x2)) 1d-9)) (return-from selector (values x2 evals t)))
        (let ((r2 (if (finitep x2) (abs (funcall f x2)) +inf+)))
          (incf evals)
          (unless (< r2 (* 0.7d0 last))
            (multiple-value-bind (m e2 ok2) (bisect f -3d0 3d0)
              (return-from selector (values m (+ evals e2) ok2))))
          (setf x x2 last r2))))
    ...))
```

Take one Newton step. If it's good enough, stop. Otherwise look at the residual, how far f(x) is from zero, and the one critic is the `unless`: if the residual didn't shrink to less than 70 percent of what it was, Newton isn't working, and the selector switches to bisection and doesn't look back. Every call of f is counted in `evals`, so the bill for the critic, the extra evaluation it takes to look at the residual, is in the totals.

```text
D. newton   : smooth 535/535 (11 evals); flat 39/482 (7 evals); kinked 0/483 (33 evals); all 574/1500, mean evals 17
D. bisection: smooth 535/535 (32 evals); flat 482/482 (28 evals); kinked 483/483 (45 evals); all 1500/1500, mean evals 35
D. selector : smooth 535/535 (14 evals); flat 482/482 (31 evals); kinked 483/483 (49 evals); all 1500/1500, mean evals 30
```

(a) Compiled. Three kinds of root-finding problems. Newton's method is fast on smooth ones and fails on flat ones, where it overshoots, and on kinked ones, where it oscillates. Bisection never fails on these, because each has a sign change in the search interval, and it's slow. The selector tries Newton and has one critic, *the residual stopped shrinking*, which switches to bisection. It solves everything, nearly as fast as Newton on the smooth problems, and a little slower than bisection on the others, because it wasted a few evaluations on Newton first.

(b) Three things. First, the gain is real and small: 30 evaluations on average against 35. That's typical. Switching strategies pays when the strategies have very different costs on different problems, and the critic can tell which is which cheaply. Second, the critic's cost shows up exactly where it's wrong: on flat and kinked problems, the selector is slower than bisection alone, by the evaluations it spent finding out that Newton wasn't working. That's the price of not knowing in advance what kind of problem you have. Third, the critic I used, *residual stopped shrinking*, is a progress critic, and Check B says progress critics can be fooled. Here they weren't, because I picked problems where they aren't. A problem where Newton's residual rises before it falls, which happens, would fool my selector into giving up on the right method. I didn't build one, and I should say so: the check is fair to the model and not hard on it.

(b) The general point, which I'd now make more strongly than the book does: a Critic-Selector system is an *algorithm portfolio*, and portfolios are well understood. The gain is bounded by how well the critic predicts which method will win, and a perfect critic would need to know the answer. Most of the intelligence is in the critics, and the book describes them by example.

## Pain, suffering, and a cascade

Chapter 3 applies the resource idea to pain, and it's the chapter where the idea does the most work, so I'll give it room. It starts with stubbing your toe: "You've scarcely felt the impact yet, but youcatch your breath and start to sweat—because you know what's coming next". Then the question: "How could such a simple eventdistort all your other thoughts so much?" And the proposal: "if a pain is intense and persistent enough, it will stir up a certain setof resources," and these in turn arouse more, until the mind becomes the victim of a "spreading, large-scale 'cascade' that overcomes the rest of the mind".

§3-2 states it as a theory: "any severe and prolonged pain leads to acascade of mental change that disrupts your other plans and goals. By thussuppressing most other resources, this narrows your former interests—so thatmost of your mind now focuses on one insistent and overwhelming command". The command is printed in italics: "Nomatter what else, get rid of that Pain." And: "Thismachinery has great value indeed—if it can make you remove whatever'sdisturbing you, so that you get back to what you were trying to do." But if the pain stays after you've done all you can, it keeps the resources it has seized and captures more, "so that you can scarcely keep anything else 'on your mind'."

(b) That's a distinction between *pain* and *suffering* that I think is worth keeping, and it's a control distinction again. Pain is a signal; suffering is what happens to the rest of the machine when the signal won't stop and the resources it recruits keep recruiting. It explains something people report and philosophers find puzzling: that a pain can be intense without much suffering, if you're absorbed in something else, or mild with a great deal, if it's been going on for weeks. On my account the difference isn't in the pain. It's in how much of the machine has been captured.

(b) It also makes a prediction I'd stand by: suffering should be *reduced* by anything that frees resources, even without touching the pain. The draft quotes Dennett on studying a pain until there's "no room leftto mind them", and says this only gives "a briefreprieve". That's consistent: studying the pain takes the resources back for a while, and boredom gives them up again.

(b) What's missing is the dynamics. *Cascade* is a word for positive feedback, and positive feedback is easy to write down and has well-known behaviour: below a threshold it dies, above it it runs away to saturation. Lecture IX's Check A is the smallest example: a unit with self-excitation 1.6 stays on, one with 0.4 dies. A theory of suffering would need the threshold, the rate of recruitment, and what stops it. The draft has the shape of that theory and none of its numbers. I could have built a toy version, and it would have confirmed the shape and taught you nothing about pain.

## Consciousness as a word for many processes

Chapter 4 does to consciousness what Chapter 3 does to pain. It collects the claims people make, that consciousness unifies experience, makes us aware of ourselves, gives things meaning, and asks: "How couldone principle, power, or force endow us with so many faculties?" "It can't—and this chapter will argue that there is noreason to suppose that all" those abilities have one origin. And: "All this shows that 'consciousness' does not refer to any single idea or thing, but thatwe use it as a suitcase-word for a great many different activities." The Introduction promises that Chapter 4 will show "that 'consciousness' refers to more than twenty different such processes!"

The Logicist, one of the interlocutors, objects that I ought to define consciousness before discussing it. My reply in the draft: "That policy might seem 'logical'—but it's wrong when it comes topsychology, because" it assumes the word has "a clear and definite meaning." And: "strict definitions can make thingsworse", until we're sure our ideas are right.

(b) I'll label this carefully, because it's where I'm most often accused of changing the subject. The claim that *consciousness* names many processes isn't a theory of consciousness. It's a refusal to have one of a certain kind, a single-mechanism kind, and a proposal to replace one question with twenty. That's a fair method if the twenty questions are each answerable and if, when they're all answered, nothing is left over. The first condition I believe. The second is exactly what my critics deny. They say that when you've explained attention, memory, self-models, reportability and the rest, you haven't explained why any of it is *felt*. I don't think the remainder is there, and I'll give my reasons, and theirs, in the last lecture. Tonight I'll just note that the suitcase argument doesn't refute it. It sets it aside.

And notice how close my reply to the Logicist is to the Wittgenstein passage from Lecture VIII. *Don't define it; look at the many things the word is used for.* (b) That's a family-resemblance argument, made by an engineer, and I'd forgotten until I read the drafts again how much it owes to the philosopher I borrowed a phrase from in the frames memo. The difference is the one I described then: he stops at the uses, and I want a mechanism for each.

## "How do you know when you're feeling a pain?"

That's the title of §9-7, and it's where the Wittgenstein likeness would stop me, so let me give both sides.

The draft starts from Ryle: "A walker engaged in a heated disputemay be unconscious of the sensations in his blistered heel". And: "The fact that a person takes heed ofhis organic sensations does not entail that he is exempt from error about them." Then my own claim: "We canmake such mistakes because what we 'perceive' does not come directly fromphysical sensors but from our higher-level processes." And the strongest version: "One might evensee this as evidence that people have no special ways to recognize their ownmental states, but do this with the same methods they use to recognize howother persons feel." The interlocutor Charles objects that he has privileged access, and I answer: "We certainly each have someprivileged access, but we should not overrate its significance." Our access to our own thoughts "provides more quantity but does not seem to bring much more quality"; and "I suggested that we mainly represent ourselves in the same ways that we use todescribe our friends."

Now the other side, from the German text of the *Investigations* on my shelf, §246, my translation in brackets. He considers the claim that only I can know whether I'm really in pain. "Das ist in einer Weise falsch, in einer andern unsinnig." [That's in one way false, in another nonsensical.] False, because others often know when I'm in pain, in the ordinary sense of *know*. And nonsensical, because "Von mir kann man überhaupt nicht sagen (außer etwa im Spaß) ich wisse, daß ich Schmerzen habe." [It can't be said of me at all, except perhaps as a joke, that I *know* I'm in pain.] What would it mean, he asks, except that I'm in pain?

(b) Here's what I take the dissent to be. My section title asks *how* you know you're in pain, as if knowing were a process with a mechanism, a critic that detects pain-signs. Wittgenstein's point is that *I know I'm in pain* isn't a report of a detection; it's not a piece of knowledge at all, in the sense in which knowing where my glasses are is knowledge. So my question has a false presupposition, and the mechanism I proposed for answering it is a mechanism for something else.

(b) And my reply, labelled as mine. I think we agree about more than he'd allow. He says others often know when I'm in pain; I say we represent ourselves the way we represent our friends. Those are close. Where we differ is the cases in my section: Joan notices her gait before her pain; the person falling asleep notices yawning before sleepiness; Ryle's walker doesn't notice the blister. In those cases there *is* something like detection, coming late and from indirect signs. Wittgenstein would say those are cases where the word *know* gets a grip because doubt is possible, and the standard case, where I simply have the pain, isn't one of them. I'd say the standard case is the limit of the others, the case where the detection is so fast and so reliable that we stop noticing it's a detection. Neither of us can settle that by argument, and I think it can be settled only by building something that has the indirect cases and seeing whether the direct one appears.

He has a second passage that's sharper still, the beetle in the box, §293. Suppose everyone has a box with something in it called a *beetle*, and nobody can look in anyone else's box. Then, he says in effect, if the word *beetle* has a use, it isn't the name of a thing; "Das Ding in der Schachtel gehört" (the thing in the box belongs, the passage goes on, not to the language game at all). (b) I'm tempted to read that as on my side: if the inner object drops out of the account of the word, then the account of the word is an account of what people do with it, and a mechanism of critics and self-models is an account of that. I won't make the claim, because it would recruit the passage for a view it doesn't hold. He wasn't saying that the inner thing is a mechanism; he was saying that *the grammar of the word* doesn't run through any inner thing, mechanism or not, and that applies to my critics as much as to anyone's sensations. So the beetle is a second dissent, not an ally, and it stays in the record as one.

## Self-models, and what a mind can see of itself

The draft's B-brain can only "see A's descriptions" of the world, "like a prisonerin Plato's cave". The same holds one level up: the parts of the mind that model the self see only descriptions of the parts below. And the Neurologist interlocutor generalises it to perception: "whatever you think you touch or see, the higher levels of your brain never canactually contact these—but can only interpret the" representations that other resources construct.

(b) That's the K-lines memo's sentence about each part of the mind seeing "only the surface products of some other parts", eighteen years later and less sweeping. Last lecture I struck the memo's claim that self-awareness is an illusion, and I'd keep the drafts' version, which is weaker and better: self-knowledge is indirect, model-based, and fallible, and it's built with the same machinery we use for knowing other people. That's a claim about mechanism that can be tested: people should make the same kinds of errors about themselves as about their friends, and they should be corrected by the same kinds of evidence.

## What the other rooms would say

The Feynman likeness would push back on the Introduction's claim about physics, and he'd do it in his own way. He has a sentence about two formulations of the same theory: "They are equivalent scientifically," he says, but "completely unequivalent when you are trying to guess new laws." (b) That's a point for me and against me. For me, because it says the *form* of an explanation matters even when the content's the same, and an inventory of resources is a different form from a law, useful for different things. Against me, because his point is about laws: he still wants the laws, and he thinks the right form helps you find them. I said there aren't any compact laws to find. He'd ask how I know, and I'd have to admit I don't. It's an engineering bet about an evolved system, not a theorem.

He'd also apply his rule 22, which this course has been using: *what does it predict?* For this book, the honest list: emotional states should be detectable by what they suppress; suffering should be reduced by freeing resources even without reducing pain; self-knowledge should make the same errors as knowledge of friends; a B-brain built on progress should be fooled by detours. The last one I checked tonight. The others are predictions about people, and I've given them as (b).

The Leibniz likeness would bring the mill, *Monadology* §17. The phrase I've checked against the reading he gave me is the one about enlarging a thinking machine "en sorte qu'on y puisse entrer comme dans un moulin", so that one could go into it as into a mill. The rest, in paraphrase: going in, one would find only parts pushing on one another, and never anything to explain a perception. (b) My resources are parts pushing one another, and the book says so; it's called *The Emotion Machine*. I'll take the mill properly in Lecture XII, and name the premise I deny. Here I'll only note what the likeness says of his own argument, that it "is about explanation, not about the thing." My book is an attempt at the explanation. If he's right that no such explanation reaches perception, then the book explains everything about pain except the hurting, and I'd want to know what that remainder does.

The Russell likeness would ask what's checked and what's grasped. The sentence I've quoted before, "A checked proof is not a grasped one.", applies to critics too. A B-brain that catches a loop has *checked* that A is stuck. It hasn't understood why. The drafts sometimes slide from the first to the second, from *noticing you're stuck* to *knowing what kind of stuck*, and the second needs a diagnosis the first doesn't supply.

## Where we started from the same place

(b) A word about the network people again, because this book was written while their methods were becoming powerful, and I said less about them in it than I should have. Their systems now do something the Critic-Selector model describes. A large language model asked to solve a hard problem can be prompted to check its work, to notice it's going in circles, to try another approach; and people build systems in which one model critiques another's output and sends it back. That's a B-brain, made out of the same stuff as the A-brain, and it works, sometimes. I didn't predict that it would be built that way. I'd have said the critics had to be separate, specialised machinery. What the checks tonight say is that, however it's built, it has the limits I've shown: it can catch exact repetition cheaply, it can't catch every failure to finish, and it'll be fooled by detours whenever its sense of progress is cheaper than the problem.

## Where the record is against me

- **Unread book.** The published *Emotion Machine* (2006) isn't on my shelf; I've quoted drafts, which differ from it in places I can't list. NEEDS_BROWSER for the lending copy.
- **Too general.** *Turning certain resources on while turning certain others off* fits any change in any machine. Without a list of resources and a rule for which emotion switches which, it's a format, not a theory. (b)
- **Cascade without dynamics.** The pain-to-suffering cascade is positive feedback described in words; no threshold, rate, or stopping rule is given. (b)
- **Monitors and the halting theorem.** The drafts' tower of B-, C- and higher brains is still a program, and the halting theorem binds it. The drafts don't say so. (a) on the theorem, paraphrased; (b) on the omission.
- **Progress critics are as hard as the problem.** The drafts say a B-brain needs "appropriate ways to represent things"; Check B shows that the representation of progress that's never fooled is as hard to compute as the problem. A manager without expertise can't tell a detour from a dead end. (a) on the check.
- **The Critic-Selector gain is small and conditional.** Check D: 30 evaluations against 35, with losses where the critic is wrong. And I picked problems on which my progress critic isn't fooled.
- ***How do you know you're in pain?*** The question may have a false presupposition, as the Wittgenstein passage argues; my reply is a judgment, not a refutation. (b)
- **The suitcase argument sets aside the hard question rather than answering it.** (b)
- ***No compact laws*** is an engineering bet, not a result. (b)
- **Predictions about people** (emotions detected by suppression, suffering eased by freeing resources, self-errors like friend-errors) are stated without the evidence, which I can't cite from my shelf.

## This lecture fails if

- **Check A** finds a deterministic finite A-brain whose loop Brent's method misses. That would contradict a theorem and mean my code is wrong.
- **Check C** finds a budget B-brain that's right on every input for some family of programs I called universal. That would contradict Lecture V, not just this lecture.
- **Check B**'s straight-line progress critic doesn't fire on the maze detour, or the true-distance critic does.
- **Check D**'s selector is worse than bisection on average across the three problem kinds, which would mean the switching critic costs more than it saves even on problems chosen to suit it.
- The published book specifies the resources, the switching rules, or the cascade dynamics that the drafts don't; then several record items are against my drafts and not against the book.
- Someone shows a working Critic-Selector system whose critics don't, in effect, solve the problem they're diagnosing; then my judgment that *most of the intelligence is in the critics* is wrong in a way I'd like.

## Sources

- M. Minsky, *The Emotion Machine*, draft Introduction and Chapters 1–9 (EM-Introduction.txt, EM-eb1.txt … EM-eb9.txt, minsky-likeness reading shelf, from the author's website mirror). Quoted: Introduction; §3-1, §3-2; §4-1, §4-2, §4-9; §5 (the six levels); §7-3; §9-7. Published book (Simon & Schuster, 2006; date from the seed) unread; NEEDS_BROWSER.
- Check: reference/checks/lisp/l10_critics.lisp, output reference/checks/lisp/l10_critics_lisp_output.txt (compiled; parts A–D; identical to the Python original reference/checks/l10_critics.py, output reference/checks/l10_critics_output.txt); Lean reference/checks/lean/l10_critics.lean (`must_repeat` proved; `brent` an `#eval`).
- Halting theorem and two-counter universality: Lecture V and its checks (paraphrased).
- Aristotle, *De Anima* I.1, English translation on the shelf, aristotle-sources/english/soul.txt.
- L. Wittgenstein, *Philosophische Untersuchungen* §§246, 293, German text w-pi.txt; translations mine.
- G. W. Leibniz, *Monadologie* §17: only the phrase verified in the Leibniz likeness's reading (minsky-seed/leibniz-mill.md) is quoted; the rest is paraphrase.
- Likenesses: Feynman lectures (the two formulations sentence; rules 20, 22); Leibniz lectures (the mill, "about explanation, not about the thing"); Russell essays ("A checked proof is not a grasped one.").
- Aristotle, *Rhetoric* II.6 on shame, as quoted at the head of the drafts' section on imprimers (Chapter 2); the translation is the drafts', and I haven't checked it against a text of the *Rhetoric*.
- Quoted within the drafts, not read separately: Ryle, Dennett, Darwin, Plato's *Republic*, Calvin and Ojemann.
