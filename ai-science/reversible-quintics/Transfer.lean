import Branches
import LocalIsolation

/-!
Preservation of strong isolation under the four signed square branches.
The preimage of a competing orbit under a signed square root is closed.
Its local flow invariance in the open box is enough for the return test.
-/
noncomputable section
namespace ReversibleQuintics
open QuadraticODE Set Filter Metric
open scoped Topology NNReal

theorem sameOrbit {v : VF} (hs : ContDiff ℝ 1 v) {C D : Set Point}
    (hc : closedOrbit v C) (hd : closedOrbit v D) {x : Point} (hx : x ∈ C) (hy : x ∈ D) :
    C = D := by
  obtain ⟨R,hR⟩ := (((orbitCompact hc).union (orbitCompact hd)).image continuous_norm).bddAbove
  obtain ⟨K,hK⟩ := lipBox hs R
  have hm (y) (h : y ∈ C ∪ D) : y ∈ closedBall (0:Point) R := by
    rw [mem_closedBall,dist_zero_right]; exact hR (mem_image_of_mem _ h)
  obtain ⟨f,hf,_,_,rfl⟩ := hc
  obtain ⟨g,hg,_,_,rfl⟩ := hd
  obtain ⟨i,hi⟩ := hx
  obtain ⟨j,hj⟩ := hy
  have he : (fun t => f (t+i)) = (fun t => g (t+j)) :=
    ODE_solution_unique_univ (v:= fun _ => v) (s:= fun _ => closedBall 0 R)
      (fun _ => hK)
      (fun t => ⟨Sol.shift hf i t,hm _ (Or.inl (mem_range_self (t+i)))⟩)
      (fun t => ⟨Sol.shift hg j t,hm _ (Or.inr (mem_range_self (t+j)))⟩)
      (t₀:=0) (by simp [hi,hj])
  ext y
  constructor
  · rintro ⟨t,rfl⟩
    exact ⟨t-i+j,by simpa using (congrFun he (t-i)).symm⟩
  · rintro ⟨t,rfl⟩
    exact ⟨t-j+i,by simpa using congrFun he (t-j)⟩

/-- Two local solutions of the same scaled field agree near a common point.
The scale depends on time and need not be bounded away from zero. -/
theorem scaled_unique {v : VF} (hv : quadratic v) {k : ℝ → ℝ} (hk : Continuous k)
    {f g : ℝ → Point} (he : f 0 = g 0)
    (hf : ∀ᶠ u in 𝓝 (0:ℝ), HasDerivAt f (k u • v (f u)) u)
    (hg : ∀ᶠ u in 𝓝 (0:ℝ), HasDerivAt g (k u • v (g u)) u) :
    f =ᶠ[𝓝 0] g := by
  let R := ‖f 0‖ + 1
  let L : ℝ≥0 := ‖k 0‖₊ + 1
  obtain ⟨K,hK⟩ := lipBox (quad_smooth hv) R
  have hL : ‖k 0‖ < (L:ℝ) := by simp [L]
  have hR : ‖f 0‖ < R := by simp [R]
  have hR' : ‖g 0‖ < R := by rwa [← he]
  refine ODE_solution_unique_of_eventually (v:= fun u x => k u • v x)
    (s := fun _ => closedBall 0 R) (K := L*K) ?_ ?_ ?_ he
  · filter_upwards [hk.norm.continuousAt.eventually_lt_const hL] with t ht
    rw [lipschitzOnWith_iff_dist_le_mul]
    intro x hx y hy
    rw [dist_eq_norm,← smul_sub,norm_smul,NNReal.coe_mul,mul_assoc]
    exact mul_le_mul ht.le (by rw [← dist_eq_norm]; exact hK.dist_le_mul x hx y hy)
      (norm_nonneg _) (by positivity)
  · filter_upwards [hf,hf.self_of_nhds.continuousAt.norm.eventually_lt_const hR] with u hu hb
    exact ⟨hu,by rw [mem_closedBall,dist_zero_right]; exact hb.le⟩
  · filter_upwards [hg,hg.self_of_nhds.continuousAt.norm.eventually_lt_const hR'] with u hu hb
    exact ⟨hu,by rw [mem_closedBall,dist_zero_right]; exact hb.le⟩

theorem follows_lift {a : Point} {v : VF} (hv : quadratic v) (s : SignPair) {C : Set Point}
    (hc : closedOrbit (pull a v) C) : Follows v (box a) (lift a s ⁻¹' C) := by
  intro z t ht hx hz
  obtain ⟨f,hf,_,_,rfl⟩ := hc
  obtain ⟨i,hi⟩ := hx
  let w := fun u => f (u+i)
  have hw : Sol (pull a v) w := Sol.shift hf i
  have he : w 0 = lift a s (z t) := by simpa [w] using hi
  have hs : w 0 ∈ sector s := by rw [he]; exact lift_sector s ht
  let k := speed ∘ w
  have hk : Continuous k := speed_cont.comp hw.cont
  let τ := fun r => (∫ x in (0:ℝ)..r, k x) + t
  have ht0 : τ 0 = t := by simp [τ]
  have hd (r) : HasStrictDerivAt τ (k r) r := (clockStrict k hk 0 r).add_const t
  have hm : map τ (𝓝 0) = 𝓝 t := by
    rw [← ht0]
    exact (hd 0).map_nhds_eq (speed_ne hs)
  have hτ : Tendsto τ (𝓝 0) (𝓝 t) := hm.le
  have heq : square a ∘ w =ᶠ[𝓝 0] z ∘ τ := by
    apply scaled_unique hv hk
    · simp only [Function.comp_apply,he,ht0,square_lift s ht]
    · exact Eventually.of_forall fun u => projection a v (hw u)
    · filter_upwards [hτ.eventually hz] with u hu
      exact hu.scomp u (hd u).hasDerivAt
  rw [← hm, eventually_map]
  filter_upwards [heq,hw.cont.continuousAt.eventually_mem ((sector_open s).mem_nhds hs)]
    with u hu hsec
  change lift a s (z (τ u)) ∈ range f
  change square a (w u) = z (τ u) at hu
  rw [← hu,lift_square a hsec]
  exact mem_range_self (u+i)

/-- Weak isolation downstairs follows from pulling entire competitors back.
Gerko's quadratic isolation theorem upgrades this to pointwise isolation. -/
theorem project_cycle {a : Point} {v : VF} (hv : quadratic v) {s : SignPair} {C : Set Point}
    (hs : C ⊆ sector s) (hc : C ∈ cycles (pull a v)) : square a '' C ∈ visible a v := by
  obtain ⟨F,rfl⟩ := (FourCycles.Field.representable_iff v).mpr hv
  have hb : square a '' C ⊆ box a := by
    rintro _ ⟨x,hx,rfl⟩
    exact square_box a (hs hx)
  refine ⟨(F.mem_cycles_iff_pointIsolated _).mp ?_,fun _ h => hb h⟩
  obtain ⟨hp,U,ho,hu,hi⟩ := hc
  refine ⟨fromQuadrant hp hs,box a ∩ lift a s ⁻¹' U,
    (box_open a).inter (ho.preimage (lift_cont a s)),?_,?_⟩
  · rintro _ ⟨x,hx,rfl⟩
    exact ⟨square_box a (hs hx),show lift a s (square a x) ∈ U by
      rw [lift_square a (hs hx)]; exact hu hx⟩
  · intro E he he'
    have hbox : E ⊆ box a := he'.trans inter_subset_left
    have hl := toQuadrant (v := F.eval) s he hbox
    have hm : (lift a s '' E ∩ U).Nonempty := by
      obtain ⟨z,_,_,_,hz⟩ := he
      have hh : z 0 ∈ E := hz.subset (mem_range_self 0)
      exact ⟨_,mem_image_of_mem _ hh,(he' hh).2⟩
    have eq := hi _ hl hm
    rw [← eq,relift s hbox]

theorem lift_cycle {a : Point} {v : VF} (hv : quadratic v) (s : SignPair)
    {D : Set Point} (hd : D ∈ visible a v) : lift a s '' D ∈ cycles (pull a v) := by
  obtain ⟨F,rfl⟩ := (FourCycles.Field.representable_iff v).mpr hv
  have hbox : D ⊆ box a := fun _ h => hd.2 _ h
  have hweak := (F.mem_cycles_iff_pointIsolated D).mpr hd.1
  obtain ⟨U,ho,hs,hi⟩ := local_isolation hweak (box_open a) hbox
  have hper := toQuadrant s hd.1.1 hbox
  refine ⟨hper,sector s ∩ square a ⁻¹' U,
    (sector_open s).inter (ho.preimage (square_cont a)),?_,?_⟩
  · rintro _ ⟨x,hx,rfl⟩
    exact ⟨lift_sector s (hbox hx),show square a (lift a s x) ∈ U by
      rw [square_lift s (hbox hx)]; exact hs hx⟩
  · rintro E he ⟨y,hy,hsec,hu⟩
    have hclosed := (orbitCompact he).isClosed.preimage (lift_cont a s)
    have hpt : lift a s (square a y) ∈ E := by rw [lift_square a hsec]; exact hy
    obtain ⟨q,hq,hD⟩ := hi _ hclosed (follows_lift hv s he) ⟨square a y,hpt,hu⟩
    exact sameOrbit (pull_smooth a hv) he hper (x:=lift a s q) hq (mem_image_of_mem _ hD)

theorem branchTransfer : BranchTransfer := by
  intro a v hv s C hC
  constructor
  · intro hc
    have hd := project_cycle hv hC hc
    refine ⟨_,hd,?_⟩
    rw [piece_eq s (show square a '' C ⊆ box a from fun _ h => hd.2 _ h),unlift a hC]
  · rintro ⟨D,hd,rfl⟩
    rw [piece_eq s (show D ⊆ box a from fun _ h => hd.2 _ h)]
    exact lift_cycle hv s hd

theorem exact_count (a : Point) (v : VF) (hv : quadratic v) :
    (cycles (pull a v)).encard = 4 * (visible a v).encard :=
  count axisAvoidance branchTransfer a v hv

theorem sharp_from_quadratic (bound : Claim) : SharpSquareBound :=
  sharp_of_claim bound axisAvoidance branchTransfer

#print axioms follows_lift
#print axioms branchTransfer
#print axioms exact_count
#print axioms sharp_from_quadratic
end ReversibleQuintics
