import MinskyPerceptrons.Parity

/-!
# Lecture VII — Rosenblatt's rule (companion to `l07_rosenblatt.py`, part B)

* `xor_not_order_one`: (a) XOR (parity on two points) is not computed by any perceptron of
  order 1; it needs order 2 (from `parity_order_ge`).
* `rule_on_xor`: (a) the error-correction rule, started at zero weights with a bias input,
  presenting (0,0) (0,1) (1,0) (1,1) in that order: on raw inputs the weight vector at the end
  of epoch 3 repeats an earlier one, so the rule cycles for ever; with the mask `x₁x₂` added it
  makes no errors in epoch 8. Same result as the Python; by `decide`.
Parts A, C, D (random A-units, back-propagation, connectedness on 4 × 4) stay in Python.
-/

namespace L07

open Minsky

theorem xor_not_order_one :
    ¬ ComputesWithOrder (α := Fin 2) 1 (fun X => Odd X.card) := by
  intro h; have := parity_order_ge 1 h; simp at this

/-- One epoch: returns new weights and number of errors. -/
def epoch (data : List (List Int × Bool)) (w : List Int) : List Int × Nat :=
  data.foldl (fun (w, e) (f, t) =>
    let s := (List.zipWith (· * ·) f w).sum
    if (decide (s > 0)) != t then (List.zipWith (fun a b => a + (if t then b else -b)) w f, e + 1)
    else (w, e)) (w, 0)

inductive Outcome where
  | converged (epoch : Nat)
  | cycle (epoch : Nat)
  | gaveUp
deriving DecidableEq, Repr

/-- Run epochs until no errors (`converged`) or the end-of-epoch weights repeat (`cycle`). -/
def runRule (data : List (List Int × Bool)) : Nat → List Int → List (List Int) → Nat → Outcome
  | 0, _, _, _ => .gaveUp
  | fuel + 1, w, seen, ep =>
    let (w', e) := epoch data w
    if e == 0 then .converged (ep + 1)
    else if seen.contains w' then .cycle (ep + 1)
    else runRule data fuel w' (w' :: seen) (ep + 1)

/-- Start from zero weights. -/
def run (data : List (List Int × Bool)) : Outcome :=
  runRule data 1000 ((data.headD ([], false)).1.map (fun _ => 0)) [] 0

/-- XOR with a bias input `1` last. -/
def xorRaw : List (List Int × Bool) :=
  [([0, 0, 1], false), ([0, 1, 1], true), ([1, 0, 1], true), ([1, 1, 1], false)]
/-- The same with the order-2 mask `x₁x₂` added. -/
def xorMask : List (List Int × Bool) :=
  [([0, 0, 0, 1], false), ([0, 1, 0, 1], true), ([1, 0, 0, 1], true), ([1, 1, 1, 1], false)]

theorem rule_on_xor : run xorRaw = .cycle 3 ∧ run xorMask = .converged 8 := by
  decide

#eval (run xorRaw, run xorMask)

end L07
