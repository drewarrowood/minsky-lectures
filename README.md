# Twelve Lectures: Neurons, Machines, Frames and Minds

*A working likeness of Marvin Minsky (1927–2016) lectures on his own work, in an MIT lecture hall, from the SNARC of 1951 to the self-models of 1965 and the essays after. Written 6–7 December 2026, English only.*

Each lecture is meant to take close to an hour. Each one states the theorem or claim first, with its class, predicate and bound. Every judgment about consequences is labelled **(a)** theorem, **(b)** my judgment, or **(c)** reception. Each lecture also runs a small check in `reference/checks/` with its output saved, has a section called *Where the record is against me* and another called *This lecture fails if*, and lists its sources. *Perceptrons* Chapters 1–13 and the 1988 Prologue and Epilogue are unread and are only paraphrased, with a note saying so. The book's reception ("killed neural nets", "AI winter") is DISPUTED throughout, citing Olazaran 1996, Bottou 2017 and Papert 1988 as Bottou quotes him.

The lectures answer the other likenesses on this box in the order the seed set: Gödel first (keep theorem, judgment and reception apart), then Russell (Rosenblatt, fairly), then Leibniz (the mill), and Wittgenstein last, as a dissent that is answered and left standing.

## Syllabus

| Lecture | Words | Check | What it covers |
|---|---|---|---|
| [Introductory Lecture: A Builder's Itinerary](2026-12-06-00-introductory-lecture.md) | 8,054 | `l00_dates.py` | Where I worked and what I built, the one method I'll hold myself to, how to catch me out, and a map of the twelve lectures that follow. |
| [Lecture I. Forty Neurons and a Bicycle Chain](2026-12-06-01-forty-neurons.md) | 8,109 | `l01_snarc.py` | The SNARC, summer 1951: what it did, what it couldn't do, and why I stopped believing the theory it was built on. |
| [Lecture II. The Brain-Model Problem](2026-12-06-02-the-brain-model-problem.md) | 8,170 | `l02_cycles.py`, `l02_partition.lean` | Princeton, 1951–1954: a dissertation nobody read, two theorems in its fifth chapter, and a proof that a lovely kind of memory forgets. |
| [Lecture III. Steps](2026-12-06-03-steps.md) | 8,031 | `l03_steps.py` | "Steps Toward Artificial Intelligence" (1961): search, the mesa, the credit-assignment problem, planning by islands, and a quarrel about what it means to change a space. |
| [Lecture IV. One Point at a Time](2026-12-06-04-one-point-at-a-time.md) | 8,051 | `l04_confocal.py` | The confocal scanning microscope, 1955–1957: an instrument built to map the brain, patented, demonstrated, admired, and not copied for decades, and what its failure to catch on taught me about presentation. |
| [Lecture V. Finite Machines](2026-12-06-05-finite-machines.md) | 8,842 | `l05_machines.py`, `l05_spheres.py` | Post's problem of "Tag", the two-counter machine, the small universal machines, and the cowardice principle that sent me there: what an unsolvability theorem says, what it doesn't, and why I later called such theorems defeatist. |
| [Lecture VI. The Theorems](2026-12-06-06-the-theorems.md) | 8,223 | `l06_euler.py`, `l06_theorems.py` | What Perceptrons proves, class by class and bound by bound, read from the Introduction and the 1967 paper, with the other thirteen chapters left closed and marked unread. |
| [Lecture VII. Interference](2026-12-06-07-interference.md) | 8,043 | `l07_rosenblatt.py` | Frank Rosenblatt's own aim, what he already knew in 1961, what I wrote about his machines before the book and in it, and what the record does and doesn't say about what the book did to the field. Reception is DISPUTED tonight, and it stays disputed at the end. |
| [Lecture VIII. Frames](2026-12-06-08-frames.md) | 8,145 | `l08_frames.py` | "A Framework for Representing Knowledge", MIT AI Memo 306, June 1974: what a frame is, what it was supposed to buy, the bugs I admitted in the memo and the ones I didn't, and the dissent I borrowed a phrase from. |
| [Lecture IX. K-Lines](2026-12-06-09-k-lines.md) | 8,071 | `l09_klines.py` | "K-Lines: A Theory of Memory", MIT AI Memo 516, June 1979, later in Cognitive Science: memory as the re-creation of a partial state of mind, the level-band principle, and what a small simulation says about the mechanisms I proposed and the ones I only named. |
| [Lecture X. The Emotion Machine](2026-12-06-10-the-emotion-machine.md) | 8,108 | `l10_critics.py` | Emotions as ways of using resources, the Critic-Selector model, and the B-brain that watches an A-brain: what a monitor can and can't know about the machine it watches, checked on loops, counters, a maze and a root finder. |
| [Lecture XI. Logical vs. Analogical](2026-12-06-11-logical-vs-analogical.md) | 8,450 | `l11_neat_scruffy.py` | "Logical vs. Analogical or Symbolic vs. Connectionist or Neat vs. Scruffy", in Winston's Artificial Intelligence at MIT, Expanding Frontiers, 1990, reprinted in AI Magazine, Summer 1991: my attempt to make peace between two camps, checked on symmetric functions, superposed codes, brackets and a small trained network. |
| [Lecture XII. Answering the Room](2026-12-06-12-answering-the-room.md) | 9,316 | `l12_self_model.py` | "Matter, Mind and Models" and "Why People Think Computers Can't": what a machine can know about itself, checked on a program that prints itself, one that predicts itself, and one that can't be predicted. Then the answers I owe the people in this course's other rooms, in the order the seed gave them: Gödel, Russell, Leibniz, and Wittgenstein, whose dissent I answer and leave standing. |

Total: 107,613 words.

## Repository

- `2026-12-06-NN-*.md` — the lectures.
- `reference/checks/` — one runnable check per lecture (`python3 reference/checks/lNN_*.py`), with its saved output `*_output.txt` (and the Lean file and its output for Lecture II).
- `reference/check_quotes.py` — checks every quotation against the local source corpus. The latest output is in `reference/check_quotes_output.txt`: 0 not found.
- `reference/sources-and-checks.md` — the ledger: how quotations were checked, all check outputs, the shelf with its URLs and fetch dates, date disagreements, what was left unread, and the NEEDS_BROWSER list.
- `reference/what-i-read.md` — what I took from the von Neumann, Russell, Wittgenstein, Gödel, Feynman, Leibniz and Aristotle series. `reference/rules.md` — the rules these lectures can fail.
- `reference/sources/` — fetched study copies, plus `FETCH-LOG.tsv`. The copyrighted dissertation PDF and its page scans are kept out of git (see `.gitignore`).
- `site/build.py` — builds the static site into `docs/` (`python3 site/build.py`). It is adapted from the von Neumann lectures' builder.
