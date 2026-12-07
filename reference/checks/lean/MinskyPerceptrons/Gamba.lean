import MinskyPerceptrons.Basic

set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false

/-!
# A Gamba-style two-level net computes parity, for every n

First level: `n` units, unit `k` (for `k = 0, …, n-1`) fires when `k + 1/2 < ∑_p [p ∈ X]`,
i.e. when `|X| ≥ k + 1`. Each unit is a threshold of masks of size 1, so each has order 1.
Second level: weights `(-1)^k`, threshold `1/2`. The alternating sum of the units that fire is
`1 - 1 + 1 - … ` with `|X|` terms, which is `1` if `|X|` is odd and `0` if even.
-/

open Finset

namespace Minsky

/-- `∑_{k<s} (-1)^k` is `1` for odd `s` and `0` for even `s`. -/
theorem alt_sum_range (s : ℕ) :
    ∑ k ∈ range s, (-1 : ℝ) ^ k = if Odd s then 1 else 0 := by
  induction s with
  | zero => simp
  | succ s ih =>
    rw [Finset.sum_range_succ, ih]
    rcases Nat.even_or_odd s with he | ho
    · have : Odd (s + 1) := he.add_one
      simp [this, Nat.not_odd_iff_even.2 he, he.neg_one_pow]
    · have : ¬ Odd (s + 1) := Nat.not_odd_iff_even.2 ho.add_one
      simp [this, ho, ho.neg_one_pow]

/-- The second level, written with the count `s = |X| ≤ n`. -/
theorem gamba_count (n s : ℕ) (hs : s ≤ n) :
    ∑ k ∈ range n, (-1 : ℝ) ^ k * (if k < s then 1 else 0) = if Odd s then 1 else 0 := by
  rw [← alt_sum_range s]
  have : range s = (range n).filter (fun k => k < s) := by
    ext k; simp only [mem_range, mem_filter]; omega
  rw [this, Finset.sum_filter]
  exact Finset.sum_congr rfl fun k _ => by split_ifs <;> simp

/-- The first-level units are order-1: `|X|` is the sum of the size-1 masks `[{p} ⊆ X]`. -/
theorem card_eq_sum_masks {α : Type*} [Fintype α] [DecidableEq α] (X : Finset α) :
    (X.card : ℝ) = ∑ p : α, (if {p} ⊆ X then 1 else 0) := by
  simp only [singleton_subset_iff]
  rw [Finset.sum_boole]; simp [Finset.filter_mem_eq_inter]

/-- **Gamba two-level net, every `n`.** On a retina of `n` points, `X` has odd size iff
`1/2 < ∑_{k<n} (-1)^k [k + 1/2 < ∑_p [{p} ⊆ X]]`. -/
theorem gamba_parity {α : Type*} [Fintype α] [DecidableEq α] (X : Finset α) :
    Odd X.card ↔ (1/2 : ℝ) < ∑ k ∈ range (Fintype.card α), (-1 : ℝ) ^ k *
      (if (k : ℝ) + 1/2 < ∑ p : α, (if {p} ⊆ X then (1:ℝ) else 0) then 1 else 0) := by
  have hunit : ∀ k : ℕ, ((k : ℝ) + 1/2 < ∑ p : α, (if {p} ⊆ X then (1:ℝ) else 0)) ↔
      k < X.card := by
    intro k
    rw [← card_eq_sum_masks]
    constructor
    · intro h
      have : (k : ℝ) < X.card := by linarith
      exact_mod_cast this
    · intro h
      have : (k : ℝ) + 1 ≤ X.card := by exact_mod_cast h
      linarith
  simp_rw [hunit]
  rw [gamba_count _ _ (Finset.card_le_univ X)]
  split_ifs with h <;> simp [h] <;> norm_num

end Minsky
