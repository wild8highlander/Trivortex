/-
SPDX-FileCopyrightText: 2026 Isaev Iskhak Khamzatovich
SPDX-License-Identifier: LicenseRef-Proprietary-Wild8Highlander-1.0
-/

import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.Data.Complex.BigOperators
import Mathlib.Tactic

/-!
# TRIVORTEX-N, file 12: the Lagrange correspondence between the vortex and Kepler problems

Statement (classical; Lagrange 1772 on the gravitational side, Kirchhoff 1876 on the
vortex side): the equilateral triangle is a relative equilibrium of BOTH the
point-vortex system and the Newtonian three-body problem, for ARBITRARY strengths.

* In the vortex system (scaled units `G = 2*pi = 1`: the field of a unit vortex is
  `i/conj(w)`), a triangle `z` with all sides of distinct vertices squared equal to
  `a^2 > 0` induces at vertex `k` the velocity
  `i * sum_(j≠k) Gamma_j / conj(z_k - z_j)`. The weighted pair-sum identity
  `sum_(j≠k) w_j*(z_j - z_k) = sum_i w_i z_i - (sum_i w_i) * z_k` turns this into a
  RIGID-MOTION field:
  - if `W = sum Gamma ≠ 0`, then `v_k = i*(W/a^2)*(z_k - c_Gamma)`: every vertex
    revolves about the strength centroid `c_Gamma` with the common angular velocity
    `W/a^2` — the vortex Lagrange family;
  - if `W = 0`, then `v_k = -i*(sum_i Gamma_i z_i)/a^2` is independent of `k`: the
    triangle TRANSLATES rigidly — the vortex dipole.
* In the Newtonian problem the acceleration of body `k` is
  `sum_(j≠k) G*m_j*(z_j - z_k)/|z_j - z_k|^3`, and the same pair-sum identity gives
  `a_k = (G*sum m/a^3)*(c_m - z_k)`: a centripetal field toward the mass centroid
  with `omega^2 = G*sum m/a^3` (Kepler's third law of the Lagrange solution) — for
  ARBITRARY masses, with no `m_k` factor.

Consequently the two families meet at exactly one scale: the vortex rate `W/a^2`
equals the Kepler rate `sqrt(G*sum m/a^3)` at side length `a` if and only if
`a = W^2/(G*sum m)`. There is therefore NO parameter-independent vortex-Kepler
dictionary: matching at one side length forces mismatch at every other, the rate
laws being `omega_v ∝ a^(-2)` and `omega_K ∝ a^(-3/2)`.

Main results:
* `lagPairSum`, `lagPairSum'`: the weighted pair-sum identity (no division needed);
* `vortexLagVel_eq`: the rigid-rotation form of the vortex Lagrange velocity;
* `vortexLagVel_zero`: the dipole translation for zero total circulation;
* `lagEqTri_pairwise`: the explicit equilateral family (cube roots of unity);
* `lagEqTri_vel`, `lagEqTri_acc`: the two Lagrange theorems on the explicit family;
* `lagCorrespondence_iff`: the rates agree iff `a = W^2/(G*sum m)`;
* `lagCorrespondence_unique`: matching at two scales forces the same scale.

Everything here is self-contained: only Mathlib is imported, nothing from the root
module `Trivortex.lean` and nothing from the sibling files of `TrivortexN`.

Road map. Section 1 fixes the definitions. Section 2 proves the weighted pair-sum
identity. Section 3 derives the vortex Lagrange theorems. Section 4 derives the
Newtonian Lagrange theorem. Section 5 constructs the explicit equilateral family
and specializes both theorems to it. Section 6 states the correspondence.
-/

open BigOperators
open scoped ComplexConjugate

namespace TrivortexN.Lagrange

/-! ### Section 1: Definitions -/

/-- The velocity induced at vertex `k` by point vortices of circulations `Gamma`
    at positions `z` (scaled units: the field of a unit vortex is `i/conj(w)`). -/
noncomputable def vortexLagVel (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) (k : Fin 3) : ℂ :=
  Complex.I * ∑ j in Finset.univ.erase k, ((Γ j : ℝ) : ℂ) / conj (z k - z j)

/-- The Newtonian acceleration of body `k` under the gravity of masses `m` at `z`
    with constant `G`: `sum_(j≠k) G*m_j*(z_j - z_k)/|z_j - z_k|^3`, where
    `|w|^3 = |w|^2 * |w|` is written as `normSq w * sqrt (normSq w)`. -/
noncomputable def gravLagAcc (m : Fin 3 → ℝ) (G : ℝ) (z : Fin 3 → ℂ) (k : Fin 3) : ℂ :=
  ∑ j in Finset.univ.erase k, ((G * m j : ℝ) : ℂ) * (z j - z k)
      / (((Complex.normSq (z j - z k)) * Real.sqrt (Complex.normSq (z j - z k)) : ℝ) : ℂ)

/-- The strength centroid of weights `w` at positions `z`:
    `sum_i w_i * z_i / sum_i w_i`. -/
noncomputable def strengthCentroid (w : Fin 3 → ℝ) (z : Fin 3 → ℂ) : ℂ :=
  ∑ i, ((w i : ℝ) : ℂ) * z i / ((∑ i, w i : ℝ) : ℂ)

/-- The equilateral triangle of circumradius `rho` rotated by `theta`: vertex `k`
    sits at `rho*exp(i*(theta + 2*pi*k/3))`. -/
noncomputable def lagEqTri (rho θ : ℝ) (k : Fin 3) : ℂ :=
  ((rho : ℂ)) * Complex.exp (((θ + 2 * Real.pi * (k : ℕ) / 3 : ℝ) : ℂ) * Complex.I)

/-! ### Section 2: The weighted pair-sum identity -/

/-- The reciprocal of a conjugate: for `w ≠ 0`, `1/conj(w) = w/|w|^2`. -/
theorem inv_conj_eq (w : ℂ) (hw : w ≠ 0) : 1 / conj w = w / ((Complex.normSq w : ℝ) : ℂ) := by
  have hnorm : ((Complex.normSq w : ℝ) : ℂ) = w * conj w := (Complex.mul_conj w).symm
  have hcn : conj w ≠ 0 := by
    intro h
    have h2 : ((Complex.normSq w : ℝ) : ℂ) = 0 := by
      rw [(Complex.mul_conj w).symm, h, mul_zero]
    exact hw (Complex.normSq_eq_zero.mp (Complex.ofReal_eq_zero.mp h2))
  have hne : ((Complex.normSq w : ℝ) : ℂ) ≠ 0 := by
    intro h
    exact hw (Complex.normSq_eq_zero.mp (Complex.ofReal_eq_zero.mp h))
  rw [eq_div_iff hne, hnorm, one_div, ← mul_assoc, mul_comm (conj w)⁻¹ w, mul_assoc,
    inv_mul_cancel hcn, mul_one]

/-- THE WEIGHTED PAIR-SUM IDENTITY: for any real weights `w` and positions `z`,
    `sum_(j≠k) w_j*(z_j - z_k) = sum_i w_i z_i - (sum_i w_i)*z_k`. This is the
    algebraic engine behind both Lagrange theorems. -/
theorem lagPairSum (w : Fin 3 → ℝ) (z : Fin 3 → ℂ) (k : Fin 3) :
    ∑ j in Finset.univ.erase k, ((w j : ℝ) : ℂ) * (z j - z k)
      = ∑ i, ((w i : ℝ) : ℂ) * z i - ((∑ i, w i : ℝ) : ℂ) * z k := by
  have step1 : ∑ j in Finset.univ.erase k, ((w j : ℝ) : ℂ) * (z j - z k)
      = ∑ j in Finset.univ.erase k,
          (((w j : ℝ) : ℂ) * z j - ((w j : ℝ) : ℂ) * z k) :=
    Finset.sum_congr rfl fun j _ => mul_sub _ _ _
  have step2 : ∑ j in Finset.univ.erase k,
        (((w j : ℝ) : ℂ) * z j - ((w j : ℝ) : ℂ) * z k)
      = ∑ j in Finset.univ.erase k, ((w j : ℝ) : ℂ) * z j
        - ∑ j in Finset.univ.erase k, ((w j : ℝ) : ℂ) * z k :=
    Finset.sum_sub_distrib
  have step3 : ∑ j in Finset.univ.erase k, ((w j : ℝ) : ℂ) * z k
      = (∑ j in Finset.univ.erase k, ((w j : ℝ) : ℂ)) * z k := by
    rw [← Finset.sum_mul]
  have step4 : ∑ j in Finset.univ.erase k, ((w j : ℝ) : ℂ) * z j
      = ∑ i, ((w i : ℝ) : ℂ) * z i - ((w k : ℝ) : ℂ) * z k := by
    rw [← Finset.add_sum_erase Finset.univ
      (fun j : Fin 3 => ((w j : ℝ) : ℂ) * z j) (Finset.mem_univ k)]
    ring
  have step5 : (∑ j in Finset.univ.erase k, ((w j : ℝ) : ℂ))
      = ((∑ i, w i : ℝ) : ℂ) - ((w k : ℝ) : ℂ) := by
    rw [eq_sub_iff_add_eq, ← Complex.ofReal_sum, ← Complex.ofReal_add,
      ← Finset.add_sum_erase Finset.univ w (Finset.mem_univ k), add_comm]
  rw [step1, step2, step3, step4, step5]
  ring

/-- The pair-sum in the "toward the vertex" orientation:
    `sum_(j≠k) w_j*(z_k - z_j) = (sum_i w_i)*z_k - sum_i w_i z_i`. -/
theorem lagPairSum' (w : Fin 3 → ℝ) (z : Fin 3 → ℂ) (k : Fin 3) :
    ∑ j in Finset.univ.erase k, ((w j : ℝ) : ℂ) * (z k - z j)
      = ((∑ i, w i : ℝ) : ℂ) * z k - ∑ i, ((w i : ℝ) : ℂ) * z i := by
  have h : ∑ j in Finset.univ.erase k, ((w j : ℝ) : ℂ) * (z k - z j)
      = -∑ j in Finset.univ.erase k, ((w j : ℝ) : ℂ) * (z j - z k) := by
    rw [← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun j _ => by ring
  rw [h, lagPairSum w z k]
  ring

/-! ### Section 3: The vortex Lagrange theorems -/

/-- THEOREM (vortex Lagrange family, rotating case): on an equilateral triangle of
    squared side `a^2 > 0` (over distinct vertices) with total circulation
    `W ≠ 0`, the induced velocity at vertex `k` is exactly the rigid-rotation field
    about the strength centroid with angular velocity `W/a^2`:
    `v_k = i*(W/a^2)*(z_k - c_Gamma)`. -/
theorem vortexLagVel_eq (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) (a : ℝ) (ha : 0 < a)
    (hpair : ∀ i j, i ≠ j → Complex.normSq (z i - z j) = a ^ 2)
    (hW : ∑ i, Γ i ≠ 0) (k : Fin 3) :
    vortexLagVel Γ z k
      = Complex.I * (((∑ i, Γ i) / a ^ 2 : ℝ) : ℂ) * (z k - strengthCentroid Γ z) := by
  have hne0 : ∀ i j, i ≠ j → z i - z j ≠ 0 := fun i j hij =>
    (Complex.normSq_pos).mp (by rw [hpair i j hij]; positivity)
  have hWne : ((∑ i, Γ i : ℝ) : ℂ) ≠ 0 := fun h => hW (Complex.ofReal_eq_zero.mp h)
  have hterm : ∀ j ∈ Finset.univ.erase k,
      ((Γ j : ℝ) : ℂ) / conj (z k - z j)
        = ((Γ j : ℝ) : ℂ) * (z k - z j) * ((a ^ 2 : ℝ) : ℂ)⁻¹ := by
    intro j hj
    have hjk : j ≠ k := (Finset.mem_erase.mp hj).1
    rw [← mul_one_div, inv_conj_eq (z k - z j) (hne0 k j hjk.symm), hpair k j hjk.symm]
    ring
  have hkey : ∑ j in Finset.univ.erase k, ((Γ j : ℝ) : ℂ) * (z k - z j)
      = ((∑ i, Γ i : ℝ) : ℂ) * (z k - strengthCentroid Γ z) := by
    rw [lagPairSum' Γ z k, strengthCentroid, ← Finset.sum_div, mul_sub, mul_div_cancel' _ hWne]
  unfold vortexLagVel
  rw [Finset.sum_congr rfl fun j hj => hterm j hj, ← Finset.sum_mul, hkey,
    Complex.ofReal_div]
  ring

/-- THEOREM (vortex dipole, translating case): if the total circulation vanishes,
    the induced velocity is the same at all three vertices, so the equilateral
    triangle TRANSLATES rigidly: `v_k = -i*(sum_i Gamma_i z_i)/a^2`. -/
theorem vortexLagVel_zero (Γ : Fin 3 → ℝ) (z : Fin 3 → ℂ) (a : ℝ) (ha : 0 < a)
    (hpair : ∀ i j, i ≠ j → Complex.normSq (z i - z j) = a ^ 2)
    (hW : ∑ i, Γ i = 0) (k : Fin 3) :
    vortexLagVel Γ z k
      = -Complex.I * (((a ^ 2 : ℝ) : ℂ)⁻¹ * ∑ i, ((Γ i : ℝ) : ℂ) * z i) := by
  have hne0 : ∀ i j, i ≠ j → z i - z j ≠ 0 := fun i j hij =>
    (Complex.normSq_pos).mp (by rw [hpair i j hij]; positivity)
  have hterm : ∀ j ∈ Finset.univ.erase k,
      ((Γ j : ℝ) : ℂ) / conj (z k - z j)
        = ((Γ j : ℝ) : ℂ) * (z k - z j) * ((a ^ 2 : ℝ) : ℂ)⁻¹ := by
    intro j hj
    have hjk : j ≠ k := (Finset.mem_erase.mp hj).1
    rw [← mul_one_div, inv_conj_eq (z k - z j) (hne0 k j hjk.symm), hpair k j hjk.symm]
    ring
  have hkey : ∑ j in Finset.univ.erase k, ((Γ j : ℝ) : ℂ) * (z k - z j)
      = -∑ i, ((Γ i : ℝ) : ℂ) * z i := by
    have hL := lagPairSum' Γ z k
    rw [hL, hW]
    push_cast
    ring
  unfold vortexLagVel
  rw [Finset.sum_congr rfl fun j hj => hterm j hj, ← Finset.sum_mul, hkey]
  ring

/-! ### Section 4: The Newtonian Lagrange theorem -/

/-- THEOREM (classical Lagrange equilateral): on an equilateral triangle of squared
    side `a^2 > 0` (over distinct vertices) with total mass `M ≠ 0`, the Newtonian
    acceleration of body `k` is the centripetal field toward the mass centroid with
    squared angular velocity `G*M/a^3`: `a_k = (G*M/a^3)*(c_m - z_k)` — for
    ARBITRARY masses. -/
theorem gravLagAcc_eq (m : Fin 3 → ℝ) (G : ℝ) (z : Fin 3 → ℂ) (a : ℝ) (ha : 0 < a)
    (hpair : ∀ i j, i ≠ j → Complex.normSq (z i - z j) = a ^ 2)
    (hM : ∑ i, m i ≠ 0) (k : Fin 3) :
    gravLagAcc m G z k
      = (((G * ∑ i, m i) / a ^ 3 : ℝ) : ℂ) * (strengthCentroid m z - z k) := by
  have hsq : Real.sqrt (a ^ 2) = a := by
    rw [Real.sqrt_eq_iff_sq_eq (le_of_lt (by positivity)) (le_of_lt ha)]
  have hMne : ((∑ i, m i : ℝ) : ℂ) ≠ 0 := fun h => hM (Complex.ofReal_eq_zero.mp h)
  have hden : (a ^ 2 * Real.sqrt (a ^ 2) : ℝ) = a ^ 3 := by
    rw [hsq, ← pow_succ']
  have hterm : ∀ j ∈ Finset.univ.erase k,
      ((G * m j : ℝ) : ℂ) * (z j - z k)
          / (((Complex.normSq (z j - z k)) * Real.sqrt (Complex.normSq (z j - z k)) : ℝ) : ℂ)
        = ((G * m j : ℝ) : ℂ) * (z j - z k) * ((a ^ 3 : ℝ) : ℂ)⁻¹ := by
    intro j hj
    have hjk : j ≠ k := (Finset.mem_erase.mp hj).1
    rw [hpair j k hjk, hden]
    ring
  have hkey : ∑ j in Finset.univ.erase k, ((m j : ℝ) : ℂ) * (z j - z k)
      = ((∑ i, m i : ℝ) : ℂ) * (strengthCentroid m z - z k) := by
    rw [lagPairSum m z k, strengthCentroid, ← Finset.sum_div, mul_sub, mul_div_cancel' _ hMne]
  have hconst : ∑ j in Finset.univ.erase k, ((G * m j : ℝ) : ℂ) * (z j - z k)
      = ((G : ℂ)) * ∑ j in Finset.univ.erase k, ((m j : ℝ) : ℂ) * (z j - z k) := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => by rw [Complex.ofReal_mul]; ring
  unfold gravLagAcc
  rw [Finset.sum_congr rfl fun j hj => hterm j hj, ← Finset.sum_mul, hconst, hkey]
  push_cast
  ring

/-! ### Section 5: The explicit equilateral family -/

/-- The fundamental identity `exp(2*pi*I) = 1` (as used throughout `TrivortexN`). -/
theorem exp_two_pi_I :
    Complex.exp (((2 * Real.pi : ℝ) : ℂ) * Complex.I) = 1 := by
  rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin,
    Real.cos_two_pi, Real.sin_two_pi]
  simp

/-- The finite geometric factorization `(1 - u) * sum_(i<m) u^i = 1 - u^m`. -/
theorem factor_geom (u : ℂ) (m : ℕ) :
    (1 - u) * ∑ i in Finset.range m, u ^ i = 1 - u ^ m := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
    ring

/-- The fundamental cube root of unity: `u = exp(2*pi*I/3)`. -/
noncomputable def cubeRoot : ℂ := Complex.exp (((2 * Real.pi / 3 : ℝ) : ℂ) * Complex.I)

/-- The cube of `u = exp(2*pi*I/3)` is `1`. -/
theorem cubeRoot_pow_three : cubeRoot ^ 3 = 1 := by
  have key : ((3 : ℕ) : ℂ) * (((2 * Real.pi / 3 : ℝ) : ℂ) * Complex.I)
      = ((2 * Real.pi : ℝ) : ℂ) * Complex.I := by
    push_cast
    ring
  rw [cubeRoot, ← Complex.exp_nat_mul, key, exp_two_pi_I]

/-- The cube root of unity differs from `1`. -/
theorem cubeRoot_ne_one : cubeRoot ≠ 1 := by
  intro h0
  rw [cubeRoot, Complex.exp_eq_one_iff] at h0
  obtain ⟨n, hn⟩ := h0
  have hI : ((2 * Real.pi / 3 : ℝ) : ℂ) = (((n : ℝ) * (2 * Real.pi) : ℝ) : ℂ) := by
    refine mul_right_cancel₀ Complex.I_ne_zero ?_
    rw [hn]
    push_cast
    ring
  have hreal : (2 * Real.pi / 3 : ℝ) = (n : ℝ) * (2 * Real.pi) :=
    Complex.ofReal_injective hI
  have hp : (0:ℝ) < 2 * Real.pi := by positivity
  have hnpos : (0 : ℝ) < (n : ℝ) := by
    have hq : (0:ℝ) < 2 * Real.pi / 3 := by positivity
    rw [hreal] at hq
    by_contra hcon
    push_neg at hcon
    have hle : (n : ℝ) * (2 * Real.pi) ≤ 0 := by
      calc (n : ℝ) * (2 * Real.pi) ≤ 0 * (2 * Real.pi) :=
          mul_le_mul_of_nonneg_right hcon (le_of_lt hp)
        _ = 0 := by rw [zero_mul]
    linarith
  have hnlt : (n : ℝ) < 1 := by
    have hq : (2 * Real.pi / 3 : ℝ) < 2 * Real.pi := by
      linarith [hp]
    rw [hreal] at hq
    by_contra hcon
    push_neg at hcon
    have hle : (2:ℝ) * Real.pi ≤ (n:ℝ) * (2 * Real.pi) := by
      calc (2:ℝ) * Real.pi = 1 * (2 * Real.pi) := by ring
        _ ≤ (n : ℝ) * (2 * Real.pi) := by
            exact mul_le_mul_of_nonneg_right hcon (le_of_lt hp)
    linarith
  have ht1 : (0 : ℤ) < n := by exact_mod_cast hnpos
  have ht2 : n < 1 := by exact_mod_cast hnlt
  omega

/-- The geometric sum of the cube roots of unity: `1 + u + u^2 = 0`. -/
theorem geom_three : (1 : ℂ) + cubeRoot + cubeRoot ^ 2 = 0 := by
  have h := factor_geom cubeRoot 3
  have hsum : ∑ i in Finset.range 3, cubeRoot ^ i = (1:ℂ) + cubeRoot + cubeRoot ^ 2 := by
    rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_succ,
      Finset.sum_range_zero]
    simp
  rw [cubeRoot_pow_three, sub_self, hsum] at h
  have hne : (1 : ℂ) - cubeRoot ≠ 0 := sub_ne_zero.mpr fun h0 => cubeRoot_ne_one h0.symm
  exact (mul_eq_zero.mp h).resolve_left hne

/-- The modulus-squared of a unit-phase exponential: `|exp(i*x)|^2 = 1`. -/
theorem normSq_exp_I (x : ℝ) : Complex.normSq (Complex.exp (x * Complex.I)) = 1 := by
  rw [Complex.normSq_apply, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im,
    ← sq, ← sq, add_comm, Real.sin_sq_add_cos_sq]

/-- The modulus-squared of a scaled unit-phase exponential: `|r*exp(i*x)|^2 = r^2`. -/
theorem normSq_real_exp_I (r θ : ℝ) :
    Complex.normSq ((↑r : ℂ) * Complex.exp (θ * Complex.I)) = r ^ 2 := by
  rw [Complex.normSq_mul, normSq_exp_I, mul_one, Complex.normSq_apply,
    Complex.ofReal_re, Complex.ofReal_im]
  ring

/-- The modulus-squared of the cube root of unity: `|u|^2 = 1`. -/
theorem normSq_cubeRoot : Complex.normSq cubeRoot = 1 := by
  rw [cubeRoot]
  exact normSq_exp_I _

/-- The conjugate of the cube root of unity is its square: `conj u = u^2`. -/
theorem conj_cubeRoot : conj cubeRoot = cubeRoot ^ 2 := by
  have h1 : cubeRoot * conj cubeRoot = 1 := by
    rw [Complex.mul_conj, normSq_cubeRoot, Complex.ofReal_one]
  have h3 : cubeRoot * cubeRoot ^ 2 = 1 := by
    rw [← pow_succ, cubeRoot_pow_three]
  have hu : cubeRoot ≠ 0 := by
    intro h
    rw [h, zero_mul] at h1
    exact one_ne_zero h1.symm
  exact mul_left_cancel₀ hu (by rw [h1, h3])

/-- The modulus-squared of a rotated factor: multiplying by a unit-phase
    exponential preserves the modulus-squared. -/
theorem normSq_mul_exp_I (c : ℂ) (x : ℝ) :
    Complex.normSq (c * Complex.exp (x * Complex.I)) = Complex.normSq c := by
  rw [Complex.normSq_mul, normSq_exp_I, mul_one]

/-- The product `(1-u)*(1-u^2) = 3` for the cube root of unity `u`. -/
theorem cubeRoot_prod : ((1 : ℂ) - cubeRoot) * (1 - cubeRoot ^ 2) = 3 := by
  have hu2 : cubeRoot + cubeRoot ^ 2 = -1 := by
    have h0 : (1:ℂ) + (cubeRoot + cubeRoot ^ 2) = 0 := by
      rw [← add_assoc]
      exact geom_three
    exact eq_neg_of_add_eq_zero_right h0
  have he : ((1:ℂ) - cubeRoot) * (1 - cubeRoot ^ 2)
      = (1:ℂ) - cubeRoot ^ 2 - cubeRoot + cubeRoot ^ 3 := by
    rw [mul_sub, sub_mul]
    ring
  rw [he, cubeRoot_pow_three]
  have hfin : (1:ℂ) - cubeRoot ^ 2 - cubeRoot + 1 = (2:ℂ) - (cubeRoot + cubeRoot ^ 2) := by
    ring
  rw [hfin, hu2]
  norm_num

/-- The modulus-squared of `1 - u^d` for a non-multiple residue `d`: `3`. -/
theorem normSq_one_sub_cubeRoot (d : ℕ) (hd : d % 3 ≠ 0) :
    Complex.normSq ((1 : ℂ) - cubeRoot ^ d) = 3 := by
  have hmod : d % 3 = 1 ∨ d % 3 = 2 := by
    have hlt : d % 3 < 3 := Nat.mod_lt _ (by omega)
    omega
  have hconv : cubeRoot ^ d = cubeRoot ^ (d % 3) := by
    have hsplit : d = 3 * (d / 3) + d % 3 := by
      have := Nat.mod_add_div d 3
      omega
    conv_lhs => rw [hsplit]
    rw [pow_add, pow_mul, cubeRoot_pow_three, one_pow, one_mul]
  rw [hconv]
  have hval : ((Complex.normSq ((1:ℂ) - cubeRoot) : ℝ) : ℂ) = 3 := by
    rw [← Complex.mul_conj, map_sub, map_one, conj_cubeRoot]
    exact cubeRoot_prod
  have hval2 : ((Complex.normSq ((1:ℂ) - cubeRoot ^ 2) : ℝ) : ℂ) = 3 := by
    have hu4 : (cubeRoot ^ 2) ^ 2 = cubeRoot := by
      rw [← pow_mul, show ((2:ℕ) * 2 = 3 + 1) from by norm_num, pow_succ,
        cubeRoot_pow_three, mul_one]
    rw [← Complex.mul_conj, map_sub, map_one, map_pow, conj_cubeRoot, hu4, mul_comm]
    exact cubeRoot_prod
  rcases hmod with h1 | h2
  · rw [h1, pow_one]
    exact Complex.ofReal_injective hval
  · rw [h2]
    exact Complex.ofReal_injective hval2

/-- THE EXPLICIT EQUILATERAL FAMILY: any two distinct vertices of `lagEqTri` are at
    the squared distance `3*rho^2`, so the triangle has side `a = sqrt(3)*rho`. -/
theorem lagEqTri_pairwise (rho θ : ℝ) (i j : Fin 3) (hij : i ≠ j) :
    Complex.normSq (lagEqTri rho θ i - lagEqTri rho θ j) = 3 * rho ^ 2 := by
  have hfac : ∀ k : Fin 3, lagEqTri rho θ k
      = ((rho : ℂ)) * Complex.exp (θ * Complex.I) * cubeRoot ^ (k : ℕ) := by
    intro k
    have hcoe : ((k : ℝ) : ℂ) = ((k : ℕ) : ℂ) := rfl
    have hrid : (2 * Real.pi * (k : ℝ) / 3 : ℝ) = 2 * Real.pi / 3 * (k : ℝ) := by
      rw [← div_mul_eq_mul_div]
    have hA : ((2 * Real.pi * (k : ℕ) / 3 : ℝ) : ℂ)
        = ((2 * Real.pi / 3 * (k : ℝ) : ℝ) : ℂ) := by
      rw [hrid]
    have harg : ((θ + 2 * Real.pi * (k : ℕ) / 3 : ℝ) : ℂ) * Complex.I
        = θ * Complex.I + ((k : ℕ) : ℂ) * (((2 * Real.pi / 3 : ℝ) : ℂ) * Complex.I) := by
      rw [Complex.ofReal_add, hA, Complex.ofReal_mul, hcoe]
      ring
    rw [lagEqTri, cubeRoot, ← Complex.exp_nat_mul,
      mul_assoc ((rho : ℂ)) (Complex.exp (θ * Complex.I))
        (Complex.exp (((k : ℕ) : ℂ) * (((2 * Real.pi / 3 : ℝ) : ℂ) * Complex.I))),
      ← Complex.exp_add, harg]
  have hupow : ∀ d : ℕ, Complex.normSq (cubeRoot ^ d) = 1 := by
    intro d
    induction d with
    | zero => simp
    | succ n ih => rw [pow_succ, Complex.normSq_mul, ih, normSq_cubeRoot, mul_one]
  have hcore : Complex.normSq (cubeRoot ^ (i : ℕ) - cubeRoot ^ (j : ℕ)) = 3 := by
    rcases le_or_lt (i : ℕ) (j : ℕ) with hle | hlt
    · have hd : (j : ℕ) - (i : ℕ) = 1 ∨ (j : ℕ) - (i : ℕ) = 2 := by
        have hne : (i : ℕ) ≠ (j : ℕ) := fun h => hij (Fin.ext h)
        have := j.isLt
        have := i.isLt
        omega
      have hsplit : cubeRoot ^ (i : ℕ) - cubeRoot ^ (j : ℕ)
          = cubeRoot ^ (i : ℕ) * (1 - cubeRoot ^ ((j : ℕ) - (i : ℕ))) := by
        rw [mul_sub, ← pow_add]
        have hidx : (i : ℕ) + ((j : ℕ) - (i : ℕ)) = (j : ℕ) := by omega
        rw [hidx, mul_one]
      rcases hd with hd | hd
      · rw [hsplit, hd, Complex.normSq_mul, hupow, one_mul]
        exact normSq_one_sub_cubeRoot 1 (by norm_num)
      · rw [hsplit, hd, Complex.normSq_mul, hupow, one_mul]
        exact normSq_one_sub_cubeRoot 2 (by norm_num)
    · have hd : (i : ℕ) - (j : ℕ) = 1 ∨ (i : ℕ) - (j : ℕ) = 2 := by
        have := j.isLt
        have := i.isLt
        omega
      have hsplit : cubeRoot ^ (i : ℕ) - cubeRoot ^ (j : ℕ)
          = -(cubeRoot ^ (j : ℕ) * (1 - cubeRoot ^ ((i : ℕ) - (j : ℕ)))) := by
        have hidx : (j : ℕ) + ((i : ℕ) - (j : ℕ)) = (i : ℕ) := by omega
        rw [mul_sub, ← pow_add, hidx, mul_one, neg_sub]
      rcases hd with hd | hd
      · rw [hsplit, hd, Complex.normSq_neg, Complex.normSq_mul, hupow, one_mul]
        exact normSq_one_sub_cubeRoot 1 (by norm_num)
      · rw [hsplit, hd, Complex.normSq_neg, Complex.normSq_mul, hupow, one_mul]
        exact normSq_one_sub_cubeRoot 2 (by norm_num)
  rw [hfac i, hfac j, ← mul_sub, Complex.normSq_mul, normSq_real_exp_I, hcore]
  ring

/-- Specializing the vortex Lagrange theorem to the explicit family: the velocity
    at vertex `k` is the rigid-rotation field with rate `W/(3*rho^2)` about the
    strength centroid. -/
theorem lagEqTri_vel (Γ : Fin 3 → ℝ) (rho θ : ℝ) (hrho : rho ≠ 0) (hW : ∑ i, Γ i ≠ 0)
    (k : Fin 3) :
    vortexLagVel Γ (lagEqTri rho θ) k
      = Complex.I * (((∑ i, Γ i) / (3 * rho ^ 2) : ℝ) : ℂ)
          * (lagEqTri rho θ k - strengthCentroid Γ (lagEqTri rho θ)) := by
  have hsq : Real.sqrt (3 * rho ^ 2) ^ 2 = 3 * rho ^ 2 := Real.sq_sqrt (by positivity)
  rw [← hsq]
  exact vortexLagVel_eq Γ (lagEqTri rho θ) (Real.sqrt (3 * rho ^ 2))
    (Real.sqrt_pos.mpr (mul_pos (by norm_num : (0:ℝ) < 3) (sq_pos_of_ne_zero rho hrho)))
    (fun i j hij => by rw [lagEqTri_pairwise rho θ i j hij, hsq]) hW k

/-- Specializing the Newtonian Lagrange theorem to the explicit family: the
    acceleration of body `k` is the centripetal field with rate
    `G*M/(3*rho^2)^{3/2}` (written via `sqrt`) toward the mass centroid. -/
theorem lagEqTri_acc (m : Fin 3 → ℝ) (G rho θ : ℝ) (hrho : rho ≠ 0) (hM : ∑ i, m i ≠ 0)
    (k : Fin 3) :
    gravLagAcc m G (lagEqTri rho θ) k
      = (((G * ∑ i, m i) / (3 * rho ^ 2 * Real.sqrt (3 * rho ^ 2)) : ℝ) : ℂ)
          * (strengthCentroid m (lagEqTri rho θ) - lagEqTri rho θ k) := by
  have hsq : Real.sqrt (3 * rho ^ 2) ^ 2 = 3 * rho ^ 2 := Real.sq_sqrt (by positivity)
  have hcub : Real.sqrt (3 * rho ^ 2) ^ 3 = 3 * rho ^ 2 * Real.sqrt (3 * rho ^ 2) := by
    rw [pow_succ' (Real.sqrt (3 * rho ^ 2)) 2, hsq, mul_comm]
  rw [← hcub]
  exact gravLagAcc_eq m G (lagEqTri rho θ) (Real.sqrt (3 * rho ^ 2))
    (Real.sqrt_pos.mpr (mul_pos (by norm_num : (0:ℝ) < 3) (sq_pos_of_ne_zero rho hrho)))
    (fun i j hij => by rw [lagEqTri_pairwise rho θ i j hij, hsq]) hM k

/-! ### Section 6: The correspondence -/

/-- THE VORTEX-KEPLER CORRESPONDENCE: the vortex rotation rate `W/a^2` of the
    Lagrange triangle and the Kepler rate `sqrt(G*M/a^3)` agree exactly at the side
    length `a = W^2/(G*M)` — the correspondence is realized at ONE scale. -/
theorem lagCorrespondence_iff (Γ m : Fin 3 → ℝ) (G : ℝ) (a : ℝ) (ha : 0 < a)
    (hG : 0 < G) (hM : 0 < ∑ i, m i) (hW : 0 < ∑ i, Γ i) :
    ((∑ i, Γ i) / a ^ 2 = Real.sqrt (G * ∑ i, m i / a ^ 3))
      ↔ a = (∑ i, Γ i) ^ 2 / (G * ∑ i, m i) := by
  have hGM : (0:ℝ) < G * ∑ i, m i := by positivity
  have hp3 : (0:ℝ) < a ^ 3 := by positivity
  have hp4 : (0:ℝ) < a ^ 4 := by positivity
  have hsq2 : ((∑ i, Γ i) / a ^ 2) ^ 2 = (∑ i, Γ i) ^ 2 / a ^ 4 := by
    rw [div_pow, ← pow_mul, show ((2:ℕ) * 2 = 4) from by norm_num]
  constructor
  · intro h
    have hGMd : (0:ℝ) < G * ∑ i, m i / a ^ 3 := by
      rw [← Finset.sum_div]
      exact mul_pos hG (div_pos hM (pow_pos ha 3))
    have hsq : ((∑ i, Γ i) / a ^ 2) ^ 2 = G * ∑ i, m i / a ^ 3 := by
      rw [h, Real.sq_sqrt (le_of_lt hGMd)]
    rw [hsq2] at hsq
    have h3 : (∑ i, Γ i) ^ 2 / a ^ 4 * a ^ 4 = (G * ∑ i, m i / a ^ 3) * a ^ 4 := by
      rw [hsq]
    rw [div_mul_cancel ((∑ i, Γ i) ^ 2) (ne_of_gt hp4)] at h3
    have hR : (G * ∑ i, m i / a ^ 3) * a ^ 4 = (G * ∑ i, m i) * a := by
      rw [← Finset.sum_div, ← mul_div_assoc G (∑ i : Fin 3, m i) (a ^ 3)]
      have h43 : a ^ 4 = a ^ 3 * a := by ring
      rw [h43, ← mul_assoc ((G * ∑ i : Fin 3, m i) / a ^ 3) (a ^ 3) a,
        div_mul_cancel (G * ∑ i : Fin 3, m i) (ne_of_gt hp3)]
    rw [hR] at h3
    rw [eq_div_iff (ne_of_gt hGM)]
    rw [h3]
    ring
  · intro h
    have hWne : (∑ i, Γ i) ≠ 0 := ne_of_gt hW
    have hGMne : (G * ∑ i, m i) ≠ 0 := ne_of_gt hGM
    rw [h]
    have hL : ((∑ i, Γ i)) / ((∑ i, Γ i) ^ 2 / (G * ∑ i, m i)) ^ 2
        = (G * ∑ i, m i) ^ 2 / (∑ i, Γ i) ^ 3 := by
      field_simp
      try ring
    have hx0 : (0:ℝ) ≤ G * ∑ i, m i / ((∑ i, Γ i) ^ 2 / (G * ∑ i, m i)) ^ 3 := by
      rw [← Finset.sum_div]
      exact le_of_lt (mul_pos hG (div_pos hM (pow_pos (div_pos (pow_pos hW 2) hGM) 3)))
    have hy0 : (0:ℝ) ≤ (G * ∑ i, m i) ^ 2 / (∑ i, Γ i) ^ 3 :=
      le_of_lt (div_pos (pow_pos hGM 2) (pow_pos hW 3))
    have hR : Real.sqrt (G * ∑ i, m i / ((∑ i, Γ i) ^ 2 / (G * ∑ i, m i)) ^ 3)
        = (G * ∑ i, m i) ^ 2 / (∑ i, Γ i) ^ 3 := by
      rw [Real.sqrt_eq_iff_sq_eq hx0 hy0]
      field_simp [hWne, hGMne]
      have hK : ((G * ∑ i : Fin 3, m i) ^ 3 / ((∑ i : Fin 3, Γ i) ^ 2) ^ 3)
            * ((∑ i : Fin 3, Γ i) ^ 3) ^ 2
          = (G * ∑ i : Fin 3, m i) ^ 3 := by
        rw [show ((∑ i : Fin 3, Γ i) ^ 3) ^ 2
              = ((∑ i : Fin 3, Γ i) ^ 2) ^ 3 from by ring]
        exact div_mul_cancel _ (pow_ne_zero 3 (pow_ne_zero 2 hWne))
      have hS : (∑ x : Fin 3, m x * (G * ∑ i : Fin 3, m i) ^ 3
              / ((∑ i : Fin 3, Γ i) ^ 2) ^ 3)
          = ((G * ∑ i : Fin 3, m i) ^ 3 / ((∑ i : Fin 3, Γ i) ^ 2) ^ 3)
            * (∑ x : Fin 3, m x) := by
        rw [Finset.mul_sum Finset.univ (fun x => m x)
          ((G * ∑ i : Fin 3, m i) ^ 3 / ((∑ i : Fin 3, Γ i) ^ 2) ^ 3)]
        exact Finset.sum_congr rfl (fun x _ => by ring)
      rw [hS]
      linear_combination (hK.symm * (G * ∑ i : Fin 3, m i))
    rw [hL, hR]

/-- COROLLARY (no scale-independent dictionary): if the vortex and Kepler rotation
    rates agree at two side lengths `a1` and `a2` (with the same parameters), then
    `a1 = a2` — matching at one scale forces mismatch at every other. -/
theorem lagCorrespondence_unique (Γ m : Fin 3 → ℝ) (G : ℝ) (a1 a2 : ℝ)
    (ha1 : 0 < a1) (ha2 : 0 < a2) (hG : 0 < G) (hM : 0 < ∑ i, m i) (hW : 0 < ∑ i, Γ i)
    (h1 : (∑ i, Γ i) / a1 ^ 2 = Real.sqrt (G * ∑ i, m i / a1 ^ 3))
    (h2 : (∑ i, Γ i) / a2 ^ 2 = Real.sqrt (G * ∑ i, m i / a2 ^ 3)) : a1 = a2 := by
  have e1 := (lagCorrespondence_iff Γ m G a1 ha1 hG hM hW).mp h1
  have e2 := (lagCorrespondence_iff Γ m G a2 ha2 hG hM hW).mp h2
  rw [e1, e2]

/-! ### Axiom footprint -/

#print axioms inv_conj_eq
#print axioms lagPairSum
#print axioms lagPairSum'
#print axioms vortexLagVel_eq
#print axioms vortexLagVel_zero
#print axioms gravLagAcc_eq
#print axioms exp_two_pi_I
#print axioms factor_geom
#print axioms cubeRoot_pow_three
#print axioms cubeRoot_ne_one
#print axioms geom_three
#print axioms normSq_exp_I
#print axioms normSq_real_exp_I
#print axioms normSq_cubeRoot
#print axioms conj_cubeRoot
#print axioms normSq_mul_exp_I
#print axioms cubeRoot_prod
#print axioms normSq_one_sub_cubeRoot
#print axioms lagEqTri_pairwise
#print axioms lagEqTri_vel
#print axioms lagEqTri_acc
#print axioms lagCorrespondence_iff
#print axioms lagCorrespondence_unique

end TrivortexN.Lagrange