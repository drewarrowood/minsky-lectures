# Progress (Minsky lectures) — started 2026-12-06 21:40 ET
- [x] Step 1 read + reference/what-i-read.md (21:45)
- [ ] Step 2 plan + README.md
- [ ] Step 3 lectures 00..12
- [ ] Step 4 rules, ledger, quote check, site, git
Drew (via parent, 21:37 ET): "Pull whatever sources you want." Save fetched sources in reference/sources/ with URL+date; lend-only -> NEEDS_BROWSER list.
- 21:50 sources fetched: mirror papers, Norberg OH 1989, Web of Stories 151 transcripts (sources/wos/), PhD thesis PDF + OCR p5-24 + image-verified quotes, K-lines AIM-516, Wikipedia secondaries, AlexNet, AlphaGo, Turing 1950. rules.md written.
- 21:53 L00 done: 8,054 words, quotes 106/0 missing; reference/checks/l00_dates.py ALL FOUND (29 claims). Next: L01 forty-neurons.
- 22:01 L01 done: 8,100 words, quotes 0 missing; check l01_snarc.py (toy reward-only learner, table saved).
- 22:17 L02 done: 8,170 words, quotes 0 missing; checks l02_partition.lean (kernel; axioms propext/choice/Quot.sound) + l02_cycles.py. Found: p.5-17 example wrong as typed; p.5-18 bound not sharp (s^2-s). Ack page names SNARC/Edmonds/Newman/Miller; thesis ONR-sponsored.
- 22:24 L03 done: 8,031 words, quotes 0 missing; check l03_steps.py (mesa climber + islands). Found: 'perhaps 10^10' is 2e9. Fixed L01 section numbering (III not IV).
- 22:29 L04 part 1 on disk (2.3k words, check l04_confocal.py done). Resuming after interruption.
- 22:30 L04 done (~8.0k words, quotes 0 missing). Next L05 finite-machines.
- 22:41 L05 done: 8,842 words, quotes 79/0 missing; checks l05_machines.py (tag A-C, 2-counter compiler D, break-on-purpose F) + l05_spheres.py (Borsuk-Ulam/Kakutani numeric; 2011 two-function Kakutani is false). Record: Whitney->Borsuk, J.Robinson->Montgomery-Zippin, Post 1923 vs 1943. Next L06 the-theorems (Perceptrons).
- 22:50 L06 done: 8,181 words, quotes 69/0 missing; checks l06_theorems.py (parity LP order=n for n<=7; Thm 0.8 four-strand figures, identity+LP, break-on-purpose; Gamba parity n<=12) + l06_euler.py (1967 transcription 'connected OR hole has order 2' fails on 3x3/3x4: order 3). check_quotes.py fix: em dash at line end no longer eaten by hyphen-join (all earlier lectures still 0 missing). Next L07 interference.
- 23:31 L07 done: 8,043 words, quotes 0 missing; check l07_rosenblatt.py (fixed random A-units fan-in<6 never parity; backprop parity n<=8; 4x4 connectedness 97.7% vs order-2 90.5%). Found 1971 Gamba belief (wrong). Rosenblatt 1958 PDF on shelf is an HTML error page -> NEEDS_BROWSER. NOTE: run numpy checks with OMP_NUM_THREADS=1 (box load ~57). Next L08 frames.
- 23:38 L08 done: 8145 words, 113 quotes / 0 missing; check l08_frames (B 'all' now on 5-element universe). Next L09 k-lines (aim-516.txt).
- 23:46 L09 done: 8071 words, 0 missing; check l09_klines (persistence from self-excitation not cross-exclusion; no drop-out without detector; cancellation keeps flat+rigid; K-recursion 1.6% wiring; Willshaw vs localist). Wiley CogSci 1980 403 -> NEEDS_BROWSER. Next L10 emotion machine.
- 23:54 L10 done: 8021 words, 111 quotes / 0 missing; check l10_critics (Brent 2000/2000; budget B-brain 79 false 'stuck' with inputs; maze detour fools progress critic; selector 32 vs bisection 35 evals). Next L11 logical-vs-analogical.
- 00:01 L11 done: 8450 words, 0 missing; check l11_neat_scruffy (S(n) Jaccard 0 / index 1; parallel paradox symmetric, both fail k=16; counter vs stack; probe R2 0.937). Next L12 answering-the-room.
- 00:10 L12 done: 9139 words, 129 quotes / 0 missing; check l12_self_model (quine 279 chars True; self-prediction 25/25; every predictor wrong on its contrary; interpreter 109x, traced 172x). Gödel/Russell/Leibniz (deny premise 2)/Wittgenstein dissent left standing. Next: L04 top-up, README, ledger, site, commit.
- 00:11 L04 topped up (Leibniz paragraph -> L12); L12 adds Aristotle's eye to the mill answer.
- 00:12 full quote check 1316/0; reference/sources-and-checks.md written.
- 00:13 README.md syllabus written.
- 00:14 site built into docs/ (18 pages, 156 internal links, 0 broken).
- 00:14 .gitignore (dissertation PDF, phd-ocr, third-party PDFs); git init; local commit c837209. NOT pushed. All steps done.
- 01:58 Dec 7 (Lisp/Lean pass) L00-L12 lectures rewritten with Lisp blocks + Lean blocks; quotes 1324/0 missing; Lisp ports all in reference/checks/lisp/ (l06_euler SAME; l07 still running, PID 2872381, output file written on completion; placeholder @@L07D@@ in L07 to fill). Docs script: /workspace/minsky-lectures-work/edit_docs.py (README + sources-and-checks, needs @@ROSEN@@ filled in lisp_section.md). site/build.py has lisp/lean labels. .gitignore has numpy-src. Remaining: fill L07, run edit_docs.py, rebuild, commit as drewarrowood, git pull --rebase, push, verify.
Mon Dec  7 02:49:03 EST 2026
- 02:48 killed l07 PID 2872381 (95 min wall, 30 min CPU, stuck after part C with no D output). Profiling and speeding D (train-mlp 1500 epochs on 8000x16 with 64 hidden + least-squares).
Mon Dec  7 02:53:53 EST 2026
- 02:53 killed the quadratic to-dvec (ELT on lists) that stalled D; connected-p matches 11506; 20 MLP epochs 2.8s CPU / 9.8s wall (load ~35). Full l07 started via nohup, pid in minsky-lectures-work/l07.pid, log minsky-lectures-work/l07.log. Expected ~3.5 min CPU, ~12-20 min wall under load.
Mon Dec  7 03:07:16 EST 2026
- 03:04 l07 output IDENTICAL to Python (full size, 9m12s wall / 2m37s CPU). Filled @@L07D@@ and @@ROSEN@@. edit_docs.py run. check_quotes 1324/0. Words 107,613 -> 121,237. No @@ left. Site rebuild next (in this step).
Mon Dec  7 03:26:32 EST 2026
- 03:05 site rebuilt, 162 local links, 0 broken; lisp and lean fences labeled on lecture pages. Committing as drewarrowood, then git pull --rebase and push.
Mon Dec  7 03:27:35 EST 2026
- 03:27 pushed 0e299b0; pull --rebase was already up to date. Site https://drewarrowood.github.io/minsky-lectures/ and /interference/ return 200; interference shows 3 Lisp blocks and 1 Lean block (Common Lisp / Lean 4 labels), including "every line is the same".
Mon Dec  7 03:28:18 EST 2026
- 03:28 index page listed only the Python check names; site/build.py now lists Lisp, Python and Lean for each lecture (same-lecture files only). 0 broken links. Follow-up commit and push.
Mon Dec  7 03:29:07 EST 2026
- 03:30 HEAD 0a1a985 (main Lisp/Lean work is 0e299b0). Working tree clean. Site index and lecture pages name Lisp, Python and Lean.
