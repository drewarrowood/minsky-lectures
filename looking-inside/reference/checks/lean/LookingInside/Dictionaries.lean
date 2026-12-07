import Mathlib

/-!
# Looking Inside, Lecture VII: a dictionary is not fixed by its reconstructions

* `relabel_rescale_same_reconstruction`: permuting a dictionary's atoms and rescaling each by a
  nonzero factor, with the codes changed to match, gives exactly the same reconstruction of
  every input. Any claim about "the" features is a claim up to at least this.
* Beyond that symmetry: two dictionaries for the plane, `D₁ = {e₁, e₂}` and
  `D₂ = {e₁, e₁ + e₂}`, neither a relabelled rescaling of the other (`not_rescaling`), reconstruct
  the three data points `e₁, e₂, e₁ + e₂` exactly with the same total number of nonzero code
  entries, 4 (`two_dictionaries`). Reconstruction plus sparsity does not choose between them on
  these data.
-/

open Finset

namespace Minsky.LookingInside

theorem relabel_rescale_same_reconstruction {n : ℕ} {E : Type*} [AddCommGroup E] [Module ℝ E]
    (D : Fin n → E) (z : Fin n → ℝ) (σ : Equiv.Perm (Fin n)) (c : Fin n → ℝ)
    (hc : ∀ i, c i ≠ 0) :
    ∑ i, (z (σ i) / c (σ i)) • (c (σ i) • D (σ i)) = ∑ i, z i • D i := by
  rw [Equiv.sum_comp σ (fun i => (z i / c i) • (c i • D i))]
  refine sum_congr rfl fun i _ => ?_
  rw [smul_smul, div_mul_cancel₀ _ (hc i)]

/-- Number of nonzero entries of an integer code (the codes below are integers). -/
def nnz {n : ℕ} (z : Fin n → ℤ) : ℕ := (univ.filter fun i => z i ≠ 0).card

def e1 : ℝ × ℝ := (1, 0)
def e2 : ℝ × ℝ := (0, 1)

theorem two_dictionaries :
    -- D₁ = (e₁, e₂): codes (1,0), (0,1), (1,1)
    ((1 : ℝ) • e1 + (0 : ℝ) • e2 = e1) ∧ ((0 : ℝ) • e1 + (1 : ℝ) • e2 = e2) ∧
    ((1 : ℝ) • e1 + (1 : ℝ) • e2 = e1 + e2) ∧
    -- D₂ = (e₁, e₁ + e₂): codes (1,0), (-1,1), (0,1)
    ((1 : ℝ) • e1 + (0 : ℝ) • (e1 + e2) = e1) ∧ ((-1 : ℝ) • e1 + (1 : ℝ) • (e1 + e2) = e2) ∧
    ((0 : ℝ) • e1 + (1 : ℝ) • (e1 + e2) = e1 + e2) ∧
    -- total nonzeros 1 + 1 + 2 = 4 and 1 + 2 + 1 = 4
    (nnz ![(1 : ℤ), 0] + nnz ![(0 : ℤ), 1] + nnz ![(1 : ℤ), 1] = 4) ∧
    (nnz ![(1 : ℤ), 0] + nnz ![(-1 : ℤ), 1] + nnz ![(0 : ℤ), 1] = 4) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, by decide, by decide⟩ <;>
    simp [e1, e2]

theorem not_rescaling : ∀ c : ℝ, e1 + e2 ≠ c • e1 ∧ e1 + e2 ≠ c • e2 := by
  intro c
  constructor <;> intro h <;> simp [e1, e2, Prod.ext_iff] at h

end Minsky.LookingInside

-- axioms
#print axioms Minsky.LookingInside.relabel_rescale_same_reconstruction
#print axioms Minsky.LookingInside.two_dictionaries
#print axioms Minsky.LookingInside.not_rescaling
