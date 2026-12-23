# Sixteen limit cycles in reversible quintics

**Research draft · v0.2 · 23 December 2026**

**Sixteen is the sharp maximum for the square family below.** [Lean verified the full proof](https://github.com/Autio/reversible-quintics/actions/runs/51319683149), showing both that some field attains sixteen and that no field in this family can exceed it. Each qualifying quadratic cycle gives one copy per quadrant, and these copies account for every limit cycle. The broader classification remains a research draft.

**One parameter gives every possible total.** In [the rational example](https://github.com/Autio/reversible-quintics/blob/main/Witness.lean), keep all coefficients of the underlying quadratic field fixed and change only the offset in $u=x^2+c$. The number of limit cycles drops by four at each of four distinct thresholds as $c$ increases. Every total persists on an interval with distinct rational endpoints. [Move the cut](https://autio.github.io/ai-science/reversible-quintics/#cut) · [Read the argument](NOTE.md#one-parameter-gives-every-total) · [Check the proof](https://github.com/Autio/reversible-quintics/actions/runs/51334989410)

| First offset | Isolated cycles |
| --- | ---: |
| $c=-1$ | 16 |
| $1/100\le c\le 2/100$ | 4 |
| All real offsets together | 0, 4, 8, 12, 16 |

The proof establishes the existence of the four thresholds without computing their precise values. The interactive diagram shows the order of the transitions.

[![Exact polynomial and pattern checks](https://github.com/Autio/reversible-quintics/actions/workflows/checks.yml/badge.svg?branch=main)](https://github.com/Autio/reversible-quintics/actions/workflows/checks.yml) [![Conditional reduction](https://github.com/Autio/reversible-quintics/actions/workflows/reduction.yml/badge.svg?branch=main)](https://github.com/Autio/reversible-quintics/actions/workflows/reduction.yml)

[Interactive atlas](https://autio.github.io/ai-science/reversible-quintics/) · [Five-page paper](paper.pdf) · [Proof and sources](NOTE.md) · [Lean arithmetic](https://github.com/Autio/reversible-quintics/blob/main/FiniteCases.lean) · [Square reduction](https://github.com/Autio/reversible-quintics/blob/main/SquareReduction.lean) · [Verification status](VERIFICATION.md) · [Rational coefficients](checks/coefficients.json)

When can an isolated periodic orbit coexist with two different line reflections that reverse time? We propose a sharp answer for real planar polynomial fields of degree at most five. If a limit cycle exists, the two axes must be perpendicular. The possible totals are **0, 4, 8, 12 and 16**. At the maximum every quadrant has three cycles nested around one equilibrium and a separate cycle around another. The full classification awaits independent review and formal verification.

![Seven possible arrangements, from no cycles to four copies of a triple nest and one separate cycle](figures/atlas.svg)

For **twelve cycles**, try switching between `3` and `2+1` in the [atlas](https://autio.github.io/ai-science/reversible-quintics/). In both cases each quadrant contains three closed curves. In the first they all surround the same point. In the second one sits apart from the other two. This is why the five totals correspond to seven arrangements.

## How the proof works

[Alex Gerko's quadratic theorem](https://github.com/agerko1729/hilbert-16-quadratic/tree/01071278ca1967fa0933a0a9ba58d9a193069f71) supplies the bound of four, attainment and the three-plus-one equality case. The four-copy construction goes back to Christopher and Lloyd. Our proposed result combines those ingredients with an obstruction for nonperpendicular axes, an upper bound covering all orbits and a construction of every nesting pattern from one quadratic example. See the [prior work and references](NOTE.md#attribution-and-scope). Independent review and priority remain open.

With perpendicular axes, the equations reduce by parity to

```math
\dot x=yP(x^2,y^2),\qquad \dot y=xQ(x^2,y^2),\qquad \deg P,\deg Q\le2.
```

Squaring both coordinates gives the same quadratic flow in each quadrant, with a change of time. A periodic orbit crossing a reversing axis belongs to a family, so cannot contribute an isolated cycle. The [explicit example](NOTE.md#an-explicit-rational-quintic-with-sixteen-limit-cycles) uses a translated version of Gerko's rational field. This bound applies only to the stated symmetry class.

## Reproduce the exact calculations

Use Python 3.9 or later in a fresh virtual environment.

```sh
python3 -m pip install -r requirements.txt
python3 scripts/atlas.py
python3 scripts/check.py
```

[Recorded output](checks/results.txt) covers the polynomial identities, all 12 allowed coefficients, the stored rational quintic, enclosure margins and the finite pattern table. The diagrams encode containment. No numerical integration or floating-point threshold is used.

## What Lean checks

[![Analytic proofs](https://github.com/Autio/reversible-quintics/actions/workflows/analysis.yml/badge.svg?branch=main)](https://github.com/Autio/reversible-quintics/actions/workflows/analysis.yml)

**[FiniteCases.lean](https://github.com/Autio/reversible-quintics/blob/main/FiniteCases.lean)** runs with Lean 4.35.0 and its standard library alone. It proves the exponent correspondence in every odd degree, lists the six admissible monomials of the first quintic component and checks that the two cut orders give exactly seven distinct patterns and five totals under the stated arithmetic restrictions. [View the successful run](https://github.com/Autio/reversible-quintics/actions/runs/51312299162).

```sh
lean --trust=0 FiniteCases.lean
```

**[Transfer.lean](https://github.com/Autio/reversible-quintics/blob/main/Transfer.lean)** proves an exact counting identity. Write $a=(a_1,a_2)$ for the offset in the shifted square map and $V$ for any real planar quadratic field. Then

```math
\left|\mathrm{cycles}(\mathrm{pull}_a V)\right| =
4\left|\left\{C\in\mathrm{cycles}(V) : C\subset (a_1,\infty)\times(a_2,\infty)\right\}\right|.
```

Here an isolated periodic orbit must have an open neighborhood meeting no other periodic orbit. The identity `exact_count` uses that strong definition and does not assume a bound on the number of quadratic cycles. The factor four comes from the four independent sign choices for the square roots. The upper bound and attainment in square coordinates follow from this identity and [Gerko’s quadratic claim](https://github.com/agerko1729/hilbert-16-quadratic/blob/01071278ca1967fa0933a0a9ba58d9a193069f71/FourCycles/Statement.lean).

| Proof file | What it establishes |
| --- | --- |
| [Axis.lean](https://github.com/Autio/reversible-quintics/blob/main/Axis.lean) | Two hits of a reversing line force a period. Perturbing the initial point along that line rules out isolation. |
| [Clock.lean](https://github.com/Autio/reversible-quintics/blob/main/Clock.lean) and [Branches.lean](https://github.com/Autio/reversible-quintics/blob/main/Branches.lean) | The shifted square map and each signed inverse carry periodic paths to periodic paths, including when time reverses. |
| [LocalIsolation.lean](https://github.com/Autio/reversible-quintics/blob/main/LocalIsolation.lean) | A closed set that locally follows the quadratic flow near an isolated cycle cannot approach it arbitrarily closely without touching it. |
| [Transfer.lean](https://github.com/Autio/reversible-quintics/blob/main/Transfer.lean) | Both directions of isolation transfer, the count formula and the deduction of the sharp bound from the quadratic claim. |

[Inspect the Lean run](https://github.com/Autio/reversible-quintics/actions/runs/51319125130). The analytic proofs use the upstream definitions and return-section results. [ReversibleQuintics.lean](https://github.com/Autio/reversible-quintics/blob/main/ReversibleQuintics.lean) imports the full upstream proof to supply `Palomar.bound`. The [end-to-end replay](https://github.com/Autio/reversible-quintics/actions/runs/51319683149) checked `sharp_square_bound` with no remaining hypotheses. See the [axiom report](checks/lean.txt). The arbitrary-angle argument and geometric realization of the seven nesting patterns remain written arguments. See the [verification guide](VERIFICATION.md).

**[Witness.lean](https://github.com/Autio/reversible-quintics/blob/main/Witness.lean)** proves the count for the printed coefficients and the result for the one-parameter family. Its proof adapts the enclosures from [Gerko’s construction](THIRD_PARTY.md). After the dependency and cache steps in [the guide](VERIFICATION.md), run

```sh
lake build ReversibleQuintics
lake env lean --trust=0 Witness.lean
```

The formal statements include `example16_eq`, `example16_count`, `shi_staircase`, `shi_intervals` and `square_spectrum`. The last theorem shows that every count arising from any quadratic field under our square construction already occurs at a rational offset of this fixed example.

## Review requested

[Open a review issue](https://github.com/Autio/reversible-quintics/issues/new) with a counterexample, prior reference or proof correction. Please identify the exact line of argument and state what would change. Two particularly useful checks are

1. Does the [axis-crossing argument](NOTE.md#1-a-limit-cycle-avoids-every-reversing-axis) cover a nonhyperbolic closed orbit?
2. Can a different periodic orbit meet a neighborhood of a lifted cycle while leaving its quadrant? The [return-map argument](NOTE.md#3-exact-reduction-to-a-quadratic-field) addresses this stronger notion of isolation.

Next formalization targets include the angle obstruction for arbitrary reflecting lines and the geometry of the seven nesting patterns. Keep the original definition of `QuadraticODE.cycles` and include the axiom report for any new lemma.

OpenAI Codex developed the argument and prepared the materials under human direction. The cited authors have not been asked to endorse this draft.
