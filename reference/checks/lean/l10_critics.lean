import Mathlib.Data.Fintype.Pigeonhole
import Mathlib.Data.Fintype.Fin
import Mathlib.Logic.Function.Iterate

/-!
# Lecture X — B-brains (companion to `l10_critics.py`, part A)

A B-brain that only watches a finite-state A-brain will see it loop:

* `must_repeat`: (a) for any map `f` on a finite set of `N` states and any start `x`, two of
  the states `x, f x, …, f^[N] x` coincide, so the run is periodic from there on.
* `brent`: Brent's cycle detection (the B-brain stores two states), with `#eval` on a small map.
The Python's random-map statistics and parts B–D stay in Python.
-/

namespace L10

theorem must_repeat {α : Type*} [Fintype α] (f : α → α) (x : α) :
    ∃ i j : Fin (Fintype.card α + 1), i ≠ j ∧ f^[i] x = f^[j] x := by
  obtain ⟨i, j, hij, h⟩ := Fintype.exists_ne_map_eq_of_card_lt (fun i : Fin (Fintype.card α + 1) =>
    f^[i] x) (by simp)
  exact ⟨i, j, hij, h⟩

/-- Brent's algorithm: (loop length, start of loop). -/
def brent (f : Nat → Nat) (x0 : Nat) (fuel : Nat := 100000) : Nat × Nat := Id.run do
  let mut power := 1
  let mut lam := 1
  let mut tortoise := x0
  let mut hare := f x0
  let mut n := 0
  while tortoise != hare && n < fuel do
    if power == lam then
      tortoise := hare; power := power * 2; lam := 0
    hare := f hare; lam := lam + 1; n := n + 1
  let mut t := x0
  let mut h := x0
  for _ in [0:lam] do h := f h
  let mut mu := 0
  while t != h && mu < fuel do
    t := f t; h := f h; mu := mu + 1
  return (lam, mu)

-- `x ↦ x² + 1 mod 97` from 3: (loop length, start of loop)
#eval brent (fun x => (x * x + 1) % 97) 3

end L10
