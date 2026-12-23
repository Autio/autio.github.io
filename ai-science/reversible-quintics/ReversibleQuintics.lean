import Solution
import Transfer

/-!
Gerko's `Solution` supplies the exact quadratic theorem. The transfer
lemmas discharge both analytic hypotheses in square coordinates.
-/
noncomputable section
namespace ReversibleQuintics
open QuadraticODE

def example16 : VF := pull (-1,-20000001) FourCycles.Shi.field.eval

theorem sharp_of_transfer (avoid : AxisAvoidance) (transfer : BranchTransfer) :
    SharpSquareBound :=
  sharp_of_claim Palomar.bound avoid transfer

/-- The sharp result in square coordinates. -/
theorem sharp_square_bound : SharpSquareBound :=
  sharp_from_quadratic Palomar.bound

#print axioms sharp_square_bound
end ReversibleQuintics

#check ReversibleQuintics.sharp_square_bound
