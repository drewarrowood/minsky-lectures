import Mathlib

/-!
# Looking Inside, Lecture VIII: the induction rule, checked on stated cases

`induct s` predicts the next token of `s` by the rule an induction head is said to implement:
find the most recent earlier occurrence of the last token and copy the token that followed it.
The theorems are finite checks by `decide` on the sequences used in the Lisp check; nothing
here is proved for all sequences, and nothing here says any trained model implements the rule.

`census_blind` and `pair_ablation_sees`: when one function is done twice and the results are
OR-ed (two copies agreeing), zeroing either copy alone changes nothing, for every input; zeroing
both changes the output when the function was on. A one-at-a-time ablation census can't see such
a pair.
-/

namespace Minsky.LookingInside

/-- Search `pre` (earliest first) for the latest index `i` with `pre[i] = t` and `i + 1 < len`;
return `pre[i+1]`. -/
def followAfterLast (t : ℕ) : List ℕ → Option ℕ
  | [] => none
  | [_] => none
  | a :: b :: rest =>
    match followAfterLast t (b :: rest) with
    | some x => some x
    | none => if a = t then some b else none

def induct (s : List ℕ) : Option ℕ :=
  match s.getLast? with
  | none => none
  | some t => followAfterLast t s.dropLast

theorem induct_ex1 : induct [3, 1, 4, 1, 5, 9, 2, 6, 3] = some 1 := by decide
theorem induct_ex2 : induct [7, 8, 7, 9, 7] = some 9 := by decide
theorem induct_ex3 : induct [1, 2, 3, 4] = none := by decide
theorem induct_ex4 : induct [5, 6, 0, 0, 5] = some 6 := by decide

theorem census_blind (x : Bool) : ((false || x) = (x || x)) ∧ ((x || false) = (x || x)) := by
  cases x <;> decide

theorem pair_ablation_sees : (false || false) ≠ (true || true) := by decide

end Minsky.LookingInside

-- axioms
#print axioms Minsky.LookingInside.induct_ex1
#print axioms Minsky.LookingInside.induct_ex2
#print axioms Minsky.LookingInside.induct_ex3
#print axioms Minsky.LookingInside.induct_ex4
#print axioms Minsky.LookingInside.census_blind
#print axioms Minsky.LookingInside.pair_ablation_sees
