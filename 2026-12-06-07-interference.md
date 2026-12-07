# Lecture VII. Interference

*Frank Rosenblatt's own aim, what he already knew in 1961, what I wrote about his machines before the book and in it, and what the record does and doesn't say about what the book did to the field. Reception is DISPUTED tonight, and it stays disputed at the end.*

**What this lecture establishes.** This is the lecture where I'm on trial, so I'll start with the charge, in the strongest form I know: *Minsky and Papert used theorems about a toy machine to discredit a research programme they disliked, and set neural networks back fifteen years.* That has three parts: what the theorems say, what we intended, and what happened. I'll keep them in the three categories the seed gave me. (a) is theorem. (b) is my judgment. (c) is reception, what the field and its funders did, and every sentence in (c) is DISPUTED unless I say otherwise.

The theorem-first entry tonight is a measurement on Rosenblatt's own architecture, done by tonight's check, `reference/checks/lisp/l07_rosenblatt.lisp`, a Lisp port of `l07_rosenblatt.py`.

*Claim 1.* The class is Rosenblatt's three-layer S-A-R machine with *fixed* random association units, each a threshold of s randomly chosen retina points, with only the A-to-R weights adjustable. That's the book's family 4, "random perceptrons", which the Introduction calls "the form most extensively studied by Rosenblatt’s group". The predicate is parity on six points. The bound: if the fan-in s is less than 6, no number of A-units suffices; with fan-in 6, 128 random units always suffice in my trials. (a) The first half is a consequence of the parity theorem of Lecture VI, since an A-unit that sees s points is a partial predicate of order s; the check confirms it in 240 random draws. The second half is a measurement, compiled.

*Claim 2.* The class is a two-layer network with 2n hidden units trained by back-propagation of errors, the method that revived the field in the 1980s. Predicate: parity on n points. Measurement: 7 to 10 of 10 random starts reach 100 percent for n from 2 to 8. (a) Compiled; a measurement, not a theorem.

*Claim 3.* Connectedness on a 4 × 4 retina, learned from examples. A linear threshold on the pixels gets 85 percent of unseen figures right; one on all pixel pairs, 90.5 percent; a back-propagation network with 64 hidden units trained on 8,000 figures, 97.7 percent; the majority guess, *disconnected*, gets 82.7. (a) Compiled, one retina size, one seed.

(b) Here's why those numbers come first. The charge says the theorems were about a toy. Claim 1 shows they apply exactly to the machine Rosenblatt's group studied most, and Claims 2 and 3 show that a different machine, with learned global hidden units, does what the theorems say the restricted one can't. Both of those facts are true. Whether that makes the book honest or misleading is the question of tonight.

## Rosenblatt's own aim

I promised in Lecture 0 to give Rosenblatt his own aim, in his own words, before I said anything about what the book did to it. Here it is (the ellipses in tonight's quotations from his report mark OCR damage in the scan, not omissions of substance), from the Preface to his 1961 report *Principles of Neurodynamics*, the report version of the 1962 book, which is the closest text I can open.

"For this writer, the perceptron program is not primarily concerned with the … devices for 'artificial intelligence', but rather with investigating the physical structures and neurodynamic principles which underlie 'natural intelligence'. A perceptron is first and foremost a brain model, not an invention for pattern recognition."

And he goes on: "As a brain model, its utility is in enabling us to determine the physical conditions for the emergence of various psychological properties. It is by no means a 'complete' model, and we are fully aware of the simplifications which have been made from biological systems; but it is, at least, an analyzable model."

(b) Read that carefully, because it changes what our theorems measured. Rosenblatt wasn't claiming to have built a machine that recognises patterns. He was claiming to have built a model of a nervous system that's simple enough to analyse, so that you can ask what psychological properties emerge from which physical conditions. A theorem that says *this model can't compute connectedness* is, on his terms, a *result* of the programme, not a refutation of it: it's one of the "physical conditions for the emergence" of a psychological property, determined. If I'd read him in that spirit in 1969, I'd have said so on page 1.

He also names the three reasons for the controversy, and I'll give them as he gives them. "First, was the admitted lack of mathematical rigor in preliminary reports. Second, was the handling of the first public announcement of the program in 1958 by the popular press, which fell to the task with all of the exuberance and sense of discretion of a pack of happy bloodhounds." And: "Third, and perhaps most significant, there has been a failure to comprehend the … in motivation between the perceptron program and the various engineering projects concerned with automatic pattern recognition, 'artificial intelligence', and advanced computers."

(b) I count myself among the people who failed to comprehend the third, at least in public. And I'd like to record that he was funnier about the press than I ever was: "On being asked, 'How is Perceptron performing today?' I am often tempted to respond, 'Very well, thank you, and how are Neutron and Electron behaving?'" A man who writes that in the preface of a technical report knows exactly what's being done to his work by its friends.

And there's a footnote on that page, pointing to my "Steps" paper "for an entertaining statement of the views of the loyal opposition, which includes an excellent bibliography." (b) *Loyal opposition.* That's generous, and it's accurate: we were opponents, and we were in the same parliament. I'll come back to whether I stayed loyal.

The 1961 report says his group's work was supported by the Office of Naval Research's Information Systems Branch, "the Buffalo program since July, 1957". (c) I note it because the same office had supported my own thesis, as the acknowledgments page I quoted in Lecture II says. We were drawing from the same well.

## What Rosenblatt already knew

Now the part of the record that I think is least known and most important. The common story is that Rosenblatt thought his machines could do anything, and that we showed they couldn't. His own report says otherwise.

On the limits of what he called the elementary perceptron, in 1961: "More sophisticated psychological capabilities, which depend on the recognition of topological properties of the stimulus field, or on abstract relations between the components of a complex image, are lacking." And then: "It will be found that most of the weaknesses of elementary … perceptrons are true of all simple perceptrons, and that it is necessary to go to topologically more complicated systems to find performances which are basically more satisfactory."

(b) *Topological properties are lacking.* Connectedness is the central topological property of a figure. Rosenblatt said in 1961, eight years before our book, that his simplest machines couldn't recognise topological properties, and that you'd need "topologically more complicated systems", by which he meant networks with more layers or with cross-connections. What we did in 1969 was prove, for precisely defined classes, what he had observed and said. That's worth something: an observation isn't a theorem. But it isn't a refutation of a man who had said it first.

He also listed the deficiencies of his minimal machines, plainly: "(1) An excessively large system may be required. (2) The learning time may be excessive." And (5): "Ability to separate essential parts in a complex sensory field (analytic ability) is insufficient." And then he claimed, for multi-layer and cross-coupled perceptrons, that "points (1) through (4), in the list of criticisms of minimal perceptrons can be largely or entirely eliminated with a multi-layer or cross-coupled topology", and admitted: "Point (5), however, remains the least understood of the current problems."

(b) So the man had a research programme with a list of open problems, and multi-layer networks at the top of the list. The report's table of contents has a Part III called "MULTI-LAYER AND CROSS-COUPLED PERCEPTRONS", with chapters on four-layer systems. And it has a section called "Back-Propagating Error Correction Procedures".

Here's how he describes it: "The procedure to be described here is called the … error correction procedure' since it takes its cue from the error of the R-units, propagating corrections back towards the sensory… end of the network if it fails to make a satisfactory correction quickly at the response end." And: "The essential feature of the method is a probabilistic procedure for assigning the errors".

Now a named disagreement. The shelf's Wikipedia article on the AI winter says that while it was known that multilayered perceptrons escape the criticism, "nobody in the 1960s knew how to train a multilayered perceptron. Backpropagation was still years away." Rosenblatt's 1961 report has a procedure called back-propagating error correction. (b) Both can be true, and I think both are: his procedure assigns errors to hidden units by a probabilistic rule, not by computing the gradient of an error through differentiable units, which is what the 1980s method does. It's a different algorithm with the same name and the same idea, *send the blame backwards*. He had the idea and not the method that made it work at scale. (c) I haven't read the experiments in that section closely enough to say how well his version worked, and I won't characterise them.

## What I wrote about his machines in 1961

Now my side, and I'll start before the book, because the interference, if there was interference, starts in 1961, in public, in print.

In "Steps", discussing nets like those in my figure 6, I wrote: "The two-layer nets here resemble those of the 'perceptron' proposal of Rosenblatt [22]." And: "But these nets, with their simple, randomly generated, connections can probably never achieve recognition of such patterns as 'the class of figures having two separated parts,' and they cannot even achieve the effect of template recognition without size and position normalization". And a few lines on, of "the complex discrimination, e.g., between one and two connected objects": "Here some kind of recursive processing is required and combinations of simple properties would almost certainly fail even with large nets and long training."

And, of his proposals: "We can find nothing resembling this type of analysis in Rosenblatt [22]."

(b) Look at what kind of claims those are. "Can probably never." "Would almost certainly fail." Those are conjectures, honestly hedged, and they're the conjectures that the book later proved, for diameter-limited and order-limited classes. The 1961 sentences were right about the predicate, connectedness, and right about the restricted machines. "We can find nothing resembling this type of analysis" is a different kind of sentence: it's a criticism of a colleague's method, in a survey that his own report called the loyal opposition's. I'll defend it as fair about the 1958 reference I cited. I won't defend it as a description of everything Rosenblatt did, since the 1961 report, which I didn't have when I wrote "Steps", contains plenty of analysis, including the admission about topological properties.

## What the book says about its own motives

The seed's rule for this is that I state what my own pages say about intent, and let the room judge. Here's what they say.

The Introduction, §0.9.4, describes the climate: "In this setting, Rosenblatt’s [1958] schemes quickly took root, and soon there were perhaps as many as a hundred groups, large and small, experimenting with the model either as a 'learning machine' or in the guise of 'adaptive' or 'self-organizing' networks or 'automatic control' systems." Then: "The results of these hundreds of projects and experiments were generally disappointing, and the explanations inconclusive." Then the motive, in our own words: "Both of the present authors (first independently and later together) became involved with a somewhat therapeutic compulsion: to dispel what we feared to be … the first shadows of a 'holistic' or 'Gestalt' misconception that would threaten to haunt the fields of engineering and artificial intelligence as it had earlier haunted biology and psychology."

(b) *To dispel.* That's an intention to change what other people believed and did. It's not the language of someone who's only proving theorems. So I won't say *we only proved theorems, and had no effect on anyone*. That's one of the two things the seed says I fail on, and it would be false: we meant to have an effect, and we said so on page 20.

And I won't say the other thing either, *we killed the field*, stated as fact, because that's a claim about history and the history is disputed. But I'll say what I think the motive was, and it's the one the Introduction gives: a fear of what I called in Lecture VI the mythological computer, a machine whose powers come from words like *holistic* and *distributed* rather than from anything anyone can analyse. The Introduction says it right after: "The mystique surrounding such machines is based in part on the idea that when such a machine learns the information stored is not localized in any particular spot but is, instead, 'distributed throughout' the structure of the machine’s network."

(b) I still think the fear was justified, as a fear about explanations. *It's distributed* isn't an explanation of anything. Where I was wrong was in thinking that a machine whose knowledge is distributed couldn't *work*. Those are different claims. The first is about understanding, the second about performance, and the networks of the 2010s showed that you can have performance without the understanding I was demanding. Bottou's foreword makes the same point better than I can, and I'll get to it.

What I have seen is §0.3: we chose the name "perceptron" "in recognition of the pioneer work of Frank Rosenblatt." (b) That sentence was meant, and I'd like it read alongside the "therapeutic compulsion" one. Both are true. We admired the man's pioneering and we wanted to stop what we thought was a misreading of it.

Frank Rosenblatt's dates, from the shelf's secondary source: born July 11, 1928, died July 11, 1971, two years after the book. I've found nothing on the shelf about whether he answered the book, and I won't speculate about that or about anything else concerning his death. He could have answered; he was more than capable of it; the record I have just doesn't say.

## The check: Rosenblatt's machine, and the one after it

Now the measurements I put at the door.

```text
A. parity on 6 points, fixed random A-units, only output weights free (feasible draws):
   fan-in 2: N=8:0/20 N=16:0/20 N=32:0/20 N=64:0/20 N=128:0/20 N=256:0/20
   fan-in 4: N=8:0/20 N=16:0/20 N=32:0/20 N=64:0/20 N=128:0/20 N=256:0/20
   fan-in 6: N=8:0/20 N=16:0/20 N=32:0/20 N=64:13/20 N=128:20/20 N=256:20/20
B. perceptron rule on XOR, raw inputs: cycle (weight vector repeats at end of epoch) after 3 epochs; with the order-2 mask x1*x2 added: converged after 8 epochs
C. back-propagation, 2n tanh hidden units, parity, seeds reaching 100%: n=2:10/10 n=3:10/10 n=4:10/10 n=5:10/10 n=6:9/10 n=7:9/10 n=8:7/10
D. connectedness, 4x4, 11506 of 65536 figures connected; test-set majority baseline 0.827
   order-1 linear (least squares): train 0.849 test 0.853
   order-2 features (least squares): train 0.902 test 0.905
   back-propagation, 64 hidden units, 8,000 training figures: train 1.000 test 0.977
```

That's the Lisp's output, and it's the Python's too: every line is the same.

(a) All compiled, with fixed seeds. Let me read them in order, and say what each touches, which is the Feynman likeness's rule 22. And this time I'll put the machines on the board as I go, because tonight of all nights you should be able to see exactly what I built.

Here's one of Rosenblatt's association units, as I've modelled it:

```lisp
(defun random-a-unit (s)
  (let* ((points (np-choice-noreplace *rng* *n* s))
         (weights (loop repeat s collect (if (zerop (np-integers *rng* 0 2)) -1 1)))
         (threshold (+ (np-integers *rng* (- s) (1+ s)) 1/2)))
    (list points weights threshold)))
(defun fires-p (unit x)
  (destructuring-bind (points weights threshold) unit
    (> (loop for p in points for w in weights sum (* w (nth p x))) threshold)))
```

A unit is a list of three things: which `s` of the six retina points it's wired to, chosen at random without repeats; a random weight of +1 or −1 on each wire; and a random threshold, a whole number between −s and s plus a half, so that it's never exactly met. `fires-p` adds up the weighted points and compares. Once made, the unit never changes. That's the crucial thing about family 4: the random wiring is fixed, and only the weights from the units to the response are learned. So the question *can this machine compute parity?* is a linear-programming question about the A-units' outputs, and it goes to the same solver as in Lecture VI.

**A** touches the book's theorem applied to Rosenblatt's family 4. With association units that each see 2 or 4 of the 6 points, *no* number of them, up to 256, lets the output unit compute parity, in any of 240 random draws. That's not luck: an A-unit that sees 4 points is a partial predicate of order 4, and parity on 6 points needs order 6. The theorem says it can't happen, and it doesn't. With A-units that see all 6 points, and enough of them, it always can. (b) So the order theorems aren't about a toy that nobody built. They're exactly about the machine with fixed random first-layer units, which was the form Rosenblatt's group studied most. That's the half of the charge that I think fails.

**B** is Rosenblatt's own learning rule, and I'll write it out whole, because it's short and because it's his:

```lisp
(loop for f in features for target in targets
      do (let* ((fb (append f '(1)))
                (fired (> (reduce #'+ (mapcar #'* fb w)) 0)))
           (unless (eq fired target)
             (setf w (mapcar (lambda (wi fi) (+ wi (if target fi (- fi)))) w fb))
             (incf errors))))
```

Add a constant input of 1 for the threshold. If the unit fired when it shouldn't have, subtract the input from the weights; if it didn't fire when it should have, add it. Do nothing when it's right. At the end of each pass, the program remembers the weight vector, and if it ever sees the same one again after a pass with mistakes, it knows the rule is going round in a circle.

The Lean file `reference/checks/lean/l07_rosenblatt.lean` has the same rule and the same two runs, and decides them:

```lean
def epoch (data : List (List Int × Bool)) (w : List Int) : List Int × Nat :=
  data.foldl (fun (w, e) (f, t) =>
    let s := (List.zipWith (· * ·) f w).sum
    if (decide (s > 0)) != t then (List.zipWith (fun a b => a + (if t then b else -b)) w f, e + 1)
    else (w, e)) (w, 0)
...
theorem rule_on_xor : run xorRaw = .cycle 3 ∧ run xorMask = .converged 8 := by
  decide
```

That's a *decision* by the kernel, on these two cases: the raw rule cycles at epoch 3, and with the mask x₁x₂ it converges at epoch 8, the same as the Lisp and the Python. And the reason it must cycle is a theorem in the same file, the one I showed you in Lecture 0, `xor_not_order_one`, **proved**: no order-1 perceptron computes exclusive or, so there's no solution for the rule to converge to.

**B** touches the convergence theorem's fine print. The elementary perceptron rule on XOR with the two raw inputs cycles: after three passes the weights come back to where they were and will go round forever. Add one order-2 mask and it converges in eight. The convergence theorem was always conditional on a solution existing, and the Introduction's complaint that citing it is "vacuous" was about the size of the bound; but this little case shows the condition itself, the existence of a solution, is the whole question.

**C** is the machine after Rosenblatt's, and here the Lisp has to do some real arithmetic. A network of tanh units, a sigmoid output, and the Adam rule for the steps, a later refinement of the step rule that keeps running averages of each gradient and of its square. Here's the update for one array of weights, from `reference/checks/lisp/networks.lisp`:

```lisp
(dotimes (i (length p))
  (let ((gi (aref g i)))
    (setf (aref m i) (+ (* 0.9d0 (aref m i)) (* 0.1d0 gi))
          (aref v i) (+ (* 0.999d0 (aref v i)) (* 0.001d0 gi gi)))
    (decf (aref p i) (/ (* lr (/ (aref m i) c1)) (+ (sqrt (/ (aref v i) c2)) 1d-8)))))
```

`g` is the gradient, which back-propagation computes by running the error backwards through the layers; `m` and `v` are the two running averages; `c1` and `c2` correct them for starting at zero. Each weight moves by the averaged gradient divided by its typical size, which is what makes the method insensitive to scale. The arrays are declared as double-float arrays, and the inner loops are compiled for speed, because this is arithmetic, and Lisp will do arithmetic fast if you tell it what kind of numbers it has. There's no Lean version of C or D; a trained network is a measurement, and it stays compiled.

**C** touches nothing in our book. It's a two-layer network whose hidden units are adjustable and see all the inputs, trained by back-propagation of errors, the 1980s method. It learns parity on up to 8 points from most random starts. That's a different class of machine, and the parity theorem doesn't apply to it. (b) That's the half of the charge that I think *succeeds*, in a qualified form, and the next section is about why.

**D** needs least squares for the order-1 and order-2 perceptrons, and Lisp hasn't got a library for that either, so the program forms the normal equations and solves them by Cholesky's method, sixteen weights plus one for order 1 and a hundred and thirty-seven for order 2. That's the method a 1960s programmer would have used, and for features that aren't nearly dependent it gives the same answer as the library's more careful method.

**D** touches connectedness, the book's central character, on a retina small enough to enumerate. The book's machines of low order do poorly: 85 and 90.5 percent on unseen figures, against 82.7 for always guessing *disconnected*. The back-propagation network, trained on 8,000 figures, gets 97.7 percent of the other unseen ones right. (b) That's a lot better and it's not perfect. And it's a 4 × 4 retina, where the longest possible path is short; the Feynman likeness's rule 23 says a finite check doesn't see infinity, and connectedness on large retinas is exactly where the theorems say difficulty grows. I don't know from this check how the network's accuracy would scale with the retina, and I'm not going to guess.

## What we believed about the next machine

Now the part I like least. The 1971 progress report, which I've read, has a passage about the very machine the Gamba family describes, a linear threshold function of linear threshold functions, which is what Check C trains:

"Virtually nothing is known about the computational capabilities of this latter kind of machine. We believe that it can do little more than can a low order perceptron. (This, in turn, would mean, roughly, that although they could recognize some relations between the points of a picture, they could not handle relations between such relations to any significant extent.)"

(b) That belief was wrong, and you've just seen one way it was wrong. Check D in Lecture VI, a Gamba-shaped machine, computes parity on 12 points, which no perceptron of order less than 12 can do. So a two-layer threshold machine does far more than a low-order perceptron on the very predicate the book uses as its showpiece. We said "We believe", so it was labelled as a belief and not as a theorem; the next sentence even says that "we cannot understand mathematically the Gamba perceptron very well". But I can't defend the belief. I had in front of me, in my own book's list of families, the machine that would refute it, and I bet against it without a calculation.

(c) The shelf's Wikipedia article on the book quotes that same passage, via Harvey Cohen's web page, and describes the report as "directed at funding agencies". I haven't verified who the report was addressed to; the seed's note on it says the same. If it was addressed to funders, then the belief went to the people who decided where money went. That's the strongest form of the interference charge I know, and it rests on a sentence I wrote, or co-wrote, and on an addressee I haven't confirmed.

The same report gives the judgment about n-layer learning that I quoted in Lecture VI: "We are inclined to suspect that this difficulty is fundamental", followed by "Unfortunately we do not know how to prove anything about this". Honestly labelled, and wrong in practice.

And Olazaran's paper, whose abstract and endnotes are all I have, has a note that belongs here: "Outside the context of the neural-net revival, Paul Werbos's algorithm for multilayer nets was not considered practical by Minsky in the 1970s". (c) I haven't read the Olazaran 1993 chapter it cites, so I can't tell you what I said or when. But I don't doubt it. It fits everything else on this page.

## What happened afterwards: DISPUTED

Now (c), and I'll set the competing accounts beside each other without choosing between them more than the evidence lets me.

**The strong slogan.** The shelf's Wikipedia page on the book quotes a 2018 survey of deep learning for the line "1969: Minsky & Papert show the limitations of perceptron's, killing research in neural networks for a decade". That's the slogan in its pure form. (c) It's a claim about cause, made in a survey's timeline, and I've seen no evidence for it on my shelf beyond the coincidence of dates.

**Olazaran (1996).** His abstract: "I devote particular attention to the proofs and arguments of Minsky and Papert, which were interpreted as showing that further progress in neural nets was not possible, and that this approach to AI had to be abandoned. I maintain that this official interpretation of the debate was a result of the emergence, institutionalization and (importantly) legitimation of the symbolic AI approach (with its resource allocation system and authority structure)." And: "At the 'research-area' level, there was considerable interpretative flexibility." (c) If I read the abstract right, Olazaran's claim is that the proofs didn't settle the matter by themselves; an *interpretation* of them did, and that interpretation won because of who held authority and money. That's neither *the book killed the field* nor *the book had no effect*. It says the book was used. I haven't read the body of the paper, which is behind a paywall, and it's on my NEEDS_BROWSER list.

**Bottou (2017).** His foreword says: "Following the publication of the book, research on perceptron-style learning machines remained unfashionable until the mid-1980s. Funding was no longer forthcoming." Note the word *following*: it's a sequence, not a cause. And he gives a reading of our intentions: "Far from trying to kill this research, they conceived Perceptrons as a first step toward correcting an already fatal flaw." (c) That's generous to us, and it's a reading, and I'd rather you weighed it than took it.

**Papert (1988), as quoted by Bottou.** I haven't read the *Daedalus* article; here's what Bottou quotes. "This story seems to call for a plea of guilty or innocent: Did Minsky and I try to kill connectionism, and how do we feel now about its resurrection? Something more complex than a plea is needed." And Papert says part of the drive came from the fact "that funding and research energy were being dissipated on what still appears to me … to be misleading attempts to use connectionist methods in practical applications." (b) I'd sign that in Papert's form. It admits a motive about funding and research energy, which is an admission that we meant to affect where money went, and it doesn't plead innocent.

**The 1988 Prologue, as quoted by Bottou.** "progress had already come to a virtual halt because of the lack of adequate basic theories." (c) That's our own later account: the field had stalled before the book. It's a self-serving claim, and I'd discount it accordingly, and I haven't read the rest of the Prologue.

**The AI-winter page.** The shelf's Wikipedia article on the AI winter says the term "first appeared in 1984", and dates two winters, "approximately from 1974–1980 and 1987–2000". The events it lists for the first include DARPA's frustration with a speech-understanding programme and the Lighthill report of 1973. It says "Mainstream research into perceptrons ended partially because the 1969 book Perceptrons by Marvin Minsky and Seymour Papert emphasized the limits of what perceptrons could do." (c) *Partially.* And it immediately adds that "nobody in the 1960s knew how to train a multilayered perceptron", which, as I said above, is half right.

**The contemporaries.** The same page on the book reports Block's 1970 review as saying we "study a severely limited class of machines from a viewpoint quite alien to Rosenblatt's", so that the title was "seriously misleading"; and Bernard Widrow as saying our proofs were "pretty much irrelevant", coming a full decade after Rosenblatt's perceptron. Bottou quotes the same Block review praising "the mathematical virtuosity of the authors". (c) So two contemporaries, from inside the field, thought the book was *irrelevant to* neural-net research rather than fatal to it. That's evidence against the strong slogan from an unexpected direction: if the experts thought it didn't apply to them, it's hard to see how it killed them by argument. It could still have hurt them by reputation, with funders who didn't read it. I've once compared the book, says that page, to the Necronomicon, "a book known to many, but read only by a few", and if that's right, the damage, if any, was done by the people who didn't read it.

**Rumelhart and colleagues, 1986**, as that page reports: they claimed to have overcome our problems, and that "their pessimism about learning in multilayer machines was misplaced". (b) On learning in multilayer machines, they were right and we were wrong. I've said so above in our own words.

Here's what I conclude, labelled (b), and I'll stop there. The theorems are true and about specific classes. Our beliefs about the next class were wrong, labelled as beliefs, and sent at least in part to funders. Funding and fashion fell in the 1970s for many reasons, and one of the reasons, on every account I've read, was the way our book was read. Whether it was the main reason, I can't tell you from what's on the shelf, and nobody else can either without the evidence Olazaran collected, which I haven't read.

## What I said in 2011

There's one more piece of evidence, and it's against me. In 2011 I said this about the perceptron work: "one thing that they couldn’t learn was to count the number of objects in a picture." And: "In order to make a machine that can count, you need a machine that has internal loops inside of circular causality and you can’t make a machine that just passes signals from one layer to another, processing them in a kind of linear form." And then: "some rumor started to spread that by reinforcing the machine in a slightly different way, it could overcome these limitations." And: "because of this false rumor, there hasn’t been any further progress in understanding the limitations of neural networks with many layers, but without loops."

(b) Let me take that apart, because there are four claims in it and they aren't equally good.

*Counting the number of objects.* Counting black points is trivial for a perceptron; it's a sum, order 1, like the seesaw. Counting *objects*, connected components, is the connectedness problem in another form. So "count the number of objects" is a fair one-sentence gloss of the book's hardest result, provided the listener knows that *objects* means *connected pieces*. In 2011 I didn't say so.

*You need loops.* That's the serial theorem of Lecture VI in other words: the boundary-tracing machine has a loop, the perceptron doesn't. For the restricted classes, it's right. For networks in general, it's a judgment, and an unproved one.

*A false rumor.* That's the claim I can't defend in the form I said it. The "slightly different way" of reinforcing is back-propagation, and what it overcame was the limitation on *learning in multilayer machines*, not the order theorems. Check C shows a two-layer network learning parity; Check D shows one learning connectedness on a small retina to 97.7 percent. Neither refutes a theorem, because the theorems don't apply to those machines. But neither is a rumor. I conflated *they haven't refuted our theorems*, which is true, with *they haven't overcome the limitations*, which is false for the class of machines they were actually using.

*No further progress in understanding.* (c) I have nothing on my shelf about the theory of deep networks without loops, and I won't say whether there's been progress. Bottou, writing in 2017, says the applications "often rely on deep neural networks for which theory still offers very little guidance". That's partial support for my complaint about understanding and none at all for the "rumor".

So the 2011 passage goes in the record: right about connectedness, right about loops for the restricted machines, wrong to call the multilayer result a rumor.

## Two stories I can't document

In the same interview I told two stories that are often retold. One was about a friend in Italy whose perceptron learned to tell Bach chorales from students' chorales, and turned out to be looking at the "lower right hand corner of the page" (I said "lower left" first, then corrected myself), where the endings differed. The other was about a perceptron trained to find camouflaged tanks in photographs, which got everything right because "the two rolls of film had been developed differently" and it "was just measuring the total amount of light in the scene."

(c) I have no document for either story on my shelf: no paper, no name of the institution, no date. They're my 2011 recollections and I'm labelling them as such. I'll say only that the *lesson* doesn't depend on whether the stories are true: a learning machine finds whatever distinguishes your training sets, and you don't know what that is until you check. I said then, and I'd still say: "But it was very clever of the perceptron to find some way of making the distinction."

And the next segment had a complaint I'll repeat without qualification: "people publish experiments where the machine does succeed in learn… apparently learning something – maybe really learning, perhaps – but they don’t publish failures". Check D in tonight's lecture would have been a failure for the order-2 perceptron, and I've published it.

## Bottou's argument, which is better than mine

The best thing written about the book, of everything on my shelf, is Bottou's 2017 foreword, and I want to give its argument properly, because it explains both why we were right and why we lost, and I couldn't have put it so well.

He starts from programming. "Programming a computer is by essence a very mathematical exercise. The specification of a task lists the mathematical properties that one wishes to see satisfied." Computers excel where tasks "come with clear mathematical specifications" and are worth paying programmers for. Then the crux: "we can determine whether a connectedness recognition program is correct using the mathematical definition of the set of images representing a connected shape (§9.2), but we cannot establish that a program that recognizes cat images is correct in the same way because we lack a mathematical description of the set of images representing a cat."

So there are two ways forward when the specification is missing. One is to build a heuristic specification out of well-defined pieces, connectedness and the like, which is what our book proposed and what I spent the next decades doing. Bottou names the gap in that approach: "although we can conceivably prove that a program fulfills the heuristic specification, this does not guarantee that the program can perform the task of interest." And his verdict on it is four words I'd like on my tombstone if I had to have one: "Almost a proof is no proof."

The other way is to replace the missing specification with data: "a large collection of training images and relying on a learning machine, such as the perceptron, to construct an appropriate predicate." Its reach grows with data and computing power. Bottou dates the tipping point for visual object recognition to 2012, "when a convolutional neural network decisively outperformed all competing approaches", and says the network "was merely a very large variant of the convolutional networks introduced two decades before."

And then the sentence about us: "When they wrote Perceptrons, Minsky and Papert clearly did not anticipate that the mere passage of time would eventually tilt the balance in favor of learning systems. Maybe they simply placed too much trust in human ingenuity, expecting instead that these pesky pattern recognition problems would be solved long before reaching the tipping point."

(b) That's right, and it's the most accurate account of my error that I've read. I didn't think the problems were unsolvable by learning in principle; I thought they'd be solved sooner by understanding. I bet on ingenuity against time. Time won the race for perception. I'd only add that the race isn't over for everything, and that's the subject of Lectures VIII to XII.

Bottou also says something about the order theorems that I wish I'd said in 1969: "when Minsky and Papert prove that no finite-order perceptron can represent the connectedness predicate (§5.2), they state that a finite-order perceptron cannot represent all predicates. Such a result does not necessarily mean that the learning system cannot represent the predicate that tells whether the image represents a cat." And: "a human can easily recognize a cat but has trouble visually determining which of the two shapes shown on the cover of Perceptrons is connected." (b) Exactly. The book chose connectedness because it's mathematically defined, which is what made it provable; and being mathematically defined is exactly what makes it unrepresentative of the problems learning machines were later good at. The theorems were about the predicates we could state, and the successes were on the predicates nobody can state.

He ends with steam: "The steam engine began transforming the world" … "long before the formulation of the laws of thermodynamics." (The break hides a footnote number.) And: "In that sense, Minsky and Papert’s message remains very relevant." (b) I'll accept the comparison on one condition, which is that nobody take it as a vindication. The people who built steam engines without thermodynamics weren't wrong to build them, and the people who said you needed thermodynamics first *were* wrong. What's right in our message is that the theory is still owed. What's wrong is the suggestion, which I made, that you couldn't build until you had it.

## A builder's version

If I were a graduate student tonight and wanted to settle the question at the centre of this lecture, here's what I'd build, and it's a short extension of tonight's check.

I'd take Check D and grow the retina: 4 × 4, 5 × 5, 6 × 6, sampling figures where I can't enumerate them, and I'd track two curves for networks of the back-propagation kind: test accuracy, and the size of network and amount of training needed to hold accuracy fixed. Then I'd do the same for the boundary-tracing serial program, whose cost I know. That gives an exchange-cost curve of exactly the kind the 1967 paper asked for, for the book's own predicate, between a learned parallel machine and a designed serial one.

(b) I don't know what it would show. My prediction, labelled as a prediction, is that the network's cost to hold accuracy grows much faster than the serial program's, because connectedness is a long-range property and the network has to learn every range separately. If the network's cost turned out to grow slowly, that would be a refusal of the judgment I've held since 1961, and I'd want to know. I haven't run it tonight because the box I'm on is shared and loaded, and an honest version needs hours, not minutes. It goes on the list.


## Where we started from the same place

Before the verdict, one more piece of the record, because it changes the shape of the story. Rosenblatt and I didn't start as opponents. We started in the same place, a few years apart.

His 1961 report has a historical chapter, and in it, among the people who'd built learning models before him, is this: "Minsky (Ref. 59) has also devised and analyzed several models capable of learning responses to simple stimuli." (c) I take that to mean the SNARC and the dissertation of Lectures I and II, though I haven't checked what his reference 59 is. And the same chapter puts my name in a list of theorists alongside "Ashby, Uttley, Minsky, MacKay, and von Neumann, among others."

In 2011 I described the first meeting with Papert in the same terms. At a meeting in England, "we both had the… had presented pretty much the same mathematical theory of how a... how a certain neural network could learn. And it was reinforcing the connections between synapses in accordance with such and such set of rules." (c) I don't have the date or the meeting's name on my shelf, and my memory of dates has had a bad week in these lectures.

(b) So the three people at the centre of this lecture had all built, or theorised, reinforcement networks of the same general kind by the late 1950s. Rosenblatt kept going, built the Mark I, and went to multi-layer and cross-coupled machines. I stopped, in the conversion I described in Lecture III, and went to heuristic programs. Papert came to MIT and joined me. The book is, among other things, two people who'd left a road explaining, with theorems, why they'd left it, about a man who hadn't.

(b) That's why I don't accept either of the easy versions. It wasn't a stranger's attack on a field he didn't understand: I'd built the first machine of the kind, in 1951, as the shelf dates it. And it wasn't disinterested mathematics either: it was a defence of a decision I'd made, with the best tools I had, which were theorems. A man defending his own change of direction is the least reliable witness about the road he didn't take. I'd like the students to apply that to me, and then to apply it to everyone who has written about this controversy since, on either side, including the people who left symbolic AI for networks in the 1980s and wrote the history from there. Olazaran's word for what happens then, as his abstract puts it, is a "subsequent rewriting of the official history of the debate."

There's one more thing the shared start explains. The criticisms in the Introduction, the size of the coefficients, the time to converge, the information lost by treating figures as vectors, are criticisms a builder of such machines would make, because they're the problems a builder runs into. I'd run into them with forty neurons. Rosenblatt had run into them with the Mark I, and listed them himself, as deficiencies (1) to (5). The difference between us wasn't over what the problems were. It was over whether more layers and more learning would cure them. He thought they would, for points (1) to (4). I thought they wouldn't. On the evidence of the next sixty years, he was closer to right than I was.

## What the other likenesses would ask

**The Russell likeness** asked about Rosenblatt first, in the reply my likeness wrote earlier, and he was right to make it the first question. I hope I've given Rosenblatt what the seed requires: his own aim in his own words, "first and foremost a brain model"; his three reasons for the controversy; his 1961 admission of the very limits we later proved; his multi-layer programme and his back-propagating procedure. He doesn't need me to make him look good. The record does it.

**The Wittgenstein likeness** would ask what a refusal of my central claim looks like. The claim is that the book's theorems are about the restricted classes and that the reception went further than the theorems. A refusal of the first half would be a theorem in the book bounding multi-layer networks with adaptive hidden units; I don't believe there is one. A refusal of the second would be evidence that funders and researchers read the book accurately, as being about the restricted classes, and cut neural-net funding for other reasons entirely. Olazaran's paper, if I could read it, is where that evidence would be.

**The Gödel likeness** made the three-way separation the rule of my seat, and tonight is the test. Theorems: Check A. My judgments: the 1971 Gamba belief and the n-layer suspicion, both wrong, both labelled. Reception: the five accounts above, none chosen as settled.

**The Feynman likeness** would ask me to state the space, rule 5. Check A's space is fixed random A-units of fan-in 2, 4 and 6, up to 256 of them, 20 draws each. Check C's is parity up to 8 points with 2n hidden units. Check D's is one 4 × 4 retina and one training run. Nothing in tonight's checks says anything outside those spaces. And rule 37, "Find where the choice went": in Check D, the choice of what to look at, which the order theorems say must be global, went into the hidden units, which were learned. That's the whole difference between Rosenblatt's fixed A-units and the 1980s networks, in one sentence: the global choice moved from a random generator into a learning procedure.

**The Leibniz likeness** would note that I've spent a lecture defending the claim that you can't see connectedness from a sum of small views, and then shown a network that nearly does, on a small retina, from hidden units that each see the whole figure. He'd say the mill has larger millers now. I'd agree, and say that the question has moved from *can the millers see it?* to *can we tell what each miller is looking at?*, which is the question of understanding I raised above, and which the networks haven't answered.

**The Aristotle likeness** would ask what the perceptron was *for*, and Rosenblatt answered that in 1961: it was for being a brain model, an analysable one. On those terms our theorems were contributions to his programme. On the terms of the press, which made it a pattern-recognition invention, our theorems were refutations. (b) The tragedy, if there is one in this story, is that the press's terms won, and that I argued on them.

## The verdict I'd return on myself

Let me go back to the charge at the door and answer it in its three parts, so nobody leaves thinking I dodged it with a joke.

*Theorems about a toy machine.* (a) Not guilty, in the narrow sense. The order theorems apply exactly to Rosenblatt's random-perceptron family, as Check A shows, and the diameter theorem to any machine built from local detectors. They don't apply to machines with adaptive hidden units that see the whole input, and the book doesn't claim they do. But (b) the choice of which machine to study was ours, and we chose the one we could prove things about. That's a legitimate mathematical choice. It became an illegitimate rhetorical one when we, and others, let the results about that machine stand in for results about the field.

*To discredit a programme we disliked.* (b) Partly guilty. We disliked what we called the holistic misconception and said we meant to dispel it. Papert, as Bottou quotes him, admits a motive about "funding and research energy". The 1971 report states a belief about two-layer machines that was wrong, and the shelf's secondary source says the report was directed at funders. I didn't dislike Rosenblatt, and I don't think he was the target. I disliked the mythology around his machine, some of which, as his own preface shows, he disliked too.

*Set the field back fifteen years.* (c) Unproven, and I'm the wrong person to try it. The accounts I've read disagree, the best scholarly one is behind a paywall, and the contemporaries who were closest to the work thought the book irrelevant to them. I'll say this much as my judgment: if the field was set back, the setback was done by a reading of the book that the book doesn't support, and I did too little to correct that reading for twenty years. That omission is mine.

That's a split verdict, and I think it's the true one. It's also the verdict I'd want the students to return on any scientist who writes a famous negative result: check the theorem, read the author's stated motive, find the author's private bets, and then look separately, with different evidence, at what the world did with it. Those are four different inquiries, and the slogans collapse them into one. A clean acquittal would need me to forget the 1971 report; a clean conviction would need the history to be settled, and it isn't.

## Where the record is against me

**"We can find nothing resembling this type of analysis in Rosenblatt [22]."** Fair about the 1958 report cited; unfair as a description of his programme, whose 1961 report I hadn't read.

**The 1971 Gamba belief.** "We believe that it can do little more than can a low order perceptron." Wrong; refuted by the book's own parity theorem together with Lecture VI's Check D.

**The n-layer suspicion.** "We are inclined to suspect that this difficulty is fundamental". Wrong in practice; labelled as a suspicion at the time.

**Werbos.** Olazaran's endnote says I didn't consider Werbos's algorithm practical in the 1970s. I haven't read the source; I don't dispute it.

**"Because of this false rumor".** 2011. Wrong to call back-propagation's success a rumor.

**The chorale and tank stories.** Undocumented; my recollections only.

**"Directed at funding agencies".** Whether the 1971 report was addressed to funders is reported by the shelf's secondary source and unverified by me.

**Reception.** DISPUTED, on Olazaran (abstract and endnotes only), Bottou, Papert (as quoted by Bottou), the 1988 Prologue (as quoted by Bottou) and Wikipedia. None of the original Papert article, the full Prologue or Olazaran's body text has been read.

## This lecture fails if

- `lisp/l07_rosenblatt.lisp` doesn't reproduce its saved output, or `l07_rosenblatt.py` doesn't, run with single-threaded numerical libraries as its header says;
- any fixed-random-unit draw with fan-in below 6 represents parity on 6 points (that would contradict the order theorem, and the check);
- I've said the book proves anything about multi-layer networks with adaptive hidden units;
- I've asserted as settled that the book caused, or didn't cause, the decline of neural-net funding;
- I've made Rosenblatt a straw man, implied he couldn't answer, or said anything about the cause of his death;
- I've used *we only proved theorems* or *we killed the field* as statements of fact;
- any quotation isn't in the 1961 report's OCR, *Steps*, the Introduction, the 1971 report, Bottou's foreword, Olazaran's abstract and endnotes, the Web of Stories transcripts, or the shelf's Wikipedia pages, after normalisation.

## Sources for this lecture

- F. Rosenblatt, *Principles of Neurodynamics*, Cornell Aeronautical Laboratory Report VG-1196-G-8 (1961), DTIC AD0256582, OCR at `/workspace/minsky-likeness/reading/txt/DTIC_AD0256582_djvu.txt` (Preface, Ch. 13.3, the deficiencies list and the Part III introduction read). The 1962 Spartan book was not read. The 1958 *Psychological Review* paper: only its first page, via the seed (`S11`); my own fetch of the PDF saved an HTML error page, so it's on the NEEDS_BROWSER list.
- Minsky, "Steps Toward Artificial Intelligence" (1961), `/workspace/minsky-likeness/reading/txt/steps.txt`.
- Minsky and Papert, *Perceptrons*, Introduction (OCR), §0.3, §0.8, §0.9.4.
- Minsky and Papert, "Progress Report on Artificial Intelligence" (1971), `/workspace/minsky-likeness/reading/txt/PR1971.txt`.
- L. Bottou, Foreword to the 2017 reissue, `/workspace/minsky-seed/sources/S10-...txt` (CC BY-NC-ND), including his quotations of Block (1970), Papert (1988) and the 1988 Prologue.
- M. Olazaran, *Social Studies of Science* 26 (1996): abstract and endnotes only, `/workspace/minsky-seed/sources/S14-...md`.
- Wikipedia: "Perceptrons (book)" (`/workspace/minsky-likeness/reading/txt/wiki-perceptrons-book.txt`) and "AI winter" (`reference/sources/wiki-AI_winter.txt`).
- Web of Stories, segments 120–123, `reference/sources/wos/`.
- Check: `reference/checks/lisp/l07_rosenblatt.lisp` (with `linear-programs.lisp`, `networks.lisp` and `random-streams.lisp`), output `l07_rosenblatt_lisp_output.txt`; the Python original `reference/checks/l07_rosenblatt.py`, output `l07_rosenblatt_output.txt`; Lean `reference/checks/lean/l07_rosenblatt.lean` (`rule_on_xor` by `decide`; `xor_not_order_one` proved).
- **Not read, wanted (NEEDS_BROWSER):** Olazaran 1996 body (SAGE, doi 10.1177/030631296026003005) and Olazaran 1993 (Advances in Computers 37); Papert's 1988 *Daedalus* article (JSTOR 20025140); Block 1970 (Information and Control 17); Rosenblatt 1958 PDF; the 1988 Prologue and Epilogue.
