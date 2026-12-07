import Mathlib.Data.List.Rotate
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Ring

/-!
# Lecture II — cycles of pulses (companion to `l02_cycles.py`, parts D and E)

* `rep_of_ge`, `not_rep`: (a) every `N ≥ s² - s` is `p·s + q·(s+1)`, and `s² - s - 1` is not
  (for every `s ≥ 2`). So the sharp threshold is `s² - s`; the dissertation's `s² - 1`
  (p. 5-18, proved in `l02_partition.lean`) is correct but not sharp.
* `cycles_ten`, `typed_examples_same`: (a) with `N = 10` and `/F/ = {2, 3}` there are exactly
  three gap cycles up to rotation; the two examples typed on p. 5-17, `(J10, J2, J4, J7)` and
  `(J10, J2, J5, J8)`, have gaps `(2,2,3,3)` and `(2,3,3,2)`, which are the same cycle rotated.
Parts A–C of the Python script (eigenvalues of the lap map) are numerical and stay in Python.
-/

namespace L02

/-- (a) Every `N ≥ s² - s` is a sum of `s`'s and `(s+1)`'s. -/
theorem rep_of_ge (s N : ℕ) (hs : 1 ≤ s) (hN : s ^ 2 - s ≤ N) :
    ∃ p q : ℕ, N = p * s + q * (s + 1) := by
  have hmod : N % s < s := Nat.mod_lt _ hs
  have hdiv : s - 1 ≤ N / s := by
    rw [Nat.le_div_iff_mul_le hs]
    have : (s - 1) * s = s ^ 2 - s := by
      cases s with
      | zero => omega
      | succ k => simp [pow_two, Nat.succ_mul, Nat.mul_succ]
    omega
  refine ⟨N / s - N % s, N % s, ?_⟩
  have h := Nat.div_add_mod N s
  have hle : N % s ≤ N / s := by omega
  zify [hle] at h ⊢
  nlinarith [h]

/-- (a) `s² - s - 1` is not a sum of `s`'s and `(s+1)`'s (written without subtraction). -/
theorem not_rep (s : ℕ) (hs : 2 ≤ s) (p q : ℕ) : p * s + q * (s + 1) + (s + 1) ≠ s ^ 2 := by
  intro h
  have h' : (s : ℤ) * (s - 1 - p - q) = q + 1 := by
    have : ((p * s + q * (s + 1) + (s + 1) : ℕ) : ℤ) = ((s ^ 2 : ℕ) : ℤ) := by rw [h]
    push_cast at this; linarith
  have hq : (q : ℤ) + 1 < s := by
    by_contra hc; push Not at hc
    have : ((q : ℤ)) * (s + 1) ≥ (s - 1) * (s + 1) := by nlinarith
    have : ((p * s + q * (s + 1) + (s + 1) : ℕ) : ℤ) = ((s ^ 2 : ℕ) : ℤ) := by rw [h]
    push_cast at this
    nlinarith [(Nat.cast_nonneg p : (0:ℤ) ≤ p)]
  rcases le_or_gt ((s : ℤ) - 1 - p - q) 0 with hk | hk
  · nlinarith
  · nlinarith

/-- Gaps between successive marked cells of a cycle of `N` cells, in the order given. -/
def gaps (N : ℕ) (js : List ℕ) : List ℕ :=
  (List.range js.length).map fun i =>
    let a := js.getD i 0
    let b := js.getD ((i + 1) % js.length) 0
    let g := (b + N - a) % N
    if g = 0 then N else g

/-- Compositions of `n` into parts 2 and 3, in order. -/
def comps : ℕ → List (List ℕ)
  | 0 => [[]]
  | 1 => []
  | 2 => [[2]]
  | n + 3 => (comps (n + 1)).map (2 :: ·) ++ (comps n).map (3 :: ·)

theorem mem_comps (l : List ℕ) (h : ∀ x ∈ l, x = 2 ∨ x = 3) : l ∈ comps l.sum := by
  induction l with
  | nil => simp [comps]
  | cons a t ih =>
    have ht := ih (fun x hx => h x (List.mem_cons_of_mem a hx))
    rcases h a List.mem_cons_self with rfl | rfl
    · rcases Nat.eq_zero_or_pos t.sum with h0 | hpos
      · have : t = [] := by
          rcases t with _ | ⟨b, t⟩
          · rfl
          · rcases h b (by simp) with rfl | rfl <;> simp at h0
        subst this; simp [comps]
      · obtain ⟨k, hk⟩ : ∃ k, t.sum = k + 1 := ⟨t.sum - 1, by omega⟩
        rw [List.sum_cons, show 2 + t.sum = k + 3 by omega, comps]
        rw [hk] at ht
        exact List.mem_append_left _ (List.mem_map.2 ⟨t, ht, rfl⟩)
    · rw [List.sum_cons, show 3 + t.sum = t.sum + 3 by omega, comps]
      exact List.mem_append_right _ (List.mem_map.2 ⟨t, ht, rfl⟩)

/-- (a) Every gap cycle of 10 cells with gaps in {2, 3} is a rotation of one of three. -/
theorem cycles_ten (l : List ℕ) (h : ∀ x ∈ l, x = 2 ∨ x = 3) (hs : l.sum = 10) :
    l ~r [2, 2, 2, 2, 2] ∨ l ~r [2, 2, 3, 3] ∨ l ~r [2, 3, 2, 3] := by
  have hm := mem_comps l h
  rw [hs] at hm
  have key : ∀ c ∈ comps 10, c ~r [2, 2, 2, 2, 2] ∨ c ~r [2, 2, 3, 3] ∨ c ~r [2, 3, 2, 3] := by
    decide
  exact key l hm

/-- (a) ... and the three are different cycles. -/
theorem three_distinct :
    ¬ [2, 2, 2, 2, 2] ~r [2, 2, 3, 3] ∧ ¬ [2, 2, 2, 2, 2] ~r [2, 3, 2, 3] ∧
    ¬ [2, 2, 3, 3] ~r [2, 3, 2, 3] := by decide

/-- (a) The two examples typed on p. 5-17 are one cycle. -/
theorem typed_examples_same :
    gaps 10 [10, 2, 4, 7] = [2, 2, 3, 3] ∧ gaps 10 [10, 2, 5, 8] = [2, 3, 3, 2] ∧
    [2, 2, 3, 3] ~r [2, 3, 3, 2] := by decide

#eval (comps 10).length   -- 7 compositions in order, 3 cycles up to rotation

end L02
