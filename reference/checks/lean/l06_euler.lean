import MinskyPerceptrons.ConnectedOrHole

/-!
# Lecture VI, part 2 — "connected OR hole" (companion to `l06_euler.py`)

The 1967 transcription says the predicate "X has a single connected component OR X contains
a hole" has order 2. On the 3 × 3 retina (black 4-connected, white 8-connected, a hole is a
white 8-component off the border, empty is not connected) it does not:

(a) no perceptron of order ≤ 2 computes it, so its order there is at least 3.
The Python LP also finds order 3 enough on 3 × 3; Lean proves only the lower bound.
Proof and certificate: `MinskyPerceptrons/ConnectedOrHole.lean` (three `native_decide` steps).
-/

namespace L06

open Minsky Minsky.Grid3

theorem l06_connected_or_hole_not_order_two : ¬ ComputesWithOrder 2 Grid3.ψ :=
  connected_or_hole_not_order_two

end L06
