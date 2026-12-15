def acceptsAge (ageMs : Int) : Bool := decide (-2000 ≤ ageMs ∧ ageMs < 8000)
def acceptsGap (gapMs : Nat) : Bool := decide (gapMs < 8000)
theorem age_iff (age : Int) : acceptsAge age = true ↔ (-2000 ≤ age ∧ age < 8000) := by simp [acceptsAge]
theorem strictGap (gap : Nat) (h : 8000 ≤ gap) : acceptsGap gap = false := by simp [acceptsGap, Nat.not_lt_of_ge h]
example : acceptsAge (-2000) = true ∧ acceptsAge 8000 = false ∧ acceptsGap 8000 = false := by decide
