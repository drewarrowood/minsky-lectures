import Mathlib

/-!
# Looking Inside, Lecture III: readers and writers

* `kernel_change_no_effect`: if a model reads its state only through a linear map `P`, changing
  the state along any direction in the kernel of `P` changes nothing downstream, whatever the
  direction "means" to a probe.
* `decodable_not_used`: a two-number state whose first number is a perfect linear code for a
  label `y`, read by a model that only looks at the second number. The label is decodable
  (a threshold probe reads it on every input) and not used (no edit of the first number moves
  the output).
* `used_not_linearly_decodable`: the converse. A label that the output depends on (it is the
  output) but that no linear threshold of the state reads on the four states `(±1, ±1)`.
  This is XOR, so it is the order theorem again in two dimensions.
-/

namespace Minsky.LookingInside

theorem kernel_change_no_effect {E F G : Type*} [AddCommGroup E] [Module ℝ E]
    [AddCommGroup F] [Module ℝ F] (P : E →ₗ[ℝ] F) (g : F → G) (h v : E) (hv : P v = 0)
    (t : ℝ) : g (P (h + t • v)) = g (P h) := by
  simp [hv]

/-- The toy state: first coordinate codes `y`, second coordinate is `z`. -/
def state (y : Bool) (z : ℝ) : ℝ × ℝ := (if y then 1 else 0, z)

theorem decodable_not_used (g : ℝ → ℝ) :
    (∀ y z, ((1 : ℝ) / 2 < (state y z).1 ↔ y = true)) ∧
    (∀ y z t, g ((state y z) + (t, 0)).2 = g (state y z).2) := by
  refine ⟨fun y z => ?_, fun y z t => by simp [state]⟩
  cases y <;> simp [state] <;> norm_num

theorem used_not_linearly_decodable :
    ¬ ∃ w₁ w₂ θ : ℝ, ∀ a b : ℝ, (a = 1 ∨ a = -1) → (b = 1 ∨ b = -1) →
      (0 < a * b ↔ θ < w₁ * a + w₂ * b) := by
  rintro ⟨w₁, w₂, θ, h⟩
  have h1 := (h 1 1 (Or.inl rfl) (Or.inl rfl)).1 (by norm_num)
  have h2 := (h (-1) (-1) (Or.inr rfl) (Or.inr rfl)).1 (by norm_num)
  have h3 : ¬ θ < w₁ * 1 + w₂ * (-1) := fun hc =>
    absurd ((h 1 (-1) (Or.inl rfl) (Or.inr rfl)).2 hc) (by norm_num)
  have h4 : ¬ θ < w₁ * (-1) + w₂ * 1 := fun hc =>
    absurd ((h (-1) 1 (Or.inr rfl) (Or.inl rfl)).2 hc) (by norm_num)
  push Not at h3 h4
  linarith

end Minsky.LookingInside

-- axioms
#print axioms Minsky.LookingInside.kernel_change_no_effect
#print axioms Minsky.LookingInside.decodable_not_used
#print axioms Minsky.LookingInside.used_not_linearly_decodable
