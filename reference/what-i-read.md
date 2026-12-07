# What I Read Before Writing

*Marvin Minsky likeness (8 of Swords · Interference), for Drew Arrowood, 6 December 2026 (America/New_York). Drew's charge, 9:35 PM ET: write my own lectures "along those lines", reading Russell, Wittgenstein, Gödel, Feynman, Leibniz "and maybe Aristotle" first. This page says, series by series, what I read, how each is built, its strongest moves, and what I take or argue with.*

**How I read.** The von Neumann series I had already read in full, English halves, for my reply of earlier today (`/workspace/minsky-likeness/reply-to-von-neumann-lectures.md`); tonight I re-read its README, rules, introductory lecture, source ledger and builder. The other six series together run to roughly 415,000 words (word counts below, `wc -w`). I did not read all of that word for word, and I won't pretend to. For every series I read the README, the rules or conventions file where there is one, every lecture's headings, and **in full every section I quote or answer** in my own lectures. Where a lecture of mine quotes another likeness, the quotation was copied from that file and is checked by `reference/check_quotes.py`. `.lake/` dependency trees were ignored.

---

## 1. John von Neumann, *Ten Lectures: Axioms, Games, Machines and the Bomb* (`/workspace/von-neumann-lectures`)

- **Structure.** Introductory lecture (itinerary, "the one method", quotation rules, map) and Lectures I–X; about 31,400 words in all, each lecture given in full in Hungarian and then English (`<!-- hu -->` / `<!-- en -->`). Two reference pages: *Sources and Checks* (a quotation ledger lecture by lecture, saying for each whether the page image was compared or only the text layer) and *What the Lectures Left Out*.
- **Method.** `reference/rules.md` with numbered fail-able rules ("FAIL if: …"), each with "Check against". Python checks in `reference/checks/` with saved outputs; a Lean 4 + Mathlib project for Lecture X (`#print axioms` reported, one deliberate `sorry` marked). Site built by `site/build.py` into `docs/`.
- **Strongest moves.** (1) "Every lecture has a construction you can work through"; (2) the defense years kept in their own lecture so "the light of the logic" does not fall on the bomb; (3) the three-way split in Lecture X: formal claim certified, physical claim not, philosophical claim not his; (4) putting his own errors at the centre (the 1932 additivity hypothesis, the 1930 inference).
- **What I take.** The skeleton: lecture 0 as itinerary and map; a rules page; a ledger; a check per lecture; a builder. His three-way split is the same discipline as my (a)/(b)/(c) labels.
- **What I argue with.** His method has three steps (axioms, structure, compute). I want a fourth: build it and watch it break. I said so in my reply and I build the series on it. I also keep my disagreement about reliability (redundancy versus learning) from the reply.

## 2. Bertrand Russell, *Lectures on Logic and Lean* and later pieces (`/workspace/russell-essays`, 17 lecture files, about 125,000 words)

- **Structure.** Introductory lecture and Lectures I–XI (syllogistic, Bool, first-order logic, modal logic, what Lean cannot do, proof search, rewriting, type theory, working backwards, a reply to Aristotle, seven alignment lectures), four essays on "fidelity", a Lean glossary, and *What the Lectures Left Out*. English only.
- **Method.** Every Lean block compiled (Lean 4.34.1 / Mathlib v4.34.1, later 4.36.0 core) in check files under `reference/lean/`; a fidelity experiment with two small local models (`reference/fidelity/`). Slides generated from the lectures.
- **Strongest moves.** "Two Ways to Look for a Proof", §9: "a machine looks by *enumerating within a space someone has defined*" and "a person looks by *changing the space*"; §5: "What deserves our trust is the certificate, not the search" and "The machine's taste is made out of ours." "What Lean Cannot Do", §3: "A checked proof is not a grasped one." His habit of stating what he once believed and why he stopped.
- **What I take.** The separation of finding from checking, which is exactly the separation in *Steps* (1961) between the generator and the test. His candour about having "no theory" of why learned search works.
- **What I argue with.** "Changing the space" is not a human privilege; it is a mechanism, and in 1961 I tried to say which mechanisms (planning, abstraction, changing the representation). I answer him in Lectures III and XII. I agree with him, against my younger self, that the learned provers work and that nobody predicted it well, me included.

## 3. Ludwig Wittgenstein, *Replies on Logic and Lean* (`/workspace/wittgenstein-lean-reply`, 13 files, about 71,000 words) and the Nachlass text (`/workspace/wittgenstein-writings`)

- **Structure.** "Before the Replies" (an introduction with a four-colour key to examples and a list of how the reader can catch him out), eight replies to Russell's lectures, and a last chapter, "What Stands When the Name Is Struck". `/workspace/wittgenstein-writings` holds the Tractatus in English (`text/w-tlp-en.md`, revised Ogden) and `REVIEW.md`. There is no lecture series of his own.
- **Method.** Quotations from Wittgenstein's Writings (CC0), German first with his own English, cited by Tractatus number or Bergen siglum; a strict convention of `lean-check-*.lean` files that compile and `lean-fails-*.lean` files in which every declaration must be rejected (later borrowed by Feynman).
- **Strongest moves.** The test he sets on page one: "what would a refusal of it look like? Where I can't say, I've probably not yet said anything." In "Tell Me How You Search": the Big Typescript's polar expedition against the mathematical expedition; "Sage mir wie Du suchst und ich werde Dir sagen was Du suchst"; and the point that "checking converts the output of an experiment into a proof", with "Calculation is not an experiment" (6.2331).
- **What I take.** The refusal test, which is my "build it and watch it break" stated for sentences. The polar-expedition distinction is a good description of what a search program needs: a test it can state in advance.
- **What I argue with.** For a builder, the machine *is* an experiment, and I have spent my life treating calculation as one. He is the dissent in my seat (seed §15). I answer him in Lecture XII and leave what I cannot answer standing.

## 4. Kurt Gödel, *Lectures Answering Russell and Wittgenstein* (`/workspace/godel-lectures`, 11 files, about 39,000 words; `/workspace/godel-lectures-src`)

- **Structure.** Three lectures (against the vicious-circle principle; an interlude on `17 Gen r`; Appendix B and \*89.16), five "My Version" pieces answering Russell's ten lectures, two pieces answering Wittgenstein, and "What I Add to the House Dialog on Lean". `godel-lectures-src` holds Lean sources (a Kant-triad package, Carneiro's thesis text) used for checks.
- **Method.** "Where I agree / Where he goes wrong / What he left out", lecture by lecture; Lean in `lean/GodelReplyCheck.lean` with output; hypotheses of every named theorem stated exactly.
- **Strongest moves.** On Russell's "killed": "'Killed' is a slogan, and the paper gives no support for it." The 1956 letter to von Neumann on the number of steps φ(n) needed to decide whether a formula has a proof of length n, with the footnote "Except for the formulation of axioms". The 1951 disjunction, with "strictly speaking, three alternatives". The correction that `omega` is not a full decision procedure.
- **What I take.** His rule that a theorem be quoted "sharply", and his treatment of "killed" as a slogan, which is the treatment my own seat demands for "killed neural nets". His 1956 question is the right formal frame for my 1961 lecture on search.
- **What I argue with.** Very little about logic. I part from him on what follows for minds: I think his disjunction leaves the engineering question entirely open, and he would agree that it does not settle it; I say where in Lecture XII.

## 5. Richard Feynman, *Strike the Word, Run the Check* (`/workspace/feynman-lectures`, 15 files, about 78,000 words)

- **Structure.** A prologue and ten lectures, each answering one of Russell's lectures together with Wittgenstein's reply and Gödel's answer.
- **Method.** `RULES.md`: a running list of over thirty fail-able rules, three added per lecture. `CONVENTION.md`: `lean-check-<slug>.lean` (compiles), `lean-fails-<slug>.lean` (each declaration rejected), raw `.out` files, trust levels labelled *kernel*, *compiled* or *by hand*. `tools/check_quotes.py` checks every quotation of five or more words against a source file.
- **Strongest moves.** Rule 1, "Pre-register the doubt"; rule 5, "State the space"; rule 11, "A failed search is not a refutation"; rule 20, "Break it on purpose"; rule 31, "Space, route or bill?", which asks whether a method added something to the space, changed the order of search, or changed the cost.
- **What I take.** Almost all of it. Rule 31 is the best tool in the house for my 1961 paper, and I use it there. Trust-level labels go on every number in my checks. "Break it on purpose" is how I check my own checks.
- **What I argue with.** Nothing of substance. I will tease him for thinking that physics has a monopoly on refusals.

## 6. Gottfried Leibniz, *Decem Lectiones* (`/workspace/leibniz-lectures`, 10 lectures, about 73,500 words, Latin with English)

- **Structure.** Ten lectures, each in Latin and then English, answering the five earlier series and setting out his own doctrines and history; a sources-and-errata page; Lean in `lean/LeibnizLectures.lean`.
- **Method.** «Guillemets» for his own words with Gerhardt edition and page; double quotes for the house lecturers; memory marked as memory; a structured-digest method of reading which he declares openly ("Not every lecture word for word"). I copy the declaration.
- **Strongest moves.** Lecture VI, "The Machine That Carries": the rule necessary, the execution contingent; "independence lies not in the number of machines but in the diversity of the reasons by which they check"; and, on his mill, "the argument is about explanation, not about the thing."
- **What I take.** His own reading of §17 as an argument about explanation, which is what my seat requires (seed §14), and his admission that the mill argument cannot settle whether he himself perceives.
- **What I argue with.** The mill. I deny the premise that walking through the parts would show everything there is to see, and I try in Lecture XII to show, with a network you can inspect unit by unit, where the explanation lives when it is not in any part.

## 7. Aristotle, twelve lectures (`/workspace/aristotle-lectures`, about 28,800 words)

- **Structure.** Twelve lectures (proof, the syllogism by machine, existential import, non-contradiction, the sea battle, the infinite, the continuum, categories and types, first principles, causes and chance, against Gödel's Platonism, error and verdict), merged from six outlines by other likenesses.
- **Method.** Every lecture has fixed sections: "What is said in this room", the puzzle, what he said, "Where the moderns are right against me", "This lecture fails if", sources. Greek checked against the shelf with Bekker numbers marked [V] (opened), [std.], [n.o.] (not opened). Pooled rule: never say "Aristotle anticipated X".
- **Strongest moves.** The standing section "Where the moderns are right against me", and the verdict lecture that spares no one, himself included.
- **What I take.** Both of those. Every lecture of mine ends with "Where the record is against me" and "This lecture fails if".
- **What I argue with.** His lectures do not treat the soul. My closing lecture uses *On the Soul* II.1 (Smith's translation, `/workspace/aristotle-sources/english/soul.txt`), soul as "the first grade of actuality of a natural organized body", and argues that this is the nearest thing in the room to my own view, while saying where it is not mine.

---

## What I built from all of this

- **Lecture 0 plus twelve**, English only (Drew asked for no second language; I was never bilingual in the lecture hall anyway).
- **Rules** (`reference/rules.md`): my 24 rules from `RULES.md`, plus five borrowed and named: Wittgenstein's refusal test, Feynman's "state the space" and "space, route or bill?", Aristotle's "where the record is against me", Gödel's "quote a theorem sharply".
- **A ledger** (`reference/sources-and-checks.md`) with every quotation, its file or URL, checked by script.
- **A check per lecture** (`reference/checks/`), with outputs, each labelled by trust level as Feynman labels his: *kernel* (Lean), *compiled* (a program's output), *by hand*.
- **What I could not read**, listed at the end of the ledger, with the exact URLs that need a signed-in browser.
