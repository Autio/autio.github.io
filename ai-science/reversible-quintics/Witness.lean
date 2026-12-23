import ReversibleQuintics

/-!
# A specified rational quintic with sixteen limit cycles

The coordinate order is (u,v) = (y_Shi,x_Shi). We retain the bounds
on the curves in the annuli and polygon of Gerko's lower-bound proof.
The barrier and retiming steps follow FourCycles.StarCycles and
FourCycles.Shi, and the translated orbit uses FourCycles.FourLower.
-/
noncomputable section
namespace ReversibleQuintics
open QuadraticODE FourCycles Set
open FourCycles.Barriers

/-- Vary only the first offset. -/
def shiFamily (c : ℝ) : VF := pull (c, -20000001) Shi.field.eval

theorem shi_quadratic : quadratic Shi.field.eval :=
  (FourCycles.Field.representable_iff _).mp ⟨Shi.field,rfl⟩

/-- Coordinates and constants in the order used in the paper. -/
theorem example16_eq (x y : ℝ) :
    example16 (x,y) =
      let u := x^2 - 1
      let v := y^2 - 20000001
      let ν : ℝ := -(1/10^336)
      let a : ℝ := 5 - 1/10^56
      let b : ℝ := 25 - 9*(1/10^56) + 8*(1/10^168)
      (y * (v*(1+v-b*u) - ν*u*(u-1)), x * (u*(u-1) + (ν+a*u)*v - 10*v^2)) := by
  have hn : Shi.ν = -(1/10^336) := by
    simp only [Shi.ν, ← pow_mul, Nat.reduceMul]
  simp only [example16, pull, square, Shi.eval, Shi.Y, Shi.X, hn, Shi.a, Shi.b,
    Shi.δ, Shi.ε, sub_eq_add_neg]

/-- Small enough to separate these curves from the translated polygon. -/
def nearOrigin : Set Orbit :=
  {C | C ∈ Shi.field.cycles ∧ ∀ z ∈ C, |z.1| < 1/100 ∧ |z.2| < 1/100}

def farFromOrigin (C : Orbit) : Prop :=
  ∀ z ∈ C, 3/100 ≤ z.1 ∧ -20000000 ≤ z.2

private theorem barrier_signs (j : ℕ) (hj : j ≤ 3) :
    song.Outward ((-1)*(-1)^j) (level 3 j) := by
  interval_cases j
  · simpa [level] using song_oval1
  · simpa [level] using song_oval2
  · simpa [level] using song_oval3
  · simpa [level, show (-1:ℝ)^3 = -1 by norm_num] using song_oval4

/-- Retain both the size bound and the disjoint open band for each curve. -/
private theorem band_cycle (i : Fin 3) :
    ∃ C ∈ nearOrigin, ∀ z ∈ C,
      song.P z.1 z.2 ∈ Ioo ((level 3 i)^2) ((level 3 (i.val+1))^2) := by
  have ho := barrier_signs (i.val+1) i.isLt
  rw [pow_succ,mul_neg_one,mul_neg] at ho
  have hs : (-1:ℝ)*(-1)^i.val ≠ 0 := mul_ne_zero (by norm_num) (pow_ne_zero _ (by norm_num))
  obtain ⟨C,hC,hband⟩ := song.nest_in_annulus song_good hs
    (level_pos 3 i) (level_order i.isLt) (level_bound i.isLt) (barrier_signs i i.isLt.le) ho
  have h := (song.retime _ hs).nest hC
  change id '' C ∈ (song.field 1).nest 0 at h
  rw [image_id, Shi.exact_jet] at h
  refine ⟨C,⟨h.1,?_⟩,fun _ hz => (hband hz).2⟩
  intro z hz
  have ha := song.axes z.1 z.2 song_good (Real.sqrt_nonneg _) (song.radius_sq song_good z.1 z.2)
  have hr := (hband hz).1.trans (show Data.R < 1/100 by norm_num [Data.R])
  exact ⟨ha.1.trans_lt hr,ha.2.1.trans_lt hr⟩

theorem three_near : 3 ≤ nearOrigin.encard := by
  choose f hf hsub using band_cycle
  have hd (i j : Fin 3) (hij : i < j) : f i ≠ f j := by
    intro he
    obtain ⟨z,hz⟩ : (f i).Nonempty := by
      obtain ⟨z,_,_,_,hz⟩ := (hf i).1.1
      exact ⟨z 0,hz ▸ mem_range_self 0⟩
    have h1 := (hsub i z hz).2
    have h2 := (hsub j z (he ▸ hz)).1
    have hle := level_mono 3 (show i.val+1 ≤ j.val from hij)
    exact (h2.trans h1).not_ge (pow_le_pow_left₀ (level_pos 3 (i.val+1)).le hle 2)
  have hi : Function.Injective f := by
    intro i j he
    rcases lt_trichotomy i j with hh|hh|hh
    · exact (hd i j hh he).elim
    · exact hh
    · exact (hd j i hh he.symm).elim
  simpa using hi.encard_range.symm.le.trans (encard_le_encard (range_subset_iff.mpr hf))

open FourCycles.Shi in
theorem one_far : ∃ D ∈ Shi.field.cycles, farFromOrigin D := by
  obtain ⟨C,hC,hs⟩ := FourCycles.Rotation.cycle_of_section compact_K turns inward shifted_zero
    (by norm_num [r]) (by norm_num [r,roof]) section_left section_right
  refine ⟨translate.map '' C, translate.cycle hC, ?_⟩
  rintro _ ⟨z,hz,rfl⟩
  have hk : z ∈ K := interior_subset (hs hz)
  have hl := hk .left
  change 3/100 ≤ 1 + z.1 ∧ -20000000 ≤ 0 + z.2
  refine ⟨floor_bound hk,?_⟩
  simp only [g,wall] at hl
  linarith

theorem shi_four : (cycles Shi.field.eval).encard = 4 := by
  apply le_antisymm (Palomar.bound.1 _ shi_quadratic).2.1
  rw [cycles_eq]
  exact Shi.four_cycles

/-- No fifth orbit can lie outside the four enclosures. -/
theorem shi_decomposition :
    ∃ D, farFromOrigin D ∧ cycles Shi.field.eval = insert D nearOrigin := by
  obtain ⟨D,hD,hfar⟩ := one_far
  have hd : D ∉ nearOrigin := by
    intro h
    obtain ⟨z,_,_,_,hz⟩ := hD.1
    have hm : z 0 ∈ D := hz.subset (mem_range_self 0)
    have h1 := (hfar _ hm).1
    have h2 := (abs_lt.mp (h.2 _ hm).1).2
    linarith
  have hf : (cycles Shi.field.eval).Finite :=
    Set.finite_of_encard_le_coe (k := 4) (by rw [shi_four]; norm_num)
  refine ⟨D,hfar,(hf.eq_of_subset_of_encard_le' ?_ ?_).symm⟩
  · rw [cycles_eq]
    exact insert_subset hD (fun _ h => h.1)
  · rw [shi_four,encard_insert_of_notMem hd]
    exact (show (4:ℕ∞) ≤ 3 + 1 by norm_num).trans (add_le_add three_near (le_refl 1))

theorem shi_visible : visible (-1,-20000001) Shi.field.eval = cycles Shi.field.eval := by
  obtain ⟨D,hfar,hall⟩ := shi_decomposition
  refine Subset.antisymm (fun _ h => h.1) ?_
  intro C hc
  refine ⟨hc,?_⟩
  intro z hz
  change -1 < z.1 ∧ -20000001 < z.2
  rw [hall,mem_insert_iff] at hc
  rcases hc with rfl | hn
  · obtain ⟨h1,h2⟩ := hfar z hz
    constructor <;> linarith
  · obtain ⟨h1,h2⟩ := hn.2 z hz
    constructor <;> linarith [(abs_lt.mp h1).1,(abs_lt.mp h2).1]

/-- The particular field with the coefficients printed in the note. -/
theorem example16_count : (cycles example16).encard = 16 := by
  rw [example16,exact_count _ _ shi_quadratic,shi_visible,shi_four]
  norm_num

#print axioms example16_eq
#print axioms shi_decomposition
#print axioms example16_count

/-! ## Moving the vertical cut

At a leftmost point of a periodic trajectory the horizontal speed
vanishes. On the small square, Shi.Y has at most one zero in v for
a given u. Thus distinct cycles there have different left endpoints.
The fourth cycle is already separated by the polygon bound.
-/

def leftEdge (C : Orbit) : ℝ := sInf (Prod.fst '' C)

theorem left_point {C : Orbit} (hc : C ∈ cycles Shi.field.eval) :
    ∃ z ∈ C, z.1 = leftEdge C ∧ Shi.Y z.2 z.1 = 0 ∧ ∀ w ∈ C, z.1 ≤ w.1 := by
  have hk := orbitCompact hc.1
  obtain ⟨f,hf,_,_,rfl⟩ := hc.1
  obtain ⟨_,⟨t,rfl⟩,hm⟩ := hk.exists_isMinOn (range_nonempty f) continuous_fst.continuousOn
  have hl : IsLeast (Prod.fst '' range f) (f t).1 := by
    refine ⟨mem_image_of_mem _ (mem_range_self t),?_⟩
    rintro _ ⟨w,hw,rfl⟩
    exact hm hw
  have he : IsLocalMin (fun s => (f s).1) t :=
    Filter.Eventually.of_forall fun s => hm (mem_range_self s)
  have hz := he.hasDerivAt_eq_zero (hf t).fst
  rw [Shi.eval] at hz
  exact ⟨f t,mem_range_self t,hl.csInf_eq.symm,hz,fun w hw => hm hw⟩

private theorem near_unique {C D : Orbit} (hc : C ∈ cycles Shi.field.eval)
    (hd : D ∈ cycles Shi.field.eval) (hC : C ∈ nearOrigin) (hD : D ∈ nearOrigin)
    (he : leftEdge C = leftEdge D) : C = D := by
  obtain ⟨z,hz,ez,hz0,_⟩ := left_point hc
  obtain ⟨w,hw,ew,hw0,_⟩ := left_point hd
  have hu : z.1 = w.1 := ez.trans (he.trans ew.symm)
  rw [← hu] at hw0
  have hp : 0 < 1 + z.2 + w.2 - Shi.b*z.1 := by
    obtain ⟨_,_,_,_,hb,hb'⟩ := Shi.coeff_bounds
    obtain ⟨hx,hy⟩ := hC.2 z hz
    have hz' := (abs_lt.mp hy).1
    have hw' := (abs_lt.mp (hD.2 w hw).2).1
    have hmul := mul_le_mul_of_nonneg_left (abs_lt.mp hx).2.le (show 0 ≤ Shi.b by linarith)
    linarith
  have heq : (z.2 - w.2) * (1 + z.2 + w.2 - Shi.b*z.1) = 0 := by
    unfold Shi.Y at hz0 hw0
    linear_combination hz0 - hw0
  have hzw := Prod.ext hu (sub_eq_zero.mp ((mul_eq_zero.mp heq).resolve_right hp.ne'))
  exact sameOrbit (quad_smooth shi_quadratic) hc.1 hd.1 hz (hzw.symm ▸ hw)

theorem left_injective : InjOn leftEdge (cycles Shi.field.eval) := by
  obtain ⟨B,hB,hall⟩ := shi_decomposition
  have apart (C : Orbit) (hc : C ∈ nearOrigin) : leftEdge C < leftEdge B := by
    obtain ⟨z,hz,ez,_,_⟩ := left_point (show C ∈ cycles Shi.field.eval by rw [hall,mem_insert_iff]; exact Or.inr hc)
    obtain ⟨w,hw,ew,_,_⟩ := left_point (show B ∈ cycles Shi.field.eval by rw [hall,mem_insert_iff]; exact Or.inl rfl)
    rw [← ez,← ew]
    linarith [(abs_lt.mp (hc.2 _ hz).1).2,(hB _ hw).1]
  intro C hc D hd he
  have hc' := hall.subset hc
  have hd' := hall.subset hd
  rcases mem_insert_iff.mp hc' with rfl | hn
  · rcases mem_insert_iff.mp hd' with rfl | hn'
    · rfl
    · exact ((apart _ hn').ne he.symm).elim
  · rcases mem_insert_iff.mp hd' with rfl | hn'
    · exact ((apart _ hn).ne he).elim
    · exact near_unique hc hd hn hn' he

/-- All four curves clear the fixed horizontal boundary. -/
theorem shi_cut (c : ℝ) : visible (c,-20000001) Shi.field.eval =
    {C ∈ cycles Shi.field.eval | c < leftEdge C} := by
  ext C
  constructor
  · rintro ⟨hc,h⟩
    obtain ⟨z,hz,ez,_,_⟩ := left_point hc
    exact ⟨hc,ez ▸ (show c < z.1 from (h z hz).1)⟩
  · rintro ⟨hc,h⟩
    obtain ⟨z,hz,ez,_,hmin⟩ := left_point hc
    have hv := shi_visible.symm.subset hc
    exact ⟨hc,fun w hw => ⟨h.trans_le (ez ▸ hmin w hw), (hv.2 w hw).2⟩⟩

/-- All four transition values, without taking any numerical approximations.
At a transition the touching curve is excluded by the strict inequality. -/
theorem shi_staircase :
    ∃ T : Set ℝ, T.encard = 4 ∧ ∀ c : ℝ,
      (cycles (shiFamily c)).encard = 4 * (T ∩ Ioi c).encard := by
  refine ⟨leftEdge '' cycles Shi.field.eval, left_injective.encard_image.trans shi_four, ?_⟩
  intro c
  have he : leftEdge '' visible (c,-20000001) Shi.field.eval =
      (leftEdge '' cycles Shi.field.eval) ∩ Ioi c := by
    rw [shi_cut]
    ext x
    constructor
    · rintro ⟨C,⟨hc,hm⟩,rfl⟩
      exact ⟨mem_image_of_mem _ hc,hm⟩
    · rintro ⟨⟨C,hc,rfl⟩,hm⟩
      exact ⟨C,⟨hc,hm⟩,rfl⟩
  have hi : InjOn leftEdge (visible (c,-20000001) Shi.field.eval) :=
    left_injective.mono (fun _ h => h.1)
  rw [shiFamily,exact_count _ _ shi_quadratic,← he,hi.encard_image]

/-- Two explicit rational cuts, 1/100 and 2/100, bracket a four-cycle interval. -/
theorem shi_four_interval (c : ℝ) (hc : c ∈ Icc (1/100:ℝ) (2/100)) :
    (cycles (shiFamily c)).encard = 4 := by
  obtain ⟨B,hB,hall⟩ := shi_decomposition
  have he : visible (c,-20000001) Shi.field.eval = {B} := by
    apply Subset.antisymm
    · rintro C ⟨hC,hv⟩
      rcases mem_insert_iff.mp (hall.subset hC) with h | h
      · exact mem_singleton_iff.mpr h
      · obtain ⟨f,_,_,_,hf⟩ := hC.1
        have hm : f 0 ∈ C := hf.subset (mem_range_self 0)
        have h1 : c < (f 0).1 := (hv _ hm).1
        exact ((abs_lt.mp (h.2 _ hm).1).2.not_ge (hc.1.trans h1.le)).elim
    · refine singleton_subset_iff.mpr ⟨hall.symm.subset (mem_insert _ _),?_⟩
      intro z hz
      obtain ⟨h1,h2⟩ := hB _ hz
      change c < z.1 ∧ -20000001 < z.2
      constructor <;> linarith [hc.2]
  rw [shiFamily,exact_count _ _ shi_quadratic,he,encard_singleton,mul_one]

/-- A rational upper endpoint still strictly below every surviving threshold. -/
private theorem rational_gap {S : Set ℝ} (hf : S.Finite) (c : ℝ) (h : ∀ x ∈ S, c < x) :
    ∃ d : ℚ, c < (d:ℝ) ∧ ∀ x ∈ S, (d:ℝ) < x := by
  by_cases hn : S.Nonempty
  · obtain ⟨x,hx,hm⟩ := hf.isCompact.exists_isMinOn hn continuous_id.continuousOn
    obtain ⟨d,h1,h2⟩ := exists_rat_btwn (h x hx)
    exact ⟨d,h1,fun y hy => h2.trans_le (hm hy)⟩
  · obtain ⟨d,hd,_⟩ := exists_rat_btwn (lt_add_one c)
    exact ⟨d,hd,fun x hx => (hn ⟨x,hx⟩).elim⟩

def selected (c : ℝ) : Set Orbit := {C ∈ cycles Shi.field.eval | c < leftEdge C}

private theorem next_cut (c : ℝ) (n : ℕ) (hn : (selected c).encard = ↑(n+1 : ℕ)) :
    ∃ d : ℚ, c < (d:ℝ) ∧ (selected d).encard = ↑n := by
  have hf := finite_of_encard_eq_coe hn
  have hp : (selected c).Nonempty := encard_pos.mp (by rw [hn]; positivity)
  obtain ⟨_,⟨C,hC,rfl⟩,hm⟩ :=
    (hf.image leftEdge).isCompact.exists_isMinOn (hp.image leftEdge) continuous_id.continuousOn
  let T := selected c \ {C}
  have ht : T.Finite := hf.subset sdiff_subset
  have habove : ∀ x ∈ leftEdge '' T, leftEdge C < x := by
    rintro _ ⟨D,hD,rfl⟩
    have hle : leftEdge C ≤ leftEdge D := hm (mem_image_of_mem _ hD.1)
    exact lt_of_le_of_ne hle fun e => hD.2 (mem_singleton_iff.mpr (left_injective hC.1 hD.1.1 e).symm)
  obtain ⟨d,h1,h2⟩ := rational_gap (ht.image leftEdge) _ habove
  have hcd := hC.2.trans h1
  have he : selected d = T := by
    ext D
    constructor
    · rintro ⟨hd,h⟩
      refine ⟨⟨hd,hcd.trans h⟩,?_⟩
      intro heq
      have he := mem_singleton_iff.mp heq
      exact h1.not_ge (show (d:ℝ) ≤ leftEdge C by rw [← he]; exact h.le)
    · intro hd
      exact ⟨hd.1.1,h2 _ (mem_image_of_mem _ hd)⟩
  refine ⟨d,hcd,?_⟩
  rw [he]
  unfold T
  rw [encard_sdiff (singleton_subset_iff.mpr hC)
    (finite_singleton C),hn,encard_singleton]
  have hsub := (ENat.natCast_sub (n+1) 1).symm
  rw [Nat.add_sub_cancel] at hsub
  simpa only [Nat.cast_one] using hsub

/-- Every intermediate number of quadratic cycles occurs at a rational cut. -/
theorem selected_count (n : ℕ) (hn : n ≤ 4) : ∃ c : ℚ, (selected c).encard = ↑n := by
  have base : (selected (-1)).encard = 4 := by
    change {C ∈ cycles Shi.field.eval | -1 < leftEdge C}.encard = 4
    rw [← shi_cut,shi_visible,shi_four]
  obtain ⟨c3,_,h3⟩ := next_cut (-1) 3 (by simpa using base)
  obtain ⟨c2,_,h2⟩ := next_cut c3 2 h3
  obtain ⟨c1,_,h1⟩ := next_cut c2 1 h2
  obtain ⟨c0,_,h0⟩ := next_cut c1 0 h1
  interval_cases n
  · exact ⟨c0,h0⟩
  · exact ⟨c1,h1⟩
  · exact ⟨c2,h2⟩
  · exact ⟨c3,h3⟩
  · exact ⟨-1,by simpa using base⟩

/-- Each total persists on a nondegenerate interval with rational endpoints. -/
theorem shi_intervals (n : ℕ) (hn : n ≤ 4) :
    ∃ a b : ℚ, a < b ∧ ∀ c ∈ Icc (a:ℝ) (b:ℝ),
      (cycles (shiFamily c)).encard = 4 * (n:ℕ∞) := by
  obtain ⟨a,ha⟩ := selected_count n hn
  have hf := finite_of_encard_eq_coe ha
  obtain ⟨b,hb,hgap⟩ := rational_gap (hf.image leftEdge) a (by
    rintro _ ⟨C,hC,rfl⟩
    exact hC.2)
  refine ⟨a,b,by exact_mod_cast hb,?_⟩
  intro c hc
  have he : visible (c,-20000001) Shi.field.eval = selected a := by
    rw [shi_cut]
    exact Subset.antisymm (fun _ h => ⟨h.1,hc.1.trans_lt h.2⟩)
      (fun C h => ⟨h.1,hc.2.trans_lt (hgap _ (mem_image_of_mem _ h))⟩)
  rw [shiFamily,exact_count _ _ shi_quadratic,he,ha]

/-- Every count for the entire square family occurs already along this rational line. -/
theorem square_spectrum (a : Point) (v : VF) (hv : quadratic v) :
    ∃ q : ℚ, (cycles (pull a v)).encard = (cycles (shiFamily q)).encard := by
  have h4 : (visible a v).encard ≤ 4 :=
    (encard_le_encard (show visible a v ⊆ cycles v from fun _ h => h.1)).trans
      (Palomar.bound.1 _ hv).2.1
  have hf := finite_of_encard_le_coe (s := visible a v) (k := 4) (by simpa using h4)
  obtain ⟨n,hn⟩ := hf.exists_encard_eq_coe
  rw [hn] at h4
  obtain ⟨q,r,hqr,h⟩ := shi_intervals n (by exact_mod_cast h4)
  have hle : (q:ℝ) ≤ (r:ℝ) := by exact_mod_cast hqr.le
  exact ⟨q,by rw [exact_count _ _ hv,hn,h q (left_mem_Icc.mpr hle)]⟩

#print axioms left_injective
#print axioms shi_staircase
#print axioms shi_four_interval
#print axioms shi_intervals
#print axioms square_spectrum
end ReversibleQuintics
