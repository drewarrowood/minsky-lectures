/-!
# Lecture V — tag systems (companion to `l05_machines.py`, parts A and B)

A `m`-tag system reads the first letter of the word, deletes the first `m` letters, and
appends the production of the letter it read. It halts when the word is shorter than `m` or
starts with the halting letter.

* `wiki_example`: (a) the 2-tag example `a → ccbaH, b → cca, c → cc` from `baa` halts after
  5 steps with `Hcccccca`, by `decide` (kernel evaluation).
* `de_mol_collatz`: (a) De Mol's 2-tag system `a → bc, b → a, c → aaa` started on `aⁿ` passes
  through exactly the words `a^{n'}` of the modified Collatz sequence `n → n/2` (even),
  `(3n+1)/2` (odd), down to 1, for `n = 1 … 40`. Checked by `native_decide` (compiled code).
Parts C (Post's 3-tag system) and D (the two-counter machine) stay in Python.
-/

namespace L05

/-- One step of an `m`-tag system. -/
def tagStep (m : Nat) (rules : Char → List Char) (w : List Char) : List Char :=
  match w with
  | [] => []
  | x :: _ => w.drop m ++ rules x

/-- Run until halting (or `fuel` runs out): number of steps and final word. -/
def runTag (m : Nat) (rules : Char → List Char) (halt : Option Char) :
    Nat → List Char → Nat × List Char
  | 0, w => (0, w)
  | fuel + 1, w =>
    if w.length < m || (halt.isSome && w.head? == halt) then (0, w)
    else let r := runTag m rules halt fuel (tagStep m rules w); (r.1 + 1, r.2)

def wikiRules : Char → List Char
  | 'a' => "ccbaH".toList | 'b' => "cca".toList | 'c' => "cc".toList | _ => []

theorem wiki_example : runTag 2 wikiRules (some 'H') 20 "baa".toList = (5, "Hcccccca".toList) := by
  decide

def deMol : Char → List Char
  | 'a' => "bc".toList | 'b' => "a".toList | 'c' => "aaa".toList | _ => []

/-- Lengths of the all-`a` words met while running De Mol's system from `aⁿ`. -/
def aWords (fuel : Nat) (w : List Char) : List Nat :=
  match fuel with
  | 0 => []
  | fuel + 1 =>
    if w.length < 2 then [] else
    let w' := tagStep 2 deMol w
    (if w'.all (· == 'a') then [w'.length] else []) ++ aWords fuel w'

/-- The modified Collatz sequence from `n` down to 1. -/
def collatz : Nat → Nat → List Nat
  | 0, _ => []
  | fuel + 1, n => if n ≤ 1 then [n] else n :: collatz fuel (if n % 2 == 0 then n / 2 else (3 * n + 1) / 2)

theorem de_mol_collatz :
    (List.range 40).all (fun i =>
      let n := i + 1
      n :: aWords 100000 (List.replicate n 'a') == collatz 1000 n) = true := by
  native_decide

#eval aWords 1000 (List.replicate 7 'a')   -- 11, 17, 26, 13, 20, 10, 5, 8, 4, 2, 1

end L05
