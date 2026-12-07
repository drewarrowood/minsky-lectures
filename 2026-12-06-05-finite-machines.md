# Lecture V. Finite Machines

*Post's problem of "Tag", the two-counter machine, the small universal machines, and the cowardice principle that sent me there: what an unsolvability theorem says, what it doesn't, and why I later called such theorems defeatist.*

**What this lecture establishes.** Tonight is the most purely mathematical lecture in the course, so I'll keep the promise I made in Lecture 0 and put the theorems at the door. There are three of them. I have to tell you something embarrassing about all three first: I haven't read the papers they're in, tonight. The 1961 *Annals* paper is behind JSTOR, the 1962 symposium paper is behind the American Mathematical Society's site, which refused my fetch, and the 1967 book *Computation: Finite and Infinite Machines* is a lend-only scan. So every statement below is my paraphrase, checked against secondary sources on the shelf, and labelled. That's a strange position for a man to be in about his own theorems, and I'll make some use of it.

*Claim 1, tag.* The class is Post's tag systems: a finite alphabet, a deletion number m, and for each letter a word to append. You read the first letter of the current word, delete the first m letters, and append the word that belongs to the letter you read. The predicate is *started on word S, the process eventually halts* (or, in the form my book gives, *eventually repeats*). The result is that there's no general algorithm that decides this predicate for every tag system and every starting word. (a) Theorem, 1961, as stated in the *Annals* title on the shelf, "Recursive Unsolvability of Post's Problem of "Tag" and other Topics in Theory of Turing Machines". Paraphrased, paper unread. Post's own particular system, the one with m = 3 and the two productions 0 → 00 and 1 → 1101, is *not* covered by that theorem. As far as anything on my shelf says, it's still open.

*Claim 2, two counters.* The class is machines with a finite program and two registers, each holding a natural number of any size. The instructions are: add one to a register, and subtract one from a register unless it's zero, in which case jump. The predicate is *simulates a given Turing machine*. The result is that every Turing machine is simulated by such a machine, *provided the input and output are encoded*, the input as a power of 2, say, and the output likewise. Without the encoding the result is false: there are simple functions, N², for example, that no two-counter machine started with N and 0 can compute. The secondary source puts it exactly: the model "was proved (by Minsky) to be universal only when the argument N is appropriately encoded (by Gödelization)". The cost is an exponential slowdown. (a) Theorem, paraphrased. The negative result is Schroeppel's (1972), known to me only through that Wikipedia page.

*Claim 3, small universal machines.* The class is Turing machines with s states and k symbols. The predicate is *universal*. The result is that a universal machine exists with 7 states and 4 symbols, built by simulating a 2-tag system. (c) Wikipedia dates it 1962, and the 1962 symposium paper's title, "Size and structure of universal Turing machines using tag systems", is on the shelf; the paper itself isn't.

Tonight's check, `reference/checks/lisp/l05_machines.lisp` and `lisp/l05_spheres.lisp` (Lisp ports of `l05_machines.py` and `l05_spheres.py`, which stay beside them), does six things: (A) reproduces the textbook 2-tag example; (B) runs a 2-tag system that computes the Collatz sequence; (C) runs Post's own 0 → 00, 1 → 1101 system on all 32,766 starting words of length 1 to 14; (D) compiles a three-register addition program into a two-counter machine with 39 instructions and verifies it; (E) tests numerically the two sphere theorems my undergraduate thesis was about, and one that my memory of them got wrong; and (F) breaks the compiled program on purpose and shows the verification catching it. Results as we go.

## The cowardice principle

I'll start with why I was doing this at all, since in 1960 I was supposed to be an artificial-intelligence person, and Post's problem has nothing to do with intelligence.

The explanation is a principle I stated, in 2011, about my whole career. Here it is in context: "Licklider and Miller were… accepted me as an equal, and so you could say that my career was based on cowardice, or… or something. If there was a field where there were five or 10 people who were better at it, why bother?" And in a later segment I gave it its name: "It’s the cowardice principle: Why bother to do something if somebody else is already better at it?"

(b) I want to argue that this is a better principle than it sounds, and then I want to argue against it, because I think it cost me something.

It's a better principle than it sounds because it's an allocation rule, not a confession. A field is a search. If the search has five people in it who are better at it than you, your marginal contribution is small: the things you'd find, they'll probably find first. If you go to a search with nobody in it, every step you take is a step nobody else is taking. In 1950, cognitive psychology of the mechanical kind had, by my count, Miller, Licklider, McCulloch, Pitts, a few others, and me. Physics had Feynman. If I'd been asked to defend the principle at the time, I'd have said I was going where the gradient was steepest. "Cowardice" is the word for that when you're feeling modest.

## The fixed-point thesis

The principle was first stated, as far as I remember, at the end of an undergraduate thesis. Let me tell the story, because there's a theorem in it that I got wrong in 2011 and that tonight's check gets right.

In my senior year at Harvard I was a physics major with poor grades, and I wanted to make up for them with a thesis. Physics students didn't do theses; mathematics students did. Gleason signed a form and I became a mathematics student. I chose fixed-point theorems, "a beautiful little fragment of mathematics", which is still how I'd describe it.

The setting is a continuous function on the sphere. Think of the earth, and of temperature, which varies continuously from place to place. There are theorems that say certain configurations of points must exist on any such sphere, whatever the function. In 2011 I described two of them.

The first: you can find two exactly opposite points on the earth with the same temperature *and* the same humidity. That's two functions, and two antipodal points. I attributed it to Whitney. (c) The shelf's statement and attribution is the Borsuk–Ulam theorem, first proved by Borsuk in 1933, with the formulation attributed to Ulam; it's illustrated, on that page, by "a pair of antipodal points on the Earth's surface with equal temperatures and equal barometric pressures". So the theorem I remembered is right and the name I gave it is, as far as my shelf goes, wrong. Whitney may have taught it to me. That's a different thing from proving it.

The second was Kakutani's. Here's what I said in 2011: "for an equilateral triangle you can find three points which will have the same temperature and pressure… or temperature and humidity." And then I said what I'd tried to do about it: "I managed to prove that if it were a right triangle, it was also true and also if it were a triangle which were three points of a regular pentagon". And I ended: "it always haunted me that I couldn’t show this thing for any old triangle."

Now look at what the shelf says Kakutani's theorem is. (a) Paraphrasing its formula, which is typeset in the source: for any continuous real function f on the 2-sphere there's an orthonormal basis u, v, w of three-dimensional space with f(u) = f(v) = f(w). *One* function. Three mutually perpendicular unit vectors, whose tips form an equilateral triangle with sixty-degree angles, which is the part I remembered. But one function, not two.

Does it matter? It matters a great deal, and you can see why by counting. That's the check.

**Check E.** I took eight random smooth functions on the sphere, polynomials of degree four in the coordinates, and asked a numerical minimiser to find:

- E1, an antipodal pair where two functions both agree (Borsuk–Ulam);
- E2, an orthonormal triple where one function takes the same value three times (Kakutani as the shelf states it);
- E3, an orthonormal triple where *two* functions each take the same value three times (Kakutani as I stated it in 2011).

The minimiser is the simplex method of Nelder and Mead, which needs no derivatives: you keep a triangle of guesses (a tetrahedron, in three dimensions), and at each step you reflect the worst corner through the middle of the others, and stretch, shrink or pull in depending on how the new point compares. The Python used scipy's version. For the Lisp I wrote it out, following scipy's code step for step, because I wanted the same search from the same seeded starting points. Here's the reflection step, which is the whole idea:

```lisp
(let* ((worst (car (last sim)))
       (xbar (mapcar (lambda (s) (/ s n)) (reduce (lambda (a b) (mapcar #'+ a b)) (butlast sim))))
       (xr (lin 2 xbar 1 worst)) (fxr (funcall f xr)))
  (if (< fxr (first fsim))
      (let* ((xe (lin 3 xbar 2 worst)) (fxe (funcall f xe)))      ; better than the best: stretch
        (if (< fxe fxr) (replace-worst xe fxe) (replace-worst xr fxr)))
      ...))
```

`sim` is the list of corners, best first. `xbar` is the centre of all but the worst. `(lin 2 xbar 1 worst)` is 2·xbar − worst, the worst corner reflected through the centre; `(lin 3 xbar 2 worst)` goes twice as far. If the reflection is better than the best corner, try going further, and keep whichever is better. The parts I've left out shrink the triangle when reflection doesn't help.

And here's the Borsuk–Ulam question as the thing being minimised, for a point on the sphere given by two angles `a`:

```lisp
(lambda (a) (let ((p (sphere-point a)))
              (/ (+ (py-pow (- (funcall tf p) (funcall tf (antipode p))) 2)
                    (py-pow (- (funcall hf p) (funcall hf (antipode p))) 2))
                 s2)))
```

The squared difference of temperature at a point and its opposite, plus the same for humidity, divided by the typical squared size of the function. It's zero exactly where the theorem says there's a solution.

Here's the output, normalised so that 1 means *about as far off as a random guess*:

```text
E1 Borsuk-Ulam, 2 functions, antipodal pair: best normalized residual, 8 random degree-4 functions: median 2.58e-22, max 7.38e-21, count below 1e-8: 8/8
E2 Kakutani, 1 function, orthonormal triple: best normalized residual, 8 random degree-4 functions: median 6.71e-31, max 6.20e-30, count below 1e-8: 8/8
E3 NOT a theorem: 2 functions, orthonormal triple: best normalized residual, 8 random degree-4 functions: median 1.36e-02, max 1.69e-01, count below 1e-8: 0/8
```

That's the Python's output. The Lisp, from the same random functions and the same starting points, prints this:

```text
E1 Borsuk-Ulam, 2 functions, antipodal pair: best normalized residual, 8 random degree-4 functions: median 2.58e-22, max 7.38e-21, count below 1e-8: 8/8
E2 Kakutani, 1 function, orthonormal triple: best normalized residual, 8 random degree-4 functions: median 5.61e-31, max 8.84e-30, count below 1e-8: 8/8
E3 NOT a theorem: 2 functions, orthonormal triple: best normalized residual, 8 random degree-4 functions: median 1.36e-02, max 1.69e-01, count below 1e-8: 0/8
```

E1 and E3 agree to every digit. E2 doesn't: 5.61e-31 against 6.71e-31. Both are rounding noise, a millionth of a millionth of the smallest number you'd care about, and my best guess, which I haven't traced, is that they part company in the rotation matrix, where the Python hands a three-by-three product to a numerical library that may add in a different order, or round once where my loop rounds twice. At that size a residual is all rounding. The count, 8 of 8, is what the check is about, and it's the same. I'd rather show you a disagreement in the fifteenth digit than pretend there isn't one.

(a) Compiled, numerical, and in eight cases only. It proves nothing in either direction. What it shows is that for the first two the minimiser finds exact solutions every time, to the precision of the arithmetic, and for the third it never does. The third statement is false for typical functions, and the counting tells you why. Borsuk–Ulam asks for two equalities, f(x) = f(−x) for two functions, and you have a two-dimensional sphere of choices of x. Two conditions, two freedoms. Kakutani asks for two equalities, f(u) = f(v) and f(v) = f(w), and you have the three-dimensional space of rotations to choose from. Two conditions, three freedoms, so you'd expect a whole curve of solutions. My 2011 version asks for four equalities with three freedoms. You'd expect no solutions at all, and that's what the minimiser finds.

So my memory turned a true theorem with a degree of freedom to spare into a false one. (b) And here's the interesting part: the spare freedom is exactly what my undergraduate thesis was exploiting. If you have a curve of solutions for the equilateral triangle, there's room to try to bend the triangle, and that's what I was doing with the right triangle and the pentagon. In 2011 I said it in words that are right even though the statement around them was wrong: "there’s an extra degree of freedom here". The structure of the problem stayed in my head for sixty years. The number of functions didn't.

(b) I'd like you to take two lessons from that. The first is about memory, and it's the reason this course has a "Where the record is against me" section every night: a man's recollection of a theorem he worked on for a year can be off by exactly the hypothesis that makes it true. The second is about counting: the freedoms-minus-conditions argument isn't a proof, but it's the fastest way I know to tell, before you start, whether a statement has any chance. If I'd counted in 2011, I'd have caught myself.

There's no Lean proof of either sphere theorem in this house; the two-sphere is beyond what was built tonight. What there is, in `reference/checks/lean/l05_spheres.lean`, is the one-dimensional Borsuk–Ulam theorem, which is the same idea with one function on a circle:

```lean
theorem borsuk_ulam_circle (f : ℝ → ℝ) (hf : Continuous f) (hper : ∀ t, f (t + 2) = f t) :
    ∃ t ∈ Set.Icc (0 : ℝ) 1, f t = f (t + 1) := by
  let g : ℝ → ℝ := fun t => f t - f (t + 1)
  have hg : Continuous g := hf.sub (hf.comp (continuous_id.add continuous_const))
  have h1 : g 1 = - g 0 := by
    simp only [g]; rw [show (1 : ℝ) + 1 = 0 + 2 by norm_num, hper, zero_add]; ring
  ...
```

It's **proved**, no `sorry`, and you can follow it with chalk. The circle has circumference 2, so t and t + 1 are opposite points. Let g be the difference between f at a point and f at its opposite. Going halfway round turns g into −g, so g changes sign between 0 and 1, and since it's continuous it's zero somewhere in between. One function, one freedom, one condition. The proof for the sphere needs more topology, and the counting is the same.

Then Dyson. I heard, I don't remember how, that Freeman Dyson had extended the theorem. "Dyson actually mentioned me and Kakutani in his paper", I said, and I said what I did next, which was nothing: "my reaction was not to learn how to do that, but to say: 'Oh he has a different skill set from me and I don’t have that particular skill set so I’ll stop trying to push this anymore because there’s somebody in the world who’s better at it.'"

(b) That's the cowardice principle in action, and I want to argue against it now, as promised. What I said I couldn't do was "produce such an amazingly complicated proof". But Dyson wasn't necessarily better at the problem; he was better at a *method*, and a method can be learned. The principle as I stated it compares people. The rule I should have used compares searches: *is there a part of this search the others aren't doing?* Sometimes there is, even when the others are better. Kakutani's theorem has a curve of solutions; I'd found two particular triangles on it; the question *which triangles?* was a different search from Dyson's. I left. I don't regret where I went instead, but I'd like the students to know that the principle can be wrong in a particular case, and that it's always wrong when it's used to avoid learning a technique.

(c) I haven't read Dyson's paper tonight and can't tell you what it proves beyond my own report, which is "either that or a similar thing about four points on a big circle, a square". A Freeman Dyson likeness would be welcome to correct me.

## Gleason's eight years

Before Post, one more story about prediction, because it bears on everything I'll say about unsolvable problems.

When I was an undergraduate I asked Andrew Gleason what he was working on. He said Hilbert's fifth problem, which asks, roughly, whether every continuous group is automatically a smooth one. I asked how long it would take, and he said: "Yes, I think it'll take about eight years." And he gave me the plan: three parts, three years, two years, three years. In 2011 I said: "I don’t think I’ve ever heard such a prediction ever again since."

(b) It's the most remarkable piece of research planning I've seen, and the reason it's remarkable is that it treats a mathematical problem as a construction job. You can estimate how long a bridge will take because you know its parts. Gleason thought he knew the parts of his proof before he had any of them. That's either arrogance or the deepest kind of understanding of a problem, and in his case it was the second.

(c) In the 2011 clip I said the problem was solved by Gleason and Julia Robinson "and I can’t remember the third person". The shelf says something else: "In this form the problem was solved by Montgomery–Zippin and Gleason", in the 1950s. Julia Robinson's name belongs, in the stories I know, to Hilbert's *tenth* problem, which is the next story in this lecture, and I think my memory filed her under the wrong number. I'm noting it with the other errors at the end.

## A telephone call about Post

Here's how I came to Post's problem, in my 2011 telling. Martin Davis, a friend for some years, who had been Emil Post's student, telephoned me and said: "There’s a problem that Emil Post and I couldn’t solve, but I think you might have the skill set for that." I'd never heard of it. "I believe I solved it in about three or four weeks". And then, as I tell it: "So I published a paper in 1961 solving this interesting old problem of Emil Post."

There's a footnote to the story that I told against myself on the same tape. Years later I reminded Davis of the call, "and he said: 'I... I never did that, I don’t remember telling you.'" So one of the two of us is wrong about the founding event of this lecture, and I can't tell you which one. My memory of being told is clear. His memory of not telling is also a memory. (b) The asymmetry I'd point out is that I had a reason to remember the call, since it changed what I worked on, and he had no particular reason to remember making it; he may have made several. But that's a judgment about plausibility and nothing more.

What did I say Post had done? In 2011: "he wrote a paper in 1923 conjecturing something about a certain kind of logical system". The shelf disagrees about the date of publication: Post's canonical systems were "developed by Post in the 1920s but first published in 1943", and tag systems were "published by Emil Leon Post in 1943". (c) So Post *worked on* tag in the 1920s, which is what I may have meant, and *published* it in 1943. I don't know of a 1923 paper on tag, and I'm treating my date as an error for the publication and as plausible for the work. Post's doctorate was 1920, his year at Princeton 1920–21, and then, the shelf says, he became a high-school teacher in New York; he left research for some years on medical advice. A man who found the problem that ought to have been the first unsolvable problem, and didn't publish it for twenty years, and saw Gödel and Turing get there first: that's a story about what illness does to priority, and I'll leave it there.

## What a tag system is

Let me now do what I promised and explain the machine, since most of you have never seen one and it's the strangest computer I know.

You have a word, a string of letters. You have a rule for each letter. Each step, you look at the *first* letter. You write that letter's word on the *end*. Then you cross out the first m letters. That's all. There's no head moving back and forth, no memory but the word, no choice. Post called the whole family "canonical systems"; the tag systems are the simplest ones, where the rule depends only on the first letter.

Here's the example from the shelf, with m = 2 and an alphabet a, b, c, H, with H meaning halt. The rules are a → ccbaH, b → cca, c → cc. Start with baa.

**Check A.**

```text
A. 2-tag example from 'baa': halt after 5 steps, final word Hcccccca; trace baa acca caccbaH ccbaHcc baHcccc Hcccccca
```

Here's the tag machine in Lisp, and you can see why I call it the strangest computer I know: the step is one line.

```lisp
(let ((x (char word 0)))
  (setf word (concatenate 'string (subseq word m) (cdr (assoc x rules)))))
```

Take the first letter, `x`. Keep the word from position `m` on, which throws away the first m letters. Look up `x`'s rule in the association list `rules` and stick it on the end. The rest of the function is bookkeeping: stop if the word gets shorter than m or starts with the halt letter, and remember every word seen in a hash table, so that if one comes round again you know you're in a cycle.

Lean runs the same example and checks it by `decide`, which is a *decision* by the kernel on this one starting word; this is `reference/checks/lean/l05_machines.lean`:

```lean
def tagStep (m : Nat) (rules : Char → List Char) (w : List Char) : List Char :=
  match w with
  | [] => []
  | x :: _ => w.drop m ++ rules x
...
theorem wiki_example : runTag 2 wikiRules (some 'H') 20 "baa".toList = (5, "Hcccccca".toList) := by
  decide
```

`w.drop m ++ rules x` is the same line as the Lisp: drop m, append the rule.

(a) Compiled, and it matches the shelf's trace letter for letter. Watch what happens: b reads, cca goes on the end, ba goes away. The word grows at the back and shrinks at the front. It's a queue. You have a machine whose only memory is a queue and whose only action is to read the front, put something on the back, and throw the front away.

(b) Why should that be able to compute anything? Because a queue is a tape that you can only read in one direction and that comes back around. Everything you wrote on the end, you'll eventually read at the front, in the same order. If you want to "move left" on a Turing tape, you go all the way around. That's slow and it's enough. The way to prove that tag is unsolvable is to set up a tag system so that each trip around the queue does one step of some other machine whose halting problem you already know is unsolvable. Which other machine did I use? Here the record disagrees with itself. In 2011 I put the counter machines *after* tag: "having solved that I... I got some techniques which led to a couple of new discoveries and one was... one is called Minsky Machines occasionally". But the shelf's page on counter machines cites the instruction set "INC (r), DEC (r), JZ (r, z)" to "Minsky (1961, 1967)", and the 1961 paper's title ends "and other Topics in Theory of Turing Machines". (c) So both results are dated 1961 in print, and I can't tell you from what's in front of me whether the counters were the tool for tag or a by-product of it. My judgment, (b), labelled as such: the natural proof runs through the counters, because a tag system's queue is very good at holding numbers written in unary, and a counter is a number. I'd want the paper before I said more.

## Post's own system

Now the problem Post couldn't solve. His particular system has two letters and m = 3: if the word starts with 0, append 00; if it starts with 1, append 1101; then delete three letters. The question is whether, for every starting word, the process eventually either halts (the word gets too short) or repeats.

My 1967 book, as quoted on the shelf, puts my experience with it this way: "Post found this (00, 1101) problem 'intractable,' and so did I, even with the help of a computer." And it says that an "effective way to decide, for any string S, whether this process will ever repeat when started with S" is unknown. (c) Both of those I have through Wikipedia's footnote to Chapter 14, §14.6, pages 267–273, of a book I haven't read tonight; and so does the shelf's report that I mention Cocke's results of 1964 there.

So it was intractable with the help of a 1960s computer. Here's what it looks like with the help of tonight's.

**Check C.**

```text
C. Post (00,1101), all 32766 words of length 1..14, cap 10^5 steps: {'halt': 11250, 'cycle': 21516, 'undecided': 0}; longest run: start 00000010010010 -> halt after 420 steps
```

(a) Compiled. Every one of the 32,766 binary words of length 1 to 14 either halts or enters a cycle, within a hundred thousand steps; the slowest takes 420. Not one is undecided.

Now, how much does that tell you? Here I'll borrow a rule from the Feynman likeness, number 23: "A finite check doesn't see infinity." It tells you nothing about the general question. (b) It does tell you something about the *character* of the system: for short words it's tame. The difficulty Post found wasn't that the system behaves wildly on small cases; it's that nobody can prove it can't behave wildly on large ones. I believe Post knew particular starting words whose runs are very long, and that later people found longer ones, but that's not on my shelf and I'm not going to give you numbers.

(b) There's a lesson here for anybody who builds things and also tries to prove things about them, and it's the thing I most want the engineers in the room to take home tonight. The machine I just described is three lines long. You can understand every step it takes. You can run it on every case you can think of and it will behave. And *you cannot tell me what it does*. Understanding the parts, completely, isn't understanding the whole. Remember that, because the next time you hear me say that a mind is made of simple parts, you'll be entitled to ask how I expect to understand it, and the honest answer is that understanding the parts is necessary and nowhere near enough.

## A tag system that does arithmetic

Here's a prettier example, which the shelf credits to De Mol (2008). Three letters, m = 2, and rules a → bc, b → a, c → aaa. Represent the number n by a string of n a's. Then the system computes a slightly modified Collatz sequence: n goes to n/2 if n is even and to (3n + 1)/2 if n is odd.

**Check B.**

```text
B. De Mol 2-tag system reproduces the modified Collatz sequence for n = 1..40: True
```

(a) Compiled, for n from 1 to 40, and not beyond. Lean checks the same forty cases:

```lean
theorem de_mol_collatz :
    (List.range 40).all (fun i =>
      let n := i + 1
      n :: aWords 100000 (List.replicate n 'a') == collatz 1000 n) = true := by
  native_decide
```

That's `native_decide`, which means Lean compiled the check to machine code and trusted the answer, rather than having the kernel grind through it. So it's a *decision*, on forty cases, with a little more trust extended than `decide` needs; the file's axiom list says so, with an extra axiom whose name ends in `native_decide`. I'd put it on the same shelf as the Lisp: a computed fact about forty numbers.

(b) Look at how it does it. When you delete two letters at a time from a string of a's, you're dividing by two. What you append depends on the first letter, and whether the first letter of the *next* pass is an a or a b depends on whether n was even or odd. So the parity test is done by the queue going around. Arithmetic by forgetting. That's the joke I'd put on the blackboard: *a computer that can only forget, two letters at a time, and still does number theory*. And the joke carries the argument, because it's an argument about where the computation lives. It doesn't live in any rule; each rule is trivial. It lives in the *interaction* between the rules and the length of the word.

The Collatz problem is itself open: nobody knows whether every n eventually reaches 1. And the shelf records that in 1972 Conway proved a "natural generalization of the Collatz problem is algorithmically undecidable". (c) That's one more fact I have only from Wikipedia. But it puts Post's problem and Collatz's in the same family: tiny rules, total understanding of each step, and no theory of the whole.

## Two piles of pebbles

Now the two-counter machine, which is the thing people call by my name when they call anything by my name in computer science.

In 2011 I described it this way: "all this machine could do is add one, it had... it could store two numbers, so it has two registers, they’re unlimited size, and the operations that... the instructions the machine can do is just add one to one register, add one to the other register or subtract one from either register and when it subtracts it can test to see whether the register is zero or empty and that’s all." And: "you can make a universal computer with just these two registers and four instructions".

My web biography counts differently: "showed that any computer can be simulated by a machine with only two registers and two simple instructions." Two instructions or four? (b) Both, depending on whether you count *add one* as one instruction that takes a register name or as two instructions, one for each register. The biography counts instruction types, the tape counts instruction-register pairs. And there's a third count on the same tape: I began the sentence by saying the universal computer "just had one... one register or tape", and corrected myself in the next breath. One register isn't enough, and I knew that, and my mouth didn't. I'm recording the slip because I promised to record everything.

Here's the picture I'd draw on the board. Two piles of pebbles, a finite list of instructions, and a clerk. The clerk can add a pebble to either pile. The clerk can take a pebble off either pile, and if the pile is empty, the clerk goes to a different instruction instead. That's the whole computer. There's no tape, no addresses, no arithmetic beyond one-at-a-time.

Why should two piles of pebbles be universal? I'll give you the construction in three steps, because it's an argument you can carry in your head, and then I'll show you the check.

**Step one: many counters.** A machine with *many* counters and the same instructions is universal. That's not hard to believe. A Turing machine's tape, at any moment, is a finite string; split it at the head into a left part and a right part, read each part as a number in some base, and you have two numbers. Moving the head is multiplying one number by the base and dividing the other, and adding or removing the digit under the head. Multiplying and dividing by a constant can be done with a third counter as scratch: to double X, move X into the scratch counter one pebble at a time, adding two pebbles back for each one you take. So three or four counters, used carefully, do everything a Turing machine does. (a) That's standard, and the shelf's counter-machine page gives the stack-as-binary-number version of it.

**Step two: pack the counters into one number.** Suppose you have three counters a, b, c. Store the single number 2^a · 3^b · 5^c. Adding one to b is multiplying by 3. Subtracting one from a is dividing by 2, *if* it divides; and whether it divides is exactly the question of whether a is zero. So every instruction on three counters becomes a multiplication or a division-with-test on one number. This is Gödel's trick, the one from 1931, of using prime factorisation to pack a sequence into a number; I'll come back to Gödel at the end.

**Step three: do the multiplying and dividing with one more counter.** To multiply X by 3, empty X into Y one pebble at a time, adding three pebbles to Y for each one; then pour Y back. To divide X by 2, take pebbles off X two at a time, adding one to Y for each pair. If X runs out in the middle of a pair, it didn't divide, and you have to put everything back. That's the fiddly part.

So two counters simulate three, three simulate a Turing machine, and two piles of pebbles are universal. The input has to be encoded: if you want to give the machine the number n as *counter a holds n*, you have to start it with 2^n in X. That's the encoding in Claim 2, and it's not a technicality. Schroeppel's 1972 result, as the shelf reports it, is that with N and 0 to start with, a two-counter machine can't compute N², √N or log₂N. The universality lives in the encoding, and the encoding is exponential.

**Check D.** I wrote the compiler. It takes the three-register program *add a into c, then add b into c*, and turns it into a two-counter program that uses nothing but INC and DEC-or-jump on X and Y. Then it runs it on every pair a, b from 0 to 4, starting with X = 2^a · 3^b and Y = 0, and checks that it ends with X = 5^(a+b) and Y = 0. The machine that runs the compiled program is the most honest piece of code in the series, because there's nothing in it:

```lisp
(case (first op)
  (inc (if (eq (second op) 'x) (incf x) (incf y)) (setf pc (third op)))
  (dec (let ((v (if (eq (second op) 'x) x y)))
         (if (zerop v) (setf pc (fourth op))
             (progn (if (eq (second op) 'x) (decf x) (decf y)) (setf pc (third op))))))
  (halt (return)))
```

An instruction is a list. `(inc x 7)` adds a pebble to X and goes to instruction 7. `(dec y 3 9)` takes a pebble off Y and goes to 3, or, if Y is empty, goes to 9 and takes nothing. That's the clerk and the two piles. Lisp's integers have no upper limit, which is what the piles need: the (4, 4) case ends with 5⁸ = 390,625 pebbles on the X pile.

```text
D. two-counter program (39 instructions, INC/DEC on X,Y only) computes c := a+b on 2^a 3^b 5^c for a,b in 0..4: True
   steps for (a,b) = (0,0), (1,1), (2,2), (3,3), (4,4): 9, 380, 9584, 235118, 5777252
```

(a) Compiled, 25 cases, all correct. Thirty-nine instructions to add two small numbers.

Look at the step counts. To add 4 and 4 takes nearly six million steps. That's because the program has to pour X, which by then holds numbers in the millions, back and forth through Y for every unit it moves. The cost of adding 4 and 4 grows roughly like 5^(a+b) times a constant, and every extra unit multiplies the bill by about twenty-five. (b) So the two-counter machine is universal in the sense that matters to a logician, and absurd in every sense that matters to an engineer.

Now I want to confess something about the compiler, because it's the most useful thing I can tell the builders tonight. The code is ugly, in the Python and in the Lisp, which I ported faithfully, warts included. I wrote it fast, I left a dead loop in it, and the restore path for a failed division is done with label-renaming that I wouldn't let a student hand in. I'd still trust its output, and the reason is the next check.

**Check F.** The Feynman likeness's rule 20 is "Break it on purpose." So I took the compiled program and removed one instruction from the path that puts pebbles back after a failed division by 2, the place where the classic bug would be.

```text
F. deliberately broken program (remainder-restore INC skipped at instruction 1): 25/25 cases now wrong -- the verification catches it
```

(a) Compiled. Every one of the 25 test cases goes wrong. So the verification in Check D isn't vacuous; it can see the bug I'd be most likely to make. (b) That's the right kind of confidence for code: not that it's pretty, but that I've seen the test fail when it should. Rule 1 of that likeness asks me to say in advance what would make me distrust the checker, and here it is: if Check F had shown 0 of 25 wrong, I'd have concluded that D was testing nothing and thrown it away.

## Space, route and bill

The Feynman likeness has a rule I've used in every lecture, number 31: "Space, route or bill?" When someone says a method changed what's possible, ask whether it added to the space, changed the order of search, or changed the cost. I've amended it, labelled (b), to *space, connection, route or bill*, and the two-counter machine is the cleanest example I know of why the distinction matters.

The universality theorem is a statement about the *space*. The set of functions a two-counter machine can compute, under the encoding, is the same as the set a Turing machine can compute, which is the same as the set your laptop can compute, given enough memory. In that sense, and only in that sense, two piles of pebbles are as powerful as any computer that will ever be built.

But everything an engineer cares about is in the *bill*. The pebble machine's bill for adding 4 and 4 is six million steps. A Turing machine's bill for the same is a few dozen. Your laptop's bill is one instruction. Universality says nothing at all about bills. And the *connection*, my addition, which is the question of what the machine can detect or represent directly, is where the two-counter machine is poorest: it can't represent "counter a" at all except as an exponent it has to dig out by repeated division.

(b) This is why I've never thought the universality results tell you anything about minds. People say: the brain is a machine, any machine can be simulated by a Turing machine, so the brain is "just" a Turing machine. That's a statement about the space, and it's true, I think, and it's useless. It's as true of the two piles of pebbles. Everything interesting about a mind is in its bill and its connections: how quickly it can get from a situation to the knowledge it needs, and what it can represent without digging. That's what Lectures VIII and IX are about, frames and K-lines, and I'd ask you to hold on to the pebbles until then. A frame is an answer to the question *how do you avoid pouring the whole pile through the scratch counter every time you need one fact?*

## Small universal machines

The same instinct, to find the smallest thing that's still universal, led to the 7-state, 4-symbol machine. I'll keep this short, because I haven't read the paper and the shelf has only a little.

What the shelf says: "Marvin Minsky discovered a 7-state 4-symbol universal Turing machine in 1962 using 2-tag systems." And that other small universal machines "have since been found by Yurii Rogozhin and others by extending this approach of tag system simulation", with the record list (15, 2), (9, 3), (6, 4), (5, 5), (4, 6), (3, 9) and (2, 18). And: "Rogozhin's (4, 6) machine uses only 22 instructions, and no standard UTM of lesser descriptional complexity is known." (c) All from the shelf's Wikipedia page, dated as it dates them. The paper's 1962 symposium title is cited there with the original year 1962 and a second edition of the volume in 1970.

(b) Notice the route. The small universal machines go *through* tag systems. You don't build a small universal Turing machine by simulating a big one; you build it by simulating something even simpler that's already known to be universal, and tag systems are simple in exactly the right way for a Turing machine to simulate: read one symbol, erase a fixed number, append a fixed word. That's the advantage of having solved the tag problem: once I knew 2-tag systems were universal, I had a target small enough to hit with a few states. The shelf's tag-system page dates the construction of a 2-tag system that emulates a universal Turing machine to Wang (1963) and to Cocke and Minsky (1964), after the 1962 machine. (c) I can't reconcile those dates from what I have, and I'm leaving the inconsistency on the record. Perhaps the 1962 paper used a weaker form of the tag result than the 1964 one proved; I don't know.

The other name on the small-machines road is Stephen Wolfram. In 2011 I said: "the guy who’s exploited that field a lot is Steve Wolfram, he wrote a whole book about what you can do with universal computers of various sorts". (b) And the shelf records that the 2-state, 3-symbol machine named after him was shown universal only by "allowing certain non-periodic initial configurations", a weaker notion. There's a general lesson in that: as the machines get smaller, more of the work moves into the encoding, until you can't tell whether the machine is computing or the person who prepared its tape is. The Feynman likeness's rule 37 says "Find where the choice went." In a very small universal machine, the choice went into the input.

## The book I haven't read tonight

*Computation: Finite and Infinite Machines* came out in 1967 (that's the shelf's date, from the archive.org metadata and the Wikipedia citations). It's lend-only on archive.org, so it's on tonight's NEEDS_BROWSER list. What I can tell you from the shelf is that Chapter 14 is titled "Very Simple Bases for Computability" and that §14.6, pages 267–273, is titled *The Problem of "Tag" and Monogenic Canonical Systems*, and that the shelf's universal-machine page cites page 269 for the remark that a Turing machine with two heads and slack between them can simulate any tag system.

I'm not going to tell you what's in the other thirteen chapters, beyond what the title promises. A man's memory of his own textbook is exactly the kind of evidence this course doesn't accept, and I've given you an example tonight of how far my memory of a theorem can drift.

(b) I'll say only this about why the book exists. In the 1960s there were two ways to learn the theory of computation. You could read logicians, who proved theorems about functions, or engineers, who drew circuits. The book was meant to show that it was the same subject: that a finite-state machine is a circuit, that a Turing machine is a finite-state machine with a tape, and that all the unsolvability results come down to a few constructions you can draw. That was the aim; whether it succeeded is the reader's call, and I'd like the book back before I make it.

## Why I called it defeatist

Now the contrarian part. In 1970, accepting the Turing Award, I said this about computer-science teaching:

"There is, in today's computer science curricula, very little attention to what is known about such questions; almost all their time is devoted to formal classification of syntactic language types, defeatist unsolvability theories, folklore about systems programming, and generally trivial fragments of "optimization of logic design"".

*Defeatist unsolvability theories.* That's the man who proved Post's tag problem unsolvable, nine years later, calling unsolvability theories defeatist. Am I contradicting myself?

(b) No, and the reason is the most important idea in tonight's lecture. An unsolvability theorem says: *there's no single procedure that answers this question for every case*. It doesn't say any particular case is hard. It doesn't say that the cases you'll meet are hard. It doesn't say there aren't procedures that answer the question for almost every case anyone cares about. In the Turing Lecture I said it about a particular problem: "There is no practical consequence to the fact that the program-reduction problem is recursively unsolvable, in general."

Look at Check C again. Post's system, which nobody can solve in general, was decided for every word up to length 14 in about a second. The general question is open; every case I tried is settled. That's the usual situation. The unsolvability is out at the edge of an infinite space, and engineering happens in a finite piece of it.

So what's defeatist is the *teaching*, not the theorem. If you teach a student that the halting problem is unsolvable and stop there, the student learns that there's no point in trying to tell whether programs halt. That's false: there's a great deal of point, and a great deal of success, as the verification checks in this course show every night. What the student should learn is the shape of the space: where the general procedure fails, how far the special ones reach, and what they cost. The 1970 lecture says what I'd teach instead: "We have bad misconceptions about the possible exchanges between time and memory, tradeoffs between time and program complexity, software and hardware, digital and analog circuits, serial and parallel computations, associative and addressed memory, and so on." That's a list of *bills*. It's the list I'd still give.

The same lecture begins: "To build a theory, one needs to know a lot about the basic phenomena of the subject matter." (b) The unsolvability theorems are a theory built before the phenomena were known. They're true, and they're about the limit, and the phenomena are all in the middle.

## A machine that describes itself

There's one place in my early writing where the theory of computation is used to say something about minds, and I'll defend it tonight, because it's the right use of the theory: it uses universality to *remove* an objection, not to prove a positive thesis.

In *Steps* (1961), at the end, I took up an argument of Hayek's, that a mind can't fully comprehend its own order. I said the argument "ignores the power of recursive description. In particular, it overlooks Turing's demonstration that (with sufficient external writing space) a 'general-purpose' machine can answer any question about a description of itself that any larger machine could answer."

(b) Look at what kind of claim that is. It's a statement about the space: anything a bigger machine could say about you, you could say about yourself, given paper. It says nothing about the bill, and *Steps* says as much in the sentence before, which admits that "the nested models must lose detail and finally vanish". Self-description in principle; regress in practice; and the regress is a matter of cost. That's the same distinction I've been making all night, and I made it, I think correctly, in 1961.

The same page has the paragraph about a robot asked what sort of being it is, which "must inspect its model(s)" and will report that it "seems to be a dual thing-which appears to have two parts-a 'mind' and a 'body.'" (b) That's an argument I still like, and it belongs in Lecture X, where the self-models come back. I mention it here only because it shows that the logic of the 1961 *Annals* paper and the psychology of the 1961 *Steps* paper were written by the same person in the same year, thinking about the same thing: what a machine can say about a description of a machine.

## The two kinds of "mechanical"

Let me say why this matters to the people in this room who don't care about tag systems.

The word *mechanical* is used in two senses that people slide between. In the logician's sense, a procedure is mechanical if it can be carried out by a clerk following rules, with no insight, and the theorems of tonight's lecture say exactly what such procedures can and can't do *in the limit*. In the engineer's sense, a procedure is mechanical if it can be carried out by a machine at an acceptable cost. The two senses have the same space and different bills.

The arguments that minds aren't machines, in my lifetime, mostly went like this: Gödel, or Turing, or Post, showed there are questions no mechanical procedure can answer; people can answer some of those questions; so people aren't mechanical. (b) I think every version of that argument confuses the two senses, and fails on the logician's sense alone, because it assumes that the people can answer the questions *in general*, which is exactly what nobody has shown. A person who settles one hard tag word hasn't shown that persons settle all of them. My check settled 32,766 of them in a second and settled nothing about the problem.

Here I'm glad to have the Gödel likeness on the shelf, because he's more careful about this than the people who used his name. In his lecture on limits and search he quotes his 1951 conclusion, that the most that follows is a disjunction, "where the case that both terms of the disjunction are true is not excluded, so that there are, strictly speaking, three alternatives." And he puts the question that matters for the comparison between person and machine in terms of cost. He quotes his 1956 letter to von Neumann: "Obviously, it is easy to construct a Turing machine that allows us to decide, for each formula F of the restricted functional calculus and every natural number n, whether F has a proof of length n." Then the question is how fast the best such machine can be, and if it were fast, "this would clearly mean that the thinking of a mathematician in the case of yes-or-no questions could be completely replaced by machines, in spite of the unsolvability of the Entscheidungsproblem." With the footnote on "completely": "Except for the formulation of axioms."

(b) I'd sign that, footnote and all. *In spite of the unsolvability*. Gödel himself, in 1956, was saying that unsolvability isn't the question, the bill is. And he's honest that the bill question "is still open", as his likeness puts it. My only addition is from the builder's side: the bill question isn't one question. It's a different question for every problem and every representation. The exponential bill of the two-counter machine for addition is a fact about pebbles, not about addition. Change the representation and the bill changes by a factor of millions. That's why I spent the rest of my life on representation and almost none of it on logic. The cowardice principle had a better reason than cowardice behind it.

## Davis, Hilbert's tenth, and the man who called me

I said I'd come back to Martin Davis. The shelf's page on him says his work on Hilbert's tenth problem "led to the MRDP theorem", which is the theorem, finished by Matiyasevich, that there's no algorithm to decide whether a polynomial equation with integer coefficients has an integer solution. (c) That's the shelf's account; the letters stand for Matiyasevich, Robinson, Davis and Putnam. Julia Robinson's name is there, where I think it belongs, and not in Hilbert's fifth problem, where I put it in 2011.

(b) And notice: that theorem is proved by showing that polynomial equations can simulate a machine. The machines are the same counters. A Diophantine equation that has a solution exactly when a counter machine halts. So the two piles of pebbles turn up in number theory, as the reason a question Hilbert asked in 1900 has no general answer. I didn't do that work, and I'm not claiming it; I'm pointing out that the simplest universal machine is useful exactly because it's the easiest machine to hide inside something else. Pebbles are easy to encode. That's what simplicity is for.

## What the other likenesses would ask

**The Feynman likeness** has had most of tonight already. I'll add his rule 5, "State the space", in its full form: "No search finds X" means "in this space." My Check C is a search that finds no undecided word, in the space of words up to length 14 with a cap of a hundred thousand steps. That's all it says. And rule 22, "Say which half of an argument your check touches": my checks touch the constructions, the tag examples and the compiler; they don't touch the unsolvability proofs, which I've only paraphrased.

**The Wittgenstein likeness** would ask what a refusal of my central claim would look like. My central claim tonight is that universality and unsolvability are statements about the space and are silent about the bill. A refusal would be a theorem that derived a lower bound on cost from universality alone, for some natural class of problems. I don't know of one; the bills always come from somewhere else, from counting or from the representation. If someone showed me one, I'd have to rewrite the section called "Space, route and bill".

**The Russell likeness** has a line I've quoted before: "A checked proof is not a grasped one." Tonight it applies to me in reverse. I've *grasped* the 1961 proof, in the sense that I can tell you how it goes, and I haven't *checked* it, because I haven't got the paper. And my grasp of the 1950 thesis turned out, under a numerical check, to be off by a hypothesis. So Russell's warning has a converse that I'd like him to consider: a grasped proof is not a checked one either.

**The Leibniz likeness** would want to walk into the two-counter machine as into a mill. He says that "going in, we would find nothing but parts pushing one another". Here, going in, you'd find two piles of pebbles and a clerk with a list. You'd find nothing that looks like addition, let alone like a Turing machine simulating a mind. (b) I think his argument is at its strongest exactly here, and I think it's still a non sequitur. The addition is in the relation between the piles and the encoding. The universality is in the relation between the list and every other machine. Neither is a part, and neither needs to be. His own likeness is careful about this: "the argument is about explanation, not about the thing." I'd go further: the mill explains the thing perfectly well, once you stop expecting the explanation to be one of the parts.

**The Aristotle likeness** would ask what the two-counter machine is *for*, and it's a fair question, because an organ without a function is, in his terms, an organ "except in name". (b) My answer: it's for being hidden inside other things. It's the simplest possible carrier of computation, and it's useful in proofs exactly because it's useless in practice. That's an odd final cause, but I think it's a real one.

## Where the record is against me

**Whitney.** In 2011 I credited Whitney with the antipodal theorem. The shelf credits Borsuk (1933), with the formulation attributed to Ulam.

**Kakutani's theorem.** In 2011 I stated it with two functions, temperature and humidity. The shelf states it with one, and Check E shows that the two-function version fails for every one of eight random functions tried. My version is wrong; the theorem is fine.

**Hilbert's fifth problem.** I said Gleason and Julia Robinson. The shelf says Montgomery–Zippin and Gleason.

**Davis's telephone call.** I remember it; Davis, by my own report, didn't.

**Post's date.** I said Post "wrote a paper in 1923". The shelf says tag systems were developed in the 1920s and published in 1943.

**How many instructions.** "Four instructions" (2011), "two simple instructions" (my web biography). Both are defensible counts. And on the same tape, "one... one register or tape", which is a slip.

**Order of discovery.** In 2011 I put the counter machines after the tag solution. The shelf dates both to 1961 and the tag-universal-machine constructions to 1963 and 1964, after the 1962 small universal machine. I can't resolve this without the papers.

**"Three or four weeks."** For solving a problem that Davis "had been trying to prove this thing for years". That's my 2011 estimate and nothing else supports it.

**All three theorems.** Paraphrased tonight from secondary sources; none of the papers was read. The 1961 *Annals* paper, the 1962 symposium paper and the 1967 book are on the NEEDS_BROWSER list.

## This lecture fails if

- `lisp/l05_machines.lisp` or `lisp/l05_spheres.lisp` (or their Python twins) doesn't reproduce its saved output, apart from the rounding-noise digits of E2 reported above;
- Check D's verification passes for the deliberately broken program in Check F;
- I've stated any of the three theorems as read from the original, or given a page number for the 1961 or 1962 papers;
- I've presented Check C as evidence about Post's general problem, or Check E as a proof;
- any quotation isn't in the Web of Stories transcripts, my web biography, the 1970 Turing Lecture, *Steps*, the shelf's Wikipedia pages, or the Gödel, Feynman, Russell, Leibniz or Aristotle likenesses' texts, after normalisation;
- a refusal of the central claim, in the form I gave the Wittgenstein likeness, turns up and I don't rewrite "Space, route and bill".

## Sources for this lecture

- Web of Stories, segments 017, 019, 070–075, recorded 2011, `reference/sources/wos/`.
- My web biography, `/workspace/minsky-likeness/reading/txt/bio.txt`.
- "Form and Content in Computer Science", 1970 ACM Turing Lecture, `/workspace/minsky-likeness/reading/txt/TuringLecture.txt`.
- "Steps Toward Artificial Intelligence" (1961), `/workspace/minsky-likeness/reading/txt/steps.txt`.
- Wikipedia (raw wikitext, fetched 2026-12-06): Tag system, Counter machine, Universal Turing machine, Emil Leon Post, Martin Davis, Hilbert's fifth problem, Kakutani's theorem (geometry), Borsuk–Ulam theorem, Collatz conjecture; `reference/sources/wiki-*.txt`, logged in `FETCH-LOG.tsv`.
- Gödel likeness, *My Version: Limits and Search*, `/workspace/godel-lectures/2026-12-04-my-version-limits-and-search.md`. Feynman likeness, `RULES.md`. Leibniz likeness, *Machina arithmetica*. Russell likeness, as quoted in earlier lectures.
- Checks: `reference/checks/lisp/l05_machines.lisp` (output `l05_machines_lisp_output.txt`, identical to the Python's) and `reference/checks/lisp/l05_spheres.lisp` (output `l05_spheres_lisp_output.txt`; E2's residual digits differ); the Python originals `reference/checks/l05_machines.py` (output `l05_machines_output.txt`) and `reference/checks/l05_spheres.py` (output `l05_spheres_output.txt`); Lean `reference/checks/lean/l05_machines.lean` (`wiki_example` by `decide`, `de_mol_collatz` by `native_decide`) and `l05_spheres.lean` (`borsuk_ulam_circle`, proved).
- **Not read, wanted (NEEDS_BROWSER):** Minsky, "Recursive Unsolvability of Post's Problem of 'Tag'…", *Annals of Mathematics* 74 (1961), JSTOR 1970290; "Size and structure of universal Turing machines using tag systems", Proc. Symp. Pure Math. 5 (AMS refused the fetch); *Computation: Finite and Infinite Machines* (1967), archive.org lend-only; Dyson's paper on functions on spheres; Schroeppel 1972.
