import MinskyPerceptrons.Parity

/-!
# Looking Inside, Lectures I and II: a probe is a perceptron

* `probe_parity_ge` (Lecture I). A linear probe `θ < ∑ wᵢ uᵢ(X)` whose features `uᵢ` are
  *real-valued* and each depend on at most `k` points of the retina can read parity only if
  `k ≥ |R|`. This is the order theorem for parity (`Minsky.parity_order_ge`, first series)
  with real features in place of 0/1 predicates; the proof is the same signed-sum argument.
* `unit_support` (Lecture II). In a layered network whose units each read at most `k` units of
  the layer below (any real function of them), a unit at depth `d` depends on at most `k ^ d`
  input points.
* `bounded_fanin_no_parity` (Lecture II). Hence a linear probe on depth-`d` units of a fan-in-`k`
  network reads parity on `n` points only if `n ≤ k ^ d`.

What these do NOT say: nothing about units with unbounded fan-in (attention reads every
earlier position; a Gamba unit reads the whole retina), nothing about learning, nothing about
what a network trained by gradient descent will find.
-/

open Finset

namespace Minsky.LookingInside

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- A real-valued feature `f` depends only on the points of `T`. -/
def RDependsOn (f : Finset α → ℝ) (T : Finset α) : Prop :=
  ∀ X Y : Finset α, X ∩ T = Y ∩ T → f X = f Y

/-- **A probe on local features cannot read parity** (Lecture I). -/
theorem probe_parity_ge {ι : Type} [Fintype ι] (u : ι → Finset α → ℝ) (T : ι → Finset α)
    (k : ℕ) (hT : ∀ i, (T i).card ≤ k ∧ RDependsOn (u i) (T i))
    (w : ι → ℝ) (θ : ℝ) (h : ∀ X : Finset α, Odd X.card ↔ θ < ∑ i, w i * u i X) :
    Fintype.card α ≤ k := by
  by_contra hk; push Not at hk
  obtain ⟨p0, -⟩ := exists_not_mem_of_card_lt (∅ : Finset α) (by simp; omega)
  have hzero : ∑ X : Finset α, (-1 : ℝ) ^ X.card * ((∑ i, w i * u i X) - θ) = 0 := by
    have hi : ∀ i, ∑ X : Finset α, (-1 : ℝ) ^ X.card * u i X = 0 := by
      intro i
      obtain ⟨p, hp⟩ := exists_not_mem_of_card_lt (T i) (lt_of_le_of_lt (hT i).1 hk)
      exact signed_sum_eq_zero _ (T i) (hT i).2 p hp
    have hc : ∑ X : Finset α, (-1 : ℝ) ^ X.card * θ = 0 :=
      signed_sum_eq_zero (fun _ => θ) ∅ (fun _ _ _ => rfl) p0 (Finset.notMem_empty _)
    have hX : ∀ X : Finset α, (-1 : ℝ) ^ X.card * ((∑ i, w i * u i X) - θ) =
        ∑ i, w i * ((-1 : ℝ) ^ X.card * u i X) - (-1 : ℝ) ^ X.card * θ := by
      intro X
      rw [mul_sub, Finset.mul_sum]
      congr 1
      exact Finset.sum_congr rfl fun i _ => by ring
    rw [Finset.sum_congr rfl fun X _ => hX X, Finset.sum_sub_distrib, Finset.sum_comm, hc]
    simp_rw [← Finset.mul_sum, hi]
    simp
  have hneg : ∑ X : Finset α, (-1 : ℝ) ^ X.card * ((∑ i, w i * u i X) - θ) <
      ∑ _X : Finset α, (0 : ℝ) := by
    refine Finset.sum_lt_sum (fun X _ => ?_) ⟨{p0}, mem_univ _, ?_⟩
    · rcases Nat.even_or_odd X.card with he | ho
      · rw [he.neg_one_pow, one_mul]
        exact sub_nonpos.2 (not_lt.1 fun hlt =>
          (Nat.not_odd_iff_even.2 he) ((h X).2 hlt))
      · rw [ho.neg_one_pow]
        have := (h X).1 ho; linarith
    · have : θ < ∑ i, w i * u i {p0} := (h {p0}).1 (by simp)
      simp; linarith
  simp at hneg; linarith

/-- Units of a layered network of fan-in at most `k`. Depth 0: an input point (1 if black).
Depth `d+1`: any real function `g` of at most `k` units of depth `d`. -/
inductive IsUnit (k : ℕ) : ℕ → (Finset α → ℝ) → Prop
  | input (p : α) : IsUnit k 0 (fun X => if p ∈ X then 1 else 0)
  | node {d m : ℕ} (hm : m ≤ k) (u : Fin m → Finset α → ℝ) (hu : ∀ j, IsUnit k d (u j))
      (g : (Fin m → ℝ) → ℝ) : IsUnit k (d + 1) (fun X => g (fun j => u j X))

omit [Fintype α] in
/-- **Receptive field of a bounded fan-in unit** (Lecture II): at most `k ^ d` input points. -/
theorem unit_support (k d : ℕ) (f : Finset α → ℝ) (h : IsUnit k d f) :
    ∃ T : Finset α, T.card ≤ k ^ d ∧ RDependsOn f T := by
  induction h with
  | input p =>
    refine ⟨{p}, by simp, fun X Y hXY => ?_⟩
    have hp : p ∈ X ↔ p ∈ Y := by
      constructor <;> intro hq
      · have h1 : p ∈ X ∩ {p} := by simp [hq]
        rw [hXY] at h1; exact (mem_inter.1 h1).1
      · have h1 : p ∈ Y ∩ {p} := by simp [hq]
        rw [← hXY] at h1; exact (mem_inter.1 h1).1
    simp [hp]
  | @node d m hm u hu g ih =>
    choose T hT using ih
    refine ⟨Finset.univ.biUnion T, ?_, ?_⟩
    · calc (univ.biUnion T).card ≤ ∑ j, (T j).card := card_biUnion_le
        _ ≤ ∑ _j : Fin m, k ^ d := sum_le_sum fun j _ => (hT j).1
        _ = m * k ^ d := by simp
        _ ≤ k * k ^ d := Nat.mul_le_mul_right _ hm
        _ = k ^ (d + 1) := by ring
    · intro X Y hXY
      have hj : ∀ j, u j X = u j Y := fun j => (hT j).2 X Y (by
        have hsub : T j ⊆ univ.biUnion T := subset_biUnion_of_mem T (mem_univ j)
        calc X ∩ T j = (X ∩ univ.biUnion T) ∩ T j := by
              rw [inter_assoc, inter_eq_right.2 hsub]
          _ = (Y ∩ univ.biUnion T) ∩ T j := by rw [hXY]
          _ = Y ∩ T j := by rw [inter_assoc, inter_eq_right.2 hsub])
      simp only [hj]

/-- **A probe on depth-`d`, fan-in-`k` units reads parity only if `|R| ≤ k ^ d`** (Lecture II). -/
theorem bounded_fanin_no_parity (k d : ℕ) {ι : Type} [Fintype ι] (u : ι → Finset α → ℝ)
    (hu : ∀ i, IsUnit k d (u i)) (w : ι → ℝ) (θ : ℝ)
    (h : ∀ X : Finset α, Odd X.card ↔ θ < ∑ i, w i * u i X) :
    Fintype.card α ≤ k ^ d := by
  choose T hT using fun i => unit_support k d (u i) (hu i)
  exact probe_parity_ge u T (k ^ d) hT w θ h

/-- Example: on 9 points, a fan-in-2 network needs depth at least 4 (2³ = 8 < 9). -/
theorem nine_points_fanin_two_depth_three (u : Fin 3 → Finset (Fin 9) → ℝ)
    (hu : ∀ i, IsUnit 2 3 (u i)) (w : Fin 3 → ℝ) (θ : ℝ) :
    ¬ ∀ X : Finset (Fin 9), Odd X.card ↔ θ < ∑ i, w i * u i X := by
  intro h
  have := bounded_fanin_no_parity 2 3 u hu w θ h
  simp at this

end Minsky.LookingInside

-- axioms
#print axioms Minsky.LookingInside.probe_parity_ge
#print axioms Minsky.LookingInside.unit_support
#print axioms Minsky.LookingInside.bounded_fanin_no_parity
#print axioms Minsky.LookingInside.nine_points_fanin_two_depth_three
