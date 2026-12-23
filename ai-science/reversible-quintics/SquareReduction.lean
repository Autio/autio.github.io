import FourCycles.Statement
import Mathlib.Tactic
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.FDeriv.Prod
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Topology.Order.Compact

/-!
Square pullback of a quadratic field. This is a partial formalization.
The final theorem takes the upstream quadratic claim and two analytic inputs.
Axis.lean and Transfer.lean prove them, as discussed in NOTE.md §§1 and 3.
-/
noncomputable section
namespace ReversibleQuintics
open Set QuadraticODE

abbrev VF := Point → Point
abbrev SignPair := Bool × Bool

def square (a z : Point) : Point := (z.1^2 + a.1, z.2^2 + a.2)

def pull (a : Point) (v : VF) (z : Point) : Point :=
  (z.2 * (v (square a z)).1, z.1 * (v (square a z)).2)

theorem reverseX (a : Point) (v : VF) (z : Point) :
    pull a v (-z.1,z.2) = ((pull a v z).1, -(pull a v z).2) := by
  simp [pull, square]

theorem reverseY (a : Point) (v : VF) (z : Point) :
    pull a v (z.1,-z.2) = (-(pull a v z).1, (pull a v z).2) := by
  simp [pull, square]

theorem projection (a : Point) (v : VF) {z : ℝ → Point} {t : ℝ}
    (h : HasDerivAt z (pull a v (z t)) t) :
    HasDerivAt (fun r => square a (z r))
      ((2 * (z t).1 * (z t).2) • v (square a (z t))) t := by
  have dx : HasDerivAt (fun r => (z r).1) (pull a v (z t)).1 t := by
    simpa using h.hasFDerivAt.fst.hasDerivAt
  have dy : HasDerivAt (fun r => (z r).2) (pull a v (z t)).2 t := by
    simpa using h.hasFDerivAt.snd.hasDerivAt
  have hx := (dx.pow 2).add_const a.1
  have hy := (dy.pow 2).add_const a.2
  convert! hx.prodMk hy using 1
  apply Prod.ext <;> simp [pull, square] <;> ring

def visible (a : Point) (v : VF) : Set (Set Point) :=
  {C | C ∈ cycles v ∧ ∀ z ∈ C, a.1 < z.1 ∧ a.2 < z.2}

def sector (s : SignPair) : Set Point :=
  {z | (if s.1 then 0 < z.1 else z.1 < 0) ∧ (if s.2 then 0 < z.2 else z.2 < 0)}

def piece (a : Point) (k : SignPair × Set Point) : Set Point :=
  sector k.1 ∩ (square a ⁻¹' k.2)

/-- Analytic goal 1. An isolated cycle is contained in an open quadrant. -/
def AxisAvoidance : Prop :=
  ∀ (a : Point) (v : VF), quadratic v → ∀ C ∈ cycles (pull a v), ∃ s, C ⊆ sector s

/-- Analytic goal 2. Transfer isolation in both directions inside one quadrant. -/
def BranchTransfer : Prop :=
  ∀ (a : Point) (v : VF), quadratic v → ∀ (s : SignPair) (C : Set Point),
    C ⊆ sector s → (C ∈ cycles (pull a v) ↔ ∃ D ∈ visible a v, piece a (s,D) = C)

theorem oneSector {s t : SignPair} {z : Point} (hs : z ∈ sector s) (ht : z ∈ sector t) :
    s = t := by
  rcases s with ⟨i,j⟩
  rcases t with ⟨k,l⟩
  cases i <;> cases j <;> cases k <;> cases l <;>
    simp [sector] at hs ht ⊢ <;> linarith

theorem projectsOnto {a : Point} {v : VF} {D : Set Point} (h : D ∈ visible a v)
    (s : SignPair) : square a '' piece a (s,D) = D := by
  apply Subset.antisymm
  · rintro _ ⟨z,hz,rfl⟩
    exact hz.2
  intro w hw
  obtain ⟨hx,hy⟩ := h.2 w hw
  let x := Real.sqrt (w.1 - a.1)
  let y := Real.sqrt (w.2 - a.2)
  have xp : 0 < x := Real.sqrt_pos.2 (sub_pos.mpr hx)
  have yp : 0 < y := Real.sqrt_pos.2 (sub_pos.mpr hy)
  have xe : x^2 = w.1 - a.1 := Real.sq_sqrt (sub_nonneg.mpr hx.le)
  have ye : y^2 = w.2 - a.2 := Real.sq_sqrt (sub_nonneg.mpr hy.le)
  rcases s with ⟨i,j⟩
  let z : Point := (if i then x else -x, if j then y else -y)
  have hs : z ∈ sector (i,j) := by
    cases i <;> cases j <;> simp [sector,z,xp,yp]
  have he : square a z = w := by
    cases i <;> cases j <;> simp [square,z,xe,ye]
  have hm : square a z ∈ D := by rw [he]; exact hw
  exact ⟨z, ⟨hs,hm⟩, he⟩

theorem distinct (a : Point) (v : VF) :
    InjOn (piece a) ((univ : Set SignPair) ×ˢ visible a v) := by
  rintro ⟨s,D⟩ ⟨_,hD⟩ ⟨t,E⟩ ⟨_,hE⟩ he
  change D ∈ visible a v at hD
  change E ∈ visible a v at hE
  have hd := projectsOnto hD s
  have heq : D = E := by rw [← hd, he, projectsOnto hE t]
  have hn : D.Nonempty := by
    obtain ⟨z,_,_,_,hz⟩ := hD.1.1
    rw [← hz]
    exact range_nonempty _
  rw [← hd] at hn
  obtain ⟨_,z,hz,_⟩ := hn
  have ht : z ∈ piece a (t,E) := he ▸ hz
  exact Prod.ext (oneSector hz.1 ht.1) heq

theorem count (avoid : AxisAvoidance) (transfer : BranchTransfer)
    (a : Point) (v : VF) (hv : quadratic v) :
    (cycles (pull a v)).encard = 4 * (visible a v).encard := by
  have h : cycles (pull a v) = piece a '' ((univ : Set SignPair) ×ˢ visible a v) := by
    ext C
    constructor
    · intro hc
      obtain ⟨s,hs⟩ := avoid a v hv C hc
      obtain ⟨D,hD,he⟩ := (transfer a v hv s C hs).mp hc
      exact ⟨(s,D),⟨mem_univ _,hD⟩,he⟩
    · rintro ⟨⟨s,D⟩,⟨_,hD⟩,rfl⟩
      exact (transfer a v hv s _ (fun _ hz => hz.1)).mpr ⟨D,hD,rfl⟩
  rw [h, (distinct a v).encard_image, encard_prod]
  norm_num [SignPair, Set.encard_univ, ENat.card_eq_coe_fintype_card, Fintype.card_prod]

/-- Compactness uses only periodicity and continuity of the trajectory. -/
theorem orbitCompact {v : VF} {C : Set Point} (h : closedOrbit v C) : IsCompact C := by
  obtain ⟨z, hz, _, ⟨T, ht, hp⟩, rfl⟩ := h
  have hc : Continuous z := continuous_iff_continuousAt.mpr fun t => (hz t).continuousAt
  have he : range z = z '' Icc 0 T := by
    refine Subset.antisymm ?_ (image_subset_range _ _)
    rintro _ ⟨t, rfl⟩
    let n : ℤ := ⌊t / T⌋
    have hlo : (n : ℝ) * T ≤ t := (le_div_iff₀ ht).mp (Int.floor_le _)
    have hhi : t < ((n : ℝ) + 1) * T := (div_lt_iff₀ ht).mp (Int.lt_floor_add_one _)
    refine ⟨t - (n : ℝ) * T, ⟨sub_nonneg.mpr hlo, ?_⟩, (hp.int_mul n).sub_eq t⟩
    linarith
  rw [he]
  exact isCompact_Icc.image hc

theorem allVisible (bound : Claim) (v : VF) (hv : quadratic v) : ∃ a, visible a v = cycles v := by
  have hf : (cycles v).Finite :=
    Set.finite_of_encard_le_coe (k := 4) (by simpa using (bound.1 v hv).2.1)
  have hc : IsCompact (⋃₀ cycles v) := by
    apply hf.isCompact_sUnion
    intro C hC
    exact orbitCompact hC.1
  obtain ⟨x,hx⟩ := (hc.image continuous_fst).bddBelow
  obtain ⟨y,hy⟩ := (hc.image continuous_snd).bddBelow
  refine ⟨(x-1,y-1),Subset.antisymm (fun _ h => h.1) ?_⟩
  intro C hC
  refine ⟨hC,?_⟩
  intro z hz
  have hm : z ∈ ⋃₀ cycles v := mem_sUnion_of_mem hz hC
  exact ⟨lt_of_lt_of_le (sub_one_lt x) (hx (mem_image_of_mem Prod.fst hm)),
    lt_of_lt_of_le (sub_one_lt y) (hy (mem_image_of_mem Prod.snd hm))⟩

def SharpSquareBound : Prop :=
  (∀ (a : Point) (v : VF), quadratic v → (cycles (pull a v)).encard ≤ 16) ∧
    ∃ (a : Point) (v : VF), quadratic v ∧ (cycles (pull a v)).encard = 16

theorem sharp_of_claim (bound : Claim) (avoid : AxisAvoidance) (transfer : BranchTransfer) :
    SharpSquareBound := by
  constructor
  · intro a v hv
    rw [count avoid transfer a v hv]
    have h : (visible a v).encard ≤ 4 :=
      (encard_le_encard (show visible a v ⊆ cycles v from fun _ hc => hc.1)).trans
        (bound.1 v hv).2.1
    calc
      _ ≤ 4 * (4 : ℕ∞) := mul_le_mul_of_nonneg_left h (by norm_num)
      _ = 16 := by norm_num
  · obtain ⟨v,hv,h4⟩ := bound.2
    obtain ⟨a,ha⟩ := allVisible bound v hv
    refine ⟨a,v,hv,?_⟩
    rw [count avoid transfer a v hv,ha,h4]
    norm_num

#print axioms projection
#print axioms count
#print axioms sharp_of_claim
end ReversibleQuintics

#check ReversibleQuintics.sharp_of_claim
