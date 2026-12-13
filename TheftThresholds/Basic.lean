/-
Value thresholds of theft, in tax-free minimums.

Article 51 of the Code of Administrative Offences splits petty theft by
the value of the property: part one up to one half of a minimum, part two
from one half to two minimums. The note to article 185 of the Criminal
Code names significant damage (one hundred to two hundred fifty minimums),
large size (two hundred fifty and more) and especially large size (six
hundred and more).

A value is a fraction `num / den` of the minimum. Each rule is a function
of the value. Comparison is by cross product in `Nat`, with no division
and no floating point. Whether an act is theft, and the material standing
of the victim that significant damage also requires, are facts decided
outside this kernel.

The functions follow the wording. Where two wordings meet at one value,
both functions are true there, and a theorem says so. An `Amended`
function is a proposal, not the law.
-/
namespace TheftThresholds

structure Frac where
  num : Nat
  den : Nat
deriving Repr, DecidableEq, BEq, Inhabited

def Frac.wf (f : Frac) : Bool :=
  decide (0 < f.num) && decide (0 < f.den) && decide (Nat.gcd f.num f.den = 1)

def Frac.le (a b : Frac) : Bool :=
  decide (a.num * b.den ≤ b.num * a.den)

def Frac.lt (a b : Frac) : Bool :=
  decide (a.num * b.den < b.num * a.den)

def Frac.eq (a b : Frac) : Bool :=
  decide (a.num = b.num) && decide (a.den = b.den)

/-- The same value by cross product. It is not the same writing. -/
def Frac.same (a b : Frac) : Prop :=
  a.num * b.den = b.num * a.den

inductive Act
  | administrativeOffenses
  | criminal
deriving Repr, DecidableEq, BEq, Inhabited

/-- High end only: ``не перевищує N``. -/
structure Cap where
  act : Act
  code : Nat
  headingOrdinal : Nat
  part : Nat
  index : Nat
  line : Nat
  high : Frac
  excluded : Bool
deriving Repr, DecidableEq, BEq

/-- Both ends: ``від A до B``. `fine` marks a band of a fine, not of a value. -/
structure Band where
  act : Act
  code : Nat
  headingOrdinal : Nat
  part : Nat
  index : Nat
  line : Nat
  low : Frac
  high : Frac
  fine : Bool
  excluded : Bool
deriving Repr, DecidableEq, BEq

/-- Low end only. `strict = false` is ``N і більше``. `strict = true` is ``більше N``. -/
structure Floor where
  act : Act
  code : Nat
  headingOrdinal : Nat
  part : Nat
  index : Nat
  line : Nat
  low : Frac
  strict : Bool
  excluded : Bool
deriving Repr, DecidableEq, BEq

def capsOk (xs : List Cap) : Bool :=
  xs.all fun item =>
    Frac.wf item.high &&
      decide (0 < item.code) && decide (0 < item.headingOrdinal) &&
      decide (0 < item.index) && decide (0 < item.line)

def bandsOk (xs : List Band) : Bool :=
  xs.all fun item =>
    Frac.wf item.low && Frac.wf item.high && Frac.le item.low item.high &&
      decide (0 < item.code) && decide (0 < item.headingOrdinal) &&
      decide (0 < item.index) && decide (0 < item.line)

def floorsOk (xs : List Floor) : Bool :=
  xs.all fun item =>
    Frac.wf item.low &&
      decide (0 < item.code) && decide (0 < item.headingOrdinal) &&
      decide (0 < item.index) && decide (0 < item.line)

def half : Frac := { num := 1, den := 2 }

def whole (n : Nat) : Frac := { num := n, den := 1 }

/-- ``від A до B`` with both ends inside. -/
def inBand (low high v : Frac) : Bool :=
  Frac.le low v && Frac.le v high

/-- Article 51, part one: the value ``не перевищує 0,5``. -/
def pettyFirst (v : Frac) : Bool :=
  Frac.le v half

/-- Article 51, part two: the value ``становить від 0,5 до двох``. -/
def pettySecond (v : Frac) : Bool :=
  inBand half (whole 2) v

/-- A proposal: part two starts above one half. -/
def pettySecondAmended (v : Frac) : Bool :=
  Frac.lt half v && Frac.le v (whole 2)

/-- Above the high end of article 51. -/
def abovePetty (v : Frac) : Bool :=
  Frac.lt (whole 2) v

/-- Note 2 to article 185: the sum ``від ста до двохсот п'ятдесяти``.
The material standing of the victim is not in this function. -/
def significantSum (v : Frac) : Bool :=
  inBand (whole 100) (whole 250) v

/-- A proposal: the significant sum ends below two hundred fifty. -/
def significantSumAmended (v : Frac) : Bool :=
  Frac.le (whole 100) v && Frac.lt v (whole 250)

/-- Note 3 to article 185: ``в двісті п'ятдесят і більше разів``. -/
def largeSize (v : Frac) : Bool :=
  Frac.le (whole 250) v

/-- Note 4 to article 185: ``в шістсот і більше разів``. -/
def especiallyLargeSize (v : Frac) : Bool :=
  Frac.le (whole 600) v

/-- Article 165-1, first of the two sum parts: ``не перевищує трьохсот``. -/
def unpaidUpTo (v : Frac) : Bool :=
  Frac.le v (whole 300)

/-- Article 165-1, second of the two sum parts: ``більше трьохсот``. -/
def unpaidAbove (v : Frac) : Bool :=
  Frac.lt (whole 300) v

/-- At one half of a minimum both parts of article 51 are true as written. -/
theorem half_is_in_both_petty_parts :
    pettyFirst half = true ∧ pettySecond half = true := by decide

/-- For every value, both parts of article 51 are true exactly at one half. -/
theorem petty_parts_overlap_exactly_at_half (v : Frac) :
    (pettyFirst v && pettySecond v) = true ↔ Frac.same v half := by
  simp [pettyFirst, pettySecond, inBand, Frac.le, Frac.same, half, whole]
  omega

/-- With the proposal, every value falls under exactly one of part one,
part two, and the range above article 51. -/
theorem amended_petty_parts_partition (v : Frac) :
    (pettyFirst v && pettySecondAmended v) = false ∧
      (pettyFirst v && abovePetty v) = false ∧
      (pettySecondAmended v && abovePetty v) = false ∧
      (pettyFirst v || pettySecondAmended v || abovePetty v) = true := by
  simp [pettyFirst, pettySecondAmended, abovePetty, Frac.le, Frac.lt, half, whole]
  omega

/-- The proposal changes part two at one half and nowhere else. -/
theorem amended_petty_second_differs_only_at_half (v : Frac) :
    pettySecond v = true ↔ pettySecondAmended v = true ∨ Frac.same v half := by
  simp [pettySecond, pettySecondAmended, inBand, Frac.le, Frac.lt, Frac.same, half, whole]
  omega

/-- The fines of parts one and two of article 51, fifty to one hundred and
one hundred to three hundred minimums, share one amount only. -/
theorem petty_fine_bands_share_only_one_hundred (x : Frac) :
    (inBand (whole 50) (whole 100) x && inBand (whole 100) (whole 300) x) = true ↔
      Frac.same x (whole 100) := by
  simp [inBand, Frac.le, Frac.same, whole]
  omega

/-- At two hundred fifty minimums the sum is significant and the size is large. -/
theorem two_hundred_fifty_is_significant_and_large :
    significantSum (whole 250) = true ∧ largeSize (whole 250) = true := by decide

/-- For every value, the significant sum and the large size meet exactly at
two hundred fifty. -/
theorem significant_and_large_meet_at_250 (v : Frac) :
    (significantSum v && largeSize v) = true ↔ Frac.same v (whole 250) := by
  simp [significantSum, largeSize, inBand, Frac.le, Frac.same, whole]
  omega

/-- From one hundred minimums up there is no value left without a name. -/
theorem no_gap_from_one_hundred (v : Frac) (h : Frac.le (whole 100) v = true) :
    (significantSum v || largeSize v) = true := by
  simp [significantSum, largeSize, inBand, Frac.le, whole] at h ⊢
  omega

/-- Every especially large size is also a large size. -/
theorem especially_large_is_large (v : Frac) (h : especiallyLargeSize v = true) :
    largeSize v = true := by
  simp [especiallyLargeSize, largeSize, Frac.le, whole] at h ⊢
  omega

/-- With the proposal, the significant sum and the large size never meet,
and still leave no gap from one hundred up. -/
theorem amended_significant_and_large_partition (v : Frac)
    (h : Frac.le (whole 100) v = true) :
    (significantSumAmended v && largeSize v) = false ∧
      (significantSumAmended v || largeSize v) = true := by
  simp [significantSumAmended, largeSize, Frac.le, Frac.lt, whole] at h ⊢
  omega

/-- A control case. The two sum parts of article 165-1 are written so that
every value falls under exactly one of them. -/
theorem unpaid_parts_partition (v : Frac) :
    (unpaidUpTo v && unpaidAbove v) = false ∧ (unpaidUpTo v || unpaidAbove v) = true := by
  simp [unpaidUpTo, unpaidAbove, Frac.le, Frac.lt, whole]
  omega

end TheftThresholds
