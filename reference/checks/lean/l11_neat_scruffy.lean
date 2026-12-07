/-!
# Lecture XI — neat and scruffy (companion to `l11_neat_scruffy.py`, part A)

`S n` = "at least `n` of the four inputs A, B, C, D are true", written as the disjunction of
all `n`-fold conjunctions: `S 1 = A∨B∨C∨D` (4 terms), `S 2` (6 pairs), `S 3` (4 triples).
They share no terms, yet as functions they are neighbours:

* `differences`: (a) `S 1` and `S 2` differ on 4 of the 16 inputs, `S 2` and `S 3` on 6,
  `S 1` and `S 3` on 10; "exactly 1 true" differs from `S 1` on 11.
Parts B–D stay in Python.
-/

namespace L11

def inputs : List (List Bool) :=
  (List.range 16).map fun m => (List.range 4).map fun i => m.testBit i

def count (x : List Bool) : Nat := (x.filter id).length
def S (n : Nat) (x : List Bool) : Bool := decide (n ≤ count x)
def exactly (n : Nat) (x : List Bool) : Bool := count x == n

def differOn (f g : List Bool → Bool) : Nat := (inputs.filter (fun x => f x != g x)).length

theorem differences :
    differOn (S 1) (S 2) = 4 ∧ differOn (S 2) (S 3) = 6 ∧ differOn (S 1) (S 3) = 10 ∧
    differOn (exactly 1) (S 1) = 11 := by decide

#eval (differOn (S 1) (S 2), differOn (S 2) (S 3), differOn (S 1) (S 3), differOn (exactly 1) (S 1))

end L11
