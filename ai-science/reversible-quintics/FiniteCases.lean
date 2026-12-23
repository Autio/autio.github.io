import Std

/-!
Two independently checkable steps in the reversible quintic argument.
Run with `lean --trust=0 FiniteCases.lean`. No Mathlib, ODE library or
numerical computation is needed here. See NOTE.md §§3–4 for the geometry.
-/

namespace ReversibleQuintics.FiniteCases

/-- For the first component, the two reflection signs require x-even
and y-odd monomials. Swap the exponents for the second component. -/
def allowed (d i j : Nat) : Prop :=
  i + j ≤ 2 * d + 1 ∧ i % 2 = 0 ∧ j % 2 = 1

/-- The transformation y P(x²,y²) is exact on exponents for every d.
The quintic case takes d = 2. -/
theorem exponent_iff (d i j : Nat) :
    allowed d i j ↔ ∃ a b : Nat, a + b ≤ d ∧ i = 2 * a ∧ j = 2 * b + 1 := by
  unfold allowed
  constructor
  · intro h
    exact ⟨i / 2, j / 2, by omega⟩
  · rintro ⟨a, b, h⟩
    omega

theorem exponent_unique (a b c d : Nat)
    (hx : 2 * a = 2 * c) (hy : 2 * b + 1 = 2 * d + 1) :
    a = c ∧ b = d := by omega

theorem quintic_support (i j : Nat) :
    allowed 2 i j ↔
      (i,j) ∈ [(0,1), (0,3), (0,5), (2,1), (2,3), (4,1)] := by
  simp [allowed] <;> omega

/-- Arithmetic restrictions on the two nest sizes, larger first. The
geometric assertion that each quadrant obeys these is a separate step. -/
def admissible (a b : Nat) : Prop :=
  b ≤ a ∧ a ≤ 3 ∧ a + b ≤ 4 ∧ (a + b = 4 → a = 3 ∧ b = 1)

def patterns : List (Nat × Nat) :=
  [(0,0), (1,0), (2,0), (1,1), (3,0), (2,1), (3,1)]

theorem seven_patterns (a b : Nat) :
    admissible a b ↔ (a,b) ∈ patterns := by
  simp [admissible, patterns] <;> omega

theorem seven_distinct : patterns.Nodup ∧ patterns.length = 7 := by decide

/-- A prefix of length n (0 to 4) of BAAA or AAAB selects k disks
from the triple nest and n-k from the singleton. Sort by size. -/
def sweep (singletonFirst : Bool) (n : Nat) : Nat × Nat :=
  let k := if singletonFirst then n - 1 else min n 3
  (max k (n-k), min k (n-k))

/-- The two sweep orders together give exactly the admissible patterns.
The prefix length is forced by the sum of the two nest sizes. -/
theorem sweep_iff (a b : Nat) :
    admissible a b ↔ a+b ≤ 4 ∧
      (sweep true (a+b) = (a,b) ∨ sweep false (a+b) = (a,b)) := by
  simp [admissible, sweep] <;> omega

theorem four_quadrant_totals (n : Nat) :
    (∃ a b : Nat, admissible a b ∧ n = 4 * (a+b)) ↔
      n ∈ [0, 4, 8, 12, 16] := by
  constructor
  · rintro ⟨a, b, hab, hn⟩
    unfold admissible at hab
    simp <;> omega
  · intro hn
    simp at hn
    refine ⟨min (n / 4) 3, n / 4 - 3, ?_⟩
    unfold admissible
    omega

#print axioms exponent_iff
#print axioms exponent_unique
#print axioms quintic_support
#print axioms seven_patterns
#print axioms seven_distinct
#print axioms sweep_iff
#print axioms four_quadrant_totals

end ReversibleQuintics.FiniteCases
