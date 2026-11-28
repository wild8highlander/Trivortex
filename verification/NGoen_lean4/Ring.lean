/-
SPDX-FileCopyrightText: 2026 Isaev Iskhak Khamzatovich
SPDX-License-Identifier: LicenseRef-Proprietary-Wild8Highlander-1.0
-/

import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.Data.Complex.BigOperators
import Mathlib.Tactic

/-!
# TRIVORTEX-N, file 6: linear stability data of the regular `N`-vortex ring

Statement (classical, Havelock 1931; Aref 1979): the linear stability of the regular
`N`-gon ring of identical point vortices is governed by the Fourier modes
`m = 0, ..., N-1` of the perturbation. In the frame co-rotating with the ring
(angular velocity `omega = c*(N-1)/2`, where `c = G/(2*pi*R^2)` is the scaled
circulation), the linearized Kirchhoff dynamics maps a perturbation mode
`xi_k = v*exp(2*pi*i*m*k/N)` to

  `-i*omega*xi - i*c*B(m)*conj(v)*exp(2*pi*i*(2-m)*k/N)`,

where `B(m) = sum_(d=1)^(N-1) (1 - u^(m*d))/(1 - u^d)^2`, `u = exp(2*pi*i/N)`, is the
coupling coefficient of mode `m`. Mode `m` therefore couples (through conjugation) to
mode `2-m` modulo `N`, and the Floquet block of the pair `{m, 2-m}` is the `2x2`
matrix `[[-i*omega, -i*c*B(m)], [i*c*B(m), i*omega]]` whose spectral values are
exactly the solutions of `sigma^2 + omega^2 = (c*B(m))^2`. All spectral values are
purely imaginary iff `(N-m)*(m-2) <= N-1` for every mode `m in [3, N-1]`, which for
integer `N >= 2` holds exactly when `N <= 7` — the classical Havelock stability
threshold of the point-vortex polygon.

Main results:
* `ringCoup_eq`: the closed form `B(m) = (N-m)*(2-m)/2` for `1 <= m <= N-1`;
* `ringCoup_pair`: the mode-pairing symmetry `B(m) = B((N+2-m) mod N)`;
* `ringLin_mode`: the mode action of the linearized ring dynamics;
* `ringBlock_eig_iff`: the spectral values of the Floquet block of `{m, 2-m}`;
* `coupling_bound_iff`, `ring_stable_iff`: the Havelock threshold `N <= 7`.

Everything here is self-contained: only Mathlib is imported, nothing from the root
module `Trivortex.lean` and nothing from the sibling files of `TrivortexN`.

Road map. Section 1 fixes the definitions. Section 2 develops the roots-of-unity
toolkit. Section 3 proves the finite sums (pairing and shifted geometric sums).
Section 4 proves the closed form of the coupling coefficient. Section 5 computes the
mode action of the linearized dynamics. Section 6 derives the Floquet-block spectrum.
Section 7 derives the Havelock stability threshold.
-/

open BigOperators
open scoped ComplexConjugate

namespace TrivortexN.Ring

/-! ### Section 1: Definitions -/

/-- The angular position of vertex `k`: `theta_k = 2*pi*k/N`. -/
noncomputable def nGonAngle (N k : ℕ) : ℝ := 2 * Real.pi * k / N

/-- The `N`-th root of unity `exp(2*pi*i*m/N)` — the shape factor of vertex `m`
    relative to vertex `0`. -/
noncomputable def unity (N m : ℕ) : ℂ :=
  Complex.exp (nGonAngle N m * Complex.I)

/-- The coupling coefficient of Fourier mode `m` of the regular `N`-gon ring:
    `B(m) = sum_(d=1)^(N-1) (1 - u^(m*d))/(1 - u^d)^2` with `u = exp(2*pi*i/N)`. -/
noncomputable def ringCoup (N m : ℕ) : ℂ :=
  ∑ d in Finset.Icc 1 (N - 1), (1 - unity N (m * d)) / (1 - unity N d) ^ 2

/-- The angular velocity of the ring in scaled form: `omega = c*(N-1)/2`, with
    `c = G/(2*pi*R^2)` the scaled circulation of each vortex. -/
noncomputable def ringOmega (c : ℝ) (N : ℕ) : ℝ := c * ((N - 1 : ℕ) : ℝ) / 2

/-- The linearization of the point-vortex dynamics at the regular `N`-gon ring (unit
    radius, scaled circulation `c`), in the frame co-rotating with the ring: the
    perturbation `xi` of the `k`-th vortex evolves as `-i*omega*xi_k` plus the
    anti-holomorphic pair coupling `sum_(j≠k) (w_k-w_j)^2/|w_k-w_j|^4 *
    conj(xi_k-xi_j)`, where `w_k` are the equilibrium positions (the `N`-th roots of
    unity). -/
noncomputable def ringLin (c : ℝ) (N : ℕ) (xi : ℕ → ℂ) (k : ℕ) : ℂ :=
  -Complex.I * (ringOmega c N : ℂ) * xi k
    - Complex.I * (c : ℂ) * ∑ j in (Finset.range N).erase k,
        (unity N k - unity N j) ^ 2 / ((Complex.normSq (unity N k - unity N j)) ^ 2 : ℂ)
          * conj (xi k - xi j)

/-- The Floquet block equations of the mode pair `{m, 2-m}`: a nonzero pair of mode
    amplitudes `(u, w)` evolving at exponential rate `sigma` satisfies the two linear
    equations of the block `[[-i*omega, -i*c*B(m)], [i*c*B(m), i*omega]]`. -/
def ringBlockEig (c : ℝ) (N m : ℕ) (sigma : ℂ) : Prop :=
  ∃ u w : ℂ, (u ≠ 0 ∨ w ≠ 0) ∧
    -Complex.I * (ringOmega c N : ℂ) * u - Complex.I * (c : ℂ) * ringCoup N m * w
      = sigma * u ∧
    Complex.I * (c : ℂ) * ringCoup N m * u + Complex.I * (ringOmega c N : ℂ) * w
      = sigma * w

/-! ### Section 2: Roots of unity toolkit -/

/-- The fundamental identity `exp(2*pi*I) = 1`. -/
theorem exp_two_pi_I :
    Complex.exp (Complex.ofReal' (2 * Real.pi) * Complex.I) = 1 := by
  rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin,
    Real.cos_two_pi, Real.sin_two_pi]
  simp

/-- Every root of unity lies on the unit circle: `|unity N m| = 1`. -/
theorem normSq_unity (N m : ℕ) : Complex.normSq (unity N m) = 1 := by
  rw [unity, Complex.normSq_apply, Complex.exp_ofReal_mul_I_re,
    Complex.exp_ofReal_mul_I_im]
  rw [← sq, ← sq, add_comm, Real.sin_sq_add_cos_sq]

/-- The root of unity only depends on the residue class: `unity N (a % N) = unity N a`. -/
theorem unity_mod {N : ℕ} (hN : 0 < N) (a : ℕ) : unity N (a % N) = unity N a := by
  have hN0 : (0 : ℝ) < N := by exact_mod_cast hN
  have hNne : (N : ℝ) ≠ 0 := hN0.ne.symm
  have hdm := Nat.div_add_mod a N
  have hθ' : nGonAngle N a = (a / N : ℕ) * (2 * Real.pi) + nGonAngle N (a % N) := by
    unfold nGonAngle
    conv_lhs => rw [← hdm]
    push_cast
    rw [mul_add, add_div, mul_div_assoc, mul_comm (↑N) ((a / N : ℕ) : ℝ),
      mul_div_cancel ((a / N : ℕ) : ℝ) hNne, mul_comm (2 * Real.pi) (↑(a / N))]
  rw [unity, unity]
  conv_rhs => rw [hθ', Complex.ofReal_add, add_mul, Complex.exp_add]
  rw [Complex.ofReal_mul, mul_assoc,
    ← show ((a / N : ℕ) : ℂ) = Complex.ofReal' ((a / N : ℕ) : ℝ) from rfl,
    Complex.exp_nat_mul, exp_two_pi_I, one_pow, one_mul]

/-- Equal residues give equal roots of unity. -/
theorem unity_congr {N : ℕ} (hN : 0 < N) {a b : ℕ} (h : a % N = b % N) :
    unity N a = unity N b := by
  rw [← unity_mod hN a, ← unity_mod hN b, h]

/-- Zeroth root of unity: `unity N 0 = 1`. -/
theorem unity_zero (N : ℕ) : unity N 0 = 1 := by
  simp [unity, nGonAngle]

/-- Multiplicativity: `unity N a * unity N b = unity N (a + b)`. -/
theorem unity_mul (N a b : ℕ) : unity N a * unity N b = unity N (a + b) := by
  have hθ : nGonAngle N a + nGonAngle N b = nGonAngle N (a + b) := by
    unfold nGonAngle
    push_cast
    ring
  rw [unity, unity, unity, ← Complex.exp_add, ← add_mul, ← Complex.ofReal_add, hθ]

/-- Powers: `unity N (j*d) = (unity N j)^d`. -/
theorem unity_pow (N j d : ℕ) : unity N (j * d) = (unity N j) ^ d := by
  induction d with
  | zero => rw [Nat.mul_zero, unity_zero, pow_zero]
  | succ d ih => rw [Nat.mul_succ, ← unity_mul, ih, pow_succ]; ring

/-- The index-`N-m` root is the inverse of the index-`m` root: `unity N (N-m) =
    (unity N m)^(-1)` for `0 < m < N`. -/
theorem unity_inv {N : ℕ} (hN : 0 < N) {m : ℕ} (h2 : m < N) :
    unity N (N - m) = (unity N m)⁻¹ := by
  have hN0 : (0 : ℝ) < N := by exact_mod_cast hN
  have hNne : (N : ℝ) ≠ 0 := hN0.ne.symm
  have hθ : nGonAngle N (N - m) = 2 * Real.pi - nGonAngle N m := by
    unfold nGonAngle
    rw [div_eq_iff hNne, Nat.cast_sub (by omega)]
    field_simp [hNne]
    ring
  rw [unity, unity, hθ]
  conv_lhs => rw [Complex.ofReal_sub, sub_mul, Complex.exp_sub]
  rw [exp_two_pi_I, one_div]

/-- Nontriviality: for `1 <= m < N` the root `unity N m` is not `1`. -/
theorem unity_ne_one {N : ℕ} (hN : 0 < N) {m : ℕ} (h1 : 1 ≤ m) (h2 : m < N) :
    unity N m ≠ 1 := by
  intro h
  have hN0 : (0 : ℝ) < N := by exact_mod_cast hN
  have hNne : (N : ℝ) ≠ 0 := hN0.ne.symm
  rw [unity] at h
  rw [Complex.exp_eq_one_iff] at h
  obtain ⟨t, ht⟩ := h
  have hstep : (nGonAngle N m : ℂ) = (((t : ℝ) * (2 * Real.pi) : ℝ) : ℂ) := by
    refine mul_right_cancel₀ Complex.I_ne_zero ?_
    rw [ht]
    push_cast
    ring
  have hθ : nGonAngle N m = (t : ℝ) * (2 * Real.pi) :=
    Complex.ofReal_injective hstep
  unfold nGonAngle at hθ
  have hmn : (m : ℝ) = (t : ℝ) * N := by
    rw [div_eq_iff hNne] at hθ
    have hpi : (2 * Real.pi : ℝ) ≠ 0 := by positivity
    have h2' : (2 * Real.pi) * ((t : ℝ) * N) = ((t : ℝ) * (2 * Real.pi)) * N := by ring
    exact mul_left_cancel₀ hpi (by rw [h2']; exact hθ)
  have htval : (t : ℝ) = (m : ℝ) / N := by
    rw [eq_div_iff hNne]
    linarith
  have htpos : (0 : ℝ) < (t : ℝ) := by
    rw [htval]
    exact div_pos (by exact_mod_cast h1) hN0
  have htpos1 : (t : ℝ) < 1 := by
    rw [htval]
    exact (div_lt_one hN0).mpr (by exact_mod_cast h2)
  have ht1 : 0 < (t : ℤ) := by exact_mod_cast htpos
  have ht2 : (t : ℤ) < 1 := by exact_mod_cast htpos1
  omega

/-- The conjugate of a root of unity is its inverse. -/
theorem unity_conj_inv (N m : ℕ) : conj (unity N m) = (unity N m)⁻¹ := by
  have h1 : (unity N m) * conj (unity N m) = 1 := by
    have hc := Complex.mul_conj (unity N m)
    rw [normSq_unity, Complex.ofReal_one] at hc
    exact hc
  have hu0 : unity N m ≠ 0 := Complex.exp_ne_zero _
  rw [← one_div, eq_div_iff hu0, mul_comm]
  exact h1

/-- Injectivity of `m ↦ unity N m` on the index range `0..N-1`. -/
theorem unity_inj {N : ℕ} (hN : 0 < N) {a b : ℕ} (ha : a < N) (hb : b < N)
    (h : unity N a = unity N b) : a = b := by
  by_contra hne
  have hu0 : unity N a ≠ 0 := Complex.exp_ne_zero _
  have h1 : unity N a * unity N (N - b) = 1 := by
    rw [unity_inv hN hb, ← h, mul_inv_cancel hu0]
  rw [unity_mul N a (N - b)] at h1
  rcases le_total b a with hle | hlt
  · have hsplit : a + (N - b) = (a - b) + N := by omega
    have hmod : (a + (N - b)) % N = a - b := by
      rw [hsplit, show ((a - b) + N) % N = ((a - b) + N * 1) % N by rw [Nat.mul_one],
        Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt (by omega)]
    have h2 : unity N ((a + (N - b)) % N) = 1 := by
      rw [unity_mod hN (a + (N - b))]
      exact h1
    rw [hmod] at h2
    exact unity_ne_one hN (by omega) (by omega) h2
  · have hmod : (a + (N - b)) % N = a + (N - b) := Nat.mod_eq_of_lt (by omega)
    have h2 : unity N ((a + (N - b)) % N) = 1 := by
      rw [unity_mod hN (a + (N - b))]
      exact h1
    rw [hmod] at h2
    exact unity_ne_one hN (by omega) (by omega) h2

/-- Angle bookkeeping: going `j + N - k` steps around the polygon equals `j` steps
    minus `k` steps plus a full turn. -/
theorem nGonAngle_add {N : ℕ} (hN : 0 < N) (j k : ℕ) (hk : k < N) :
    nGonAngle N k + nGonAngle N (j + N - k) = nGonAngle N j + 2 * Real.pi := by
  have hN0 : (0 : ℝ) < N := by exact_mod_cast hN
  have hNne : (N : ℝ) ≠ 0 := hN0.ne.symm
  have hinner : (k : ℕ) + (j + N - k) = j + N := by omega
  unfold nGonAngle
  refine mul_right_cancel₀ hNne ?_
  rw [add_mul, add_mul, div_mul_cancel _ hNne, div_mul_cancel _ hNne,
    div_mul_cancel _ hNne, ← mul_add, ← mul_add, ← Nat.cast_add, hinner]
  push_cast
  ring

/-- The shifted root `unity N (j + N - k)` factors as `unity N j * (unity N k)^(-1)`. -/
theorem unity_shift {N : ℕ} (hN : 0 < N) (j k : ℕ) (hk : k < N) :
    unity N (j + N - k) = unity N j * (unity N k)⁻¹ := by
  have hθ := nGonAngle_add hN j k hk
  have hθs : nGonAngle N (j + N - k) = nGonAngle N j - nGonAngle N k + 2 * Real.pi := by
    linarith
  rw [unity, unity, unity, hθs]
  conv_lhs => rw [Complex.ofReal_add, Complex.ofReal_sub, add_mul, Complex.exp_add,
    sub_mul, Complex.exp_sub]
  rw [exp_two_pi_I, mul_one, div_eq_mul_inv]

/-- Modular re-indexing, left half: `((j + N - k) % N + k) % N = j` for `j, k < N`. -/
theorem mod_shift_left {N k : ℕ} (hk : k < N) {j : ℕ} (hj : j < N) :
    ((j + N - k) % N + k) % N = j := by
  rw [Nat.mod_add_mod]
  have h2 : j + N - k + k = j + N := by omega
  rw [h2, show (j + N) % N = (j + N * 1) % N by rw [Nat.mul_one],
    Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hj]

/-- Modular re-indexing, right half: `((m + k) % N + N - k) % N = m` for `m, k < N`. -/
theorem mod_shift_right {N k : ℕ} (hN : 0 < N) (hk : k < N) {m : ℕ} (hm : m < N) :
    (((m + k) % N + N - k) % N) = m := by
  rcases lt_or_ge (m + k) N with hlt | hge
  · have hs : (m + k) % N = m + k := Nat.mod_eq_of_lt hlt
    rw [hs, show m + k + N - k = m + N by omega,
      show (m + N) % N = (m + N * 1) % N by rw [Nat.mul_one],
      Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hm]
  · have hlt2 : m + k - N < N := by omega
    have hs : (m + k) % N = m + k - N := by
      conv_lhs => rw [show m + k = m + k - N + N * 1 by omega]
      rw [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hlt2]
    rw [hs]
    have h4 : m + k - N + N - k = m := by omega
    rw [h4, Nat.mod_eq_of_lt hm]

/-- The re-index `(j + N - k) % N` never lands on `0` when `j != k < N`. -/
theorem mod_shift_ne_zero {N k : ℕ} (hN : 0 < N) (hk : k < N) {j : ℕ} (hj : j < N)
    (hne : (j : ℕ) ≠ k) : (j + N - k) % N ≠ 0 := by
  rcases le_total k j with hle | hlt
  · have hsplit : j + N - k = (j - k) + N := by omega
    rw [hsplit, show ((j - k) + N) % N = ((j - k) + N * 1) % N by rw [Nat.mul_one],
      Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt (by omega)]
    exact ne_of_gt (by omega)
  · have hsplit : j + N - k = N - (k - j) := by omega
    rw [hsplit, Nat.mod_eq_of_lt (by omega)]
    exact ne_of_gt (by omega)

/-! ### Section 3: Finite sums of roots of unity -/

/-- The finite geometric factorization `(1 - u) * sum_(i<m) u^i = 1 - u^m`. -/
theorem factor_geom (u : ℂ) (m : ℕ) :
    (1 - u) * ∑ i in Finset.range m, u ^ i = 1 - u ^ m := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
    ring

/-- The full geometric sum of a nontrivial root of unity vanishes:
    `sum_(d<N) u^(j*d) = 0` for `1 <= j < N`. -/
theorem sum_unity_range_zero {N : ℕ} (hN : 0 < N) {j : ℕ} (hj : 1 ≤ j) (hjN : j < N) :
    ∑ d in Finset.range N, unity N (j * d) = 0 := by
  have hu1 : unity N j ≠ 1 := unity_ne_one hN hj hjN
  have hmod : (j * N) % N = 0 := by
    rw [Nat.mul_mod, Nat.mod_self, mul_zero, Nat.zero_mod]
  have huN : (unity N j) ^ N = 1 := by
    rw [← unity_pow N j N, ← unity_mod hN (j * N), hmod, unity_zero]
  have hne0 : 1 - unity N j ≠ 0 := sub_ne_zero.mpr fun h => hu1 h.symm
  have hzero := factor_geom (unity N j) N
  rw [← Finset.sum_congr rfl (fun d _ => unity_pow N j d), huN, sub_self] at hzero
  exact (mul_eq_zero.mp hzero).resolve_left hne0

/-- The nonzero-residue geometric sum: `sum_(d=1)^(N-1) u^(j*d) = -1` for
    `1 <= j < N`. -/
theorem sum_unity_icc {N : ℕ} (hN : 0 < N) {j : ℕ} (hj : 1 ≤ j) (hjN : j < N) :
    ∑ d in Finset.Icc 1 (N - 1), unity N (j * d) = -1 := by
  have h1 : ∑ d in Finset.range N, unity N (j * d) = 0 :=
    sum_unity_range_zero hN hj hjN
  have hset : Finset.range N = insert 0 (Finset.Icc 1 (N - 1)) := by
    ext d
    simp only [Finset.mem_range, Finset.mem_insert, Finset.mem_Icc]
    omega
  rw [hset, Finset.sum_insert (by simp : (0 : ℕ) ∉ Finset.Icc 1 (N - 1)),
    Nat.mul_zero j, unity_zero] at h1
  exact eq_neg_of_add_eq_zero_right h1

/-- The pairing identity `1/(1-u^d) + 1/(1-u^(N-d)) = 1` for `1 <= d < N`. -/
theorem pair_inv_add {N : ℕ} (hN : 0 < N) {d : ℕ} (h1 : 1 ≤ d) (h2 : d ≤ N - 1) :
    1 / (1 - unity N d) + 1 / (1 - unity N (N - d)) = 1 := by
  have hne : unity N d ≠ 1 := unity_ne_one hN h1 (by omega)
  have hu0 : unity N d ≠ 0 := Complex.exp_ne_zero _
  rw [unity_inv hN (by omega)]
  have hd1 : 1 - unity N d ≠ 0 := sub_ne_zero.mpr fun h => hne h.symm
  have hd2 : 1 - (unity N d)⁻¹ ≠ 0 := sub_ne_zero.mpr fun h => hne (inv_eq_one.mp h.symm)
  have hkey : (1 - unity N d) * ((1 - (unity N d)⁻¹)⁻¹) = -(unity N d) := by
    have hkey' : (1 - unity N d) * ((1 - (unity N d)⁻¹)⁻¹) * (1 - (unity N d)⁻¹)
        = -(unity N d) * (1 - (unity N d)⁻¹) := by
      rw [mul_assoc, inv_mul_cancel hd2, mul_one, neg_mul, mul_sub, mul_one,
        mul_inv_cancel hu0, neg_sub]
    exact mul_right_cancel₀ hd2 hkey'
  have hstep : (1 - unity N d) * (1 / (1 - unity N d) + 1 / (1 - (unity N d)⁻¹))
      = (1 - unity N d) * 1 := by
    rw [mul_add, one_div, one_div, mul_inv_cancel hd1, hkey]
    ring
  exact mul_left_cancel₀ hd1 hstep

/-- The paired sum: `sum_(d=1)^(N-1) 1/(1-u^d) = (N-1)/2`. -/
theorem sum_inv_one {N : ℕ} (hN : 0 < N) :
    ∑ d in Finset.Icc 1 (N - 1), 1 / (1 - unity N d) = ((N - 1 : ℕ) : ℂ) / 2 := by
  have hcard : (Finset.Icc 1 (N - 1)).card = N - 1 := by
    have hset : Finset.Icc 1 (N - 1) = (Finset.range N).erase 0 := by
      ext d
      simp only [Finset.mem_Icc, Finset.mem_erase, Finset.mem_range]
      omega
    rw [hset, Finset.card_erase_of_mem (Finset.mem_range.mpr hN), Finset.card_range]
  have hpair : ∀ d ∈ Finset.Icc 1 (N - 1),
      1 / (1 - unity N d) + 1 / (1 - unity N (N - d)) = 1 := fun d hd =>
    pair_inv_add hN (Finset.mem_Icc.mp hd).1 (Finset.mem_Icc.mp hd).2
  have hflip : ∑ d in Finset.Icc 1 (N - 1), 1 / (1 - unity N (N - d))
      = ∑ d in Finset.Icc 1 (N - 1), 1 / (1 - unity N d) := by
    refine Finset.sum_nbij (s := Finset.Icc 1 (N - 1)) (t := Finset.Icc 1 (N - 1))
      (f := fun d : ℕ => 1 / (1 - unity N (N - d)))
      (g := fun x : ℕ => 1 / (1 - unity N x))
      (fun d : ℕ => N - d) (fun d hd => ?_) (fun d hd d' hd' h => ?_)
      (fun x hx => ?_) fun d _ => rfl
    · obtain ⟨hd1, hd2⟩ := Finset.mem_Icc.mp hd
      refine Finset.mem_Icc.mpr ⟨?_, ?_⟩
      · have hdN : d < N := Nat.lt_of_le_of_lt hd2
          (Nat.sub_lt hN (by norm_num : (0 : ℕ) < 1))
        have h1 : N - d ≠ 0 := by
          intro h0
          rw [Nat.sub_eq_zero_iff_le] at h0
          exact absurd h0 (Nat.not_le.mpr hdN)
        exact Nat.one_le_iff_ne_zero.mpr h1
      · exact Nat.sub_le_sub_left hd1 N
    · obtain ⟨_, hd2⟩ := Finset.mem_Icc.mp hd
      obtain ⟨_, hd4⟩ := Finset.mem_Icc.mp hd'
      beta_reduce at h
      have hdN : d < N :=
        Nat.lt_of_le_of_lt hd2 (Nat.sub_lt hN (by norm_num : (0 : ℕ) < 1))
      have hdN' : d' < N :=
        Nat.lt_of_le_of_lt hd4 (Nat.sub_lt hN (by norm_num : (0 : ℕ) < 1))
      have e1 : N - d + d = N := Nat.sub_add_cancel hdN.le
      have e2 : N - d' + d' = N := Nat.sub_add_cancel hdN'.le
      have h1 : N - d' + d = N := by rw [← h, e1]
      have h2 : N - d' + d = N - d' + d' := by rw [h1, e2]
      exact Nat.add_left_cancel h2
    · obtain ⟨hx1, hx2⟩ := Finset.mem_Icc.mp hx
      refine ⟨N - x, Finset.mem_Icc.mpr ⟨?_, ?_⟩, ?_⟩
      · have hxN : x < N := Nat.lt_of_le_of_lt hx2
          (Nat.sub_lt hN (by norm_num : (0 : ℕ) < 1))
        have h1 : N - x ≠ 0 := by
          intro h0
          rw [Nat.sub_eq_zero_iff_le] at h0
          exact absurd h0 (Nat.not_le.mpr hxN)
        exact Nat.one_le_iff_ne_zero.mpr h1
      · exact Nat.sub_le_sub_left hx1 N
      · have hxN : x < N :=
          Nat.lt_of_le_of_lt hx2 (Nat.sub_lt hN (by norm_num : (0 : ℕ) < 1))
        exact Nat.sub_sub_self hxN.le
  have hadd : (∑ d in Finset.Icc 1 (N - 1), 1 / (1 - unity N d)
      + ∑ d in Finset.Icc 1 (N - 1), 1 / (1 - unity N (N - d)))
      = ((N - 1 : ℕ) : ℂ) := by
    rw [← Finset.sum_add_distrib, Finset.sum_congr rfl (fun d hd => hpair d hd),
      Finset.sum_const, hcard]
    simp
  have h2 : (∑ d in Finset.Icc 1 (N - 1), 1 / (1 - unity N d)) * 2
      = ((N - 1 : ℕ) : ℂ) := by
    have h := hadd
    rw [hflip] at h
    rw [mul_two, h]
  rw [eq_div_iff two_ne_zero]
  exact h2

/-- The shifted sum: `sum_(d=1)^(N-1) u^(m*d)/(1-u^d) = m - (N+1)/2` for
    `1 <= m <= N-1`. -/
theorem sum_shift {N : ℕ} (hN : 0 < N) {m : ℕ} (hm : 1 ≤ m) (hmN : m ≤ N - 1) :
    ∑ d in Finset.Icc 1 (N - 1), unity N (m * d) / (1 - unity N d)
      = (((m : ℝ) - ((N + 1 : ℕ) : ℝ) / 2 : ℝ) : ℂ) := by
  have hden : ∀ d ∈ Finset.Icc 1 (N - 1), 1 - unity N d ≠ 0 := fun d hd =>
    sub_ne_zero.mpr fun h => by
      have h' := Finset.mem_Icc.mp hd
      exact unity_ne_one hN h'.1 (by omega) h.symm
  have hcard : (Finset.Icc 1 (N - 1)).card = N - 1 := by
    have hset : Finset.Icc 1 (N - 1) = (Finset.range N).erase 0 := by
      ext d
      simp only [Finset.mem_Icc, Finset.mem_erase, Finset.mem_range]
      omega
    rw [hset, Finset.card_erase_of_mem (Finset.mem_range.mpr hN), Finset.card_range]
  have hspli : ∀ d ∈ Finset.Icc 1 (N - 1),
      unity N (m * d) / (1 - unity N d) + ∑ i in Finset.range m, unity N (i * d)
        = 1 / (1 - unity N d) := by
    intro d hd
    have hne := hden d hd
    have hfac : 1 - unity N (m * d)
        = (1 - unity N d) * ∑ i in Finset.range m, unity N (i * d) := by
      rw [show m * d = d * m from Nat.mul_comm m d, unity_pow N d m, ← factor_geom]
      exact congrArg (fun s : ℂ => (1 - unity N d) * s)
        (Finset.sum_congr rfl fun i _ => by
          show (unity N d) ^ i = unity N (i * d)
          rw [← unity_pow N d i, Nat.mul_comm d i])
    have hstep : (1 - unity N d) * (unity N (m * d) / (1 - unity N d)
        + ∑ i in Finset.range m, unity N (i * d))
        = (1 - unity N d) * (1 / (1 - unity N d)) := by
      rw [mul_add, mul_div_assoc', mul_div_cancel_left _ hne, ← hfac, one_div,
        mul_inv_cancel hne]
      ring
    exact mul_left_cancel₀ hne hstep
  have hsplit : ∑ d in Finset.Icc 1 (N - 1), unity N (m * d) / (1 - unity N d)
      + ∑ d in Finset.Icc 1 (N - 1), ∑ i in Finset.range m, unity N (i * d)
      = ∑ d in Finset.Icc 1 (N - 1), 1 / (1 - unity N d) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun d hd => hspli d hd
  rw [Finset.sum_comm] at hsplit
  have hinner : ∑ i in Finset.range m, ∑ d in Finset.Icc 1 (N - 1), unity N (i * d)
      = ((N - 1 : ℕ) : ℂ) - ((m - 1 : ℕ) : ℂ) := by
    have hrange : Finset.range m = insert 0 (Finset.Icc 1 (m - 1)) := by
      ext i
      simp only [Finset.mem_range, Finset.mem_insert, Finset.mem_Icc]
      omega
    have hcardm : (Finset.Icc 1 (m - 1)).card = m - 1 := by
      have hsetm : Finset.Icc 1 (m - 1) = (Finset.range m).erase 0 := by
        ext d
        simp only [Finset.mem_Icc, Finset.mem_erase, Finset.mem_range]
        omega
      rw [hsetm, Finset.card_erase_of_mem (Finset.mem_range.mpr hm), Finset.card_range]
    have h0term : ∑ d in Finset.Icc 1 (N - 1), unity N (0 * d)
        = ((N - 1 : ℕ) : ℂ) := by
      rw [Finset.sum_congr rfl (fun d _ => by rw [Nat.zero_mul, unity_zero]),
        Finset.sum_const, hcard]
      simp
    have hrest : ∑ i in Finset.Icc 1 (m - 1), ∑ d in Finset.Icc 1 (N - 1),
        unity N (i * d) = -((m - 1 : ℕ) : ℂ) := by
      rw [Finset.sum_congr rfl (fun i hi => sum_unity_icc hN (Finset.mem_Icc.mp hi).1
          (by have hi' := Finset.mem_Icc.mp hi; omega)),
        Finset.sum_const, hcardm]
      simp
    rw [hrange, Finset.sum_insert (by simp : (0 : ℕ) ∉ Finset.Icc 1 (m - 1)),
      h0term, hrest]
    ring
  rw [hinner, sum_inv_one hN] at hsplit
  rw [eq_sub_of_add_eq hsplit]
  push_cast [Nat.cast_sub (by omega : (1 : ℕ) ≤ N), Nat.cast_sub (by omega : (1 : ℕ) ≤ m)]
  ring

/-! ### Section 4: The closed form of the coupling coefficient -/

/-- Vanishing at the zero mode: `B(0) = 0`. -/
theorem ringCoup_zero (N : ℕ) : ringCoup N 0 = 0 := by
  unfold ringCoup
  refine Finset.sum_eq_zero fun d _ => ?_
  rw [Nat.zero_mul, unity_zero, sub_self, zero_div]

/-- The first coupling coefficient: `B(1) = (N-1)/2`. -/
theorem ringCoup_one {N : ℕ} (hN : 0 < N) :
    ringCoup N 1 = ((N - 1 : ℕ) : ℂ) / 2 := by
  have hden : ∀ d ∈ Finset.Icc 1 (N - 1), 1 - unity N d ≠ 0 := fun d hd =>
    sub_ne_zero.mpr fun h => by
      have h' := Finset.mem_Icc.mp hd
      exact unity_ne_one hN h'.1 (by omega) h.symm
  have hterm : ∀ d ∈ Finset.Icc 1 (N - 1),
      (1 - unity N (1 * d)) / (1 - unity N d) ^ 2 = 1 / (1 - unity N d) := by
    intro d hd
    have hne := hden d hd
    rw [Nat.one_mul, div_eq_mul_inv, div_eq_mul_inv, pow_two, mul_inv, ← mul_assoc,
      mul_inv_cancel hne, one_mul]
  unfold ringCoup
  rw [Finset.sum_congr rfl (fun d hd => hterm d hd)]
  exact sum_inv_one hN

/-- Recursion step: `B(m+1) = B(m) + m - (N+1)/2` for `1 <= m <= N-1`. -/
theorem ringCoup_succ {N : ℕ} (hN : 0 < N) {m : ℕ} (hm : 1 ≤ m) (hmN : m ≤ N - 1) :
    ringCoup N (m + 1)
      = ringCoup N m + (((m : ℝ) - ((N + 1 : ℕ) : ℝ) / 2 : ℝ) : ℂ) := by
  have hden : ∀ d ∈ Finset.Icc 1 (N - 1), 1 - unity N d ≠ 0 := fun d hd =>
    sub_ne_zero.mpr fun h => by
      have h' := Finset.mem_Icc.mp hd
      exact unity_ne_one hN h'.1 (by omega) h.symm
  have hterm : ∀ d ∈ Finset.Icc 1 (N - 1),
      (1 - unity N ((m + 1) * d)) / (1 - unity N d) ^ 2
        = (1 - unity N (m * d)) / (1 - unity N d) ^ 2
          + unity N (m * d) / (1 - unity N d) := by
    intro d hd
    have hne := hden d hd
    have hne2 := pow_ne_zero 2 hne
    have hp1 : unity N ((m + 1) * d) = (unity N d) ^ m * unity N d := by
      rw [show (m + 1) * d = m * d + d from by ring, ← unity_mul,
        show m * d = d * m from Nat.mul_comm m d, unity_pow N d m]
    have h3' : (1 - unity N d) ^ 2 * (unity N (m * d) / (1 - unity N d))
          * (1 - unity N d)
        = (1 - unity N d) * unity N (m * d) * (1 - unity N d) := by
      rw [mul_assoc, div_mul_cancel (unity N (m * d)) hne]
      ring
    have h3 : (1 - unity N d) ^ 2 * (unity N (m * d) / (1 - unity N d))
        = (1 - unity N d) * unity N (m * d) :=
      mul_right_cancel₀ hne h3'
    have hstep : (1 - unity N d) ^ 2
        * ((1 - unity N ((m + 1) * d)) / (1 - unity N d) ^ 2)
        = (1 - unity N d) ^ 2
          * ((1 - unity N (m * d)) / (1 - unity N d) ^ 2
            + unity N (m * d) / (1 - unity N d)) := by
      rw [hp1, mul_add, h3, mul_div_assoc', mul_div_cancel_left _ hne2,
        mul_div_assoc', mul_div_cancel_left _ hne2,
        show m * d = d * m from Nat.mul_comm m d, unity_pow N d m]
      ring
    exact mul_left_cancel₀ hne2 hstep
  unfold ringCoup
  rw [Finset.sum_congr rfl (fun d hd => hterm d hd), Finset.sum_add_distrib,
    sum_shift hN hm hmN]

/-- MAIN THEOREM: the closed form of the coupling coefficient,
    `B(m) = (N-m)*(2-m)/2` for `1 <= m <= N-1`. -/
theorem ringCoup_eq {N : ℕ} (hN : 0 < N) {m : ℕ} (hm : 1 ≤ m) (hmN : m ≤ N - 1) :
    ringCoup N m = (((N - m : ℝ) * (2 - m : ℝ) / 2 : ℝ) : ℂ) := by
  revert hm hmN
  induction m with
  | zero => intro h1 _; exact absurd h1 (Nat.not_succ_le_zero 0)
  | succ m ih =>
    intro hm hmN
    rcases Nat.eq_zero_or_pos m with h0 | hpos
    · subst h0
      rw [ringCoup_one hN]
      push_cast [Nat.cast_sub (by omega : (1 : ℕ) ≤ N)]
      ring
    · have hm' : m ≤ N - 1 := by omega
      rw [ringCoup_succ hN hpos hm', ih hpos hm']
      push_cast [Nat.cast_sub (show (m : ℕ) ≤ N by omega),
        Nat.cast_sub (show (m + 1 : ℕ) ≤ N by omega)]
      ring

/-- The second coupling coefficient vanishes: `B(2) = 0` for `N >= 3`. -/
theorem ringCoup_two {N : ℕ} (hN : 3 ≤ N) : ringCoup N 2 = 0 := by
  rw [ringCoup_eq (by omega) (by omega) (by omega)]
  push_cast
  ring

/-- The mode-pairing symmetry: `B(m) = B((N+2-m) mod N)` for `1 <= m <= N-1`. -/
theorem ringCoup_pair {N : ℕ} (hN : 0 < N) {m : ℕ} (hm : 1 ≤ m) (hmN : m ≤ N - 1) :
    ringCoup N m = ringCoup N ((N + 2 - m) % N) := by
  rcases lt_or_ge m 2 with h2m | h2m
  · have hm1 : m = 1 := by omega
    subst hm1
    rw [show (N + 2 - 1) % N = 1 from by
      rw [show N + 2 - 1 = 1 + N * 1 from by rw [Nat.mul_one]; omega,
        Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt (by omega)]]
  · rcases lt_or_ge m 3 with h3m | h3m
    · have hm2 : m = 2 := by omega
      subst hm2
      rw [show (N + 2 - 2) % N = 0 from by
        rw [show N + 2 - 2 = N from by omega, Nat.mod_self],
        ringCoup_two (by omega), ringCoup_zero]
    · rw [Nat.mod_eq_of_lt (by omega), ringCoup_eq hN hm hmN,
        ringCoup_eq hN (by omega) (by omega)]
      push_cast [Nat.cast_sub (show (m : ℕ) ≤ N by omega),
        Nat.cast_sub (show (m : ℕ) ≤ N + 2 by omega),
        Nat.cast_sub (show (N + 2 - m : ℕ) ≤ N by omega)]
      ring

/-! ### Section 5: The mode action of the linearized dynamics -/

/-- Injectivity factor: `w_k - w_j != 0` for distinct vertices of the ring. -/
theorem unity_sub_ne_zero {N : ℕ} (hN : 0 < N) {k j : ℕ} (hk : k < N) (hj : j < N)
    (hne : j ≠ k) : unity N k - unity N j ≠ 0 := by
  intro h0
  rw [sub_eq_zero] at h0
  exact hne (unity_inj hN hj hk h0.symm)

/-- Per-term shape of the linearized pair coupling: the factor `(w_k-w_j)^2/|w_k-w_j|^4`
    turns `conj(v*(u^(m*k) - u^(m*j)))` into
    `conj((v*(u^(m*k) - u^(m*j)))/(w_k-w_j)^2)`. -/
theorem lin_term {N : ℕ} (hN : 0 < N) {m k j : ℕ} (hk : k < N) (hj : j < N)
    (hne : j ≠ k) (v : ℂ) :
    (unity N k - unity N j) ^ 2 / ((Complex.normSq (unity N k - unity N j)) ^ 2 : ℂ)
        * conj (v * unity N (m * k) - v * unity N (m * j))
      = conj ((v * unity N (m * k) - v * unity N (m * j))
          / (unity N k - unity N j) ^ 2) := by
  have hw0 : unity N k - unity N j ≠ 0 := unity_sub_ne_zero hN hk hj hne
  have hfac : ((Complex.normSq (unity N k - unity N j)) : ℂ)
      = (unity N k - unity N j) * conj (unity N k - unity N j) :=
    (Complex.mul_conj _).symm
  set D : ℂ := v * unity N (m * k) - v * unity N (m * j)
  set w : ℂ := unity N k - unity N j
  rw [hfac, mul_pow]
  rw [div_eq_mul_inv D (w ^ 2), map_mul (starRingEnd ℂ),
    Complex.conj_inv, map_pow (starRingEnd ℂ) w 2, div_mul_eq_mul_div,
    mul_comm (w ^ 2) (conj D), mul_comm (w ^ 2) (conj w ^ 2),
    mul_div_mul_right _ _ (pow_ne_zero 2 hw0), div_eq_mul_inv]

/-- Core re-indexing: the mode-`m` coupling sum over the ring equals
    `(u^(m*k)/u^(2*k)) * B(m)`. -/
theorem ratio_sum {N : ℕ} (hN : 0 < N) (k : ℕ) (hk : k < N) {m : ℕ} (hm : 1 ≤ m)
    (hmN : m ≤ N - 1) :
    ∑ j in (Finset.range N).erase k,
        (unity N (m * k) - unity N (m * j)) / (unity N k - unity N j) ^ 2
      = (unity N (m * k) / unity N (2 * k)) * ringCoup N m := by
  have hnz : unity N (2 * k) ≠ 0 := Complex.exp_ne_zero _
  have hterm : ∀ j ∈ (Finset.range N).erase k,
      (unity N (m * k) - unity N (m * j)) / (unity N k - unity N j) ^ 2
        = (unity N (m * k) / unity N (2 * k))
          * ((1 - unity N (m * ((j + N - k) % N)))
              / (1 - unity N ((j + N - k) % N)) ^ 2) := by
    intro j hj
    obtain ⟨hne, hjN⟩ := Finset.mem_erase.mp hj
    have hjlt : (j : ℕ) < N := Finset.mem_range.mp hjN
    have hd0 : (j + N - k) % N ≠ 0 :=
      mod_shift_ne_zero hN hk hjlt hne
    have hd1 : 1 ≤ (j + N - k) % N := Nat.one_le_iff_ne_zero.mpr hd0
    have hden : 1 - unity N ((j + N - k) % N) ≠ 0 :=
      sub_ne_zero.mpr fun h => unity_ne_one hN hd1 (Nat.mod_lt _ hN) h.symm
    have hukd : ((j + N - k) % N + k) % N = j := mod_shift_left hk hjlt
    have hje : j % N = ((j + N - k) % N + k) % N := by
      rw [Nat.mod_eq_of_lt hjlt, hukd]
    have hme : (m * j) % N = (m * ((j + N - k) % N) + m * k) % N := by
      rw [← Nat.mul_add m ((j + N - k) % N) k, Nat.mul_mod m ((j + N - k) % N + k) N,
        Nat.mul_mod m j N, hje]
    have huj : unity N j = unity N k * unity N ((j + N - k) % N) := by
      have h1 : unity N j = unity N ((j + N - k) % N + k) :=
        unity_congr hN hje
      rw [h1, unity_mul, Nat.add_comm k ((j + N - k) % N)]
    have humj : unity N (m * j)
        = unity N (m * k) * unity N (m * ((j + N - k) % N)) := by
      have h1 : unity N (m * j) = unity N (m * ((j + N - k) % N) + m * k) :=
        unity_congr hN hme
      rw [h1, unity_mul, Nat.add_comm (m * k) (m * ((j + N - k) % N))]
    have hA : unity N k - unity N j
        = unity N k * (1 - unity N ((j + N - k) % N)) := by rw [huj]; ring
    have hB : unity N (m * k) - unity N (m * j)
        = unity N (m * k) * (1 - unity N (m * ((j + N - k) % N))) := by rw [humj]; ring
    rw [hB, hA, mul_pow, ← unity_pow N k 2,
      show (k : ℕ) * 2 = 2 * k from Nat.mul_comm k 2]
    field_simp [hnz, hden]
  have hreindex : ∑ j in (Finset.range N).erase k,
      (1 - unity N (m * ((j + N - k) % N))) / (1 - unity N ((j + N - k) % N)) ^ 2
      = ringCoup N m := by
    unfold ringCoup
    refine Finset.sum_nbij (s := (Finset.range N).erase k)
      (t := Finset.Icc 1 (N - 1))
      (f := fun j : ℕ => (1 - unity N (m * ((j + N - k) % N)))
          / (1 - unity N ((j + N - k) % N)) ^ 2)
      (g := fun x : ℕ => (1 - unity N (m * x)) / (1 - unity N x) ^ 2)
      (fun j : ℕ => (j + N - k) % N) (fun j hj => ?_) (fun j hj j' hj' h => ?_)
      (fun x hx => ?_) fun j _ => rfl
    · obtain ⟨hne, hjmem⟩ := Finset.mem_erase.mp hj
      have hjlt : (j : ℕ) < N := Finset.mem_range.mp hjmem
      have hd0 := mod_shift_ne_zero hN hk hjlt hne
      have hdN : (j + N - k) % N < N := Nat.mod_lt _ hN
      exact Finset.mem_Icc.mpr ⟨Nat.one_le_iff_ne_zero.mpr hd0, by omega⟩
    · obtain ⟨_, hjmem⟩ := Finset.mem_erase.mp hj
      have hjlt : (j : ℕ) < N := Finset.mem_range.mp hjmem
      obtain ⟨_, hjmem'⟩ := Finset.mem_erase.mp hj'
      have hjlt' : (j' : ℕ) < N := Finset.mem_range.mp hjmem'
      beta_reduce at h
      rw [← mod_shift_left hk hjlt, ← mod_shift_left hk hjlt', h]
    · obtain ⟨hx1, hx2⟩ := Finset.mem_Icc.mp hx
      refine ⟨(x + k) % N, Finset.mem_erase.mpr ⟨?_, Finset.mem_range.mpr
        (Nat.mod_lt _ hN)⟩, ?_⟩
      · intro hjk
        have hsr := mod_shift_right hN hk (by omega : (x : ℕ) < N)
        rw [hjk, show k + N - k = N from by omega, Nat.mod_self] at hsr
        omega
      · exact mod_shift_right hN hk (by omega : (x : ℕ) < N)
  rw [Finset.sum_congr rfl (fun j hj => hterm j hj), ← Finset.mul_sum, hreindex]

/-- MAIN THEOREM (mode action): the linearized ring dynamics maps the Fourier mode
    `m` to `-i*omega*E_m(v) - i*c*B(m)*conj(v)*u^(-m*k)*u^(2*k)`, i.e. mode `m`
    couples to mode `2-m` with strength `c*B(m)`. -/
theorem ringLin_mode {N : ℕ} (hN : 0 < N) (c : ℝ) {m : ℕ} (hm : 1 ≤ m)
    (hmN : m ≤ N - 1) (v : ℂ) (k : ℕ) (hk : k < N) :
    ringLin c N (fun j => v * unity N (m * j)) k
      = -Complex.I * (ringOmega c N : ℂ) * (v * unity N (m * k))
        - Complex.I * (c : ℂ) * (ringCoup N m
          * conj (v * unity N (m * k) / unity N (2 * k))) := by
  have hBreal : ringCoup N m = (((N - m : ℝ) * (2 - m : ℝ) / 2 : ℝ) : ℂ) :=
    ringCoup_eq hN hm hmN
  have hconj : conj (v * (unity N (m * k) / unity N (2 * k))
      * (((N - m : ℝ) * (2 - m : ℝ) / 2 : ℝ) : ℂ))
      = (((N - m : ℝ) * (2 - m : ℝ) / 2 : ℝ) : ℂ)
        * conj (v * unity N (m * k) / unity N (2 * k)) := by
    rw [map_mul, Complex.conj_ofReal, mul_comm, ← mul_div_assoc]
  have hcomp : ∀ j ∈ (Finset.range N).erase k,
      conj ((v * unity N (m * k) - v * unity N (m * j))
          / (unity N k - unity N j) ^ 2)
        = conj (v * ((unity N (m * k) - unity N (m * j))
          / (unity N k - unity N j) ^ 2)) := by
    intro j _
    rw [← mul_sub, mul_div_assoc]
  rw [ringLin]
  rw [Finset.sum_congr rfl (fun j hj =>
      lin_term hN hk (Finset.mem_range.mp (Finset.mem_erase.mp hj).2)
        (Finset.mem_erase.mp hj).1 v)]
  rw [Finset.sum_congr rfl (fun j hj => hcomp j hj), ← map_sum, ← Finset.mul_sum,
    ratio_sum hN k hk hm hmN, hBreal,
    ← mul_assoc v (unity N (m * k) / unity N (2 * k))
      (((N - m : ℝ) * (2 - m : ℝ) / 2 : ℝ) : ℂ), hconj]

/-! ### Section 6: The Floquet-block spectrum -/

/-- The spectral values of the Floquet block of the mode pair `{m, 2-m}` are exactly
    the solutions of `sigma^2 + omega^2 = (c*B(m))^2`. -/
theorem ringBlock_eig_iff (c : ℝ) (N m : ℕ) (sigma : ℂ) :
    ringBlockEig c N m sigma ↔
      sigma ^ 2 + ((ringOmega c N : ℝ) : ℂ) ^ 2 = ((c : ℂ) * ringCoup N m) ^ 2 := by
  set Bc : ℂ := (c : ℂ) * ringCoup N m with hBc
  set Oc : ℂ := ((ringOmega c N : ℝ) : ℂ) with hOc
  have hI1 : (Complex.I * Oc) ^ 2 = -(Oc ^ 2) := by
    rw [mul_pow, Complex.I_sq]
    ring
  have hI2 : (Complex.I * Bc) ^ 2 = -(Bc ^ 2) := by
    rw [mul_pow, Complex.I_sq]
    ring
  constructor
  · intro h
    obtain ⟨u, w, hne, e1, e2⟩ := h
    have f1 : (sigma + Complex.I * Oc) * u = -Complex.I * Bc * w := by
      rw [add_mul, ← e1]
      ring
    have f2 : (sigma - Complex.I * Oc) * w = Complex.I * Bc * u := by
      rw [sub_mul, ← e2]
      ring
    have hL : ((sigma + Complex.I * Oc) * u) * ((sigma - Complex.I * Oc) * w)
        = (sigma ^ 2 + Oc ^ 2) * (u * w) := by
      have h1 : ((sigma + Complex.I * Oc) * u) * ((sigma - Complex.I * Oc) * w)
          = ((sigma + Complex.I * Oc) * (sigma - Complex.I * Oc)) * (u * w) := by ring
      have hI3 : (Complex.I * Oc) ^ 2 = -(Oc ^ 2) := by
        rw [mul_pow, Complex.I_sq]
        ring
      have h3 : (sigma + Complex.I * Oc) * (sigma - Complex.I * Oc)
          = sigma ^ 2 + Oc ^ 2 := by
        rw [add_mul, mul_sub sigma sigma (Complex.I * Oc),
          mul_sub (Complex.I * Oc) sigma (Complex.I * Oc),
          mul_comm sigma (Complex.I * Oc), ← sq (Complex.I * Oc), hI3]
        ring
      rw [h1, h3]
    have hR : ((sigma + Complex.I * Oc) * u) * ((sigma - Complex.I * Oc) * w)
        = Bc ^ 2 * (u * w) := by
      have h2 : ((-Complex.I * Bc) * w) * (Complex.I * Bc * u)
          = ((-Complex.I * Bc) * (Complex.I * Bc)) * (u * w) := by ring
      have h4 : (-Complex.I * Bc) * (Complex.I * Bc) = Bc ^ 2 := by
        rw [neg_mul, neg_mul, ← sq, hI2, neg_neg]
      rw [f1, f2, h2, h4]
    rcases hne with hneu | hnew
    · by_cases hw0 : w = 0
      · have h1 : (sigma + Complex.I * Oc) * u = 0 := by rw [f1, hw0, mul_zero]
        have h2 : Complex.I * Bc * u = 0 := by rw [← f2, hw0, mul_zero]
        have hσ' : sigma = -(Complex.I * Oc) := by
          rcases mul_eq_zero.mp h1 with h | hu
          · exact eq_neg_iff_add_eq_zero.mpr h
          · exact absurd hu hneu
        have hB0 : Bc = 0 := by
          rcases mul_eq_zero.mp h2 with h | hu
          · rcases mul_eq_zero.mp h with h3 | h4
            · exact absurd h3 Complex.I_ne_zero
            · exact h4
          · exact absurd hu hneu
        rw [hσ', neg_sq, hI1, hB0, zero_pow (by norm_num : (2 : ℕ) ≠ 0)]
        ring
      · exact mul_right_cancel₀ (mul_ne_zero hneu hw0) (hL.symm.trans hR)
    · by_cases hu0 : u = 0
      · subst hu0
        have h1 : (sigma - Complex.I * Oc) * w = 0 := by rw [f2, mul_zero]
        have hσeq : sigma - Complex.I * Oc = 0 := by
          rcases mul_eq_zero.mp h1 with h | hw
          · exact h
          · exact absurd hw hnew
        have hσ : sigma = Complex.I * Oc := sub_eq_zero.mp hσeq
        have f1' : -Complex.I * Bc * w = 0 := by
          rw [← f1, hσ, mul_zero]
        have hB0 : Bc = 0 := by
          rcases mul_eq_zero.mp f1' with h | hw
          · rcases mul_eq_zero.mp h with h2 | h3
            · exact absurd h2 (fun h' => Complex.I_ne_zero (neg_eq_zero.mp h'))
            · exact h3
          · exact absurd hw hnew
        rw [hσ, hI1, hB0, zero_pow (by norm_num : (2 : ℕ) ≠ 0)]
        ring
      · exact mul_right_cancel₀ (mul_ne_zero hu0 hnew) (hL.symm.trans hR)
  · intro h
    by_cases hσ : sigma = Complex.I * Oc
    · have hB0 : Bc = 0 := by
        have h1 : Bc ^ 2 = 0 := by
          rw [← h, hσ, hI1]
          ring
        exact pow_eq_zero_iff (by norm_num : (2 : ℕ) ≠ 0) |>.mp h1
      refine ⟨0, 1, Or.inr one_ne_zero, ?_, ?_⟩
      · rw [← hOc, mul_assoc Complex.I (c : ℂ) (ringCoup N m), ← hBc, hB0, hσ]
        simp
      · rw [← hOc, mul_assoc Complex.I (c : ℂ) (ringCoup N m), ← hBc, hB0, hσ]
        simp
    · have hne' : sigma - Complex.I * Oc ≠ 0 := sub_ne_zero.mpr hσ
      have h' : Bc ^ 2 - sigma ^ 2 - Oc ^ 2 = 0 := by rw [← h]; ring
      refine ⟨1, Complex.I * Bc / (sigma - Complex.I * Oc), Or.inl one_ne_zero, ?_, ?_⟩
      · rw [← hOc, mul_assoc Complex.I (c : ℂ) (ringCoup N m), ← hBc]
        field_simp [hne']
        ring_nf
        rw [Complex.I_sq]
        linear_combination h'
      · rw [← hOc, mul_assoc Complex.I (c : ℂ) (ringCoup N m), ← hBc]
        field_simp [hne']
        ring

/-- Packaged dispersion relation: the Floquet block of the mode pair `{m, 2-m}` has
    spectral values `sigma` satisfying
    `sigma^2 + omega^2 = (c*(N-m)*(2-m)/2)^2`. -/
theorem ringBlock_eig_iff' {N : ℕ} (hN : 2 ≤ N) (c : ℝ) {m : ℕ} (hm : 1 ≤ m)
    (hmN : m ≤ N - 1) (sigma : ℂ) :
    ringBlockEig c N m sigma ↔
      sigma ^ 2 + ((ringOmega c N : ℝ) : ℂ) ^ 2
        = ((c : ℂ) * (((N - m : ℝ) * (2 - m : ℝ) / 2 : ℝ) : ℂ)) ^ 2 := by
  rw [ringBlock_eig_iff, ringCoup_eq (by omega) hm hmN]

/-! ### Section 7: The Havelock stability threshold -/

/-- For `N >= 8` the mode `m = N/2 + 1` is unstable: it lies in `[3, N-1]` and its
    growth factor `(N-m)*(m-2)` exceeds `N-1`. -/
theorem unstable_mode (N : ℕ) (hN : 8 ≤ N) :
    3 ≤ N / 2 + 1 ∧ N / 2 + 1 ≤ N - 1
      ∧ ((N : ℝ) - ((N / 2 + 1 : ℕ) : ℝ)) * (((N / 2 + 1 : ℕ) : ℝ) - 2)
        > ((N : ℝ) - 1) := by
  rcases Nat.even_or_odd N with hev | hodd
  · obtain ⟨k, rfl⟩ := hev
    have h4 : (4 : ℝ) ≤ k := by exact_mod_cast (by omega : (4 : ℕ) ≤ k)
    have h0le : (0 : ℝ) ≤ k - 4 := by linarith
    rw [show (k + k) / 2 + 1 = k + 1 from by omega]
    refine ⟨by omega, by omega, ?_⟩
    push_cast
    nlinarith [h4, h0le]
  · obtain ⟨k, rfl⟩ := hodd
    have h4 : (4 : ℝ) ≤ k := by exact_mod_cast (by omega : (4 : ℕ) ≤ k)
    have h0le : (0 : ℝ) ≤ k - 3 := by linarith
    rw [show (2 * k + 1) / 2 + 1 = k + 1 from by omega]
    refine ⟨by omega, by omega, ?_⟩
    push_cast
    nlinarith [h4, h0le]

/-- Havelock threshold (arithmetic form): the growth factors `(N-m)*(m-2)` of all
    modes `m in [3, N-1]` are bounded by `N-1` iff `N <= 7`. -/
theorem coupling_bound_iff (hN : 2 ≤ N) :
    (∀ m : ℕ, 3 ≤ m → m ≤ N - 1 →
      ((N : ℤ) - (m : ℤ)) * ((m : ℤ) - 2) ≤ ((N : ℤ) - 1)) ↔ N ≤ 7 := by
  constructor
  · intro hbound
    by_contra h7
    push_neg at h7
    obtain ⟨h3, hmn, hgt⟩ := unstable_mode N h7
    have hleR : ((N : ℝ) - ((N / 2 + 1 : ℕ) : ℝ)) * (((N / 2 + 1 : ℕ) : ℝ) - 2)
        ≤ ((N : ℝ) - 1) := by
      exact_mod_cast hbound (N / 2 + 1) h3 hmn
    linarith [hleR, hgt]
  · intro h7 m h3 hmn
    rcases le_or_lt N 6 with h6 | h7e
    · interval_cases N <;> interval_cases m <;> omega
    · have hN7 : N = 7 := by omega
      subst hN7
      interval_cases m <;> omega

/-- Havelock stability theorem: every spectral value of every Floquet block of the
    regular `N`-gon ring is purely imaginary iff `N <= 7`. -/
theorem ring_stable_iff (hN : 2 ≤ N) (c : ℝ) (hc : 0 < c) :
    (∀ m : ℕ, 1 ≤ m → m ≤ N - 1 → ∀ sigma : ℂ,
        ringBlockEig c N m sigma → sigma.re = 0) ↔ N ≤ 7 := by
  constructor
  · intro hstab
    by_contra h7
    push_neg at h7
    obtain ⟨h3, hmn, hq⟩ := unstable_mode N h7
    have hB : ringCoup N (N / 2 + 1)
        = (((N - (N / 2 + 1 : ℕ) : ℝ) * (2 - (N / 2 + 1 : ℕ) : ℝ) / 2 : ℝ) : ℂ) :=
      ringCoup_eq (by omega) (by omega) (by omega)
    have hN1 : ((N - 1 : ℕ) : ℝ) = (N : ℝ) - 1 := by
      rw [Nat.cast_sub (show (1 : ℕ) ≤ N by omega), Nat.cast_one]
    have hgt2 : (((N : ℝ) - 1) / 2)
        < ((N : ℝ) - ((N / 2 + 1 : ℕ) : ℝ)) * (((N / 2 + 1 : ℕ) : ℝ) - 2) / 2 := by
      rw [div_lt_div_iff (by norm_num : (0 : ℝ) < 2) (by norm_num : (0 : ℝ) < 2)]
      exact mul_lt_mul_of_pos_right hq (by norm_num : (0 : ℝ) < 2)
    have hNR : (8 : ℝ) ≤ (N : ℝ) := by exact_mod_cast h7
    have hmnR : ((N / 2 + 1 : ℕ) : ℝ) ≤ (N : ℝ) - 1 := by
      have h1 : ((N / 2 + 1 : ℕ) : ℝ) ≤ ((N - 1 : ℕ) : ℝ) := Nat.cast_le.mpr hmn
      rw [Nat.cast_sub (show (1 : ℕ) ≤ N by omega), Nat.cast_one] at h1
      exact h1
    have htpos : (0 : ℝ) < (((N : ℝ) - 1) / 2) := by linarith
    have hq2 : (0 : ℝ) ≤ ((N : ℝ) - ((N / 2 + 1 : ℕ) : ℝ))
        * (((N / 2 + 1 : ℕ) : ℝ) - 2) / 2 := by
      have hA : (0 : ℝ) ≤ (N : ℝ) - ((N / 2 + 1 : ℕ) : ℝ) := by linarith
      have hBq : (0 : ℝ) ≤ ((N / 2 + 1 : ℕ) : ℝ) - 2 := by
        have h3R : (3 : ℝ) ≤ ((N / 2 + 1 : ℕ) : ℝ) := by exact_mod_cast h3
        linarith
      exact div_nonneg (mul_nonneg hA hBq) (by norm_num)
    have hsq' : (((N : ℝ) - 1) / 2) ^ 2
        < (((N : ℝ) - ((N / 2 + 1 : ℕ) : ℝ)) * (((N / 2 + 1 : ℕ) : ℝ) - 2) / 2) ^ 2 :=
      sq_lt_sq' (by linarith [htpos, hq2]) hgt2
    have hsq'' : (((N - 1 : ℕ) : ℝ) / 2) ^ 2
        < (((N : ℝ) - ((N / 2 + 1 : ℕ) : ℝ)) * (((N / 2 + 1 : ℕ) : ℝ) - 2) / 2) ^ 2 := by
      rw [hN1]
      exact hsq'
    have hcss : (c * ((N - (N / 2 + 1 : ℕ) : ℝ) * (2 - (N / 2 + 1 : ℕ) : ℝ) / 2)) ^ 2
        > (c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2 := by
      have hswap : ((N - (N / 2 + 1 : ℕ) : ℝ) * (2 - (N / 2 + 1 : ℕ) : ℝ) / 2)
          = -(((N : ℝ) - ((N / 2 + 1 : ℕ) : ℝ)) * (((N / 2 + 1 : ℕ) : ℝ) - 2) / 2) := by
        ring
      rw [hswap, mul_neg, neg_sq]
      have e1 : (c * (((N : ℝ) - ((N / 2 + 1 : ℕ) : ℝ)) * (((N / 2 + 1 : ℕ) : ℝ) - 2)
          / 2)) ^ 2
          = c ^ 2 * (((N : ℝ) - ((N / 2 + 1 : ℕ) : ℝ)) * (((N / 2 + 1 : ℕ) : ℝ) - 2)
            / 2) ^ 2 := by
        rw [mul_pow]
      have e2 : (c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2
          = c ^ 2 * (((N - 1 : ℕ) : ℝ) / 2) ^ 2 := by
        rw [mul_div_assoc, mul_pow]
      rw [e1, e2]
      exact mul_lt_mul_of_pos_left hsq'' (pow_pos hc 2)
    have hY : (0 : ℝ) < (c * ((N - (N / 2 + 1 : ℕ) : ℝ) * (2 - (N / 2 + 1 : ℕ) : ℝ) / 2)) ^ 2
        - (c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2 := by linarith [hcss]
    have hY' : (0 : ℝ) ≤ (c * ((N - (N / 2 + 1 : ℕ) : ℝ) * (2 - (N / 2 + 1 : ℕ) : ℝ) / 2)) ^ 2
        - (c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2 := le_of_lt hY
    have hΩc : ((ringOmega c N : ℝ) : ℂ)
        = (((c * ((N - 1 : ℕ) : ℝ) / 2) : ℝ) : ℂ) := rfl
    have heig : ringBlockEig c N (N / 2 + 1)
        ((Real.sqrt ((c * ((N - (N / 2 + 1 : ℕ) : ℝ) * (2 - (N / 2 + 1 : ℕ) : ℝ) / 2)) ^ 2
          - (c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2) : ℝ) : ℂ) := by
      rw [ringBlock_eig_iff, hB, hΩc]
      rw [← Complex.ofReal_mul, ← Complex.ofReal_pow, ← Complex.ofReal_pow,
        ← Complex.ofReal_pow, Real.sq_sqrt hY', ← Complex.ofReal_add]
      exact congrArg Complex.ofReal (by ring)
    have h0 := hstab (N / 2 + 1) (by omega) hmn
      ((Real.sqrt ((c * ((N - (N / 2 + 1 : ℕ) : ℝ) * (2 - (N / 2 + 1 : ℕ) : ℝ) / 2)) ^ 2
        - (c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2) : ℝ) : ℂ) heig
    rw [Complex.ofReal_re] at h0
    linarith [Real.sqrt_pos.mpr hY]
  · intro hN7 m hm hmN sigma hσ
    have hB : ringCoup N m = (((N - m : ℝ) * (2 - m : ℝ) / 2 : ℝ) : ℂ) :=
      ringCoup_eq (by omega) hm hmN
    have hΩc : ((ringOmega c N : ℝ) : ℂ)
        = (((c * ((N - 1 : ℕ) : ℝ) / 2) : ℝ) : ℂ) := rfl
    rw [ringBlock_eig_iff, hB, hΩc] at hσ
    have hsqreal : (c * ((N - m : ℝ) * (2 - m : ℝ) / 2)) ^ 2
        ≤ (c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2 := by
      rcases lt_or_ge m 2 with h2m | h2m
      · have hm1 : m = 1 := by omega
        subst hm1
        rw [Nat.cast_sub (show (1 : ℕ) ≤ N by omega), Nat.cast_one]
        ring_nf
        linarith
      · rcases lt_or_ge m 3 with h2e | h3m
        · have hm2 : m = 2 := by omega
          subst hm2
          rw [show ((2 : ℝ) - ((2 : ℕ) : ℝ)) = 0 from by norm_num, mul_zero, zero_div,
            mul_zero, zero_pow (by norm_num : (2 : ℕ) ≠ 0)]
          exact sq_nonneg _
        · have hbound := (coupling_bound_iff hN).mpr hN7 m h3m (by omega)
          have hboundR : ((N : ℝ) - (m : ℝ)) * ((m : ℝ) - 2) ≤ ((N : ℝ) - 1) := by
            exact_mod_cast hbound
          have hN1 : ((N - 1 : ℕ) : ℝ) = (N : ℝ) - 1 := by
            rw [Nat.cast_sub (show (1 : ℕ) ≤ N by omega), Nat.cast_one]
          have h2R : (2 : ℝ) ≤ (N : ℝ) := by exact_mod_cast hN
          have hmlt : (m : ℝ) < (N : ℝ) := by
            exact_mod_cast (by omega : m < N)
          have hXpos : (0 : ℝ) ≤ ((N - 1 : ℕ) : ℝ) / 2 := by
            rw [hN1]
            exact le_of_lt (div_pos (by linarith) (by norm_num))
          have hnn : (0 : ℝ) ≤ ((N : ℝ) - (m : ℝ)) * ((m : ℝ) - 2) / 2 := by
            refine div_nonneg (mul_nonneg ?_ ?_) (by norm_num)
            · linarith
            · have h3R : (3 : ℝ) ≤ (m : ℝ) := by exact_mod_cast h3m
              linarith
          have hPle : ((N : ℝ) - (m : ℝ)) * ((m : ℝ) - 2) / 2
              ≤ ((N - 1 : ℕ) : ℝ) / 2 := by
            rw [hN1, div_le_div_iff (by norm_num : (0 : ℝ) < 2)
              (by norm_num : (0 : ℝ) < 2)]
            linarith [hboundR]
          have hPpos : (0 : ℝ) ≤ c * (((N : ℝ) - (m : ℝ)) * ((m : ℝ) - 2) / 2) :=
            mul_nonneg hc.le hnn
          have hXpos2 : (0 : ℝ) ≤ c * (((N - 1 : ℕ) : ℝ) / 2) :=
            mul_nonneg hc.le hXpos
          have hbeta : ((N - m : ℝ) * (2 - m : ℝ) / 2)
              = -(((N : ℝ) - (m : ℝ)) * ((m : ℝ) - 2) / 2) := by ring
          have eQ : (c * ((N - 1 : ℕ) : ℝ) / 2)
              = c * (((N - 1 : ℕ) : ℝ) / 2) := by
            rw [← mul_div_assoc]
          rw [hbeta, mul_neg, neg_sq, eQ]
          refine sq_le_sq' ?_ ?_
          · linarith [hPpos, hXpos2]
          · exact mul_le_mul_of_nonneg_left hPle hc.le
    have hreal : sigma ^ 2
        = (((c * ((N - m : ℝ) * (2 - m : ℝ) / 2)) ^ 2
          - (c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2 : ℝ) : ℂ) := by
      have hΩ2 : ((c * ((N - 1 : ℕ) : ℝ) / 2 : ℝ) : ℂ) ^ 2
          = (((c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2 : ℝ) : ℂ) := by
        rw [← Complex.ofReal_pow]
      rw [eq_sub_of_add_eq hσ, hΩ2, ← Complex.ofReal_mul, ← Complex.ofReal_pow,
        ← Complex.ofReal_sub]
    have hle0 : ((c * ((N - m : ℝ) * (2 - m : ℝ) / 2)) ^ 2
        - (c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2 : ℝ) ≤ 0 := by linarith [hsqreal]
    have hsqσ : sigma ^ 2 = sigma * sigma := pow_two sigma
    have h1 : (sigma * sigma).im = 0 := by
      rw [← hsqσ, hreal, Complex.ofReal_im]
    rw [Complex.mul_im] at h1
    rw [mul_comm sigma.im sigma.re, ← two_mul] at h1
    rcases mul_eq_zero.mp h1 with h2 | h2
    · exact absurd h2 (by norm_num)
    · rcases mul_eq_zero.mp h2 with hre | him
      · exact hre
      · have hP : (sigma * sigma).re = (sigma.re : ℝ) ^ 2 := by
          rw [Complex.mul_re, him, mul_zero, sub_zero, pow_two]
        have h6 : (sigma * sigma).re
            = ((c * ((N - m : ℝ) * (2 - m : ℝ) / 2)) ^ 2
              - (c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2 : ℝ) := by
          rw [← hsqσ, hreal, Complex.ofReal_re]
        have h4 : (sigma.re : ℝ) ^ 2
            = (c * ((N - m : ℝ) * (2 - m : ℝ) / 2)) ^ 2
              - (c * ((N - 1 : ℕ) : ℝ) / 2) ^ 2 := hP.symm.trans h6
        have h5 : (sigma.re : ℝ) ^ 2 = 0 :=
          le_antisymm (by linarith [hle0, h4]) (sq_nonneg (sigma.re : ℝ))
        exact pow_eq_zero_iff (by norm_num : (2 : ℕ) ≠ 0) |>.mp h5

/-! ### Axiom footprint -/

#print axioms exp_two_pi_I
#print axioms normSq_unity
#print axioms unity_mod
#print axioms unity_congr
#print axioms unity_zero
#print axioms unity_mul
#print axioms unity_pow
#print axioms unity_inv
#print axioms unity_ne_one
#print axioms unity_conj_inv
#print axioms unity_inj
#print axioms nGonAngle_add
#print axioms unity_shift
#print axioms mod_shift_left
#print axioms mod_shift_right
#print axioms mod_shift_ne_zero
#print axioms factor_geom
#print axioms sum_unity_range_zero
#print axioms sum_unity_icc
#print axioms pair_inv_add
#print axioms sum_inv_one
#print axioms sum_shift
#print axioms ringCoup_zero
#print axioms ringCoup_one
#print axioms ringCoup_succ
#print axioms ringCoup_eq
#print axioms ringCoup_two
#print axioms ringCoup_pair
#print axioms unity_sub_ne_zero
#print axioms lin_term
#print axioms ratio_sum
#print axioms ringLin_mode
#print axioms ringBlock_eig_iff
#print axioms ringBlock_eig_iff'
#print axioms unstable_mode
#print axioms coupling_bound_iff
#print axioms ring_stable_iff

end TrivortexN.Ring

