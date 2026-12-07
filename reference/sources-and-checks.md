# Sources and Checks

*The ledger for the thirteen Minsky lectures: how every quotation was checked, the runnable check behind each lecture in Lisp, Python and Lean and its saved output, the shelf with URLs and fetch dates, the date disagreements named in the lectures, what was paraphrased or left unread, and the items that need a browser or a library.*

## 1. The quotation check

Every span in double quotation marks in the lectures is checked by `reference/check_quotes.py` against the local corpus: the text files fetched for these lectures (`reference/sources/`), the Minsky likeness reading shelf (`/workspace/minsky-likeness/reading/`), the seed shelf (`/workspace/minsky-seed/`), the saved check outputs, and the published texts of the other likenesses (von Neumann, Russell, Wittgenstein and the German *Philosophische Untersuchungen*, Gödel, Feynman, Leibniz, Aristotle and the English *De Anima*). Normalisation: Unicode NFKC, HTML entities unescaped, quote marks stripped, hyphenated line breaks joined, dashes unified, all whitespace removed, lower case. A quotation split by an ellipsis is checked part by part, and only parts of three or more words are checked. Titles and scare quotes are listed in `reference/quote-allowlist.txt`. My own phrases are set in italics, not quotation marks, so they are never presented as quotations.

Caveat: a quotation found only in the seed files (`/workspace/minsky-seed/`) is verified against the seed's transcription of its source, not against the source itself. That applies to the Olazaran abstract (S14), the Rosenblatt 1961 extracts (S11, OCR), the 1971 Progress Report extracts (S12), and the secondary Wikipedia and Yuxi Liu extracts (S15), including what Block's 1970 review is reported to say.

**Result of the full run** (`python3 reference/check_quotes.py`, output in `reference/check_quotes_output.txt`):

```text
2026-12-06-00-introductory-lecture.md: 113 quotations checked, 0 not found
2026-12-06-01-forty-neurons.md: 90 quotations checked, 0 not found
2026-12-06-02-the-brain-model-problem.md: 89 quotations checked, 0 not found
2026-12-06-03-steps.md: 115 quotations checked, 0 not found
2026-12-06-04-one-point-at-a-time.md: 87 quotations checked, 0 not found
2026-12-06-05-finite-machines.md: 79 quotations checked, 0 not found
2026-12-06-06-the-theorems.md: 70 quotations checked, 0 not found
2026-12-06-07-interference.md: 97 quotations checked, 0 not found
2026-12-06-08-frames.md: 113 quotations checked, 0 not found
2026-12-06-09-k-lines.md: 110 quotations checked, 0 not found
2026-12-06-10-the-emotion-machine.md: 111 quotations checked, 0 not found
2026-12-06-11-logical-vs-analogical.md: 120 quotations checked, 0 not found
2026-12-06-12-answering-the-room.md: 130 quotations checked, 0 not found
TOTAL: 1324 quotations checked, 0 not found, 14 allow-listed (titles/scare quotes)
```

## 2. The lectures, their checks and the saved outputs

| Lecture | File | Words | Quotations / not found | Check |
|---|---|---|---|---|
| Introductory Lecture: A Builder's Itinerary | `2026-12-06-00-introductory-lecture.md` | 9,330 | 113 / 0 | `l00_dates.lisp`, `l00_xor.lisp` (Lisp); `l00_dates.py` (Python); Lean in `lean/` |
| Lecture I. Forty Neurons and a Bicycle Chain | `2026-12-06-01-forty-neurons.md` | 8,785 | 90 / 0 | `l01_snarc.lisp` (Lisp); `l01_snarc.py` (Python); Lean in `lean/` |
| Lecture II. The Brain-Model Problem | `2026-12-06-02-the-brain-model-problem.md` | 9,396 | 89 / 0 | `l02_cycles.lisp` (Lisp); `l02_cycles.py` (Python); Lean in `lean/` (including `l02_partition.lean`) |
| Lecture III. Steps | `2026-12-06-03-steps.md` | 8,790 | 115 / 0 | `l03_steps.lisp` (Lisp); `l03_steps.py` (Python); Lean in `lean/` |
| Lecture IV. One Point at a Time | `2026-12-06-04-one-point-at-a-time.md` | 8,880 | 87 / 0 | `l04_confocal.lisp` (Lisp); `l04_confocal.py` (Python); Lean in `lean/` |
| Lecture V. Finite Machines | `2026-12-06-05-finite-machines.md` | 10,116 | 79 / 0 | `l05_machines.lisp`, `l05_spheres.lisp` (Lisp); `l05_machines.py`, `l05_spheres.py` (Python); Lean in `lean/` |
| Lecture VI. The Theorems | `2026-12-06-06-the-theorems.md` | 10,159 | 70 / 0 | `l06_euler.lisp`, `l06_theorems.lisp` (Lisp); `l06_euler.py`, `l06_theorems.py` (Python); Lean in `lean/` |
| Lecture VII. Interference | `2026-12-06-07-interference.md` | 8,914 | 97 / 0 | `l07_rosenblatt.lisp` (Lisp); `l07_rosenblatt.py` (Python); Lean in `lean/` |
| Lecture VIII. Frames | `2026-12-06-08-frames.md` | 9,047 | 113 / 0 | `l08_frames.lisp`, `l08_party_frame.lisp` (Lisp); `l08_frames.py` (Python); Lean in `lean/` |
| Lecture IX. K-Lines | `2026-12-06-09-k-lines.md` | 8,989 | 110 / 0 | `l09_klines.lisp`, `l09_red_paint.lisp` (Lisp); `l09_klines.py` (Python); Lean in `lean/` |
| Lecture X. The Emotion Machine | `2026-12-06-10-the-emotion-machine.md` | 8,911 | 111 / 0 | `l10_critics.lisp` (Lisp); `l10_critics.py` (Python); Lean in `lean/` |
| Lecture XI. Logical vs. Analogical | `2026-12-06-11-logical-vs-analogical.md` | 9,451 | 120 / 0 | `l11_neat_scruffy.lisp` (Lisp); `l11_neat_scruffy.py` (Python); Lean in `lean/` |
| Lecture XII. Answering the Room | `2026-12-06-12-answering-the-room.md` | 10,469 | 130 / 0 | `l12_self_model.lisp` (Lisp); `l12_self_model.py` (Python); Lean in `lean/` |

Total words in the lectures: 121,237. Python checks run with `OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1`; the Lean file in Lecture II is checked with Lean 4 and its output saved.

**Lean versions.** Every check also has a Lean 4 file with the same name in `reference/checks/lean/` (Lean v4.34.1, Mathlib v4.34.1; `lake build` succeeds, 0 `sorry`). Proved for all sizes, each (a) theorem: parity on `n` points has order exactly `n` (`parity_order_ge`, `parity_order_le`); the Gamba-style two-level net computes parity for every `n` (`gamba_parity`); for every `m`, predicates spanning fewer than `m` columns cannot compute connectedness on the four Theorem 0.8 figures (`theorem_0_8`); the sharp threshold in the p. 5-18 arithmetic is `s² − s` (`rep_of_ge`, `not_rep`). Checked on a finite case, each (a) theorem: "connected OR hole" is not of order 2 on the 3 × 3 retina (`connected_or_hole_not_order_two`, uses `native_decide`); N = 10, /F/ = {2, 3} has exactly three gap cycles and the two examples typed on p. 5-17 are the same one (`cycles_ten`, `typed_examples_same`, by `decide`). The side-by-side table of every Python check and its Lean file, and what is proved for all sizes versus checked on a finite case, is in [`reference/checks/lean/README.md`](https://github.com/drewarrowood/minsky-lectures/blob/main/reference/checks/lean/README.md); the axioms each theorem uses are in `reference/checks/lean/axioms_output.txt`.

### 2.1 The Lisp versions and how they compare with Python

The lectures show their checks in Common Lisp. Every Python check `reference/checks/lNN_name.py` has a port `reference/checks/lisp/lNN_name.lisp`, run with `sbcl --script` (SBCL 2.5.2), whose output is saved as `reference/checks/lisp/lNN_name_lisp_output.txt`. The Python files are unchanged. Each Lisp output was compared with the Python output by `diff`:

| Lisp file | Same output as Python? |
|---|---|
| `l00_dates.lisp` | identical |
| `l01_snarc.lisp` | identical (same MT19937 stream as Python's `random`) |
| `l02_cycles.lisp` | identical (eigenvalues by Hessenberg QR, printed to the same digits) |
| `l03_steps.lisp` | identical |
| `l04_confocal.lisp` | identical (Bessel J1 and Airy computed in Lisp) |
| `l05_machines.lisp` | identical |
| `l05_spheres.lisp` | E1, E3 and the 8/8 count identical; E2's two residuals differ in rounding noise (Lisp 5.61e-31 and 8.84e-30, Python 6.71e-31 and 6.20e-30), both far below any tolerance |
| `l06_euler.lisp` | identical (22 min 38 s wall clock, 4 min 49 s CPU, on a loaded box) |
| `l06_theorems.lisp` | identical (part B computed in exact rationals) |
| `l07_rosenblatt.lisp` | identical (the first port stalled in part D on a quadratic list-to-array conversion; after filling the design matrices directly into double-float arrays, the whole check ran in 9 min 12 s wall, 2 min 37 s CPU, on a loaded box, same sizes as the Python) |
| `l08_frames.lisp` | identical |
| `l09_klines.lisp` | identical |
| `l10_critics.lisp` | identical |
| `l11_neat_scruffy.lisp` | identical (435 trials of part B have a score tie at the cut; the printed rates are unaffected) |
| `l12_self_model.lisp` | B and C identical. A: the self-printing program is 296 characters in Lisp, 279 in Python, and its comment starts `;;` instead of `#`. D: same answer and same 15,003 steps; the interpreter-to-direct time ratio is 2.2x, 3.0x and 5.0x over three runs on a loaded box (3.3x, 5.2x, 7.1x with the trace; the file keeps the last run), against Python's 108.9x and 171.9x. Lecture XII discusses the difference. |

Three Lisp examples have no Python twin and were written for the lectures: `l00_xor.lisp` (Introductory Lecture), `l08_party_frame.lisp` (Lecture VIII) and `l09_red_paint.lisp` (Lecture IX). Their outputs are saved beside them.

The random checks match because `random-streams.lisp` reproduces Python's Mersenne Twister and NumPy's PCG64 with SeedSequence (and its normal and bounded-integer draws) bit for bit. The NumPy C and Cython source read for that port is kept locally in `reference/sources/numpy-src/` and not committed (see `.gitignore`); it is NumPy's own BSD-licensed code. The linear programs (the perceptron-order checks in Lectures VI, VII and XI) are solved by `linear-programs.lisp`, a phase-1 simplex on the Farkas system with Dantzig pricing, Bland's rule after long degenerate runs, a Harris ratio test and a small right-hand-side perturbation; it gives the same yes/no answers as SciPy's HiGHS on every case printed.

### 2.2 Lean next to the Lisp

Each Lisp example in a lecture that has a Lean counterpart has the Lean statement quoted beside it, copied from `reference/checks/lean/`, with how Lean checks it:

- **Introductory Lecture:** `xor_not_order_one` (proved); `ageOn`, `age_at_death` (`decide`; checks the arithmetic of the ages, not the sources).
- **I:** `reward_up`, `reward_le_one` (proved); the reward table is computed with `#eval` on Lean's own generator.
- **II:** `minsky_5_18` excerpt, `rep_of_ge`, `not_rep` (proved for every s); `cycles_ten` (proved by a general lemma plus `decide`); `typed_examples_same` (`decide`).
- **III:** `mesa_flat`, `islands_factor`, `worst_cases` (`decide`).
- **IV:** `rel`, `table`, `rel_antitone` (proved); `slabFraction` (`#eval` only).
- **V:** `borsuk_ulam_circle` (proved); `tagStep`, `wiki_example` (`decide`); `de_mol_collatz` (`native_decide`).
- **VI:** `theorem_0_8` (proved for every m); `parity_order_ge`, `parity_order_le` (proved for every n); `gamba_parity` (proved for every n); `connected_or_hole_not_order_two` (3 × 3 retina only, `native_decide`).
- **VII:** `epoch`, `rule_on_xor` (`decide`); `xor_not_order_one` (proved).
- **VIII:** `most`, `all'`, `most_fails` (`decide`); `all_holds` (proved).
- **IX:** `accumulate_box_chair_table` (`decide`); `accumulate_antitone` (proved).
- **X:** `must_repeat` (proved for every finite type); `brent` (`#eval` only).
- **XI:** `differences` (`decide`).
- **XII:** `contrary_wins`, `no_universal_predictor` (proved).

Lisp examples with **no Lean counterpart**, because they are numerical, random or timed, or have not been formalised: the eigenvalues, Laplacian map and spread of Lecture II (parts A–C); the hill-climber runs of Lecture III (A); the Airy and Bessel computations of Lecture IV; the Nelder–Mead sphere runs E1–E3 (only the circle case of Borsuk–Ulam is proved), the Post tag runs (C) and the two-counter machines (D, F) of Lecture V; the polynomial of Lecture VI part B, the 3 × 4 retina results of `l06_euler`, and the fact that order 3 is enough (an LP only); Lecture VII parts A, C and D; Lecture VIII parts A, C and D and the party frame; Lecture IX parts A, C and D and the red-paint K-line; Lecture X parts B, C and D; Lecture XI parts B, C and D; Lecture XII parts A, B and D. Lecture I's Lisp table and the Introductory Lecture's date check have Lean files that check only their arithmetic, not the same run.

### `l00_dates_output.txt` (from `l00_dates.py`)

```text
FOUND   born NYC Aug 9 1927  [S01-acm-turing-award-minsky.md]
FOUND   died Boston Jan 24 2016  [S01-acm-turing-award-minsky.md]
FOUND   Navy 1944-45  [S01-acm-turing-award-minsky.md]
FOUND   Navy: finished school spring 1944  [wos-013.txt]
FOUND   Harvard BA 1950, Princeton PhD 1954  [S01-acm-turing-award-minsky.md]
FOUND   SNARC 1951 (own page)  [mirror-minskybiog.html]
FOUND   SNARC 1951 first year at Princeton (obituary)  [S16-mit-news-obituary-2016-extract.md]
FOUND   SNARC funding: AFOSR (2011 interview)  [wos-136.txt]
FOUND   SNARC funding: ONR (Wikipedia)  [wiki-SNARC-full.txt]
FOUND   thesis recommended Dec 1953 (image-verified)  [phd-verified-quotes.md]
FOUND   Junior Fellow 1954-57  [S01-acm-turing-award-minsky.md]
FOUND   confocal 1955 (memoir)  [ConfocalMemoir.txt]
FOUND   confocal 1956 (own page)  [mirror-minskybiog.html]
FOUND   patent filed Nov 7 1957  [US3013467.txt]
FOUND   patent granted Dec 19 1961  [US3013467.txt]
FOUND   Dartmouth proposal Aug 31 1955  [dartmouth.txt]
FOUND   Dartmouth summer 1956  [dartmouth.txt]
FOUND   Lincoln 1957-58 (ACM)  [S01-acm-turing-award-minsky.md]
FOUND   Lincoln 58, MIT 59 (1989 interview)  [norberg-1989-oh179.txt]
FOUND   MIT faculty from 1959 (ACM)  [S01-acm-turing-award-minsky.md]
FOUND   AI Lab early 1960s (ACM)  [S01-acm-turing-award-minsky.md]
FOUND   Steps received Oct 24 1960  [steps.txt]
FOUND   Turing Award 1969 header  [S01-acm-turing-award-minsky.md]
FOUND   Turing Award (1970) honours line  [S01-acm-turing-award-minsky.md]
FOUND   Frames memo June 1974  [S06-frames-memo-306-extract.md]
FOUND   K-lines AIM-516 June 1979  [aim-516-klines.txt]
FOUND   Society of Mind 1985 (ACM)  [S01-acm-turing-award-minsky.md]
FOUND   Society of Mind 1986 (archive.org metadata)  [archive-som-meta.json]
FOUND   Emotion Machine 2006 (ACM)  [S01-acm-turing-award-minsky.md]
ALL FOUND
```

### `l01_snarc_output.txt` (from `l01_snarc.py`)

```text
Mean steps to goal over trials 71-80 (20 seeds; cap 400). Optimal = L.
  L  | tau=0.5 | tau=2 | tau=8 | tau=32 | no learning
   2 |    3.3 |    6.0 |    5.9 |    5.9 |    5.9
   5 |   15.8 |   18.2 |   31.7 |   31.4 |   30.6
  10 |   71.1 |   45.2 |   97.0 |  109.1 |  111.8
  20 |  276.3 |  229.4 |  178.0 |  280.1 |  278.2
```

### `l02_cycles_output.txt` (from `l02_cycles.py`)

```text
s=2 pulses, n=10 cells, rho=0.3: |eigenvalues| top three 1.0000 0.4151 0.4151
   spread of deviations at laps 0,2,4,...,12: 3.31e-01 6.74e-02 1.24e-02 2.58e-03 5.10e-04 9.73e-05 1.80e-05
s=2 pulses, n=10 cells, rho=0.7: |eigenvalues| top three 1.0000 0.8394 0.8394
   spread of deviations at laps 0,2,4,...,12: 1.71e-01 8.40e-02 4.57e-02 1.46e-02 1.01e-02 1.77e-02 1.05e-02
s=3 pulses, n=12 cells, rho=0.3: |eigenvalues| top three 1.0000 0.4531 0.4531
   spread of deviations at laps 0,2,4,...,12: 2.70e+00 9.14e-02 1.20e-02 1.46e-03 7.76e-04 8.11e-05 1.78e-05
s=3 pulses, n=12 cells, rho=0.7: |eigenvalues| top three 1.0000 0.8374 0.8374
   spread of deviations at laps 0,2,4,...,12: 1.94e+00 6.43e-02 3.53e-02 1.20e-02 9.10e-03 9.36e-03 1.39e-03
s=5 pulses, n=17 cells, rho=0.3: |eigenvalues| top three 1.0000 0.5731 0.5731
   spread of deviations at laps 0,2,4,...,12: 2.50e+00 2.25e-01 1.25e-01 1.17e-02 1.33e-02 2.58e-03 1.05e-03
s=5 pulses, n=17 cells, rho=0.7: |eigenvalues| top three 1.0000 0.8661 0.8661
   spread of deviations at laps 0,2,4,...,12: 2.61e+00 9.06e-02 1.65e-02 7.47e-02 2.42e-02 4.12e-02 2.78e-03
Break it on purpose:
s=3, n=12, rho=0.0: |eigenvalues| top three 1.0000 1.0000 1.0000
   spread at laps 0,2,...,12: 1.63e+00 1.63e+00 1.63e+00 1.63e+00 1.63e+00 1.63e+00 1.63e+00
s=3, n=12, rho=1.5: |eigenvalues| top three 15.4676 11.7900 11.7900
   spread at laps 0,2,...,12: 2.30e-01 2.17e+02 6.83e+04 9.85e+06 2.08e+09 6.38e+11 1.55e+14
p. 5-18 arithmetic (N = p*s + q*(s+1)):
   every N in [s^2-1, s^3) representable for s=2..30: True
   smallest threshold that works (largest gap + 1) equals s^2 - s for all s=2..30: True
Part E: N=10, /F/={2,3}: gap cycles up to rotation: [(2, 2, 2, 2, 2), (2, 2, 3, 3), (2, 3, 2, 3)]
   count = 3. The dissertation's two, as typed: (J10,J2,J4,J7) gaps (2, 2, 3, 3), (Jn=J10,J2,J5,J8) gaps (2, 3, 3, 2)
   same necklace up to rotation? True
```

### `l02_partition.out` (from `l02_partition.lean`)

```text
'minsky_5_18' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `l02_partition_first_run.out` (from `l02_partition_first_run.lean`)

```text
# First run of l02_partition.lean, 2026-12-06 ~22:40 ET (copied from the terminal; superseded by l02_partition.out)
/workspace/minsky-lectures/reference/checks/l02_partition.lean:16:62: error: No goals to be solved
/workspace/minsky-lectures/reference/checks/l02_partition.lean:27:66: error: failed to synthesize
  Decidable ¬∃ p q, p ≤ 19 ∧ q ≤ 19 ∧ 19 = p * 5 + q * 6
'minsky_5_18' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
```

### `l03_steps_output.txt` (from `l03_steps.py`)

```text
A. climber, E = smooth (bits matched): solved 20/20 within 200,000 evaluations; median evaluations 82
A. climber, E = mesa, 5-bit blocks: solved 20/20 within 200,000 evaluations; median evaluations 1427
A. climber, E = mesa, 10-bit blocks: solved 20/20 within 200,000 evaluations; median evaluations 13269
A. climber, E = mesa, 15-bit blocks: solved 14/20 within 200,000 evaluations; median evaluations 125893
A. climber, E = smooth, strict climber (no sideways moves): solved 20/20 within 200,000 evaluations; median evaluations 82
A. climber, E = mesa 5-bit, strict climber (no sideways moves): solved 0/20 within 200,000 evaluations; median evaluations None
B. 10 branches, 20 steps: 10**20 = 1.0e+20; with 4 subgoals -> 5 segments x 10**4 = 5.0e+04; ratio 2.0e+15; Steps' remark: even 10**6 failed plans leave a factor of 2e+09
B. b=4, L=10: blind mean trials 417,186 (worst 1,048,576); islands every 2: mean 40 (worst 80)
B. b=4, L=10: blind mean trials 417,186 (worst 1,048,576); islands every 5: mean 1,031 (worst 2,048)
B. b=10, L=6: blind mean trials 340,673 (worst 1,000,000); islands every 2: mean 115 (worst 300)
B. b=10, L=6: blind mean trials 340,673 (worst 1,000,000); islands every 3: mean 814 (worst 2,000)
```

### `l04_confocal_output.txt` (from `l04_confocal.py`)

```text
confocal (both pinholes)         relative signal from a uniform layer at z = 0, 0.5, 1, 2, 5, 10, 20, 50 um:
    1.0000 0.6000 0.2727 0.0857 0.0148 0.0037 0.0009 0.0001
illumination pinhole only        relative signal from a uniform layer at z = 0, 0.5, 1, 2, 5, 10, 20, 50 um:
    1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000
detection pinhole only           relative signal from a uniform layer at z = 0, 0.5, 1, 2, 5, 10, 20, 50 um:
    1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000
no pinholes (widefield-like)     relative signal from a uniform layer at z = 0, 0.5, 1, 2, 5, 10, 20, 50 um:
    1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000
closed form a^2/(a^2+2w^2) vs numeric (confocal): max relative difference 1.00e-06
100-um slab, confocal    : fraction of detected light from |z| <= 1 um: 0.718
100-um slab, no pinholes : fraction of detected light from |z| <= 1 um: 0.025
Airy pattern half-maximum at v = 1.6163; product of two Airy patterns: v = 1.1603; FWHM ratio 0.7178
```

### `l05_machines_output.txt` (from `l05_machines.py`)

```text
A. 2-tag example from 'baa': halt after 5 steps, final word Hcccccca; trace baa acca caccbaH ccbaHcc baHcccc Hcccccca
B. De Mol 2-tag system reproduces the modified Collatz sequence for n = 1..40: True
C. Post (00,1101), all 32766 words of length 1..14, cap 10^5 steps: {'halt': 11250, 'cycle': 21516, 'undecided': 0}; longest run: start 00000010010010 -> halt after 420 steps
D. two-counter program (39 instructions, INC/DEC on X,Y only) computes c := a+b on 2^a 3^b 5^c for a,b in 0..4: True
   steps for (a,b) = (0,0), (1,1), (2,2), (3,3), (4,4): 9, 380, 9584, 235118, 5777252
F. deliberately broken program (remainder-restore INC skipped at instruction 1): 25/25 cases now wrong -- the verification catches it
```

### `l05_spheres_output.txt` (from `l05_spheres.py`)

```text
E1 Borsuk-Ulam, 2 functions, antipodal pair: best normalized residual, 8 random degree-4 functions: median 2.58e-22, max 7.38e-21, count below 1e-8: 8/8
E2 Kakutani, 1 function, orthonormal triple: best normalized residual, 8 random degree-4 functions: median 6.71e-31, max 6.20e-30, count below 1e-8: 8/8
E3 NOT a theorem: 2 functions, orthonormal triple: best normalized residual, 8 random degree-4 functions: median 1.36e-02, max 1.69e-01, count below 1e-8: 0/8
```

### `l06_euler_output.txt` (from `l06_euler.py`)

```text
[black 4-connected / white 8-connected] 2x3 retina: least order for [connected OR hole] = 2; for [Euler number <= 0] = 1
[black 4-connected / white 8-connected] 3x3 retina: least order for [connected OR hole] = 3; for [Euler number <= 0] = 2
[black 4-connected / white 8-connected] 3x4 retina: least order for [connected OR hole] = 3; for [Euler number <= 0] = 2
[black 8-connected / white 4-connected] 2x3 retina: least order for [connected OR hole] = 2; for [Euler number <= 0] = 1
[black 8-connected / white 4-connected] 3x3 retina: least order for [connected OR hole] = 3; for [Euler number <= 0] = 2
[black 8-connected / white 4-connected] 3x4 retina: least order for [connected OR hole] = 3; for [Euler number <= 0] = 2
```

### `l06_theorems_output.txt` (from `l06_theorems.py`)

```text
A. parity, least order of masks needed: n=1: least order 1; n=2: least order 2; n=3: least order 3; n=4: least order 4; n=5: least order 5; n=6: least order 6; n=7: least order 7
B. n=6 averaged solution: P(j)-theta for j=0..6 has signs -+-+-+- (6 sign changes); top coefficient c_6 = -64 (nonzero, so the size-6 mask is used)
   same with masks of size <= 5 only: LP status 2 (infeasible)
C. components: X00=2, X01=1, X10=1, X11=2 (1 = connected)
   windows 9x9 (end separation 31 columns): 32 windows, identity fails in 0; LP over 42 window-local indicators: infeasible
   windows 20x20 (end separation 31 columns): 21 windows, identity fails in 0; LP over 31 window-local indicators: infeasible
   break it on purpose, windows 40 wide (see both ends): identity fails in 1 of 1; LP: FEASIBLE
D. parity from n order-1 threshold units [|X|>=k], weights (-1)^(k+1), threshold 1/2, exhaustive n=1..12: True
```

### `l07_rosenblatt_output.txt` (from `l07_rosenblatt.py`)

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

### `l08_frames_output.txt` (from `l08_frames.py`)

```text
A. cube walk, 1000 views: face analyses without frames 1500; with shared terminals 4 (= the 4 faces, each once)
B. 'most': premises both true in 38973 of 200,000 random triples; conclusion false in 12465 (32.0%)
B. 'all': premises both true in 4708 of 200,000 random triples; conclusion false in 0 (0.0%)
   hand example: A=[1, 2, 3], B=[2, 3, 4, 5, 6], C=[4, 5, 6, 7]: most A are B 2/3, most B are C 3/5, A&C = [] (no A is C)
C. 'near' on 50 points: base pairs 148; unrestricted transitive closure 2500 = all 2500 pairs (everything near everything); five grades: 520 pairs, max distance 5
D. p=0.02: full listing 20000 values; defaults+exceptions 1210 (6%); answering from defaults alone wrong on 2.0% of queries
D. p=0.1: full listing 20000 values; defaults+exceptions 4306 (22%); answering from defaults alone wrong on 9.8% of queries
D. p=0.3: full listing 20000 values; defaults+exceptions 12242 (61%); answering from defaults alone wrong on 29.6% of queries
```

### `l09_klines_output.txt` (from `l09_klines.py`)

```text
A. persistence, self-excitation 1.6: unit 2 forced on for 5 steps, then released; after 60 steps [0.0, 0.0, 1.0, 0.0, 0.0]
A. persistence, self-excitation 0.4: unit 2 forced on for 5 steps, then released; after 60 steps [0.0, 0.0, 0.0, 0.0, 0.0]
A. reset, inhibition 1.0: unit 0 on and persisting; force unit 2 for 5 steps; after 60 steps [0.0, 0.0, 1.0, 0.0, 0.0]
A. reset, inhibition 0.0: unit 0 on and persisting; force unit 2 for 5 steps; after 60 steps [1.0, 0.0, 1.0, 0.0, 0.0]
A. drop-out: units 1 and 2 driven equally (0.8), strong inhibition: [0.0, 0.75, 0.75, 0.0, 0.0]
A. unequal drive (0.9 vs 0.8): [0.0, 1.0, 0.0, 0.0, 0.0]
A. equal drive, unit 2 starts 0.001 ahead: [0.0, 0.0, 1.0, 0.0, 0.0]
A. so plain cross-exclusion never 'drops out': it picks a winner or hangs at a symmetric half-state; the memo's drop-out needs an extra conflict detector that silences the group
B. 'reach higher' K-node accumulating ['box']: kept {'material': 'cardboard', 'legs': '0', 'top': 'flat', 'rigid': 'yes', 'height': 'knee', 'use': 'storage'}; dropped []
B. 'reach higher' K-node accumulating ['box', 'chair']: kept {'top': 'flat', 'rigid': 'yes', 'height': 'knee'}; dropped ['material', 'legs', 'use']
B. 'reach higher' K-node accumulating ['box', 'chair', 'table']: kept {'top': 'flat', 'rigid': 'yes'}; dropped ['material', 'legs', 'height', 'use']
B. superposition (no cancellation) of all three: {'material': ['cardboard', 'wood'], 'legs': ['0', '4'], 'top': ['flat'], 'rigid': ['yes'], 'height': ['knee', 'waist'], 'use': ['eating', 'sitting', 'storage']}
B. metal crate matches the abstraction: True; a cushion (rigid=no, top=curved) matches: False
C. 1000 memories: K-lines to P-agents 539957 connections; K-recursion 8650 (1.6%); mean P-agents per late memory 831
C. recursive expansion reproduces the direct P-set by construction (same union); cost is depth of expansion, not wiring
D. M=   50: Willshaw net 256x256, matrix load 0.05, mean wrong bits per recall 0.00; localist K-nodes (256 available) store it exactly: True
D. M=  200: Willshaw net 256x256, matrix load 0.18, mean wrong bits per recall 0.00; localist K-nodes (256 available) store it exactly: True
D. M=  500: Willshaw net 256x256, matrix load 0.39, mean wrong bits per recall 0.26; localist K-nodes (256 available) store it exactly: False
D. M= 1000: Willshaw net 256x256, matrix load 0.63, mean wrong bits per recall 6.92; localist K-nodes (256 available) store it exactly: False
D. M= 2000: Willshaw net 256x256, matrix load 0.86, mean wrong bits per recall 76.50; localist K-nodes (256 available) store it exactly: False
```

### `l10_critics_output.txt` (from `l10_critics.py`)

```text
A. 2000 random finite-state A-brains (10..5000 states): loop caught in 2000/2000; detection step <= 2.92 x (loop start + loop length); B stores 2 states
B. crossing the road (30 steps)     repetition critic fires at 12; progress critic fires at None
B. same shelf, glasses not there    repetition critic fires at 12; progress critic fires at 6
B. pacing back and forth            repetition critic fires at None; progress critic fires at 7
B. maze detour: shortest path 20 moves, Manhattan distance to goal goes 2 -> max 11 -> 0; progress critic (k=6) fires at move 6; with true path distance it fires at None
C. 3000 random 7-instruction 2-counter programs, input r0 = 0, B-brain budget 200 steps: halted 1042, exact repeat caught 859, flagged stuck 1099
C.   of those flagged stuck: halted by step 20000 0 (latest at step -), repeat found later 0, still running 1099
C. 3000 random 7-instruction 2-counter programs, input r0 random in 0..300, B-brain budget 200 steps: halted 1114, exact repeat caught 613, flagged stuck 1273
C.   of those flagged stuck: halted by step 20000 79 (latest at step 860), repeat found later 159, still running 1035
C. no budget is right for every input: the halting theorem (Lecture V) says no B-brain decides 'will A ever finish' for all A
D. newton   : smooth 535/535 (11 evals); flat 39/482 (7 evals); kinked 0/483 (33 evals); all 574/1500, mean evals 17
D. bisection: smooth 535/535 (32 evals); flat 482/482 (28 evals); kinked 483/483 (45 evals); all 1500/1500, mean evals 35
D. selector : smooth 535/535 (14 evals); flat 482/482 (31 evals); kinked 483/483 (49 evals); all 1500/1500, mean evals 30
```

### `l11_neat_scruffy_output.txt` (from `l11_neat_scruffy.py`)

```text
A. S(1) vs S(2): shared terms (Jaccard) 0.00; terms 4 vs 6; truth tables differ on 4/16 inputs; as S(n) the index differs by 1
A. S(2) vs S(3): shared terms (Jaccard) 0.00; terms 6 vs 4; truth tables differ on 6/16 inputs; as S(n) the index differs by 1
A. S(1) vs S(3): shared terms (Jaccard) 0.00; terms 4 vs 4; truth tables differ on 10/16 inputs; as S(n) the index differs by 2
A. note: each form is 'at least n true' (n=1,2,3); 'exactly n true' would be a different function, e.g. exactly-1 differs from S(1) on 11 inputs
B. N=512 units, dictionary of 1000 random items; k items must be held and read out at once (300 trials each)
B. k= 1: shared code (20% noise) all-k correct 1.00; partitioned (512 units each, 20% noise) all-k correct 1.00
B. k= 2: shared code (20% noise) all-k correct 1.00; partitioned (256 units each, 20% noise) all-k correct 1.00
B. k= 4: shared code (20% noise) all-k correct 1.00; partitioned (128 units each, 20% noise) all-k correct 1.00
B. k= 8: shared code (20% noise) all-k correct 0.65; partitioned (64 units each, 20% noise) all-k correct 0.73
B. k=16: shared code (20% noise) all-k correct 0.00; partitioned (32 units each, 20% noise) all-k correct 0.00
B. k=32: shared code (20% noise) all-k correct 0.00; partitioned (16 units each, 20% noise) all-k correct 0.00
B. k=64: shared code (20% noise) all-k correct 0.00; partitioned (8 units each, 20% noise) all-k correct 0.00
C. max depth   4: 2-bit counter 0.615; 4-bit counter 1.000; 8-bit counter 1.000; stack 1.000
C. max depth   8: 2-bit counter 0.520; 4-bit counter 1.000; 8-bit counter 1.000; stack 1.000
C. max depth  16: 2-bit counter 0.504; 4-bit counter 0.940; 8-bit counter 1.000; stack 1.000
C. max depth  64: 2-bit counter 0.500; 4-bit counter 0.672; 8-bit counter 1.000; stack 1.000
C. two bracket types, depth 16, half the strings with one closer's type swapped: unbounded counter 0.500; stack 1.000
D. 8-input net, 16 hidden units, trained on 'at least 2 on': accuracy 1.000 on all 256 inputs
D. linear probe on the hidden layer recovers the count: R^2 = 0.937; rounded probe exact on 0.852 of inputs
D. first-layer weights per hidden unit: mean |std/mean| = 4.32 (0 would mean every input weighted equally, i.e. S(n) visible on the surface)
```

### `l12_self_model_output.txt` (from `l12_self_model.py`)

```text
A. program of 279 characters prints its own source exactly: True; and also computes: # fib(30) = 832040
B. machine predicts its own answer on 25 hypothetical inputs by interpreting its own description; prediction == actual run: True
B. it can also examine a recorded run step by step: n=5 took 28 steps; first steps [(0, 'set'), (1, 'set'), (2, 'jz'), (3, 'add'), (4, 'swap')]
C. predictor 'always 0': predicts its contrary outputs 0; the contrary actually outputs 1; right: False
C. predictor 'always 1': predicts its contrary outputs 1; the contrary actually outputs 0; right: False
C. predictor 'simulate, depth 1': predicts its contrary outputs 1; the contrary actually outputs 0; right: False
C. predictor 'simulate, depth 5': predicts its contrary outputs 1; the contrary actually outputs 0; right: False
C. predictor 'simulate, depth 50': predicts its contrary outputs 0; the contrary actually outputs 1; right: False
C. for every predictor P, contrary(P) does 1 - P(contrary(P)); no P is right about it (diagonal argument)
D. fib(3000) same answer: True; interpreted / executed time: 108.9x; interpreted with a full step trace: 171.9x; steps traced 15003
```

## 3. The shelf

### 3.1 Fetched for these lectures (`reference/sources/FETCH-LOG.tsv`)

All times America/New_York. HTTP 403 rows are refusals: nothing from them is quoted.

| File | URL | HTTP | Fetched |
|---|---|---|---|
| mirror-jokes.cognitive.txt | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/jokes.cognitive.txt | 200 | 2026-12-06 21:39 EST |
| mirror-CausalDiversity.txt | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/CausalDiversity.txt | 200 | 2026-12-06 21:39 EST |
| mirror-NegExp.mss.txt | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/NegExp.mss.txt | 200 | 2026-12-06 21:39 EST |
| mirror-AlienIntelligence.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/AlienIntelligence.html | 200 | 2026-12-06 21:39 EST |
| mirror-sciam.inherit.txt | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/sciam.inherit.txt | 200 | 2026-12-06 21:39 EST |
| mirror-Logoworks.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/Logoworks.html | 200 | 2026-12-06 21:39 EST |
| mirror-Laske.Interview.Music.txt | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/Laske.Interview.Music.txt | 200 | 2026-12-06 21:39 EST |
| mirror-TrueNames.Afterword.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/TrueNames.Afterword.html | 200 | 2026-12-06 21:39 EST |
| mirror-option.chapters.txt | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/option.chapters.txt | 200 | 2026-12-06 21:39 EST |
| mirror-Bibliography.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/Bibliography.html | 200 | 2026-12-06 21:39 EST |
| mirror-abstracts.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/abstracts.html | 200 | 2026-12-06 21:39 EST |
| mirror-minskybiog.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/minskybiog.html | 200 | 2026-12-06 21:39 EST |
| mirror-OLPC-1.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/OLPC-1.html | 200 | 2026-12-06 21:39 EST |
| mirror-OLPC-2.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/OLPC-2.html | 200 | 2026-12-06 21:39 EST |
| mirror-OLPC-3.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/OLPC-3.html | 200 | 2026-12-06 21:39 EST |
| mirror-OLPC-4.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/OLPC-4.html | 200 | 2026-12-06 21:39 EST |
| mirror-OLPC-5.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/OLPC-5.html | 200 | 2026-12-06 21:39 EST |
| mirror-Ebib.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/Ebib.html | 200 | 2026-12-06 21:39 EST |
| norberg-1989-oh179.pdf | https://conservancy.umn.edu/server/api/core/bitstreams/8ed0f0a7-727e-4d6a-a178-e97efaa63b7b/content | 200 | 2026-12-06 21:40 EST |
| aim-516-klines.pdf | https://courses.csail.mit.edu/6.803/pdf/aim-516.pdf | 200 | 2026-12-06 21:40 EST |
| csail-6803-pdf-index.html | https://courses.csail.mit.edu/6.803/pdf/ | 200 | 2026-12-06 21:40 EST |
| minsky-phd-1954.pdf | https://people.csail.mit.edu/brooks/idocs/Marvin_Minsky_PhD_Princeton_1953_1954.pdf | 200 | 2026-12-06 21:40 EST |
| wiki-Tag_system.txt | https://en.wikipedia.org/w/index.php?title=Tag_system&action=raw | 200 | 2026-12-06 21:41 EST |
| wiki-Counter_machine.txt | https://en.wikipedia.org/w/index.php?title=Counter_machine&action=raw | 200 | 2026-12-06 21:41 EST |
| wiki-SNARC.txt | https://en.wikipedia.org/w/index.php?title=SNARC&action=raw | 200 | 2026-12-06 21:41 EST |
| wiki-Marvin_Minsky.txt | https://en.wikipedia.org/w/index.php?title=Marvin_Minsky&action=raw | 200 | 2026-12-06 21:41 EST |
| wiki-Confocal_microscopy.txt | https://en.wikipedia.org/w/index.php?title=Confocal_microscopy&action=raw | 200 | 2026-12-06 21:41 EST |
| wiki-Society_of_Mind.txt | https://en.wikipedia.org/w/index.php?title=Society_of_Mind&action=raw | 200 | 2026-12-06 21:41 EST |
| wiki-Frame_artificial_intelligence.txt | https://en.wikipedia.org/w/index.php?title=Frame_(artificial_intelligence)&action=raw | 200 | 2026-12-06 21:41 EST |
| wiki-AI_winter.txt | https://en.wikipedia.org/w/index.php?title=AI_winter&action=raw | 200 | 2026-12-06 21:41 EST |
| wiki-Perceptron.txt | https://en.wikipedia.org/w/index.php?title=Perceptron&action=raw | 200 | 2026-12-06 21:41 EST |
| wiki-Universal_Turing_machine.txt | https://en.wikipedia.org/w/index.php?title=Universal_Turing_machine&action=raw | 200 | 2026-12-06 21:41 EST |
| wiki-Seymour_Papert.txt | https://en.wikipedia.org/w/index.php?title=Seymour_Papert&action=raw | 200 | 2026-12-06 21:41 EST |
| csail-2012-hinton.pdf | https://courses.csail.mit.edu/6.803/pdf/2012%20hinton.pdf | 200 | 2026-12-06 21:41 EST |
| csail-2016-go.pdf | https://courses.csail.mit.edu/6.803/pdf/2016%20go.pdf | 200 | 2026-12-06 21:41 EST |
| csail-turing.pdf | https://courses.csail.mit.edu/6.803/pdf/turing.pdf | 200 | 2026-12-06 21:41 EST |
| wiki-SNARC-full.txt | https://en.wikipedia.org/w/index.php?title=Stochastic_Neural_Analog_Reinforcement_Calculator&action=raw | 200 | 2026-12-06 21:41 EST |
| rosenblatt-1958.pdf | https://www.ling.upenn.edu/courses/cogs501/Rosenblatt1958.pdf | 403 | 2026-12-06 21:41 EST |
| olazaran-1996.html | https://journals.sagepub.com/doi/10.1177/030631296026003005 | 403 | 2026-12-06 21:41 EST |
| papert-1988-jstor.html | https://www.jstor.org/stable/20025140 | 200 | 2026-12-06 21:41 EST |
| block-1970.html | https://www.sciencedirect.com/science/article/pii/S0019995870904092 | 403 | 2026-12-06 21:41 EST |
| archive-perceptrons-meta.json | https://archive.org/metadata/perceptronsintro00mins | 200 | 2026-12-06 21:41 EST |
| archive-computation-meta.json | https://archive.org/metadata/computationfinit0000mins | 200 | 2026-12-06 21:41 EST |
| archive-som-meta.json | https://archive.org/metadata/societyofmind00mins | 200 | 2026-12-06 21:41 EST |
| wos-136.html | https://www.webofstories.com/play/marvin.minsky/136 | 200 | 2026-12-06 21:44 EST |
| wos-137.html | https://www.webofstories.com/play/marvin.minsky/137 | 200 | 2026-12-06 21:44 EST |
| wos-138.html | https://www.webofstories.com/play/marvin.minsky/138 | 200 | 2026-12-06 21:44 EST |
| ethw-edmonds.html | https://ethw.org/First-Hand:Recollections_of_my_Wartime_and_University_Experiences_in_Nuclear_Physics | 200 | 2026-12-06 21:56 ET |
| wiki-Hilberts_fifth_problem.txt | https://en.wikipedia.org/w/index.php?title=Hilbert%27s_fifth_problem&action=raw | 200 | 2026-12-06 22:33 ET |
| wiki-Emil_Leon_Post.txt | https://en.wikipedia.org/w/index.php?title=Emil_Leon_Post&action=raw | 200 | 2026-12-06 22:33 ET |
| wiki-Kakutanis_theorem_geometry.txt | https://en.wikipedia.org/w/index.php?title=Kakutani%27s_theorem_%28geometry%29&action=raw | 200 | 2026-12-06 22:33 ET |
| wiki-Martin_Davis_mathematician.txt | https://en.wikipedia.org/w/index.php?title=Martin_Davis_%28mathematician%29&action=raw | 200 | 2026-12-06 22:33 ET |
| wiki-Collatz_conjecture.txt | https://en.wikipedia.org/w/index.php?title=Collatz_conjecture&action=raw | 200 | 2026-12-06 22:33 ET |
| wiki-Borsuk-Ulam_theorem.txt | https://en.wikipedia.org/w/index.php?title=Borsuk%E2%80%93Ulam_theorem&action=raw | 200 | 2026-12-06 22:33 ET |
| (not saved) | https://doi.org/10.1090/pspum/005/0142452 -> https://www.ams.org/pspum/005 | 403 | 2026-12-06 22:37 ET |
| 2026-12-06T23:45 | https://onlinelibrary.wiley.com/doi/full/10.1207/s15516709cog0402_1 | 403 (Wiley bot block) | - |

### 3.2 The Minsky likeness reading shelf (`/workspace/minsky-likeness/reading/`)

Fetched 2026-12-06, about 8:00 to 8:30 PM ET, per its READING-LOG.md. URLs from its urls.tsv:

| File | URL |
|---|---|
| steps.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/steps.html |
| MatterMindModels.txt | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/MatterMindModels.txt |
| TuringLecture.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/TuringLecture/TuringLecture.html |
| PR1971.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/PR1971.html |
| frames.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/Frames/frames.html |
| ComputersCantThink.txt | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/ComputersCantThink.txt |
| MusicMindMeaning.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/MusicMindMeaning.html |
| SymbolicVsConnectionist.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/SymbolicVs.Connectionist.html |
| ConfocalMemoir.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/papers/ConfocalMemoir.html |
| EM-Introduction.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/Introduction.html |
| EM-eb1.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/eb1.html |
| EM-eb2.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/eb2.html |
| EM-eb3.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/eb3.html |
| EM-eb4.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/eb4.html |
| EM-eb5.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/eb5.html |
| EM-eb6.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/eb6.html |
| EM-eb7.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/eb7.html |
| EM-eb8.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/eb8.html |
| EM-eb9.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/eb9.html |
| bio.html | https://www.mit.edu/~dxh/marvin/web.media.mit.edu/~minsky/minskybiog.html |
| dartmouth.html | https://www-formal.stanford.edu/jmc/history/dartmouth/dartmouth.html |
| US3013467.pdf | https://patentimages.storage.googleapis.com/pdfs/US3013467.pdf |
| Minsky-1969-ch0.pdf | https://papers.baulab.info/papers/Minsky-1969.pdf |
| bottou-2017.pdf | https://leon.bottou.org/publications/pdf/perceptrons-2017.pdf |
| dailypapert-LUP.html | https://dailypapert.com/linearly-unrecognizable-patterns/ |
| Rosenblatt1958.pdf | https://www.ling.upenn.edu/courses/cogs501/Rosenblatt1958.pdf |
| DTIC_AD0256582_djvu.txt | https://archive.org/stream/DTIC_AD0256582/DTIC_AD0256582_djvu.txt |
| steps-scan.pdf | https://courses.csail.mit.edu/6.803/pdf/steps.pdf |

### 3.3 The seed shelf (`/workspace/minsky-seed/sources/`, S01–S19)

| ID | What | Kind | Used for (rule §) |
|---|---|---|---|
| S01 | ACM A.M. Turing Award page (P. H. Winston) | secondary, authoritative | dates, 1969 award, thesis committee, AI Lab, frames (§11-13) |
| S02 | Minsky's own "Brief Academic Biography" (mirror of web.media.mit.edu/~minsky) | primary | dates, his own claim about Perceptrons readers (§6) |
| S03 | Minsky's "Selected Publications" (mirror) | primary | bibliography, dates (§11-13), own-writings.md |
| S04 | Dartmouth proposal, Aug 31, 1955 (McCarthy, Minsky, Rochester, Shannon) | primary | §11 |
| S05 | "Steps Toward Artificial Intelligence", Proc. IRE Jan 1961: first page (PDF) + his §G on random nets (HTML) | primary | §10, §12 |
| S06 | Frames memo (AI Memo 306, June 1974): title block, first paragraph, his use of Wittgenstein | primary | §12, §15 |
| S07 | Patent US 3,013,467 first page (OCR) + his confocal memoir extracts | primary | §13 |
| S08 | Perceptrons expanded edition, Chapter 0 (scan, OCR), short extracts | primary | §1-5, §9, §10 |
| S09 | Minsky & Papert 1967 "Linearly Unrecognizable Patterns" (modern TRANSCRIPTION/summary) | primary-ish, check | §2, §3, §5 |
| S10 | Bottou foreword (2017), full text, CC BY-NC-ND; quotes 1988 Prologue and Papert 1988 | secondary | §7, §8 |
| S11 | Rosenblatt 1958 first page; Rosenblatt 1961 report Preface (OCR) | primary | §9 |
| S12 | Minsky & Papert 1971 Progress Report extracts | primary | §6, §10 |
| S13 | Minsky 1990/91 "Logical vs. Analogical..." extracts (quotes the 1988 Epilogue) | primary | §6, §8 |
| S14 | Olazaran 1996 abstract + endnotes (body paywalled) | secondary | §7 |
| S15 | Wikipedia + Yuxi Liu extracts, and what Block's 1970 review is reported to say | SECONDARY, unverified | §2, §3, §6, §9 (flagged) |
| S16 | MIT News obituary, Jan 25, 2016 | secondary | §11-13 |
| S17 | "Why People Think Computers Can't" (1982) opening | primary | §14, §15 |
| S18 | Princeton dissertation title pages (read from images) | primary | §11 |
| S19 | 1970 Turing Lecture header | primary | §13 |

### 3.4 The other likenesses (read in full before writing; see `reference/what-i-read.md`)

von Neumann (`/workspace/von-neumann-lectures`), Russell (`/workspace/russell-essays`), Wittgenstein (`/workspace/wittgenstein-lean-reply`, and the Nachlass text in `/workspace/wittgenstein-writings`, including `w-pi.txt`), Gödel (`/workspace/godel-lectures`), Feynman (`/workspace/feynman-lectures`), Leibniz (`/workspace/leibniz-lectures`, and `/workspace/minsky-seed/leibniz-mill.md`), Aristotle (`/workspace/aristotle-lectures`, with the English *De Anima* in `/workspace/aristotle-sources/english/soul.txt`).

## 4. Date disagreements named in the lectures

- **Matter, Mind and Models:** Proc. IFIP Congress 1965 vol. 1 pp. 45–49 (footer) vs "Published in Semantic Information Processing, MIT Press, 1968" (header), same shelf copy; 1995 editorial simplifications. Lecture XII uses 1965 for first publication.
- **K-Lines:** AI Memo 516, June 1979 (read, damaged OCR) vs *Cognitive Science* 4(2), 1980 (not read; Wiley 403).
- **The Society of Mind:** 1985 (ACM page, his own page), 1986 (catalogues), 1987 (his book list): "1985-87, sources differ".
- **Turing Award:** for 1969 (ACM); lecture in J. ACM 17(2), April 1970; his page says 1970. Both given.
- **Confocal microscope:** invented 1955 on his own account; US 3,013,467 filed Nov 7, 1957, granted Dec 19, 1961; his bibliography misprints the number and calls it "the 1956 patent application".
- **MIT AI Lab:** "early 1960s" (ACM) vs "the following year" after 1958 (MIT News) vs 1959 (his page); the source is named each time.
- **Dartmouth:** proposal dated Aug 31, 1955, for a study "during the summer of 1956".
- **Dissertation:** recommended for acceptance Dec 1953, degree 1954; title page title vs the short title in his bibliography.
- **Rosenblatt:** report 1961, book form 1962 (Spartan); dates of birth and death from a secondary source (S15).

## 5. Paraphrased, unread, or unverified

- *Perceptrons* Chapters 1–13 and the 1988 Prologue and Epilogue: unread. The Prologue is quoted only as Bottou quotes it, the Epilogue only as the 1990 essay quotes it. Chapter 5 (connectedness for order-limited machines) and Chapter 13 (the "sterile" judgment, via a secondary source) are reported, not vouched for. Theorem numbers for parity disagree between secondary sources and are not given as certain.
- *The Society of Mind* (1985–87), *Computation: Finite and Infinite Machines* (1967) and the published *Emotion Machine* (2006): unread. Lecture X quotes only the online drafts (EM-Introduction, EM-eb1–9).
- Monadology §17: only the phrase "en sorte qu'on y puisse entrer comme dans un moulin" is quoted; the rest is paraphrased.
- Blue Book page: the Wikilivres archive copy is marked "not proofread"; scan page 61, printed page 47 per the site metadata.
- The K-lines memo text is heavily damaged OCR; the level-band principle is paraphrased and unchecked.
- "it is easy to show that virtually all our conclusions also apply to feedforward networks of any depth": his claim (S02); no proof located.
- Translations from German (Wittgenstein) and French (Leibniz) are mine.
- Nothing is said about the circumstances of Rosenblatt's death, or about whether he answered the book: the shelf has nothing on either.

## 6. NEEDS_BROWSER (lend-only, sign-in, or refused fetches)

- https://archive.org/details/perceptronsintro00mins — *Perceptrons* (lend-only).
- https://archive.org/details/computationfinit0000mins — *Computation: Finite and Infinite Machines* (lend-only).
- https://archive.org/details/societyofmind00mins — *The Society of Mind* (lend-only).
- https://archive.org/details/emotionmachineco00mins — *The Emotion Machine* (lend-only).
- https://journals.sagepub.com/doi/10.1177/030631296026003005 — Olazaran 1996, full body (403); Olazaran 1993 likewise not obtained.
- https://www.jstor.org/stable/20025140 — Papert 1988, "One AI or Many?" (*Daedalus*), full text needs sign-in.
- https://www.sciencedirect.com/science/article/pii/S0019995870904092 — H. D. Block's 1970 review (403).
- https://www.ling.upenn.edu/courses/cogs501/Rosenblatt1958.pdf — Rosenblatt 1958 (403 from the box).
- https://www.jstor.org/stable/1970290 — Minsky 1961, *Annals of Mathematics* (sign-in).
- https://www.ams.org/pspum/005 — AMS PSPUM vol. 5, 1962 (403).
- Dyson's paper on spheres, and Schroeppel 1972 (not located open).
- https://onlinelibrary.wiley.com/doi/full/10.1207/s15516709cog0402_1 — "K-Lines", *Cognitive Science* 1980 (Wiley bot block, 403).
