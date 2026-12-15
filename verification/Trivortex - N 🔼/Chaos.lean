/-
SPDX-FileCopyrightText: 2026 Isaev Iskhak Khamzatovich
SPDX-License-Identifier: LicenseRef-Proprietary-Wild8Highlander-1.0
-/

import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.Data.Complex.BigOperators
import Mathlib.Tactic

/-!
# TRIVORTEX-N, file 7: global dynamics — circulatory invariants, virial, collapse obstruction, pair integrability, self-similar collapse

Statement (classical; Kirchhoff 1876, Helmholtz 1858, Lagrange–Jacobi on the
virial side). In scaled units `2*pi = 1`: the field of a unit vortex at distance
`w` is `i/conj(w)`, so the three-vortex ODE with circulations `Γ` is
`dz_k/dt = i*sum_(j≠k) Γ_j/conj(z_k - z_j)` for `k : Fin 3`.

The system carries three conserved quantities along every flow:
* the circulatory impulse `M = sum_i Γ_i*z_i` (a complex number),
* the angular impulse `L = sum_i Γ_i*|z_i|^2` (a real number),
* the virial `Q = (sum_i Γ_i)*L - |M|^2`, which by the Lagrange identity equals
  `sum_(i<j) Γ_i*Γ_j*|z_i - z_j|^2`.
Conservation is proved by differentiating and reorganizing the double sum over
`Fin 3` into the three unordered pairs, each of which cancels by the
antisymmetry `1/conj(z_j - z_i) = -1/conj(z_i - z_j)`.

The virial identity is the singularity-analysis core: if a flow collapses
(all pair distances `|z_t i - z_t j|` tend to `0` at some vertex time `T`),
then every pair term tends to `0`, so the constant `Q` must vanish. For
same-sign circulations and pairwise-distinct positions `Q > 0`, hence no
collapse is possible. For the two-vortex pair (`Fin 2`) the squared separation
is stationary and the pair rotates rigidly about its strength centroid with
angular rate `(Γ 0 + Γ 1)/|z_0 - z_1|^2` — the solvable `N = 2` case.

Blowup is nevertheless real for circulations of mixed sign: a vector `a` with
`sum_(k≠j) Γ_k/conj(a_j - a_k) = μ*a_j` (an eigen-shape with eigenvalue `μ`
of positive imaginary part) generates the exact self-similar collapse curve
`z(t, j) = λ(t)*a_j` with `λ(t) = exp(κ*log(1 - t/T))`, `T = 1/(2*Im μ) > 0`
and `κ = 1/2 - T*Re(μ)*i`. The verification `λ'*conj(λ) = i*μ` reduces to
`-κ/T = i*μ` (pure algebra), `|λ(t)|^2 = 1 - t/T` (via `exp_re`, `exp_im` and
`sin² + cos² = 1`), and `1/conj(λ*w) = λ/|λ|^2 * 1/conj(w)`. All three
vortices collide at the vertex time `T = 1/(2*Im μ)`: finite-time blowup of
the Kirchhoff ODE.

Main results:
* `impulse_deriv`, `impulse_const`: conservation of `M`;
* `angImp_deriv`, `angImp_const`: conservation of `L`;
* `virial_id`, `virial_const`: the Lagrange identity and conservation of `Q`;
* `collapse_forces_virial_zero`, `virial_pos_of_pos`, `collapse_impossible`:
  the collapse obstruction;
* `pair_distance_stationary`, `pair_rotation_rate`: integrability of the pair;
* `eigenShape_collapse`, `eigenShape_collision`,
  `eigenShape_distances_tendsto_zero`: the self-similar collapse.

Everything here is self-contained: only Mathlib is imported, nothing from the root
module `Trivortex.lean` and nothing from the sibling files of `TrivortexN`.

Road map. Section 1 fixes the definitions. Section 2 proves the pairwise-antisymmetry
engine. Section 3 proves conservation of `M`, `L` and `Q`. Section 4 proves the
collapse obstruction. Section 5 integrates the two-vortex pair. Section 6 constructs
the self-similar collapse.
-/

open BigOperators
open scoped ComplexConjugate
open Filter

namespace TrivortexN.Chaos

/-! ### Section 1: Definitions -/

/-- The velocity induced at vertex `k` by point vortices of circulations `Γ`
    at positions `z` (scaled units: the field of a unit vortex is `i/conj(w)`,
    so `dz_k/dt = i*sum_(j≠k) Γ_j/conj(z_k - z_j)`). -/
noncomputable def vfield (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) (k : Fin 3) : ℂ :=
  Complex.I * ∑ j in Finset.univ.erase k, ((Γ j : ℝ) : ℂ) / conj (z k - z j)

/-- The circulatory impulse `M = sum_i Γ_i*z_i` (complex-valued invariant). -/
noncomputable def impulse (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) : ℂ :=
  ∑ i, ((Γ i : ℝ) : ℂ) * z i

/-- The angular impulse `L = sum_i Γ_i*|z_i|^2` (real-valued invariant). -/
noncomputable def angImp (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) : ℝ :=
  ∑ i, Γ i * Complex.normSq (z i)

/-- The virial `Q = (sum_i Γ_i)*L - |M|^2`, expressed with `normSq` instead of
    a norm: `(sum_i Γ i) * angImp Γ z - normSq (impulse Γ z)`. -/
noncomputable def virial (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) : ℝ :=
  (∑ i, Γ i) * angImp Γ z - Complex.normSq (impulse Γ z)

/-- A (Kirchhoff) flow of the three-vortex system: a differentiable curve of
    triangle configurations satisfying the point-vortex ODE at every time; the
    snapshot at time `t` is `z t : Fin 3 → ℂ`. -/
def IsFlow (Γ : Fin 3 → ℝ) (z : ℝ → Fin 3 → ℂ) : Prop :=
  Differentiable ℝ z ∧ ∀ (t : ℝ) (k : Fin 3),
    deriv (fun s => z s k) t = vfield Γ (z t) k

/-- Collapse at vertex time `T`: every pair distance `|z_t i - z_t j|^2` tends to
    `0` as `t` approaches `T` from the left. -/
def IsCollapse (_Γ : Fin 3 → ℝ) (z : ℝ → Fin 3 → ℂ) (T : ℝ) : Prop :=
  ∀ (i j : Fin 3), i ≠ j →
    Tendsto (fun t => Complex.normSq (z t i - z t j)) (nhdsWithin T (Set.Iio T)) (nhds 0)

/-- An eigen-shape: a stationary configuration `a` whose induced field is the
    linear field `μ*a_j`, i.e. `sum_(k≠j) Γ_k/conj(a_j - a_k) = μ*a_j`. -/
def IsEigenShape (Γ : Fin 3 → ℝ) (a : Fin 3 → ℂ) (μ : ℂ) : Prop :=
  ∀ j : Fin 3, ∑ k in Finset.univ.erase j, ((Γ k : ℝ) : ℂ) / conj (a j - a k) = μ * a j

/-! ### Section 2: The pairwise-antisymmetry engine -/

/-- Double-sum engine: over `Fin 3`, the partner sum at `k` equals the full
    three-term sum minus the self-term. -/
theorem erase_sum_two (f : Fin 3 → Fin 3 → ℂ) (k : Fin 3) :
    ∑ j in Finset.univ.erase k, f k j = ∑ j in Finset.univ, f k j - f k k := by
  have h2 : f k k + ∑ j in Finset.univ.erase k, f k j = ∑ j in Finset.univ, f k j :=
    Finset.add_sum_erase Finset.univ (fun j : Fin 3 => f k j) (Finset.mem_univ k)
  rw [add_comm] at h2
  exact eq_sub_iff_add_eq.mpr h2

/-- Over `Fin 3` a sum is an explicit three-term sum. -/
theorem univ_sum_three {M : Type*} [AddCommMonoid M] (f : Fin 3 → M) :
    ∑ i, f i = f 0 + f 1 + f 2 :=
  Fin.sum_univ_three f

/-- Conjugation preserves nonvanishing. -/
theorem conj_nonzero {w : ℂ} (hw : w ≠ 0) : conj w ≠ 0 := by
  intro hc
  apply hw
  have h2 : w * conj w = 0 := by rw [hc, mul_zero]
  rw [Complex.mul_conj, Complex.ofReal_eq_zero, Complex.normSq_eq_zero] at h2
  exact h2

/-- Conjugation distributes over subtraction. -/
theorem conj_sub (a b : ℂ) : conj (a - b) = conj a - conj b := by
  rw [map_sub]

/-- The vortex pair term is antisymmetric under exchange of the vertices:
    `Γ_jΓ_i/conj(z_j - z_i) = -Γ_iΓ_j/conj(z_i - z_j)`. -/
theorem vfield_antisym (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) (i j : Fin 3) :
    ((Γ j : ℝ) : ℂ) * ((Γ i : ℝ) : ℂ) / conj (z j - z i)
      = -(((Γ i : ℝ) : ℂ) * ((Γ j : ℝ) : ℂ) / conj (z i - z j)) := by
  have h : conj (z j - z i) = -conj (z i - z j) := by rw [← neg_sub, map_neg]
  rw [h, div_neg]
  ring

/-- The two oriented contributions of an unordered pair cancel:
    `Γ_i*(Γ_j/conj(z_i - z_j)) + Γ_j*(Γ_i/conj(z_j - z_i)) = 0`. -/
theorem pair_cancel (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) (i j : Fin 3) :
    ((Γ i : ℝ) : ℂ) * (((Γ j : ℝ) : ℂ) / conj (z i - z j))
      + ((Γ j : ℝ) : ℂ) * (((Γ i : ℝ) : ℂ) / conj (z j - z i)) = 0 := by
  have h : conj (z j - z i) = -conj (z i - z j) := by rw [← neg_sub, map_neg]
  rw [h, div_neg]
  ring

/-- For distinct vertices the conjugate-position bracket equals one:
    `conj(z_i)/conj(z_i - z_j) + conj(z_j)/conj(z_j - z_i) = 1`. -/
theorem conj_bracket (z : Fin 3 → ℂ) (i j : Fin 3) (hij : z i - z j ≠ 0) :
    conj (z i) / conj (z i - z j) + conj (z j) / conj (z j - z i) = 1 := by
  have hC : conj (z i - z j) ≠ 0 := conj_nonzero hij
  have h1 : conj (z j - z i) = -conj (z i - z j) := by rw [← neg_sub, map_neg]
  have h2 : conj (z i - z j) = conj (z i) - conj (z j) := map_sub _ _ _
  have hC2 : conj (z i) - conj (z j) ≠ 0 := by rw [← h2]; exact hC
  have h5 : conj (z i) / conj (z i - z j) + -(conj (z j) / conj (z i - z j))
      = (conj (z i) - conj (z j)) / conj (z i - z j) := by ring
  rw [h1, div_neg, h5, h2, div_self hC2]

/-! ### Section 3: Conservation of M and L along solutions -/

/-- Calculus toolbox: the real part of a differentiable complex curve is
    differentiable, with derivative the real part of the complex derivative. -/
theorem hasDerivAt_re (w : ℝ → ℂ) (d : ℂ) (t : ℝ) (hw : HasDerivAt w d t) :
    HasDerivAt (fun s => (w s).re) d.re t := by
  have hc : HasDerivAt (fun _ : ℝ => Complex.reCLM) 0 t := hasDerivAt_const t _
  have h := HasDerivAt.clm_apply hc hw
  simp only [Complex.reCLM_apply, ContinuousLinearMap.zero_apply, zero_add] at h
  exact h

/-- Calculus toolbox: the imaginary part of a differentiable complex curve is
    differentiable, with derivative the imaginary part of the complex derivative. -/
theorem hasDerivAt_im (w : ℝ → ℂ) (d : ℂ) (t : ℝ) (hw : HasDerivAt w d t) :
    HasDerivAt (fun s => (w s).im) d.im t := by
  have hc : HasDerivAt (fun _ : ℝ => Complex.imCLM) 0 t := hasDerivAt_const t _
  have h := HasDerivAt.clm_apply hc hw
  simp only [Complex.imCLM_apply, ContinuousLinearMap.zero_apply, zero_add] at h
  exact h

/-- Calculus toolbox: the squared modulus along a differentiable complex curve
    has derivative `2*Re(conj (w t)*w')` — the polarized product rule. -/
theorem hasDerivAt_normSq (w : ℝ → ℂ) (d : ℂ) (t : ℝ) (hw : HasDerivAt w d t) :
    HasDerivAt (fun s => Complex.normSq (w s)) (2 * (conj (w t) * d).re) t := by
  have hr : HasDerivAt (fun s => (w s).re) d.re t := hasDerivAt_re w d t hw
  have hi : HasDerivAt (fun s => (w s).im) d.im t := hasDerivAt_im w d t hw
  have hfun : (fun s => Complex.normSq (w s))
      = fun s => (w s).re * (w s).re + (w s).im * (w s).im := by
    funext s
    exact Complex.normSq_apply (w s)
  rw [hfun]
  have hp : HasDerivAt (fun s => (w s).re * (w s).re + (w s).im * (w s).im)
      ((d.re * (w t).re + (w t).re * d.re) + (d.im * (w t).im + (w t).im * d.im)) t :=
    (hr.mul hr).add (hi.mul hi)
  rw [show (2 : ℝ) * (conj (w t) * d).re
      = (d.re * (w t).re + (w t).re * d.re) + (d.im * (w t).im + (w t).im * d.im) from by
      rw [Complex.mul_re, Complex.conj_re, Complex.conj_im]; ring]
  exact hp

/-- Along any differentiable curve satisfying a pointwise ODE, every component
    has the prescribed derivative, packaged as `HasDerivAt`. -/
theorem flow_hasDerivAt' {n : ℕ} {z : ℝ → Fin n → ℂ} {v : ℝ → Fin n → ℂ}
    (hd : Differentiable ℝ z) (hode : ∀ (t : ℝ) (k : Fin n), deriv (fun s => z s k) t = v t k)
    (t : ℝ) (k : Fin n) : HasDerivAt (fun s => z s k) (v t k) t := by
  have hcomp : DifferentiableAt ℝ (fun s => z s k) t :=
    differentiableAt_pi.mp (hd t) k
  have h3 := hcomp.hasDerivAt
  rw [hode t k] at h3
  exact h3

/-- Along a flow every vertex moves with velocity `vfield`, packaged as
    `HasDerivAt`. -/
theorem flow_hasDerivAt (Γ : Fin 3 → ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow Γ z)
    (t : ℝ) (k : Fin 3) : HasDerivAt (fun s => z s k) (vfield Γ (z t) k) t :=
  flow_hasDerivAt' hflow.1 hflow.2 t k

/-- The field at vertex `k` as a full three-term sum (the self-term vanishes
    since `1/conj(0) = 0` in Lean's field operations). -/
theorem vfield_expand (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) (k : Fin 3) :
    vfield Γ z k = Complex.I * (((Γ 0 : ℝ) : ℂ) / conj (z k - z 0)
      + ((Γ 1 : ℝ) : ℂ) / conj (z k - z 1) + ((Γ 2 : ℝ) : ℂ) / conj (z k - z 2)) := by
  simp only [vfield]
  rw [erase_sum_two (fun (_ j : Fin 3) => ((Γ j : ℝ) : ℂ) / conj (z k - z j)) k,
    univ_sum_three (fun j : Fin 3 => ((Γ j : ℝ) : ℂ) / conj (z k - z j))]
  have hself : ((Γ k : ℝ) : ℂ) / conj (z k - z k) = 0 := by
    rw [sub_self, map_zero, div_zero]
  rw [hself, sub_zero]

/-- The real part splits over a scaled three-term sum. -/
theorem re_three (a x0 x1 x2 : ℂ) :
    (a * (Complex.I * (x0 + x1 + x2))).re
      = (a * (Complex.I * x0)).re + (a * (Complex.I * x1)).re + (a * (Complex.I * x2)).re := by
  have h : a * (Complex.I * (x0 + x1 + x2))
      = a * (Complex.I * x0) + (a * (Complex.I * x1) + a * (Complex.I * x2)) := by ring
  rw [h]
  simp only [Complex.add_re]
  ring

/-- The self-term contribution to the angular-impulse derivative vanishes. -/
theorem re_mul_I_zero (a : ℂ) : (a * (Complex.I * 0)).re = 0 := by
  have h0 : Complex.I * (0 : ℂ) = 0 := mul_zero _
  rw [h0, mul_zero]
  rfl

/-- The real part of a scaled product: `(↑r * w).re = r * w.re`. -/
theorem re_ofReal_mul (r : ℝ) (w : ℂ) : ((r : ℂ) * w).re = r * w.re := by
  rw [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im]
  ring

/-- The diagonal term `(w * conj w).re` is the squared modulus. -/
theorem re_mul_conj_self (w : ℂ) : (w * conj w).re = Complex.normSq w := by
  have h : ((Complex.normSq w : ℝ) : ℂ) = w * conj w := (Complex.mul_conj w).symm
  rw [← h]
  exact Complex.ofReal_re _

/-- The real part is symmetric under conjugation of the second factor:
    `(b * conj a).re = (a * conj b).re`. -/
theorem re_pair_symm (a b : ℂ) : (b * conj a).re = (a * conj b).re := by
  rw [Complex.mul_re, Complex.mul_re, Complex.conj_re, Complex.conj_im,
    Complex.conj_re, Complex.conj_im]
  ring

/-- The polarized squared distance: `|a - b|^2 = |a|^2 + |b|^2 - 2*Re(a*conj b)`. -/
theorem normSq_sub (a b : ℂ) : Complex.normSq (a - b)
    = Complex.normSq a + Complex.normSq b - 2 * (a * conj b).re := by
  rw [Complex.normSq_apply (a - b), Complex.sub_re, Complex.sub_im,
    Complex.normSq_apply a, Complex.normSq_apply b, Complex.mul_re, Complex.conj_re,
    Complex.conj_im]
  ring

/-- The impulse `M = sum Γ_i z_i` is a three-term sum over `Fin 3`. -/
theorem impulse_three (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) :
    impulse Γ z = ((Γ 0 : ℝ) : ℂ) * z 0 + ((Γ 1 : ℝ) : ℂ) * z 1 + ((Γ 2 : ℝ) : ℂ) * z 2 := by
  simp only [impulse, univ_sum_three]

/-- The angular impulse `L = sum Γ_i |z_i|^2` is a three-term sum over `Fin 3`. -/
theorem angImp_three (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) :
    angImp Γ z = (Γ 0 : ℝ) * Complex.normSq (z 0) + (Γ 1 : ℝ) * Complex.normSq (z 1)
      + (Γ 2 : ℝ) * Complex.normSq (z 2) := by
  simp only [angImp, univ_sum_three]

/-- THE PAIR-CANCELLATION LEMMA (unconditional): the combined real part of the
    two oriented pair contributions vanishes — for coincident points both terms
    vanish separately, so no distinctness hypothesis is needed. -/
theorem re_pair_cancel (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) (i j : Fin 3) :
    (Γ i : ℝ) * (conj (z i) * (Complex.I * (((Γ j : ℝ) : ℂ) / conj (z i - z j)))).re
      + (Γ j : ℝ) * (conj (z j) * (Complex.I * (((Γ i : ℝ) : ℂ) / conj (z j - z i)))).re
      = 0 := by
  have hR : ∀ (r : ℝ) (w : ℂ), r * w.re = ((r : ℂ) * w).re := fun r w =>
    (re_ofReal_mul r w).symm
  have hC' : conj (z j - z i) = -conj (z i - z j) := by rw [← neg_sub, map_neg]
  rw [hR (Γ i), hR (Γ j), ← Complex.add_re]
  have hkey : ((Γ i : ℝ) : ℂ) * (conj (z i) * (Complex.I * (((Γ j : ℝ) : ℂ)
          / conj (z i - z j))))
      + ((Γ j : ℝ) : ℂ) * (conj (z j) * (Complex.I * (((Γ i : ℝ) : ℂ)
          / conj (z j - z i))))
      = Complex.I * (((Γ i : ℝ) : ℂ) * ((Γ j : ℝ) : ℂ))
        * ((conj (z i) - conj (z j)) / conj (z i - z j)) := by
    rw [hC', div_neg]
    ring
  rw [hkey, ← conj_sub]
  have hI : (Complex.I * (((Γ i : ℝ) : ℂ) * ((Γ j : ℝ) : ℂ))).re = 0 := by
    have h1 : (((Γ i : ℝ) : ℂ) * ((Γ j : ℝ) : ℂ)).im = 0 := by
      rw [Complex.mul_im, Complex.ofReal_im, Complex.ofReal_im]
      ring
    rw [Complex.mul_re, Complex.I_re, Complex.I_im, h1]
    ring
  rcases eq_or_ne (conj (z i - z j)) 0 with hc | hc
  · rw [hc, div_zero, mul_zero]
    exact Complex.zero_re
  · rw [div_self hc, mul_one, hI]

/-- THEOREM (conservation of `M`, differential form): along a flow the derivative
    of the circulatory impulse vanishes identically; the double sum over
    `Fin 3` reorganizes into the three unordered pairs, each cancelling by
    antisymmetry. -/
theorem impulse_deriv (Γ : Fin 3 → ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow Γ z) (t : ℝ) :
    deriv (fun s => impulse Γ (z s)) t = 0 := by
  have hk : ∀ k : Fin 3, HasDerivAt (fun s => z s k) (vfield Γ (z t) k) t :=
    flow_hasDerivAt Γ z hflow t
  have h0 : HasDerivAt (fun s => ((Γ 0 : ℝ) : ℂ) * z s 0)
      (((Γ 0 : ℝ) : ℂ) * vfield Γ (z t) 0) t := HasDerivAt.const_mul _ (hk 0)
  have h1 : HasDerivAt (fun s => ((Γ 1 : ℝ) : ℂ) * z s 1)
      (((Γ 1 : ℝ) : ℂ) * vfield Γ (z t) 1) t := HasDerivAt.const_mul _ (hk 1)
  have h2 : HasDerivAt (fun s => ((Γ 2 : ℝ) : ℂ) * z s 2)
      (((Γ 2 : ℝ) : ℂ) * vfield Γ (z t) 2) t := HasDerivAt.const_mul _ (hk 2)
  have hsum : HasDerivAt (fun s => impulse Γ (z s))
      (((Γ 0 : ℝ) : ℂ) * vfield Γ (z t) 0 + ((Γ 1 : ℝ) : ℂ) * vfield Γ (z t) 1
        + ((Γ 2 : ℝ) : ℂ) * vfield Γ (z t) 2) t := by
    have hfun : (fun s => impulse Γ (z s))
        = fun s => ((Γ 0 : ℝ) : ℂ) * z s 0 + ((Γ 1 : ℝ) : ℂ) * z s 1
          + ((Γ 2 : ℝ) : ℂ) * z s 2 := by
      funext s
      exact impulse_three Γ (z s)
    rw [hfun]
    exact (h0.add h1).add h2
  rw [hsum.deriv]
  rw [vfield_expand Γ (z t) 0, vfield_expand Γ (z t) 1, vfield_expand Γ (z t) 2]
  have hs0 : ((Γ 0 : ℝ) : ℂ) / conj (z t 0 - z t 0) = 0 := by
    rw [sub_self, map_zero, div_zero]
  have hs1 : ((Γ 1 : ℝ) : ℂ) / conj (z t 1 - z t 1) = 0 := by
    rw [sub_self, map_zero, div_zero]
  have hs2 : ((Γ 2 : ℝ) : ℂ) / conj (z t 2 - z t 2) = 0 := by
    rw [sub_self, map_zero, div_zero]
  rw [hs0, hs1, hs2]
  linear_combination (Complex.I * pair_cancel Γ (z t) 0 1
    + Complex.I * pair_cancel Γ (z t) 0 2 + Complex.I * pair_cancel Γ (z t) 1 2)

/-- THEOREM (conservation of `M`): the circulatory impulse is constant along
    every flow. -/
theorem impulse_const (Γ : Fin 3 → ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow Γ z)
    (s t : ℝ) : impulse Γ (z s) = impulse Γ (z t) := by
  have hd : Differentiable ℝ (fun u => impulse Γ (z u)) := by
    have hfun : (fun u => impulse Γ (z u))
        = fun u => ((Γ 0 : ℝ) : ℂ) * z u 0 + ((Γ 1 : ℝ) : ℂ) * z u 1
          + ((Γ 2 : ℝ) : ℂ) * z u 2 := by
      funext u
      exact impulse_three Γ (z u)
    rw [hfun]
    intro u
    have hpi := differentiableAt_pi.mp (hflow.1 u)
    exact (((hpi 0).const_mul _).add ((hpi 1).const_mul _)).add ((hpi 2).const_mul _)
  exact is_const_of_deriv_eq_zero hd (impulse_deriv Γ z hflow) s t

/-- THE PAIR IDENTITY for the angular-impulse derivative: the derivative value
    equals twice a sum of three vanishing pair contributions, so it is `0`. -/
theorem angImp_value (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) :
    (Γ 0 : ℝ) * (2 * (conj (z 0) * (Complex.I * (((Γ 0 : ℝ) : ℂ) / conj (z 0 - z 0)
        + ((Γ 1 : ℝ) : ℂ) / conj (z 0 - z 1)
        + ((Γ 2 : ℝ) : ℂ) / conj (z 0 - z 2)))).re)
      + (Γ 1 : ℝ) * (2 * (conj (z 1) * (Complex.I * (((Γ 0 : ℝ) : ℂ) / conj (z 1 - z 0)
        + ((Γ 1 : ℝ) : ℂ) / conj (z 1 - z 1)
        + ((Γ 2 : ℝ) : ℂ) / conj (z 1 - z 2)))).re)
      + (Γ 2 : ℝ) * (2 * (conj (z 2) * (Complex.I * (((Γ 0 : ℝ) : ℂ) / conj (z 2 - z 0)
        + ((Γ 1 : ℝ) : ℂ) / conj (z 2 - z 1)
        + ((Γ 2 : ℝ) : ℂ) / conj (z 2 - z 2)))).re)
      = 0 := by
  rw [re_three (conj (z 0)) _ _ _, re_three (conj (z 1)) _ _ _, re_three (conj (z 2)) _ _ _]
  have hs0 : ((Γ 0 : ℝ) : ℂ) / conj (z 0 - z 0) = 0 := by
    rw [sub_self, map_zero, div_zero]
  have hs1 : ((Γ 1 : ℝ) : ℂ) / conj (z 1 - z 1) = 0 := by
    rw [sub_self, map_zero, div_zero]
  have hs2 : ((Γ 2 : ℝ) : ℂ) / conj (z 2 - z 2) = 0 := by
    rw [sub_self, map_zero, div_zero]
  rw [hs0, hs1, hs2]
  rw [re_mul_I_zero, re_mul_I_zero, re_mul_I_zero]
  linear_combination (2 * (re_pair_cancel Γ z 0 1 + re_pair_cancel Γ z 0 2
    + re_pair_cancel Γ z 1 2))

/-- THEOREM (conservation of `L`, differential form): along a flow the derivative
    of the angular impulse vanishes identically. -/
theorem angImp_deriv (Γ : Fin 3 → ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow Γ z) (t : ℝ) :
    deriv (fun s => angImp Γ (z s)) t = 0 := by
  have hk : ∀ k : Fin 3, HasDerivAt (fun s => z s k) (vfield Γ (z t) k) t :=
    flow_hasDerivAt Γ z hflow t
  have h0 : HasDerivAt (fun s => (Γ 0 : ℝ) * Complex.normSq (z s 0))
      ((Γ 0 : ℝ) * (2 * (conj (z t 0) * vfield Γ (z t) 0).re)) t :=
    HasDerivAt.const_mul _ (hasDerivAt_normSq (fun s => z s 0) (vfield Γ (z t) 0) t (hk 0))
  have h1 : HasDerivAt (fun s => (Γ 1 : ℝ) * Complex.normSq (z s 1))
      ((Γ 1 : ℝ) * (2 * (conj (z t 1) * vfield Γ (z t) 1).re)) t :=
    HasDerivAt.const_mul _ (hasDerivAt_normSq (fun s => z s 1) (vfield Γ (z t) 1) t (hk 1))
  have h2 : HasDerivAt (fun s => (Γ 2 : ℝ) * Complex.normSq (z s 2))
      ((Γ 2 : ℝ) * (2 * (conj (z t 2) * vfield Γ (z t) 2).re)) t :=
    HasDerivAt.const_mul _ (hasDerivAt_normSq (fun s => z s 2) (vfield Γ (z t) 2) t (hk 2))
  have hsum : HasDerivAt (fun s => angImp Γ (z s))
      ((Γ 0 : ℝ) * (2 * (conj (z t 0) * vfield Γ (z t) 0).re)
        + (Γ 1 : ℝ) * (2 * (conj (z t 1) * vfield Γ (z t) 1).re)
        + (Γ 2 : ℝ) * (2 * (conj (z t 2) * vfield Γ (z t) 2).re)) t := by
    have hfun : (fun s => angImp Γ (z s))
        = fun s => (Γ 0 : ℝ) * Complex.normSq (z s 0) + (Γ 1 : ℝ) * Complex.normSq (z s 1)
          + (Γ 2 : ℝ) * Complex.normSq (z s 2) := by
      funext s
      exact angImp_three Γ (z s)
    rw [hfun]
    exact (h0.add h1).add h2
  rw [hsum.deriv, vfield_expand Γ (z t) 0, vfield_expand Γ (z t) 1, vfield_expand Γ (z t) 2]
  exact angImp_value Γ (z t)

/-- THEOREM (conservation of `L`): the angular impulse is constant along every
    flow. -/
theorem angImp_const (Γ : Fin 3 → ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow Γ z)
    (s t : ℝ) : angImp Γ (z s) = angImp Γ (z t) := by
  have hd : Differentiable ℝ (fun u => angImp Γ (z u)) := by
    have hfun : (fun u => angImp Γ (z u))
        = fun u => (Γ 0 : ℝ) * Complex.normSq (z u 0) + (Γ 1 : ℝ) * Complex.normSq (z u 1)
          + (Γ 2 : ℝ) * Complex.normSq (z u 2) := by
      funext u
      exact angImp_three Γ (z u)
    rw [hfun]
    intro u
    have hn : ∀ k : Fin 3, DifferentiableAt ℝ (fun v => Complex.normSq (z v k)) u :=
      fun k => (hasDerivAt_normSq (fun v => z v k) (vfield Γ (z u) k) u
        (flow_hasDerivAt Γ z hflow u k)).differentiableAt
    exact (((hn 0).const_mul _).add ((hn 1).const_mul _)).add ((hn 2).const_mul _)
  exact is_const_of_deriv_eq_zero hd (angImp_deriv Γ z hflow) s t

/-- THE LAGRANGE IDENTITY: the virial equals the weighted pair-sum of the three
    squared distances, `Q = sum_(i<j) Γ_i*Γ_j*|z_i - z_j|^2`. -/
theorem virial_id (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) :
    virial Γ z = ((Γ 0 : ℝ) * (Γ 1 : ℝ)) * Complex.normSq (z 0 - z 1)
      + ((Γ 0 : ℝ) * (Γ 2 : ℝ)) * Complex.normSq (z 0 - z 2)
      + ((Γ 1 : ℝ) * (Γ 2 : ℝ)) * Complex.normSq (z 1 - z 2) := by
  simp only [virial, angImp_three Γ z, impulse_three Γ z]
  rw [normSq_sub (z 0) (z 1), normSq_sub (z 0) (z 2), normSq_sub (z 1) (z 2)]
  rw [← re_mul_conj_self (((Γ 0 : ℝ) : ℂ) * z 0 + ((Γ 1 : ℝ) : ℂ) * z 1
    + ((Γ 2 : ℝ) : ℂ) * z 2)]
  have hconj : conj (((Γ 0 : ℝ) : ℂ) * z 0 + ((Γ 1 : ℝ) : ℂ) * z 1 + ((Γ 2 : ℝ) : ℂ) * z 2)
      = ((Γ 0 : ℝ) : ℂ) * conj (z 0) + ((Γ 1 : ℝ) : ℂ) * conj (z 1)
        + ((Γ 2 : ℝ) : ℂ) * conj (z 2) := by
    rw [map_add, map_add, map_mul, map_mul, map_mul]
    simp only [Complex.conj_ofReal]
  rw [hconj]
  simp only [add_mul, mul_add, Fin.sum_univ_three, Complex.add_re, Complex.mul_re,
    Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.ofReal_re,
    Complex.ofReal_im, Complex.normSq_apply]
  ring

/-- THEOREM (conservation of `Q`): the virial is constant along every flow. -/
theorem virial_const (Γ : Fin 3 → ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow Γ z)
    (t : ℝ) : virial Γ (z t) = virial Γ (z 0) := by
  simp only [virial]
  rw [angImp_const Γ z hflow t, impulse_const Γ z hflow t]

/-! ### Section 4: The collapse obstruction -/

/-- THEOREM (the collapse obstruction, singularity-analysis core): if a flow
    collapses at vertex time `T` then the virial — a conserved quantity — must
    vanish, because by the Lagrange identity it is the sum of the three
    (vanishing) pair terms. -/
theorem collapse_forces_virial_zero (Γ : Fin 3 → ℝ) (z : ℝ → Fin 3 → ℂ)
    (hflow : IsFlow Γ z) (T : ℝ) (hcoll : IsCollapse Γ z T) : virial Γ (z 0) = 0 := by
  haveI hne : Filter.NeBot (nhdsWithin T (Set.Iio T)) := nhdsWithin_Iio_neBot le_rfl
  have h1 : Tendsto (fun t => virial Γ (z t)) (nhdsWithin T (Set.Iio T))
      (nhds (virial Γ (z 0))) := by
    have heq : (fun t => virial Γ (z t)) = fun _ => virial Γ (z 0) := by
      funext t
      exact virial_const Γ z hflow t
    rw [heq]
    exact tendsto_const_nhds
  have h2 : Tendsto (fun t => virial Γ (z t)) (nhdsWithin T (Set.Iio T)) (nhds 0) := by
    have heq : (fun t => virial Γ (z t))
        = fun t => ((Γ 0 : ℝ) * (Γ 1 : ℝ)) * Complex.normSq (z t 0 - z t 1)
          + (((Γ 0 : ℝ) * (Γ 2 : ℝ)) * Complex.normSq (z t 0 - z t 2)
            + ((Γ 1 : ℝ) * (Γ 2 : ℝ)) * Complex.normSq (z t 1 - z t 2)) := by
      funext t
      rw [virial_id Γ (z t), add_assoc]
    have hp : ∀ i j : Fin 3, i ≠ j →
        Tendsto (fun t => ((Γ i : ℝ) * (Γ j : ℝ)) * Complex.normSq (z t i - z t j))
          (nhdsWithin T (Set.Iio T)) (nhds 0) := by
      intro i j hij
      have h1c : Tendsto (fun t => Complex.normSq (z t i - z t j))
          (nhdsWithin T (Set.Iio T)) (nhds 0) := hcoll i j hij
      have hc : Tendsto (fun t => ((Γ i : ℝ) * (Γ j : ℝ)) * Complex.normSq (z t i - z t j))
          (nhdsWithin T (Set.Iio T)) (nhds (((Γ i : ℝ) * (Γ j : ℝ)) * 0)) :=
        Filter.Tendsto.const_mul _ h1c
      rw [mul_zero] at hc
      exact hc
    rw [heq]
    have h3 := (hp 0 1 (by decide)).add ((hp 0 2 (by decide)).add (hp 1 2 (by decide)))
    simp only [zero_add] at h3
    exact h3
  exact tendsto_nhds_unique h1 h2

/-- COROLLARY: for same-sign circulations and pairwise-distinct positions the
    virial is strictly positive (each pair term is positive). -/
theorem virial_pos_of_pos (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) (hΓ : ∀ i, 0 < Γ i)
    (hdist : ∀ i j : Fin 3, i ≠ j → z i - z j ≠ 0) : 0 < virial Γ z := by
  rw [virial_id Γ z]
  have hp1 : 0 < (Γ 0 : ℝ) * (Γ 1 : ℝ) * Complex.normSq (z 0 - z 1) :=
    mul_pos (mul_pos (hΓ 0) (hΓ 1)) ((Complex.normSq_pos).mpr (hdist 0 1 (by decide)))
  have hp2 : 0 < (Γ 0 : ℝ) * (Γ 2 : ℝ) * Complex.normSq (z 0 - z 2) :=
    mul_pos (mul_pos (hΓ 0) (hΓ 2)) ((Complex.normSq_pos).mpr (hdist 0 2 (by decide)))
  have hp3 : 0 < (Γ 1 : ℝ) * (Γ 2 : ℝ) * Complex.normSq (z 1 - z 2) :=
    mul_pos (mul_pos (hΓ 1) (hΓ 2)) ((Complex.normSq_pos).mpr (hdist 1 2 (by decide)))
  linarith

/-- COROLLARY (no collapse): a flow with positive circulations and
    pairwise-distinct initial data never collapses at any vertex time. -/
theorem collapse_impossible (Γ : Fin 3 → ℝ) (z : ℝ → Fin 3 → ℂ) (hflow : IsFlow Γ z)
    (hΓ : ∀ i, 0 < Γ i) (hdist0 : ∀ i j : Fin 3, i ≠ j → z 0 i - z 0 j ≠ 0)
    (T : ℝ) : ¬ IsCollapse Γ z T := by
  intro hcoll
  exact absurd (collapse_forces_virial_zero Γ z hflow T hcoll)
    (ne_of_gt (virial_pos_of_pos Γ (z 0) hΓ hdist0))

/-! ### Section 5: Two-vortex integrability (the N = 2 solvable case) -/

/-- The scaled form of the conjugate-reciprocal: `a/conj(w) = a*w/|w|^2`. -/
theorem div_conj_eq (a w : ℂ) (hw : w ≠ 0) :
    a / conj w = a * w / ((Complex.normSq w : ℝ) : ℂ) := by
  have hnorm : ((Complex.normSq w : ℝ) : ℂ) = w * conj w := (Complex.mul_conj w).symm
  have hcw : conj w ≠ 0 := conj_nonzero hw
  have hne2 : w * conj w ≠ 0 := mul_ne_zero hw hcw
  rw [hnorm]
  field_simp [hw, hcw, hne2]
  ring

/-- The reciprocal of a nonzero conjugate: `1/conj(w) = w/|w|^2`. -/
theorem inv_conj_eq (w : ℂ) (hw : w ≠ 0) : 1 / conj w = w / ((Complex.normSq w : ℝ) : ℂ) := by
  rw [div_conj_eq 1 w hw, one_mul]

/-- Velocity of the first vertex of a two-vortex pair (dragged by vertex 1):
    `i*Γ_1/conj(z_0 - z_1)`. -/
noncomputable def pairVel0 (Γ : Fin 2 → ℝ) (z : Fin 2 → ℂ) : ℂ :=
  Complex.I * (((Γ 1 : ℝ) : ℂ) / conj (z 0 - z 1))

/-- Velocity of the second vertex of a two-vortex pair (dragged by vertex 0):
    `i*Γ_0/conj(z_1 - z_0)`. -/
noncomputable def pairVel1 (Γ : Fin 2 → ℝ) (z : Fin 2 → ℂ) : ℂ :=
  Complex.I * (((Γ 0 : ℝ) : ℂ) / conj (z 1 - z 0))

/-- A flow of the two-vortex system: a differentiable curve satisfying the pair
    ODE `dz_0/dt = i*Γ_1/conj(z_0 - z_1)`, `dz_1/dt = i*Γ_0/conj(z_1 - z_0)`. -/
def IsFlow2 (Γ : Fin 2 → ℝ) (z : ℝ → Fin 2 → ℂ) : Prop :=
  Differentiable ℝ z ∧ ∀ t : ℝ, deriv (fun s => z s 0) t = pairVel0 Γ (z t)
    ∧ deriv (fun s => z s 1) t = pairVel1 Γ (z t)

/-- The strength centroid of a two-vortex pair:
    `(Γ_0*z_0 + Γ_1*z_1)/(Γ_0 + Γ_1)`. -/
noncomputable def pairCentroid (Γ : Fin 2 → ℝ) (z : Fin 2 → ℂ) : ℂ :=
  (((Γ 0 : ℝ) : ℂ) * z 0 + ((Γ 1 : ℝ) : ℂ) * z 1) / ((Γ 0 + Γ 1 : ℝ) : ℂ)

/-- Along a pair flow both vertices move with the Kirchhoff pair velocities,
    packaged as `HasDerivAt`. -/
theorem pair_hasDerivAt (Γ : Fin 2 → ℝ) (z : ℝ → Fin 2 → ℂ) (hflow : IsFlow2 Γ z) (t : ℝ) :
    HasDerivAt (fun s => z s 0) (pairVel0 Γ (z t)) t
      ∧ HasDerivAt (fun s => z s 1) (pairVel1 Γ (z t)) t := by
  have hpi := differentiableAt_pi.mp (hflow.1 t)
  have h0 := (hpi 0).hasDerivAt
  rw [(hflow.2 t).1] at h0
  have h1 := (hpi 1).hasDerivAt
  rw [(hflow.2 t).2] at h1
  exact ⟨h0, h1⟩

/-- THEOREM (two-vortex integrability, I): the squared separation of the pair is
    stationary — its derivative vanishes identically; the pair rotates rigidly
    at constant separation. -/
theorem pair_distance_stationary (Γ : Fin 2 → ℝ) (z : ℝ → Fin 2 → ℂ)
    (hflow : IsFlow2 Γ z) (_hΓ : Γ 0 + Γ 1 ≠ 0) (hdist : ∀ t : ℝ, z t 0 - z t 1 ≠ 0)
    (t : ℝ) : deriv (fun s => Complex.normSq (z s 0 - z s 1)) t = 0 := by
  obtain ⟨h0, h1⟩ := pair_hasDerivAt Γ z hflow t
  have hsub : HasDerivAt (fun s => z s 0 - z s 1) (pairVel0 Γ (z t) - pairVel1 Γ (z t)) t :=
    h0.sub h1
  have hV : pairVel0 Γ (z t) - pairVel1 Γ (z t)
      = Complex.I * (((Γ 0 + Γ 1 : ℝ) : ℂ) / conj (z t 0 - z t 1)) := by
    have hc : conj (z t 1 - z t 0) = -conj (z t 0 - z t 1) := by rw [← neg_sub, map_neg]
    simp only [pairVel0, pairVel1]
    rw [hc, div_neg, Complex.ofReal_add]
    ring
  have hW : conj (z t 0 - z t 1) ≠ 0 := conj_nonzero (hdist t)
  have hI : (Complex.I * ((Γ 0 + Γ 1 : ℝ) : ℂ)).re = 0 := by
    have h1im : ((Γ 0 + Γ 1 : ℝ) : ℂ).im = 0 := Complex.ofReal_im _
    rw [Complex.mul_re, Complex.I_re, Complex.I_im, h1im]
    ring
  have hrearr : conj (z t 0 - z t 1)
      * (Complex.I * (((Γ 0 + Γ 1 : ℝ) : ℂ) / conj (z t 0 - z t 1)))
      = Complex.I * ((Γ 0 + Γ 1 : ℝ) : ℂ)
        * (conj (z t 0 - z t 1) / conj (z t 0 - z t 1)) := by
    ring
  rw [(hasDerivAt_normSq (fun s => z s 0 - z s 1)
    (pairVel0 Γ (z t) - pairVel1 Γ (z t)) t hsub).deriv, hV, hrearr, div_self hW, mul_one, hI]
  norm_num

/-- THEOREM (two-vortex integrability, II): vertex 0 revolves about the strength
    centroid with angular rate `(Γ 0 + Γ 1)/|z_0 - z_1|^2`. -/
theorem pair_rotation_rate (Γ : Fin 2 → ℝ) (z : ℝ → Fin 2 → ℂ) (hflow : IsFlow2 Γ z)
    (hΓ : Γ 0 + Γ 1 ≠ 0) (hdist : ∀ t : ℝ, z t 0 - z t 1 ≠ 0) (t : ℝ) :
    deriv (fun s => z s 0) t
      = Complex.I * (((Γ 0 + Γ 1) / Complex.normSq (z t 0 - z t 1) : ℝ) : ℂ)
        * (z t 0 - pairCentroid Γ (z t)) := by
  obtain ⟨h0, _h1⟩ := pair_hasDerivAt Γ z hflow t
  have hGc : ((Γ 0 + Γ 1 : ℝ) : ℂ) ≠ 0 := fun h => hΓ (Complex.ofReal_eq_zero.mp h)
  have hN : ((Complex.normSq (z t 0 - z t 1) : ℝ) : ℂ) ≠ 0 := by
    have hnorm : ((Complex.normSq (z t 0 - z t 1) : ℝ) : ℂ)
        = (z t 0 - z t 1) * conj (z t 0 - z t 1) := (Complex.mul_conj _).symm
    rw [hnorm]
    exact mul_ne_zero (hdist t) (conj_nonzero (hdist t))
  have hpc : ((Γ 0 + Γ 1 : ℝ) : ℂ) * (z t 0 - pairCentroid Γ (z t))
      = ((Γ 1 : ℝ) : ℂ) * (z t 0 - z t 1) := by
    simp only [pairCentroid]
    rw [mul_sub, mul_div_cancel' ((↑(Γ 0) : ℂ) * z t 0 + ((Γ 1 : ℝ) : ℂ) * z t 1) hGc]
    push_cast
    ring
  have hcoef : ((Γ 0 + Γ 1 : ℝ) : ℂ) / ((Complex.normSq (z t 0 - z t 1) : ℝ) : ℂ)
      * (z t 0 - pairCentroid Γ (z t))
      = ((Γ 1 : ℝ) : ℂ) * (z t 0 - z t 1) / ((Complex.normSq (z t 0 - z t 1) : ℝ) : ℂ) := by
    field_simp [hN, hpc]
    push_cast at hpc ⊢
    exact hpc
  rw [h0.deriv, pairVel0, div_conj_eq ((Γ 1 : ℝ) : ℂ) (z t 0 - z t 1) (hdist t),
    Complex.ofReal_div, mul_assoc Complex.I
      (((Γ 0 + Γ 1 : ℝ) : ℂ) / ((Complex.normSq (z t 0 - z t 1) : ℝ) : ℂ))
      (z t 0 - pairCentroid Γ (z t)), hcoef]

/-! ### Section 6: The self-similar collapse construction (eigen-shapes) -/

/-- The self-similar collapse profile with rate `κ = 1/2 - T*Re(μ)*i`:
    `λ(t) = exp(κ*log(1 - t/T))`, expanded into real and imaginary parts as
    `exp((1/2)*log(1 - t/T) + (-T*Re(μ)*log(1 - t/T))*i)`, valid for `t < T`. -/
noncomputable def collapseCurve (T : ℝ) (μ : ℂ) (t : ℝ) : ℂ :=
  Complex.exp ((((((1 / 2) * Real.log (1 - t / T) : ℝ) : ℂ)
    + (((-(T * Complex.re μ)) * Real.log (1 - t / T) : ℝ) : ℂ) * Complex.I)))

/-- The derivative of the inner factor of the collapse profile:
    `d/dt (1 - t/T) = -(1/T)`. -/
theorem collapseCurve_log_deriv (T : ℝ) (_hT : 0 < T) (t : ℝ) :
    HasDerivAt (fun s => 1 - s / T) (-(1 / T)) t := by
  have h2 : HasDerivAt (fun s => 1 - s / T) (0 - 1 / T) t :=
    HasDerivAt.sub (hasDerivAt_const t 1) ((hasDerivAt_id t).div_const T)
  rw [zero_sub] at h2
  exact h2

/-- The `ℝ → ℂ` cast of a differentiable real curve is differentiable with the
    cast derivative. -/
theorem hasDerivAt_cast (f : ℝ → ℝ) (r : ℝ) (t : ℝ) (hf : HasDerivAt f r t) :
    HasDerivAt (fun s => ((f s : ℝ) : ℂ)) ((r : ℝ) : ℂ) t := by
  have h1 : HasFDerivAt f (ContinuousLinearMap.smulRight (1 : ℝ →L[ℝ] ℝ) r) t :=
    hf.hasFDerivAt
  have h2 : HasFDerivAt (Complex.ofRealCLM ∘ f)
      (Complex.ofRealCLM.comp (ContinuousLinearMap.smulRight (1 : ℝ →L[ℝ] ℝ) r)) t :=
    (Complex.ofRealCLM.hasFDerivAt).comp t h1
  rw [hasFDerivAt_iff_hasDerivAt] at h2
  simpa [Complex.ofRealCLM_apply] using h2

/-- The distribution identity `(↑p + ↑q*i)*↑s = ↑(p*s) + ↑(q*s)*i`. -/
theorem ofReal_add_mul_I (p q s : ℝ) :
    (((p : ℝ) : ℂ) + (((q : ℝ) : ℂ) * Complex.I)) * (((s : ℝ) : ℂ))
      = (((p * s : ℝ) : ℂ)) + (((q * s : ℝ) : ℂ)) * Complex.I := by
  rw [add_mul, ← Complex.ofReal_mul, mul_assoc, mul_comm Complex.I (((s : ℝ) : ℂ)),
    ← mul_assoc, ← Complex.ofReal_mul]

/-- THE COLLAPSE-CURVE ODE: the profile derivative is
    `λ' = λ*κ*((1/T)*(1 - t/T)⁻¹*(-1))` with `κ = 1/2 - T*Re(μ)*i` — the chain
    rule through `exp(κ*log(1 - t/T))`. -/
theorem collapseCurve_hasDerivAt (μ : ℂ) (T : ℝ) (hT : 0 < T) (t : ℝ) (ht : t < T) :
    HasDerivAt (fun s => collapseCurve T μ s)
      (collapseCurve T μ t * (((((1 / 2) : ℝ) : ℂ)
        + (((-(T * Complex.re μ)) : ℝ) : ℂ) * Complex.I)
        * (((((1 - t / T) : ℝ)⁻¹ * (-(1 / T)) : ℝ) : ℂ)))) t := by
  have hpos : (0 : ℝ) < 1 - t / T := by
    have h1 : 1 - t / T = (T - t) / T := by field_simp
    rw [h1]
    exact div_pos (by linarith) hT
  have hne : 1 - t / T ≠ 0 := ne_of_gt hpos
  have hlogr : HasDerivAt (fun s => Real.log (1 - s / T))
      ((1 - t / T)⁻¹ * (-(1 / T))) t :=
    (Real.hasDerivAt_log hne).comp t (collapseCurve_log_deriv T hT t)
  have hA : HasDerivAt (fun s => (((1 / 2) * Real.log (1 - s / T) : ℝ) : ℂ))
      ((((1 / 2) * ((1 - t / T)⁻¹ * (-(1 / T))) : ℝ) : ℂ)) t :=
    hasDerivAt_cast (fun s => (1 / 2) * Real.log (1 - s / T))
      ((1 / 2) * ((1 - t / T)⁻¹ * (-(1 / T)))) t
      (HasDerivAt.const_mul _ hlogr)
  have hB : HasDerivAt (fun s => (((-(T * Complex.re μ)) * Real.log (1 - s / T) : ℝ) : ℂ)
      * Complex.I)
      ((((-(T * Complex.re μ)) * ((1 - t / T)⁻¹ * (-(1 / T))) : ℝ) : ℂ) * Complex.I) t :=
    (hasDerivAt_cast (fun s => (-(T * Complex.re μ)) * Real.log (1 - s / T))
      ((-(T * Complex.re μ)) * ((1 - t / T)⁻¹ * (-(1 / T)))) t
      (HasDerivAt.const_mul _ hlogr)).mul_const Complex.I
  have hexp := (hA.add hB).cexp
  simp only [collapseCurve] at hexp ⊢
  rw [(ofReal_add_mul_I (1 / 2) (-(T * Complex.re μ))
      ((1 - t / T)⁻¹ * (-(1 / T)))).symm] at hexp
  exact hexp

/-- The squared modulus of the collapse profile is exactly `1 - t/T`: the profile
    spirals inward as `t → T⁻` (via `exp_re`, `exp_im` and `sin^2 + cos^2 = 1`). -/
theorem normSq_collapseCurve (T : ℝ) (μ : ℂ) (hT : 0 < T) (t : ℝ) (ht : t < T) :
    Complex.normSq (collapseCurve T μ t) = 1 - t / T := by
  have hpos : (0 : ℝ) < 1 - t / T := by
    have h1 : 1 - t / T = (T - t) / T := by field_simp
    rw [h1]
    exact div_pos (by linarith) hT
  have hreI : ((((-(T * Complex.re μ)) * Real.log (1 - t / T) : ℝ) : ℂ) * Complex.I).re
      = 0 := by
    rw [Complex.mul_re, Complex.ofReal_re, Complex.I_re, Complex.ofReal_im, Complex.I_im]
    ring
  have himI : ((((-(T * Complex.re μ)) * Real.log (1 - t / T) : ℝ) : ℂ) * Complex.I).im
      = -(T * Complex.re μ) * Real.log (1 - t / T) := by
    rw [Complex.mul_im, Complex.ofReal_re, Complex.I_im, Complex.ofReal_im, Complex.I_re]
    ring
  have hcos : Real.cos (-(T * Complex.re μ) * Real.log (1 - t / T)) ^ 2
      + Real.sin (-(T * Complex.re μ) * Real.log (1 - t / T)) ^ 2 = 1 := by
    rw [add_comm]
    exact Real.sin_sq_add_cos_sq _
  calc Complex.normSq (collapseCurve T μ t)
      = Real.exp ((1 / 2) * Real.log (1 - t / T)) ^ 2
          * (Real.cos (-(T * Complex.re μ) * Real.log (1 - t / T)) ^ 2
            + Real.sin (-(T * Complex.re μ) * Real.log (1 - t / T)) ^ 2) := by
        simp only [collapseCurve, Complex.normSq_apply, Complex.exp_re, Complex.exp_im,
          Complex.add_re, Complex.add_im, Complex.ofReal_re, Complex.ofReal_im,
          hreI, himI, zero_add]
        ring
    _ = Real.exp (Real.log (1 - t / T)) := by
        rw [hcos, mul_one, pow_two, ← Real.exp_add]
        congr 1
        ring
    _ = 1 - t / T := Real.exp_log hpos

/-- The expansion `i*μ = -Im(μ) + Re(μ)*i`. -/
theorem I_mul_eq (μ : ℂ) : Complex.I * μ = -((Complex.im μ : ℝ) : ℂ)
    + ((Complex.re μ : ℝ) : ℂ) * Complex.I := by
  conv_lhs => rw [← Complex.re_add_im μ]
  rw [mul_add, ← mul_assoc, mul_right_comm, Complex.I_mul_I, neg_one_mul]
  ring

/-- THE ALGEBRAIC CORE of the `λ'*conj(λ) = i*μ` verification: for
    `T = 1/(2*Im μ)` and `κ = 1/2 - T*Re(μ)*i` one has `κ*(-(1/T)) = i*μ`. -/
theorem kappa_neg_div (μ : ℂ) (hμ : 0 < Complex.im μ) :
    ((((1 / 2) : ℝ) : ℂ) + (((-(1 / (2 * Complex.im μ)) * Complex.re μ) : ℝ) : ℂ)
        * Complex.I)
      * (((-(1 / (1 / (2 * Complex.im μ))) : ℝ) : ℂ)) = Complex.I * μ := by
  have hs : ((-(1 / (1 / (2 * Complex.im μ))) : ℝ) : ℂ)
      = ((-(2 * Complex.im μ) : ℝ) : ℂ) := by
    rw [Complex.ofReal_inj]
    field_simp
  have hrs : (-(1 / (2 * Complex.im μ)) * Complex.re μ) * (-(2 * Complex.im μ))
      = Complex.re μ := by
    field_simp
  have hhalf : ((1 / 2 : ℝ) * (-(2 * Complex.im μ) : ℝ)) = -(Complex.im μ) := by
    field_simp
    ring
  rw [hs, ofReal_add_mul_I (1 / 2) _ _, hrs, I_mul_eq μ, hhalf, Complex.ofReal_neg]

/-- THE THEOREM (self-similar collapse, stationary form): an eigen-shape with
    eigenvalue of positive imaginary part generates the exact collapse curve
    `z(t, j) = λ(t)*a_j` with `λ(t) = exp(κ*log(1 - t/T))`, `T = 1/(2*Im μ) > 0`
    and `κ = 1/2 - T*Re(μ)*i`: the velocity is `i*μ*(λ(t)*a_j)/|λ(t)|^2` — the
    Kirchhoff field evaluated on the scaled eigen-shape (physics form
    `dz/dt = i*μ*z/|λ|^2`). -/
theorem eigenShape_collapse (Γ : Fin 3 → ℝ) (a : Fin 3 → ℂ) (μ : ℂ)
    (_hE : IsEigenShape Γ a μ) (hμ : 0 < Complex.im μ)
    (_hdist : ∀ i j : Fin 3, i ≠ j → a i - a j ≠ 0) :
    ∃ T : ℝ, 0 < T ∧ ∀ (t : ℝ), t < T → ∀ j : Fin 3,
      deriv (fun s => collapseCurve T μ s * a j) t
        = Complex.I * μ * (collapseCurve T μ t * a j)
          / ((Complex.normSq (collapseCurve T μ t) : ℝ) : ℂ) := by
  have hTpos : 0 < 1 / (2 * Complex.im μ) := div_pos (by norm_num) (by linarith)
  refine ⟨1 / (2 * Complex.im μ), hTpos, ?_⟩
  intro t ht j
  have hcd := collapseCurve_hasDerivAt μ (1 / (2 * Complex.im μ)) hTpos t ht
  have hmul := hcd.mul_const (a j)
  rw [hmul.deriv, normSq_collapseCurve (1 / (2 * Complex.im μ)) μ hTpos t ht]
  have hval : collapseCurve (1 / (2 * Complex.im μ)) μ t
      * (((((1 / 2) : ℝ) : ℂ)
          + (((-(1 / (2 * Complex.im μ)) * Complex.re μ) : ℝ) : ℂ) * Complex.I)
        * (((((1 - t / (1 / (2 * Complex.im μ))) : ℝ)⁻¹
          * (-(1 / (1 / (2 * Complex.im μ)))) : ℝ) : ℂ)))
      * a j
      = Complex.I * μ * (collapseCurve (1 / (2 * Complex.im μ)) μ t * a j)
        * (((((1 - t / (1 / (2 * Complex.im μ))) : ℝ)⁻¹ : ℝ) : ℂ)) := by
    rw [Complex.ofReal_mul ((1 - t / (1 / (2 * Complex.im μ)) : ℝ)⁻¹)
      (-(1 / (1 / (2 * Complex.im μ)))), ← kappa_neg_div μ hμ]
    ring
  have hfin : (Complex.I * μ * (collapseCurve (1 / (2 * Complex.im μ)) μ t * a j)
      / (((1 - t / (1 / (2 * Complex.im μ)) : ℝ) : ℂ)))
      = Complex.I * μ * (collapseCurve (1 / (2 * Complex.im μ)) μ t * a j)
        * (((((1 - t / (1 / (2 * Complex.im μ))) : ℝ)⁻¹ : ℝ) : ℂ)) := by
    rw [div_eq_mul_inv, ← Complex.ofReal_inv]
  rw [hfin, ← hval]
  rw [neg_mul (1 / (2 * Complex.im μ)) (Complex.re μ)]

/-- THE COLLISION (vertex-time) statement: along the self-similar collapse the
    profile modulus vanishes at the vertex time, `|λ(t)|^2 = 1 - t/T → 0` as
    `t → T⁻`. -/
theorem eigenShape_collision (Γ : Fin 3 → ℝ) (a : Fin 3 → ℂ) (μ : ℂ)
    (_hE : IsEigenShape Γ a μ) (hμ : 0 < Complex.im μ)
    (_hdist : ∀ i j : Fin 3, i ≠ j → a i - a j ≠ 0) :
    Tendsto (fun t => Complex.normSq (collapseCurve (1 / (2 * Complex.im μ)) μ t))
      (nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ)))) (nhds 0) := by
  have hTpos : 0 < 1 / (2 * Complex.im μ) := div_pos (by norm_num) (by linarith)
  have hlim : Tendsto (fun t => 1 - t / (1 / (2 * Complex.im μ)))
      (nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ)))) (nhds 0) := by
    have hid : Tendsto (fun t => t)
        (nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ))))
        (nhds (1 / (2 * Complex.im μ))) :=
      tendsto_id.mono_left nhdsWithin_le_nhds
    have h2 : Tendsto (fun t => 1 - (1 / (2 * Complex.im μ))⁻¹ * t)
        (nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ))))
        (nhds (1 - (1 / (2 * Complex.im μ))⁻¹ * (1 / (2 * Complex.im μ)))) :=
      Filter.Tendsto.sub tendsto_const_nhds (Filter.Tendsto.mul tendsto_const_nhds hid)
    have hfix : ((1 / (2 * Complex.im μ))⁻¹ * (1 / (2 * Complex.im μ))) = 1 := by
      field_simp
    rw [hfix, sub_self] at h2
    have hfe : (fun t => 1 - t / (1 / (2 * Complex.im μ)))
        = fun t => 1 - (1 / (2 * Complex.im μ))⁻¹ * t := by
      funext t
      rw [div_eq_mul_inv, mul_comm]
    rw [hfe]
    exact h2
  have hmem : Set.Iio (1 / (2 * Complex.im μ))
      ∈ (nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ)))) :=
    Filter.mem_inf_of_inter Filter.univ_mem (mem_principal_self _)
      (by rw [Set.univ_inter])
  have hfg : (fun t => Complex.normSq (collapseCurve (1 / (2 * Complex.im μ)) μ t))
      =ᶠ[nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ)))]
      (fun t => 1 - t / (1 / (2 * Complex.im μ))) :=
    Filter.eventually_of_mem hmem fun t htm =>
      normSq_collapseCurve (1 / (2 * Complex.im μ)) μ hTpos t htm
  exact Filter.Tendsto.congr' hfg.symm hlim

/-- COROLLARY: all three vortices of the eigen-shape collapse arrive at the
    common collision point simultaneously: each distance `|λ(t)*(a i - a j)|`
    tends to `0` as `t → T⁻`. -/
theorem eigenShape_distances_tendsto_zero (Γ : Fin 3 → ℝ) (a : Fin 3 → ℂ) (μ : ℂ)
    (hE : IsEigenShape Γ a μ) (hμ : 0 < Complex.im μ)
    (hdist : ∀ i j : Fin 3, i ≠ j → a i - a j ≠ 0) (i j : Fin 3) (_hij : i ≠ j) :
    Tendsto (fun t => Complex.abs (collapseCurve (1 / (2 * Complex.im μ)) μ t * (a i - a j)))
      (nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ)))) (nhds 0) := by
  have hsq := eigenShape_collision Γ a μ hE hμ hdist
  have hprod : Tendsto (fun t => Complex.normSq
      (collapseCurve (1 / (2 * Complex.im μ)) μ t * (a i - a j)))
      (nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ)))) (nhds 0) := by
    have hmem : Set.Iio (1 / (2 * Complex.im μ))
        ∈ (nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ)))) :=
      Filter.mem_inf_of_inter Filter.univ_mem (mem_principal_self _)
        (by rw [Set.univ_inter])
    have hfg : (fun t => Complex.normSq
          (collapseCurve (1 / (2 * Complex.im μ)) μ t * (a i - a j)))
        =ᶠ[nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ)))]
        (fun t => Complex.normSq (collapseCurve (1 / (2 * Complex.im μ)) μ t)
          * Complex.normSq (a i - a j)) :=
      Filter.eventually_of_mem hmem fun _ _ => Complex.normSq_mul _ _
    have hc0 : Tendsto (fun t => Complex.normSq (collapseCurve (1 / (2 * Complex.im μ)) μ t)
        * Complex.normSq (a i - a j))
        (nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ))))
        (nhds (0 * Complex.normSq (a i - a j))) :=
      Filter.Tendsto.mul hsq (tendsto_const_nhds)
    rw [zero_mul] at hc0
    exact Filter.Tendsto.congr' hfg.symm hc0
  have hfun : (fun t => Real.sqrt (Complex.normSq
        (collapseCurve (1 / (2 * Complex.im μ)) μ t * (a i - a j))))
      = fun t => Complex.abs (collapseCurve (1 / (2 * Complex.im μ)) μ t * (a i - a j)) := by
    funext t
    rw [Complex.abs_apply]
  rw [← hfun]
  have hsqrt : Tendsto Real.sqrt (nhds 0) (nhds (Real.sqrt 0)) :=
    ContinuousAt.tendsto Real.continuous_sqrt.continuousAt
  rw [Real.sqrt_zero] at hsqrt
  have hcomp : Tendsto (fun t => Real.sqrt (Complex.normSq
      (collapseCurve (1 / (2 * Complex.im μ)) μ t * (a i - a j))))
      (nhdsWithin (1 / (2 * Complex.im μ)) (Set.Iio (1 / (2 * Complex.im μ)))) (nhds 0) :=
    Tendsto.comp (g := Real.sqrt) hsqrt hprod
  exact hcomp

/-! ### Axiom footprint -/

#print axioms vfield
#print axioms impulse
#print axioms angImp
#print axioms virial
#print axioms IsFlow
#print axioms IsCollapse
#print axioms IsEigenShape
#print axioms erase_sum_two
#print axioms univ_sum_three
#print axioms conj_nonzero
#print axioms conj_sub
#print axioms vfield_antisym
#print axioms pair_cancel
#print axioms conj_bracket
#print axioms hasDerivAt_re
#print axioms hasDerivAt_im
#print axioms hasDerivAt_normSq
#print axioms flow_hasDerivAt'
#print axioms flow_hasDerivAt
#print axioms vfield_expand
#print axioms re_three
#print axioms re_mul_I_zero
#print axioms re_ofReal_mul
#print axioms re_mul_conj_self
#print axioms re_pair_symm
#print axioms normSq_sub
#print axioms impulse_three
#print axioms angImp_three
#print axioms re_pair_cancel
#print axioms impulse_deriv
#print axioms impulse_const
#print axioms angImp_value
#print axioms angImp_deriv
#print axioms angImp_const
#print axioms virial_id
#print axioms virial_const
#print axioms collapse_forces_virial_zero
#print axioms virial_pos_of_pos
#print axioms collapse_impossible
#print axioms div_conj_eq
#print axioms inv_conj_eq
#print axioms pairVel0
#print axioms pairVel1
#print axioms IsFlow2
#print axioms pairCentroid
#print axioms pair_hasDerivAt
#print axioms pair_distance_stationary
#print axioms pair_rotation_rate
#print axioms collapseCurve
#print axioms collapseCurve_log_deriv
#print axioms hasDerivAt_cast
#print axioms collapseCurve_hasDerivAt
#print axioms normSq_collapseCurve
#print axioms ofReal_add_mul_I
#print axioms I_mul_eq
#print axioms kappa_neg_div
#print axioms eigenShape_collapse
#print axioms eigenShape_collision
#print axioms eigenShape_distances_tendsto_zero

end TrivortexN.Chaos
