import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Algebra.Order.Group
import Mathlib.Basic.Real.Basic
import Mathlib.Topology.Instances.Real.Lemmas

/-!
# Lecture V, part 2 — antipodal points (companion to `l05_spheres.py`)

The Python tests Borsuk–Ulam on the 2-sphere and Kakutani's theorem numerically. Lean here
proves the one-dimensional Borsuk–Ulam theorem: (a) a continuous function around a circle
(period 2) takes equal values at some pair of opposite points (`t` and `t + 1`). The 2-sphere
cases stay numerical evidence in Python.
-/

namespace L05

theorem borsuk_ulam_circle (f : ℝ → ℝ) (hf : Continuous f) (hper : ∀ t, f (t + 2) = f t) :
    ∃ t ∈ Set.Icc (0 : ℝ) 1, f t = f (t + 1) := by
  let g : ℝ → ℝ := fun t => f t - f (t + 1)
  have hg : Continuous g := hf.sub (hf.comp (continuous_id.add continuous_const))
  have h1 : g 1 = - g 0 := by
    simp only [g]; rw [show (1 : ℝ) + 1 = 0 + 2 by norm_num, hper, zero_add]; ring
  rcases le_total (g 0) (g 1) with h | h
  · obtain ⟨t, ht, hgt⟩ := intermediate_value_Icc (zero_le_one) hg.continuousOn
      (show (0 : ℝ) ∈ Set.Icc (g 0) (g 1) by constructor <;> linarith)
    exact ⟨t, ht, by simp only [g] at hgt; linarith⟩
  · obtain ⟨t, ht, hgt⟩ := intermediate_value_Icc' (zero_le_one) hg.continuousOn
      (show (0 : ℝ) ∈ Set.Icc (g 1) (g 0) by constructor <;> linarith)
    exact ⟨t, ht, by simp only [g] at hgt; linarith⟩

end L05
