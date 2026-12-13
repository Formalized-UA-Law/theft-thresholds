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
  { act := Act.criminal, code := 2890000, headingOrdinal := 1, part := 2, index := 1, line := 8115, low := { num := 100, den := 1 }, high := { num := 250, den := 1 }, fine := false, excluded := false },
]

def floors : List Floor := [
  { act := Act.administrativeOffenses, code := 1650100, headingOrdinal := 1, part := 0, index := 1, line := 6609, low := { num := 300, den := 1 }, strict := true, excluded := false },
  { act := Act.criminal, code := 1850000, headingOrdinal := 1, part := 3, index := 1, line := 5181, low := { num := 250, den := 1 }, strict := false, excluded := false },
  { act := Act.criminal, code := 1850000, headingOrdinal := 1, part := 4, index := 2, line := 5184, low := { num := 600, den := 1 }, strict := false, excluded := false },
  { act := Act.criminal, code := 2890000, headingOrdinal := 1, part := 3, index := 1, line := 8121, low := { num := 250, den := 1 }, strict := false, excluded := false },
]

def termBands : List TermBand := [
  { act := Act.criminal, code := 2890000, headingOrdinal := 1, part := 2, index := 1, line := 8118, low := { num := 5, den := 1 }, high := { num := 8, den := 1 }, excluded := false },
  { act := Act.criminal, code := 2890000, headingOrdinal := 1, part := 3, index := 2, line := 8124, low := { num := 8, den := 1 }, high := { num := 12, den := 1 }, excluded := false },
]

def conditions : List Condition := [
  { act := Act.administrativeOffenses, code := 400000, headingOrdinal := 1, part := 0, index := 1, line := 1371, unit := MoneyUnit.taxFreeMinimum, low := End.none, high := End.closed { num := 2, den := 1 }, excluded := false },
  { act := Act.administrativeOffenses, code := 400000, headingOrdinal := 1, part := 0, index := 2, line := 1374, unit := MoneyUnit.taxFreeMinimum, low := End.none, high := End.closed { num := 1, den := 1 }, excluded := false },
  { act := Act.administrativeOffenses, code := 510000, headingOrdinal := 1, part := 0, index := 1, line := 1746, unit := MoneyUnit.taxFreeMinimum, low := End.none, high := End.closed { num := 1, den := 2 }, excluded := false },
  { act := Act.administrativeOffenses, code := 510000, headingOrdinal := 1, part := 0, index := 2, line := 1752, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1, den := 2 }, high := End.closed { num := 2, den := 1 }, excluded := false },
  { act := Act.administrativeOffenses, code := 570000, headingOrdinal := 1, part := 0, index := 1, line := 2010, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 300, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1350100, headingOrdinal := 1, part := 0, index := 1, line := 4962, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 50, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1550200, headingOrdinal := 1, part := 0, index := 1, line := 5499, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 3, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1610100, headingOrdinal := 1, part := 0, index := 1, line := 5715, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1620300, headingOrdinal := 1, part := 0, index := 1, line := 5760, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1630000, headingOrdinal := 2, part := 0, index := 1, line := 5784, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1630700, headingOrdinal := 1, part := 0, index := 1, line := 5922, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1640000, headingOrdinal := 1, part := 0, index := 1, line := 6198, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1640500, headingOrdinal := 1, part := 0, index := 1, line := 6303, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1641500, headingOrdinal := 1, part := 0, index := 1, line := 6510, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1641600, headingOrdinal := 1, part := 0, index := 1, line := 6531, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1650100, headingOrdinal := 1, part := 0, index := 1, line := 6603, unit := MoneyUnit.taxFreeMinimum, low := End.none, high := End.closed { num := 300, den := 1 }, excluded := false },
  { act := Act.administrativeOffenses, code := 1650100, headingOrdinal := 1, part := 0, index := 2, line := 6609, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 300, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1660800, headingOrdinal := 1, part := 0, index := 1, line := 6915, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1661600, headingOrdinal := 1, part := 0, index := 1, line := 7137, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1661700, headingOrdinal := 1, part := 0, index := 1, line := 7152, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.administrativeOffenses, code := 1720600, headingOrdinal := 1, part := 0, index := 1, line := 7704, unit := MoneyUnit.subsistenceMinimum, low := End.closed { num := 150, den := 1 }, high := End.closed { num := 750, den := 1 }, excluded := false },
  { act := Act.administrativeOffenses, code := 1720901, headingOrdinal := 1, part := 0, index := 1, line := 7803, unit := MoneyUnit.subsistenceMinimum, low := End.none, high := End.closed { num := 20, den := 1 }, excluded := false },
  { act := Act.administrativeOffenses, code := 1840100, headingOrdinal := 1, part := 0, index := 1, line := 8634, unit := MoneyUnit.taxFreeMinimum, low := End.none, high := End.closed { num := 5, den := 1 }, excluded := false },
  { act := Act.administrativeOffenses, code := 2121000, headingOrdinal := 1, part := 0, index := 1, line := 11043, unit := MoneyUnit.taxFreeMinimum, low := End.none, high := End.closed { num := 3, den := 50 }, excluded := false },
  { act := Act.criminal, code := 1100200, headingOrdinal := 1, part := 2, index := 1, line := 3273, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 6000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1100200, headingOrdinal := 1, part := 3, index := 2, line := 3276, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 18000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1110100, headingOrdinal := 1, part := 4, index := 1, line := 3363, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1600000, headingOrdinal := 1, part := 5, index := 1, line := 4701, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 3, den := 50 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1760000, headingOrdinal := 1, part := 3, index := 1, line := 4989, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 20, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1760000, headingOrdinal := 1, part := 3, index := 2, line := 4989, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 200, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1760000, headingOrdinal := 1, part := 3, index := 3, line := 4989, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1820000, headingOrdinal := 1, part := 2, index := 1, line := 5091, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1850000, headingOrdinal := 1, part := 2, index := 1, line := 5178, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.closed { num := 250, den := 1 }, excluded := false },
  { act := Act.criminal, code := 1850000, headingOrdinal := 1, part := 3, index := 2, line := 5181, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 250, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1850000, headingOrdinal := 1, part := 4, index := 3, line := 5184, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 600, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1880100, headingOrdinal := 1, part := 2, index := 1, line := 5274, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1880100, headingOrdinal := 1, part := 2, index := 2, line := 5274, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 250, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1920000, headingOrdinal := 1, part := 2, index := 1, line := 5397, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 50, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1920000, headingOrdinal := 1, part := 2, index := 2, line := 5397, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1970100, headingOrdinal := 1, part := 4, index := 1, line := 5520, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1990000, headingOrdinal := 1, part := 3, index := 1, line := 5565, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 200, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 1990000, headingOrdinal := 1, part := 3, index := 2, line := 5565, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 400, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2010100, headingOrdinal := 1, part := 2, index := 1, line := 5679, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 18, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2010100, headingOrdinal := 1, part := 2, index := 2, line := 5679, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 36, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2010200, headingOrdinal := 1, part := 2, index := 1, line := 5712, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 350, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2010200, headingOrdinal := 1, part := 2, index := 2, line := 5712, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2010200, headingOrdinal := 1, part := 2, index := 3, line := 5712, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 3000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2010300, headingOrdinal := 1, part := 3, index := 1, line := 5742, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 5000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2010300, headingOrdinal := 1, part := 3, index := 2, line := 5742, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 10000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2010400, headingOrdinal := 1, part := 3, index := 1, line := 5769, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 750, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2010400, headingOrdinal := 1, part := 3, index := 2, line := 5769, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1500, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2030100, headingOrdinal := 1, part := 2, index := 1, line := 5796, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 20, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2030100, headingOrdinal := 1, part := 2, index := 2, line := 5796, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2060000, headingOrdinal := 1, part := 3, index := 1, line := 5886, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2060200, headingOrdinal := 1, part := 3, index := 1, line := 5913, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2090000, headingOrdinal := 1, part := 1, index := 1, line := 5949, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 6000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2090000, headingOrdinal := 1, part := 2, index := 2, line := 5952, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 18000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2100000, headingOrdinal := 1, part := 2, index := 1, line := 5994, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2100000, headingOrdinal := 1, part := 3, index := 2, line := 5997, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 3000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2120000, headingOrdinal := 1, part := 6, index := 1, line := 6051, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 3000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2120000, headingOrdinal := 1, part := 6, index := 2, line := 6051, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 5000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2120000, headingOrdinal := 1, part := 6, index := 3, line := 6051, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 7000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2120100, headingOrdinal := 1, part := 5, index := 1, line := 6084, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2120100, headingOrdinal := 1, part := 5, index := 2, line := 6084, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 3000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2120100, headingOrdinal := 1, part := 5, index := 3, line := 6084, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 5000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2180100, headingOrdinal := 1, part := 1, index := 1, line := 6135, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 10000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2190000, headingOrdinal := 1, part := 0, index := 1, line := 6153, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2220100, headingOrdinal := 1, part := 2, index := 1, line := 6240, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2220100, headingOrdinal := 1, part := 2, index := 2, line := 6243, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2220100, headingOrdinal := 1, part := 3, index := 3, line := 6246, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2220200, headingOrdinal := 1, part := 2, index := 1, line := 6267, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 30000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2220200, headingOrdinal := 1, part := 2, index := 2, line := 6270, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 30000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2220200, headingOrdinal := 1, part := 3, index := 3, line := 6273, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 180000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2230100, headingOrdinal := 1, part := 1, index := 1, line := 6294, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 20, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2240000, headingOrdinal := 1, part := 2, index := 1, line := 6327, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 300, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2240000, headingOrdinal := 1, part := 2, index := 2, line := 6327, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2270000, headingOrdinal := 1, part := 0, index := 1, line := 6348, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2290000, headingOrdinal := 1, part := 3, index := 1, line := 6378, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 20, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2290000, headingOrdinal := 1, part := 3, index := 2, line := 6378, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 200, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2290000, headingOrdinal := 1, part := 3, index := 3, line := 6378, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2320100, headingOrdinal := 1, part := 4, index := 1, line := 6441, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2320100, headingOrdinal := 1, part := 2, index := 2, line := 6444, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2320200, headingOrdinal := 1, part := 2, index := 1, line := 6468, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2330000, headingOrdinal := 1, part := 2, index := 1, line := 6519, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2390100, headingOrdinal := 1, part := 3, index := 1, line := 6618, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2400000, headingOrdinal := 1, part := 4, index := 1, line := 6678, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 30, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2400000, headingOrdinal := 1, part := 4, index := 2, line := 6678, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2400100, headingOrdinal := 1, part := 3, index := 1, line := 6705, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2460000, headingOrdinal := 1, part := 4, index := 1, line := 6834, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 20, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2460000, headingOrdinal := 1, part := 2, index := 2, line := 6837, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 60, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2480000, headingOrdinal := 1, part := 2, index := 1, line := 6870, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 250, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2540000, headingOrdinal := 1, part := 4, index := 1, line := 6981, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 250, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2540000, headingOrdinal := 1, part := 4, index := 2, line := 6984, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2580500, headingOrdinal := 1, part := 4, index := 1, line := 7308, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 6000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2580500, headingOrdinal := 1, part := 2, index := 2, line := 7311, unit := MoneyUnit.taxFreeMinimum, low := End.strict { num := 18000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2650000, headingOrdinal := 1, part := 4, index := 1, line := 7521, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 300, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2700000, headingOrdinal := 1, part := 2, index := 1, line := 7665, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 300, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2700000, headingOrdinal := 1, part := 2, index := 2, line := 7665, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2700100, headingOrdinal := 1, part := 2, index := 1, line := 7695, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 300, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2700100, headingOrdinal := 1, part := 2, index := 2, line := 7695, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 2890000, headingOrdinal := 1, part := 2, index := 1, line := 8115, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.closed { num := 250, den := 1 }, excluded := false },
  { act := Act.criminal, code := 2890000, headingOrdinal := 1, part := 3, index := 2, line := 8121, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 250, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3010000, headingOrdinal := 1, part := 3, index := 1, line := 8442, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 200, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3060000, headingOrdinal := 1, part := 2, index := 1, line := 8652, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 200, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3600000, headingOrdinal := 1, part := 1, index := 1, line := 9969, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 1000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3610000, headingOrdinal := 1, part := 6, index := 1, line := 10020, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 300, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3640000, headingOrdinal := 1, part := 3, index := 1, line := 10158, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3640000, headingOrdinal := 1, part := 4, index := 2, line := 10161, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 250, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3660200, headingOrdinal := 1, part := 1, index := 1, line := 10287, unit := MoneyUnit.subsistenceMinimum, low := End.closed { num := 750, den := 1 }, high := End.closed { num := 2500, den := 1 }, excluded := false },
  { act := Act.criminal, code := 3660200, headingOrdinal := 1, part := 2, index := 2, line := 10293, unit := MoneyUnit.subsistenceMinimum, low := End.strict { num := 2500, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3680000, headingOrdinal := 1, part := 4, index := 1, line := 10368, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 100, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3680000, headingOrdinal := 1, part := 4, index := 2, line := 10368, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 200, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3680000, headingOrdinal := 1, part := 4, index := 3, line := 10368, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3680500, headingOrdinal := 1, part := 1, index := 1, line := 10467, unit := MoneyUnit.subsistenceMinimum, low := End.strict { num := 3000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 3690300, headingOrdinal := 1, part := 3, index := 1, line := 10569, unit := MoneyUnit.subsistenceMinimum, low := End.strict { num := 20, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 4160000, headingOrdinal := 1, part := 2, index := 1, line := 11640, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 600, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 4160000, headingOrdinal := 1, part := 2, index := 2, line := 11643, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 60000, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 4250000, headingOrdinal := 1, part := 2, index := 1, line := 11820, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 250, den := 1 }, high := End.none, excluded := false },
  { act := Act.criminal, code := 4250000, headingOrdinal := 1, part := 2, index := 2, line := 11820, unit := MoneyUnit.taxFreeMinimum, low := End.closed { num := 500, den := 1 }, high := End.none, excluded := false },
]

theorem caps_ok : capsOk caps = true := by decide
theorem bands_ok : bandsOk bands = true := by decide
theorem floors_ok : floorsOk floors = true := by decide
theorem term_bands_ok : termBandsOk termBands = true := by decide
theorem conditions_ok : conditionsOk conditions = true := by decide

theorem cap_count : caps.length = 2 := rfl
theorem band_count : bands.length = 7 := rfl
theorem fine_band_count :
    (bands.filter (·.fine)).length = 4 := by decide
theorem floor_count : floors.length = 4 := rfl
theorem term_band_count : termBands.length = 2 := rfl
theorem condition_count : conditions.length = 119 := rfl

/-- Among all stored value conditions of the two codes, these are the only pairs
of one article whose closed ends meet at one number. -/
theorem closed_meetings :
    closedMeetings conditions = [(Act.administrativeOffenses, 1746, 1752), (Act.criminal, 5178, 5181), (Act.criminal, 8115, 8121)] := by decide

/-- The only pairs of one article cut at one number by a closed and a strict end. -/
theorem clean_cuts :
    cleanCuts conditions = [(Act.administrativeOffenses, 6603, 6609), (Act.criminal, 10287, 10293)] := by decide

/-- No two conditions of one article leave out the number between them. -/
theorem open_meetings :
    openMeetings conditions = [] := by decide

/-- No two conditions of one article have a hole between them. -/
theorem no_holes :
    holes conditions = [] := by decide

/-- So many conditions have a high end. Only after a high end can a hole begin. -/
theorem high_end_count :
    (conditions.filter (·.high != End.none)).length = 12 := by decide

/-- Pairs of the two codes on one subject and one measure, matched by hand. -/
def crossPairs : List CrossPair := [
  { lowerLine := 7704, lowerIndex := 1, upperLine := 10287, upperIndex := 1 },
  { lowerLine := 7803, lowerIndex := 1, upperLine := 10569, upperIndex := 1 },
  { lowerLine := 11043, lowerIndex := 1, upperLine := 4701, upperIndex := 1 },
  { lowerLine := 8634, lowerIndex := 1, upperLine := 10158, upperIndex := 1 },
  { lowerLine := 6609, lowerIndex := 2, upperLine := 6084, upperIndex := 1 },
]

/-- How the two conditions of every matched pair stand to each other. -/
theorem cross_junctions :
    crossJunctions conditions crossPairs = [some Junction.closedMeet, some Junction.cleanCut, some Junction.cleanCut, some Junction.hole, some Junction.noUpperEnd] := by decide

/-- The numbers inside `statePropertyUpTo`, `substantialDamage` and
`evasionSignificant` are the stored lines. -/
theorem cross_numbers_are_stored :
    (conditionAt conditions Act.administrativeOffenses 8634 1).map (·.high) =
        some (End.closed (whole 5)) ∧
      (conditionAt conditions Act.criminal 10158 1).map (·.low) =
        some (End.closed (whole 100)) ∧
      (conditionAt conditions Act.administrativeOffenses 6609 2).map (·.low) =
        some (End.strict (whole 300)) ∧
      (conditionAt conditions Act.criminal 6084 1).map (·.low) =
        some (End.closed (whole 1000)) := by decide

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

/-- The numbers inside `vehicleSecond` and `vehicleThird`, and the prison terms of
parts two and three, are the stored lines of article 289. -/
theorem vehicle_parts_are_stored :
    bands.any (fun item => (item.act == Act.criminal) && decide (item.code = 2890000) && decide (item.line = 8115) && Frac.eq item.low (whole 100) && Frac.eq item.high (whole 250) && !item.fine) = true ∧
      floors.any (fun item => (item.act == Act.criminal) && decide (item.code = 2890000) && decide (item.line = 8121) && Frac.eq item.low (whole 250) && !item.strict) = true ∧
      termBands.any (fun item => (item.act == Act.criminal) && decide (item.code = 2890000) && decide (item.line = 8118) && Frac.eq item.low (whole 5) && Frac.eq item.high (whole 8)) = true ∧
      termBands.any (fun item => (item.act == Act.criminal) && decide (item.code = 2890000) && decide (item.line = 8124) && Frac.eq item.low (whole 8) && Frac.eq item.high (whole 12)) = true := by decide

/-- The number inside `giftUpTo` and `giftAbove` is stored once in each code. -/
theorem gift_parts_are_stored :
    conditions.any (fun item => (item.act == Act.administrativeOffenses) &&
      decide (item.code = 2121000) && decide (item.line = 11043) &&
      (item.high == End.closed { num := 3, den := 50 })) = true ∧
      conditions.any (fun item => (item.act == Act.criminal) &&
        decide (item.code = 1600000) && decide (item.line = 4701) &&
        (item.low == End.strict { num := 3, den := 50 })) = true := by decide

/-- The numbers inside the declaration functions are stored: article 172-6 of the Code
of Administrative Offences and parts one and two of article 366-2 of the Criminal Code,
all in subsistence minimums. -/
theorem declaration_parts_are_stored :
    conditions.any (fun item => (item.act == Act.administrativeOffenses) &&
      (item.unit == MoneyUnit.subsistenceMinimum) &&
      decide (item.code = 1720600) && decide (item.line = 7704) &&
      (item.low == End.closed (whole 150)) && (item.high == End.closed (whole 750))) = true ∧
      conditions.any (fun item => (item.act == Act.criminal) &&
        (item.unit == MoneyUnit.subsistenceMinimum) &&
        decide (item.code = 3660200) && decide (item.line = 10287) &&
        (item.low == End.closed (whole 750)) && (item.high == End.closed (whole 2500))) = true ∧
      conditions.any (fun item => (item.act == Act.criminal) &&
        (item.unit == MoneyUnit.subsistenceMinimum) &&
        decide (item.code = 3660200) && decide (item.line = 10293) &&
        (item.low == End.strict (whole 2500))) = true := by decide

/-- The number inside `betUpTo` and `betAbove` is stored once in each code. -/
theorem bet_parts_are_stored :
    conditions.any (fun item => (item.act == Act.administrativeOffenses) &&
      (item.unit == MoneyUnit.subsistenceMinimum) &&
      decide (item.code = 1720901) && decide (item.line = 7803) &&
      (item.high == End.closed (whole 20))) = true ∧
      conditions.any (fun item => (item.act == Act.criminal) &&
        (item.unit == MoneyUnit.subsistenceMinimum) &&
        decide (item.code = 3690300) && decide (item.line = 10569) &&
        (item.low == End.strict (whole 20))) = true := by decide

/-- The numbers inside `unpaidUpTo` and `unpaidAbove` are the stored lines of article 165-1. -/
theorem unpaid_parts_are_stored :
    caps.any (fun item => (item.act == Act.administrativeOffenses) && decide (item.code = 1650100) && decide (item.line = 6603) && Frac.eq item.high (whole 300)) = true ∧
      floors.any (fun item => (item.act == Act.administrativeOffenses) && decide (item.code = 1650100) && decide (item.line = 6609) && Frac.eq item.low (whole 300) && item.strict) = true := by decide

end TheftThresholds.Generated
