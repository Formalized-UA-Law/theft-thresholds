import TheftThresholds.Basic
import TheftThresholds.Generated

open TheftThresholds.Generated

/-
`lake build` elaborates every theorem.
These commands record the axioms of one theorem of each kind.
`tools/verify.py` prints the axioms of every theorem.
-/

#print axioms bands_ok
#print axioms petty_parts_are_stored
#print axioms theft_note_is_stored
#print axioms closed_meetings
#print axioms clean_cuts
#print axioms TheftThresholds.closed_ends_meet_exactly_there
#print axioms TheftThresholds.closed_and_open_ends_cut_cleanly
#print axioms TheftThresholds.vehicle_parts_meet_at_250
#print axioms TheftThresholds.declaration_codes_meet_at_750
#print axioms declaration_parts_are_stored
#print axioms TheftThresholds.petty_parts_overlap_exactly_at_half
#print axioms TheftThresholds.amended_petty_parts_partition
#print axioms TheftThresholds.significant_and_large_meet_at_250
#print axioms TheftThresholds.unpaid_parts_partition
