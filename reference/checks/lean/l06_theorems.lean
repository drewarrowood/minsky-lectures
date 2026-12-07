import MinskyPerceptrons.Parity
import MinskyPerceptrons.Gamba
import MinskyPerceptrons.DiameterLimited

/-!
# Lecture VI — the Perceptrons theorems (companion to `l06_theorems.py`)

Every statement below is (a) a theorem, proved for all sizes, with no `sorry` and no
`native_decide`. Proofs are in `MinskyPerceptrons/`.

* Part A/B — `parity_order_ge`: on a retina of `n` points, a perceptron computing parity has
  order `≥ n`; `parity_order_le`: order `n` suffices. (Python: least order `n` for n = 1 … 7
  by LP; the n = 6 symmetrized polynomial with 6 sign changes. Lean's proof uses the
  parity character instead of symmetrization.)
* `parity_masks`: parity is the threshold of `∑_{S ⊆ X} -(-2)^|S| > 0`.
* Part D — `gamba_parity`: units `[|X| ≥ k]` (order 1), weights `(-1)^(k+1)`, threshold 1/2,
  compute parity for every `n`. (Python: exhaustive for n = 1 … 12.)
* Part C — `theorem_0_8`: for every `m`, predicates whose supports span fewer than `m`
  columns cannot compute connectedness on the four figures `fig m a b`.
  (Python: one 9 × 40 grid, windows 9 and 20 wide.)
-/

namespace L06

open Minsky

example (n k : ℕ) (h : ComputesWithOrder (α := Fin n) k (fun X => Odd X.card)) : n ≤ k := by
  simpa using parity_order_ge k h

example (n : ℕ) : ComputesWithOrder (α := Fin n) n (fun X => Odd X.card) := by
  simpa using (parity_order_le (α := Fin n))

example (n : ℕ) (X : Finset (Fin n)) :
    Odd X.card ↔ (1/2 : ℝ) < ∑ k ∈ Finset.range n, (-1 : ℝ) ^ k *
      (if (k : ℝ) + 1/2 < ∑ p : Fin n, (if {p} ⊆ X then (1:ℝ) else 0) then 1 else 0) := by
  simpa using gamba_parity X

example := @Minsky.Plane.theorem_0_8

end L06
