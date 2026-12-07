import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Order.MinMax

/-!
# Lecture I — the SNARC toy (companion to `l01_snarc.py`)

A toy, not a reconstruction of the circuit. `L` junctions with two exits each; each exit has a
"volume control" `p` (probability of carrying the impulse); a "capacitor" `trace` remembers
recent firing and drains by `exp(-1/τ)` per step; when the rat reaches the goal the reward
moves every recently fired control up by `η · min(trace, 1) · (1 - p)`. Reward only.

* `reward_up`, `reward_le_one`: (a) the reward rule only raises a control and never past 1.
* `#eval table`: the same simulation as the Python, with a simple linear congruential
  generator instead of numpy's, so the numbers differ from `l01_snarc_output.txt`; and
  fewer seeds (4) so the file builds quickly.
-/

namespace L01

/-- (a) Reward only raises a control. -/
theorem reward_up (p t η : ℝ) (hη : 0 ≤ η) (ht : 0 ≤ t) (hp : p ≤ 1) :
    p ≤ p + η * min t 1 * (1 - p) := by
  have : 0 ≤ min t 1 := le_min ht zero_le_one
  have : 0 ≤ η * min t 1 * (1 - p) := by
    apply mul_nonneg (mul_nonneg hη this); linarith
  linarith

/-- (a) ... and never past 1, when `η ≤ 1`. -/
theorem reward_le_one (p t η : ℝ) (hη : 0 ≤ η) (hη1 : η ≤ 1) (ht : 0 ≤ t) (hp : p ≤ 1) :
    p + η * min t 1 * (1 - p) ≤ 1 := by
  have h1 : 0 ≤ min t 1 := le_min ht zero_le_one
  have h2 : min t 1 ≤ 1 := min_le_right _ _
  have h3 : η * min t 1 ≤ 1 := by nlinarith
  have h4 : 0 ≤ 1 - p := by linarith
  nlinarith

/-- A linear congruential generator returning floats in `[0, 1)`. -/
def lcg (s : UInt64) : Float × UInt64 :=
  let s' := s * 6364136223846793005 + 1442695040888963407
  ((s' >>> 11).toFloat / 9007199254740992.0, s')

/-- Steps taken on each of `trials` runs through an `L`-junction corridor. -/
def snarc (L : Nat) (tau eta : Float) (trials cap : Nat) (seed : UInt64) : Array Nat := Id.run do
  let mut s := seed * 2654435761 + 1
  let mut right : Array Nat := #[]
  for _ in [0:L] do
    let (u, s') := lcg s; s := s'
    right := right.push (if u < 0.5 then 0 else 1)
  let mut p : Array Float := Array.replicate (2 * L) 0.5
  let mut steps : Array Nat := #[]
  let decay := Float.exp (-1.0 / tau)
  for _ in [0:trials] do
    let mut trace : Array Float := Array.replicate (2 * L) 0.0
    let mut pos := 0
    let mut n := 0
    while pos < L && n < cap do
      let (u0, s1) := lcg s; let (u1, s2) := lcg s1; let (u2, s3) := lcg s2; s := s3
      let f0 := u0 < p[2 * pos]!
      let f1 := u1 < p[2 * pos + 1]!
      let a := if f0 && !f1 then 0 else if f1 && !f0 then 1 else (if u2 < 0.5 then 0 else 1)
      trace := trace.map (· * decay)
      trace := trace.modify (2 * pos + a) (· + 1.0)
      pos := if a == right[pos]! then pos + 1 else pos - 1
      n := n + 1
    if pos == L then
      p := (p.zip trace).map fun (q, t) =>
        let q' := q + eta * min t 1.0 * (1.0 - q)
        max 0.02 (min 0.98 q')
    steps := steps.push n
  return steps

/-- Mean steps over the last 10 of 80 trials, averaged over 4 seeds. -/
def meanLate (L : Nat) (tau eta : Float) : Float :=
  let runs := (List.range 4).map fun sd =>
    let st := snarc L tau eta 80 400 sd.toUInt64
    ((st.extract 70 80).foldl (· + ·) 0).toFloat / 10.0
  runs.foldl (· + ·) 0 / 4.0

/-- Rows: `L`; columns: `τ = 0.5, 2, 8`, then no learning (`η = 0`). -/
def table : List (Nat × List Float) :=
  [2, 5].map fun L => (L, [0.5, 2.0, 8.0].map (fun tau => meanLate L tau 0.25) ++ [meanLate L 1.0 0.0])

#eval table

end L01
