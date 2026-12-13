import TheftThresholds.Basic

set_option maxHeartbeats 0
set_option maxRecDepth 20000

namespace TheftThresholds.Generated

open TheftThresholds

/- Corpus commit `736055ecb1cecf8a1a739a04ae59545ebcbd44fd`. -/

def caps : List Cap := [
  { act := Act.administrativeOffenses, code := 510000, headingOrdinal := 1, part := 0, index := 1, line := 1746, high := { num := 1, den := 2 }, excluded := false },
  { act := Act.administrativeOffenses, code := 1650100, headingOrdinal := 1, part := 0, index := 1, line := 6603, high := { num := 300, den := 1 }, excluded := false },
]

def bands : List Band := [
  { act := Act.administrativeOffenses, code := 510000, headingOrdinal := 1, part := 0, index := 1, line := 1749, low := { num := 50, den := 1 }, high := { num := 100, den := 1 }, fine := true, excluded := false },
  { act := Act.administrativeOffenses, code := 510000, headingOrdinal := 1, part := 0, index := 1, line := 1752, low := { num := 1, den := 2 }, high := { num := 2, den := 1 }, fine := false, excluded := false },
  { act := Act.administrativeOffenses, code := 510000, headingOrdinal := 1, part := 0, index := 2, line := 1755, low := { num := 100, den := 1 }, high := { num := 300, den := 1 }, fine := true, excluded := false },
  { act := Act.administrativeOffenses, code := 510000, headingOrdinal := 1, part := 0, index := 3, line := 1761, low := { num := 300, den := 1 }, high := { num := 600, den := 1 }, fine := true, excluded := false },
  { act := Act.administrativeOffenses, code := 510000, headingOrdinal := 1, part := 0, index := 4, line := 1767, low := { num := 600, den := 1 }, high := { num := 1000, den := 1 }, fine := true, excluded := false },
  { act := Act.criminal, code := 1850000, headingOrdinal := 1, part := 2, index := 1, line := 5178, low := { num := 100, den := 1 }, high := { num := 250, den := 1 }, fine := false, excluded := false },
]

def floors : List Floor := [
  { act := Act.administrativeOffenses, code := 1650100, headingOrdinal := 1, part := 0, index := 1, line := 6609, low := { num := 300, den := 1 }, strict := true, excluded := false },
  { act := Act.criminal, code := 1850000, headingOrdinal := 1, part := 3, index := 1, line := 5181, low := { num := 250, den := 1 }, strict := false, excluded := false },
  { act := Act.criminal, code := 1850000, headingOrdinal := 1, part := 4, index := 2, line := 5184, low := { num := 600, den := 1 }, strict := false, excluded := false },
]

theorem caps_ok : capsOk caps = true := by decide
theorem bands_ok : bandsOk bands = true := by decide
theorem floors_ok : floorsOk floors = true := by decide

theorem cap_count : caps.length = 2 := rfl
theorem band_count : bands.length = 6 := rfl
theorem fine_band_count :
    (bands.filter (·.fine)).length = 4 := by decide
theorem floor_count : floors.length = 3 := rfl

/-- The numbers inside `pettyFirst` and `pettySecond` are the stored lines of article 51. -/
theorem petty_parts_are_stored :
    caps.any (fun item => (item.act == Act.administrativeOffenses) && decide (item.code = 510000) && decide (item.line = 1746) && Frac.eq item.high half) = true ∧
      bands.any (fun item => (item.act == Act.administrativeOffenses) && decide (item.code = 510000) && decide (item.line = 1752) && Frac.eq item.low half && Frac.eq item.high (whole 2) && !item.fine) = true := by decide

/-- The fines compared in `petty_fine_bands_share_only_one_hundred` are the stored lines. -/
theorem petty_fines_are_stored :
    bands.any (fun item => (item.act == Act.administrativeOffenses) && decide (item.code = 510000) && decide (item.line = 1749) && Frac.eq item.low (whole 50) && Frac.eq item.high (whole 100) && item.fine) = true ∧
      bands.any (fun item => (item.act == Act.administrativeOffenses) && decide (item.code = 510000) && decide (item.line = 1755) && Frac.eq item.low (whole 100) && Frac.eq item.high (whole 300) && item.fine) = true := by decide

/-- The numbers inside `significantSum`, `largeSize` and `especiallyLargeSize` are the
stored lines of the note to article 185. -/
theorem theft_note_is_stored :
    bands.any (fun item => (item.act == Act.criminal) && decide (item.code = 1850000) && decide (item.line = 5178) && Frac.eq item.low (whole 100) && Frac.eq item.high (whole 250) && !item.fine) = true ∧
      floors.any (fun item => (item.act == Act.criminal) && decide (item.code = 1850000) && decide (item.line = 5181) && Frac.eq item.low (whole 250) && !item.strict) = true ∧
      floors.any (fun item => (item.act == Act.criminal) && decide (item.code = 1850000) && decide (item.line = 5184) && Frac.eq item.low (whole 600) && !item.strict) = true := by decide

/-- The numbers inside `unpaidUpTo` and `unpaidAbove` are the stored lines of article 165-1. -/
theorem unpaid_parts_are_stored :
    caps.any (fun item => (item.act == Act.administrativeOffenses) && decide (item.code = 1650100) && decide (item.line = 6603) && Frac.eq item.high (whole 300)) = true ∧
      floors.any (fun item => (item.act == Act.administrativeOffenses) && decide (item.code = 1650100) && decide (item.line = 6609) && Frac.eq item.low (whole 300) && item.strict) = true := by decide

end TheftThresholds.Generated
