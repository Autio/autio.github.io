import FourCycles.CycleIsolation
import FourCycles.Statement
import Mathlib.Tactic

/-!
Isolation relative to a flow domain. A closed set that locally contains
the trajectories through its points can meet a sufficiently small tube of
an isolated quadratic cycle only by meeting the cycle itself.
-/
noncomputable section
namespace ReversibleQuintics
open Set Filter FourCycles FourCycles.Retention
open scoped Topology

/-- Only the portions of trajectories in V have to belong to E. -/
def Follows (v : Plane → Plane) (V E : Set Plane) : Prop :=
  ∀ (z : ℝ → Plane) (t : ℝ), z t ∈ V → z t ∈ E →
    (∀ᶠ u in 𝓝 t, HasDerivAt z (v (z u)) u) → ∀ᶠ u in 𝓝 t, z u ∈ E

theorem follows_segment {v : Plane → Plane} {V E : Set Plane} (hc : IsClosed E)
    (hf : Follows v V E) {z : ℝ → Plane} {T : ℝ} (ht : 0 ≤ T)
    (hz : ∀ t ∈ Icc 0 T, z t ∈ V ∧ ∀ᶠ u in 𝓝 t, HasDerivAt z (v (z u)) u) :
    z 0 ∈ E ↔ z T ∈ E := by
  let A := z ⁻¹' E
  let B := Icc (0:ℝ) T
  have hcov : B ⊆ interior A ∪ interior Aᶜ := by
    intro t h
    obtain ⟨hv,hd⟩ := hz t h
    by_cases hm : z t ∈ E
    · exact Or.inl (mem_interior_iff_mem_nhds.mpr (hf z t hv hm hd))
    · exact Or.inr (mem_interior_iff_mem_nhds.mpr
        (hd.self_of_nhds.continuousAt.preimage_mem_nhds (hc.isOpen_compl.mem_nhds hm)))
  have he (t u : ℝ) (h1 : t ∈ B) (h2 : u ∈ B) (h3 : z t ∈ E) : z u ∈ E := by
    by_contra hn
    obtain ⟨x,_,ha,hb⟩ := isPreconnected_Icc (interior A) (interior Aᶜ)
      isOpen_interior isOpen_interior hcov
      ⟨t,h1,(hcov h1).resolve_right (fun h => interior_subset h h3)⟩
      ⟨u,h2,(hcov h2).resolve_left (fun h => hn (show u ∈ A from interior_subset h))⟩
    exact interior_subset hb (interior_subset ha)
  exact ⟨he _ _ (left_mem_Icc.mpr ht) (right_mem_Icc.mpr ht),
    he _ _ (right_mem_Icc.mpr ht) (left_mem_Icc.mpr ht)⟩

/-- A nearest intersection of a relatively invariant closed set with an
increasing return map must be fixed. On either side of zero the intermediate
value theorem supplies a closer preimage if the nearest point moves. -/
theorem nearest_zero {P : ℝ → ℝ} {S : Set ℝ} {r : ℝ} (hr : 0 < r)
    (hc : IsClosed S) (hne : (Icc (-r) r ∩ S).Nonempty)
    (hp : ContinuousOn P (Icc (-r) r)) (hm : StrictMonoOn P (Icc (-r) r))
    (h0 : P 0 = 0) (hu : ∀ x ∈ Icc (-r) r, P x = x → x = 0)
    (hi : ∀ x ∈ Icc (-r) r, x ∈ S ↔ P x ∈ S) : (0:ℝ) ∈ S := by
  obtain ⟨x,⟨hx,hs⟩,hmin⟩ := (isCompact_Icc.inter_right hc).exists_isMinOn hne
    continuous_abs.continuousOn
  have hz : (0:ℝ) ∈ Icc (-r) r := ⟨by linarith,hr.le⟩
  have least (y) (hy : y ∈ Icc (-r) r) (hy' : y ∈ S) : |x| ≤ |y| := hmin ⟨hy,hy'⟩
  have hpx : |x| ≤ |P x| := by
    by_contra! h
    have hh := abs_lt.mp (h.trans_le (abs_le.mpr hx))
    exact h.not_ge (least _ ⟨hh.1.le,hh.2.le⟩ ((hi _ hx).mp hs))
  have heq : P x = x := by
    rcases lt_trichotomy x 0 with hn|h|hp'
    · have hneg : P x < 0 := (hm hx hz hn).trans_eq h0
      rw [abs_of_neg hn,abs_of_neg hneg] at hpx
      have hj : Icc x 0 ⊆ Icc (-r) r := Icc_subset_Icc hx.1 hz.2
      obtain ⟨y,hy,he⟩ := intermediate_value_Icc hn.le (hp.mono hj)
        (show x ∈ Icc (P x) (P 0) by rw [h0]; constructor <;> linarith)
      have hl := least y (hj hy) ((hi y (hj hy)).mpr (by rwa [he]))
      rw [abs_of_neg hn,abs_of_nonpos hy.2] at hl
      exact (show y = x by linarith [hy.1]) ▸ he
    · rwa [h]
    · have hpos : 0 < P x := h0.symm.trans_lt (hm hz hx hp')
      rw [abs_of_pos hp',abs_of_pos hpos] at hpx
      have hj : Icc 0 x ⊆ Icc (-r) r := Icc_subset_Icc hz.1 hx.2
      obtain ⟨y,hy,he⟩ := intermediate_value_Icc hp'.le (hp.mono hj)
        (show x ∈ Icc (P 0) (P x) by rw [h0]; exact ⟨hp'.le,hpx⟩)
      have hl := least y (hj hy) ((hi y (hj hy)).mpr (by rwa [he]))
      rw [abs_of_pos hp',abs_of_nonneg hy.1] at hl
      exact (show y = x by linarith [hy.2]) ▸ he
  exact hu x hx heq ▸ hs

variable {F : Field} {Γ V : Set Plane}

/-- Compactness controls a whole orbit segment when both the starting
point and the terminal time move. -/
theorem arc_mem {X : Type} [TopologicalSpace X] {p : X}
    {ψ : X × ℝ → Plane} {τ : X → ℝ} (ht : 0 < τ p) (hc : ContinuousAt τ p)
    (ho : IsOpen V) (ha : ∀ t ∈ Icc 0 (τ p), ContinuousAt ψ (p,t) ∧ ψ (p,t) ∈ V) :
    ∀ᶠ q in 𝓝 p, ∀ t ∈ Icc 0 (τ q), ψ (q,t) ∈ V := by
  have he : ∀ᶠ q in 𝓝 p, ∀ u ∈ Icc (0:ℝ) 1, ψ (q,u*τ q) ∈ V := by
    apply isCompact_Icc.eventually_forall_of_forall_eventually
    intro u hu
    obtain ⟨hd,hm⟩ := ha (u*τ p) ⟨mul_nonneg hu.1 ht.le,mul_le_of_le_one_left ht.le hu.2⟩
    have hg : ContinuousAt (fun z : X × ℝ => (z.1,z.2 * τ z.1)) (p,u) :=
      continuousAt_fst.prodMk (continuousAt_snd.mul (hc.comp_of_eq continuousAt_fst rfl))
    exact hg.eventually (hd.eventually_mem (ho.mem_nhds hm))
  filter_upwards [he,hc.eventually_const_lt ht] with q hq hpos t ht'
  simpa [hpos.ne'] using hq (t / τ q) ⟨div_nonneg ht'.1 hpos.le,(div_le_one hpos).mpr ht'.2⟩

theorem point_transverse (s : Section F Γ) :
    wedge (deriv s.B.point 0) (F.eval (s.B.point 0)) ≠ 0 := by
  rw [(s.B.pointD 0).deriv,s.B.point_zero,← s.vel]
  have h : 0 < wedge s.B.vel s.B.dir := s.B.normal.symm ▸ s.B.norm_pos
  unfold wedge at h ⊢
  linarith

/-- All sufficiently close orbits starting on the section follow a full
return inside V. This transports membership in E even if E exits V elsewhere. -/
theorem return_invariant (s : Section F Γ) (ho : IsOpen V) (hV : Γ ⊆ V) :
    ∀ᶠ x in 𝓝 (0:ℝ), ∀ E : Set Plane, IsClosed E → Follows F.eval V E →
      (s.B.point x ∈ E ↔ s.B.point (s.P (Flow.coefficients F) x) ∈ E) := by
  let c := Flow.coefficients F
  let p := Section.origin F
  have ht : 0 < s.time p := by simpa [p,s.time_origin] using s.pos
  have hb : ∀ᶠ q in 𝓝 p, ∀ t ∈ Icc 0 (s.time q), s.arc q t ∈ V := by
    apply arc_mem (ψ := Function.uncurry s.arc) ht s.analytic_time.continuousAt ho
    intro t h
    change t ∈ Icc 0 (s.time (Section.origin F)) at h
    rw [s.time_origin] at h
    refine ⟨(s.near_regular.self_of_nhds.2 t
      ⟨by linarith [s.flow.pos,h.1],by linarith [s.flow.pos,h.2]⟩).1.continuousAt,?_⟩
    change s.arc (Section.origin F) t ∈ V
    rw [s.arc_origin h]
    exact hV (s.image.subset ⟨t,h,rfl⟩)
  have hc : Tendsto (fun x : ℝ => (c,x)) (𝓝 0) (𝓝 p) :=
    (show ContinuousAt (fun x : ℝ => (c,x)) 0 by fun_prop).tendsto
  have hτ : ∀ᶠ q in 𝓝 p, s.time q ∈ Ioo 0 (s.T+s.flow.δ) :=
    s.analytic_time.continuousAt.eventually_mem (Ioo_mem_nhds ht
      (by change s.time (Section.origin F) < _; rw [s.time_origin]; linarith [s.flow.pos]))
  filter_upwards [hc.eventually hb,hc.eventually s.near_regular,hc.eventually s.near_first,
    hc.eventually hτ] with x hx hreg hh htime E hE hf
  let q := (c,x)
  have he := follows_segment (z := s.arc q) hE hf htime.1.le (by
    intro t h
    refine ⟨hx t h,?_⟩
    filter_upwards [Ioo_mem_nhds (show -s.flow.δ < t by linarith [s.flow.pos,h.1])
      (h.2.trans_lt htime.2)] with u hu
    exact (hreg.2 u hu).2)
  rw [hreg.1,← hh.2.1] at he
  exact he

/-- A trajectory beginning near any chosen point of Γ reaches a short
part of the straight section before leaving V. -/
theorem reach_section (s : Section F Γ) (ho : IsOpen V) (hV : Γ ⊆ V)
    {r : ℝ} (hr : 0 < r) {z : ℝ → Plane} {T : ℝ} (ht : 0 < T)
    (hz : ∀ t ∈ Icc 0 T, HasDerivAt z (F.eval (z t)) t)
    (him : ∀ t, z t ∈ Γ) (he : z T = s.B.point 0) :
    ∀ᶠ y in 𝓝 (z 0), ∀ E : Set Plane, IsClosed E → Follows F.eval V E → y ∈ E →
      ∃ x ∈ Icc (-r) r, s.B.point x ∈ E := by
  obtain ⟨ψ,U,hU,δ,hδ,hbase,hsol⟩ := F.analytic_flow ht.le hz
  have hb := (hsol _ (mem_of_mem_nhds hU)).2
  have hT := hb T ⟨by linarith,by linarith⟩
  have hfix := (hbase T (right_mem_Icc.mpr ht.le)).trans he
  have htrans : wedge (deriv s.B.point 0) (F.eval (ψ (z 0,T))) ≠ 0 := by
    rw [hfix]; exact point_transverse s
  obtain ⟨τ,hτ,hc,hroot,_⟩ := Return.section_root (n:=1) one_ne_zero hT.1.contDiffAt
    (s.B.smooth_point.of_le le_top).contDiffAt hfix hT.2 htrans
  have hc1 : ContinuousAt (fun x => (τ x).1) (z 0) := hc.continuousAt.fst
  have ht0 : 0 < (τ (z 0)).1 := by rw [hτ]; exact ht
  have hstay := arc_mem (p:=z 0) (τ:=fun x => (τ x).1) (ψ:=ψ) ht0 hc1 ho (by
    intro t h
    change t ∈ Icc 0 (τ (z 0)).1 at h
    rw [hτ] at h
    change t ∈ Icc 0 T at h
    exact ⟨(hb t ⟨by linarith [h.1],by linarith [h.2]⟩).1.continuousAt,
      (hbase t h).symm ▸ hV (him t)⟩)
  have hwidth : ∀ᶠ y in 𝓝 (z 0), (τ y).2 ∈ Ioo (-r) r :=
    hc.continuousAt.snd.eventually_mem (by rw [hτ]; exact Ioo_mem_nhds (neg_neg_of_pos hr) hr)
  have htime : ∀ᶠ y in 𝓝 (z 0), (τ y).1 ∈ Ioo 0 (T+δ) :=
    hc1.eventually_mem (by rw [hτ]; exact Ioo_mem_nhds ht (by simp [hδ]))
  filter_upwards [hU,hstay,hwidth,htime,hroot] with y hy hs hw hq hret E hE hf hmem
  have hgo := follows_segment (z := fun t => ψ (y,t)) hE hf hq.1.le (by
    intro t hh
    refine ⟨hs t hh,?_⟩
    filter_upwards [Ioo_mem_nhds (show -δ < t by linarith [hh.1]) (hh.2.trans_lt hq.2)] with u hu
    exact ((hsol y hy).2 u hu).2)
  refine ⟨_,Ioo_subset_Icc_self hw,?_⟩
  rw [← hret]
  exact hgo.mp (by rwa [(hsol y hy).1])

/-- A closed set that follows the flow in V has to meet Γ if it comes
sufficiently close. No invariance is assumed outside V. -/
theorem local_isolation (hc : Γ ∈ F.cycles) (ho : IsOpen V) (hV : Γ ⊆ V) :
    ∃ U : Set Plane, IsOpen U ∧ Γ ⊆ U ∧ ∀ E : Set Plane,
      IsClosed E → Follows F.eval V E → (E ∩ U).Nonempty → (E ∩ Γ).Nonempty := by
  obtain ⟨s⟩ := section_exists hc.1
  let c := Flow.coefficients F
  let P := s.P c
  have hp := s.return_at hc.1
  have h0 : P 0 = 0 := hp.fixed
  have hder : ∀ᶠ x in 𝓝 (0:ℝ), 0 < deriv P x :=
    (hp.smooth.derivWithin (m:=0) (by norm_num)).continuousAt.eventually_const_lt hp.deriv_pos
  have hfix : ∀ᶠ x in 𝓝 (0:ℝ), P x = x → x = 0 := by
    have hu := s.isolated hc
    rw [eventually_nhdsWithin_iff] at hu
    filter_upwards [hu] with x hx he
    by_contra hn
    exact hx hn (sub_eq_zero.mpr he)
  obtain ⟨ε,hε,hball⟩ := Metric.mem_nhds_iff.mp
    (hder.and (hfix.and (return_invariant s ho hV)))
  let r := ε/2
  have hr : 0 < r := half_pos hε
  have hb (x : ℝ) (hx : x ∈ Icc (-r) r) : x ∈ Metric.ball (0:ℝ) ε := by
    rw [Metric.mem_ball, Real.dist_eq,sub_zero]
    exact (abs_le.mpr hx).trans_lt (half_lt_self hε)
  have hcont : ContinuousOn P (Icc (-r) r) := fun x hx =>
    (differentiableAt_of_deriv_ne_zero (hball (hb x hx)).1.ne').continuousAt.continuousWithinAt
  have hmono := strictMonoOn_of_deriv_pos (convex_Icc (-r) r) hcont
    (fun x hx => (hball (hb x (interior_subset hx))).1)
  let W := {y : Plane | ∀ E : Set Plane, IsClosed E → Follows F.eval V E → y ∈ E →
    ∃ x ∈ Icc (-r) r, s.B.point x ∈ E}
  refine ⟨interior W,isOpen_interior,?_,?_⟩
  · have hs : s.B.point 0 ∈ Γ := by rw [s.B.point_zero]; exact s.pt_mem
    have hall : ∀ y ∈ Γ, W ∈ 𝓝 y := by
      obtain ⟨z,hz,_,⟨T,ht,hp'⟩,he⟩ := hc.1
      intro y hy
      have hB : s.B.point 0 ∈ range z := he.symm.subset hs
      obtain ⟨u,rfl⟩ := (show y ∈ range z from he.symm.subset hy)
      rw [← hp'.image_Ioc ht u] at hB
      obtain ⟨t,htt,hit⟩ := hB
      have reach := reach_section s ho hV hr (z := fun a => z (a+u))
        (sub_pos.mpr htt.1) (fun a _ => hz.shift u a)
        (fun a => he.subset (mem_range_self (a+u))) (by simpa using hit)
      simpa only [zero_add] using! reach
    exact fun y hy => mem_interior_iff_mem_nhds.mpr (hall y hy)
  · rintro E hE hf ⟨y,hy,hw⟩
    obtain ⟨x,hx,he⟩ := (show y ∈ W from interior_subset hw) E hE hf hy
    have hpt : s.B.point 0 ∈ E := nearest_zero (S := s.B.point ⁻¹' E)
      hr (hE.preimage s.B.smooth_point.continuous) ⟨x,hx,he⟩ hcont hmono h0
      (fun a ha => (hball (hb a ha)).2.1) (fun a ha => (hball (hb a ha)).2.2 E hE hf)
    exact ⟨_,hpt,by rw [s.B.point_zero]; exact s.pt_mem⟩

#print axioms local_isolation
end ReversibleQuintics
