# Lean 4 versions of the checks

Every Python check in `reference/checks/` has a Lean 4 file here with the same name
(`lNN_name.py` → `lNN_name.lean`). The Perceptrons theorems are proved in
`MinskyPerceptrons/`; the lecture files import them.

Every claim in this README is labelled **(a) theorem**. A claim is either **proved for all
sizes**, or **checked on a stated finite case** (by `decide`, which the Lean kernel checks,
or by `native_decide`, which trusts compiled code too). A result that is only computed and
printed is labelled **`#eval` (computed, not proved)**. Nothing here is proved with `sorry`.

* Lean `v4.34.1` (`lean-toolchain`), Mathlib `v4.34.1` (commit `d13f23b723b8`, `lake-manifest.json`).
* Build: `lake exe cache get && lake build` in this folder. The build log is `build_output.txt`.
* `Axioms.lean` prints the axioms of every named theorem; output in `axioms_output.txt`.
  No theorem depends on `sorryAx`. The `native_decide` theorems show an extra axiom whose
  name ends in `native_decide.ax_1_1`.
* `grep -rn sorry --include=*.lean` finds the word only in comments: 0 `sorry` in proofs.
* `native_decide` is used in 4 places: `labels`, `balanced`, `pos_weight`
  (`MinskyPerceptrons/ConnectedOrHole.lean`) and `de_mol_collatz` (`l05_machines.lean`).

## The Perceptrons theorems (`MinskyPerceptrons/`)

Definitions (`Basic.lean`): a figure is a set `X` of points of a finite retina; a predicate
*depends only on* a set `T` if figures that agree on `T` get the same value; a perceptron of
order `k` is `θ < ∑ wᵢ·[φᵢ(X)]` with real weights and every `φᵢ` depending only on at most
`k` points. No other restriction is placed on the predicates.

| Python (`l06_theorems.py`, `l06_euler.py`, `l07_rosenblatt.py`) | Lean theorem | Status |
|---|---|---|
| A. least order for parity is `n`, LP for n = 1…7 | `parity_order_ge`: computing parity on `n` points needs order `≥ n`; `parity_order_le`, `parity_order_eq`: order `n` is enough, so the order is exactly `n` | (a) proved for every `n` |
| B. n = 6: the group-averaged polynomial has 6 sign changes | not formalized; the Lean proof of the lower bound uses another route (below) | Python only |
| (no Python part) | `parity_masks`: `X` has odd size iff `∑_{S⊆X} −(−2)^{|S|} > 0` | (a) proved for every `n` |
| D. Gamba-style two-level net, exhaustive for n = 1…12 | `gamba_parity`: `n` order-1 units `[|X| ≥ k]` with weights `(−1)^{k+1}` and threshold 1/2 compute parity | (a) proved for every `n` |
| C. Theorem 0.8 figures on a 9 × 40 grid; windows 9 and 20 wide; LP infeasible | `four_figures`, `fig_connected_iff`, `theorem_0_8`: for every `m`, no perceptron whose predicates each look at cells fewer than `m` columns apart computes 4-connectedness on the four figures `fig m a b` (7 × (m+5) cells) | (a) proved for every `m` |
| `l06_euler.py`: "connected OR hole" needs order 3, not 2, on the 3 × 3 retina | `connected_or_hole_not_order_two`: no perceptron of order ≤ 2 computes it on 3 × 3 | (a) finite case, 3 × 3, with `native_decide` |
| `l07_rosenblatt.py` B: XOR is not order 1 | `xor_not_order_one` (from `parity_order_ge`) | (a) proved |

How the parity proof goes (`Parity.lean`). If a function of figures ignores some point `p`,
pair each figure with the one that differs only at `p`: the two have opposite parity and the
same value, so `∑_X (−1)^{|X|} f(X) = 0` (`signed_sum_eq_zero`). In a perceptron of order
`< n` every predicate ignores some point, so the signed sum of `vote − θ` is 0. If the
perceptron computed parity, every signed term would be `≤ 0` and the term for a one-point
figure `< 0`. Contradiction. This is a direct degree argument, not the symmetrization route.

How Theorem 0.8 goes (`DiameterLimited.lean`). The four figures are four horizontal strands
whose left ends are joined in pattern `a` and right ends in pattern `b`. A predicate that looks
at fewer than `m` columns misses the left end or the right end, so it gives
`φ(X₀₀) + φ(X₁₁) = φ(X₀₁) + φ(X₁₀)`; summing with the weights, no threshold separates the
connected `X₀₁, X₁₀` from the disconnected `X₀₀, X₁₁`. Connectedness of each figure is proved
for every `m` by explicit paths (connected) or a closed cut set (disconnected).

How the 3 × 3 result goes (`ConnectedOrHole.lean`). `not_computes_of_balanced` (proved in
general in `Basic.lean`) says: if weighted "yes" figures and weighted "no" figures show every
pattern on every set of ≤ k points with the same total weight, no perceptron of order ≤ k
separates them. The weights (21 yes, 26 no figures, integers) come from
`scripts/cert_connected_or_hole.py` (an LP, then an exact rational null-space solve); Lean
checks the balance and the 47 labels with `native_decide`. The labels use search certificates
whose soundness is proved (`ConnCert.sound`, `DisconnCert.sound`, `HoleCert.sound`,
`NoHoleCert.sound`). Lean does not prove that order 3 is enough; that is the Python LP only.

## One file per Python check

| Python | Lean file | Built around | Status |
|---|---|---|---|
| `l00_dates.py` (dates found in sources) | `l00_dates.lean` | `itinerary_sorted`, `age_at_death` (= 88) | (a) by `decide`; Lean checks the order and arithmetic of the dates, not the sources |
| `l01_snarc.py` (toy learning machine) | `l01_snarc.lean` | `reward_up`, `reward_le_one`: the reward rule only raises a control and never past 1; `#eval table` | (a) proved for all values; the simulation is `#eval` (computed, not proved), with its own random generator, so its numbers differ from the Python's |
| `l02_cycles.py` D, E | `l02_cycles.lean` | `rep_of_ge`, `not_rep`: the sharp threshold is `s² − s` for every `s ≥ 2`; `cycles_ten`, `three_distinct`, `typed_examples_same`: N = 10, /F/ = {2,3} has exactly 3 gap cycles, and the two typed on p. 5-17 are one cycle | (a) proved for every `s`; the N = 10 cases by `decide` after a general enumeration lemma (`mem_comps`) |
| `l02_partition.lean` (already Lean) | `l02_partition.lean` | `minsky_5_18`: every `N ≥ s² − 1` is `p·s + q·(s+1)` | (a) proved for every `s`; copy of `../l02_partition.lean` with narrower imports |
| `l03_steps.py` | `l03_steps.lean` | `islands_factor`, `worst_cases`, `mesa_flat` | (a) by `decide` |
| `l04_confocal.py` claim 1 | `l04_confocal.lean` | `table`: relative signal `1, 3/5, 3/11, 3/35, …` at z = 0, 0.5, 1, 2, …; `rel_antitone`: it falls with defocus; `#eval slabFraction` = 0.718 and 0.025 | (a) exact values and the monotonicity are proved; the slab sum is `#eval` |
| `l05_machines.py` A, B | `l05_machines.lean` | `wiki_example` (halts after 5 steps with `Hcccccca`); `de_mol_collatz` (n = 1…40) | (a) `decide` and `native_decide` respectively; parts C, D stay in Python |
| `l05_spheres.py` | `l05_spheres.lean` | `borsuk_ulam_circle`: a continuous function around a circle is equal at some pair of opposite points | (a) proved (dimension 1 only); the 2-sphere cases stay numerical in Python |
| `l06_euler.py` | `l06_euler.lean` | `connected_or_hole_not_order_two` | (a) finite case, `native_decide` |
| `l06_theorems.py` | `l06_theorems.lean` | `parity_order_ge`, `parity_order_le`, `gamba_parity`, `theorem_0_8` restated for `Fin n` | (a) proved for all sizes |
| `l07_rosenblatt.py` B | `l07_rosenblatt.lean` | `xor_not_order_one`; `rule_on_xor`: the error-correction rule cycles at epoch 3 on raw XOR and converges at epoch 8 with `x₁x₂` added | (a) proved; `rule_on_xor` by `decide` |
| `l08_frames.py` B | `l08_frames.lean` | `most_fails` (the hand example), `all_holds` | (a) `decide`; proved for all lists |
| `l09_klines.py` B | `l09_klines.lean` | `accumulate_box_chair_table` (keeps `top = flat`, `rigid = yes`), `accumulate_antitone` | (a) `decide`; proved |
| `l10_critics.py` A | `l10_critics.lean` | `must_repeat`: a map on `N` states repeats within `N` steps; `#eval brent` | (a) proved for every finite set; Brent's algorithm is `#eval` |
| `l11_neat_scruffy.py` A | `l11_neat_scruffy.lean` | `differences`: S(1)/S(2) differ on 4 of 16 inputs, S(2)/S(3) on 6, S(1)/S(3) on 10, exactly-1/S(1) on 11 | (a) `decide` |
| `l12_self_model.py` C | `l12_self_model.lean` | `contrary_wins`, `no_universal_predictor` | (a) proved for every type |

Parts of the Python checks not listed above (random simulations, LPs over random draws,
numerical optimization, eigenvalues, back-propagation) are not in Lean.
