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

/-- A band of a prison term in years: ``на строк від A до B років``. -/
structure TermBand where
  act : Act
  code : Nat
  headingOrdinal : Nat
  part : Nat
  index : Nat
  line : Nat
  low : Frac
  high : Frac
  excluded : Bool
deriving Repr, DecidableEq, BEq

def termBandsOk (xs : List TermBand) : Bool :=
  xs.all fun item =>
    Frac.wf item.low && Frac.wf item.high && Frac.le item.low item.high &&
      decide (0 < item.code) && decide (0 < item.headingOrdinal) &&
      decide (0 < item.index) && decide (0 < item.line)

/-- One end of a value condition. `closed n` includes `n`: ``не перевищує n``
as a high end, ``n і більше`` as a low end, and both ends of ``від a до b``.
`strict n` leaves `n` out: ``перевищує n``, ``більше n``. -/
inductive End
  | none
  | closed (n : Frac)
  | strict (n : Frac)
deriving Repr, DecidableEq, BEq, Inhabited

/-- The value is on the allowed side of a high end. -/
def End.below : End → Frac → Bool
  | End.none, _ => true
  | End.closed n, v => Frac.le v n
  | End.strict n, v => Frac.lt v n

/-- The value is on the allowed side of a low end. -/
def End.above : End → Frac → Bool
  | End.none, _ => true
  | End.closed n, v => Frac.le n v
  | End.strict n, v => Frac.lt n v

def End.wf : End → Bool
  | End.none => true
  | End.closed n => Frac.wf n
  | End.strict n => Frac.wf n

/-- The two measures of value in the codes. One is never converted into the other. -/
inductive MoneyUnit
  | taxFreeMinimum
  | subsistenceMinimum
deriving Repr, DecidableEq, BEq, Inhabited

/-- One mention of a value counted in minimums, anywhere in the two codes. -/
structure Condition where
  act : Act
  unit : MoneyUnit
  code : Nat
  headingOrdinal : Nat
  part : Nat
  index : Nat
  line : Nat
  low : End
  high : End
  excluded : Bool
deriving Repr, DecidableEq, BEq

def Condition.holds (c : Condition) (v : Frac) : Bool :=
  c.low.above v && c.high.below v

def conditionsOk (xs : List Condition) : Bool :=
  xs.all fun item =>
    item.low.wf && item.high.wf &&
      (item.low != End.none || item.high != End.none) &&
      decide (0 < item.code) && decide (0 < item.headingOrdinal) &&
      decide (0 < item.index) && decide (0 < item.line)

def sameArticle (a b : Condition) : Bool :=
  (a.act == b.act) && (a.unit == b.unit) &&
    decide (a.code = b.code) && decide (a.headingOrdinal = b.headingOrdinal)

/-- The closed high end of `a` is the closed low end of `b`. -/
def closedMeet (a b : Condition) : Bool :=
  match a.high, b.low with
  | End.closed x, End.closed y => Frac.eq x y
  | _, _ => false

/-- The closed high end of `a` is the strict low end of `b`. -/
def cleanCut (a b : Condition) : Bool :=
  match a.high, b.low with
  | End.closed x, End.strict y => Frac.eq x y
  | _, _ => false

def pairsWhere (test : Condition → Condition → Bool) (xs : List Condition) :
    List (Act × Nat × Nat) :=
  xs.flatMap fun a =>
    (xs.filter fun b => sameArticle a b && test a b).map fun b => (a.act, a.line, b.line)

/-- Every pair of conditions of one article whose closed ends meet. -/
def closedMeetings (xs : List Condition) : List (Act × Nat × Nat) :=
  pairsWhere closedMeet xs

/-- Every pair of conditions of one article cut cleanly at one number. -/
def cleanCuts (xs : List Condition) : List (Act × Nat × Nat) :=
  pairsWhere cleanCut xs

/-- The number written at an end. -/
def End.value : End → Option Frac
  | End.none => Option.none
  | End.closed n => Option.some n
  | End.strict n => Option.some n

/-- The strict high end of `a` is the strict low end of `b`: the number itself
falls under neither. -/
def openMeet (a b : Condition) : Bool :=
  match a.high, b.low with
  | End.strict x, End.strict y => Frac.eq x y
  | _, _ => false

/-- Every pair of conditions of one article that leaves out the number between them. -/
def openMeetings (xs : List Condition) : List (Act × Nat × Nat) :=
  pairsWhere openMeet xs

/-- A low end that lies below `y`. -/
def End.startsBelow : End → Frac → Bool
  | End.none, _ => true
  | End.closed n, y => Frac.lt n y
  | End.strict n, y => Frac.lt n y

/-- A high end that lies above `x`. -/
def End.endsAbove : End → Frac → Bool
  | End.none, _ => true
  | End.closed n, x => Frac.lt x n
  | End.strict n, x => Frac.lt x n

/-- The low end of `c` is below `y` and its high end is above `x`. Only then can
a value strictly between `x` and `y` satisfy `c`. -/
def Condition.reaches (c : Condition) (x y : Frac) : Bool :=
  c.low.startsBelow y && c.high.endsAbove x

/-- The high end of `a` is below the low end of `b`, and no condition of the
article reaches between the two numbers. -/
def holeBetween (xs : List Condition) (a b : Condition) : Bool :=
  match a.high.value, b.low.value with
  | some x, some y =>
      Frac.lt x y && xs.all fun c => !(sameArticle a c && c.reaches x y)
  | _, _ => false

/-- Every pair of conditions of one article with a hole between them. It is a
candidate only: whether a value in the hole should fall under the article is
decided outside this kernel. -/
def holes (xs : List Condition) : List (Act × Nat × Nat) :=
  pairsWhere (holeBetween xs) xs

/-- How the high end of a lower condition stands to the low end of a higher one. -/
inductive Junction
  | noUpperEnd
  | hole
  | closedMeet
  | cleanCut
  | openMeet
  | overlap
deriving Repr, DecidableEq, BEq, Inhabited

/-- `noUpperEnd`: the first condition has no high end, or the second no low end.
`hole`: the high end is below the low end. `overlap`: it is above it. At one
number the kinds of the two ends decide. -/
def junction (a b : Condition) : Junction :=
  match a.high.value, b.low.value with
  | some x, some y =>
      if Frac.lt x y then Junction.hole
      else if Frac.lt y x then Junction.overlap
      else if closedMeet a b then Junction.closedMeet
      else if openMeet a b then Junction.openMeet
      else Junction.cleanCut
  | _, _ => Junction.noUpperEnd

/-- Two conditions of the two codes on one subject and one measure, matched by
hand. The first is in the Code of Administrative Offences, the second in the
Criminal Code. Each is named by its line and its index in its article. -/
structure CrossPair where
  lowerLine : Nat
  lowerIndex : Nat
  upperLine : Nat
  upperIndex : Nat
deriving Repr, DecidableEq, BEq

def conditionAt (xs : List Condition) (act : Act) (line index : Nat) : Option Condition :=
  xs.find? fun c => (c.act == act) && decide (c.line = line) && decide (c.index = index)

/-- The junction of every matched pair. `none` marks a pair that is not stored,
or whose two conditions count in different units. -/
def crossJunctions (xs : List Condition) (pairs : List CrossPair) : List (Option Junction) :=
  pairs.map fun p =>
    match conditionAt xs Act.administrativeOffenses p.lowerLine p.lowerIndex,
        conditionAt xs Act.criminal p.upperLine p.upperIndex with
    | some a, some b => if a.unit == b.unit then some (junction a b) else none
    | _, _ => none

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

/-- Article 289, part two: a vehicle whose value ``становить від ста до двохсот п'ятдесяти``. -/
def vehicleSecond (v : Frac) : Bool :=
  inBand (whole 100) (whole 250) v

/-- Article 289, part three: a vehicle whose value is ``у двісті п'ятдесят і більше разів``
the minimum. -/
def vehicleThird (v : Frac) : Bool :=
  Frac.le (whole 250) v

/-- Article 212-10 of the Code of Administrative Offences: the value ``не перевищує 0,06``. -/
def giftUpTo (v : Frac) : Bool :=
  Frac.le v { num := 3, den := 50 }

/-- The note to article 160 of the Criminal Code: the value ``перевищує 0,06``. -/
def giftAbove (v : Frac) : Bool :=
  Frac.lt { num := 3, den := 50 } v

/-- Article 172-6 of the Code of Administrative Offences: the declared data differ
``на суму від 150 до 750`` subsistence minimums. -/
def declarationAdministrative (v : Frac) : Bool :=
  inBand (whole 150) (whole 750) v

/-- Article 366-2 of the Criminal Code, part one: ``на суму від 750 до 2500``. -/
def declarationCriminalFirst (v : Frac) : Bool :=
  inBand (whole 750) (whole 2500) v

/-- A proposal: part one of article 366-2 starts above 750. -/
def declarationCriminalFirstAmended (v : Frac) : Bool :=
  Frac.lt (whole 750) v && Frac.le v (whole 2500)

/-- Article 366-2 of the Criminal Code, part two: ``на суму понад 2500``. -/
def declarationCriminalSecond (v : Frac) : Bool :=
  Frac.lt (whole 2500) v

/-- Article 172-9-1 of the Code of Administrative Offences: the gain ``не перевищує двадцяти``
subsistence minimums. -/
def betUpTo (v : Frac) : Bool :=
  Frac.le v (whole 20)

/-- Article 369-3 of the Criminal Code, part three: the gain ``перевищує двадцять``. -/
def betAbove (v : Frac) : Bool :=
  Frac.lt (whole 20) v

/-- Article 165-1, first of the two sum parts: ``не перевищує трьохсот``. -/
def unpaidUpTo (v : Frac) : Bool :=
  Frac.le v (whole 300)

/-- Article 165-1, second of the two sum parts: ``більше трьохсот``. -/
def unpaidAbove (v : Frac) : Bool :=
  Frac.lt (whole 300) v

/-- Article 184-1 of the Code of Administrative Offences: the damage to the state
``не перевищує п'яти``. -/
def statePropertyUpTo (v : Frac) : Bool :=
  Frac.le v (whole 5)

/-- Note 3 to article 364 of the Criminal Code: substantial damage is damage that
``в сто і більше разів`` exceeds the minimum. -/
def substantialDamage (v : Frac) : Bool :=
  Frac.le (whole 100) v

/-- The note to article 212-1 of the Criminal Code: a significant sum of unpaid
contribution is ``в тисячу і більше разів`` the minimum. -/
def evasionSignificant (v : Frac) : Bool :=
  Frac.le (whole 1000) v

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

/-- For every number and every value: a closed high end and a closed low end
at the same number are both satisfied exactly at that number. -/
theorem closed_ends_meet_exactly_there (n v : Frac) :
    ((End.closed n).below v && (End.closed n).above v) = true ↔ Frac.same v n := by
  simp only [End.below, End.above, Frac.le, Frac.same, Bool.and_eq_true, decide_eq_true_iff]
  constructor
  · intro h
    exact Nat.le_antisymm h.1 h.2
  · intro h
    exact ⟨Nat.le_of_eq h, Nat.le_of_eq h.symm⟩

private theorem lt_of_lt_of_le_cross (a b c d e f : Nat) (hf : 0 < f)
    (h1 : a * d < c * b) (h2 : c * f ≤ e * d) : a * f < e * b := by
  have p := Nat.mul_lt_mul_of_pos_right h1 hf
  have q := Nat.mul_le_mul_right b h2
  have r : a * f * d < e * b * d := by grind
  exact Nat.lt_of_mul_lt_mul_right r

private theorem lt_of_le_of_lt_cross (a b c d e f : Nat) (hb : 0 < b)
    (h1 : a * d ≤ c * b) (h2 : c * f < e * d) : a * f < e * b := by
  have p := Nat.mul_le_mul_right f h1
  have q := Nat.mul_lt_mul_of_pos_right h2 hb
  have r : a * f * d < e * b * d := by grind
  exact Nat.lt_of_mul_lt_mul_right r

private theorem low_end_fails (e : End) (y v : Frac) (hw : e.wf = true)
    (h : e.startsBelow y = false) (hy : Frac.lt v y = true) : e.above v = false := by
  cases e with
  | none => simp [End.startsBelow] at h
  | closed n =>
    simp [End.startsBelow, End.above, End.wf, Frac.wf, Frac.lt, Frac.le] at *
    exact lt_of_lt_of_le_cross _ _ _ _ _ _ hw.1.2 hy h
  | strict n =>
    simp [End.startsBelow, End.above, End.wf, Frac.wf, Frac.lt] at *
    exact Nat.le_of_lt (lt_of_lt_of_le_cross _ _ _ _ _ _ hw.1.2 hy h)

private theorem high_end_fails (e : End) (x v : Frac) (hw : e.wf = true)
    (h : e.endsAbove x = false) (hx : Frac.lt x v = true) : e.below v = false := by
  cases e with
  | none => simp [End.endsAbove] at h
  | closed n =>
    simp [End.endsAbove, End.below, End.wf, Frac.wf, Frac.lt, Frac.le] at *
    exact lt_of_le_of_lt_cross _ _ _ _ _ _ hw.1.2 h hx
  | strict n =>
    simp [End.endsAbove, End.below, End.wf, Frac.wf, Frac.lt] at *
    exact Nat.le_of_lt (lt_of_le_of_lt_cross _ _ _ _ _ _ hw.1.2 h hx)

/-- For every condition and every value: where a condition does not reach
between two numbers, no value strictly between them satisfies it. This is what
an entry of `holes` means. -/
theorem nothing_holds_in_a_hole (c : Condition) (x y v : Frac)
    (hl : c.low.wf = true) (hh : c.high.wf = true)
    (h : c.reaches x y = false) (hx : Frac.lt x v = true) (hy : Frac.lt v y = true) :
    c.holds v = false := by
  simp only [Condition.reaches, Bool.and_eq_false_iff] at h
  simp only [Condition.holds, Bool.and_eq_false_iff]
  cases h with
  | inl h => exact Or.inl (low_end_fails _ _ _ hl h hy)
  | inr h => exact Or.inr (high_end_fails _ _ _ hh h hx)

/-- A strict high end and a strict low end at the same number: the number
itself satisfies neither. -/
theorem strict_ends_leave_the_number_out (n v : Frac) (h : Frac.same v n) :
    ((End.strict n).below v || (End.strict n).above v) = false := by
  simp only [End.below, End.above, Frac.lt, Frac.same] at *
  simp [h]

/-- The hole test is not empty: a cap at two and a floor at five leave a hole. -/
example :
    holes
      [{ act := Act.criminal, unit := MoneyUnit.taxFreeMinimum, code := 10000,
         headingOrdinal := 1, part := 1, index := 1, line := 1, low := End.none,
         high := End.closed (whole 2), excluded := false },
       { act := Act.criminal, unit := MoneyUnit.taxFreeMinimum, code := 10000,
         headingOrdinal := 1, part := 2, index := 2, line := 2,
         low := End.closed (whole 5), high := End.none, excluded := false }] =
      [(Act.criminal, 1, 2)] := by decide

/-- A third condition from three to four does not close the hole from two to
five; one from two to five does. -/
example :
    holes
      [{ act := Act.criminal, unit := MoneyUnit.taxFreeMinimum, code := 10000,
         headingOrdinal := 1, part := 1, index := 1, line := 1, low := End.none,
         high := End.closed (whole 2), excluded := false },
       { act := Act.criminal, unit := MoneyUnit.taxFreeMinimum, code := 10000,
         headingOrdinal := 1, part := 2, index := 2, line := 2,
         low := End.closed (whole 2), high := End.closed (whole 5), excluded := false },
       { act := Act.criminal, unit := MoneyUnit.taxFreeMinimum, code := 10000,
         headingOrdinal := 1, part := 3, index := 3, line := 3,
         low := End.strict (whole 5), high := End.none, excluded := false }] = [] := by decide

/-- For every number and every value: a closed high end and a strict low end
at the same number are never both satisfied, and one of them always is. -/
theorem closed_and_open_ends_cut_cleanly (n v : Frac) :
    ((End.closed n).below v && (End.strict n).above v) = false ∧
      ((End.closed n).below v || (End.strict n).above v) = true := by
  simp only [End.below, End.above, Frac.le, Frac.lt]
  by_cases h : v.num * n.den ≤ n.num * v.den
  · have h2 : ¬ n.num * v.den < v.num * n.den := Nat.not_lt.mpr h
    simp [h, h2]
  · have h2 : n.num * v.den < v.num * n.den := Nat.lt_of_not_le h
    simp [h, h2]

/-- At two hundred fifty minimums a vehicle falls under parts two and three of article 289. -/
theorem two_hundred_fifty_is_in_both_vehicle_parts :
    vehicleSecond (whole 250) = true ∧ vehicleThird (whole 250) = true := by decide

/-- For every value, parts two and three of article 289 meet exactly at two hundred fifty. -/
theorem vehicle_parts_meet_at_250 (v : Frac) :
    (vehicleSecond v && vehicleThird v) = true ↔ Frac.same v (whole 250) := by
  simp [vehicleSecond, vehicleThird, inBand, Frac.le, Frac.same, whole]
  omega

/-- The prison terms of parts two and three of article 289, five to eight and
eight to twelve years, share one length only. -/
theorem vehicle_term_bands_share_only_eight (x : Frac) :
    (inBand (whole 5) (whole 8) x && inBand (whole 8) (whole 12) x) = true ↔
      Frac.same x (whole 8) := by
  simp [inBand, Frac.le, Frac.same, whole]
  omega

/-- A control case across the two codes. Every value of an election gift falls
under exactly one of article 212-10 of the Code of Administrative Offences and
the note to article 160 of the Criminal Code. -/
theorem gift_parts_cut_cleanly (v : Frac) :
    (giftUpTo v && giftAbove v) = false ∧ (giftUpTo v || giftAbove v) = true := by
  simp [giftUpTo, giftAbove, Frac.le, Frac.lt]
  omega

/-- For every damage: article 184-1 of the Code of Administrative Offences and
the substantial damage of article 364 of the Criminal Code are never both true,
and neither is true exactly above five and below one hundred minimums. -/
theorem state_property_hole (v : Frac) (hd : 0 < v.den) :
    (statePropertyUpTo v && substantialDamage v) = false ∧
      ((statePropertyUpTo v || substantialDamage v) = false ↔
        Frac.lt (whole 5) v = true ∧ Frac.lt v (whole 100) = true) := by
  simp [statePropertyUpTo, substantialDamage, Frac.le, Frac.lt, whole]
  omega

/-- Six minimums of damage fall under neither of the two. -/
theorem six_is_in_the_state_property_hole :
    statePropertyUpTo (whole 6) = false ∧ substantialDamage (whole 6) = false := by decide

/-- For every sum: where the Criminal Code calls an unpaid contribution
significant, the second sum part of article 165-1 of the Code of
Administrative Offences is true as well. The sum does not tell the two apart. -/
theorem evasion_sum_is_also_unpaid_sum (v : Frac) (hd : 0 < v.den)
    (h : evasionSignificant v = true) : unpaidAbove v = true := by
  simp [evasionSignificant, unpaidAbove, Frac.le, Frac.lt, whole] at h ⊢
  omega

/-- At 750 subsistence minimums the difference falls under the administrative
article and under part one of the criminal article. -/
theorem seven_hundred_fifty_is_administrative_and_criminal :
    declarationAdministrative (whole 750) = true ∧
      declarationCriminalFirst (whole 750) = true := by decide

/-- For every difference, article 172-6 of the Code of Administrative Offences and
part one of article 366-2 of the Criminal Code are both true exactly at 750. -/
theorem declaration_codes_meet_at_750 (v : Frac) :
    (declarationAdministrative v && declarationCriminalFirst v) = true ↔
      Frac.same v (whole 750) := by
  simp [declarationAdministrative, declarationCriminalFirst, inBand, Frac.le, Frac.same, whole]
  omega

/-- Inside article 366-2 the two parts are cut cleanly at 2500. -/
theorem declaration_criminal_parts_cut_cleanly (v : Frac) :
    (declarationCriminalFirst v && declarationCriminalSecond v) = false := by
  simp [declarationCriminalFirst, declarationCriminalSecond, inBand, Frac.le, Frac.lt, whole]

/-- With the proposal, every difference from 150 up falls under exactly one of
the administrative article, part one, and part two of the criminal article. -/
theorem amended_declaration_partition (v : Frac) (h : Frac.le (whole 150) v = true) :
    (declarationAdministrative v && declarationCriminalFirstAmended v) = false ∧
      (declarationAdministrative v && declarationCriminalSecond v) = false ∧
      (declarationCriminalFirstAmended v && declarationCriminalSecond v) = false ∧
      (declarationAdministrative v || declarationCriminalFirstAmended v ||
        declarationCriminalSecond v) = true := by
  simp [declarationAdministrative, declarationCriminalFirstAmended, declarationCriminalSecond,
    inBand, Frac.le, Frac.lt, whole] at h ⊢
  omega

/-- A control case across the two codes. Every gain from a bet falls under exactly
one of article 172-9-1 of the Code of Administrative Offences and part three of
article 369-3 of the Criminal Code. -/
theorem bet_parts_cut_cleanly (v : Frac) :
    (betUpTo v && betAbove v) = false ∧ (betUpTo v || betAbove v) = true := by
  simp [betUpTo, betAbove, Frac.le, Frac.lt, whole]
  omega

end TheftThresholds
