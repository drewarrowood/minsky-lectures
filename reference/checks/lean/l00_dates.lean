/-!
# Lecture 0 — dates (companion to `l00_dates.py`)

The Python script checks each date of the itinerary against the text of its source.
Lean cannot see those sources, so this file checks only what follows from the dates
as written: they are in order, and the ages they imply.
A date is `(year, month, day)`; `0` means the source gives no month or day, and then
`ageOn` gives the age at the start of that year or month.
-/

namespace L00

structure Date where
  y : Nat
  m : Nat
  d : Nat
deriving DecidableEq, Repr

/-- A sortable number for a date. -/
def Date.key (x : Date) : Nat := x.y * 10000 + x.m * 100 + x.d

/-- Whole years from `born` to `x`. -/
def ageOn (born x : Date) : Nat :=
  x.y - born.y - (if x.m * 100 + x.d < born.m * 100 + born.d then 1 else 0)

def born : Date := ⟨1927, 8, 9⟩
def died : Date := ⟨2016, 1, 24⟩

/-- The itinerary's dated events, as `l00_dates.py` finds them in the sources. -/
def itinerary : List (String × Date) :=
  [("born, New York City", born),
   ("Harvard B.A.", ⟨1950, 0, 0⟩),
   ("SNARC built", ⟨1951, 0, 0⟩),
   ("thesis recommended", ⟨1953, 12, 0⟩),
   ("Princeton Ph.D.", ⟨1954, 0, 0⟩),
   ("Dartmouth proposal", ⟨1955, 8, 31⟩),
   ("Dartmouth summer", ⟨1956, 0, 0⟩),
   ("confocal patent filed", ⟨1957, 11, 7⟩),
   ("Steps received", ⟨1960, 10, 24⟩),
   ("confocal patent granted", ⟨1961, 12, 19⟩),
   ("Frames memo", ⟨1974, 6, 0⟩),
   ("K-lines memo", ⟨1979, 6, 0⟩),
   ("Emotion Machine", ⟨2006, 0, 0⟩),
   ("died, Boston", died)]

/-- (a) The itinerary is in chronological order. -/
theorem itinerary_sorted : itinerary.Pairwise (fun a b => a.2.key ≤ b.2.key) := by decide

/-- (a) Age at death: 88. -/
theorem age_at_death : ageOn born died = 88 := by decide

/-- (a) Age when the SNARC year began and when the Ph.D. year began: 23 and 26. -/
theorem age_snarc : ageOn born ⟨1951, 1, 1⟩ = 23 ∧ ageOn born ⟨1954, 1, 1⟩ = 26 := by decide

/-- (a) The patent was granted four years after it was filed (counting calendar years). -/
theorem patent_years : (1961 : Nat) - 1957 = 4 := rfl

#eval itinerary.map (fun e => (e.1, ageOn born e.2))

end L00
