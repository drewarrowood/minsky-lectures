import MinskyPerceptrons.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.Interval.Set.Basic

set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false

/-!
# Theorem 0.8: no diameter-limited perceptron computes connectedness

Retina: the grid `ℕ × ℕ` (row, column); any finite window of it is covered.
A predicate *depends only on* a set `T` of cells; it is *column-limited by `m`* when any two
cells of `T` are fewer than `m` columns apart (any support of diameter `< m`, in the Euclidean
or the chessboard metric, is column-limited by `m`).

The figures `fig m a b` (for `a b : Bool`) are four horizontal strands (rows 0, 2, 4, 6,
columns 2 … m+2) whose left ends are joined in pattern `a` and right ends in pattern `b`:
pattern `false` joins rows 0–2 and 4–6; pattern `true` joins rows 2–4 and runs an outer loop
joining rows 0 and 6. Same pattern at both ends: two loops; different patterns: one loop.

* `four_figures`: the abstract argument. If every support misses the left region or the right
  region, every predicate satisfies `φ(X₀₀) + φ(X₁₁) = φ(X₀₁) + φ(X₁₀)`, so no threshold of
  them says yes on `X₀₁, X₁₀` and no on `X₀₀, X₁₁`.
* `fig_connected_iff`: `fig m a b` is 4-connected iff `a ≠ b`, for every `m`.
* `theorem_0_8`: for every `m`, no perceptron whose predicates are column-limited by `m`
  computes 4-connectedness on the four figures `fig m a b` (each `7 × (m+5)` cells).
-/

namespace Minsky.Plane

/-- A cell: (row, column). -/
abbrev Cell := ℕ × ℕ

/-- `φ` depends only on the cells in `T`. -/
def DependsOn {α : Type*} (φ : Set α → Bool) (T : Set α) : Prop :=
  ∀ X Y : Set α, X ∩ T = Y ∩ T → φ X = φ Y

/-- Weighted vote. -/
noncomputable def vote {α : Type*} {ι : Type} [Fintype ι] (φ : ι → Set α → Bool) (w : ι → ℝ)
    (X : Set α) : ℝ :=
  ∑ i, w i * (if φ i X then 1 else 0)

/-- **The abstract four-figure argument.** -/
theorem four_figures {α : Type*} {ι : Type} [Fintype ι] (φ : ι → Set α → Bool)
    (T : ι → Set α) (hdep : ∀ i, DependsOn (φ i) (T i)) (L R : Set α)
    (hLR : ∀ i, Disjoint (T i) L ∨ Disjoint (T i) R) (X : Bool → Bool → Set α)
    (hXL : ∀ a b b', X a b \ R = X a b' \ R) (hXR : ∀ a a' b, X a b \ L = X a' b \ L)
    (w : ι → ℝ) (θ : ℝ) :
    ¬ (θ < vote φ w (X false true) ∧ θ < vote φ w (X true false) ∧
        vote φ w (X false false) ≤ θ ∧ vote φ w (X true true) ≤ θ) := by
  rintro ⟨h1, h2, h3, h4⟩
  have key : ∀ i, φ i (X false false) = φ i (X false true) ∧
      φ i (X true true) = φ i (X true false) ∨
      φ i (X false false) = φ i (X true false) ∧ φ i (X true true) = φ i (X false true) := by
    intro i
    have restrict : ∀ (Y Z : Set α) (S : Set α), Disjoint (T i) S → Y \ S = Z \ S →
        φ i Y = φ i Z := by
      intro Y Z S hS hYZ
      apply hdep i
      ext p; constructor
      · rintro ⟨hp, hT⟩
        have : p ∈ Y \ S := ⟨hp, fun hs => Set.disjoint_left.1 hS hT hs⟩
        rw [hYZ] at this; exact ⟨this.1, hT⟩
      · rintro ⟨hp, hT⟩
        have : p ∈ Z \ S := ⟨hp, fun hs => Set.disjoint_left.1 hS hT hs⟩
        rw [← hYZ] at this; exact ⟨this.1, hT⟩
    rcases hLR i with hL | hR
    · exact Or.inr ⟨restrict _ _ L hL (hXR _ _ _), restrict _ _ L hL (hXR _ _ _)⟩
    · exact Or.inl ⟨restrict _ _ R hR (hXL _ _ _), restrict _ _ R hR (hXL _ _ _)⟩
  have hsum : vote φ w (X false false) + vote φ w (X true true) =
      vote φ w (X false true) + vote φ w (X true false) := by
    simp only [vote, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rcases key i with ⟨e1, e2⟩ | ⟨e1, e2⟩ <;> rw [e1, e2] <;> ring
  linarith

/-! ## The figures and 4-connectedness -/

/-- Four-neighbour adjacency. -/
def Adj4 (p q : Cell) : Prop :=
  (p.1 = q.1 ∧ (p.2 + 1 = q.2 ∨ q.2 + 1 = p.2)) ∨ (p.2 = q.2 ∧ (p.1 + 1 = q.1 ∨ q.1 + 1 = p.1))

/-- `p` and `q` are joined by a 4-path inside `X`. -/
def Joined (X : Set Cell) : Cell → Cell → Prop :=
  Relation.ReflTransGen (fun a b => a ∈ X ∧ b ∈ X ∧ Adj4 a b)

/-- `X` is nonempty and any two of its cells are joined inside `X`. -/
def Connected (X : Set Cell) : Prop :=
  X.Nonempty ∧ ∀ p ∈ X, ∀ q ∈ X, Joined X p q

theorem Joined.symm {X : Set Cell} {p q : Cell} (h : Joined X p q) : Joined X q p := by
  induction h with
  | refl => exact Relation.ReflTransGen.refl
  | tail _ hab ih =>
    exact Relation.ReflTransGen.head ⟨hab.2.1, hab.1, by unfold Adj4 at *; omega⟩ ih

/-- A horizontal run of cells inside `X` is joined. -/
theorem hseg {X : Set Cell} (r c₁ c₂ : ℕ) (h : c₁ ≤ c₂)
    (hm : ∀ c, c₁ ≤ c → c ≤ c₂ → (r, c) ∈ X) : Joined X (r, c₁) (r, c₂) := by
  induction c₂, h using Nat.le_induction with
  | base => exact Relation.ReflTransGen.refl
  | succ k hk ih =>
    refine Relation.ReflTransGen.tail (ih fun c h1 h2 => hm c h1 (by omega)) ⟨hm k hk (by omega),
      hm (k+1) (by omega) le_rfl, ?_⟩
    unfold Adj4; simp

/-- A vertical run of cells inside `X` is joined. -/
theorem vseg {X : Set Cell} (c r₁ r₂ : ℕ) (h : r₁ ≤ r₂)
    (hm : ∀ r, r₁ ≤ r → r ≤ r₂ → (r, c) ∈ X) : Joined X (r₁, c) (r₂, c) := by
  induction r₂, h using Nat.le_induction with
  | base => exact Relation.ReflTransGen.refl
  | succ k hk ih =>
    refine Relation.ReflTransGen.tail (ih fun r h1 h2 => hm r h1 (by omega)) ⟨hm k hk (by omega),
      hm (k+1) (by omega) le_rfl, ?_⟩
    unfold Adj4; simp

/-- A set closed under adjacency inside `X` cannot be left by a path. -/
theorem not_connected_of_cut (X A : Set Cell) (a b : Cell) (ha : a ∈ X) (haA : a ∈ A)
    (hb : b ∈ X) (hbA : b ∉ A) (hcl : ∀ p q, p ∈ A → q ∈ X → Adj4 p q → q ∈ A) :
    ¬ Connected X := by
  rintro ⟨-, hc⟩
  have : ∀ q, Joined X a q → q ∈ A := by
    intro q hq
    induction hq with
    | refl => exact haA
    | tail _ hst ih => exact hcl _ _ ih hst.2.1 hst.2.2
  exact hbA (this b (hc a ha b hb))

/-- Every cell joined to one root: connected. -/
theorem connected_of_root (X : Set Cell) (r : Cell) (hr : r ∈ X)
    (h : ∀ p ∈ X, Joined X p r) : Connected X :=
  ⟨⟨r, hr⟩, fun p hp q hq => Relation.ReflTransGen.trans (h p hp) (h q hq).symm⟩

/-- The four figures. -/
def fig (m : ℕ) (a b : Bool) : Set Cell := {p |
  ((p.1 = 0 ∨ p.1 = 2 ∨ p.1 = 4 ∨ p.1 = 6) ∧ 2 ≤ p.2 ∧ p.2 ≤ m + 2) ∨
  (a = false ∧ p.2 = 2 ∧ (p.1 ≤ 2 ∨ (4 ≤ p.1 ∧ p.1 ≤ 6))) ∨
  (a = true ∧ ((p.2 = 2 ∧ 2 ≤ p.1 ∧ p.1 ≤ 4) ∨ (p.2 = 0 ∧ p.1 ≤ 6) ∨
    ((p.1 = 0 ∨ p.1 = 6) ∧ p.2 ≤ 2))) ∨
  (b = false ∧ p.2 = m + 2 ∧ (p.1 ≤ 2 ∨ (4 ≤ p.1 ∧ p.1 ≤ 6))) ∨
  (b = true ∧ ((p.2 = m + 2 ∧ 2 ≤ p.1 ∧ p.1 ≤ 4) ∨ (p.2 = m + 4 ∧ p.1 ≤ 6) ∨
    ((p.1 = 0 ∨ p.1 = 6) ∧ m + 2 ≤ p.2 ∧ p.2 ≤ m + 4)))}

theorem mem_fig (m : ℕ) (a b : Bool) (r c : ℕ) : (r, c) ∈ fig m a b ↔
  ((r = 0 ∨ r = 2 ∨ r = 4 ∨ r = 6) ∧ 2 ≤ c ∧ c ≤ m + 2) ∨
  (a = false ∧ c = 2 ∧ (r ≤ 2 ∨ (4 ≤ r ∧ r ≤ 6))) ∨
  (a = true ∧ ((c = 2 ∧ 2 ≤ r ∧ r ≤ 4) ∨ (c = 0 ∧ r ≤ 6) ∨ ((r = 0 ∨ r = 6) ∧ c ≤ 2))) ∨
  (b = false ∧ c = m + 2 ∧ (r ≤ 2 ∨ (4 ≤ r ∧ r ≤ 6))) ∨
  (b = true ∧ ((c = m + 2 ∧ 2 ≤ r ∧ r ≤ 4) ∨ (c = m + 4 ∧ r ≤ 6) ∨
    ((r = 0 ∨ r = 6) ∧ m + 2 ≤ c ∧ c ≤ m + 4))) := Iff.rfl

/-- Unfold membership in a figure with concrete ends, then let `omega` finish. -/
macro "figmem" : tactic => `(tactic| ((try simp only [mem_fig, Bool.false_eq_true,
  Bool.true_eq_false, true_and, false_and, false_or, or_false, and_false, true_or, or_true,
  and_true] at *) <;> omega))

/-- Same pattern at both ends `false`: rows 0–2 never touch rows 4–6. -/
theorem fig_ff_not_connected (m : ℕ) : ¬ Connected (fig m false false) := by
  refine not_connected_of_cut _ {p | p.1 ≤ 2} (0, 2) (6, 2) ?_ (by simp) ?_ (by simp) ?_
  · figmem
  · figmem
  · rintro ⟨pr, pc⟩ ⟨qr, qc⟩ hp hq hadj
    simp only [Set.mem_ofPred_eq] at hp ⊢
    unfold Adj4 at hadj; simp only at hadj
    figmem

/-- Same pattern at both ends `true`: the inner loop never touches the outer loop. -/
theorem fig_tt_not_connected (m : ℕ) : ¬ Connected (fig m true true) := by
  refine not_connected_of_cut _ {p | 2 ≤ p.1 ∧ p.1 ≤ 4 ∧ 2 ≤ p.2 ∧ p.2 ≤ m + 2}
    (2, 2) (0, 0) ?_ (by simp) ?_ (by simp) ?_
  · figmem
  · figmem
  · rintro ⟨pr, pc⟩ ⟨qr, qc⟩ hp hq hadj
    simp only [Set.mem_ofPred_eq] at hp ⊢
    unfold Adj4 at hadj; simp only at hadj
    figmem

/-- Left `false`, right `true`: one loop through every cell. -/
theorem fig_ft_connected (m : ℕ) : Connected (fig m false true) := by
  have J0 : ∀ r, r = 0 ∨ r = 2 ∨ r = 4 ∨ r = 6 → Joined (fig m false true) (r, 2) (0, 2) := by
    have e02 : Joined (fig m false true) (2, 2) (0, 2) :=
      (vseg 2 0 2 (by omega) fun r h1 h2 => by figmem).symm
    have e46 : Joined (fig m false true) (4, 2) (6, 2) := vseg 2 4 6 (by omega) fun r h1 h2 => by figmem
    have e6 : Joined (fig m false true) (6, 2) (0, 2) :=
      ((hseg 6 2 (m+4) (by omega) fun c h1 h2 => by figmem).trans
        (vseg (m+4) 0 6 (by omega) fun r h1 h2 => by figmem).symm).trans
        (hseg 0 2 (m+4) (by omega) fun c h1 h2 => by figmem).symm
    rintro r (rfl | rfl | rfl | rfl)
    · exact Relation.ReflTransGen.refl
    · exact e02
    · exact e46.trans e6
    · exact e6
  have Jrow : ∀ r c, r = 0 ∨ r = 2 ∨ r = 4 ∨ r = 6 → 2 ≤ c → c ≤ m + 2 →
      Joined (fig m false true) (r, c) (0, 2) := fun r c hr h1 h2 =>
    (hseg r 2 c h1 fun c' a1 a2 => by figmem).symm.trans (J0 r hr)
  refine connected_of_root (fig m false true) (0, 2) (by figmem) ?_
  rintro ⟨r, c⟩ hp
  have hp' := (mem_fig m false true r c).1 hp
  simp only [Bool.false_eq_true, Bool.true_eq_false, true_and, false_and, false_or, or_false,
    and_false] at hp'
  by_cases hs : (r = 0 ∨ r = 2 ∨ r = 4 ∨ r = 6) ∧ 2 ≤ c ∧ c ≤ m + 2
  · exact Jrow r c hs.1 hs.2.1 hs.2.2
  by_cases hl : c = 2
  · subst hl
    by_cases hr : r ≤ 2
    · exact (vseg 2 r 2 hr fun r' h1 h2 => by figmem).trans (J0 2 (by omega))
    · exact (vseg 2 r 6 (by omega) fun r' h1 h2 => by figmem).trans (J0 6 (by omega))
  by_cases hc : c = m + 2
  · subst hc
    exact (vseg (m+2) r 4 (by omega) fun r' h1 h2 => by figmem).trans
      (Jrow 4 (m+2) (by omega) (by omega) le_rfl)
  by_cases hc4 : c = m + 4
  · subst hc4
    exact (vseg (m+4) 0 r (by omega) fun r' h1 h2 => by figmem).symm.trans
      ((hseg 0 (m+2) (m+4) (by omega) fun c' h1 h2 => by figmem).symm.trans
        (Jrow 0 (m+2) (by omega) (by omega) le_rfl))
  · have hr : r = 0 ∨ r = 6 := by omega
    exact (hseg r c (m+4) (by omega) fun c' h1 h2 => by figmem).trans
      ((hseg r (m+2) (m+4) (by omega) fun c' h1 h2 => by figmem).symm.trans
        (Jrow r (m+2) (by omega) (by omega) le_rfl))

/-- Left `true`, right `false`: one loop through every cell. -/
theorem fig_tf_connected (m : ℕ) : Connected (fig m true false) := by
  have J0 : ∀ r, r = 0 ∨ r = 2 ∨ r = 4 ∨ r = 6 → Joined (fig m true false) (r, m+2) (0, m+2) := by
    have e02 : Joined (fig m true false) (2, m+2) (0, m+2) :=
      (vseg (m+2) 0 2 (by omega) fun r h1 h2 => by figmem).symm
    have e46 : Joined (fig m true false) (4, m+2) (6, m+2) :=
      vseg (m+2) 4 6 (by omega) fun r h1 h2 => by figmem
    have e6 : Joined (fig m true false) (6, m+2) (0, m+2) :=
      ((hseg 6 0 (m+2) (by omega) fun c h1 h2 => by figmem).symm.trans
        (vseg 0 0 6 (by omega) fun r h1 h2 => by figmem).symm).trans
        (hseg 0 0 (m+2) (by omega) fun c h1 h2 => by figmem)
    rintro r (rfl | rfl | rfl | rfl)
    · exact Relation.ReflTransGen.refl
    · exact e02
    · exact e46.trans e6
    · exact e6
  have Jrow : ∀ r c, r = 0 ∨ r = 2 ∨ r = 4 ∨ r = 6 → 2 ≤ c → c ≤ m + 2 →
      Joined (fig m true false) (r, c) (0, m+2) := fun r c hr h1 h2 =>
    (hseg r c (m+2) h2 fun c' a1 a2 => by figmem).trans (J0 r hr)
  refine connected_of_root (fig m true false) (0, m+2) (by figmem) ?_
  rintro ⟨r, c⟩ hp
  have hp' := (mem_fig m true false r c).1 hp
  simp only [Bool.false_eq_true, Bool.true_eq_false, true_and, false_and, false_or, or_false,
    and_false] at hp'
  by_cases hs : (r = 0 ∨ r = 2 ∨ r = 4 ∨ r = 6) ∧ 2 ≤ c ∧ c ≤ m + 2
  · exact Jrow r c hs.1 hs.2.1 hs.2.2
  by_cases hc : c = m + 2
  · subst hc
    by_cases hr : r ≤ 2
    · exact (vseg (m+2) r 2 hr fun r' h1 h2 => by figmem).trans (J0 2 (by omega))
    · exact (vseg (m+2) r 6 (by omega) fun r' h1 h2 => by figmem).trans
        (J0 6 (by omega))
  by_cases hl : c = 2
  · subst hl
    exact (vseg 2 r 4 (by omega) fun r' h1 h2 => by figmem).trans
      (Jrow 4 2 (by omega) le_rfl (by omega))
  by_cases hc0 : c = 0
  · subst hc0
    exact (vseg 0 0 r (by omega) fun r' h1 h2 => by figmem).symm.trans
      ((hseg 0 0 2 (by omega) fun c' h1 h2 => by figmem).trans
        (Jrow 0 2 (by omega) le_rfl (by omega)))
  · have hr : r = 0 ∨ r = 6 := by omega
    exact (hseg r c 2 (by omega) fun c' h1 h2 => by figmem).trans
      (Jrow r 2 (by omega) le_rfl (by omega))

/-- **Connectedness of the four figures, every `m`:** connected iff the ends differ. -/
theorem fig_connected_iff (m : ℕ) (a b : Bool) : Connected (fig m a b) ↔ a ≠ b := by
  cases a <;> cases b <;> simp [fig_ff_not_connected, fig_tt_not_connected,
    fig_ft_connected, fig_tf_connected]

/-- **Theorem 0.8, every `m`.** No perceptron whose predicates each look at cells fewer than
`m` columns apart computes 4-connectedness, already on the four figures `fig m a b`. -/
theorem theorem_0_8 (m : ℕ) {ι : Type} [Fintype ι] (φ : ι → Set Cell → Bool)
    (T : ι → Set Cell) (hdep : ∀ i, DependsOn (φ i) (T i))
    (hlim : ∀ i, ∀ p ∈ T i, ∀ q ∈ T i, p.2 < q.2 + m) (w : ι → ℝ) (θ : ℝ) :
    ¬ ∀ a b, (Connected (fig m a b) ↔ θ < vote φ w (fig m a b)) := by
  intro h
  refine four_figures φ T hdep {p | p.2 ≤ 2} {p | m + 2 ≤ p.2} ?_ (fig m) ?_ ?_ w θ
    ⟨(h false true).1 ((fig_connected_iff m _ _).2 (by decide)),
     (h true false).1 ((fig_connected_iff m _ _).2 (by decide)),
     not_lt.1 fun hl => absurd ((h false false).2 hl) ((fig_connected_iff m _ _).not.2 (by simp)),
     not_lt.1 fun hl => absurd ((h true true).2 hl) ((fig_connected_iff m _ _).not.2 (by simp))⟩
  · intro i
    by_contra hc
    simp only [Set.not_disjoint_iff, not_or] at hc
    obtain ⟨⟨p, hpT, hpL⟩, ⟨q, hqT, hqR⟩⟩ := hc
    have := hlim i q hqT p hpT
    simp only [Set.mem_ofPred_eq] at hpL hqR
    omega
  · intro a b b'
    ext ⟨r, c⟩
    simp only [Set.mem_sdiff, Set.mem_ofPred_eq, mem_fig]
    cases a <;> cases b <;> cases b' <;> simp <;> omega
  · intro a a' b
    ext ⟨r, c⟩
    simp only [Set.mem_sdiff, Set.mem_ofPred_eq, mem_fig]
    cases a <;> cases a' <;> cases b <;> simp <;> omega

end Minsky.Plane
