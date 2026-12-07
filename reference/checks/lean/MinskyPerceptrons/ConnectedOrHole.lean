import MinskyPerceptrons.Basic
import Mathlib.Logic.Relation
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Finset.BooleanAlgebra
import Mathlib.Tactic.Positivity

/-!
# "[X connected OR X has a hole] has order 2" fails on the 3 × 3 retina

Retina: the 3 × 3 grid `Fin 3 × Fin 3`. Conventions (same as `l06_euler.py`): black cells are
4-connected, white cells 8-connected; a *hole* is a white 8-component with no border cell;
the empty figure is not connected.

`connected_or_hole_not_order_two`: no perceptron of order `≤ 2` (any predicates, each looking
at `≤ 2` cells) computes `ψ X = [X connected ∨ X has a hole]` on this retina, so its order
there is at least 3.

The proof is `not_computes_of_balanced` with an integer certificate found by linear
programming and solved exactly (`scripts/cert_connected_or_hole.py`): 21 figures with
`ψ = yes` and 26 with `ψ = no`, weighted so that every pattern on every set of `≤ 2` cells has
the same total weight on both sides. Three finite facts are checked by `native_decide`
(compiled evaluation, trusted in addition to the kernel): the labels of the 47 figures, via
search certificates whose soundness is proved below; the balance equations; and that the
positive weight is not zero.
-/

open Finset

namespace Minsky.Grid3

abbrev Pt := Fin 3 × Fin 3

/-- 4-neighbours. -/
def Adj4 (p q : Pt) : Prop :=
  (p.1 = q.1 ∧ (p.2.val + 1 = q.2.val ∨ q.2.val + 1 = p.2.val)) ∨
  (p.2 = q.2 ∧ (p.1.val + 1 = q.1.val ∨ q.1.val + 1 = p.1.val))

/-- 8-neighbours. -/
def Adj8 (p q : Pt) : Prop :=
  p ≠ q ∧ p.1.val ≤ q.1.val + 1 ∧ q.1.val ≤ p.1.val + 1 ∧
    p.2.val ≤ q.2.val + 1 ∧ q.2.val ≤ p.2.val + 1

instance : DecidableRel Adj4 := fun p q => by unfold Adj4; infer_instance
instance : DecidableRel Adj8 := fun p q => by unfold Adj8; infer_instance

/-- Border cells of the 3 × 3 retina. -/
def Border (p : Pt) : Prop := p.1.val = 0 ∨ p.1.val = 2 ∨ p.2.val = 0 ∨ p.2.val = 2

instance : DecidablePred Border := fun p => by unfold Border; infer_instance

/-- `p` and `q` are joined by an `adj`-path inside `S`. -/
def Joined (S : Finset Pt) (adj : Pt → Pt → Prop) : Pt → Pt → Prop :=
  Relation.ReflTransGen (fun a b => a ∈ S ∧ b ∈ S ∧ adj a b)

/-- Black is 4-connected; the empty figure is not connected. -/
def Connected (X : Finset Pt) : Prop := X.Nonempty ∧ ∀ p ∈ X, ∀ q ∈ X, Joined X Adj4 p q

/-- Some white cell's white 8-component contains no border cell. -/
def HasHole (X : Finset Pt) : Prop := ∃ w, w ∉ X ∧ ∀ v, Joined Xᶜ Adj8 w v → ¬ Border v

/-- The predicate of the 1967 transcription. -/
def ψ (X : Finset Pt) : Prop := Connected X ∨ HasHole X

/-! ## Search certificates and their soundness -/

/-- One step of breadth-first growth of `C` inside `S`. -/
def grow (S : Finset Pt) (adj : Pt → Pt → Prop) [DecidableRel adj] (C : Finset Pt) :
    Finset Pt := C ∪ S.filter (fun q => ∃ p ∈ C, adj p q)

/-- Nine growth steps from `{r}` (the retina has nine cells). -/
def reach (S : Finset Pt) (adj : Pt → Pt → Prop) [DecidableRel adj] (r : Pt) : Finset Pt :=
  (grow S adj)^[9] {r}

/-- `C` is closed under `adj`-steps inside `S`. -/
def Closed (S : Finset Pt) (adj : Pt → Pt → Prop) (C : Finset Pt) : Prop :=
  ∀ p ∈ C, ∀ q ∈ S, adj p q → q ∈ C

instance (S C : Finset Pt) (adj : Pt → Pt → Prop) [DecidableRel adj] :
    Decidable (Closed S adj C) := by unfold Closed; infer_instance

theorem reach_sound (S : Finset Pt) (adj : Pt → Pt → Prop) [DecidableRel adj] (r : Pt)
    (hr : r ∈ S) : ∀ k, ∀ q ∈ (grow S adj)^[k] {r}, q ∈ S ∧ Joined S adj r q := by
  intro k
  induction k with
  | zero => intro q hq; simp at hq; subst hq; exact ⟨hr, Relation.ReflTransGen.refl⟩
  | succ k ih =>
    intro q hq
    rw [Function.iterate_succ_apply'] at hq
    simp only [grow, mem_union, mem_filter] at hq
    rcases hq with hq | ⟨hqS, p, hp, hpq⟩
    · exact ih q hq
    · exact ⟨hqS, Relation.ReflTransGen.tail (ih p hp).2 ⟨(ih p hp).1, hqS, hpq⟩⟩

theorem closed_traps (S C : Finset Pt) (adj : Pt → Pt → Prop) (hC : Closed S adj C)
    (w : Pt) (hw : w ∈ C) : ∀ v, Joined S adj w v → v ∈ C := by
  intro v hv
  induction hv with
  | refl => exact hw
  | tail _ hst ih => exact hC _ ih _ hst.2.1 hst.2.2

theorem joined_symm4 {S : Finset Pt} {p q : Pt} (h : Joined S Adj4 p q) : Joined S Adj4 q p := by
  induction h with
  | refl => exact Relation.ReflTransGen.refl
  | tail _ hab ih =>
    exact Relation.ReflTransGen.head ⟨hab.2.1, hab.1, by unfold Adj4 at *; omega⟩ ih

/-- Certificate for "connected": everything is reached from one black cell. -/
def ConnCert (X : Finset Pt) : Prop := ∃ r ∈ X, X ⊆ reach X Adj4 r
/-- Certificate for "not connected": empty, or the cells reached from one black cell form a
closed set that misses some black cell. -/
def DisconnCert (X : Finset Pt) : Prop :=
  X = ∅ ∨ ∃ r ∈ X, Closed X Adj4 (reach X Adj4 r) ∧ ¬ X ⊆ reach X Adj4 r
/-- Certificate for "has a hole": the white cells reached from a white cell form a closed set
with no border cell. -/
def HoleCert (X : Finset Pt) : Prop :=
  ∃ w ∈ Xᶜ, Closed Xᶜ Adj8 (reach Xᶜ Adj8 w) ∧ ∀ v ∈ reach Xᶜ Adj8 w, ¬ Border v
/-- Certificate for "no hole": from every white cell a border cell is reached. -/
def NoHoleCert (X : Finset Pt) : Prop := ∀ w ∈ Xᶜ, ∃ v ∈ reach Xᶜ Adj8 w, Border v

instance (X : Finset Pt) : Decidable (ConnCert X) := by unfold ConnCert; infer_instance
instance (X : Finset Pt) : Decidable (DisconnCert X) := by unfold DisconnCert; infer_instance
instance (X : Finset Pt) : Decidable (HoleCert X) := by unfold HoleCert; infer_instance
instance (X : Finset Pt) : Decidable (NoHoleCert X) := by unfold NoHoleCert; infer_instance

theorem ConnCert.sound {X : Finset Pt} (h : ConnCert X) : Connected X := by
  obtain ⟨r, hr, hsub⟩ := h
  refine ⟨⟨r, hr⟩, fun p hp q hq => ?_⟩
  exact Relation.ReflTransGen.trans (joined_symm4 (reach_sound X Adj4 r hr 9 p (hsub hp)).2)
    (reach_sound X Adj4 r hr 9 q (hsub hq)).2

theorem DisconnCert.sound {X : Finset Pt} (h : DisconnCert X) : ¬ Connected X := by
  rintro ⟨hne, hc⟩
  rcases h with rfl | ⟨r, hr, hcl, hnot⟩
  · exact Finset.not_nonempty_empty hne
  · apply hnot
    intro q hq
    exact closed_traps X _ Adj4 hcl r (by
      simp only [reach]
      have : ∀ k, r ∈ (grow X Adj4)^[k] {r} := by
        intro k; induction k with
        | zero => simp
        | succ k ih => rw [Function.iterate_succ_apply']; exact mem_union_left _ ih
      exact this 9) q (hc r hr q hq)

theorem HoleCert.sound {X : Finset Pt} (h : HoleCert X) : HasHole X := by
  obtain ⟨w, hw, hcl, hnb⟩ := h
  refine ⟨w, by simpa using hw, fun v hv => hnb v (closed_traps Xᶜ _ Adj8 hcl w ?_ v hv)⟩
  simp only [reach]
  have : ∀ k, w ∈ (grow Xᶜ Adj8)^[k] {w} := by
    intro k; induction k with
    | zero => simp
    | succ k ih => rw [Function.iterate_succ_apply']; exact mem_union_left _ ih
  exact this 9

theorem NoHoleCert.sound {X : Finset Pt} (h : NoHoleCert X) : ¬ HasHole X := by
  rintro ⟨w, hw, hno⟩
  obtain ⟨v, hv, hb⟩ := h w (by simpa using hw)
  exact hno v (reach_sound Xᶜ Adj8 w (by simpa using hw) 9 v hv).2 hb

/-! ## The certificate (bit `3·row + column` of the mask is the cell) -/

def fromMask (m : ℕ) : Finset Pt := univ.filter (fun p => Nat.testBit m (3 * p.1.val + p.2.val))

/-- `ψ = yes` figures with weights. -/
def posList : List (ℕ × ℕ) :=
  [(1, 22585), (2, 15757), (4, 3749), (8, 14206), (24, 3571), (32, 17615), (36, 3134),
   (64, 35284), (128, 13685), (239, 14200), (242, 1180), (243, 534), (256, 3800), (307, 4149),
   (377, 3611), (378, 706), (380, 3477), (407, 6020), (409, 618), (470, 2348), (491, 3905)]

/-- `ψ = no` figures with weights. -/
def negList : List (ℕ × ℕ) :=
  [(0, 75352), (35, 5675), (65, 13598), (77, 1889), (83, 574), (96, 2403), (104, 16143),
   (118, 267), (139, 537), (157, 563), (167, 3211), (175, 8964), (194, 10135), (199, 2308),
   (220, 3881), (283, 7539), (357, 1070), (372, 577), (374, 6557), (425, 627), (428, 165),
   (433, 6256), (454, 1261), (458, 1771), (461, 2215), (481, 596)]

def pos : Finset (Finset Pt) := (posList.map (fun e => fromMask e.1)).toFinset
def neg : Finset (Finset Pt) := (negList.map (fun e => fromMask e.1)).toFinset

/-- The weight of a figure (0 off the certificate). -/
def yN (X : Finset Pt) : ℕ :=
  ((posList ++ negList).find? (fun e => decide (fromMask e.1 = X))).elim 0 (·.2)

/-- Labels of the 47 certificate figures (checked by `native_decide`). -/
theorem labels :
    (∀ X ∈ pos, ConnCert X ∨ HoleCert X) ∧ (∀ X ∈ neg, DisconnCert X ∧ NoHoleCert X) := by
  native_decide

/-- Balance on every set of ≤ 2 cells (checked by `native_decide`). -/
theorem balanced : ∀ T : Finset Pt, T.card ≤ 2 → ∀ P ⊆ T,
    ∑ X ∈ pos, yN X * (if X ∩ T = P then 1 else 0) =
    ∑ X ∈ neg, yN X * (if X ∩ T = P then 1 else 0) := by
  native_decide

theorem pos_weight : 0 < ∑ X ∈ pos, yN X := by native_decide

/-- **The 1967 transcription's order-2 claim fails on the 3 × 3 retina.** -/
theorem connected_or_hole_not_order_two : ¬ ComputesWithOrder 2 ψ := by
  refine not_computes_of_balanced 2 ψ pos neg (fun X => (yN X : ℝ)) (fun X => by positivity)
    (fun X hX => ?_) (fun X hX => ?_) (fun T hT P hP => ?_) ?_
  · rcases labels.1 X hX with h | h
    · exact Or.inl h.sound
    · exact Or.inr h.sound
  · rintro (h | h)
    · exact (labels.2 X hX).1.sound h
    · exact (labels.2 X hX).2.sound h
  · have := congrArg (Nat.cast : ℕ → ℝ) (balanced T hT P hP)
    push_cast at this
    exact this
  · exact_mod_cast pos_weight

end Minsky.Grid3
