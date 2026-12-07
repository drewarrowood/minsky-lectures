import Mathlib

/-!
# Looking Inside, Lecture V: what mean ablation can and cannot tell apart

A component adds `s x` to the verdict logit on item `x` (positive = toward UNFAITHFUL).
Mean ablation replaces `s x` by its mean `m`; zero ablation replaces it by `0`.

* `mean_ablation_shift`: the logit moves by exactly `m - s x`.
* `censor_mean_ablation_moves_valid`: a *one-sided censor* (silent, `s x = 0`, on every valid
  item; firing, `s x = S > 0`, on every invalid one) moves every valid item by `+m` toward
  UNFAITHFUL under mean ablation, and by `0` under zero ablation. So "mean ablation pushed the
  valid items toward UNFAITHFUL" does not by itself rule a censor out.
* `censor_sixteen`: the arithmetic for the Q2 item counts (7 invalid, 9 valid), with the mean
  taken over those 16 items: invalid items move by `-9S/16`, valid ones by `+7S/16`; with
  `S = 48`, by `-27` and `+21`. (In Q2 the mean was taken over all positions of 24 prompts and
  the effect passes through later layers, so this is an existence point, not a model of Q2.)
* `carrier_zero_ablation_moves_valid`: a *two-sided carrier* (`s = +S` on invalid, `-S` on
  valid) moves valid items by `+S` even under zero ablation; the censor moves them by `0`.
  Zero ablation and mean ablation together separate the two cases; flip counts under mean
  ablation alone do not.
* `constant_shift_preserves_spread`: if a component's contribution is the same on every valid item
  (a censor that is silent on them all contributes `0`), mean ablation moves every valid item by
  the same amount, so the differences between valid items, and their spread, are unchanged. In Q2
  the valid spread fell to 0.149 (MLP 0) and 0.432 (MLP 6) of its clean value (Lisp check
  li05, part B), which an additive one-sided censor cannot do.
-/

namespace Minsky.LookingInside

theorem mean_ablation_shift (base s : ℝ) (m : ℝ) : (base + m) - (base + s) = m - s := by ring

theorem censor_mean_ablation_moves_valid (base m : ℝ) :
    ((base + m) - (base + 0) = m) ∧ ((base + 0) - (base + 0) = 0) := by
  constructor <;> ring

theorem censor_sixteen (S : ℝ) :
    let m := (7 * S + 9 * 0) / 16
    (m - S = -(9 * S / 16)) ∧ (m - 0 = 7 * S / 16) := by
  constructor <;> ring

theorem censor_sixteen_48 :
    let m : ℝ := (7 * 48 + 9 * 0) / 16
    (m - 48 = -27) ∧ (m - 0 = 21) := by
  constructor <;> norm_num

theorem carrier_zero_ablation_moves_valid (base S : ℝ) :
    (base + 0) - (base + (-S)) = S := by ring

theorem constant_shift_preserves_spread (a b s m : ℝ) :
    ((a + s) + (m - s)) - ((b + s) + (m - s)) = (a + s) - (b + s) := by ring

end Minsky.LookingInside

-- axioms
#print axioms Minsky.LookingInside.mean_ablation_shift
#print axioms Minsky.LookingInside.censor_mean_ablation_moves_valid
#print axioms Minsky.LookingInside.censor_sixteen
#print axioms Minsky.LookingInside.censor_sixteen_48
#print axioms Minsky.LookingInside.carrier_zero_ablation_moves_valid
#print axioms Minsky.LookingInside.constant_shift_preserves_spread
