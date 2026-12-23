# Sixteen limit cycles in reversible quintics

**Research draft · v0.1 · 23 December 2026**

[Interactive atlas](https://autio.github.io/ai-science/reversible-quintics/) · [Four-page paper](paper.pdf) · [Proof and sources](NOTE.md) · [Lean reduction](ReversibleQuintics.lean) · [Verification status](VERIFICATION.md) · [Rational coefficients](checks/coefficients.json)

When can an isolated periodic orbit coexist with two different line reflections that reverse time? We propose a sharp answer for real planar polynomial fields of degree at most five. If a limit cycle exists, the two axes must be perpendicular. The possible totals are **0, 4, 8, 12 and 16**. At the maximum every quadrant has three cycles nested around one equilibrium and a separate cycle around another.

![Seven possible arrangements, from no cycles to four copies of a triple nest and one separate cycle](figures/atlas.svg)

## What is new here?

[Alex Gerko's quadratic theorem](https://github.com/agerko1729/hilbert-16-quadratic/tree/01071278ca1967fa0933a0a9ba58d9a193069f71) supplies the bound of four, attainment and the three-plus-one equality case. The four-copy construction goes back to Christopher and Lloyd. Our proposed result combines those ingredients with an obstruction for nonperpendicular axes, an upper bound covering all orbits and a construction of every nesting pattern from one quadratic example. See the [prior work and references](NOTE.md#attribution-and-scope). Independent review and priority remain open.

With perpendicular axes, the equations reduce by parity to

$$
\dot x=yP(x^2,y^2),\qquad \dot y=xQ(x^2,y^2),\qquad \deg P,\deg Q\le2.
$$

Squaring both coordinates gives the same quadratic flow in each quadrant, with a change of time. A periodic orbit crossing a reversing axis belongs to a family, so cannot contribute an isolated cycle. The [explicit example](NOTE.md#an-explicit-rational-quintic-with-sixteen-limit-cycles) uses a translated version of Gerko's rational field. This bound applies only to the stated symmetry class.

## Reproduce the exact calculations

Use Python 3.9 or later in a fresh virtual environment.

```sh
python3 -m pip install -r requirements.txt
python3 scripts/atlas.py
python3 scripts/check.py
```

[Recorded output](checks/results.txt) covers the polynomial identities, all 12 allowed coefficients, the stored rational quintic, enclosure margins and the finite pattern table. The diagrams encode containment. No numerical integration or floating-point threshold is used.

## Formal status

[The Lean source](ReversibleQuintics.lean) is a draft. It imports the upstream proof, pins Lean 4.35.0, and gives a **conditional** deduction of the sharp count in square coordinates. `AxisAvoidance` and `BranchTransfer` are explicit hypotheses. It has not been built in the preparation environment. See [the build and review guide](VERIFICATION.md) before citing any formal result.

## Review requested

A useful correction would identify a missing case, a prior statement of the entire result, or a gap in the passage between local return maps and isolation. Please include the relevant section or theorem and enough detail to reproduce the objection. Contributions closing one Lean obligation at a time are welcome.

OpenAI Codex developed the argument and prepared the materials under human direction. The cited authors have not been asked to endorse this draft.
