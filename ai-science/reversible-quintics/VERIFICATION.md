# Proof obligations and reproducibility

## Evidence by claim

| Claim | Current evidence | Remaining work |
| --- | --- | --- |
| Quadratic sharp bound, attainment, distribution | Upstream [Solution.lean](https://github.com/agerko1729/hilbert-16-quadratic/blob/01071278ca1967fa0933a0a9ba58d9a193069f71/Solution.lean), theorem `QuadraticODE.Palomar.bound` | Independent review of the upstream statement |
| Allowed monomials, reversibility, time scaling and divergence | Lean exponent correspondence and support. SymPy polynomial identities in 12 free coefficients and two offsets | Lift parity to the polynomial identity and normalize coordinates |
| Axis avoidance | [Lean proof of axisAvoidance](https://github.com/Autio/reversible-quintics/blob/main/Axis.lean) | Extend from the square family to arbitrary reversing lines |
| Angle obstruction | Written proof, §2 | Formalize reflection action, degree, Hamiltonian case and flux argument |
| Quadrant correspondence | [Lean proof of branchTransfer](https://github.com/Autio/reversible-quintics/blob/main/Transfer.lean) with strong isolation | Independent audit of the statement |
| Sharp bound and attainment in square coordinates | [Unconditional theorem sharp_square_bound](https://github.com/Autio/reversible-quintics/blob/main/ReversibleQuintics.lean) and [fresh replay](https://github.com/Autio/reversible-quintics/actions/runs/51319683149) | Independent audit of scope |
| Seven patterns | Written proof in §4 and [Lean proof of the prefix arithmetic](https://github.com/Autio/reversible-quintics/blob/main/FiniteCases.lean) | Formalize separation, strict nesting and the geometry of both cuts |
| Explicit example | [Lean proof of example16_eq and example16_count](https://github.com/Autio/reversible-quintics/blob/main/Witness.lean) including the four enclosures | Independent comparison with the printed field |
| One varying offset | [Lean proof of shi_staircase, shi_intervals and square_spectrum](https://github.com/Autio/reversible-quintics/blob/main/Witness.lean) | The four numerical thresholds are unspecified |

The exact script checks the consequences of the quoted enclosure bounds. It does not derive those bounds or integrate trajectories. The script compares a direct formula with a separate transcription of the upstream tuple. Both transcriptions need human review. The count of circles in the schematic is a consistency check only.

## Four levels of Lean verification

### 1. Exponents and pattern arithmetic

From the repository root with elan installed, run

```sh
lean --trust=0 -DwarningAsError=true FiniteCases.lean
```

[Lean 4.35.0 checked all seven results](https://github.com/Autio/reversible-quintics/actions/runs/51312299162/job/158514340468). The axiom reports list only `propext`, `Classical.choice` and `Quot.sound` or no axioms at all. The input to `seven_patterns` consists of inequalities on two sorted nest sizes, plus the 3 + 1 equality rule. The input to `sweep_iff` describes prefixes of BAAA and AAAB. Both the restrictions and the existence of these geometric cuts require separate proofs for actual periodic orbits.

### 2. Analytic transfer and exact count

```sh
lake update
lake exe cache get
lake build +Transfer
lake env lean --trust=0 Transfer.lean
```

[The analytic verification run](https://github.com/Autio/reversible-quintics/actions/runs/51319125130) checks both analytic lemmas and the count. The axiom reports for the following declarations contain only `propext`, `Classical.choice` and `Quot.sound`. In the namespace `ReversibleQuintics` the relevant types are

```lean
axisAvoidance : AxisAvoidance
branchTransfer : BranchTransfer
exact_count (a : Point) (v : VF) (hv : quadratic v) :
  (cycles (pull a v)).encard = 4 * (visible a v).encard
sharp_from_quadratic (bound : QuadraticODE.Claim) : SharpSquareBound
```

[SquareReduction.lean](https://github.com/Autio/reversible-quintics/blob/main/SquareReduction.lean) defines the propositions and proves the abstract counting step. [Transfer.lean](https://github.com/Autio/reversible-quintics/blob/main/Transfer.lean) supplies the two analytic arguments. The count theorem uses no numerical upper bound. The sharpness theorem uses the quadratic bound and attainment in `QuadraticODE.Claim`.

For the delicate direction, a competing closed curve can leave the chosen quadrant. Its preimage under the continuous signed square root is closed. Inside the open box this set locally follows the quadratic flow by uniqueness and a change of time. The [local isolation lemma](https://github.com/Autio/reversible-quintics/blob/main/LocalIsolation.lean) forces it to meet the original quadratic cycle. Lifting the common point and applying uniqueness upstairs identifies the competing curve with the given one. This argument uses Gerko’s return sections and strict return monotonicity.

### 3. Full upstream proof and wrapper

With enough disk space for Mathlib and the upstream development, run

```sh
lake update
lake exe cache get
lake build ReversibleQuintics
lake env lean --trust=0 ReversibleQuintics.lean
lake env leanchecker --fresh ReversibleQuintics
```

The dependency is Gerko's commit `01071278ca1967fa0933a0a9ba58d9a193069f71`. Its Lake file pins Mathlib at `56a005855ea17e0b0958f73ec801ae140b0a1679`. The wrapper imports `Solution` for the upstream proof. The smaller build imports `FourCycles.Statement` for the definitions.

[The full run on 23 December 2026](https://github.com/Autio/reversible-quintics/actions/runs/51319683149) built the pinned proof, checked the wrapper with `--trust=0` and passed `leanchecker --fresh`. The wrapper supplies `Palomar.bound` to `sharp_from_quadratic`, producing

```lean
ReversibleQuintics.sharp_square_bound : ReversibleQuintics.SharpSquareBound
```

The [recorded axiom report](checks/lean.txt) lists only `propext`, `Classical.choice` and `Quot.sound`. The result includes existence of a field attaining sixteen. The angle obstruction and geometric realization of all seven patterns remain separate questions for formal verification.

### 4. A rational example and a one-parameter family

After the build in step 3 run

```sh
lake env lean --trust=0 Witness.lean
```

[The witness check](https://github.com/Autio/reversible-quintics/actions/runs/51334989410) imports the full theorem and checks the new file with the kernel. See the [selected output](checks/witness.txt) and [attribution](THIRD_PARTY.md).

| Theorem | Scope |
| --- | --- |
| `example16_eq` | The formula in the note, including the sign and exponent of the perturbation |
| `shi_decomposition` | Three small cycles and one separated by the polygon bound, with no others |
| `example16_count` | Sixteen isolated cycles for the exact field on page 4 |
| `left_injective` | Distinct minima of the first coordinate on the four cycles |
| `shi_staircase` | A set of four real thresholds. For every real cut, the count is four times the number of thresholds strictly above it |
| `shi_four_interval` | Four cycles on the entire closed interval from 1/100 through 2/100 |
| `shi_intervals` | Every total persists on a closed interval with distinct rational endpoints |
| `square_spectrum` | Every count in the square family occurs at some rational offset of the same field |

The rational intervals are existential except for explicit special cases. The result gives no claim about robustness to arbitrary changes of coefficients.

## Review priorities

1. Check that the axis argument excludes all isolated crossing orbits, including a nonhyperbolic one.
2. Check both directions of isolation transfer. A periodic orbit meeting a nearby open set need not stay in one branch. Use a short transversal as in the note. Gerko's `FourCycles/CycleIsolation.lean` handles quadratic fields specifically.
3. Check that cutting away an outer disk keeps every selected inner disk and never creates an isolated crossing orbit.
4. Check the source coordinates and the wall offset against `FourCycles/Shi.lean` and `FourCycles/FourLower.lean`. A swap of coordinates or a rounded power of ten changes the example.

## Data

In `checks/coefficients.json` each record gives exponents of x and y and a signed rational coefficient as a string. Missing monomials have zero coefficient. Use exact rational arithmetic when parsing. The code was tested on Python 3.9.6 with SymPy 1.14.0.
