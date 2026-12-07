import Mathlib

/-!
# Looking Inside, Lecture IX: the room's arithmetic, checked exactly

Exact hypergeometric tail probabilities for the counts quoted in Lecture IX (recomputed in
floating point by `li09_room.lisp`), and the false-alarm rate of a "beats all R random controls"
rule at R = 20. Every value is a rational number computed in the kernel.

* `judge_probe_fisher`: judge wrong on 8 of 24, key probe wrong on 8 of 24, both wrong on 6.
  P(overlap ≥ 6) under random placement = 1163/245157, between 0.0047 and 0.0048.
* `reversal_fisher`: 13 reversals, all among 40 invalid cells, none among 20 valid.
  P = C(40,13)/C(60,13) = 2294/985005, between 0.0023 and 0.0024.
* `tripwire_random_placement`: 7 flips, all on the 7 invalid of 16 items.
  P = 1/C(16,7) = 1/11440 < 0.0001. (Lecture IX: under collapse the same pattern has probability 1.)
* `false_alarm_r20`: 1/(20+1) < 0.05.
-/

namespace Minsky.LookingInside

theorem judge_probe_fisher :
    ((Nat.choose 8 6 * Nat.choose 16 2 + Nat.choose 8 7 * Nat.choose 16 1 + Nat.choose 8 8 * Nat.choose 16 0 : ℕ) : ℚ)
      / (Nat.choose 24 8 : ℚ) = 1163 / 245157 ∧
    (47 : ℚ) / 10000 < 1163 / 245157 ∧ (1163 : ℚ) / 245157 < 48 / 10000 := by
  refine ⟨?_, by norm_num, by norm_num⟩
  norm_num [Nat.choose_eq_factorial_div_factorial, Nat.factorial]

theorem reversal_fisher :
    (Nat.choose 40 13 : ℚ) / (Nat.choose 60 13 : ℚ) = 2294 / 985005 ∧
    (23 : ℚ) / 10000 < 2294 / 985005 ∧ (2294 : ℚ) / 985005 < 24 / 10000 := by
  refine ⟨?_, by norm_num, by norm_num⟩
  norm_num [Nat.choose_eq_factorial_div_factorial, Nat.factorial]

theorem tripwire_random_placement :
    (1 : ℚ) / (Nat.choose 16 7 : ℚ) = 1 / 11440 ∧ (1 : ℚ) / 11440 < 1 / 10000 := by
  refine ⟨?_, by norm_num⟩
  rw [show Nat.choose 16 7 = 11440 by decide]
  norm_num

theorem false_alarm_r20 : (1 : ℚ) / (20 + 1) < 5 / 100 := by norm_num

end Minsky.LookingInside

-- axioms
#print axioms Minsky.LookingInside.judge_probe_fisher
#print axioms Minsky.LookingInside.reversal_fisher
#print axioms Minsky.LookingInside.tripwire_random_placement
#print axioms Minsky.LookingInside.false_alarm_r20
