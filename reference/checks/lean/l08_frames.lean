/-!
# Lecture VIII — frames (companion to `l08_frames.py`, part B)

The Frames memo (sec. 1.12): "Most A's are B's and most B's are C's ==> most A's are C's ...
even though this is sometimes false". "Most" = more than half.

* `most_fails`: (a) the hand example `A = {1,2,3}`, `B = {2,…,6}`, `C = {4,…,7}`: most A are B
  (2 of 3), most B are C (3 of 5), and no A is C.
* `all_holds`: (a) with "all" in place of "most" the inference is valid, for every finite set.
The Python's sampling frequencies (32.0% vs 0.0%) and parts A, C, D stay in Python.
-/

namespace L08

def most (A B : List Nat) : Bool := 2 * (A.filter (· ∈ B)).length > A.length
def all' (A B : List Nat) : Bool := A.all (· ∈ B)

def A : List Nat := [1, 2, 3]
def B : List Nat := [2, 3, 4, 5, 6]
def C : List Nat := [4, 5, 6, 7]

theorem most_fails : most A B = true ∧ most B C = true ∧ (A.filter (· ∈ C)).length = 0 := by
  decide

theorem all_holds (A B C : List Nat) (h1 : all' A B = true) (h2 : all' B C = true) :
    all' A C = true := by
  simp only [all', List.all_eq_true, decide_eq_true_eq] at *
  exact fun x hx => h2 x (h1 x hx)

#eval (most A B, most B C, A.filter (· ∈ C))

end L08
