/-!
# Lecture XII — self-models (companion to `l12_self_model.py`, part C)

The limit of self-prediction, as a diagonal argument:

* `contrary_wins`: (a) let `predict a b` be what program `a` predicts program `b` will output
  (`true`/`false`), and let `run b` be what `b` does. If for each predictor `a` there is a
  "contrary" program `c a` that asks `a` about itself and does the opposite, then every
  predictor is wrong about its own contrary.
* `no_universal_predictor`: (a) no table `predict : α → α → Bool` lists every behaviour
  `α → Bool`: the diagonal `fun a => !predict a a` is missing (Cantor).
Parts A (a quine that also computes), B and D stay in Python.
-/

namespace L12

theorem contrary_wins {α : Type} (predict : α → α → Bool) (run : α → Bool) (c : α → α)
    (hc : ∀ a, run (c a) = !predict a (c a)) (a : α) : predict a (c a) ≠ run (c a) := by
  rw [hc a]; cases predict a (c a) <;> decide

theorem no_universal_predictor {α : Type} (predict : α → α → Bool) :
    ¬ ∀ g : α → Bool, ∃ a, predict a = g := by
  intro h
  obtain ⟨a, ha⟩ := h (fun a => !predict a a)
  have := congrFun ha a
  cases hp : predict a a <;> simp [hp] at this

end L12
