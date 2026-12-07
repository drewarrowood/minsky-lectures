import MinskyPerceptrons
import l00_dates
import l01_snarc
import l02_cycles
import l02_partition
import l03_steps
import l04_confocal
import l05_machines
import l05_spheres
import l06_euler
import l06_theorems
import l07_rosenblatt
import l08_frames
import l09_klines
import l10_critics
import l11_neat_scruffy
import l12_self_model

/-!
Axioms used by each named theorem. `propext`, `Classical.choice`, `Quot.sound` are Lean's
standard axioms. An axiom named `…_native.native_decide.ax_…` appears exactly where a proof
uses `native_decide`, i.e. trusts compiled evaluation. `sorryAx` would mark an unproved step;
the build output (`axioms_output.txt`) shows it appears nowhere.
-/

#print axioms Minsky.not_computes_of_balanced
#print axioms Minsky.parity_order_ge
#print axioms Minsky.parity_order_le
#print axioms Minsky.parity_order_eq
#print axioms Minsky.parity_masks
#print axioms Minsky.gamba_parity
#print axioms Minsky.Plane.four_figures
#print axioms Minsky.Plane.fig_connected_iff
#print axioms Minsky.Plane.theorem_0_8
#print axioms Minsky.Grid3.connected_or_hole_not_order_two
#print axioms L00.itinerary_sorted
#print axioms L00.age_at_death
#print axioms L01.reward_up
#print axioms L01.reward_le_one
#print axioms L02.rep_of_ge
#print axioms L02.not_rep
#print axioms L02.cycles_ten
#print axioms L02.three_distinct
#print axioms L02.typed_examples_same
#print axioms L02p.minsky_5_18
#print axioms L03.islands_factor
#print axioms L03.worst_cases
#print axioms L03.mesa_flat
#print axioms L04.table
#print axioms L04.rel_antitone
#print axioms L05.wiki_example
#print axioms L05.de_mol_collatz
#print axioms L05.borsuk_ulam_circle
#print axioms L06.l06_connected_or_hole_not_order_two
#print axioms L07.xor_not_order_one
#print axioms L07.rule_on_xor
#print axioms L08.most_fails
#print axioms L08.all_holds
#print axioms L09.accumulate_box_chair_table
#print axioms L09.accumulate_antitone
#print axioms L10.must_repeat
#print axioms L11.differences
#print axioms L12.contrary_wins
#print axioms L12.no_universal_predictor
