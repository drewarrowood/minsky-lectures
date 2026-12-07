import Mathlib

/-!
# Looking Inside, Lecture VI: more features than dimensions means interference

* `orthogonal_family_card_le`: in `ℝ^d`, a family of nonzero, pairwise orthogonal vectors has at
  most `d` members. So a layer of width `d` that stores more than `d` features as directions
  must store some pair non-orthogonally: reading one feature picks up some of another.
* `five_in_two`: five nonzero directions in the plane cannot be pairwise orthogonal.
-/

namespace Minsky.LookingInside

theorem orthogonal_family_card_le {d : ℕ} {ι : Type*} [Fintype ι]
    (v : ι → EuclideanSpace ℝ (Fin d)) (hv : ∀ i, v i ≠ 0)
    (ho : Pairwise fun i j => inner ℝ (v i) (v j) = 0) : Fintype.card ι ≤ d := by
  have hli := linearIndependent_of_ne_zero_of_inner_eq_zero hv ho
  simpa using hli.fintype_card_le_finrank

theorem five_in_two (v : Fin 5 → EuclideanSpace ℝ (Fin 2)) (hv : ∀ i, v i ≠ 0) :
    ¬ Pairwise fun i j => inner ℝ (v i) (v j) = 0 := by
  intro ho
  have := orthogonal_family_card_le v hv ho
  simp at this

end Minsky.LookingInside

-- axioms
#print axioms Minsky.LookingInside.orthogonal_family_card_le
#print axioms Minsky.LookingInside.five_in_two
