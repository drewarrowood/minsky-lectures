#!/bin/bash
# Build every Looking Inside Lean file against the first series' Lean project (Mathlib v4.34.1, hard-linked; no download).
cd /workspace/minsky-lectures/reference/checks/lean || exit 1
D=/workspace/minsky-looking-inside/reference/checks/lean/LookingInside
: > $D/build_output.txt
for f in ProbesAndDepth ReadersWriters Patching Ablation Superposition Dictionaries Induction Room; do
  echo "=== $f.lean" >> $D/build_output.txt
  lake env lean $D/$f.lean 2>&1 | grep -v 'has local changes' >> $D/build_output.txt
  echo "exit ${PIPESTATUS[0]}" >> $D/build_output.txt
done
echo "sorry in proofs: $(grep -n 'sorry' $D/*.lean | grep -v '^\S*:[0-9]*:\s*--' | grep -v -- '-/' | grep -vi 'no .sorry\|nothing .*sorry\|sorryAx' | wc -l)" >> $D/build_output.txt
