import SquareReduction
import FourCycles.PolynomialField
import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.Topology.MetricSpace.Lipschitz

/-! Reversing axes and isolation. We use a symmetric truncation only to
construct a global comparison flow. The periodic trajectories constructed
near the given orbit stay strictly inside the unchanged box. -/
noncomputable section
namespace ReversibleQuintics
open QuadraticODE Set Filter Metric
open scoped Topology NNReal

def Sol (F : VF) (z : ℝ → Point) := ∀ t, HasDerivAt z (F (z t)) t

theorem Sol.cont {F : VF} {z : ℝ → Point} (h : Sol F z) : Continuous z :=
  continuous_iff_continuousAt.mpr fun t => (h t).continuousAt

theorem Sol.shift {F : VF} {z : ℝ → Point} (h : Sol F z) (s : ℝ) :
    Sol F (fun t => z (t+s)) := by
  intro t
  simpa [Function.comp_def] using (h (t+s)).scomp t ((hasDerivAt_id' t).add_const s)

theorem quad_smooth {v : VF} (hv : quadratic v) : ContDiff ℝ 1 v := by
  obtain ⟨F,rfl⟩ := (FourCycles.Field.representable_iff v).mpr hv
  unfold FourCycles.Field.eval FourCycles.Poly.eval
  fun_prop

theorem pull_smooth (a : Point) {v : VF} (hv : quadratic v) : ContDiff ℝ 1 (pull a v) := by
  obtain ⟨F,rfl⟩ := (FourCycles.Field.representable_iff v).mpr hv
  unfold pull square FourCycles.Field.eval FourCycles.Poly.eval
  fun_prop

theorem lipBox {F : VF} (h : ContDiff ℝ 1 F) (R : ℝ) :
    ∃ K : ℝ≥0, LipschitzOnWith K F (closedBall 0 R) := by
  have hc : Continuous (fun x => ‖fderiv ℝ F x‖₊) := (h.continuous_fderiv one_ne_zero).nnnorm
  obtain ⟨K,hK⟩ := ((isCompact_closedBall (0 : Point) R).image hc).bddAbove
  exact ⟨K,(convex_closedBall (0 : Point) R).lipschitzOnWith_of_nnnorm_fderiv_le
    (fun x _ => h.differentiable one_ne_zero x) (fun x hx => hK (mem_image_of_mem _ hx))⟩

namespace Axis

def flip (b : Bool) (x : Point) : Point :=
  if b then (-x.1,x.2) else (x.1,-x.2)

def coord (b : Bool) (x : Point) : ℝ := if b then x.1 else x.2

def Rev (b : Bool) (F : VF) := ∀ x, F (flip b x) = -flip b (F x)

theorem rev_pull (a : Point) (v : VF) (b : Bool) : Rev b (pull a v) := by
  intro x
  cases b <;> simp [flip,pull,square]

theorem fixed {b : Bool} {x : Point} (h : coord b x = 0) : flip b x = x := by
  cases b <;> simp [coord] at h <;> apply Prod.ext <;> simp [flip,h]

theorem coord_cont (b : Bool) : Continuous (coord b) := by
  cases b
  · exact continuous_snd
  · exact continuous_fst

theorem coord_flip (b : Bool) (x : Point) : coord b (flip b x) = -coord b x := by
  cases b <;> simp [coord,flip]

def clip (R : ℝ) (x : Point) : Point :=
  (max (-R) (min R x.1), max (-R) (min R x.2))

theorem clip_mem {R : ℝ} (hR : 0 ≤ R) (x : Point) : clip R x ∈ closedBall (0 : Point) R := by
  simp only [mem_closedBall, dist_zero_right, Prod.norm_def, Real.norm_eq_abs, clip, max_le_iff,
    abs_le]
  constructor <;> constructor <;> grind

theorem clip_eq {R : ℝ} {x : Point} (hx : ‖x‖ ≤ R) : clip R x = x := by
  simp only [Prod.norm_def, Real.norm_eq_abs, max_le_iff, abs_le] at hx
  simp [clip,min_eq_right hx.1.2,min_eq_right hx.2.2,max_eq_right hx.1.1,max_eq_right hx.2.1]

theorem clip_rev {F : VF} {b : Bool} (hr : Rev b F) {R : ℝ} (hR : 0 ≤ R) :
    Rev b (F ∘ clip R) := by
  have e (x : ℝ) : max (-R) (min R (-x)) = -max (-R) (min R x) := by grind
  intro x
  have he : clip R (flip b x) = flip b (clip R x) := by cases b <;> simp [flip,clip,e]
  simp only [Function.comp_apply,he,hr _]

theorem boundedClip {F : VF} (h : ContDiff ℝ 1 F) {R : ℝ} (hR : 0 ≤ R) :
    ∃ K L : ℝ≥0, LipschitzWith K (F ∘ clip R) ∧ ∀ x, ‖(F ∘ clip R) x‖ ≤ (L : ℝ) := by
  obtain ⟨K,hK⟩ := lipBox h R
  obtain ⟨L,hL⟩ := ((isCompact_closedBall (0 : Point) R).image h.continuous.nnnorm).bddAbove
  have hc : LipschitzWith 1 (clip R) := by
    have h1 : LipschitzWith 1 (@Prod.fst ℝ ℝ) := LipschitzWith.prod_fst
    have h2 : LipschitzWith 1 (@Prod.snd ℝ ℝ) := LipschitzWith.prod_snd
    simpa only [max_self] using! ((h1.const_min R).const_max (-R)).prodMk ((h2.const_min R).const_max (-R))
  refine ⟨K,L,?_,fun x => hL (mem_image_of_mem _ (clip_mem hR x))⟩
  rw [lipschitzWith_iff_dist_le_mul]
  intro x y
  exact (hK.dist_le_mul _ (clip_mem hR x) _ (clip_mem hR y)).trans
    (mul_le_mul_of_nonneg_left (show dist (clip R x) (clip R y) ≤ dist x y by simpa using hc.dist_le_mul x y) (by positivity))

variable {F : VF} {K L : ℝ≥0} {z w : ℝ → Point}

theorem unique (lip : LipschitzWith K F) (hz : Sol F z) (hw : Sol F w)
    {t : ℝ} (he : z t = w t) : z = w :=
  ODE_solution_unique_univ (v := fun _ => F) (s := fun _ => univ)
    (fun _ => lip.lipschitzOnWith) (fun x => ⟨hz x,trivial⟩) (fun x => ⟨hw x,trivial⟩) he

theorem global (lip : LipschitzWith K F) (bd : ∀ x, ‖F x‖ ≤ (L : ℝ)) (x : Point) :
    ∃ z, z 0 = x ∧ Sol F z := by
  have localSol (r : ℝ) (hr : 0 < r) : ∃ f : ℝ → Point, f 0 = x ∧
      ∀ t ∈ Ioo (-r) r, HasDerivAt f (F (f t)) t := by
    let a : ℝ≥0 := ⟨L*r,by positivity⟩
    let t₀ : Icc (-r) r := ⟨0,by constructor <;> linarith⟩
    have hpl : IsPicardLindelof (fun _ => F) t₀ x a 0 L K :=
      ⟨fun _ _ => lip.lipschitzOnWith, fun _ _ => continuousOn_const,
       fun _ _ y _ => bd y, by simp [a,t₀]; exact le_rfl⟩
    obtain ⟨f,hf,hd⟩ := hpl.exists_eq_forall_mem_Icc_hasDerivWithinAt₀
    exact ⟨f,hf,fun t ht => (hd t (Ioo_subset_Icc_self ht)).hasDerivAt (Icc_mem_nhds ht.1 ht.2)⟩
  choose f hf hd using localSol
  have compat (r s : ℝ) (hr : 0 < r) (hs : 0 < s) {t : ℝ} (ht : |t| < r) (hu : |t| < s) :
      f r hr t = f s hs t := by
    have H : 0 < min r s := lt_min hr hs
    apply ODE_solution_unique_of_mem_Ioo (v := fun _ => F) (s := fun _ => univ)
      (fun _ _ => lip.lipschitzOnWith) (show (0:ℝ) ∈ Ioo (-(min r s)) (min r s) from ⟨by linarith,H⟩)
      (fun u h => ⟨hd r hr u ⟨by linarith [h.1,min_le_left r s],by linarith [h.2,min_le_left r s]⟩,trivial⟩)
      (fun u h => ⟨hd s hs u ⟨by linarith [h.1,min_le_right r s],by linarith [h.2,min_le_right r s]⟩,trivial⟩)
      ((hf r hr).trans (hf s hs).symm)
    exact abs_lt.mp (lt_min ht hu)
  let g := fun t : ℝ => f (|t|+1) (by positivity) t
  refine ⟨g,hf _ _,?_⟩
  intro t
  have ht : |t| < |t|+1 := by linarith
  have he : g =ᶠ[𝓝 t] f (|t|+1) (by positivity) := by
    filter_upwards [continuous_abs.continuousAt.eventually (gt_mem_nhds ht)] with u hu
    exact compat _ _ _ _ (by linarith : |u| < |u|+1) hu
  rw [he.eq_of_nhds]
  exact (hd _ _ t (abs_lt.mp ht)).congr_of_eventuallyEq he

theorem symm (lip : LipschitzWith K F) {b : Bool} (hr : Rev b F) (hz : Sol F z)
    {s : ℝ} (hs : coord b (z s) = 0) (t : ℝ) : z (2*s-t) = flip b (z t) := by
  have he : (fun r => flip b (z (2*s-r))) = z := by
    refine unique lip ?_ hz (t:=s) (by rw [show 2*s-s=s by ring]; exact fixed hs)
    intro r
    have hd : HasDerivAt (fun u => z (2*s-u)) (-F (z (2*s-r))) r := by
      simpa [Function.comp_def] using
        (hz (2*s-r)).scomp r ((hasDerivAt_id' r).const_sub (2*s))
    have h1 := hd.hasFDerivAt.fst.hasDerivAt
    have h2 := hd.hasFDerivAt.snd.hasDerivAt
    rw [hr]
    cases b
    · simpa [flip] using h1.prodMk h2.neg
    · simpa [flip] using h1.neg.prodMk h2
  simpa [show 2*s-(2*s-t) = t by ring] using (congrFun he (2*s-t)).symm

theorem periods (lip : LipschitzWith K F) {b : Bool} (hr : Rev b F) (hz : Sol F z)
    {s t : ℝ} (hs : coord b (z s) = 0) (ht : coord b (z t) = 0) :
    Function.Periodic z (2*(t-s)) := by
  intro x
  rw [show x+2*(t-s) = 2*t-(2*s-x) by ring, symm lip hr hz ht, symm lip hr hz hs]
  cases b <;> simp [flip]

theorem window {T : ℝ} (ht : 0 < T) (hp : Function.Periodic z T) :
    range z = z '' Icc 0 T := by
  refine Subset.antisymm ?_ (image_subset_range _ _)
  rintro _ ⟨t,rfl⟩
  let n : ℤ := ⌊t / T⌋
  have hlo : (n : ℝ) * T ≤ t := (le_div_iff₀ ht).mp (Int.floor_le _)
  have hhi : t < ((n : ℝ) + 1) * T := (div_lt_iff₀ ht).mp (Int.lt_floor_add_one _)
  refine ⟨t - (n : ℝ) * T, ⟨sub_nonneg.mpr hlo, ?_⟩, (hp.int_mul n).sub_eq t⟩
  linarith

theorem periods_bounded_below (hc : Continuous z) (hne : ∃ t, z t ≠ z 0) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ p : ℝ, 0 < p → Function.Periodic z p → ε ≤ p := by
  obtain ⟨u,hu⟩ := hne
  obtain ⟨ε,hε,h⟩ := Metric.eventually_nhds_iff_ball.mp
    (show ∀ᶠ t in 𝓝 (0:ℝ), z t ≠ z u from hc.continuousAt.eventually (isOpen_compl_singleton.mem_nhds hu.symm))
  refine ⟨ε,hε,?_⟩
  intro p hpos hp
  by_contra! hsmall
  have hmem : z u ∈ range z := mem_range_self u
  rw [window hpos hp] at hmem
  obtain ⟨t,ht,he⟩ := hmem
  exact h t (by simpa [Metric.mem_ball, Real.dist_eq, abs_of_nonneg ht.1] using ht.2.trans_lt hsmall) he

/-- A nonconstant periodic trajectory cannot fill even a short piece of
the reversing line. Two nearby hits would give an arbitrarily short period. -/
theorem separated (lip : LipschitzWith K F) {b : Bool} (hr : Rev b F) (hz : Sol F z)
    (hne : ∃ t, z t ≠ z 0) {T : ℝ} (ht : 0 < T) (hp : Function.Periodic z T) :
    ∀ᶠ y in 𝓝 (z 0), coord b y = 0 → y ≠ z 0 → y ∉ range z := by
  obtain ⟨ε,hε,hmin⟩ := periods_bounded_below hz.cont hne
  let A := {t : ℝ | coord b (z t) = 0 ∧ z t ≠ z 0}
  have ha : IsClosed A := by
    rw [← isOpen_compl_iff, isOpen_iff_mem_nhds]
    intro t ht'
    by_cases h : coord b (z t) = 0
    · have h0 : z t = z 0 := by
        by_contra hn
        exact ht' ⟨h,hn⟩
      filter_upwards [Ioo_mem_nhds (show t - ε/2 < t by linarith)
        (show t < t + ε/2 by linarith)] with u hu
      rintro ⟨h1,h2⟩
      rcases lt_trichotomy t u with hlt|he|hgt
      · linarith [hmin _ (show 0 < 2*(u-t) by linarith) (periods lip hr hz h h1),hu.2]
      · exact h2 (he ▸ h0)
      · linarith [hmin _ (show 0 < 2*(t-u) by linarith) (periods lip hr hz h1 h),hu.1]
    have hn := ((coord_cont b).comp hz.cont).continuousAt (x := t)
    filter_upwards [show ∀ᶠ u in 𝓝 t, coord b (z u) ≠ 0 from hn.eventually (isOpen_compl_singleton.mem_nhds h)] with u hu
    exact fun h' => hu h'.1
  have hk := ((isCompact_Icc (a := 0) (b := T)).inter_right ha).image hz.cont
  have hout : z 0 ∉ z '' (Icc 0 T ∩ A) := by
    rintro ⟨t,⟨_,h⟩,he⟩
    exact h.2 he
  filter_upwards [hk.isClosed.isOpen_compl.mem_nhds hout] with y hy h1 h2 h3
  rw [window ht hp] at h3
  obtain ⟨t,ht',rfl⟩ := h3
  exact hy ⟨t,⟨ht',h1,h2⟩,rfl⟩

theorem estimate (lip : LipschitzWith K F) (hz : Sol F z) (hw : Sol F w)
    (t : ℝ) (ht : 0 ≤ t) :
    dist (w t) (z t) ≤ dist (w 0) (z 0) * Real.exp (K*t) := by
  simpa using dist_le_of_trajectories_ODE (v := fun _ => F)
    (fun _ => lip) (hw.cont.continuousOn : ContinuousOn w (Icc 0 t))
    (fun u _ => (hw u).hasDerivWithinAt) hz.cont.continuousOn
    (fun u _ => (hz u).hasDerivWithinAt) le_rfl t (right_mem_Icc.mpr ht)

theorem crossing (lip : LipschitzWith K F) {b : Bool} (hr : Rev b F) (hz : Sol F z)
    (h0 : coord b (z 0) = 0) (hne : ∃ t, z t ≠ z 0)
    {T : ℝ} (ht : 0 < T) (hp : Function.Periodic z T) :
    ∃ t ∈ Ioo 0 T, coord b (z t) ≠ 0 ∧ coord b (z (2*T-t)) = -coord b (z t) := by
  obtain ⟨u,hu⟩ := hne
  have hmid : coord b (z (u/2)) ≠ 0 := by
    intro hm
    have h := periods lip hr hz h0 hm 0
    exact hu (by simpa only [zero_add,show 2*(u/2-0)=u by ring] using h)
  have hmem : z (u/2) ∈ range z := mem_range_self _
  rw [window ht hp] at hmem
  obtain ⟨t,hh,he⟩ := hmem
  rw [← he] at hmid
  have hT : coord b (z T) = 0 := by simpa [h0] using congrArg (coord b) (hp 0)
  refine ⟨t,⟨lt_of_le_of_ne hh.1 ?_,lt_of_le_of_ne hh.2 ?_⟩,hmid,?_⟩
  · intro e; exact hmid (e ▸ h0)
  · intro e; exact hmid (e.symm ▸ hT)
  · rw [symm lip hr hz hT,coord_flip]

def slide (b : Bool) (x : Point) (u : ℝ) : Point :=
  if b then (x.1, x.2+u) else (x.1+u,x.2)

theorem nearby (b : Bool) {x : Point} (hx : coord b x = 0) (P : Point → Prop)
    (h : ∀ᶠ y in 𝓝 x, P y) : ∃ y, P y ∧ coord b y = 0 ∧ y ≠ x := by
  have hc : Continuous (slide b x) := by
    cases b
    · exact (continuous_const.add continuous_id).prodMk continuous_const
    · exact continuous_const.prodMk (continuous_const.add continuous_id)
  have h0 : slide b x 0 = x := by cases b <;> simp [slide]
  have hev : ∀ᶠ u in 𝓝 (0:ℝ), P (slide b x u) :=
    (hc.continuousAt.tendsto (x := 0)).eventually (by rwa [h0])
  obtain ⟨u,hu,hne⟩ := (hev.filter_mono nhdsWithin_le_nhds |>.and
    (self_mem_nhdsWithin : ∀ᶠ u in 𝓝[≠] (0:ℝ), u ≠ 0)).exists
  change u ≠ 0 at hne
  refine ⟨_,hu,?_,?_⟩
  · cases b <;> exact hx
  · intro he
    have e1 := congrArg Prod.fst he
    have e2 := congrArg Prod.snd he
    cases b <;> simp [slide,hne] at e1 e2

theorem coord_near {b : Bool} {x y : Point} {d : ℝ} (h : dist x y < d) :
    |coord b x - coord b y| < d := by
  rw [Prod.dist_eq, max_lt_iff, Real.dist_eq, Real.dist_eq] at h
  cases b
  · exact h.2
  · exact h.1

theorem perturb (lip : LipschitzWith K F) (bd : ∀ x, ‖F x‖ ≤ (L : ℝ))
    {b : Bool} (hr : Rev b F) (hz : Sol F z)
    (h0 : coord b (z 0) = 0) (hne : ∃ t, z t ≠ z 0)
    {T : ℝ} (ht : 0 < T) (hp : Function.Periodic z T)
    {U : Set Point} (hu : U ∈ 𝓝 (z 0)) :
    ∃ w, Sol F w ∧ w 0 ∈ U ∧ w 0 ∉ range z ∧ (∃ i j, w i ≠ w j) ∧
      (∃ p : ℝ, 0 < p ∧ Function.Periodic w p) ∧ ∀ t, ∃ s, dist (w t) (z s) < 1 := by
  obtain ⟨t,htt,hne',hneg⟩ := crossing lip hr hz h0 hne ht hp
  let d := min 1 |coord b (z t)|
  have hd : 0 < d := lt_min one_pos (abs_pos.mpr hne')
  let B := Real.exp ((K:ℝ)*(4*T))
  have hb : 0 < B := Real.exp_pos _
  obtain ⟨y,⟨⟨hy,hs⟩,hdist⟩,hfix,hneq⟩ := nearby b h0 _
    (((show ∀ᶠ y in 𝓝 (z 0), y ∈ U from hu).and (separated lip hr hz hne ht hp)).and
      (Metric.ball_mem_nhds (z 0) (div_pos hd hb) : ∀ᶠ y in 𝓝 (z 0), y ∈ ball (z 0) (d/B)))
  obtain ⟨w,hw0,hw⟩ := global lip bd y
  have hwfix : coord b (w 0) = 0 := hw0.symm ▸ hfix
  have hclose (u : ℝ) (hu' : u ∈ Icc 0 (4*T)) : dist (w u) (z u) < d := by
    refine (estimate lip hz hw u hu'.1).trans_lt ?_
    rw [hw0]
    apply lt_of_le_of_lt _ ((lt_div_iff₀ hb).mp (show dist y (z 0) < d/B from hdist))
    exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr
      (mul_le_mul_of_nonneg_left hu'.2 (by positivity))) dist_nonneg
  have ht1 := htt.1
  have ht2 := htt.2
  have h1 := abs_lt.mp ((coord_near (b := b) (hclose t ⟨by linarith,by linarith⟩)).trans_le
    (min_le_right _ _))
  have h2 := abs_lt.mp ((coord_near (b := b) (hclose (2*T-t) ⟨by linarith,by linarith⟩)).trans_le
    (min_le_right _ _))
  rw [hneg] at h2
  have hc : Continuous (coord b ∘ w) := (coord_cont b).comp hw.cont
  have hreturn : coord b (w t) ≠ 0 ∧ ∃ s ∈ Icc t (2*T-t), coord b (w s) = 0 := by
    rcases lt_or_gt_of_ne hne' with hn|hn
    · rw [abs_of_neg hn] at h1 h2
      refine ⟨by linarith,intermediate_value_Icc (by linarith : t ≤ 2*T-t) hc.continuousOn ?_⟩
      exact ⟨show coord b (w t) ≤ 0 by linarith,show 0 ≤ coord b (w (2*T-t)) by linarith⟩
    · rw [abs_of_pos hn] at h1 h2
      refine ⟨by linarith,intermediate_value_Icc' (by linarith : t ≤ 2*T-t) hc.continuousOn ?_⟩
      exact ⟨show coord b (w (2*T-t)) ≤ 0 by linarith,show 0 ≤ coord b (w t) by linarith⟩
  obtain ⟨hnt,s,hs',hs0⟩ := hreturn
  have hpos : 0 < 2*(s-0) := by linarith [hs'.1]
  have hper := periods lip hr hw hwfix hs0
  refine ⟨w,hw,by rwa [hw0],by rw [hw0]; exact hs hfix hneq,
    ⟨t,0,fun he => hnt (by rwa [he])⟩,⟨_,hpos,hper⟩,?_⟩
  intro u
  have hm : w u ∈ range w := mem_range_self _
  rw [window hpos hper] at hm
  obtain ⟨r,hrr,he⟩ := hm
  rw [← he]
  exact ⟨r,(hclose r ⟨hrr.1,by linarith [hrr.2,hs'.2]⟩).trans_le (min_le_left _ _)⟩

theorem avoids {C : Set Point} (h : ContDiff ℝ 1 F) {b : Bool} (hr : Rev b F)
    (hc : C ∈ cycles F) (x : Point) (hx : x ∈ C) : coord b x ≠ 0 := by
  intro he
  obtain ⟨ho,U,hu,hsub,hiso⟩ := hc
  obtain ⟨B,hB⟩ := ((orbitCompact ho).image continuous_norm).bddAbove
  have hbox (y) (hy : y ∈ C) : ‖y‖ ≤ B := hB (mem_image_of_mem _ hy)
  have hR : 0 ≤ B+1 := by linarith [hbox x hx,norm_nonneg x]
  obtain ⟨K,L,hlip,hbd⟩ := boundedClip h hR
  obtain ⟨f,hf,⟨i,j,hij⟩,⟨T,ht,hp⟩,rfl⟩ := ho
  obtain ⟨s,rfl⟩ := hx
  let z := fun u : ℝ => f (u+s)
  have hze : z 0 = f s := by simp [z]
  have hz : Sol (F ∘ clip (B+1)) z := by
    intro u
    rw [Function.comp_apply,clip_eq ((hbox _ (mem_range_self (u+s))).trans (by linarith))]
    exact Sol.shift hf s u
  have hn : ∃ t, z t ≠ z 0 := by
    by_contra! hcon
    apply hij
    simpa [z] using (hcon (i-s)).trans (hcon (j-s)).symm
  have hper : Function.Periodic z T := fun t => by
    dsimp [z]
    rw [add_right_comm, hp _]
  obtain ⟨w,hw,hU,hnw,hne,hp',hcl⟩ := perturb hlip hbd (clip_rev hr hR) hz
    (by rwa [hze]) hn ht hper (hu.mem_nhds (hsub (show z 0 ∈ range f from mem_range_self _)))
  have hsol : Sol F w := by
    intro u
    obtain ⟨v,hv⟩ := hcl u
    have hh : ‖z v‖ ≤ B := hbox _ (mem_range_self _)
    have hbound : ‖w u‖ ≤ B+1 := by
      rw [dist_eq_norm] at hv
      linarith [(abs_le.mp (abs_norm_sub_norm_le (w u) (z v))).2]
    simpa only [Function.comp_apply,clip_eq hbound] using hw u
  have eq := hiso (range w) ⟨w,hsol,hne,hp',rfl⟩ ⟨w 0,mem_range_self _,hU⟩
  have hm : w 0 ∈ range f := eq ▸ mem_range_self 0
  obtain ⟨t,het⟩ := hm
  exact hnw ⟨t-s,by simpa [z] using het⟩

end Axis

theorem axisAvoidance : AxisAvoidance := by
  intro a v hv C hc
  have hn (b : Bool) := Axis.avoids (pull_smooth a hv) (Axis.rev_pull a v b) hc
  obtain ⟨z,hz,_,_,rfl⟩ := hc.1
  have sign (b : Bool) : ∃ i : Bool, ∀ t, if i then 0 < Axis.coord b (z t) else Axis.coord b (z t) < 0 := by
    have h0 (t : ℝ) : Axis.coord b (z t) ≠ 0 := hn b _ (mem_range_self t)
    have hpre := isPreconnected_range ((Axis.coord_cont b).comp (Sol.cont hz))
    rcases lt_or_gt_of_ne (h0 0) with h|h
    · refine ⟨false,fun t => lt_of_not_ge fun ht => ?_⟩
      obtain ⟨s,hs⟩ := hpre.ordConnected.out (mem_range_self 0) (mem_range_self t) ⟨h.le,ht⟩
      exact h0 s hs
    · refine ⟨true,fun t => lt_of_not_ge fun ht => ?_⟩
      obtain ⟨s,hs⟩ := hpre.ordConnected.out (mem_range_self t) (mem_range_self 0) ⟨ht,h.le⟩
      exact h0 s hs
  obtain ⟨i,hi⟩ := sign true
  obtain ⟨j,hj⟩ := sign false
  refine ⟨(i,j),?_⟩
  rintro _ ⟨t,rfl⟩
  exact ⟨hi t,hj t⟩

#print axioms axisAvoidance
end ReversibleQuintics
