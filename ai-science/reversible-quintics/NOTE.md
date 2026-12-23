# Sixteen limit cycles and seven nesting patterns for quintics with two reversing reflections

*Research draft · 23 December 2026 · Mathematical argument for review. Lean checks the square-coordinate counting identity, the sharp bound and the one-parameter result. The full classification remains under review. Priority is unconfirmed.*

[Formal verification status](VERIFICATION.md) · [Lean count theorem](https://github.com/Autio/reversible-quintics/blob/main/Transfer.lean)

## Statement

Let $F$ be a real planar polynomial vector field of total degree at most five. A line is a **reversing axis** if its Euclidean reflection $R$ satisfies

```math
F(Rz)=-DR\,F(z).
```

Thus reflection takes a solution at time $t$ to a solution at time $-t$. Count distinct images of isolated nonconstant periodic solutions. A nest of size $j$ consists of $j$ nested cycles surrounding the same equilibrium. Separate nests in the table have disjoint outer disks.

**Proposed theorem.** Suppose $F$ has at least two distinct reversing axes. If there is a limit cycle, there are exactly two reversing axes and they are perpendicular. The sharp upper bound is **16**. For perpendicular axes the following table is exhaustive, and every entry is attained. The four quadrants always have the same pattern.

| Total | Cycles per quadrant | Nest sizes in one quadrant |
| ---: | ---: | --- |
| 0 | 0 | empty |
| 4 | 1 | 1 |
| 8 | 2 | 2 or 1 + 1 |
| 12 | 3 | 3 or 2 + 1 |
| 16 | 4 | 3 + 1 |

Patterns record nesting only. They do not distinguish stability, orientation, or separatrix connections. The bound concerns only this symmetry class. Unrestricted quintics can have more cycles.

## Proof

### 1. A limit cycle avoids every reversing axis

At a point fixed by a reflection the velocity is perpendicular to the axis, unless the point is an equilibrium. A nonconstant periodic solution cannot pass through an equilibrium. A periodic orbit meeting the axis therefore crosses transversely, and has another crossing because it returns to its starting side. Use two consecutive crossings of one primitive traversal.

Start nearby on the same axis. Continuous dependence of the flow on a compact time interval and transversality give a nearby second crossing. Reflecting the segment in the axis and reversing time completes it to a periodic solution. Uniqueness makes the pieces agree at the joins. The original orbit meets a sufficiently small starting segment only once, so the nearby starting points give different orbit images arbitrarily close to it. This rules out isolation. The argument does not assume hyperbolicity. See also [3].

### 2. Two axes must be perpendicular if a limit cycle exists

Put $D=\operatorname{div}F$. Taking the trace of the differentiated reversibility identity gives $D(Rz)=-D(z)$. Thus $D$ vanishes along every reversing axis and has degree at most four. If $D$ vanishes identically, the field has a global Hamiltonian on the plane. A periodic orbit is a compact regular level component. Flowing it for a short time along $\nabla H/\lVert\nabla H\rVert^2$ gives neighboring closed regular level curves, so no such orbit is isolated.

Two parallel axes generate a nonzero translation normal to them, under which $D$ is invariant. A polynomial periodic in that direction is constant in it. Oddness then forces $D=0$.

For intersecting axes move the intersection to the origin. If the axes are not perpendicular, reflecting one in the other gives a third distinct reversing axis. Consider all axes obtained by conjugating the two reflections in the group they generate. They all pass through the origin. Five or more force $D=0$ by divisibility by their distinct linear equations.

In the remaining case let $m=3$ or $4$ be the number of these axes. Write $D=L A$, where $L$ is the product of their linear equations with unit normals and $\deg A\le 4-m$. Each generating reflection permutes these lines and takes $L$ to $\pm L$. At a nonzero point on its own axis the product has a simple zero and changes sign across that axis, so the sign is minus. Hence $A$ is invariant under both reflections. An affine-linear function invariant under their nontrivial rotation is constant. If that constant is nonzero, $D$ has strict constant sign on each open sector. By step 1 a limit cycle lies in one sector. Its disk lies there too by convexity of the sector. The divergence integral on that disk cannot vanish, whereas the field is tangent to its boundary. This contradiction proves the assertion. Three distinct axes necessarily include a parallel or nonperpendicular pair.

### 3. Exact reduction to a quadratic field

Take the perpendicular axes to be the coordinate axes. The two identities force the first component to be even in $x$ and odd in $y$, and the second to be odd in $x$ and even in $y$. Equivalently,

```math
\dot x=yP(x^2,y^2),\qquad \dot y=xQ(x^2,y^2),\qquad
\deg P,\deg Q\le 2.
```

Every field of this form has the stated reversibilities. Write $V=(P,Q)$. In each open quadrant the map $S(x,y)=(x^2,y^2)$ is a diffeomorphism onto $U=(0,\infty)^2$ and

```math
\frac{d}{dt}S(x,y)=2xy\,V(S(x,y)).
```

The scalar has constant nonzero sign on each quadrant. Its absolute value is bounded away from zero on a compact periodic orbit there. It changes the period and may reverse orientation.

For precision about isolation, choose a short transverse arc and a thin neighborhood of one circuit entirely inside the quadrant. The local first-return germs for corresponding orbits are conjugate, with inversion when $xy<0$. A periodic orbit is isolated exactly when its return fixed point is isolated. Indeed accumulation of fixed points gives nearby periodic orbits, and any nearby periodic orbit meeting a sufficiently short transverse arc meets it only once per primitive traversal. The latter follows since crossings have the same direction along the arc while successive intersections of an oriented Jordan curve with a transverse segment alternate direction. A flow box and continuous dependence take points near any part of the orbit to that arc. This also handles the strong isolation convention in Gerko's statement, where one excludes other periodic orbits even meeting an open neighborhood. Simply counting orbits contained in an open quadrant without checking isolation would leave a gap.

Thus, writing $\mathcal C$ for the set of limit cycles,

```math
|\mathcal C(F)|=4\,|\{C\in\mathcal C(V): C\subset U\}|.
```

The correspondence respects interiors and nesting. Each bounded disk stays in its quadrant, and the same holds in $U$. The quadratic bound in [1] gives at most four per quadrant. At equality the two nest sizes are three and one. For the other rows, quadratic periodic disks each enclose one equilibrium, there are at most two occupied nests, and each has size at most three [1, Lemmas 2.1–2.2 and Theorem 1.1]. This proves exhaustiveness.

**How the formal proof handles isolation.** The proof of [local isolation](https://github.com/Autio/reversible-quintics/blob/main/LocalIsolation.lean) works in any open set containing an isolated quadratic cycle. Consider a closed set that locally contains the trajectories through its points inside that open set. If this set passes sufficiently near the cycle it must hit a short transverse section. Take a nearest hit to the central fixed point. If one return lands closer, minimality fails. If the return lands farther away, monotonicity and continuity give a closer preimage, also a contradiction. Thus the closed set meets the cycle. Applied to the inverse image of a competing closed curve under the signed square root, this argument controls even curves leaving the quadrant. The [Lean proof](https://github.com/Autio/reversible-quintics/blob/main/Transfer.lean) uses the return sections developed by Gerko [1].

### 4. One witness realizes the entire table

Choose a quadratic field with four limit cycles from [1]. Call the three nested closed disks $K_1\subset\operatorname{int}K_2\subset K_2\subset\operatorname{int}K_3$ (innermost first) and the separate disk $B$. The compact convex sets $K_3$ and $B$ are disjoint. Choose an affine coordinate $u$ strictly separating them, with $\max_{K_3}u<\min_B u$. Translate an independent coordinate $v$ so all four disks lie in $v>0$.

Use affine coordinates $(u-c,v)$ on the quadratic plane, transforming the velocity by the same linear part. The positive quadrant now selects precisely the disks contained in $u>c$. As $c$ decreases, the separate disk enters first, followed by $K_1,K_2,K_3$ in that order. Their minima are strictly ordered because the containments are interior. We obtain the patterns empty, 1, 1 + 1, 2 + 1 and 3 + 1. With $(c-u,v)$ instead, increasing $c$ first admits $K_1,K_2,K_3$ in succession before $B$, giving the missing 2 and 3. Choose thresholds strictly between extrema. A cut disk cannot contribute an additional isolated orbit by steps 1 and 3.

Affine changes preserve degree. The witness has exact degree two since an affine-linear flow has no isolated periodic solution (scale a periodic orbit about its time average, an equilibrium). Its lifts therefore have exact degree five. This proves sharpness and all seven realizations.

## An explicit rational quintic with sixteen limit cycles

Use Gerko's perturbation of Shi's example in its stored coordinate order $(u,v)=(y_{\rm Shi},x_{\rm Shi})$. Define

```math
\nu=-10^{-336},\quad a=5-10^{-56},\quad b=25-9\cdot10^{-56}+8\cdot10^{-168}.
```

```math
P(u,v)=v(1+v-bu)-\nu u(u-1),\qquad Q(u,v)=u(u-1)+(\nu+au)v-10v^2.
```

Put $u=x^2-1$ and $v=y^2-20{,}000{,}001$. The witness is

```math
\dot x=yP(u,v),\qquad \dot y=xQ(u,v).
```

It is important to keep the powers of ten exact. Rounding them away changes the field.

Here is why these particular offsets suffice. The upstream proof of [Shi.primary](https://github.com/agerko1729/hilbert-16-quadratic/blob/01071278ca1967fa0933a0a9ba58d9a193069f71/FourCycles/Shi.lean) uses three disjoint open barrier bands. In [StarAnnulus](https://github.com/agerko1729/hilbert-16-quadratic/blob/01071278ca1967fa0933a0a9ba58d9a193069f71/FourCycles/StarAnnulus.lean), `nest_in_annulus` places the corresponding curves at radius below $R=2/10^{14}$. The coordinate estimate `Data.axes` used in `annulus_compact` bounds each absolute coordinate by that radius. The time rescaling in [StarCycles](https://github.com/agerko1729/hilbert-16-quadratic/blob/01071278ca1967fa0933a0a9ba58d9a193069f71/FourCycles/StarCycles.lean) leaves the images unchanged.

The fourth curve comes from the translated set $K$ in [FourLower](https://github.com/agerko1729/hilbert-16-quadratic/blob/01071278ca1967fa0933a0a9ba58d9a193069f71/FourCycles/FourLower.lean). After translation, `floor_bound` gives $u\ge 3/100$, while the left guard gives $v\ge-20{,}000{,}000$. All four curves therefore lie strictly in the image of each shifted square branch. The quadratic upper bound and step 3 give exactly sixteen isolated cycles of the displayed quintic. No count of nonisolated periodic orbits is asserted.

These bounds come from the intermediate constructions. The upstream headline theorem alone gives no bounding box. [Witness.lean](https://github.com/Autio/reversible-quintics/blob/main/Witness.lean) keeps the coordinate estimates in the formal proof, matches the displayed expression to the stored field and proves the count. See the [upstream attribution](THIRD_PARTY.md).

## One parameter gives every total

Keep $P,Q$ and $v$ as above. Write $F_c$ for the quintic obtained with $u=x^2+c$. For every quadratic cycle $C$ of this fixed field let $m(C)$ be its minimum first coordinate. The minimum exists by compactness. All four curves clear the fixed horizontal boundary. The exact counting identity gives

```math
N(c)=4\,|\{C:m(C)>c\}|.
```

The strict inequality matters. A curve touching the boundary does not give an isolated cycle under the square construction.

**The four thresholds are distinct.** Three cycles lie in the square $|u|,|v|<1/100$. At any leftmost point of a periodic trajectory, its horizontal velocity vanishes. For leftmost points $(u,v)$ and $(u,w)$ at the same horizontal coordinate, subtraction gives

```math
0=P(u,v)-P(u,w)=(v-w)(1+v+w-bu).
```

Since $24<b\le25$, the second factor is strictly greater than $73/100$. Thus $v=w$. Uniqueness of solutions identifies the two orbits. The fourth cycle lies in $u\ge3/100$, so its minimum differs from the other three.

It follows that, in increasing order of $c$, the count is $16,12,8,4,0$. Each total holds on a nondegenerate closed interval with rational endpoints by density of the rationals. For example $c=-1$ gives sixteen, and throughout $[1/100,2/100]$ the separate cycle alone qualifies, giving four. Each rational offset gives rational coefficients. The $y^5$ coefficient in the first component is one for every $c$.

This proves that one parameter realizes every **total** possible under the square construction. It does not settle the geometry of all seven nesting arrangements. The figure in the [interactive explanation](https://autio.github.io/ai-science/reversible-quintics/#cut) shows the ordering only.

## Attribution and scope

The four-copy construction predates Gerko [2,4]. The new input for this application is the sharp quadratic upper bound and equality case. OpenAI Codex developed the argument and prepared the materials under human direction. The proposed contribution is the full sharp classification, including the angle obstruction and realization of the seven patterns from one witness. Searches of public GitHub repositories, arXiv, Hexagon and web-indexed literature through 23 December 2026 found related constructions and reversibility arguments. The search found no matching statement of the complete classification. That search cannot establish priority.

1. Alex Gerko, [*Four Limit Cycles for Planar Quadratic Vector Fields*](https://hexagonmath.org/2612.01431v1), especially Lemmas 2.1–2.2 and Theorem 1.1. [Pinned Lean proof](https://github.com/agerko1729/hilbert-16-quadratic/blob/01071278ca1967fa0933a0a9ba58d9a193069f71/Solution.lean) and [geometric definitions](https://github.com/agerko1729/hilbert-16-quadratic/blob/01071278ca1967fa0933a0a9ba58d9a193069f71/FourCycles/Orbits.lean).
2. R. E. Kooij and A. Zegeling, [*Coexistence of Centers and Limit Cycles in Polynomial Systems*](https://doi.org/10.1216/rmjm/1022009285), Rocky Mountain J. Math. 30 (2000), §8, especially (8.2) and the construction attributed there to C. J. Christopher and N. G. Lloyd (1995).
3. B. Coll, A. Gasull and R. Prohens, [*On the abundance of limit cycles for simple planar systems*](https://arxiv.org/abs/2612.28828), pp. 26–27, for the axis-crossing argument in a related family.
4. O. Eshkobilov, S. Kadyrov and K. Mamayusupov, [*Limit-Cycle Replication via Chebyshev Pullbacks and a Quadratic Ceiling for Separable Schemes*](https://arxiv.org/abs/2604.12883), especially the return-map discussion and Theorem 1.
