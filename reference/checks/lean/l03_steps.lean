/-!
# Lecture III — Steps (companion to `l03_steps.py`)

* Part B arithmetic, (a): `10^20` blind trials against `5 · 10^4` with four subgoals is a
  factor `2 · 10^15`; even `10^6` failed plans leave a factor `2 · 10^9`. The worst cases of the
  runnable searches are `b^L` blind and `⌈L/k⌉ · b^k` with an island test every `k` steps.
* Part A: the two success functions, `smooth` (bits matched) and `mesa` (leading whole blocks
  matched), as definitions with `#eval`; the hill-climbing runs stay in Python.
-/

namespace L03

theorem islands_factor : 10 ^ 20 = 2 * 10 ^ 15 * (5 * 10 ^ 4) := by decide
theorem failed_plans : 10 ^ 20 = 2 * 10 ^ 9 * (5 * 10 ^ 4 * 10 ^ 6) := by decide

/-- Worst-case trials with an island test every `k` steps. -/
def islandsWorst (b L k : Nat) : Nat := ((L + k - 1) / k) * b ^ k

theorem worst_cases :
    (4 ^ 10, islandsWorst 4 10 2, islandsWorst 4 10 5) = (1048576, 80, 2048) ∧
    (10 ^ 6, islandsWorst 10 6 2, islandsWorst 10 6 3) = (1000000, 300, 2000) := by decide

/-- Bits that match. -/
def smooth (x t : List Bool) : Nat := ((x.zip t).filter (fun p => p.1 == p.2)).length

/-- Number of leading `B`-bit blocks that match exactly. -/
def mesa (B : Nat) (x t : List Bool) : Nat :=
  let rec go (x t : List Bool) (fuel : Nat) : Nat :=
    match fuel with
    | 0 => 0
    | fuel + 1 =>
      if x.isEmpty then 0
      else if x.take B == t.take B then 1 + go (x.drop B) (t.drop B) fuel else 0
  go x t x.length

/-- A 10-bit target and a guess that is right in 9 bits, wrong in bit 2. -/
def tgt : List Bool := [true, false, true, true, false, false, true, false, true, true]
def guess : List Bool := [true, false, false, true, false, false, true, false, true, true]

/-- (a) The smooth score sees 9 of 10 bits; the 5-bit mesa score sees nothing, because the
wrong bit is in the first block: the climber gets no signal from the other 9. -/
theorem mesa_flat : smooth guess tgt = 9 ∧ mesa 5 guess tgt = 0 ∧ mesa 5 tgt tgt = 2 := by decide

#eval (smooth guess tgt, mesa 5 guess tgt, mesa 5 tgt tgt)

end L03
