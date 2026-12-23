import SquareReduction
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Inverse
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.Deriv
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-! Reparametrization of a nonconstant periodic trajectory by a continuous
nonvanishing speed. The speed may be negative on the entire orbit. -/
noncomputable section
namespace ReversibleQuintics
open QuadraticODE Filter Set
open scoped Topology

theorem clockStrict (f : ℝ → ℝ) (hf : Continuous f) (s t : ℝ) :
    HasStrictDerivAt (fun u => ∫ x in s..u, f x) (f t) t :=
  intervalIntegral.integral_hasStrictDerivAt_right (hf.intervalIntegrable _ _)
    hf.stronglyMeasurable.stronglyMeasurableAtFilter hf.continuousAt

theorem posClock {v : VF} {z : ℝ → Point} {f : ℝ → ℝ} {T : ℝ}
    (ht : 0 < T) (hp : Function.Periodic z T) (hn : ∃ i j, z i ≠ z j)
    (hc : Continuous f) (hf : Function.Periodic f T) (hpos : ∀ t, 0 < f t)
    (hz : ∀ t, HasDerivAt z (f t • v (z t)) t) :
    closedOrbit v (range z) := by
  let τ := fun t => ∫ x in (0:ℝ)..t, f x
  have hd (t) : HasStrictDerivAt τ (f t) t := clockStrict f hc 0 t
  have hm : StrictMono τ := strictMono_of_hasDerivAt_pos (fun t => (hd t).hasDerivAt) hpos
  have hc' : Continuous τ := continuous_iff_continuousAt.mpr fun t => (hd t).hasDerivAt.continuousAt
  have hs : Function.Surjective τ := hc'.surjective
    (hf.tendsto_atTop_intervalIntegral_of_pos' (hc.intervalIntegrable _ _) hpos ht)
    (hf.tendsto_atBot_intervalIntegral_of_pos' (hc.intervalIntegrable _ _) hpos ht)
  let e := Equiv.ofBijective τ ⟨hm.injective,hs⟩
  let g := e.symm
  have hg (x) : τ (g x) = x := e.apply_symm_apply x
  have he (t) : g (τ t) = t := e.symm_apply_apply t
  have hgc (x) : ContinuousAt g x := by
    change map g (𝓝 x) ≤ 𝓝 (g x)
    have hmap := (hd (g x)).map_nhds_eq (hpos _).ne'
    rw [hg] at hmap
    rw [← hmap,map_map, show (g : ℝ → ℝ) ∘ τ = id from funext he, map_id]
  have hgd (t) := HasDerivAt.of_local_left_inverse (hgc t) (hd (g t)).hasDerivAt
    (hpos _).ne' (Eventually.of_forall hg)
  obtain ⟨i,j,hij⟩ := hn
  refine ⟨z ∘ g,?_,⟨τ i,τ j,by simpa [Function.comp_def,he] using hij⟩,⟨τ T,?_,?_⟩,?_⟩
  · intro t
    simpa [Function.comp_def,smul_smul,(hpos (g t)).ne'] using (hz (g t)).scomp t (hgd t)
  · have hzero : τ 0 = 0 := by simp [τ]
    exact hzero ▸ hm ht
  · intro x
    have hh : τ (g x + T) = x + τ T := by
      have h := hf.intervalIntegral_add_eq_add 0 (g x) (fun u v => hc.intervalIntegrable u v)
      rw [zero_add] at h
      exact h.trans (congrArg (· + τ T) (hg x))
    simp only [Function.comp_apply,← hh,he,hp _]
  · ext x
    exact ⟨fun ⟨i,hi⟩ => ⟨g i,hi⟩,fun ⟨i,hi⟩ => ⟨τ i,by simpa [he] using hi⟩⟩

theorem retime {v : VF} {z : ℝ → Point} {f : ℝ → ℝ} {T : ℝ}
    (ht : 0 < T) (hp : Function.Periodic z T) (hn : ∃ i j, z i ≠ z j)
    (hc : Continuous f) (hf : Function.Periodic f T) (hne : ∀ t, f t ≠ 0)
    (hz : ∀ t, HasDerivAt z (f t • v (z t)) t) :
    closedOrbit v (range z) := by
  have hpre := (isPreconnected_range hc).ordConnected
  rcases lt_or_gt_of_ne (hne 0) with h|h
  · have hneg (t) : f t < 0 := by
      by_contra! h'
      obtain ⟨u,hu⟩ := hpre.out (mem_range_self 0) (mem_range_self t) ⟨h.le,h'⟩
      exact hne _ hu
    have he : range z = range (fun t => z (-t)) := by
      ext x
      exact ⟨fun ⟨t,ht'⟩ => ⟨-t,by simpa using ht'⟩,fun ⟨t,ht'⟩ => ⟨-t,ht'⟩⟩
    rw [he]
    apply posClock (f := fun t => -f (-t)) ht
    · intro x
      simp only [neg_add,← sub_eq_add_neg, hp.sub_eq]
    · obtain ⟨i,j,hij⟩ := hn
      exact ⟨-i,-j,by simpa using hij⟩
    · fun_prop
    · intro x
      simp only [neg_add,← sub_eq_add_neg, hf.sub_eq]
    · intro t; exact neg_pos.mpr (hneg _)
    · intro t
      simpa [Function.comp_def] using (hz (-t)).scomp t (hasDerivAt_id' t).neg
  · refine posClock ht hp hn hc hf ?_ hz
    intro t
    by_contra! h'
    obtain ⟨u,hu⟩ := hpre.out (mem_range_self t) (mem_range_self 0) ⟨h',h.le⟩
    exact hne _ hu

#print axioms retime
end ReversibleQuintics
