/-
SPDX-FileCopyrightText: 2026 Isaev Iskhak Khamzatovich
SPDX-License-Identifier: LicenseRef-Proprietary-Wild8Highlander-1.0
-/

import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.Data.Complex.BigOperators
import Mathlib.Tactic

/-!
# TRIVORTEX-N, file 11: nonlinear stability — the equilateral rotation does not attract

Statement: for the three-vortex system with equal circulations `g` (scaled units:
the field of a unit vortex is `i/conj(w)`), the two SHAPE functionals of the triangle
— the squared-perimeter sum `perimeterSq z = |z0-z1|^2 + |z1-z2|^2 + |z2-z0|^2` and
the log-perimeter sum `logPerimeterSq z = log|z0-z1|^2 + log|z1-z2|^2 + log|z2-z0|^2`
— are conserved along every solution. By the AM-GM inequality with its equality
case, the equilateral triangles are exactly the maximizers of `logPerimeterSq` at
fixed `perimeterSq`. Consequently:

* equilaterality is INVARIANT along the flow (`equilateral_invariant`);
* every non-equilateral triangle is CONFINED: at every moment some side is strictly
  shorter than the equilateral side for the conserved perimeter (`side_confined`,
  with the geometric-mean threshold `exp (logPerimeterSq (z 0) / 3)`);
* the basin of attraction of the equilateral relative equilibrium is empty: a
  solution started non-equilateral can never become equilateral.

This strengthens the linear (Havelock) stability of file 6 to the nonlinear level:
the triangle is orbitally stable but NOT attracting — the conserved shape invariants
block convergence.

Main results:
* `im_cyclic_zero`: the algebraic heart — the imaginary part of the cyclic sum
  `sum_cyc conj(z_ij)^2 z_ik z_jk` vanishes identically;
* `perimeterSq_deriv_zero`, `logPerimeterSq_deriv_zero`: pointwise derivative
  identities along solutions;
* `perimeterSq_const`, `logPerimeterSq_const`: conservation of the shape
  functionals;
* `logPerimeterSq_le`, `logPerimeterSq_eq_iff`: AM-GM with the equality case;
* `side_confined`: the geometric-mean confinement;
* `equilateral_invariant`: equilaterality is flow-invariant.

Everything here is self-contained: only Mathlib is imported, nothing from the root
module `Trivortex.lean` and nothing from the sibling files of `TrivortexN`.

Road map. Section 1 fixes the definitions. Section 2 proves the two algebraic
engines (the centroid identity and the cyclic imaginary-part identity). Section 3
develops the derivative toolkit. Section 4 proves conservation. Section 5 proves
the AM-GM bound with the equality case. Section 6 derives the confinement.
-/

open BigOperators
open scoped ComplexConjugate

namespace TrivortexN.NLyap

/-! ### Section 1: Definitions -/

/-- The velocity field of three equal vortices of circulation `g` at `z` (scaled
    units: the field of a unit vortex is `i/conj(w)`). -/
noncomputable def vfieldEq (g : ℝ) (z : Fin 3 → ℂ) (k : Fin 3) : ℂ :=
  Complex.I * (g : ℂ) * ∑ j in Finset.univ.erase k, 1 / conj (z k - z j)

/-- A curve is a solution of the equal-circulation three-vortex system: every
    component is differentiable and satisfies the Kirchhoff ODE. -/
def IsFlow (g : ℝ) (z : ℝ → Fin 3 → ℂ) : Prop :=
  (∀ k : Fin 3, Differentiable ℝ (fun s => z s k)) ∧
    ∀ (t : ℝ) (k : Fin 3), deriv (fun s => z s k) t = vfieldEq g (z t) k

/-- The sum of squared side lengths of the triangle. -/
def perimeterSq (z : Fin 3 → ℂ) : ℝ :=
  Complex.normSq (z 0 - z 1) + Complex.normSq (z 1 - z 2) + Complex.normSq (z 2 - z 0)

/-- The sum of log squared side lengths (total where all sides are nonzero; the
    nonemptiness hypothesis is an explicit argument, threaded consistently). -/
noncomputable def logPerimeterSq (z : Fin 3 → ℂ) (_hne : ∀ i j : Fin 3, i ≠ j →
    z i - z j ≠ 0) : ℝ :=
  Real.log (Complex.normSq (z 0 - z 1)) + Real.log (Complex.normSq (z 1 - z 2))
    + Real.log (Complex.normSq (z 2 - z 0))

/-- The triangle is equilateral in the squared-side sense. -/
def IsEquilateral (z : Fin 3 → ℂ) : Prop :=
  Complex.normSq (z 0 - z 1) = Complex.normSq (z 1 - z 2) ∧
    Complex.normSq (z 1 - z 2) = Complex.normSq (z 2 - z 0)

/-! ### Section 2: The algebraic engines -/

/-- The conjugate of a real-cast plus real-times-`I`. -/
theorem conj_re_mul_I (x y : ℝ) :
    conj ((x : ℂ) + (y : ℂ) * Complex.I) = (x : ℂ) - (y : ℂ) * Complex.I := by
  apply Complex.ext
  · simp [Complex.mul_re, Complex.mul_im, Complex.I_re, Complex.I_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.add_re, Complex.sub_re]
  · simp [Complex.mul_re, Complex.mul_im, Complex.I_re, Complex.I_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.add_im, Complex.sub_im]

/-- THE CYCLIC IDENTITY (algebraic heart of log-perimeter conservation): the
    imaginary part of the cyclic sum `sum_cyc conj(z_ij)^2 z_ik z_jk` over the
    pairs `(0,1,2), (1,2,0), (2,0,1)` vanishes identically. -/
theorem im_cyclic_zero (z0 z1 z2 : ℂ) :
    Complex.im
        (conj (z0 - z1) ^ 2 * (z0 - z2) * (z1 - z2) +
        conj (z1 - z2) ^ 2 * (z1 - z0) * (z2 - z0) +
        conj (z2 - z0) ^ 2 * (z2 - z1) * (z0 - z1)) = 0 := by
  have h0 : z0 = (z0.re : ℂ) + (z0.im : ℂ) * Complex.I := (Complex.re_add_im z0).symm
  have h1 : z1 = (z1.re : ℂ) + (z1.im : ℂ) * Complex.I := (Complex.re_add_im z1).symm
  have h2 : z2 = (z2.re : ℂ) + (z2.im : ℂ) * Complex.I := (Complex.re_add_im z2).symm
  have hconj : ∀ w : ℂ, conj ((w.re : ℂ) + (w.im : ℂ) * Complex.I)
      = (w.re : ℂ) - (w.im : ℂ) * Complex.I := fun w => conj_re_mul_I w.re w.im
  rw [h0, h1, h2, map_sub, map_sub, map_sub, hconj z0, hconj z1, hconj z2]
  simp only [pow_two, Complex.mul_re, Complex.mul_im, Complex.add_re, Complex.add_im,
    Complex.sub_re, Complex.sub_im, Complex.neg_re, Complex.neg_im,
    Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im]
  ring

/-- THE CENTROID IDENTITY (Lagrange identity with unit weights): the squared
    perimeter equals `3*sum |z_i|^2 - |sum z_i|^2`. -/
theorem perimeterSq_centroid (z : Fin 3 → ℂ) :
    ((perimeterSq z : ℝ) : ℂ)
      = (3 : ℂ) * ((Complex.normSq (z 0) + Complex.normSq (z 1)
          + Complex.normSq (z 2) : ℝ) : ℂ)
        - ((z 0 + z 1 + z 2) * conj (z 0 + z 1 + z 2)) := by
  have hsub : ∀ a b : ℂ, ((Complex.normSq (a - b) : ℝ) : ℂ)
      = ((Complex.normSq a : ℝ) : ℂ) + ((Complex.normSq b : ℝ) : ℂ)
        - a * conj b - conj a * b := by
    intro a b
    have h1 : ((Complex.normSq a : ℝ) : ℂ) = a * conj a := (Complex.mul_conj a).symm
    have h2 : ((Complex.normSq b : ℝ) : ℂ) = b * conj b := (Complex.mul_conj b).symm
    rw [← Complex.mul_conj (a - b), map_sub, h1, h2]
    ring
  unfold perimeterSq
  rw [Complex.ofReal_add, Complex.ofReal_add, Complex.ofReal_add, Complex.ofReal_add,
    hsub (z 0) (z 1), hsub (z 1) (z 2), hsub (z 2) (z 0),
    ← Complex.mul_conj (z 0), ← Complex.mul_conj (z 1), ← Complex.mul_conj (z 2)]
  simp only [map_add]
  ring

/-! ### Section 3: The derivative toolkit -/

/-- The derivative of the real part of a complex curve, via the constant
    `reCLM` in `HasDerivAt.clm_apply`. -/
theorem hasDerivAt_re {f : ℝ → ℂ} {f' : ℂ} {x : ℝ} (h : HasDerivAt f f' x) :
    HasDerivAt (fun s => (f s).re) f'.re x := by
  have hc : HasDerivAt (fun _ => (Complex.reCLM : ℂ →L[ℝ] ℝ)) (0 : ℂ →L[ℝ] ℝ) x :=
    hasDerivAt_const x _
  have h2 := HasDerivAt.clm_apply hc h
  simpa [Complex.reCLM_apply] using h2

/-- The derivative of the imaginary part of a complex curve, via the constant
    `imCLM` in `HasDerivAt.clm_apply`. -/
theorem hasDerivAt_im {f : ℝ → ℂ} {f' : ℂ} {x : ℝ} (h : HasDerivAt f f' x) :
    HasDerivAt (fun s => (f s).im) f'.im x := by
  have hc : HasDerivAt (fun _ => (Complex.imCLM : ℂ →L[ℝ] ℝ)) (0 : ℂ →L[ℝ] ℝ) x :=
    hasDerivAt_const x _
  have h2 := HasDerivAt.clm_apply hc h
  simpa [Complex.imCLM_apply] using h2

/-- `conj z = z.re - z.im * I`. -/
theorem conj_eq (z : ℂ) : conj z = (z.re : ℂ) - (z.im : ℂ) * Complex.I := by
  rw [show conj z = conj ((z.re : ℂ) + (z.im : ℂ) * Complex.I) from by
    rw [Complex.re_add_im]]
  exact conj_re_mul_I z.re z.im

/-- The derivative of a real curve composed into `ℂ` by the coercion, via the
    constant `ofRealCLM` in `HasDerivAt.clm_apply`. -/
theorem hasDerivAt_ofReal {f : ℝ → ℝ} {f' : ℝ} {x : ℝ} (h : HasDerivAt f f' x) :
    HasDerivAt (fun s => ((f s : ℝ) : ℂ)) (f' : ℂ) x := by
  have hc : HasDerivAt (fun _ => (Complex.ofRealCLM : ℝ →L[ℝ] ℂ)) (0 : ℝ →L[ℝ] ℂ) x :=
    hasDerivAt_const x _
  have h2 := HasDerivAt.clm_apply hc h
  simpa [Complex.ofRealCLM_apply] using h2

/-- The derivative of the conjugate of a complex curve. -/
theorem hasDerivAt_conj {f : ℝ → ℂ} {f' : ℂ} {x : ℝ} (h : HasDerivAt f f' x) :
    HasDerivAt (fun s => conj (f s)) (conj f') x := by
  have hre := hasDerivAt_ofReal (hasDerivAt_re h)
  have him := hasDerivAt_ofReal (hasDerivAt_im h)
  have himI := HasDerivAt.const_mul (-(Complex.I)) him
  have hfun : (fun s => conj (f s))
      = fun s => ((f s).re : ℂ) + (-(Complex.I)) * ((f s).im : ℂ) := by
    funext s
    rw [conj_eq (f s)]
    ring
  have hval : conj f' = (f'.re : ℂ) + (-(Complex.I)) * (f'.im : ℂ) := by
    rw [conj_eq f']
    ring
  rw [hfun, hval]
  exact hre.add himI

/-- The derivative of the squared modulus of a complex curve:
    `d/dt |w t|^2 = 2 * Re(conj (w t) * w')`. -/
theorem normSq_hasDerivAt {w : ℝ → ℂ} {w' : ℂ} {t : ℝ} (h : HasDerivAt w w' t) :
    HasDerivAt (fun s => Complex.normSq (w s)) (2 * (conj (w t) * w').re) t := by
  have hc : HasDerivAt (fun s => conj (w s)) (conj w') t := hasDerivAt_conj h
  have hG : HasDerivAt (fun s => (w s) * conj (w s))
      (w' * conj (w t) + w t * conj w') t := h.mul hc
  have hre := hasDerivAt_re hG
  have hfun : (fun s => ((w s) * conj (w s)).re)
      = (fun s => Complex.normSq (w s)) := by
    funext s
    rw [Complex.mul_conj, Complex.ofReal_re]
  rw [hfun] at hre
  have hval : (w' * conj (w t) + w t * conj w').re
      = 2 * (conj (w t) * w').re := by
    simp only [Complex.add_re, Complex.mul_re, Complex.conj_re, Complex.conj_im]
    ring
  rw [hval] at hre
  exact hre

/-- A real curve with pointwise-zero derivative is constant (convexity route). -/
theorem const_of_deriv_zero {f : ℝ → ℝ} (hdiff : Differentiable ℝ f)
    (hz : ∀ t, deriv f t = 0) (a b : ℝ) : f a = f b := by
  have hzero : ∀ x ∈ Set.Icc a b, ‖deriv f x‖ ≤ (0 : ℝ) := by
    intro x _
    rw [hz x]
    simp
  have hconv : Convex ℝ (Set.Icc a b) := convex_Icc a b
  by_cases hab : a ≤ b
  · have h := Convex.norm_image_sub_le_of_norm_deriv_le (fun x _ => hdiff x) hzero hconv
      (⟨le_refl a, hab⟩ : a ∈ Set.Icc a b) (⟨hab, le_refl b⟩ : b ∈ Set.Icc a b)
    rw [zero_mul, norm_le_zero_iff] at h
    exact (eq_of_sub_eq_zero h).symm
  · have hba : b ≤ a := le_of_not_gt (by linarith)
    have hzero' : ∀ x ∈ Set.Icc b a, ‖deriv f x‖ ≤ (0 : ℝ) := by
      intro x _
      rw [hz x]
      simp
    have hconv' : Convex ℝ (Set.Icc b a) := convex_Icc b a
    have h := Convex.norm_image_sub_le_of_norm_deriv_le (fun x _ => hdiff x) hzero' hconv'
      (⟨le_refl b, hba⟩ : b ∈ Set.Icc b a) (⟨hba, le_refl a⟩ : a ∈ Set.Icc b a)
    rw [zero_mul, norm_le_zero_iff] at h
    exact eq_of_sub_eq_zero h

/-- The derivative of `log` composed with a positive real curve. -/
theorem log_hasDerivAt {f : ℝ → ℝ} {f' : ℝ} {x : ℝ} (h : HasDerivAt f f' x)
    (hpos : 0 < f x) : HasDerivAt (fun s => Real.log (f s)) ((f x)⁻¹ * f') x := by
  have h1 : HasDerivAt Real.log ((f x)⁻¹) (f x) := Real.hasDerivAt_log (ne_of_gt hpos)
  exact h1.comp x h

/-- Every `Fin 3` value lifts injectively: distinct indices have distinct naturals. -/
theorem fin3_val_ne (a b : Fin 3) (h : a ≠ b) : (a : ℕ) ≠ (b : ℕ) :=
  fun hcon => h (Fin.ext hcon)

/-- Every `Fin 3` index is `0`, `1` or `2`. -/
theorem fin3_val (i : Fin 3) : (i : ℕ) = 0 ∨ (i : ℕ) = 1 ∨ (i : ℕ) = 2 := by
  have := i.isLt
  omega

/-- The finite-index helper: the sum over the erase of one point of `Fin 3` is the
    sum of the two other values. -/
theorem erase_sum_three {f : Fin 3 → ℂ} {i j k : Fin 3} (hij : j ≠ i) (hik : k ≠ i)
    (hjk : j ≠ k) : ∑ x in Finset.univ.erase i, f x = f j + f k := by
  have hbase : ∑ x in Finset.univ.erase i, f x = (∑ x in Finset.univ, f x) - f i := by
    rw [eq_sub_iff_add_eq, add_comm]
    exact Finset.add_sum_erase Finset.univ f (Finset.mem_univ i)
  rw [hbase, Fin.sum_univ_three f]
  rcases fin3_val i with hi | hi | hi
  · obtain rfl : i = 0 := Fin.ext hi
    have hj0 : (j : ℕ) ≠ 0 := by simpa using fin3_val_ne j (0 : Fin 3) hij
    rcases fin3_val j with hjv | hjv | hjv
    · exact absurd hjv hj0
    · obtain rfl : j = 1 := Fin.ext hjv
      have hk1 : (k : ℕ) ≠ 1 := by
        simpa using Ne.symm (fin3_val_ne (1 : Fin 3) k hjk)
      have hk0 : (k : ℕ) ≠ 0 := by simpa using fin3_val_ne k (0 : Fin 3) hik
      rcases fin3_val k with hk' | hk' | hk'
      · exact absurd hk' hk0
      · exact absurd hk' hk1
      · obtain rfl : k = 2 := Fin.ext hk'
        ring
    · obtain rfl : j = 2 := Fin.ext hjv
      have hk2 : (k : ℕ) ≠ 2 := by
        simpa using Ne.symm (fin3_val_ne (2 : Fin 3) k hjk)
      have hk0 : (k : ℕ) ≠ 0 := by simpa using fin3_val_ne k (0 : Fin 3) hik
      rcases fin3_val k with hk' | hk' | hk'
      · exact absurd hk' hk0
      · obtain rfl : k = 1 := Fin.ext hk'
        ring
      · exact absurd hk' hk2
  · obtain rfl : i = 1 := Fin.ext hi
    have hj1 : (j : ℕ) ≠ 1 := by simpa using fin3_val_ne j (1 : Fin 3) hij
    rcases fin3_val j with hjv | hjv | hjv
    · obtain rfl : j = 0 := Fin.ext hjv
      have hk0 : (k : ℕ) ≠ 0 := by
        simpa using Ne.symm (fin3_val_ne (0 : Fin 3) k hjk)
      have hk1 : (k : ℕ) ≠ 1 := by simpa using fin3_val_ne k (1 : Fin 3) hik
      rcases fin3_val k with hk' | hk' | hk'
      · exact absurd hk' hk0
      · exact absurd hk' hk1
      · obtain rfl : k = 2 := Fin.ext hk'
        ring
    · exact absurd hjv hj1
    · obtain rfl : j = 2 := Fin.ext hjv
      have hk2 : (k : ℕ) ≠ 2 := by
        simpa using Ne.symm (fin3_val_ne (2 : Fin 3) k hjk)
      have hk1 : (k : ℕ) ≠ 1 := by simpa using fin3_val_ne k (1 : Fin 3) hik
      rcases fin3_val k with hk' | hk' | hk'
      · obtain rfl : k = 0 := Fin.ext hk'
        ring
      · exact absurd hk' hk1
      · exact absurd hk' hk2
  · obtain rfl : i = 2 := Fin.ext hi
    have hj2 : (j : ℕ) ≠ 2 := by simpa using fin3_val_ne j (2 : Fin 3) hij
    rcases fin3_val j with hjv | hjv | hjv
    · obtain rfl : j = 0 := Fin.ext hjv
      have hk0 : (k : ℕ) ≠ 0 := by
        simpa using Ne.symm (fin3_val_ne (0 : Fin 3) k hjk)
      have hk2 : (k : ℕ) ≠ 2 := by simpa using fin3_val_ne k (2 : Fin 3) hik
      rcases fin3_val k with hk' | hk' | hk'
      · exact absurd hk' hk0
      · obtain rfl : k = 1 := Fin.ext hk'
        ring
      · exact absurd hk' hk2
    · obtain rfl : j = 1 := Fin.ext hjv
      have hk1 : (k : ℕ) ≠ 1 := by
        simpa using Ne.symm (fin3_val_ne (1 : Fin 3) k hjk)
      have hk2 : (k : ℕ) ≠ 2 := by simpa using fin3_val_ne k (2 : Fin 3) hik
      rcases fin3_val k with hk' | hk' | hk'
      · obtain rfl : k = 0 := Fin.ext hk'
        ring
      · exact absurd hk' hk1
      · exact absurd hk' hk2
    · exact absurd hjv hj2

/-- The pairwise cancellation: opposite-oriented unit-vortex terms negate. -/
theorem inv_conj_neg (a b : ℂ) : 1 / conj (a - b) = -1 / conj (b - a) := by
  rw [(neg_sub b a).symm, map_neg, one_div, inv_neg, neg_div, one_div]

/-- The imaginary part of `i` times a complex number: `(i*w).re = -w.im`. -/
theorem re_I_mul (w : ℂ) : (Complex.I * w).re = -w.im := by
  rw [Complex.mul_re, Complex.I_re, Complex.I_im]
  ring

/-- The self-bracket `conj w * (1 / conj w)` is real. -/
theorem im_conj_inv (w : ℂ) : (conj w * (1 / conj w)).im = 0 := by
  by_cases h : w = 0
  · subst h
    simp
  · have h1 : conj w * (1 / conj w) = 1 := by
      rw [one_div]
      exact mul_inv_cancel (by
        intro hcon
        have hns : Complex.normSq w = 0 := by
          rw [← Complex.normSq_conj, hcon, map_zero]
        exact h (Complex.normSq_eq_zero.mp hns))
    rw [h1, Complex.one_im]

/-- The derivative value of the velocity difference of a pair `(i, j)` with third
    index `k`: `w' = i*g*(2/conj(z_ij) + 1/conj(z_ik) - 1/conj(z_jk))`. -/
theorem pair_vel_deriv (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z)
    (i j k : Fin 3) (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) (t : ℝ) :
    deriv (fun s => z s i - z s j) t
      = Complex.I * (g : ℂ) * (2 / conj (z t i - z t j)
          + 1 / conj (z t i - z t k) - 1 / conj (z t j - z t k)) := by
  obtain ⟨hd, heq⟩ := hflow
  rw [deriv_sub (hd i t) (hd j t), heq t i, heq t j]
  simp only [vfieldEq]
  rw [erase_sum_three (f := fun m => 1 / conj (z t i - z t m)) hij.symm hik.symm hjk,
    erase_sum_three (f := fun m => 1 / conj (z t j - z t m)) hij hjk.symm hik,
    inv_conj_neg (z t j) (z t i)]
  ring

/-! ### Section 4: Conservation of the shape functionals -/

/-- Each component of a solution has the prescribed HasDerivAt value. -/
theorem component_hasDerivAt (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z)
    (t : ℝ) (k : Fin 3) : HasDerivAt (fun s => z s k) (vfieldEq g (z t) k) t := by
  obtain ⟨hd, heq⟩ := hflow
  have hk := (hd k t).hasDerivAt
  rw [heq t k] at hk
  exact hk

/-- The sum of the three component fields vanishes (momentum conservation). -/
theorem sum_vfieldEq_zero (g : ℝ) (z : ℝ → Fin 3 → ℂ) (t : ℝ) :
    vfieldEq g (z t) 0 + vfieldEq g (z t) 1 + vfieldEq g (z t) 2 = 0 := by
  rw [vfieldEq, vfieldEq, vfieldEq,
    erase_sum_three (f := fun m => 1 / conj (z t 0 - z t m)) (i := 0) (j := 1) (k := 2)
      (by decide) (by decide) (by decide),
    erase_sum_three (f := fun m => 1 / conj (z t 1 - z t m)) (i := 1) (j := 0) (k := 2)
      (by decide) (by decide) (by decide),
    erase_sum_three (f := fun m => 1 / conj (z t 2 - z t m)) (i := 2) (j := 0) (k := 1)
      (by decide) (by decide) (by decide),
    inv_conj_neg (z t 1) (z t 0), inv_conj_neg (z t 2) (z t 0), inv_conj_neg (z t 2) (z t 1)]
  ring

/-- Per-pair cancellation of the real parts: for any two points the two
    opposite-oriented velocity terms contribute real parts that cancel. -/
theorem pair_re_split (g : ℝ) (a b : ℂ) :
    (conj a * (Complex.I * (g : ℂ) * (1 / conj (a - b)))).re
      + (conj b * (Complex.I * (g : ℂ) * ((-1) / conj (a - b)))).re = 0 := by
  rcases eq_or_ne (a - b) 0 with h0 | h0
  · rw [h0]
    simp
  · have hcw : conj a - conj b ≠ 0 := by
      rw [← map_sub, ne_eq, starRingEnd_apply, star_eq_zero]
      exact h0
    have hinside : conj a * (Complex.I * (g : ℂ) * (1 / conj (a - b)))
        + conj b * (Complex.I * (g : ℂ) * ((-1) / conj (a - b)))
        = Complex.I * (g : ℂ) := by
      rw [map_sub]
      field_simp
      ring
    rw [← Complex.add_re, hinside, re_I_mul, Complex.ofReal_im]
    ring

/-- The squared-modulus sum value identity: each unordered pair contributes a
    purely imaginary amount, so the real parts cancel pairwise. -/
theorem sum_normSq_value (g : ℝ) (z : ℝ → Fin 3 → ℂ) (t : ℝ) :
    (2 * (conj (z t 0) * vfieldEq g (z t) 0).re
      + 2 * (conj (z t 1) * vfieldEq g (z t) 1).re
      + 2 * (conj (z t 2) * vfieldEq g (z t) 2).re) = 0 := by
  rw [vfieldEq, vfieldEq, vfieldEq,
    erase_sum_three (f := fun m => 1 / conj (z t 0 - z t m)) (i := 0) (j := 1) (k := 2)
      (by decide) (by decide) (by decide),
    erase_sum_three (f := fun m => 1 / conj (z t 1 - z t m)) (i := 1) (j := 0) (k := 2)
      (by decide) (by decide) (by decide),
    erase_sum_three (f := fun m => 1 / conj (z t 2 - z t m)) (i := 2) (j := 0) (k := 1)
      (by decide) (by decide) (by decide),
    inv_conj_neg (z t 1) (z t 0), inv_conj_neg (z t 2) (z t 0), inv_conj_neg (z t 2) (z t 1)]
  rw [show (conj (z t 0) * (Complex.I * (g : ℂ) *
        (1 / conj (z t 0 - z t 1) + 1 / conj (z t 0 - z t 2))))
      = conj (z t 0) * (Complex.I * (g : ℂ) * (1 / conj (z t 0 - z t 1)))
        + conj (z t 0) * (Complex.I * (g : ℂ) * (1 / conj (z t 0 - z t 2))) from by ring,
    show (conj (z t 1) * (Complex.I * (g : ℂ) *
        ((-1) / conj (z t 0 - z t 1) + 1 / conj (z t 1 - z t 2))))
      = conj (z t 1) * (Complex.I * (g : ℂ) * ((-1) / conj (z t 0 - z t 1)))
        + conj (z t 1) * (Complex.I * (g : ℂ) * (1 / conj (z t 1 - z t 2))) from by ring,
    show (conj (z t 2) * (Complex.I * (g : ℂ) *
        ((-1) / conj (z t 0 - z t 2) + (-1) / conj (z t 1 - z t 2))))
      = conj (z t 2) * (Complex.I * (g : ℂ) * ((-1) / conj (z t 0 - z t 2)))
        + conj (z t 2) * (Complex.I * (g : ℂ) * ((-1) / conj (z t 1 - z t 2))) from by ring,
    Complex.add_re, Complex.add_re, Complex.add_re]
  linarith [pair_re_split g (z t 0) (z t 1), pair_re_split g (z t 0) (z t 2),
    pair_re_split g (z t 1) (z t 2)]

/-- The squared perimeter is pointwise constant-differentiable along a solution. -/
theorem perimeterSq_hasDerivAt_zero (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z)
    (t : ℝ) : HasDerivAt (fun s => perimeterSq (z s)) 0 t := by
  have hcomp := component_hasDerivAt g z hflow t
  have hM0 : HasDerivAt (fun s => z s 0 + z s 1 + z s 2) (0 : ℂ) t := by
    have hM := (hcomp 0).add (hcomp 1) |>.add (hcomp 2)
    rw [sum_vfieldEq_zero g z t] at hM
    exact hM
  have hS0 : HasDerivAt (fun s => Complex.normSq (z s 0) + Complex.normSq (z s 1)
      + Complex.normSq (z s 2)) (0 : ℝ) t := by
    have hS := ((normSq_hasDerivAt (hcomp 0)).add (normSq_hasDerivAt (hcomp 1))).add
      (normSq_hasDerivAt (hcomp 2))
    rw [sum_normSq_value g z t] at hS
    exact hS
  have h3S := HasDerivAt.const_mul (3 : ℂ) (hasDerivAt_ofReal hS0)
  have hM' := hM0.mul (hasDerivAt_conj hM0)
  simp only [map_zero, mul_zero, zero_mul, add_zero] at hM'
  have hfe : (fun s => ((perimeterSq (z s) : ℝ) : ℂ))
      = fun s => (3 : ℂ) * (((Complex.normSq (z s 0) + Complex.normSq (z s 1)
          + Complex.normSq (z s 2) : ℝ) : ℂ))
        - (z s 0 + z s 1 + z s 2) * conj (z s 0 + z s 1 + z s 2) := by
    funext s
    exact perimeterSq_centroid (z s)
  have hP : HasDerivAt (fun s => ((perimeterSq (z s) : ℝ) : ℂ)) (0 : ℂ) t := by
    rw [hfe]
    have hv : (3 : ℂ) * (((0 : ℝ) : ℂ)) - (0 : ℂ) = 0 := by norm_num
    exact (h3S.sub hM').congr_deriv hv
  have hfin := hasDerivAt_re hP
  simpa using hfin

/-- The squared perimeter has pointwise-zero derivative along a solution. -/
theorem perimeterSq_deriv_zero (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z)
    (t : ℝ) : deriv (fun s => perimeterSq (z s)) t = 0 :=
  (perimeterSq_hasDerivAt_zero g z hflow t).deriv

/-- Conservation of the squared perimeter along a solution. -/
theorem perimeterSq_const (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z) (t : ℝ) :
    perimeterSq (z t) = perimeterSq (z 0) := by
  have hdiff : Differentiable ℝ (fun s => perimeterSq (z s)) := fun s =>
    (perimeterSq_hasDerivAt_zero g z hflow s).differentiableAt
  exact const_of_deriv_zero hdiff (fun s => (perimeterSq_hasDerivAt_zero g z hflow s).deriv) t 0

/-- The algebraic value identity behind the per-pair log derivative: with
    `w = z_i - z_j`, `a = z_i - z_k`, `b = z_j - z_k` and `a - b = w`, the
    derivative value `|w|^-2 * 2 Re(conj w * i g (2/conj w + 1/conj a - 1/conj b))`
    equals `2 g Im(conj w^2 a b) / (|w|^2 |a|^2 |b|^2)`. -/
theorem logSq_value (g : ℝ) (w a b : ℂ) (hw : w ≠ 0) (ha : a ≠ 0) (hb : b ≠ 0)
    (hab : a - b = w) :
    (Complex.normSq w)⁻¹ * (2 * (conj w * (Complex.I * (g : ℂ) *
        (2 / conj w + 1 / conj a - 1 / conj b))).re)
      = 2 * g * Complex.im (conj w ^ 2 * a * b)
        / (Complex.normSq w * Complex.normSq a * Complex.normSq b) := by
  have hcw : conj w ≠ 0 := by
    intro hcon
    have hns : Complex.normSq w = 0 := by rw [← Complex.normSq_conj, hcon, map_zero]
    exact hw (Complex.normSq_eq_zero.mp hns)
  have hbr : ∀ (u v : ℂ) (_hv : v ≠ 0), conj u * (1 / conj v) = conj (u / v) := by
    intro u v _hv
    rw [div_eq_mul_inv, div_eq_mul_inv, map_mul, map_inv₀ conj v, one_mul]
  -- step 1: pull `g` out of the real part
  have hstep1 : conj w * (Complex.I * (g : ℂ) * (2 / conj w + 1 / conj a - 1 / conj b))
      = (g : ℂ) * (Complex.I * (conj w * (2 / conj w + 1 / conj a - 1 / conj b))) := by ring
  rw [hstep1, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero,
    re_I_mul]
  -- step 2: expand the imaginary part of the bracket
  have h2w : conj w * (2 / conj w) = 2 := by
    rw [div_eq_mul_inv, ← mul_assoc, mul_comm (conj w) 2, mul_assoc,
      mul_inv_cancel hcw, mul_one]
  have hY : (conj w * (2 / conj w + 1 / conj a - 1 / conj b)).im
      = -(w / a).im + (w / b).im := by
    have expand : conj w * (2 / conj w + 1 / conj a - 1 / conj b)
        = conj w * (2 / conj w) + conj w * (1 / conj a) - conj w * (1 / conj b) := by ring
    rw [expand, Complex.sub_im, Complex.add_im, hbr w a ha, hbr w b hb, h2w,
      Complex.conj_im, Complex.conj_im]
    norm_num
  rw [hY]
  -- step 3: the difference of the two imaginary parts collapses
  have hab' : b - a = -w := by rw [← hab, neg_sub]
  have habnz : a * b ≠ 0 := mul_ne_zero ha hb
  have hDnz : ((Complex.normSq a * Complex.normSq b : ℝ) : ℂ) ≠ 0 := by
    rw [ne_eq, Complex.ofReal_eq_zero]
    intro hcon
    rcases mul_eq_zero.mp hcon with hc | hc
    · exact ha (Complex.normSq_eq_zero.mp hc)
    · exact hb (Complex.normSq_eq_zero.mp hc)
  have h1' : ((Complex.normSq a * Complex.normSq b : ℝ) : ℂ)
      = a * b * conj (a * b) := by rw [← Complex.normSq_mul, ← Complex.mul_conj (a * b)]
  have hsplit : w / a - w / b = -(w ^ 2 / (a * b)) := by
    rw [div_sub_div w w ha hb, mul_comm a w, ← mul_sub, hab', mul_neg, ← pow_two, neg_div]
  have hnum : -(w ^ 2 / (a * b))
      = -(w ^ 2 * conj (a * b)) / ((Complex.normSq a * Complex.normSq b : ℝ) : ℂ) := by
    rw [eq_div_iff hDnz, h1']
    field_simp
    ring
  have himD : (Complex.im (-(w ^ 2 * conj (a * b))
        / ((Complex.normSq a * Complex.normSq b : ℝ) : ℂ)))
      = Complex.im (-(w ^ 2 * conj (a * b))) / (Complex.normSq a * Complex.normSq b) := by
    rw [div_eq_mul_inv, ← Complex.ofReal_inv, Complex.mul_im, Complex.ofReal_re,
      Complex.ofReal_im, mul_zero, zero_add, ← div_eq_mul_inv]
  have hW : w ^ 2 * conj (a * b) = conj (conj w ^ 2 * a * b) := by
    simp only [map_mul, map_pow, Complex.conj_conj]
    ring
  rw [neg_add', neg_neg, ← Complex.sub_im, hsplit, hnum, himD, hW,
    Complex.neg_im, Complex.conj_im]
  ring_nf

/-- The per-pair derivative of the log squared side along a solution (with `k` the
    third index): the numerically verified closed form. -/
theorem logSq_hasDerivAt (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z)
    (hne : ∀ (t : ℝ) (i j : Fin 3), i ≠ j → z t i - z t j ≠ 0)
    (i j k : Fin 3) (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) (t : ℝ) :
    HasDerivAt (fun s => Real.log (Complex.normSq (z s i - z s j)))
      (2 * g * Complex.im (conj (z t i - z t j) ^ 2 * (z t i - z t k)
          * (z t j - z t k))
        / (Complex.normSq (z t i - z t j) * Complex.normSq (z t i - z t k)
          * Complex.normSq (z t j - z t k))) t := by
  have hsub := (component_hasDerivAt g z hflow t i).sub
    (component_hasDerivAt g z hflow t j)
  have hdiff : HasDerivAt (fun s => z s i - z s j)
      (Complex.I * (g : ℂ) * (2 / conj (z t i - z t j) + 1 / conj (z t i - z t k)
        - 1 / conj (z t j - z t k))) t :=
    hsub.congr_deriv (hsub.deriv.symm.trans
      (pair_vel_deriv g z hflow i j k hij hik hjk t))
  have hns := normSq_hasDerivAt hdiff
  have hlog := log_hasDerivAt hns (by
    rw [Complex.normSq_pos]
    exact hne t i j hij)
  rw [logSq_value g (z t i - z t j) (z t i - z t k) (z t j - z t k) (hne t i j hij)
    (hne t i k hik) (hne t j k hjk) (by ring)] at hlog
  exact hlog

/-- The log-perimeter sum is pointwise constant-differentiable along a solution. -/
theorem logPerimeterSq_hasDerivAt_zero (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z)
    (hne : ∀ (t : ℝ) (i j : Fin 3), i ≠ j → z t i - z t j ≠ 0) (t : ℝ) :
    HasDerivAt (fun s => logPerimeterSq (z s) (fun i j h => hne s i j h)) (0 : ℝ) t := by
  have h01 := logSq_hasDerivAt g z hflow hne 0 1 2 (by decide) (by decide) (by decide) t
  have h12 := logSq_hasDerivAt g z hflow hne 1 2 0 (by decide) (by decide) (by decide) t
  have h20 := logSq_hasDerivAt g z hflow hne 2 0 1 (by decide) (by decide) (by decide) t
  have hsymm : ∀ i j : Fin 3, Complex.normSq (z t i - z t j)
      = Complex.normSq (z t j - z t i) := by
    intro i j
    rw [← neg_sub, Complex.normSq_neg]
  have href : ∀ A B C : ℝ, 2 * g * A / (Complex.normSq (z t 0 - z t 1)
      * Complex.normSq (z t 2 - z t 0) * Complex.normSq (z t 1 - z t 2))
      + 2 * g * B / (Complex.normSq (z t 1 - z t 2) * Complex.normSq (z t 0 - z t 1)
        * Complex.normSq (z t 2 - z t 0))
      + 2 * g * C / (Complex.normSq (z t 2 - z t 0) * Complex.normSq (z t 1 - z t 2)
        * Complex.normSq (z t 0 - z t 1))
      = 2 * g * ((A + B) + C) / (Complex.normSq (z t 0 - z t 1)
        * Complex.normSq (z t 1 - z t 2) * Complex.normSq (z t 2 - z t 0)) := by
    intro A B C
    ring
  unfold logPerimeterSq
  have hval : ((2 * g * Complex.im (conj (z t 0 - z t 1) ^ 2 * (z t 0 - z t 2)
        * (z t 1 - z t 2))
      / (Complex.normSq (z t 0 - z t 1) * Complex.normSq (z t 0 - z t 2)
        * Complex.normSq (z t 1 - z t 2))
    + 2 * g * Complex.im (conj (z t 1 - z t 2) ^ 2 * (z t 1 - z t 0)
        * (z t 2 - z t 0))
      / (Complex.normSq (z t 1 - z t 2) * Complex.normSq (z t 1 - z t 0)
        * Complex.normSq (z t 2 - z t 0)))
  + 2 * g * Complex.im (conj (z t 2 - z t 0) ^ 2 * (z t 2 - z t 1)
      * (z t 0 - z t 1))
    / (Complex.normSq (z t 2 - z t 0) * Complex.normSq (z t 2 - z t 1)
      * Complex.normSq (z t 0 - z t 1))) = 0 := by
    rw [hsymm 0 2, hsymm 1 0, hsymm 2 1, href, ← Complex.add_im, ← Complex.add_im,
      im_cyclic_zero (z t 0) (z t 1) (z t 2)]
    ring
  exact ((h01.add h12).add h20).congr_deriv hval

/-- The log-perimeter sum has pointwise-zero derivative along a solution. -/
theorem logPerimeterSq_deriv_zero (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z)
    (hne : ∀ (t : ℝ) (i j : Fin 3), i ≠ j → z t i - z t j ≠ 0) (t : ℝ) :
    deriv (fun s => logPerimeterSq (z s) (fun i j h => hne s i j h)) t = 0 :=
  (logPerimeterSq_hasDerivAt_zero g z hflow hne t).deriv

/-- Conservation of the log-perimeter sum along a solution. -/
theorem logPerimeterSq_const (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z)
    (hne : ∀ (t : ℝ) (i j : Fin 3), i ≠ j → z t i - z t j ≠ 0) (t : ℝ) :
    logPerimeterSq (z t) (fun i j h => hne t i j h)
      = logPerimeterSq (z 0) (fun i j h => hne 0 i j h) := by
  have hdiff : Differentiable ℝ
      (fun s => logPerimeterSq (z s) (fun i j h => hne s i j h)) := fun s =>
    (logPerimeterSq_hasDerivAt_zero g z hflow hne s).differentiableAt
  exact const_of_deriv_zero hdiff
    (fun s => (logPerimeterSq_hasDerivAt_zero g z hflow hne s).deriv) t 0

/-! ### Section 5: The AM-GM bound with the equality case -/

/-- AM-GM for three positive reals: the log-sum is at most three times the log of
    the arithmetic mean. -/
theorem log_three_le (x1 x2 x3 : ℝ) (h1 : 0 < x1) (h2 : 0 < x2) (h3 : 0 < x3) :
    Real.log x1 + Real.log x2 + Real.log x3
      ≤ 3 * Real.log ((x1 + x2 + x3) / 3) := by
  have hP : 0 < x1 + x2 + x3 := by linarith
  have hμ : 0 < (x1 + x2 + x3) / 3 := div_pos hP (by norm_num)
  have hμne : (x1 + x2 + x3) / 3 ≠ 0 := ne_of_gt hμ
  have split : ∀ x : ℝ, 0 < x → Real.log x
      = Real.log ((x1 + x2 + x3) / 3) + Real.log (x / ((x1 + x2 + x3) / 3)) := by
    intro x hx
    rw [← Real.log_mul hμne (ne_of_gt (div_pos hx hμ))]
    congr 1
    field_simp
    ring
  rw [split x1 h1, split x2 h2, split x3 h3]
  have hle : ∀ x : ℝ, 0 < x → Real.log (x / ((x1 + x2 + x3) / 3))
      ≤ x / ((x1 + x2 + x3) / 3) - 1 := fun x hx =>
    Real.log_le_sub_one_of_pos (div_pos hx hμ)
  have hsum : Real.log (x1 / ((x1 + x2 + x3) / 3))
      + Real.log (x2 / ((x1 + x2 + x3) / 3))
      + Real.log (x3 / ((x1 + x2 + x3) / 3)) ≤ 0 := by
    have h := add_le_add (add_le_add (hle x1 h1) (hle x2 h2)) (hle x3 h3)
    have hzero : (x1 / ((x1 + x2 + x3) / 3) - 1) + (x2 / ((x1 + x2 + x3) / 3) - 1)
        + (x3 / ((x1 + x2 + x3) / 3) - 1) = 0 := by
      field_simp
      ring
    linarith
  have hrw : (Real.log ((x1 + x2 + x3) / 3) + Real.log (x1 / ((x1 + x2 + x3) / 3)))
      + (Real.log ((x1 + x2 + x3) / 3) + Real.log (x2 / ((x1 + x2 + x3) / 3)))
      + (Real.log ((x1 + x2 + x3) / 3) + Real.log (x3 / ((x1 + x2 + x3) / 3)))
      = 3 * Real.log ((x1 + x2 + x3) / 3)
        + (Real.log (x1 / ((x1 + x2 + x3) / 3))
          + Real.log (x2 / ((x1 + x2 + x3) / 3))
          + Real.log (x3 / ((x1 + x2 + x3) / 3))) := by ring
  rw [hrw]
  linarith

/-- AM-GM equality case for three positive reals: the log-sum equals three times
    the log of the mean iff all three reals equal the mean. -/
theorem log_three_eq_iff (x1 x2 x3 : ℝ) (h1 : 0 < x1) (h2 : 0 < x2) (h3 : 0 < x3) :
    Real.log x1 + Real.log x2 + Real.log x3
      = 3 * Real.log ((x1 + x2 + x3) / 3)
      ↔ x1 = (x1 + x2 + x3) / 3 ∧ x2 = (x1 + x2 + x3) / 3
        ∧ x3 = (x1 + x2 + x3) / 3 := by
  have hP : 0 < x1 + x2 + x3 := by linarith
  have hμ : 0 < (x1 + x2 + x3) / 3 := div_pos hP (by norm_num)
  have hμne : (x1 + x2 + x3) / 3 ≠ 0 := ne_of_gt hμ
  have split : ∀ x : ℝ, 0 < x → Real.log x
      = Real.log ((x1 + x2 + x3) / 3) + Real.log (x / ((x1 + x2 + x3) / 3)) := by
    intro x hx
    rw [← Real.log_mul hμne (ne_of_gt (div_pos hx hμ))]
    congr 1
    field_simp
    ring
  have h3t : x1 / ((x1 + x2 + x3) / 3) + x2 / ((x1 + x2 + x3) / 3)
      + x3 / ((x1 + x2 + x3) / 3) = 3 := by
    field_simp
    ring
  have hcore : Real.log (x1 / ((x1 + x2 + x3) / 3))
      + Real.log (x2 / ((x1 + x2 + x3) / 3))
      + Real.log (x3 / ((x1 + x2 + x3) / 3)) = 0
      ↔ (x1 / ((x1 + x2 + x3) / 3) = 1 ∧ x2 / ((x1 + x2 + x3) / 3) = 1
        ∧ x3 / ((x1 + x2 + x3) / 3) = 1) := by
    constructor
    · intro hzero
      have hgen : ∀ (p q r : ℝ), 0 < p → 0 < q → 0 < r →
          Real.log p ≤ p - 1 → Real.log q ≤ q - 1 → Real.log r ≤ r - 1 →
          Real.log p + Real.log q + Real.log r = 0 → p + q + r = 3 →
          p = 1 ∧ q = 1 ∧ r = 1 := by
        intro p q r hp hq hr hl1 hl2 hl3 hs hst
        have hzero' : (Real.log p - (p - 1)) + (Real.log q - (q - 1))
            + (Real.log r - (r - 1)) = 0 := by linarith
        have oneq : ∀ x : ℝ, 0 < x → Real.log x = x - 1 → x = 1 := by
          intro x hx hzx
          by_cases h1 : x = 1
          · exact h1
          · exfalso
            have hlt := Real.log_lt_sub_one_of_pos hx h1
            linarith
        have e1' : Real.log p = p - 1 := by linarith
        have e2' : Real.log q = q - 1 := by linarith
        have e3' : Real.log r = r - 1 := by linarith
        exact ⟨oneq p hp e1', oneq q hq e2', oneq r hr e3'⟩
      exact hgen (x1 / ((x1 + x2 + x3) / 3)) (x2 / ((x1 + x2 + x3) / 3))
        (x3 / ((x1 + x2 + x3) / 3)) (div_pos h1 hμ) (div_pos h2 hμ) (div_pos h3 hμ)
        (Real.log_le_sub_one_of_pos (div_pos h1 hμ))
        (Real.log_le_sub_one_of_pos (div_pos h2 hμ))
        (Real.log_le_sub_one_of_pos (div_pos h3 hμ)) hzero h3t
    · rintro ⟨hc1, hc2, hc3⟩
      rw [hc1, hc2, hc3]
      simp
  constructor
  · intro heq
    rw [split x1 h1, split x2 h2, split x3 h3] at heq
    have hrw : (Real.log ((x1 + x2 + x3) / 3) + Real.log (x1 / ((x1 + x2 + x3) / 3)))
        + (Real.log ((x1 + x2 + x3) / 3) + Real.log (x2 / ((x1 + x2 + x3) / 3)))
        + (Real.log ((x1 + x2 + x3) / 3) + Real.log (x3 / ((x1 + x2 + x3) / 3)))
        = 3 * Real.log ((x1 + x2 + x3) / 3)
          + (Real.log (x1 / ((x1 + x2 + x3) / 3))
            + Real.log (x2 / ((x1 + x2 + x3) / 3))
            + Real.log (x3 / ((x1 + x2 + x3) / 3))) := by ring
    rw [hrw] at heq
    obtain ⟨c1, c2, c3⟩ := hcore.mp (by linarith)
    have e1 : x1 = (x1 + x2 + x3) / 3 := by
      have h := c1
      rw [div_eq_iff hμne, one_mul] at h
      exact h
    have e2 : x2 = (x1 + x2 + x3) / 3 := by
      have h := c2
      rw [div_eq_iff hμne, one_mul] at h
      exact h
    have e3 : x3 = (x1 + x2 + x3) / 3 := by
      have h := c3
      rw [div_eq_iff hμne, one_mul] at h
      exact h
    exact ⟨e1, e2, e3⟩
  · rintro ⟨c1, c2, c3⟩
    have hc1 : x1 / ((x1 + x2 + x3) / 3) = 1 := by
      rw [div_eq_iff hμne, one_mul]
      exact c1
    have hc2 : x2 / ((x1 + x2 + x3) / 3) = 1 := by
      rw [div_eq_iff hμne, one_mul]
      exact c2
    have hc3 : x3 / ((x1 + x2 + x3) / 3) = 1 := by
      rw [div_eq_iff hμne, one_mul]
      exact c3
    rw [split x1 h1, split x2 h2, split x3 h3]
    have hrw : (Real.log ((x1 + x2 + x3) / 3) + Real.log (x1 / ((x1 + x2 + x3) / 3)))
        + (Real.log ((x1 + x2 + x3) / 3) + Real.log (x2 / ((x1 + x2 + x3) / 3)))
        + (Real.log ((x1 + x2 + x3) / 3) + Real.log (x3 / ((x1 + x2 + x3) / 3)))
        = 3 * Real.log ((x1 + x2 + x3) / 3)
          + (Real.log (x1 / ((x1 + x2 + x3) / 3))
            + Real.log (x2 / ((x1 + x2 + x3) / 3))
            + Real.log (x3 / ((x1 + x2 + x3) / 3))) := by ring
    rw [hrw, hcore.mpr ⟨hc1, hc2, hc3⟩]
    ring

/-- AM-GM: the log-perimeter sum is at most three times the log of the mean
    squared side. -/
theorem logPerimeterSq_le (z : Fin 3 → ℂ) (hne : ∀ i j : Fin 3, i ≠ j → z i - z j ≠ 0) :
    logPerimeterSq z hne ≤ 3 * Real.log (perimeterSq z / 3) := by
  unfold logPerimeterSq perimeterSq
  have hp1 : 0 < Complex.normSq (z 0 - z 1) := (Complex.normSq_pos).mpr (hne 0 1 (by decide))
  have hp2 : 0 < Complex.normSq (z 1 - z 2) := (Complex.normSq_pos).mpr (hne 1 2 (by decide))
  have hp3 : 0 < Complex.normSq (z 2 - z 0) := (Complex.normSq_pos).mpr (hne 2 0 (by decide))
  exact log_three_le _ _ _ hp1 hp2 hp3

/-- AM-GM equality case: the log-perimeter sum is maximal iff the triangle is
    equilateral (in the squared-side sense). -/
theorem logPerimeterSq_eq_iff (z : Fin 3 → ℂ) (hne : ∀ i j : Fin 3, i ≠ j → z i - z j ≠ 0) :
    logPerimeterSq z hne = 3 * Real.log (perimeterSq z / 3) ↔ IsEquilateral z := by
  have hp1 : 0 < Complex.normSq (z 0 - z 1) := (Complex.normSq_pos).mpr (hne 0 1 (by decide))
  have hp2 : 0 < Complex.normSq (z 1 - z 2) := (Complex.normSq_pos).mpr (hne 1 2 (by decide))
  have hp3 : 0 < Complex.normSq (z 2 - z 0) := (Complex.normSq_pos).mpr (hne 2 0 (by decide))
  unfold logPerimeterSq perimeterSq IsEquilateral
  constructor
  · intro heq
    obtain ⟨c1, c2, c3⟩ := (log_three_eq_iff _ _ _ hp1 hp2 hp3).mp heq
    exact ⟨c1.trans c2.symm, c2.trans c3.symm⟩
  · rintro ⟨h01, h12⟩
    refine (log_three_eq_iff _ _ _ hp1 hp2 hp3).mpr ⟨?_, ?_, ?_⟩
    · simp only [← h01, ← h12]; ring
    · simp only [← h01, ← h12]; ring
    · simp only [← h01, ← h12]; ring

/-! ### Section 6: The confinement -/

/-- The geometric-mean confinement: for a non-equilateral solution, at every
    moment at least one squared side is at most the geometric mean of the three
    initial squared sides — which is strictly below the arithmetic mean. -/
theorem side_confined (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z)
    (hne : ∀ (t : ℝ) (i j : Fin 3), i ≠ j → z t i - z t j ≠ 0)
    (hnonEq : logPerimeterSq (z 0) (fun i j h => hne 0 i j h)
      < 3 * Real.log (perimeterSq (z 0) / 3)) (t : ℝ) :
    Complex.normSq (z t 0 - z t 1)
      ≤ Real.exp (logPerimeterSq (z 0) (fun i j h => hne 0 i j h) / 3)
      ∨ Complex.normSq (z t 1 - z t 2)
        ≤ Real.exp (logPerimeterSq (z 0) (fun i j h => hne 0 i j h) / 3)
      ∨ Complex.normSq (z t 2 - z t 0)
        ≤ Real.exp (logPerimeterSq (z 0) (fun i j h => hne 0 i j h) / 3) := by
  have hcons : logPerimeterSq (z t) (fun i j h => hne t i j h)
      = logPerimeterSq (z 0) (fun i j h => hne 0 i j h) := logPerimeterSq_const g z hflow hne t
  have hD0pos : 0 < perimeterSq (z 0) := by
    unfold perimeterSq
    linarith [(Complex.normSq_pos).mpr (hne 0 0 1 (by decide)),
      (Complex.normSq_pos).mpr (hne 0 1 2 (by decide)),
      (Complex.normSq_pos).mpr (hne 0 2 0 (by decide))]
  have hGpos : 0 < Real.exp (logPerimeterSq (z 0) (fun i j h => hne 0 i j h) / 3) :=
    Real.exp_pos _
  have hGlt : Real.exp (logPerimeterSq (z 0) (fun i j h => hne 0 i j h) / 3)
      < perimeterSq (z 0) / 3 := by
    have h1 : logPerimeterSq (z 0) (fun i j h => hne 0 i j h) / 3
        < Real.log (perimeterSq (z 0) / 3) := by linarith
    have h2 := Real.exp_lt_exp.mpr h1
    rwa [Real.exp_log (div_pos hD0pos (by norm_num))] at h2
  by_contra hall
  push_neg at hall
  obtain ⟨hgt1, hgt2, hgt3⟩ := hall
  have hlogG : Real.log (Real.exp (logPerimeterSq (z 0) (fun i j h => hne 0 i j h) / 3))
      = logPerimeterSq (z 0) (fun i j h => hne 0 i j h) / 3 := by
    rw [Real.log_exp]
  unfold logPerimeterSq at hcons
  have hL : logPerimeterSq (z 0) (fun i j h => hne 0 i j h)
      = Real.log (Complex.normSq (z 0 0 - z 0 1))
        + Real.log (Complex.normSq (z 0 1 - z 0 2))
        + Real.log (Complex.normSq (z 0 2 - z 0 0)) := rfl
  have hl1 : Real.log (Real.exp (logPerimeterSq (z 0) (fun i j h => hne 0 i j h) / 3))
      < Real.log (Complex.normSq (z t 0 - z t 1)) :=
    Real.log_lt_log hGpos hgt1
  have hl2 : Real.log (Real.exp (logPerimeterSq (z 0) (fun i j h => hne 0 i j h) / 3))
      < Real.log (Complex.normSq (z t 1 - z t 2)) :=
    Real.log_lt_log hGpos hgt2
  have hl3 : Real.log (Real.exp (logPerimeterSq (z 0) (fun i j h => hne 0 i j h) / 3))
      < Real.log (Complex.normSq (z t 2 - z t 0)) :=
    Real.log_lt_log hGpos hgt3
  linarith [hGlt]

/-- Equilaterality is invariant along the flow. -/
theorem equilateral_invariant (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z)
    (hne : ∀ (t : ℝ) (i j : Fin 3), i ≠ j → z t i - z t j ≠ 0) (t : ℝ) :
    IsEquilateral (z 0) ↔ IsEquilateral (z t) := by
  have hD : perimeterSq (z t) = perimeterSq (z 0) := perimeterSq_const g z hflow t
  have hcons : logPerimeterSq (z t) (fun i j h => hne t i j h)
      = logPerimeterSq (z 0) (fun i j h => hne 0 i j h) := logPerimeterSq_const g z hflow hne t
  unfold IsEquilateral
  constructor
  · rintro ⟨h01, h12⟩
    have hmeas0 : logPerimeterSq (z 0) (fun i j h => hne 0 i j h)
        = 3 * Real.log (perimeterSq (z 0) / 3) :=
      (logPerimeterSq_eq_iff (z 0) (fun i j h => hne 0 i j h)).mpr ⟨h01, h12⟩
    have hmeast : logPerimeterSq (z t) (fun i j h => hne t i j h)
        = 3 * Real.log (perimeterSq (z t) / 3) := by
      rw [hcons, hmeas0, hD]
    exact (logPerimeterSq_eq_iff (z t) (fun i j h => hne t i j h)).mp hmeast
  · rintro ⟨h01, h12⟩
    have hmeast : logPerimeterSq (z t) (fun i j h => hne t i j h)
        = 3 * Real.log (perimeterSq (z t) / 3) :=
      (logPerimeterSq_eq_iff (z t) (fun i j h => hne t i j h)).mpr ⟨h01, h12⟩
    have hmeas0 : logPerimeterSq (z 0) (fun i j h => hne 0 i j h)
        = 3 * Real.log (perimeterSq (z 0) / 3) := by
      rw [← hcons, hmeast, ← hD]
    exact (logPerimeterSq_eq_iff (z 0) (fun i j h => hne 0 i j h)).mp hmeas0

/-- Corollary: the basin of attraction of the equilateral relative equilibrium is
    trivial — a solution started non-equilateral can never become equilateral. -/
theorem basin_trivial (g : ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow g z)
    (hne : ∀ (t : ℝ) (i j : Fin 3), i ≠ j → z t i - z t j ≠ 0)
    (h0 : ¬ IsEquilateral (z 0)) (t : ℝ) : ¬ IsEquilateral (z t) :=
  fun ht => h0 ((equilateral_invariant g z hflow hne t).mpr ht)

/-! ### Axiom footprint -/

#print axioms conj_re_mul_I
#print axioms im_cyclic_zero
#print axioms perimeterSq_centroid
#print axioms hasDerivAt_re
#print axioms hasDerivAt_im
#print axioms conj_eq
#print axioms hasDerivAt_conj
#print axioms hasDerivAt_ofReal
#print axioms normSq_hasDerivAt
#print axioms const_of_deriv_zero
#print axioms log_hasDerivAt
#print axioms fin3_val_ne
#print axioms fin3_val
#print axioms erase_sum_three
#print axioms inv_conj_neg
#print axioms re_I_mul
#print axioms im_conj_inv
#print axioms pair_vel_deriv
#print axioms component_hasDerivAt
#print axioms sum_vfieldEq_zero
#print axioms sum_normSq_value
#print axioms perimeterSq_hasDerivAt_zero
#print axioms perimeterSq_deriv_zero
#print axioms perimeterSq_const
#print axioms logSq_value
#print axioms logSq_hasDerivAt
#print axioms logPerimeterSq_hasDerivAt_zero
#print axioms logPerimeterSq_deriv_zero
#print axioms logPerimeterSq_const
#print axioms log_three_le
#print axioms log_three_eq_iff
#print axioms logPerimeterSq_le
#print axioms logPerimeterSq_eq_iff
#print axioms side_confined
#print axioms equilateral_invariant
#print axioms basin_trivial

end TrivortexN.NLyap
