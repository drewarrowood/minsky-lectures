import MinskyPerceptrons.Basic

/-!
# Parity has order |R|, for every finite retina

`parity_order_ge`: if a perceptron of order `k` computes parity on a finite retina `α`,
then `k ≥ |α|`. Proved for every finite `α` (so for every `n`, with `α = Fin n`).

The route is the parity-character argument, not Minsky and Papert's symmetrization:
for a predicate that ignores some point `p`, flipping `p` pairs the figures into couples of
opposite parity with equal value, so its signed sum `∑_X (-1)^|X| φ(X)` is `0`. A perceptron
of order `< |α|` therefore has signed sum `0`, while a perceptron that computes parity has
every signed term `≤ 0` and some term `< 0`.

`parity_order_le` and `parity_masks` give the matching upper bound: one predicate depending on
all `|α|` points does it, and so does a threshold of masks `[S ⊆ X]` with weights `-(-2)^|S|`.
-/

open Finset

namespace Minsky

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- Flipping a point the function ignores: the signed sum vanishes. -/
theorem signed_sum_eq_zero (f : Finset α → ℝ) (T : Finset α)
    (hf : ∀ X Y : Finset α, X ∩ T = Y ∩ T → f X = f Y) (p : α) (hp : p ∉ T) :
    ∑ X : Finset α, (-1 : ℝ) ^ X.card * f X = 0 := by
  have hu : (Finset.univ : Finset (Finset α)) = (insert p (univ.erase p)).powerset := by
    rw [Finset.insert_erase (mem_univ p), Finset.powerset_univ]
  rw [hu, Finset.sum_powerset_insert (Finset.notMem_erase p _)]
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_eq_zero fun t ht => ?_
  have hpt : p ∉ t := fun h => (Finset.notMem_erase p univ) (Finset.mem_powerset.1 ht h)
  rw [Finset.card_insert_of_notMem hpt]
  have : f (insert p t) = f t := hf _ _ (by
    ext q; simp only [mem_inter, mem_insert]
    constructor
    · rintro ⟨rfl | h, hq⟩
      · exact absurd hq hp
      · exact ⟨h, hq⟩
    · rintro ⟨h, hq⟩; exact ⟨Or.inr h, hq⟩)
  rw [this, pow_succ]; ring

/-- A set of fewer points than the retina misses some point. -/
theorem exists_not_mem_of_card_lt (T : Finset α) (h : T.card < Fintype.card α) :
    ∃ p, p ∉ T := by
  by_contra hc; push Not at hc
  have : T = univ := Finset.eq_univ_iff_forall.2 hc
  rw [this, Finset.card_univ] at h; exact lt_irrefl _ h

/-- **Parity has order at least `|R|`** (for every finite retina). -/
theorem parity_order_ge (k : ℕ) (h : ComputesWithOrder (α := α) k (fun X => Odd X.card)) :
    Fintype.card α ≤ k := by
  by_contra hk; push Not at hk
  obtain ⟨ι, _, φ, T, w, θ, hT, hψ⟩ := h
  obtain ⟨p0, -⟩ := exists_not_mem_of_card_lt (∅ : Finset α) (by simp; omega)
  -- the signed sum of `vote - θ` is zero
  have hzero : ∑ X : Finset α, (-1 : ℝ) ^ X.card * (vote φ w X - θ) = 0 := by
    have hi : ∀ i, ∑ X : Finset α, (-1 : ℝ) ^ X.card * (if φ i X then 1 else 0) = 0 := by
      intro i
      obtain ⟨p, hp⟩ := exists_not_mem_of_card_lt (T i) (lt_of_le_of_lt (hT i).1 hk)
      exact signed_sum_eq_zero _ (T i) (fun X Y hXY => by rw [(hT i).2 X Y hXY]) p hp
    have hc : ∑ X : Finset α, (-1 : ℝ) ^ X.card * θ = 0 :=
      signed_sum_eq_zero (fun _ => θ) ∅ (fun _ _ _ => rfl) p0 (Finset.notMem_empty _)
    have hX : ∀ X : Finset α, (-1 : ℝ) ^ X.card * (vote φ w X - θ) =
        ∑ i, w i * ((-1 : ℝ) ^ X.card * (if φ i X then 1 else 0)) - (-1 : ℝ) ^ X.card * θ := by
      intro X
      rw [mul_sub, vote, Finset.mul_sum]
      congr 1
      exact Finset.sum_congr rfl fun i _ => by ring
    rw [Finset.sum_congr rfl fun X _ => hX X, Finset.sum_sub_distrib, Finset.sum_comm, hc]
    simp_rw [← Finset.mul_sum, hi]
    simp
  -- but every signed term is ≤ 0, and the term for `{p0}` is < 0
  have hneg : ∑ X : Finset α, (-1 : ℝ) ^ X.card * (vote φ w X - θ) <
      ∑ _X : Finset α, (0 : ℝ) := by
    refine Finset.sum_lt_sum (fun X _ => ?_) ⟨{p0}, mem_univ _, ?_⟩
    · rcases Nat.even_or_odd X.card with he | ho
      · rw [he.neg_one_pow, one_mul]
        exact sub_nonpos.2 (not_lt.1 fun hlt =>
          (Nat.not_odd_iff_even.2 he) ((hψ X).2 hlt))
      · rw [ho.neg_one_pow]
        have := (hψ X).1 ho; linarith
    · have : θ < vote φ w {p0} := (hψ {p0}).1 (by simp)
      simp; linarith
  simp at hneg; linarith

/-- The matching upper bound: one predicate that looks at every point. -/
theorem parity_order_le : ComputesWithOrder (α := α) (Fintype.card α) (fun X => Odd X.card) := by
  refine ⟨Unit, inferInstance, fun _ X => decide (Odd X.card), fun _ => univ, fun _ => 1, 0,
    fun _ => ⟨by simp, fun X Y h => by simp only [inter_univ] at h; rw [h]⟩, fun X => ?_⟩
  by_cases h : Odd X.card <;> simp [vote, h]

/-- The order of parity is exactly `|R|`: least `k` with a perceptron of order `k`. -/
theorem parity_order_eq (k : ℕ) :
    ComputesWithOrder (α := α) k (fun X => Odd X.card) ↔ Fintype.card α ≤ k := by
  constructor
  · exact parity_order_ge k
  · rintro hk
    obtain ⟨ι, hι, φ, T, w, θ, hT, hψ⟩ := (parity_order_le (α := α))
    exact ⟨ι, hι, φ, T, w, θ, fun i => ⟨(hT i).1.trans hk, (hT i).2⟩, hψ⟩

/-- Parity as a threshold of masks: `∑_{S ⊆ X} -(-2)^|S| = -(1-2)^|X| = -(-1)^|X|`, which is
`1` for odd `|X|` and `-1` for even. This uses the mask `[R ⊆ X]` of size `|R|`. -/
theorem parity_masks (X : Finset α) :
    Odd X.card ↔ (0 : ℝ) < ∑ S : Finset α, -(-2 : ℝ) ^ S.card * (if S ⊆ X then 1 else 0) := by
  have h1 : ∑ S : Finset α, -(-2 : ℝ) ^ S.card * (if S ⊆ X then 1 else 0) =
      -∑ S ∈ X.powerset, (-2 : ℝ) ^ S.card * 1 ^ (X.card - S.card) := by
    rw [← Finset.sum_neg_distrib]
    rw [← Finset.sum_filter_add_sum_filter_not univ (fun S => S ⊆ X)]
    have hf : (univ.filter fun S : Finset α => S ⊆ X) = X.powerset := by
      ext S; simp
    rw [hf]
    rw [Finset.sum_eq_zero (s := univ.filter fun S : Finset α => ¬ S ⊆ X) (fun S hS => by
      simp only [mem_filter] at hS; simp [hS.2])]
    simp only [add_zero, one_pow, mul_one]
    refine Finset.sum_congr rfl fun S hS => ?_
    simp [Finset.mem_powerset.1 hS]
  rw [h1, Finset.sum_pow_mul_eq_add_pow]
  norm_num
  rcases Nat.even_or_odd X.card with he | ho
  · rw [he.neg_one_pow]; simp [Nat.not_odd_iff_even.2 he]
  · rw [ho.neg_one_pow]; simp [ho]

end Minsky
