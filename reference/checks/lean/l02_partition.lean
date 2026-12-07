import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Zify
import Mathlib.Tactic.NormNum

/-! Lecture II check (trust level: kernel). Minsky 1954, dissertation p. 5-18 (PDF p. 184):
"If /F/ contains more than one integer, say s and s+1, then for all N ≥ s²-1 there is at
least one F-stable state." The arithmetic core: such an N is p*s + q*(s+1) with p q naturals.
(Copy of `../l02_partition.lean`, built here with the rest of the Lean files.) -/

namespace L02p
theorem minsky_5_18 (s N : ℕ) (hN : s ^ 2 - 1 ≤ N) :
    ∃ p q : ℕ, N = p * s + q * (s + 1) := by
  rcases Nat.eq_zero_or_pos s with rfl | hs
  · exact ⟨0, N, by simp⟩
  -- q = N % s, p = N / s - N % s   (the dissertation's a₀ is N % s)
  have hmod : N % s < s := Nat.mod_lt _ hs
  have hdiv : s - 1 ≤ N / s := by
    rw [Nat.le_div_iff_mul_le hs]
    have : (s - 1) * s ≤ s ^ 2 - 1 := by
      cases s with
      | zero => omega
      | succ k => simp [pow_two, Nat.succ_mul, Nat.mul_succ]
    omega
  refine ⟨N / s - N % s, N % s, ?_⟩
  have h := Nat.div_add_mod N s
  have hle : N % s ≤ N / s := by omega
  zify [hle] at h ⊢
  nlinarith [h]
/-- The bound is not sharp: s = 5, N = 20 = s² - s is representable (20 = 4*5 + 0*6),
    although 20 < s² - 1 = 24. -/
example : ∃ p q : ℕ, 20 = p * 5 + q * 6 := ⟨4, 0, by norm_num⟩
/-- and s² - s - 1 = 19 is not (any p or q above 19 overshoots, so this bounded check is exhaustive). -/
example : ∀ p < 20, ∀ q < 20, p * 5 + q * 6 ≠ 19 := by decide

end L02p
