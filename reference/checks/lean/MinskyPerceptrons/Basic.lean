import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Group.Finset.Powerset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Ring.Parity
import Mathlib.Basic.Real.Basic
import Mathlib.Data.Fintype.Powerset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Push

/-!
# Perceptrons: basic definitions

A *figure* on a finite retina `α` is a finite set `X : Finset α` (the black points).
A predicate `φ : Finset α → Bool` *depends only on* `T` when figures that agree on `T`
get the same value. A perceptron of *order* `k` is a linear threshold
`θ < ∑ i, w i * [φ i X]` of finitely many predicates, each depending only on a set of at most
`k` points. No restriction is placed on the predicates themselves beyond that.
-/

open Finset

namespace Minsky

variable {α : Type*} [DecidableEq α]

/-- `φ` depends only on the points of `T`. -/
def DependsOn (φ : Finset α → Bool) (T : Finset α) : Prop :=
  ∀ X Y : Finset α, X ∩ T = Y ∩ T → φ X = φ Y

/-- The weighted vote of a family of predicates on a figure. -/
noncomputable def vote {ι : Type} [Fintype ι] (φ : ι → Finset α → Bool) (w : ι → ℝ)
    (X : Finset α) : ℝ :=
  ∑ i, w i * (if φ i X then 1 else 0)

/-- `ψ` is computed by some perceptron of order at most `k`: finitely many predicates, each
depending only on at most `k` points, combined by real weights and a real threshold. -/
def ComputesWithOrder (k : ℕ) (ψ : Finset α → Prop) : Prop :=
  ∃ (ι : Type) (_ : Fintype ι) (φ : ι → Finset α → Bool) (T : ι → Finset α)
    (w : ι → ℝ) (θ : ℝ),
    (∀ i, (T i).card ≤ k ∧ DependsOn (φ i) (T i)) ∧
    ∀ X, (ψ X ↔ θ < vote φ w X)

/-- A *mask* `[S ⊆ X]` depends only on the points of `S`. -/
theorem mask_dependsOn (S : Finset α) :
    DependsOn (fun X => decide (S ⊆ X)) S := by
  unfold DependsOn
  intro X Y h
  have : S ⊆ X ↔ S ⊆ Y := by
    constructor <;> intro hs
    · have : S ⊆ X ∩ S := subset_inter hs subset_rfl
      rw [h] at this; exact this.trans inter_subset_left
    · have : S ⊆ Y ∩ S := subset_inter hs subset_rfl
      rw [← h] at this; exact this.trans inter_subset_left
  simp [this]

/-- If `φ` depends only on `T`, then `φ X = φ (X ∩ T)`. -/
theorem DependsOn.eq_inter {φ : Finset α → Bool} {T : Finset α}
    (h : DependsOn φ T) (X : Finset α) : φ X = φ (X ∩ T) := by
  unfold DependsOn at h
  exact h _ _ (by rw [inter_assoc, inter_self])

/-- **Balanced-family obstruction (a finite Farkas certificate).**
Let `pos` and `neg` be finite families of figures with nonnegative weights `y`.
If for every set `T` of at most `k` points and every pattern `P ⊆ T` the positive and the
negative figures showing pattern `P` on `T` carry the same total weight, and the positive
weight is not zero, then no perceptron of order `≤ k` can say yes on all of `pos` and no on
all of `neg`. -/
theorem not_computes_of_balanced [Fintype α] (k : ℕ) (ψ : Finset α → Prop)
    (pos neg : Finset (Finset α)) (y : Finset α → ℝ) (hy : ∀ X, 0 ≤ y X)
    (hpos : ∀ X ∈ pos, ψ X) (hneg : ∀ X ∈ neg, ¬ ψ X)
    (hbal : ∀ T : Finset α, T.card ≤ k → ∀ P ⊆ T,
      ∑ X ∈ pos, y X * (if X ∩ T = P then 1 else 0) =
      ∑ X ∈ neg, y X * (if X ∩ T = P then 1 else 0))
    (hnz : 0 < ∑ X ∈ pos, y X) :
    ¬ ComputesWithOrder k ψ := by
  rintro ⟨ι, _, φ, T, w, θ, hT, hψ⟩
  -- each predicate has the same weighted sum over `pos` and over `neg`
  have key : ∀ i, ∑ X ∈ pos, y X * (if φ i X then (1:ℝ) else 0) =
      ∑ X ∈ neg, y X * (if φ i X then (1:ℝ) else 0) := by
    intro i
    have expand : ∀ X : Finset α, (if φ i X then (1:ℝ) else 0) =
        ∑ P ∈ (T i).powerset, (if X ∩ T i = P then 1 else 0) *
          (if φ i P then (1:ℝ) else 0) := by
      intro X
      rw [Finset.sum_eq_single (X ∩ T i)]
      · simp [(hT i).2.eq_inter X]
      · intro P _ hP; simp only [Ne.symm hP, ite_false, zero_mul]
      · intro h; exact absurd (Finset.mem_powerset.2 inter_subset_right) h
    have ex2 : ∀ s : Finset (Finset α), ∑ X ∈ s, y X * (if φ i X then (1:ℝ) else 0) =
        ∑ P ∈ (T i).powerset, ∑ X ∈ s, y X * ((if X ∩ T i = P then 1 else 0) *
          (if φ i P then (1:ℝ) else 0)) := by
      intro s
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun X _ => by rw [expand X, Finset.mul_sum]
    rw [ex2, ex2]
    refine Finset.sum_congr rfl fun P hP => ?_
    have := hbal (T i) (hT i).1 P (Finset.mem_powerset.1 hP)
    calc ∑ X ∈ pos, y X * ((if X ∩ T i = P then 1 else 0) * (if φ i P then (1:ℝ) else 0))
        = (∑ X ∈ pos, y X * (if X ∩ T i = P then 1 else 0)) * (if φ i P then 1 else 0) := by
          rw [Finset.sum_mul]; refine Finset.sum_congr rfl fun _ _ => by ring
      _ = (∑ X ∈ neg, y X * (if X ∩ T i = P then 1 else 0)) * (if φ i P then 1 else 0) := by
          rw [this]
      _ = _ := by
          rw [Finset.sum_mul]; refine Finset.sum_congr rfl fun _ _ => by ring
  have hconst : ∑ X ∈ pos, y X = ∑ X ∈ neg, y X := by
    have := hbal ∅ (by simp) ∅ subset_rfl
    simpa using this
  have hsum : ∑ X ∈ pos, y X * (vote φ w X - θ) = ∑ X ∈ neg, y X * (vote φ w X - θ) := by
    have e : ∀ s : Finset (Finset α), ∑ X ∈ s, y X * (vote φ w X - θ) =
        ∑ i, w i * ∑ X ∈ s, y X * (if φ i X then (1:ℝ) else 0) - θ * ∑ X ∈ s, y X := by
      intro s
      simp only [vote, mul_sub, Finset.sum_sub_distrib, Finset.mul_sum]
      rw [Finset.sum_comm]
      congr 1
      · refine Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
      · exact Finset.sum_congr rfl fun _ _ => by ring
    rw [e, e, hconst]
    simp_rw [key]
  have hl : 0 < ∑ X ∈ pos, y X * (vote φ w X - θ) := by
    obtain ⟨X0, hX0, hyX0⟩ : ∃ X ∈ pos, 0 < y X := by
      by_contra hc; push Not at hc
      exact absurd hnz (not_lt.2 (Finset.sum_nonpos fun X hX =>
        le_antisymm (hc X hX) (hy X) |>.le))
    refine Finset.sum_pos' (fun X hX => mul_nonneg (hy X)
      (sub_nonneg.2 ((hψ X).1 (hpos X hX)).le)) ⟨X0, hX0, mul_pos hyX0
        (sub_pos.2 ((hψ X0).1 (hpos X0 hX0)))⟩
  have hr : ∑ X ∈ neg, y X * (vote φ w X - θ) ≤ 0 :=
    Finset.sum_nonpos fun X hX => mul_nonpos_of_nonneg_of_nonpos (hy X)
      (sub_nonpos.2 (not_lt.1 fun h => hneg X hX ((hψ X).2 h)))
  linarith

end Minsky
