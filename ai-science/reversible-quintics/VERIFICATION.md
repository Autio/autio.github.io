# Proof obligations and reproducibility

## Evidence by claim

| Claim | Current evidence | Remaining work |
| --- | --- | --- |
| Quadratic sharp bound, attainment, distribution | Upstream [Solution.lean](https://github.com/agerko1729/hilbert-16-quadratic/blob/01071278ca1967fa0933a0a9ba58d9a193069f71/Solution.lean), theorem `QuadraticODE.Palomar.bound` | Replay against the pinned source in a fresh build |
| Allowed monomials, reversibility, time scaling and divergence | SymPy polynomial identities in 12 free coefficients and two offsets | Lean parity converse and coordinate normalization |
| Axis avoidance | Written proof, §1 of the note | Prove `AxisAvoidance` without hypotheses on the cycles |
| Angle obstruction | Written proof, §2 | Formalize reflection action, degree, Hamiltonian case and flux argument |
| Quadrant correspondence | Written proof, §3 | Prove `BranchTransfer` with the upstream strong isolation definition |
| Sharp bound and attainment in square coordinates | Conditional Lean source `sharp_of_transfer` | Compile, audit, then supply both missing proofs |
| Seven patterns | Geometric proof, §4 and exact enumeration of the two orders | Formalize separation, strict nesting and cuts |
| Explicit example | Enclosures traced to upstream lemmas, exact checks of coordinate margins, signs, powers, and expanded coefficients | Extract all four enclosures into Lean and prove the count for `example16` |

The exact script checks the consequences of the quoted enclosure bounds. It does not derive those bounds or integrate trajectories. The script compares a direct formula with a separate transcription of the upstream tuple. Both transcriptions need human review. The count of circles in the schematic is a consistency check only.

## Lean build

From the repository root, with elan installed and enough disk space for Mathlib and the upstream development, run

```sh
lake update
lake exe cache get
lake build ReversibleQuintics
lake env lean --trust=0 ReversibleQuintics.lean
lake env leanchecker --fresh ReversibleQuintics
```

The dependency is Gerko's commit `01071278ca1967fa0933a0a9ba58d9a193069f71`. Its Lake file pins Mathlib at `56a005855ea17e0b0958f73ec801ae140b0a1679`. Import `Solution` for the upstream proof. `Challenge` is the upstream specification. Retain the first successful manifest and build log with the release.

Check the full theorem type as well as the axiom report. Even if the only reported axioms are `propext`, `Classical.choice` and `Quot.sound`, the current final theorem still takes two arguments. A green build would certify that implication alone. The separate Lean workflow is manual because of the size of the upstream proof. No successful Lean replay is claimed here.

## Review priorities

1. Check that the axis argument excludes all isolated crossing orbits, including a nonhyperbolic one.
2. Check both directions of isolation transfer. A periodic orbit meeting a nearby open set need not stay in one branch. Use a short transversal as in the note. Gerko's `FourCycles/CycleIsolation.lean` handles quadratic fields specifically.
3. Check that cutting away an outer disk keeps every selected inner disk and never creates an isolated crossing orbit.
4. Check the source coordinates and the wall offset against `FourCycles/Shi.lean` and `FourCycles/FourLower.lean`. A swap of coordinates or a rounded power of ten changes the example.

## Data

In `checks/coefficients.json` each record gives exponents of x and y and a signed rational coefficient as a string. Missing monomials have zero coefficient. Use exact rational arithmetic when parsing. The code was tested on Python 3.9.6 with SymPy 1.14.0.
