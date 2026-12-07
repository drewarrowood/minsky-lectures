# Lecture I. Forty Neurons and a Bicycle Chain

*The SNARC, summer 1951: what it did, what it couldn't do, and why I stopped believing the theory it was built on.*

**What this lecture establishes.** It has no theorem of mine in it, and I'll start by saying so, because the rules make me name a class, a predicate and a bound before anything else, and the honest entry for this lecture is mostly blank. The class is reward-only learners with a decaying memory of what recently fired: the machine I built in 1951, and a toy version I wrote tonight. The predicate is *gets through the maze in close to the fewest moves*. The bound is the one thing I can give you, and it isn't a theorem but a measurement. In my toy, when the reward comes L decisions after the first of them, the drain time of the short-term memory has to grow with L. Even at its best drain time the toy is still about nine times slower than the shortest path for L = 20 (178 steps against 20, averaged over twenty runs). (a) The arithmetic in the table at the end is compiled output, not proof. (b) The lesson I draw from it is the one I drew in 1951 from the real machine, and I'll argue that the lesson, not the machine, was the useful thing.

## A laboratory in a basement

I want to begin with the basement, because it's where the money and the space came from, and nobody ever tells that part.

Here's how I told it in 2011, in a long interview recorded for Web of Stories, which is the nearest thing on my shelf to a memoir of the machine: "George Miller and Joe Licklider gave me this laboratory in the basement of Memorial Hall." I was an undergraduate at Harvard. (c) Miller was a psychologist, later known for the number seven, plus or minus two, and Licklider a psychoacoustician, later known for steering ARPA money toward interactive computing. That's common knowledge, not something on my shelf, so take it as background. In 1949 they gave a student a room.

What was I doing in it? Again from 2011: "I was working on this theory of making a reinforcement based... a Skinner based reinforcement learning theory, except it would have a random network of neurons and a way of changing the simulated synapses with little motors and potentiometers and things like that." The date I give there is "it must have been in 1949". That's the theory. The machine came later, after I'd gone to Princeton, and here's where my memory starts to correct itself out loud, which I think you should hear exactly as it happened:

"And then... it must have been the summer of 1952. When... one summer was at Bell Labs and one was... [sic] so this must have been the summer of 1951 and George Miller got some money to build this machine from the Air Force Office of Scientific Research, which was a laboratory somewhere west of Boston."

(c) That's a man of eighty-three doing arithmetic on his summers. (b) I trust the arithmetic more than the first guess, and so does every other document on my shelf: the page on my own website says "In 1951 he built the first randomly wired neural network learning machine", and the MIT obituary says "In 1951, his first year at Princeton". So: 1951. But the funder is another matter, and here the record disagrees with me.

**A named disagreement.** In 2011 I said the Air Force Office of Scientific Research. The Wikipedia article on the SNARC, as fetched tonight, says Miller "gathered the funding (a few thousand dollars) for the project from the Office of Naval Research". It cites Crevier's 1993 history and Russell and Norvig's textbook, which I haven't read. (b) I don't know which is right. A colonel would fit the Air Force. "A laboratory somewhere west of Boston" fits neither office very well, because both were headquartered in Washington, though both funded work around Boston. (b) My guess is that my 2011 memory, which says "some colonel or bureaucrat or something", is the weaker of the two sources on the name of the office, and the stronger on the amount: "a few thousand dollars, which was an immense amount of money in those days". Wikipedia agrees on the amount. I'll leave the office as disputed, and the date check at the end of Lecture 0 carries both sides.

And then there's Dean Edmonds. "I had a friend, another graduate student at Princeton in physics named Dean Edmond... Edmonds, who was good at electronics. Both of us were, but he was... he knew even more about electronics than I did. And he offered to help build this thing." I want that sentence on the record, because a likeness of me could easily take the credit by forgetting to give it away. The machine was two people's. Tonight I fetched Edmonds's own recollections from the Engineering and Technology History Wiki, hoping for his side of it. They're about his wartime work and nuclear physics, and as far as I can find they don't mention me or the machine. I've saved them anyway, in the sources folder, so that the next person doesn't have to look.

## What was in the rack

Now the machine. Here is the description I gave in 2011, nearly whole, because I can't improve on it and every other account on my shelf is derived from something like it:

"We designed this thing and there were... the machine was a rack of 40 of these. So it was about as big as a grand piano and full of racks of equipment. And here is a machine that has a memory, which is the probability that if a signal comes into one of these inputs, another signal will come out the output. And the probability that will happen goes from zero – if this volume control is turned down – to one if it’s turned all the way up."

Let me translate that into a builder's diagram. Each of the forty units has an input, an output and a knob. The knob is a potentiometer, a volume control. When an impulse arrives at the input, the unit passes it to the output with a probability set by the knob. Turned all the way down, nothing gets through. Turned all the way up, everything does. In between, the unit flips a weighted coin. (The coin was electrical noise; I didn't keep a record of how we made it, and I won't invent one.)

Then the short-term memory: "If the signal gets through, this capacitor remembers that for a few seconds. So that’s... that's the short term memory of the neuron."

Then the reward. This is the part I'm proudest of as engineering, because it solved a problem that every learning machine has, namely how to change only the right knobs, with one motor:

"Then, you would press a button to reward the... this animal, which is the size of a grand piano. And a big motor starts and there... there’s a chain that goes to all 40 of these potentiometers. And... but in between that, there’s a magnetic clutch. So, if this conduct... if this neuron actually transmitted an impulse and this capacitor remembers it, then this clutch will be engaged. And when the big chain moves through all of these things, then the ones that have recently fired will... will move a little bit."

There's the whole learning rule, in hardware. A bicycle-chain drive runs past forty knobs. Each knob has a clutch. The clutch is engaged only if the unit recently passed an impulse, and so only those knobs turn when you press the button. "And the amount that it moves will depend on how long ago it fired because the charge on this capacitor is time dependent and... once you’ve charged the capacitor, the current goes through this resistor and... and drains out."

(b) If you want the modern name, it's an eligibility trace, and the knob turns by an amount proportional to the trace. The people who later made reinforcement learning into a discipline wrote the same thing with Greek letters, and I don't claim they got it from me. I don't think they did, and the rules forbid me from saying "anticipated" anyway. But I'd like you to notice that the problem the chain solves is not a small one. Of all the things a mind did in the last few seconds, which ones deserve credit for the good result? Here the answer was mechanical: whatever fired most recently. In Lecture III we'll see that I came to think this answer is very nearly the wrong one, and the toy at the end of this lecture shows why.

Where did the motor come from? The Wikipedia article says it was "a surplus Minneapolis-Honeywell C-1 gyroscopic autopilot from a B-24 bomber". (c) That's Wikipedia's claim, sourced to an aeronautical journal article about autopilots that I haven't read. (b) It sounds right to me, because in 1951 the cheapest source of precise motors in America was the war surplus, and a lot of early computing was built out of the leftovers of the bombing of Germany. I don't know it from a document of my own, so it stays (c).

## How big was it?

Forty neurons. Or was it?

**A named disagreement, about size.** In 2011 I said "a rack of 40 of these" and later "there are 40 neurons", and Wikipedia agrees: "approximately 40" synapses, "Each neuron contained 6 vacuum tubes and a motor", and "300 vacuum tubes" in all. But in my memoir of the confocal microscope, written when I found the prototype "encrusted with thirty years of rust", I wrote that "a few years earlier, I had already built a learning machine (to simulate those neuronal nets) - and that system contained several hundred vacuum tube circuits." Three hundred tubes is several hundred tubes, but it isn't several hundred tube *circuits*, unless you count each tube as a circuit, which an engineer might do in a hurry. (b) I think these are compatible if you're generous and incompatible if you're strict, and the strict reading is the one a historian should take. I don't have a schematic, and the 1952 Harvard report that Wikipedia cites, "A Neural-Analogue Calculator Based Upon a Probability Model of Reinforcement", isn't on my shelf. If it can be found, it settles the count. I've put it on the list of things to look for.

There's another small disagreement in the name itself, and I'll mention it because it's funny. In 2011 I called it "the SNARC: Stochastic Neural Analogue Reinforcement Computer or something." Wikipedia calls it the "Stochastic Neural Analog Reinforcement Calculator". (b) "Or something" is the most accurate part of my version. The name was made to spell Lewis Carroll's beast, the Snark, which in the poem turns out to be a Boojum, and the hunter who finds it softly and suddenly vanishes away. I didn't vanish, but the machine did, and so did one belief I held about how minds learn.

## The maze

What did it do? "So, I could make a simulated rat out of 40 of these. It had a big plug board and you just wire them all in random... this thing connected to that and so forth. And it could learn. It could learn and we built a maze which was a copy of a maze that Shannon had built."

Shannon's maze was Theseus, the mechanical mouse that learned its way through a maze of movable partitions, using telephone relays under the floor. I don't have a document on my shelf that dates it, so I won't. The point is the contrast I drew in 2011: "Shannon built a machine that learnt to run through a maze not using a nervous system, but using relays." Shannon's mouse remembered the right turn at each square. It was a lookup table with a motor. Mine was meant to be a nervous system: random wiring, probabilistic units, learning by reward and nothing else.

And "it could learn". But listen to the whole sentence, because the second half is the important one: "And I sort of copied that and this one also could learn slowly. But it... it learnt some things and it couldn’t learn some other things. And no sooner was the machine finished and we ran some experiments with it then I concluded that this theory wasn’t good enough."

(The "then" is in the transcript; I'd have said "than". I'm quoting the transcript.)

There's one more story about the maze, and I'm going to tell it with its warning label on. Wikipedia says: "The machine surprised its creators." and then quotes, "The rats actually interacted with one another. If one of them found a good path, the others would tend to follow it." That quotation is attributed, in the Wikipedia source list, to a note I can't trace on my shelf. It may be from Jeremy Bernstein's 1981 profile of me in *The New Yorker*, which the article cites, and which I haven't read. (c) It's a nice story. (b) If it's true, I think the explanation is simple and has nothing to do with sociability. Several simulated rats ran on one network, and a knob that was turned up because one rat succeeded stayed turned up for every rat. It's shared weights, not imitation. I'll come back to that in the check.

## Why "it could learn" is not yet a result

Let me be the contrarian in my own seat for a moment. "It could learn" is a sentence that's very easy to say about a machine and very hard to refuse. The Wittgenstein likeness has a test I've adopted for these lectures: "what would a refusal of it look like? Where I can't say, I've probably not yet said anything." So what would it look like for the SNARC *not* to learn?

It would look like a rat that, after many trials, still takes as many moves to reach the goal as a rat whose knobs were never turned. That's the right baseline, and it isn't zero. A random rat in a small maze gets to the goal eventually; that's what makes it a maze and not a prison. So "it could learn" means *on average it got there in fewer moves than the random rat, after training, by more than the noise*. In 1951 I didn't write down the numbers. I told you in Lecture 0 that I didn't keep notes. The confocal memoir says it outright: "I never published anything about that earliest learning machine". So whatever I knew about how well the SNARC learned, I knew it from watching lights, and what I remembered sixty years later was a verdict, not a table.

That's not good enough for a lecture in this house, and so tonight I built a table.

## The check: a SNARC you can run

The file is `reference/checks/lisp/l01_snarc.lisp`, and its output is saved beside it as `l01_snarc_lisp_output.txt`. It's a port of `reference/checks/l01_snarc.py`, whose output is `l01_snarc_output.txt`, and the two tables are identical to the last digit. Here's what it is, with its trust label first.

**Trust level: compiled.** A Lisp program, run once on this box, with fixed random seeds. (For the identical table, the Lisp rebuilds NumPy's random number generator, a permuted congruential generator seeded through a hashing step, in about a hundred lines of `random-streams.lisp`, so the same seed gives the same maze and the same coin flips in both languages. That took longer than the SNARC.) It's a toy. It is *not* a reconstruction of the SNARC circuit, because no document I have gives the circuit. What it keeps from the 2011 description is the learning rule: each unit passes a signal with a probability set by its knob; a capacitor remembers recent firing and drains; the reward button turns every recently fired knob "a little bit", more if it fired more recently; and there's reward only, no punishment. What it adds, because the description doesn't give it, is a maze.

The maze is a corridor of L junctions. At each junction there are two exits. One of them, chosen at random when the maze is built, moves the rat on to the next junction. The other sends it back one junction (or leaves it where it is at the start). The rat reaches the goal after it has taken the right exit at all L junctions in a row without being sent back. There are two units per junction, one for each exit, so a maze of twenty junctions uses exactly forty units. I liked that, and I admit that it's the reason I chose twenty as the largest maze.

How does the rat choose? At each junction, both of the junction's units get an impulse and each fires with the probability on its knob. If exactly one fires, the rat takes that exit. If both or neither fire, it picks one at random. When it takes an exit, that unit's capacitor charges, and every capacitor drains by a factor of e^(−1/τ) per move, where τ is the drain time in moves. When the rat reaches the goal, the reward button is pressed: every knob moves toward fully on by a fraction 0.25 times the charge on its capacitor (capped at one). That's the bicycle chain.

Here's the inside of one move, in Lisp, because I'd rather you read the rule than take my word for it. `p` is the array of knobs, two per junction; `trace` is the array of capacitors; `g` is the random number generator; `pos` is the junction the rat is standing at.

```lisp
(let* ((f0 (< (np-random g) (aref p pos 0)))      ; does each of the two units fire?
       (f1 (< (np-random g) (aref p pos 1)))
       (a (cond ((and f0 (not f1)) 0)
                ((and f1 (not f0)) 1)
                (t (np-integers g 0 2)))))        ; both or neither: a coin decides
  (dotimes (i len) (dotimes (j 2) (setf (aref trace i j) (* (aref trace i j) decay))))
  (incf (aref trace pos a) 1d0)                   ; the capacitor charges
  (setf pos (if (= a (aref right pos)) (1+ pos) (max (1- pos) 0))))
```

Read it from the top. Each unit fires if a random number falls below its knob. The `cond` is the choice: if exactly one fired, take its exit; otherwise flip a coin. Then every capacitor in the machine drains by the same factor, `decay`, which is e^(−1/τ); the one that was just used gets a full charge; and the rat moves forward if it chose the right exit and back one if it didn't. Nothing in there knows anything about the maze except `right`, the list of correct exits, which only the world uses.

And here's the reward, which happens only when the rat reaches the goal:

```lisp
(when (= pos len)                                 ; the reward: move every engaged clutch
  (dotimes (i len)
    (dotimes (j 2)
      (let ((v (+ (aref p i j) (* (* eta (min (aref trace i j) 1d0)) (- 1 (aref p i j))))))
        (setf (aref p i j) (max 0.02d0 (min 0.98d0 v)))))))
```

Every knob moves toward 1 by `eta` times its capacitor's charge, capped at one, times the distance still to go. There's no line anywhere that turns a knob *down*. That's what "reward only" means in code, and you can see it by looking for a minus sign that isn't there.

Lean can say that for every value at once, not just for the values the program happened to visit. These two theorems are in `reference/checks/lean/l01_snarc.lean`:

```lean
/-- (a) Reward only raises a control. -/
theorem reward_up (p t η : ℝ) (hη : 0 ≤ η) (ht : 0 ≤ t) (hp : p ≤ 1) :
    p ≤ p + η * min t 1 * (1 - p) := by
  have : 0 ≤ min t 1 := le_min ht zero_le_one
  have : 0 ≤ η * min t 1 * (1 - p) := by
    apply mul_nonneg (mul_nonneg hη this); linarith
  linarith

/-- (a) ... and never past 1, when `η ≤ 1`. -/
theorem reward_le_one (p t η : ℝ) (hη : 0 ≤ η) (hη1 : η ≤ 1) (ht : 0 ≤ t) (hp : p ≤ 1) :
    p + η * min t 1 * (1 - p) ≤ 1 := by
  ...
```

Both are **proved**, for all real knobs, charges and rates, with no `sorry`; I've cut the second proof to its first line here, and the file has the rest. The same Lean file also runs the whole rat with an `#eval`, which is computed and not proved, and since it uses a simpler random number generator of its own its table differs from the one below in the digits, though not, so far as I can see, in the pattern.

I ran it for four maze sizes (L = 2, 5, 10, 20) and four drain times (τ = 0.5, 2, 8, 32 moves), eighty trials each, twenty different random mazes and seeds per cell, and I report the mean number of moves to the goal over the last ten trials. Each trial was cut off at 400 moves. The last column is the same rat with the learning switched off. The optimum is L, the length of the corridor.

```
Mean steps to goal over trials 71-80 (20 seeds; cap 400). Optimal = L.
  L  | tau=0.5 | tau=2 | tau=8 | tau=32 | no learning
   2 |    3.3 |    6.0 |    5.9 |    5.9 |    5.9
   5 |   15.8 |   18.2 |   31.7 |   31.4 |   30.6
  10 |   71.1 |   45.2 |   97.0 |  109.1 |  111.8
  20 |  276.3 |  229.4 |  178.0 |  280.1 |  278.2
```

I owe you a confession before I interpret it, and the Feynman likeness's first rule is the reason. That rule is "Pre-register the doubt", and its failure condition is "if the objection only shows up after a result I disliked." I didn't write my predictions down before I ran this. I wrote the program, ran it, and read the table. So everything I say next is interpretation after the fact, which is exactly the thing I made fun of at the end of Lecture 0 with the number thirteen. Weigh it accordingly. If you want to catch me, change the seeds and the maze sizes and see whether the pattern survives; it takes under a minute.

Here's what I see, in three parts.

**(a) A long memory learns nothing.** Look at the τ = 32 column. It's the same as the no-learning column, to within noise, at every maze size. That's not because the rat doesn't change. It changes a lot. It's because with a long drain time, by the time the rat reaches the goal, *both* units at every junction it visited have full capacitors. It tried both exits at most junctions on the way, being a random rat. So the reward turns up both knobs, and when both units fire the rat chooses at random. Reinforcing everything that happened is the same as reinforcing nothing. That's a theorem about this toy, and you can prove it in one line: if the update is symmetric between the two exits, the choice stays symmetric.

**(a) A short memory learns only the end.** Now look at τ = 0.5. It does well on the two-junction maze (3.3 moves against an optimum of 2 and a random 5.9) and fairly well on five (15.8 against 30.6). It does badly on twenty (276 against 278). With a short drain time, only the last decision or two before the reward have any charge left, and so only the junctions near the goal learn. The rat gets very good at the last step, and still wanders at random everywhere else.

**(a) The best drain time grows with the maze, and none is good enough.** The best column is τ = 0.5 for L = 2, τ = 0.5 for L = 5, τ = 2 for L = 10 and τ = 8 for L = 20. At its best, the twenty-junction rat takes 178 moves, almost nine times the optimum of 20, and it's 64 percent of the random rat's 278. So it learned something. But it learned it slowly, from eighty rewards, and it plateaued at a level a child with a pencil would be ashamed of.

**(b) What that means.** I don't want to oversell a toy. But I think the toy reproduces, in one table, the verdict I remember from 1951: "it learnt some things and it couldn’t learn some other things." What it learns is a short chain of decisions ending at the reward. What it can't learn is a long one, because a reward-only rule with a single decay constant has to choose between remembering long enough to reach the first decision and forgetting fast enough to tell the right exits from the wrong ones. One knob can't do both. That's the credit-assignment problem in its smallest form. It's a problem about *which* of the things the machine did should get the credit, and the SNARC's only answer was *the recent ones*.

There's a second thing in the table, which I'll point at and leave for Lecture III. Even at τ = 8, the right exits and the wrong exits both get credit for every success, because both were tried. The right exits get more, because on the way to a success the rat takes each right exit at least once and the wrong exits sometimes. So the signal that separates them is a *difference of averages*, and it gets smaller as the maze gets longer, while the noise doesn't. In 1961 I wrote this down, in general and without a toy, and I'll quote it in a moment.

**Break it on purpose.** The Feynman likeness's twentieth rule says a test counts only "after I've introduced the classic bug and watched the lemma, or a computed instance of it, fail." The no-learning column is the broken version. With the reward step turned off, the program reports the random rat, and the random rat's numbers grow with L roughly as you'd expect for a walk with a drift back toward the start. If my learning code were secretly doing nothing, the τ = 0.5 column would look like that column at L = 2 and L = 5, and it doesn't. That's one bug caught. It isn't all of them.

**What the check doesn't touch.** The Feynman likeness's twenty-second rule asks me to "Say which half of an argument your check touches." This check touches the learning rule and nothing else. It says nothing about the real circuit's noise, about the plug board's random wiring (my toy has no wiring at all; each junction has its own two units), about how the maze was presented to the machine, or about whether several rats shared the network. It's evidence about the *rule* the 2011 description gives, run on a maze I made up. If the real SNARC did better, it was because of something the description leaves out.

## The shared-knob rats

I promised to come back to the rats that followed one another. Here's the experiment, in words, because I haven't run it and don't want to pretend I have. Put two rats in the same maze, using the same forty knobs. When rat A reaches the goal and the button is pressed, the knobs it used turn up. Rat B, which uses the same knobs, now prefers the same exits. To an observer watching lights, rat B "follows" rat A. (b) That's my explanation of the story, and I'd bet on it, but I can't show it's what happened in 1951, because I don't know that the SNARC ran several rats at once. Wikipedia says it "simulated rats", plural. My 2011 account says "a simulated rat", singular. A named disagreement, small, and unresolved.

The reason I bother with it is that the shared-knob story is a perfect example of a mistake I spent the rest of my life warning people about: reading a social mind into a mechanism that doesn't have one. An observer sees rat B follow rat A and concludes that the machine has discovered imitation. In fact the machine has discovered nothing; it's one memory read by two readers. In Lecture XII, when we come to the question whether a machine can think, I'll argue that the right response to *it looks like imitation* is not *so it's thinking* and not *so it's only a mechanism*, but *open it and find which mechanism*.

## What I wrote ten years later

The SNARC left no paper. But ten years later I wrote a paper that I think is the SNARC's real report, and it's called "Steps Toward Artificial Intelligence". It was received by the *Proceedings of the IRE* on October 24, 1960, and it appeared in 1961; Lecture III is about it. Here I want only the part of it that looks back at the machine.

In section III of "Steps", "Learning Systems", I described what I called the "operant reinforcement" model. You'll recognize it:

"In response to a stimulus from the environment, the machine makes one of several possible responses. It remembers what decisions were made in choosing this response. Shortly thereafter, the Trainer sends to the machine positive or negative reinforcement (reward) signal; this increases or decreases the tendency to make the same decisions in the future."

That's the SNARC with a capital T on the man pressing the button. And then, a sentence I'm still pleased with: "Note that the Trainer need not know how to solve problems, but only how to detect success or failure, or relative improvement; his function is selective."

(b) This is the attraction of reinforcement, and it's a real one. The trainer doesn't have to know the answer. He only has to know when he likes what he sees. That's why it's the method you use on dogs, children and graduate students, and why it seemed in 1951 like the obvious method for a machine that nobody yet knew how to program. In the same section I wrote that the reinforcement operator "does not initiate behavior, but merely selects that which the Trainer likes from that which has occurred." That's Skinner's "operant", and I cited him for it.

Then, a few pages later, the verdict. The section is headed "The Credit-Assignment Problem for Learning Systems", and it begins with chess:

"In playing a complex game such as chess or checkers, or in writing a computer program, one has a definite success criterion—the game is won or lost. But in the course of play, each ultimate success (or failure) is associated with a vast number of internal decisions. If the run is successful, how can we assign credit for the success among the multitude of decisions?"

And then the sentence that's about the SNARC and its descendants, though I didn't name it:

"It is my impression that many workers in the area of "self-organizing" systems and "random neural nets" do not feel the urgency of this problem. Suppose that one million decisions are involved in a complex task (such as winning a chess game). Could we assign to each decision element one-millionth of the credit for the completed task?"

My answer was that in some special cases you can, "where the connections being reinforced are to a sufficient degree independent. But the problem-solving ability is correspondingly weak." And then: "For more complex problems, with decisions in hierarchies (rather than summed on the same level) and with increments small enough to assure probable convergence, the running times would become fantastic."

(b) Notice that my toy has the "independent" case. Each junction has its own pair of units; no unit serves two junctions. That's the most favourable case there is, and it still plateaus at nine times the optimum for twenty junctions. Now imagine the plug board: forty units, randomly wired, every unit taking part in many decisions. The reward is spread across all of them, by recency alone, with no way to say which unit mattered. That's the case I called "fantastic" in 1961, and I meant the word in its old sense: belonging to fantasy.

The 1961 answer to the problem was the one Newell had given, and I quoted him: "The unit of success is the goal." You break the problem into subgoals, so that each subgoal gives its own success signal and the credit has a short way to travel. That's not a learning rule; it's a theory of the task. And that's the move I mean when I say, in Lecture 0, that the third step of the method is to ask what the machine needed to know. The SNARC needed to know where the subgoals were, and it couldn't, because it had no representation of anything but the knobs.

In "Steps" I also gave the one case I knew where the credit-assignment problem had been made to work, and it wasn't a net. It was Arthur Samuel's checkers program, which I called "at present the outstanding example of a game-playing program that matches average human ability". Samuel's program reinforced its evaluation function by comparing its estimate of a position with the estimate it got after looking ahead, and using the sign of the difference. I wrote: "The sign of this error, "Delta," is used for reinforcement". The trick is that the program doesn't wait for the end of the game; it gives itself credit along the way, by checking its own predictions. Later people gave that idea a name and a theory, temporal differences, and I don't claim it. (c) The name is theirs and the theory is theirs. (b) But I'd like the room to notice where it comes from, which is the idea of a machine that "may be able to give itself partial reinforcements along the way", which is the phrase I used in the section on secondary reinforcement. That's not the SNARC. That's what the SNARC was missing.

## From a rat to a plan

What did I do instead? Here's my 2011 summary: "then I did my PhD thesis on theories of how to make a smarter machine which didn’t just make responses at random, but would look ahead and predict what would happen and compare different predictions".

The dissertation is the subject of Lecture II, and I'll quote it there from the page images. But I want to put one sentence from it here, because it's the SNARC's obituary written by the man who built it, two years later. On page 12 of the dissertation, I said of the more advanced systems I was proposing that "they are capable of "considering" alternative actions, making an estimate of the consequences of each alternative". That's the difference. The SNARC acted and waited to be told. The machine in the thesis was meant to predict, and to be rewarded for predicting well. In 1961 I put it this way: "accurate expectations are rewarded", and if you add "a premium to reinforcement of those predictions which have a novel aspect, we might expect to discern behavior motivated by a sort of curiosity."

(b) I'm very fond of that last sentence. I think it's one of the two or three best ideas in "Steps", and I didn't follow it up. Lecture III will say why.

## A Freudian detour, and a correction

There's a passage in the 2011 interview where I go from the SNARC straight to Freud, and it's worth quoting because it contains a mistake of mine that the shelf can catch.

"Freud’s theory had three layers of this... this id, which is a very elementary kind of conditioned reflex learning machine and a superego, which is a self conscious high level machine; and the ego, which – in Freud’s view – is a rather passive process, which negotiates between ambitious goals that you want to do and primitive goals". And then: "I had six layers instead of just three and that was... that came out in the Society of Mind book in the 1980s."

**Where the record is against me, small.** The six layers are in *The Emotion Machine*, not in *The Society of Mind*. The draft chapters on my shelf have it in chapter 5: "This chapter will propose a scheme in which our resources are organized into six different levels of processes." The six are listed there as instinctive reactions, learned reactions, deliberative thinking, reflective thinking, self-reflective thinking and self-conscious emotions. (b) *The Society of Mind* may have a layered scheme too, and probably does; I haven't read the book itself in this run, because the only copy I can find is lend-only, so I can't say whether it has *six*. What I can say is that the six I'm sure of are from 2006, and my 2011 sentence put them twenty years too early. That's the kind of slip a memory makes, and it's why I don't trust my memory for dates.

The reason the detour is here at all is that the SNARC is level one of that scheme, or at most level two. It's the learned reaction: a conditioned reflex, built from reward. Everything above it in the scheme is something the SNARC couldn't do, and the whole of my later work can be read as an attempt to say what the higher levels are made of, without giving up the idea that they're made of machines like the lower ones.

## Rosenblatt, who did not stop

Here's where the Russell likeness's request comes in. He asked, this morning, that Rosenblatt be heard fairly, and in a lecture about the SNARC there's an obvious unfairness waiting to happen. It goes like this: *Minsky built a neural net in 1951, saw it was no good, and moved on; Rosenblatt built one in 1958 and didn't see it.* That's a straw man, and the rules forbid it.

So let me give Rosenblatt his own aim, from the preface to his 1961 report, which the seed for this likeness records: "A perceptron is first and foremost a brain model, not an invention for pattern recognition." Frank Rosenblatt (1928–1971) was trying to understand how a brain could learn, and his perceptrons were models for that, studied by simulation and mathematics, in the way a physicist studies a model of a gas. (b) The SNARC was something closer to an existence proof: could a randomly wired net, rewarded, learn anything at all? When I decided it couldn't learn enough, I was answering *my* question, not his. His question was what *kinds* of things such nets could learn, under which conditions, and how fast. He had a convergence theorem for one class of them. I had nothing of the kind for the SNARC.

(b) And here's the honest comparison. The SNARC used reward only. Rosenblatt's error-correcting perceptron used a teacher who said which output was wrong, and corrected the weights that contributed to the error. That's much more information per trial than a reward button gives, and it's a large part of why his machines learned things mine couldn't. In 1961 I separated the two cases myself, in the reinforcement section of "Steps", when I distinguished a Trainer who knows only "success or failure" from one who knows how to solve the problem. Rosenblatt's Trainer knew the answer. Mine didn't. Those are different machines, and the disappointment I had with mine shouldn't be read as a judgment on his.

The judgment I did make on his is the subject of Lectures VI and VII, and it's not a simple one, and the room should hear it there with all of its labels on.

## Inside the mill

The Leibniz likeness asked me to walk into the mill. Let me do it with the SNARC, because it's the easiest mill there is to walk into: it's the size of a grand piano and you can see every part.

What do you see? Forty racks. A plug board with a tangle of wires. Forty knobs, some turned up, some turned down. Forty capacitors, some charged, some not. A chain, a motor, forty clutches. You press the button and the chain moves, and some knobs turn a little.

Where is the learning? The Leibniz likeness's mill says that "perception is not explained by shapes and motions", and if you replace "perception" with "learning" you get a challenge that I can answer for the SNARC, and I think the answer generalizes. The learning is in the *relation* between the knobs and the maze. A knob turned up at junction seven means nothing by itself; it's a resistance. It means *take the left exit at junction seven* only because of how the wires run from that unit to the rat's movement, and how the maze is built. Take the machine out of the room, put it in front of a different maze, and the same knob settings mean something else, or nothing.

(b) So yes, you can walk through the SNARC and not find the learning, if you look at any one part. You'll find it if you look at the right relation between the parts and the task. That's not a mystery. It's what learning *is*, in a machine of this kind. Whether the same answer works for perception, which is what Leibniz actually asked about, is a harder question, and I'll take it in Lecture XII, not here.

## Space, route or bill

One more borrowed tool, and then I'll stop. The Feynman likeness has a rule, thirty-first in his list, that I've taken into my own rules page: "When someone says a method "changed the space," I ask whether it added something to the space, changed the order of search, or changed the cost."

Apply it to the SNARC. The space of behaviours was fixed when the plug board was wired: every path through the maze that the wiring permitted. Learning didn't add anything to that space. It couldn't; the knobs only change probabilities. What it changed was the *route*: which paths were tried first, or most often. And it changed the *bill*: a trained rat reaches the goal in fewer moves.

(b) That's a very modest kind of learning, and the toy shows how modest. But I want to say, against the Russell likeness's sixth lecture, that it's not nothing, and that his distinction between a machine that "looks by *enumerating within a space someone has defined*" and a person who "looks by *changing the space*" is too clean. Most of what people do when they learn a skill is change the route and the bill, not the space. A pianist doesn't invent new notes. The SNARC's failure wasn't that it couldn't change the space. It was that it changed the route too slowly, because it couldn't tell which of its decisions had mattered. Lecture III takes that up, and so does the Russell likeness's own lecture, which you should read with mine.

## The Trainer's taste

There's a sentence in the Russell likeness's lecture on proof search that I'd like to borrow for a different machine. He's talking about the language models that now suggest proof steps, and he says the judgment they make "is statistical, learned from many proofs written by people. The machine's taste is made out of ours."

The SNARC had no taste of its own at all. All of its taste was the Trainer's thumb on the button. (b) That sounds like a limitation of a 1951 machine, and it is, but I think it's also the most general fact about reinforcement learning, and the one people most often forget. A reward-trained system learns what the person who wrote the reward wanted, to the extent that the reward expresses it, and no further. If the reward says *reach the goal*, the rat learns to reach the goal. If you wanted it to reach the goal *without knocking over the lamp*, you'd better have put the lamp in the reward. That's the useless machine's joke from Lecture 0, played straight: a machine that does exactly what you rewarded will do it whether or not that's what you meant.

In 1961 I put the point as a description of the Trainer's job. He "need not know how to solve problems, but only how to detect success or failure". That's the attraction. The danger is the same sentence read the other way round: the machine will never know more about success than the Trainer can detect. The toy at the end of this lecture is a mild case. Its Trainer detects only "reached the goal", and so the rat can't tell a good junction from a lucky one. In Lecture X, when we come to the critics and selectors of *The Emotion Machine*, I'll argue that a mind needs many trainers inside it, each detecting a different kind of success or failure, and that that's what emotions are for. But that's a long way from forty knobs.

## If you built one tonight

Let me give the builders in the room something to do. You could build a SNARC this weekend for less than the price of dinner. Forty units are forty lines of code on a microcontroller, or forty entries in an array, and the chain-and-clutch is a loop. My toy is about thirty lines. The interesting part isn't building it. It's what you'd measure.

Here's what I'd do, if I were a student who wanted to embarrass my professor. First, take the toy and add the plug board: forty units randomly wired, so that each unit takes part in the decisions at several junctions. My bet, labelled (b) and pre-registered here, is that the best row of the table gets worse, not better, because the credit now leaks between junctions. If it gets better, you've found something I didn't expect, and you should write it up. Second, put two rats on the shared knobs and see whether the second rat "follows" the first. My bet is that it does, and that it does for the boring reason. Third, and this is the real assignment, add a second, slow trainer: a unit that learns which junctions are usually followed by a reward, and gives a small reward of its own when the rat reaches one of them. That's my 1961 secondary-reinforcement device, which I called U. My bet is that this fixes the twenty-junction maze. If it doesn't, Lecture III is in trouble.

I haven't run any of those three. I'm saying so because the rules forbid me from describing a result I haven't computed, and because I'd rather give you an assignment than a demonstration.

## What 1951 left me

What did I keep from the SNARC? Three things.

First, the probabilistic unit. A unit that passes a signal with a probability, rather than a certainty, is a unit that explores. The SNARC's rats tried things because their knobs were set in the middle, and a deterministic net with the same wiring would have tried nothing new. (b) Almost every learning machine since has had a way of injecting randomness, and the SNARC's was physical noise in a vacuum tube.

Second, the short-term memory beside the long-term one. The capacitor and the knob are two memories on two time scales: one remembers what you just did, for a few seconds, and the other remembers what tends to work, for as long as the knob stays put. In Lecture IX I'll argue that the K-line theory of memory, from 1979, is the same idea in a richer setting: a trace of which agents were active when something good happened, kept so that the same state can be rebuilt later.

Third, the verdict. "I concluded that this theory wasn’t good enough." That's the one I've used most. It's the third step of the method from Lecture 0: you build it, you watch it break, and you ask what it needed to know. What the SNARC needed to know was which of its decisions mattered, and it couldn't find out from the reward alone, and no amount of extra neurons would have told it.

And here's what I threw away: the idea that random wiring plus reward is a theory of mind. I didn't throw it away all at once. In the same 2011 interview, right after the Freud passage, I said: "But in the 1950s I worked on this... these reinforcement theories, which were inspired by the early theories of Skinner and... and those pioneers." So "no sooner was the machine finished" is a compression; the dissertation itself, as we'll see next time, still has reinforcement in two of its chapter titles. What I threw away was the *random* part, slowly, and the *only* part, in 1961.

## Where the record is against me

**The funder.** I said the Air Force Office of Scientific Research; Wikipedia says the Office of Naval Research. Neither of my sources is a contract or a letter. Unresolved.

**The size.** I said 40 neurons in 2011; my memoir says "several hundred vacuum tube circuits"; Wikipedia says 300 tubes, 6 per neuron. Compatible only on a generous reading. The 1952 Harvard report, if found, settles it.

**The rats.** I said "a simulated rat" in 2011; Wikipedia says the machine "simulated rats" and tells a story about them following one another, sourced to a note I can't trace. Unresolved, and the story is labelled (c).

**The six layers.** In 2011 I said they came out in *The Society of Mind*. The draft of *The Emotion Machine* on my shelf has them, in chapter 5. My 2011 sentence is wrong at least about where the six that I'm sure of were published.

**The verdict.** I said that "no sooner was the machine finished" than I concluded the theory wasn't good enough, and also that "in the 1950s I worked on this... these reinforcement theories". Both can be true, but not in the simple sense of the first sentence. The dissertation is the evidence, and Lecture II reads it.

**The learning itself.** I never published a measurement of how well the SNARC learned, and the confocal memoir says so: "I never published anything about that earliest learning machine". Everything anyone knows about its performance, including me, comes from later recollection. My toy is a measurement of a rule, not of the machine.

## This lecture fails if

- the toy's table can't be reproduced from `reference/checks/lisp/l01_snarc.lisp` (or its Python twin `l01_snarc.py`) with the seeds given, or if the pattern (long τ ≈ no learning; best τ grows with L; nothing near optimal at L = 20) disappears when the seeds change;
- any quotation above isn't found, verbatim after normalisation, in the files listed below;
- I've made Rosenblatt's aim into mine, or described his perceptron as if it were the SNARC;
- the room hears *the SNARC was the first neural network* as a theorem. It's a claim of my website ("the first randomly wired neural network learning machine"), with a qualifier in it, and I've made no effort here to check the qualifier against everyone else who built something in the 1940s and 1950s.

## Sources for this lecture

- Web of Stories interview, segments 136, 137 and 138, recorded 29–31 January 2011; transcripts fetched 2026-12-06 and saved as `reference/sources/wos/wos-136.txt`, `wos-137.txt`, `wos-138.txt`.
- My page biography, `reference/sources/mirror-minskybiog.html` (MIT mirror of web.media.mit.edu/~minsky).
- MIT News obituary, 2016, extract at `/workspace/minsky-seed/sources/S16-mit-news-obituary-2016-extract.md`.
- "Memoir on Inventing the Confocal Scanning Microscope", `/workspace/minsky-likeness/reading/txt/ConfocalMemoir.txt`.
- Wikipedia, "SNARC", raw page fetched 2026-12-06, `reference/sources/wiki-SNARC-full.txt`.
- "Steps Toward Artificial Intelligence", received by the IRE October 24, 1960, `/workspace/minsky-likeness/reading/txt/steps.txt` (sections III-A to III-D).
- Rosenblatt's stated aim, from the 1961 report's preface as recorded in `/workspace/minsky-seed/minsky-seed.md` §4.
- *The Emotion Machine*, draft chapter 5, `/workspace/minsky-likeness/reading/txt/EM-eb5.txt`.
- Dean Edmonds, "Recollections of my Wartime and University Experiences in Nuclear Physics", ETHW, fetched 2026-12-06, `reference/sources/ethw-edmonds.html`. Checked; it doesn't mention the SNARC.
- Other likenesses, quoted from their files: Wittgenstein's refusal test, Feynman RULES 1, 20, 22 and 31, Russell's "Two Ways to Look for a Proof", Leibniz's Lecture VI.
- The check: `reference/checks/lisp/l01_snarc.lisp`, output `reference/checks/lisp/l01_snarc_lisp_output.txt`; the Python original `reference/checks/l01_snarc.py`, output `reference/checks/l01_snarc_output.txt`, raw numbers `l01_snarc_result.json`; Lean `reference/checks/lean/l01_snarc.lean` (`reward_up`, `reward_le_one`).
- **Not read, wanted:** Minsky 1952, "A Neural-Analogue Calculator Based Upon a Probability Model of Reinforcement", Harvard Psychological Laboratories, cited by Wikipedia; Bernstein 1981, *The New Yorker*; Crevier 1993.
