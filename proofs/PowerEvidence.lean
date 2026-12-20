/-! A model of the strict loop in `PowerEvidence.read` (`scripts/power_observer.py`). Once measurement begins, each
new row is checked against the one before it, in order: a gap of 8 s or more is a gap, then the screen must be
asleep, then the wake lock must be held. Times are boot-clock milliseconds; `read` has already refused rows whose
times don't increase. -/

namespace PowerEvidence

structure Row where
  time : Nat
  asleep : Bool
  held : Bool

inductive Verdict where | ok | gap | awake | unlocked
  deriving DecidableEq, Repr

/-- What one row says, given the time of the row before it. -/
def rowVerdict (prev : Nat) (r : Row) : Verdict :=
  if 8000 ≤ r.time - prev then .gap else if !r.asleep then .awake else if !r.held then .unlocked else .ok

/-- The strict loop: the first row that fails decides, else every row passed. -/
def strictCheck (prev : Nat) : List Row → Verdict
  | [] => .ok
  | r :: rs => if rowVerdict prev r = .ok then strictCheck r.time rs else rowVerdict prev r

/-- The time of the last row, or `prev` when there are none. -/
def lastTime (prev : Nat) : List Row → Nat
  | [] => prev
  | r :: rs => lastTime r.time rs

/-- Every row with the time of the row before it. -/
def withPrevious (prev : Nat) : List Row → List (Nat × Row)
  | [] => []
  | r :: rs => (prev, r) :: withPrevious r.time rs

/-- The loop accepts exactly when every row, against the row before it, is within 8 s, asleep and holding the lock. -/
theorem strictCheck_ok_iff (prev : Nat) (rs : List Row) :
    strictCheck prev rs = .ok ↔
      ∀ p ∈ withPrevious prev rs, p.2.time - p.1 < 8000 ∧ p.2.asleep = true ∧ p.2.held = true := by
  induction rs generalizing prev with
  | nil => simp [strictCheck, withPrevious]
  | cons r rs ih =>
    simp only [strictCheck, withPrevious, List.mem_cons, forall_eq_or_imp]
    by_cases h : rowVerdict prev r = .ok
    · simp only [h, ↓reduceIte]; rw [ih]
      have : r.time - prev < 8000 ∧ r.asleep = true ∧ r.held = true := by
        unfold rowVerdict at h; split at h <;> (try split at h) <;> (try split at h) <;> simp_all <;> omega
      simp [this]
    · simp only [h, ↓reduceIte]
      have : ¬ (r.time - prev < 8000 ∧ r.asleep = true ∧ r.held = true) := by
        intro ⟨g, a, l⟩; apply h; simp [rowVerdict, a, l]; omega
      simp only [false_iff]; exact fun ⟨hr, _⟩ => this hr

/-- Checking rows in two batches gives the same verdict as checking them at once, so how often the observer reads
the trace never changes the outcome. -/
theorem strictCheck_append (prev : Nat) (xs ys : List Row) :
    strictCheck prev (xs ++ ys) =
      if strictCheck prev xs = .ok then strictCheck (lastTime prev xs) ys else strictCheck prev xs := by
  induction xs generalizing prev with
  | nil => simp [strictCheck, lastTime]
  | cons x xs ih =>
    simp only [List.cons_append, strictCheck]
    by_cases h : rowVerdict prev x = .ok
    · simp only [h, ↓reduceIte, ih, lastTime]
    · simp [h]

/-- A failing row stops the loop with that row's own reason. -/
theorem strictCheck_first_failure (prev : Nat) (good : List Row) (bad : Row) (rest : List Row)
    (hgood : strictCheck prev good = .ok) (hbad : rowVerdict (lastTime prev good) bad ≠ .ok) :
    strictCheck prev (good ++ bad :: rest) = rowVerdict (lastTime prev good) bad := by
  rw [strictCheck_append]; simp [hgood, strictCheck, hbad]

end PowerEvidence

open PowerEvidence in
/-- One case per input line: the starting time, then rows as `time:asleep:held` with 0 or 1 flags. -/
def main : IO Unit := do
  for line in (← (← IO.getStdin).readToEnd).splitOn "\n" do
    match line.splitOn " " with
    | prev :: rows =>
      let parsed := rows.filterMap fun token =>
        match token.splitOn ":" with
        | [t, a, h] => t.toNat?.map fun t => (⟨t, a == "1", h == "1"⟩ : Row)
        | _ => none
      if let some p := prev.toNat? then
        IO.println (repr (strictCheck p parsed))
    | [] => pure ()
