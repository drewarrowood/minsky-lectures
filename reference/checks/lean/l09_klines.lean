/-!
# Lecture IX — K-lines (companion to `l09_klines.py`, part B)

An accumulating K-node keeps, for each cross-exclusion group, the value on which all the
instances it has seen agree, and drops a group as soon as two instances conflict there.

* `accumulate_box_chair_table`: (a) after box, chair, table it keeps only `top = flat` and
  `rigid = yes`, as the Python prints.
* `accumulate_antitone`: (a) seeing one more instance never adds a kept group.
-/

namespace L09

abbrev Inst := List (String × String)

def box : Inst := [("material", "cardboard"), ("legs", "0"), ("top", "flat"), ("rigid", "yes"),
  ("height", "knee"), ("use", "storage")]
def chair : Inst := [("material", "wood"), ("legs", "4"), ("top", "flat"), ("rigid", "yes"),
  ("height", "knee"), ("use", "sitting")]
def table : Inst := [("material", "wood"), ("legs", "4"), ("top", "flat"), ("rigid", "yes"),
  ("height", "waist"), ("use", "eating")]

/-- Keep the entries of `k` that the new instance agrees with. -/
def addInst (k : Inst) (x : Inst) : Inst := k.filter (fun e => x.lookup e.1 == some e.2)

def accumulate : List Inst → Inst
  | [] => []
  | x :: xs => xs.foldl addInst x

theorem accumulate_box_chair_table :
    accumulate [box] = box ∧
    accumulate [box, chair] = [("top", "flat"), ("rigid", "yes"), ("height", "knee")] ∧
    accumulate [box, chair, table] = [("top", "flat"), ("rigid", "yes")] := by decide

theorem accumulate_antitone (k x : Inst) : addInst k x ⊆ k := fun _ h => (List.mem_filter.1 h).1

#eval accumulate [box, chair, table]

end L09
