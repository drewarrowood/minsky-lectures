import Mathlib

/-!
# Looking Inside, Lecture IV: what a patch can and cannot show

* `patch_in_kernel_no_effect`: a subspace patch `h ↦ h + Q (d - h)` whose range lies in the
  kernel of the model's readout `P` (so `P ∘ Q = 0`) never changes the output, whatever the
  donor `d`. A null patch is evidence about the readout, not about the meaning of the subspace.
* The interpretability illusion of Makelov, Lange and Nanda (2023), in three numbers. State
  `(a, b, c)`: `a` copies the label `y = ±1` but the output ignores it; `b` carries the label
  and is read; `c` is a *dormant* direction, zero on every input, that the output reads with
  weight 3. Output `o = b + 3c`.
  - `illusion_feature_alone`: patching along `a` from the opposite-label donor does nothing.
  - `illusion_dormant_alone`: patching along `c` does nothing (both runs have `c = 0`).
  - `illusion_sum_flips`: patching along `v = a + c`, the sum of two directions that each do
    nothing, flips the sign of the output.
-/

namespace Minsky.LookingInside

theorem patch_in_kernel_no_effect {E F G : Type*} [AddCommGroup E] [Module ℝ E]
    [AddCommGroup F] [Module ℝ F] (P : E →ₗ[ℝ] F) (Q : E →ₗ[ℝ] E)
    (hQ : ∀ x, P (Q x) = 0) (g : F → G) (h d : E) :
    g (P (h + Q (d - h))) = g (P h) := by
  simp [hQ]

/-- Output of the toy: reads `b` and the dormant `c`, ignores `a`. -/
def out (s : ℝ × ℝ × ℝ) : ℝ := s.2.1 + 3 * s.2.2

/-- The clean state for label `y`. -/
def clean (y : ℝ) : ℝ × ℝ × ℝ := (y, y, 0)

/-- Patch along direction `v` from donor `d` into `h`: `h + v ⟨v, d - h⟩ / ⟨v, v⟩`. -/
noncomputable def patchAlong (v h d : ℝ × ℝ × ℝ) : ℝ × ℝ × ℝ :=
  let dot := fun (p q : ℝ × ℝ × ℝ) => p.1 * q.1 + p.2.1 * q.2.1 + p.2.2 * q.2.2
  let c := dot v (d - h) / dot v v
  (h.1 + c * v.1, h.2.1 + c * v.2.1, h.2.2 + c * v.2.2)

theorem illusion_feature_alone (y : ℝ) :
    out (patchAlong (1, 0, 0) (clean y) (clean (-y))) = out (clean y) := by
  simp [out, patchAlong, clean]

theorem illusion_dormant_alone (y : ℝ) :
    out (patchAlong (0, 0, 1) (clean y) (clean (-y))) = out (clean y) := by
  simp [out, patchAlong, clean]

theorem illusion_sum_flips (y : ℝ) :
    out (patchAlong (1, 0, 1) (clean y) (clean (-y))) = -2 * out (clean y) := by
  simp [out, patchAlong, clean]
  ring

end Minsky.LookingInside

-- axioms
#print axioms Minsky.LookingInside.patch_in_kernel_no_effect
#print axioms Minsky.LookingInside.illusion_feature_alone
#print axioms Minsky.LookingInside.illusion_dormant_alone
#print axioms Minsky.LookingInside.illusion_sum_flips
