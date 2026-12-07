import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# Lecture IV — the confocal microscope (companion to `l04_confocal.py`, claim 1)

Gaussian-beam model, units of micrometres: spot radius `w(z)² = w0² + (z·NA)²` with
`w0 = 1/4`, `NA = 1/2`, pinhole radius `a = 1/4`. With a pinhole on both sides the signal
from a uniform layer at defocus `z` is `a² / (a² + 2 w(z)²)` (the Python checks this closed
form against numerical integration). Relative to `z = 0` that is `(3/16) / (3/16 + z²/2)`.

* `table`: (a) the exact values at `z = 0, 1/2, 1, 2, 5, 10, 20, 50`: `1, 3/5, 3/11, 3/35, 3/203,
  3/803, 3/3203, 3/20003` (the Python prints `1.0000 0.6000 0.2727 0.0857 0.0148 0.0037 0.0009
  0.0001`).
* `rel_antitone`: (a) the signal falls as the layer moves away from focus, for every `z`.
* `#eval slabFraction`: the share of a 100-µm slab's signal from `|z| ≤ 1`, by the Python's
  0.5-µm sum. Claim 2 (Airy patterns) needs Bessel functions and stays in Python.
-/

namespace L04

/-- Relative confocal signal (exact rational). -/
def rel (z : ℚ) : ℚ := (3 / 16) / (3 / 16 + z ^ 2 / 2)

theorem table :
    [0, 1/2, 1, 2, 5, 10, 20, 50].map rel =
      [1, 3/5, 3/11, 3/35, 3/203, 3/803, 3/3203, 3/20003] := by
  simp only [List.map, rel]; norm_num

/-- (a) Farther from focus, less signal. -/
theorem rel_antitone (z₁ z₂ : ℝ) (h0 : 0 ≤ z₁) (h : z₁ ≤ z₂) :
    (3 / 16) / (3 / 16 + z₂ ^ 2 / 2) ≤ (3 / 16 : ℝ) / (3 / 16 + z₁ ^ 2 / 2) := by
  apply div_le_div_of_nonneg_left (by norm_num) (by positivity)
  nlinarith

/-- Share of the signal from `|z| ≤ 1` in a slab `-50 … 50`, summed every 0.5 µm. -/
def slabFraction (confocal : Bool) : Float := Id.run do
  let mut near := 0.0
  let mut all := 0.0
  for i in [0:201] do
    let z := -50.0 + 0.5 * i.toFloat
    let s := if confocal then 0.1875 / (0.1875 + z * z / 2.0) else 1.0
    all := all + s
    if z.abs ≤ 1.0 then near := near + s
  return near / all

#eval (slabFraction true, slabFraction false)   -- Python: 0.718 and 0.025

end L04
