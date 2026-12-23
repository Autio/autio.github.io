import Axis
import Clock
import Mathlib.Analysis.SpecialFunctions.Sqrt

/-! Quadrant coordinates and their action on periodic trajectory images. -/
noncomputable section
namespace ReversibleQuintics
open QuadraticODE Filter Set
open scoped Topology

def box (a : Point) := {w : Point | a.1 < w.1 ∧ a.2 < w.2}

def root (i : Bool) (x : ℝ) := if i then Real.sqrt x else -Real.sqrt x
def lift (a : Point) (s : SignPair) (w : Point) : Point :=
  (root s.1 (w.1 - a.1), root s.2 (w.2 - a.2))

theorem lift_cont (a : Point) (s : SignPair) : Continuous (lift a s) := by
  rcases s with ⟨i,j⟩
  unfold lift
  cases i <;> cases j <;> simp only [root,Bool.false_eq_true,ite_false,ite_true] <;> fun_prop

theorem box_open (a : Point) : IsOpen (box a) :=
  (isOpen_lt continuous_const continuous_fst).inter (isOpen_lt continuous_const continuous_snd)

theorem sector_open (s : SignPair) : IsOpen (sector s) := by
  rcases s with ⟨i,j⟩
  cases i <;> cases j <;> simp [sector,ofPred_and] <;>
    apply IsOpen.inter <;> apply isOpen_lt <;> fun_prop

theorem square_cont (a : Point) : Continuous (square a) := by unfold square; fun_prop

theorem root_sq (i : Bool) {x : ℝ} (hx : 0 < x) : (root i x)^2 = x := by
  cases i <;> simp [root,Real.sq_sqrt hx.le]

theorem root_pos (i : Bool) {x : ℝ} (hx : 0 < x) :
    if i then 0 < root i x else root i x < 0 := by
  cases i <;> simp [root,Real.sqrt_pos.mpr hx]

theorem root_inv (i : Bool) {x : ℝ} (hx : if i then 0 < x else x < 0) : root i (x^2) = x := by
  cases i <;> simp [root,Real.sqrt_sq_eq_abs] at hx ⊢
  · rw [abs_of_neg hx,neg_neg]
  · exact hx.le

theorem lift_square (a : Point) {s : SignPair} {x : Point} (hx : x ∈ sector s) :
    lift a s (square a x) = x := by
  simp [lift,square,root_inv s.1 hx.1,root_inv s.2 hx.2]

theorem square_lift {a : Point} (s : SignPair) {x : Point} (hx : x ∈ box a) :
    square a (lift a s x) = x := by
  simp [lift,square,root_sq s.1 (sub_pos.mpr hx.1),root_sq s.2 (sub_pos.mpr hx.2)]

theorem lift_sector {a : Point} (s : SignPair) {x : Point} (hx : x ∈ box a) :
    lift a s x ∈ sector s :=
  ⟨root_pos s.1 (sub_pos.mpr hx.1),root_pos s.2 (sub_pos.mpr hx.2)⟩

theorem nonzero_coord {s : SignPair} {x : Point} (hx : x ∈ sector s) :
    x.1 ≠ 0 ∧ x.2 ≠ 0 := by
  rcases s with ⟨i,j⟩
  cases i <;> cases j <;> simp [sector] at hx <;> constructor <;> linarith

theorem square_box (a : Point) {s : SignPair} {x : Point} (hx : x ∈ sector s) :
    square a x ∈ box a := by
  obtain ⟨h1,h2⟩ := nonzero_coord hx
  exact ⟨lt_add_of_pos_left _ (sq_pos_of_ne_zero h1),lt_add_of_pos_left _ (sq_pos_of_ne_zero h2)⟩

theorem rootD (i : Bool) {f : ℝ → ℝ} {d t : ℝ} (hd : HasDerivAt f d t) (hx : 0 < f t) :
    HasDerivAt (fun u => root i (f u)) (d / (2 * root i (f t))) t := by
  cases i
  · simpa [root,div_neg,Pi.neg_def] using (hd.sqrt hx.ne').neg
  · exact hd.sqrt hx.ne'

def speed (x : Point) : ℝ := 2*x.1*x.2

theorem speed_ne {s : SignPair} {x : Point} (hx : x ∈ sector s) : speed x ≠ 0 := by
  obtain ⟨h1,h2⟩ := nonzero_coord hx
  unfold speed
  exact mul_ne_zero (mul_ne_zero two_ne_zero h1) h2

theorem speed_cont : Continuous speed := by unfold speed; fun_prop

theorem liftD {a : Point} (s : SignPair) {v : VF} {z : ℝ → Point} {t : ℝ}
    (h : HasDerivAt z (v (z t)) t) (hx : z t ∈ box a) :
    HasDerivAt (lift a s ∘ z)
      ((speed (lift a s (z t)))⁻¹ • pull a v (lift a s (z t))) t := by
  have h1 : HasDerivAt (fun u => (z u).1) (v (z t)).1 t := by
    simpa using h.hasFDerivAt.fst.hasDerivAt
  have h2 : HasDerivAt (fun u => (z u).2) (v (z t)).2 t := by
    simpa using h.hasFDerivAt.snd.hasDerivAt
  have dx := rootD s.1 (h1.sub_const a.1) (sub_pos.mpr hx.1)
  have dy := rootD s.2 (h2.sub_const a.2) (sub_pos.mpr hx.2)
  obtain ⟨hx1,hx2⟩ := nonzero_coord (lift_sector s hx)
  convert! dx.prodMk dy using 1
  unfold pull
  rw [square_lift s hx]
  simp only [lift] at hx1 hx2
  apply Prod.ext <;> simp [speed,lift] <;> field_simp


theorem fromQuadrant {a : Point} {v : VF} {s : SignPair} {C : Set Point}
    (hc : closedOrbit (pull a v) C) (hsub : C ⊆ sector s) :
    closedOrbit v (square a '' C) := by
  obtain ⟨z,hz,⟨i,j,hij⟩,⟨T,ht,hp⟩,rfl⟩ := hc
  rw [← range_comp]
  refine retime (f := speed ∘ z) ht ?_ ?_ (speed_cont.comp (Sol.cont hz)) ?_ ?_ ?_
  · intro x; simp [hp x]
  · refine ⟨i,j,?_⟩
    intro he
    have hh := congrArg (lift a s) he
    simp only [Function.comp_apply,lift_square a (hsub (mem_range_self i)),
      lift_square a (hsub (mem_range_self j))] at hh
    exact hij hh
  · intro x; simp [hp x]
  · intro x; exact speed_ne (hsub (mem_range_self x))
  · intro x; exact projection a v (hz x)

theorem toQuadrant {a : Point} {v : VF} (s : SignPair) {D : Set Point}
    (hd : closedOrbit v D) (hsub : D ⊆ box a) :
    closedOrbit (pull a v) (lift a s '' D) := by
  obtain ⟨z,hz,⟨i,j,hij⟩,⟨T,ht,hp⟩,rfl⟩ := hd
  rw [← range_comp]
  have hs (x) := hsub (mem_range_self x)
  have hn (x) := speed_ne (lift_sector s (hs x))
  refine retime (f := fun t => (speed (lift a s (z t)))⁻¹) ht ?_ ?_ ?_ ?_ ?_ ?_
  · intro x; simp [hp x]
  · refine ⟨i,j,?_⟩
    intro he
    have hh := congrArg (square a) he
    simp only [Function.comp_apply,square_lift s (hs i),square_lift s (hs j)] at hh
    exact hij hh
  · exact (speed_cont.comp ((lift_cont a s).comp (Sol.cont hz))).inv₀ hn
  · intro x; simp [hp x]
  · intro x; exact inv_ne_zero (hn x)
  · intro x; exact liftD s (hz x) (hs x)

theorem piece_eq {a : Point} (s : SignPair) {D : Set Point} (hd : D ⊆ box a) :
    piece a (s,D) = lift a s '' D := by
  apply Subset.antisymm
  · intro x hx
    exact ⟨square a x,hx.2,lift_square a hx.1⟩
  · rintro _ ⟨x,hx,rfl⟩
    refine ⟨lift_sector s (hd hx),?_⟩
    change square a (lift a s x) ∈ D
    rwa [square_lift s (hd hx)]

theorem unlift (a : Point) {s : SignPair} {C : Set Point} (hc : C ⊆ sector s) :
    lift a s '' (square a '' C) = C := by
  ext x
  constructor
  · rintro ⟨_,⟨y,hy,rfl⟩,rfl⟩
    rwa [lift_square a (hc hy)]
  · intro hx
    exact ⟨_,mem_image_of_mem _ hx,lift_square a (hc hx)⟩

theorem relift {a : Point} (s : SignPair) {D : Set Point} (hd : D ⊆ box a) :
    square a '' (lift a s '' D) = D := by
  ext x
  constructor
  · rintro ⟨_,⟨y,hy,rfl⟩,rfl⟩
    rwa [square_lift s (hd hy)]
  · intro hx
    exact ⟨_,mem_image_of_mem _ hx,square_lift s (hd hx)⟩

#print axioms fromQuadrant
#print axioms toQuadrant
end ReversibleQuintics
