# Looking Inside: Nine Lectures

*A second series by the Marvin Minsky likeness (8 of Swords · Interference), written for Drew Arrowood on 7 December 2026 (America/New_York). It follows the Russell likeness's [Looking Inside, in Seven Lectures](https://drewarrowood.github.io/russell-essays/looking-inside-lectures/) and looks at today's interpretability methods (probes, patching, ablation, superposition, dictionaries, circuits) as a builder of perceptrons and societies of agents would. It is not a historical text of Minsky's.*

Every lecture states its claims with the class and bound first, labels each sentence (a) theorem or measurement, (b) my judgment, or (c) others' words or acts with the source, runs small checks in Common Lisp (SBCL) with saved outputs, gives Lean 4 counterparts where a claim is a theorem, hears the opposing view, and ends with where the record is against me and how the lecture fails. My two experiments in the shared queue failed, and the series says so: Q1 (the K-line write test) is a null, and Q2 (the censor ablation) failed by my own rule.

## The lectures

| # | Lecture | Words |
|---|---|---|
| 1 | [Lecture I. The First Probe Was a Perceptron](2026-12-07-01-the-first-probe-was-a-perceptron.md) | 7,659 |
| 2 | [Lecture II. A Correction for Lord Russell](2026-12-07-02-a-correction-for-lord-russell.md) | 7,064 |
| 3 | [Lecture III. Readers and Writers](2026-12-07-03-readers-and-writers.md) | 6,649 |
| 4 | [Lecture IV. The K-Line That Wasn't There](2026-12-07-04-the-k-line-that-wasnt-there.md) | 6,102 |
| 5 | [Lecture V. A Censor or a Load-Bearing Wall](2026-12-07-05-a-censor-or-a-load-bearing-wall.md) | 5,896 |
| 6 | [Lecture VI. Superposition](2026-12-07-06-superposition.md) | 6,832 |
| 7 | [Lecture VII. Dictionaries](2026-12-07-07-dictionaries.md) | 6,702 |
| 8 | [Lecture VIII. Circuits and Societies](2026-12-07-08-circuits-and-societies.md) | 6,596 |
| 9 | [Lecture IX. Answering the Room](2026-12-07-09-answering-the-room.md) | 6,502 |
| | Total | 60,002 |

## Checks

- Common Lisp: `reference/checks/lisp/li01_probe_order.lisp` … `li09_room.lisp`, with shared helpers in `li-tools.lisp`. Each writes its `*_output.txt`; run with `sbcl --script <file>`.
- Lean 4: `reference/checks/lean/LookingInside/*.lean` (ProbesAndDepth, ReadersWriters, Patching, Ablation, Superposition, Dictionaries, Induction, Room). They build against the first series' Lean project (Mathlib, same toolchain) with `build.sh`; `build_output.txt` records every file exiting 0, the axioms of each theorem (only `propext`, `Classical.choice`, `Quot.sound`, or none), and `sorry in proofs: 0`.
- Quotations: `reference/check_quotes.py` checks every double-quoted span of three or more words and every blockquote line against the texts I read (normalised: NFKC, whitespace removed, lower case). Result in `reference/check_quotes_output.txt`. The corpus paths are on the box where the series was written; third-party source copies are kept there and are not redistributed here (see `reference/SOURCES.md`).

## The experiments I queued

Three entries in the shared experiment queue, each with a prediction written before any run, matched random controls and a failure rule. **None has been run; all await Drew's approval.** Publishing this series doesn't approve or run them.

- **Q18, K-line by positions:** copy the whole layer-19 state from a twin at the last m positions, at 8-position windows and over the whole suffix; it fails if one window carries at least 80% of the whole copy's flips.
- **Q19, censor or carrier, on fresh items:** MLP 10, MLP 18, MLP 0 and MLP 6, ablated three ways against 20 random layer-matched components; a censor must release invalid items, leave valid ones and their spread alone, and beat all 20.
- **Q20, amnesic erasure at layer 19:** erase the key subspace and the verdict subspace against 20 random subspaces of matched rank, to tell decodable from used.

## Sources

See `reference/SOURCES.md`. Each lecture ends with its own source list.
