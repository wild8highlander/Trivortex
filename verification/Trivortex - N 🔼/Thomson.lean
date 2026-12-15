/-
SPDX-FileCopyrightText: 2026 Isaev Iskhak Khamzatovich
SPDX-License-Identifier: LicenseRef-Proprietary-Wild8Highlander-1.0
-/

import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.Data.Complex.BigOperators
import Mathlib.Tactic

/-!
# TRIVORTEX-N, file 8: linear stability of the `N`-gon with a central vortex

Statement (classical Thomson-Havelock problem with a center vortex of relative
circulation `gamma`): the regular `N`-gon of identical point vortices (scaled
circulation `c = G/(2*pi*R^2)`) with a vortex of circulation `c*gamma` at the
center is rigidly rotating with angular velocity `Omega = c*((N-1)/2 + gamma)`.
In the frame co-rotating with the configuration, the linearized Kirchhoff
dynamics of the vertex perturbations `xi_k = v*exp(2*pi*i*m*k/N)` maps the
Fourier mode `m` to

  `-i*Omega*xi - i*c*(B(m) + gamma)*conj(v)*exp(2*pi*i*(2-m)*k/N)`
  `+ i*c*gamma*u^(2*k)*conj(w)`,

where `B(m) = (N-m)*(2-m)/2` is the ring coupling coefficient and `w` is the
perturbation of the central vortex. Hence the generic blocks of the mode pairs
`{m, 2-m}` (for `m not in {0, 1, 2} mod N`) have dispersion
`sigma^2 + Omega^2 = (c*(B(m)+gamma))^2`. The special block, coupling the
uniform mode `V0`, the conjugated mode `conj V2` and the center displacement
`w`, has the translation root `sigma = -i*Omega` (a rigid translation of the
whole configuration rotates rigidly in the co-rotating frame) together with
the quadratic `sigma^2 + Omega^2 = (c*gamma)^2 + (c*gamma)*(c*N)`. Therefore
the configuration is linearly stable (all spectral values purely imaginary)
iff

  `(N-m)*(m-2) <= N-1+4*gamma` for every `m in [3, N-1]` AND
  `gamma <= (N-1)^2/4`,

and for `gamma <= 0` the special block is stable for every `N >= 2` (the
quadratic factor is `c^2*gamma*(gamma + N) <= 0`). At `gamma = 0` the generic
condition reduces to the Havelock threshold `N <= 7` of file 6.

Main results:
* `thomsonOmega`, `vertexVel`, `centerVel`: the equilibrium rotation and the
  statics (`vertexVel_eq`, `centerVel_zero`);
* `thomsonLin_mode`: the mode action of the linearized vertex dynamics;
* `special_block_of_lin`: the explicit response of the special block;
* `abstractBlock_eig_iff`, `thomsonBlock_eig_iff'`: the dispersion of the
  generic blocks `sigma^2 + Omega^2 = (c*(B(m)+gamma))^2`;
* `centerBlock_eig_iff`: the spectrum of the special block
  (`sigma = -i*Omega` or `sigma^2 + Omega^2 = (c*gamma)*(c*gamma + c*N)`);
* `thomson_stable_iff`, `centerBlock_stable_of_nonpos`,
  `thomson_stable_gamma_zero`: the stability thresholds.

Everything here is self-contained: only Mathlib is imported, nothing from the
root module `Trivortex.lean`; the roots-of-unity toolkit and the mode action
are reused verbatim from the sibling file `Ring.lean`.

Road map. Section 1 fixes the definitions. Section 2 is the roots-of-unity
toolkit and the closed form of `B(m)` (spliced from `Ring.lean`). Section 3 is
the mode action of the linearized ring dynamics (spliced from `Ring.lean`).
Section 4 proves the vertex and center statics. Section 5 computes the mode
action of the full linearized dynamics. Section 6 derives the block spectra
(the generic 2x2 blocks and the special 3x3 block). Section 7 derives the
stability thresholds. Section 8 prints the axiom footprint.
-/

open BigOperators
open scoped ComplexConjugate

namespace TrivortexN.Thomson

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

/-- The angular velocity of the ring alone in scaled form: `omega = c*(N-1)/2`,
    with `c = G/(2*pi*R^2)` the scaled circulation of each ring vortex. -/
noncomputable def ringOmega (c : ℝ) (N : ℕ) : ℝ := c * ((N - 1 : ℕ) : ℝ) / 2

/-- The linearization of the ring-only point-vortex dynamics at the regular
    `N`-gon (used verbatim in the splice below). -/
noncomputable def ringLin (c : ℝ) (N : ℕ) (xi : ℕ → ℂ) (k : ℕ) : ℂ :=
  -Complex.I * (ringOmega c N : ℂ) * xi k
    - Complex.I * (c : ℂ) * ∑ j in (Finset.range N).erase k,
        (unity N k - unity N j) ^ 2 / ((Complex.normSq (unity N k - unity N j)) ^ 2 : ℂ)
          * conj (xi k - xi j)

/-- The angular velocity of the `N`-gon with the central vortex: each ring
    vortex contributes `c` and the central vortex contributes `c*gamma`, so
    `Omega = c*((N-1)/2 + gamma)`. -/
noncomputable def thomsonOmega (c γ : ℝ) (N : ℕ) : ℝ := c * (((N - 1 : ℕ) : ℝ) / 2 + γ)

/-- The (scaled) velocity of the `k`-th vertex of the equilibrium: the ring
    vortices induce `c * sum_(j≠k) 1/conj(u^k - u^j)` and the central vortex
    induces `c*gamma/conj(u^k)`. -/
noncomputable def vertexVel (c γ : ℝ) (N k : ℕ) : ℂ :=
  Complex.I * ((c : ℂ) * ∑ j in (Finset.range N).erase k,
      ((conj (unity N k - unity N j)) : ℂ)⁻¹
    + ((c * γ : ℝ) : ℂ) * ((conj (unity N k)) : ℂ)⁻¹)

/-- The (scaled) velocity of the central vortex: the ring vortices induce
    `c * sum_j 1/conj(0 - u^j)`; the central vortex does not act on itself (so
    the velocity is independent of the central circulation `_gamma`). -/
noncomputable def centerVel (c : ℝ) (_γ : ℝ) (N : ℕ) : ℂ :=
  Complex.I * ((c : ℂ) * ∑ j in Finset.range N, ((conj (-unity N j)) : ℂ)⁻¹)

/-- The linearization of the full point-vortex dynamics (ring of `N` vortices
    plus the central vortex) at the equilibrium, in the frame co-rotating with
    angular velocity `Omega = c*((N-1)/2 + gamma)`: the perturbation `xi` of
    the `k`-th vertex and `w` of the center evolve as
    `-i*Omega*xi_k - i*c*sum_(j≠k) (w_k-w_j)^2/|w_k-w_j|^4 * conj(xi_k-xi_j)`
    `- i*c*gamma*u^(2k)*conj(xi_k) + i*c*gamma*u^(2k)*conj(w)`. -/
noncomputable def thomsonLin (c γ : ℝ) (N : ℕ) (xi : ℕ → ℂ) (w : ℂ) (k : ℕ) : ℂ :=
  -Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * xi k
    - Complex.I * (c : ℂ) * ∑ j in (Finset.range N).erase k,
        (unity N k - unity N j) ^ 2 / ((Complex.normSq (unity N k - unity N j)) ^ 2 : ℂ)
          * conj (xi k - xi j)
    - Complex.I * ((c * γ : ℝ) : ℂ) * unity N (2 * k) * conj (xi k)
    + Complex.I * ((c * γ : ℝ) : ℂ) * unity N (2 * k) * conj w

/-- The linearization of the central vortex dynamics (it moves only under the
    ring vortices), in the co-rotating frame:
    `i*c*sum_j u^(2j)*conj(xi_j) - i*Omega*w`. -/
noncomputable def centerLin (c γ : ℝ) (N : ℕ) (xi : ℕ → ℂ) (w : ℂ) : ℂ :=
  Complex.I * ((c : ℂ) * ∑ j in Finset.range N, unity N (2 * j) * conj (xi j))
    - Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * w

/-- The Floquet block equations of the generic mode pair `{m, 2-m}`: a nonzero
    pair of (transformed) amplitudes `(u, w)` evolving at exponential rate
    `sigma` satisfies the two linear equations of the block
    `[[-i*Omega, -i*kappa], [i*kappa, i*Omega]]` with
    `kappa = c*(B(m) + gamma)`. -/
def thomsonBlockEig (c γ : ℝ) (N m : ℕ) (sigma : ℂ) : Prop :=
  ∃ u w : ℂ, (u ≠ 0 ∨ w ≠ 0) ∧
    -Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * u
      - Complex.I * ((c : ℂ) * (ringCoup N m + (γ : ℂ))) * w = sigma * u ∧
    Complex.I * ((c : ℂ) * (ringCoup N m + (γ : ℂ))) * u
      + Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * w = sigma * w

/-- The Floquet block equations of the special block coupling the uniform
    vertex mode `u`, the conjugated mode-`2` vertex amplitude `v` and the
    center displacement `w`:
    `sigma*u = -i*Omega*u - i*(c*gamma)*v`,
    `sigma*v = i*(c*gamma)*u + i*Omega*v - i*(c*gamma)*w`,
    `sigma*w = i*(c*N)*v - i*Omega*w`. -/
def centerBlockEig (c γ : ℝ) (N : ℕ) (sigma : ℂ) : Prop :=
  ∃ u v w : ℂ, (u ≠ 0 ∨ v ≠ 0 ∨ w ≠ 0) ∧
    -Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * u
      - Complex.I * ((c * γ : ℝ) : ℂ) * v = sigma * u ∧
    Complex.I * ((c * γ : ℝ) : ℂ) * u
      + Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * v
      - Complex.I * ((c * γ : ℝ) : ℂ) * w = sigma * v ∧
    Complex.I * ((c : ℂ) * (N : ℂ)) * v
      - Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * w = sigma * w


/-! ### Section 2: Roots of unity toolkit and the coupling coefficient (reused from `Ring.lean`) -/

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



/-! ### Section 3: The mode action of the linearized ring dynamics (reused from `Ring.lean`) -/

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



/-! ### Section 4: Vertex and center statics -/

/-- The geometric sum over a full period vanishes for every nontrivial residue:
    `sum_(j<N) u^(a*j) = 0` whenever `a % N != 0`. -/
theorem sum_unity_geo {N : ℕ} (hN : 0 < N) {a : ℕ} (ha : a % N ≠ 0) :
    ∑ j in Finset.range N, unity N (a * j) = 0 := by
  have hmod : (a * N) % N = 0 := by
    rw [Nat.mul_mod, Nat.mod_self, mul_zero, Nat.zero_mod]
  have huN : (unity N a) ^ N = 1 := by
    rw [← unity_pow N a N, ← unity_mod hN (a * N), hmod, unity_zero]
  have hua1 : unity N a ≠ 1 := by
    have h1 : 1 ≤ a % N := Nat.one_le_iff_ne_zero.mpr ha
    have h2 : a % N < N := Nat.mod_lt _ hN
    rw [← unity_mod hN a]
    exact unity_ne_one hN h1 h2
  have hne0 : 1 - unity N a ≠ 0 := sub_ne_zero.mpr fun h => hua1 h.symm
  have hzero := factor_geom (unity N a) N
  rw [← Finset.sum_congr rfl (fun j _ => unity_pow N a j), huN, sub_self] at hzero
  exact (mul_eq_zero.mp hzero).resolve_left hne0

/-- The full geometric sum of the roots of unity vanishes: `sum_(j<N) u^j = 0`
    for `N >= 2`. -/
theorem sum_unity_zero {N : ℕ} (hN : 2 ≤ N) : ∑ j in Finset.range N, unity N j = 0 := by
  have h1 : (1 : ℕ) % N ≠ 0 := by
    rw [Nat.mod_eq_of_lt (by omega)]
    omega
  have h := sum_unity_geo (by omega) h1
  have heq : (fun j : ℕ => unity N (1 * j)) = (fun j : ℕ => unity N j) :=
    funext (fun j => congrArg (unity N) (Nat.one_mul j))
  rw [heq] at h
  exact h

/-- The central vortex is in equilibrium: the ring of `N >= 2` vortices induces
    zero velocity at the center. -/
theorem centerVel_zero {N : ℕ} (hN : 2 ≤ N) (c γ : ℝ) : centerVel c γ N = 0 := by
  have hterm : ∀ j ∈ Finset.range N, ((conj (-unity N j)) : ℂ)⁻¹ = -unity N j := by
    intro j _
    rw [map_neg (starRingEnd ℂ), unity_conj_inv, inv_neg, inv_inv]
  have hsum : ∑ j in Finset.range N, ((conj (-unity N j)) : ℂ)⁻¹
      = -∑ j in Finset.range N, unity N j := by
    rw [Finset.sum_congr rfl hterm, ← Finset.sum_neg_distrib]
  unfold centerVel
  rw [hsum, sum_unity_zero hN, neg_zero, mul_zero, mul_zero]

/-- The equilibrium rotation: `vertexVel c gamma N k = i*Omega*u^k` with
    `Omega = c*((N-1)/2 + gamma)`, i.e. the configuration rotates rigidly. -/
theorem vertexVel_eq {N : ℕ} (hN : 0 < N) (c γ : ℝ) (k : ℕ) (hk : k < N) :
    vertexVel c γ N k = Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * unity N k := by
  have huconjk : ((conj (unity N k)) : ℂ)⁻¹ = unity N k := by
    rw [unity_conj_inv, inv_inv]
  have hterm : ∀ j ∈ (Finset.range N).erase k,
      ((conj (unity N k - unity N j)) : ℂ)⁻¹
        = unity N k * (unity N ((j + N - k) % N) / (unity N ((j + N - k) % N) - 1)) := by
    intro j hj
    obtain ⟨-, hjN⟩ := Finset.mem_erase.mp hj
    have hjlt : (j : ℕ) < N := Finset.mem_range.mp hjN
    have hukd : ((j + N - k) % N + k) % N = j := mod_shift_left hk hjlt
    have hje : j % N = ((j + N - k) % N + k) % N := by
      rw [Nat.mod_eq_of_lt hjlt, hukd]
    have huj : unity N j = unity N k * unity N ((j + N - k) % N) := by
      have h1 : unity N j = unity N ((j + N - k) % N + k) :=
        unity_congr hN hje
      rw [h1, unity_mul, Nat.add_comm k ((j + N - k) % N)]
    have hdne : unity N ((j + N - k) % N) ≠ 0 := Complex.exp_ne_zero _
    have hkey2 : (1 - (unity N ((j + N - k) % N))⁻¹)⁻¹
        = unity N ((j + N - k) % N) / (unity N ((j + N - k) % N) - 1) := by
      rw [show 1 - (unity N ((j + N - k) % N))⁻¹
            = (unity N ((j + N - k) % N) - 1) / unity N ((j + N - k) % N) from by
            rw [sub_div, div_self hdne, one_div], inv_div]
    have hconje : conj (unity N k - unity N j)
        = (unity N k)⁻¹ * (1 - (unity N ((j + N - k) % N))⁻¹) := by
      rw [map_sub (starRingEnd ℂ), unity_conj_inv N k, unity_conj_inv N j, huj, mul_inv]
      ring
    rw [hconje, mul_inv, inv_inv, hkey2]
  have hringsum : ∑ j in (Finset.range N).erase k, ((conj (unity N k - unity N j)) : ℂ)⁻¹
      = unity N k * ∑ d in Finset.Icc 1 (N - 1), unity N d / (unity N d - 1) := by
    rw [Finset.sum_congr rfl hterm, ← Finset.mul_sum]
    refine congrArg (fun s : ℂ => unity N k * s)
      (Finset.sum_nbij (s := (Finset.range N).erase k) (t := Finset.Icc 1 (N - 1))
        (f := fun j : ℕ => unity N ((j + N - k) % N) / (unity N ((j + N - k) % N) - 1))
        (g := fun x : ℕ => unity N x / (unity N x - 1))
        (fun j : ℕ => (j + N - k) % N) (fun j hj => ?_) (fun j hj j' hj' h => ?_)
        (fun x hx => ?_) fun j _ => rfl)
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
  have hden : ∀ d ∈ Finset.Icc 1 (N - 1), unity N d - 1 ≠ 0 := fun d hd => by
    have hd' := Finset.mem_Icc.mp hd
    exact sub_ne_zero.mpr fun h => unity_ne_one hN hd'.1 (by omega) h
  have hcard : (Finset.Icc 1 (N - 1)).card = N - 1 := by
    have hset : Finset.Icc 1 (N - 1) = (Finset.range N).erase 0 := by
      ext d
      simp only [Finset.mem_Icc, Finset.mem_erase, Finset.mem_range]
      omega
    rw [hset, Finset.card_erase_of_mem (Finset.mem_range.mpr hN), Finset.card_range]
  have hshift : ∑ d in Finset.Icc 1 (N - 1), unity N d / (unity N d - 1)
      = ((N - 1 : ℕ) : ℂ) / 2 := by
    have hterm2 : ∀ d ∈ Finset.Icc 1 (N - 1),
        unity N d / (unity N d - 1) = 1 - 1 / (1 - unity N d) := by
      intro d hd
      have hne := hden d hd
      have hsp : unity N d / (unity N d - 1) = 1 + 1 / (unity N d - 1) := by
        rw [div_eq_iff hne, add_mul, one_mul, one_div, inv_mul_cancel hne]
        ring
      rw [hsp, show 1 / (unity N d - 1) = -(1 / (1 - unity N d)) from by
        rw [show unity N d - 1 = -(1 - unity N d) from by ring, one_div, one_div, inv_neg]]
      ring
    have hsum1 : ∑ _d in Finset.Icc 1 (N - 1), (1 : ℂ) = ((N - 1 : ℕ) : ℂ) := by
      rw [Finset.sum_const, hcard]
      simp
    rw [Finset.sum_congr rfl hterm2, Finset.sum_sub_distrib, hsum1, sum_inv_one hN]
    ring
  have hcg : ((c * γ : ℝ) : ℂ) = (c : ℂ) * (γ : ℂ) := Complex.ofReal_mul c γ
  have hOm : (thomsonOmega c γ N : ℝ) = c * (((N - 1 : ℕ) : ℝ) / 2) + c * γ := by
    unfold thomsonOmega
    ring
  unfold vertexVel
  rw [hringsum, huconjk, hshift, hcg, hOm]
  push_cast
  ring

/-! ### Section 5: The mode action of the linearized dynamics -/

/-- The linearized vertex dynamics splits into the ring part `ringLin` plus the
    two central-vortex couplings. -/
theorem thomsonLin_split (c γ : ℝ) (N : ℕ) (xi : ℕ → ℂ) (w : ℂ) (k : ℕ) :
    thomsonLin c γ N xi w k
      = ringLin c N xi k - Complex.I * ((c * γ : ℝ) : ℂ) * xi k
        - Complex.I * ((c * γ : ℝ) : ℂ) * unity N (2 * k) * conj (xi k)
        + Complex.I * ((c * γ : ℝ) : ℂ) * unity N (2 * k) * conj w := by
  have hOm : (thomsonOmega c γ N : ℝ) = ringOmega c N + c * γ := by
    unfold thomsonOmega ringOmega
    ring
  unfold thomsonLin ringLin
  rw [hOm]
  push_cast
  ring

/-- The mode action: the linearized vertex dynamics maps the Fourier mode `m`
    (`1 <= m <= N-1`) to the rotated mode `-i*Omega*E_m(v)`, the coupled mode
    `-i*c*(B(m)+gamma)*conj(v*u^(m*k)/u^(2*k))` (mode `2-m` with strength
    `c*(B(m)+gamma)`) and the mode-`2` forcing `i*c*gamma*u^(2k)*conj(w)` from
    the center displacement. -/
theorem thomsonLin_mode {N : ℕ} (hN : 0 < N) (c γ : ℝ) {m : ℕ} (hm : 1 ≤ m)
    (hmN : m ≤ N - 1) (v w : ℂ) (k : ℕ) (hk : k < N) :
    thomsonLin c γ N (fun j => v * unity N (m * j)) w k
      = -Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * (v * unity N (m * k))
        - Complex.I * ((c : ℂ) * (ringCoup N m + (γ : ℂ)))
          * conj (v * unity N (m * k) / unity N (2 * k))
        + Complex.I * ((c * γ : ℝ) : ℂ) * unity N (2 * k) * conj w := by
  have hkey : unity N (2 * k) * conj (v * unity N (m * k))
      = conj (v * unity N (m * k) / unity N (2 * k)) := by
    have h1 : conj (v * unity N (m * k) / unity N (2 * k))
        = conj (v * unity N (m * k)) * conj ((unity N (2 * k))⁻¹) := by
      rw [div_eq_mul_inv, map_mul]
    rw [h1, map_inv₀ conj (unity N (2 * k)), unity_conj_inv N (2 * k), inv_inv]
    ring
  have hOm2 : ((thomsonOmega c γ N : ℝ) : ℂ)
      = ((ringOmega c N : ℝ) : ℂ) + ((c * γ : ℝ) : ℂ) := by
    unfold thomsonOmega ringOmega
    push_cast
    ring
  have hKc : ((c : ℂ) * (ringCoup N m + (γ : ℂ)))
      = (c : ℂ) * ringCoup N m + ((c * γ : ℝ) : ℂ) := by
    push_cast
    ring
  rw [thomsonLin_split, ringLin_mode hN c hm hmN v k hk,
    mul_assoc (Complex.I * ((c * γ : ℝ) : ℂ)) (unity N (2 * k))
      (conj (v * unity N (m * k))), hkey, hOm2, hKc]
  ring

/-- The center responds to the mode-`2` vertex perturbation with the full
    amplitude: `centerLin (E_2(v)) w = i*(c*N)*conj(v) - i*Omega*w`. -/
theorem centerLin_mode_two (c γ : ℝ) (N : ℕ) (v w : ℂ) :
    centerLin c γ N (fun j => v * unity N (2 * j)) w
      = Complex.I * ((c : ℂ) * (N : ℂ)) * conj v
        - Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * w := by
  have hterm : ∀ j ∈ Finset.range N, unity N (2 * j) * conj (v * unity N (2 * j)) = conj v := by
    intro j _
    rw [map_mul, ← mul_assoc, mul_comm (unity N (2 * j)) (conj v), mul_assoc,
      Complex.mul_conj, normSq_unity, Complex.ofReal_one, mul_one]
  unfold centerLin
  rw [Finset.sum_congr rfl hterm, Finset.sum_const, Finset.card_range]
  have hsmul : (N : ℕ) • (conj v : ℂ) = ((N : ℕ) : ℂ) * conj v := by simp
  rw [hsmul]
  ring

/-- For `m != 2` (with `1 <= m <= N-1`) the center does not respond to the
    vertex mode `m`: only the co-rotating drift `-i*Omega*w` remains. -/
theorem centerLin_mode_ne_two {N : ℕ} (c γ : ℝ) {m : ℕ} (hm : 1 ≤ m) (hmN : m ≤ N - 1)
    (h2 : m ≠ 2) (v w : ℂ) :
    centerLin c γ N (fun j => v * unity N (m * j)) w
      = -Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * w := by
  have hN0 : 0 < N := by omega
  have hmodne : (N + 2 - m) % N ≠ 0 := by
    rcases Nat.lt_or_ge m 2 with h2m | h2m
    · have hm1 : m = 1 := by omega
      subst hm1
      rw [show (N + 2 - 1) % N = 1 from by
        rw [show N + 2 - 1 = 1 + N * 1 from by rw [Nat.mul_one]; omega,
          Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt (by omega)]]
      omega
    · rw [Nat.mod_eq_of_lt (by omega)]
      omega
  have hcore : ∀ j : ℕ, j < N → unity N (2 * j) * conj (unity N (m * j))
      = unity N ((N + 2 - m) * j) := by
    intro j hjN
    have key1 : (2 * j + (N - j) * m) % N = ((N + 2 - m) * j) % N := by
      have hA : ((2 * j + (N - j) * m : ℕ) : ℤ)
          = 2 * (j : ℤ) + ((N : ℤ) - (j : ℤ)) * (m : ℤ) := by
        push_cast [Nat.cast_sub (show (j : ℕ) ≤ N from Nat.le_of_lt hjN)]
        ring
      have hB : (((N + 2 - m) * j : ℕ) : ℤ)
          = ((N : ℤ) + 2 - (m : ℤ)) * (j : ℤ) := by
        push_cast [Nat.cast_sub (show (m : ℕ) ≤ N + 2 from by omega)]
        ring
      have hz : ((2 * j + (N - j) * m : ℕ) : ℤ) % ((N : ℕ) : ℤ)
          = (((N + 2 - m) * j : ℕ) : ℤ) % ((N : ℕ) : ℤ) := by
        rw [hA, hB]
        have hdiff : 2 * (j : ℤ) + ((N : ℤ) - (j : ℤ)) * (m : ℤ)
            = ((N : ℤ) + 2 - (m : ℤ)) * (j : ℤ)
              + (N : ℤ) * ((m : ℤ) - (j : ℤ)) := by ring
        rw [hdiff, Int.add_mul_emod_self_left]
      rw [← Int.coe_nat_mod, ← Int.coe_nat_mod] at hz
      exact_mod_cast hz
    have hstep : conj (unity N (m * j)) = unity N ((N - j) * m) := by
      rw [show unity N (m * j) = unity N (j * m) from by rw [Nat.mul_comm m j],
        unity_pow N j m, map_pow, unity_conj_inv N j, ← unity_inv hN0 hjN,
        ← unity_pow N (N - j) m]
    rw [hstep, unity_mul N (2 * j) ((N - j) * m), unity_congr hN0 key1]
  have hterm : ∀ j ∈ Finset.range N, unity N (2 * j) * conj (v * unity N (m * j))
      = conj v * unity N ((N + 2 - m) * j) := by
    intro j hj
    have hjN := Finset.mem_range.mp hj
    rw [map_mul, ← mul_assoc, mul_comm (unity N (2 * j)) (conj v), mul_assoc, hcore j hjN]
  unfold centerLin
  rw [Finset.sum_congr rfl hterm, ← Finset.mul_sum, sum_unity_geo hN0 hmodne, mul_zero,
    mul_zero, mul_zero, zero_sub]
  ring

/-! ### Section 6: The special response and the block spectra -/

/-- The special block response: for the perturbation `xi_j = u + conj(v)*u^(2j)`
    the vertex dynamics at `k` is
    `(-i*Omega*u - i*(c*gamma)*v) + conj(i*(c*gamma)*u + i*Omega*v - i*(c*gamma)*w)*u^(2k)`
    and the center responds with `i*(c*N)*v - i*Omega*w`. -/
theorem special_block_of_lin (hN : 3 ≤ N) (c γ : ℝ) (u v w : ℂ) (k : ℕ) (hk : k < N) :
    thomsonLin c γ N (fun j => u + conj v * unity N (2 * j)) w k
      = (-Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * u
          - Complex.I * ((c * γ : ℝ) : ℂ) * v)
        + conj (Complex.I * ((c * γ : ℝ) : ℂ) * u
            + Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * v
          - Complex.I * ((c * γ : ℝ) : ℂ) * w) * unity N (2 * k)
      ∧ centerLin c γ N (fun j => u + conj v * unity N (2 * j)) w
        = Complex.I * ((c : ℂ) * (N : ℂ)) * v
          - Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * w := by
  have hN0 : 0 < N := by omega
  have hUg : ∀ j : ℕ, unity N (2 * j) * conj (unity N (2 * j)) = 1 := by
    intro j
    rw [Complex.mul_conj, normSq_unity, Complex.ofReal_one]
  have hcj2 : conj (conj v) = v := by simp
  have hU2 : Complex.I * ((c * γ : ℝ) : ℂ) * unity N (2 * k)
      * (conj u + v * conj (unity N (2 * k)))
      = Complex.I * ((c * γ : ℝ) : ℂ) * (conj u * unity N (2 * k) + v) := by
    rw [mul_assoc (Complex.I * ((c * γ : ℝ) : ℂ)) (unity N (2 * k))
        (conj u + v * conj (unity N (2 * k))), mul_add,
      mul_left_comm (unity N (2 * k)) v (conj (unity N (2 * k))), hUg k, mul_one]
    ring
  have hRHS : conj (Complex.I * ((c * γ : ℝ) : ℂ) * u
        + Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * v
      - Complex.I * ((c * γ : ℝ) : ℂ) * w)
      = -Complex.I * ((c * γ : ℝ) : ℂ) * conj u
        - Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ) * conj v
        + Complex.I * ((c * γ : ℝ) : ℂ) * conj w := by
    simp [map_add, map_sub, map_mul, Complex.conj_I, Complex.conj_ofReal]
    ring
  have hpair : ∀ j ∈ (Finset.range N).erase k,
      (unity N k - unity N j) ^ 2 / ((Complex.normSq (unity N k - unity N j)) ^ 2 : ℂ)
        * conj ((u + conj v * unity N (2 * k)) - (u + conj v * unity N (2 * j)))
      = conj (conj v * ((unity N (2 * k) - unity N (2 * j))
          / (unity N k - unity N j) ^ 2)) := by
    intro j hj
    obtain ⟨hne, hjN⟩ := Finset.mem_erase.mp hj
    have hjlt : (j : ℕ) < N := Finset.mem_range.mp hjN
    rw [show (u + conj v * unity N (2 * k)) - (u + conj v * unity N (2 * j))
        = conj v * unity N (2 * k) - conj v * unity N (2 * j) from by ring,
      lin_term hN0 hk hjlt hne (conj v), ← mul_sub, mul_div_assoc]
  have hd2 : (2 : ℕ) % N ≠ 0 := by
    rw [Nat.mod_eq_of_lt (by omega)]
    omega
  have hsum0 : ∑ j in (Finset.range N).erase k,
      (unity N k - unity N j) ^ 2 / ((Complex.normSq (unity N k - unity N j)) ^ 2 : ℂ)
        * conj ((u + conj v * unity N (2 * k)) - (u + conj v * unity N (2 * j))) = 0 := by
    rw [Finset.sum_congr rfl hpair, ← map_sum (starRingEnd ℂ), ← Finset.mul_sum,
      ratio_sum hN0 k hk (by omega) (by omega), ringCoup_two hN, mul_zero, mul_zero,
      map_zero]
  have hterm2 : ∀ j ∈ Finset.range N, unity N (2 * j) * conj (u + conj v * unity N (2 * j))
      = unity N (2 * j) * conj u + v := by
    intro j _
    rw [map_add, map_mul, hcj2, mul_add, ← mul_assoc, mul_comm (unity N (2 * j)) v,
      mul_assoc, hUg j, mul_one]

  have hconj_xi : conj (u + conj v * unity N (2 * k))
      = conj u + v * conj (unity N (2 * k)) := by
    rw [map_add, map_mul, hcj2]
  constructor
  · unfold thomsonLin
    rw [hsum0, hconj_xi, hU2, hRHS]
    ring
  · unfold centerLin
    rw [Finset.sum_congr rfl hterm2]
    have hsum1 : ∑ j in Finset.range N, (unity N (2 * j) * conj u + v)
        = (N : ℕ) • v := by
      have h0 : ∑ j in Finset.range N, (unity N (2 * j) * conj u)
          = conj u * ∑ j in Finset.range N, unity N (2 * j) := by
        rw [← Finset.sum_mul, sum_unity_geo hN0 hd2, zero_mul, mul_zero]
      rw [Finset.sum_add_distrib, h0, sum_unity_geo hN0 hd2, mul_zero, zero_add,
        Finset.sum_const, Finset.card_range]
    have hsmul : (N : ℕ) • (v : ℂ) = ((N : ℕ) : ℂ) * v := by simp
    rw [hsum1, hsmul]
    ring

/-- The spectrum of the abstract `2x2` block `[[-i*Om, -i*kappa], [i*kappa, i*Om]]`:
    the spectral values are exactly the solutions of `sigma^2 + Om^2 = kappa^2`. -/
theorem abstractBlock_eig_iff (Om κ σ : ℂ) :
    (∃ u w : ℂ, (u ≠ 0 ∨ w ≠ 0) ∧
      -Complex.I * Om * u - Complex.I * κ * w = σ * u ∧
      Complex.I * κ * u + Complex.I * Om * w = σ * w)
      ↔ σ ^ 2 + Om ^ 2 = κ ^ 2 := by
  have hI1 : (Complex.I * Om) ^ 2 = -(Om ^ 2) := by
    rw [mul_pow, Complex.I_sq]
    ring
  constructor
  · intro h
    obtain ⟨u, w, hne, e1, e2⟩ := h
    have f1 : (σ + Complex.I * Om) * u = -Complex.I * κ * w := by
      rw [add_mul, ← e1]
      ring
    have f2 : (σ - Complex.I * Om) * w = Complex.I * κ * u := by
      rw [sub_mul, ← e2]
      ring
    have hL : ((σ + Complex.I * Om) * u) * ((σ - Complex.I * Om) * w)
        = (σ ^ 2 + Om ^ 2) * (u * w) := by
      have h1 : ((σ + Complex.I * Om) * u) * ((σ - Complex.I * Om) * w)
          = ((σ + Complex.I * Om) * (σ - Complex.I * Om)) * (u * w) := by ring
      have h3 : (σ + Complex.I * Om) * (σ - Complex.I * Om) = σ ^ 2 + Om ^ 2 := by
        rw [add_mul, mul_sub σ σ (Complex.I * Om),
          mul_sub (Complex.I * Om) σ (Complex.I * Om),
          mul_comm σ (Complex.I * Om), ← sq (Complex.I * Om), hI1]
        ring
      rw [h1, h3]
    have hR : ((σ + Complex.I * Om) * u) * ((σ - Complex.I * Om) * w)
        = κ ^ 2 * (u * w) := by
      have h2 : ((-Complex.I * κ) * w) * (Complex.I * κ * u)
          = ((-Complex.I * κ) * (Complex.I * κ)) * (u * w) := by ring
      have h4 : (-Complex.I * κ) * (Complex.I * κ) = κ ^ 2 := by
        rw [neg_mul, neg_mul, ← sq, mul_pow, Complex.I_sq]
        ring
      rw [f1, f2, h2, h4]
    rcases hne with hneu | hnew
    · by_cases hw0 : w = 0
      · have hz1 : (σ + Complex.I * Om) * u = 0 := by rw [f1, hw0, mul_zero]
        have hκ0 : κ = 0 := by
          have h2 : Complex.I * κ * u = 0 := by rw [← f2, hw0, mul_zero]
          rcases mul_eq_zero.mp h2 with h | hu
          · rcases mul_eq_zero.mp h with h' | h''
            · exact absurd h' Complex.I_ne_zero
            · exact h''
          · exact absurd hu hneu
        have hσ' : σ = -(Complex.I * Om) := by
          rcases mul_eq_zero.mp hz1 with h | hu
          · exact eq_neg_iff_add_eq_zero.mpr h
          · exact absurd hu hneu
        have hκz : κ ^ 2 = 0 := by
          rw [hκ0, zero_pow (by norm_num : (2 : ℕ) ≠ 0)]
        rw [hσ', neg_sq, hI1, hκz]
        ring
      · exact mul_right_cancel₀ (mul_ne_zero hneu hw0) (hL.symm.trans hR)
    · by_cases hu0 : u = 0
      · subst hu0
        have hσeq : σ - Complex.I * Om = 0 := by
          have h1 : (σ - Complex.I * Om) * w = 0 := by rw [f2, mul_zero]
          rcases mul_eq_zero.mp h1 with h | hw
          · exact h
          · exact absurd hw hnew
        have hσ : σ = Complex.I * Om := sub_eq_zero.mp hσeq
        have f1' : -Complex.I * κ * w = 0 := by rw [← f1, hσ, mul_zero]
        have hκz : κ = 0 := by
          rcases mul_eq_zero.mp f1' with h | hw
          · rcases mul_eq_zero.mp h with h2 | h3
            · exact absurd (neg_eq_zero.mp h2) Complex.I_ne_zero
            · exact h3
          · exact absurd hw hnew
        rw [hσ, hI1, hκz, zero_pow (by norm_num : (2 : ℕ) ≠ 0)]
        ring
      · exact mul_right_cancel₀ (mul_ne_zero hu0 hnew) (hL.symm.trans hR)
  · intro h
    by_cases hσ : σ = -(Complex.I * Om)
    · have hκz : κ = 0 := by
        have h1 : κ ^ 2 = 0 := by
          rw [← h, hσ, neg_sq, hI1]
          ring
        exact pow_eq_zero_iff (by norm_num : (2 : ℕ) ≠ 0) |>.mp h1
      refine ⟨1, 0, Or.inl one_ne_zero, ?_, ?_⟩
      · rw [hσ, hκz]; ring
      · rw [hσ, hκz]; ring
    · have hne' : σ + Complex.I * Om ≠ 0 := fun hh =>
        hσ (eq_neg_iff_add_eq_zero.mpr hh)
      refine ⟨-Complex.I * κ, σ + Complex.I * Om, Or.inr hne', ?_, ?_⟩
      · ring
      · linear_combination (Om ^ 2 - κ ^ 2) * Complex.I_sq - h

/-- The spectral values of the Thomson generic block of the mode pair
    `{m, 2-m}` are exactly the solutions of
    `sigma^2 + Omega^2 = (c*(B(m)+gamma))^2`. -/
theorem thomsonBlock_eig_iff (c γ : ℝ) (N m : ℕ) (σ : ℂ) :
    thomsonBlockEig c γ N m σ
      ↔ σ ^ 2 + ((thomsonOmega c γ N : ℝ) : ℂ) ^ 2
        = ((c : ℂ) * (ringCoup N m + (γ : ℂ))) ^ 2 := by
  unfold thomsonBlockEig
  exact abstractBlock_eig_iff _ _ _

/-- Packaged dispersion relation: the generic block of `{m, 2-m}` has spectral
    values `sigma` satisfying
    `sigma^2 + Omega^2 = (c*((N-m)*(2-m)/2 + gamma))^2`. -/
theorem thomsonBlock_eig_iff' {N : ℕ} (hN : 2 ≤ N) (c γ : ℝ) {m : ℕ} (hm : 1 ≤ m)
    (hmN : m ≤ N - 1) (σ : ℂ) :
    thomsonBlockEig c γ N m σ
      ↔ σ ^ 2 + ((thomsonOmega c γ N : ℝ) : ℂ) ^ 2
        = ((c : ℂ) * ((((N - m : ℝ) * (2 - m : ℝ) / 2 : ℝ) : ℂ) + (γ : ℂ))) ^ 2 := by
  rw [thomsonBlock_eig_iff, ringCoup_eq (by omega) hm hmN]

/-- The spectrum of the special block: `sigma = -i*Omega` (the translation
    root) or `sigma^2 + Omega^2 = (c*gamma)*(c*gamma + c*N)`. -/
theorem centerBlock_eig_iff (c γ : ℝ) (N : ℕ) (σ : ℂ) :
    centerBlockEig c γ N σ
      ↔ σ = -Complex.I * ((thomsonOmega c γ N : ℝ) : ℂ)
        ∨ σ ^ 2 + ((thomsonOmega c γ N : ℝ) : ℂ) ^ 2
          = ((c * γ : ℝ) : ℂ) * (((c * γ : ℝ) : ℂ) + ((c * (N : ℝ) : ℝ) : ℂ)) := by
  unfold centerBlockEig
  set O : ℂ := ((thomsonOmega c γ N : ℝ) : ℂ)
  set g : ℂ := ((c * γ : ℝ) : ℂ)
  have hNc : ((c * (N : ℝ) : ℝ) : ℂ) = (c : ℂ) * (N : ℂ) := by
    rw [Complex.ofReal_mul]
    norm_cast
  rw [hNc]
  set n' : ℂ := (c : ℂ) * (N : ℂ)
  have hI1 : (Complex.I * O) ^ 2 = -(O ^ 2) := by
    rw [mul_pow, Complex.I_sq]
    ring
  constructor
  · intro h
    obtain ⟨u, v, w, hne, e1, e2, e3⟩ := h
    have f1 : (σ + Complex.I * O) * u = -Complex.I * g * v := by
      rw [add_mul, ← e1]
      ring
    have f2 : (σ - Complex.I * O) * v = Complex.I * g * (u - w) := by
      rw [sub_mul, ← e2]
      ring
    have f3 : (σ + Complex.I * O) * w = Complex.I * n' * v := by
      rw [add_mul, ← e3]
      ring
    rcases eq_or_ne v 0 with hv0 | hv0
    · subst hv0
      rcases hne with h1 | h2 | h3
      · have hz : σ + Complex.I * O = 0 := by
          have hz1 : (σ + Complex.I * O) * u = 0 := by rw [f1, mul_zero]
          rcases mul_eq_zero.mp hz1 with h | hu
          · exact h
          · exact absurd hu h1
        exact Or.inl (by rw [eq_neg_iff_add_eq_zero.mpr hz]; ring)
      · simp at h2
      · have hz : σ + Complex.I * O = 0 := by
          have hz1 : (σ + Complex.I * O) * w = 0 := by rw [f3, mul_zero]
          rcases mul_eq_zero.mp hz1 with h | hw
          · exact h
          · exact absurd hw h3
        exact Or.inl (by rw [eq_neg_iff_add_eq_zero.mpr hz]; ring)
    · by_cases huw : u = w
      · subst huw
        have hσ : σ = Complex.I * O := by
          have hz : (σ - Complex.I * O) * v = 0 := by rw [f2, sub_self, mul_zero]
          rcases mul_eq_zero.mp hz with h | hv
          · exact sub_eq_zero.mp h
          · exact absurd hv hv0
        have h4 : -Complex.I * g * v = Complex.I * n' * v := by
          have h4a : (2 * Complex.I * O) * u = -Complex.I * g * v := by
            rw [← f1, hσ]
            ring
          have h4b : (2 * Complex.I * O) * u = Complex.I * n' * v := by
            rw [← f3, hσ]
            ring
          exact h4a.symm.trans h4b
        have hgn : g + n' = 0 := by
          have h5 : (-Complex.I * g - Complex.I * n') * v = 0 := by
            linear_combination h4
          rcases mul_eq_zero.mp h5 with h | hv
          · have h6 : Complex.I * (g + n') = 0 := by
              linear_combination (norm := ring_nf) -h
            rcases mul_eq_zero.mp h6 with h' | h''
            · exact absurd h' Complex.I_ne_zero
            · exact h''
          · exact absurd hv hv0
        exact Or.inr (by rw [hgn, mul_zero, hσ, hI1]; ring)
      · have hA : (σ + Complex.I * O) * (u - w) = -Complex.I * (g + n') * v := by
          linear_combination f1 - f3
        have hC : (σ ^ 2 + O ^ 2) * ((u - w) * v) = (g * (g + n')) * ((u - w) * v) := by
          have hL : ((σ + Complex.I * O) * (u - w)) * ((σ - Complex.I * O) * v)
              = (σ ^ 2 + O ^ 2) * ((u - w) * v) := by
            have h1 : ((σ + Complex.I * O) * (u - w)) * ((σ - Complex.I * O) * v)
                = ((σ + Complex.I * O) * (σ - Complex.I * O)) * ((u - w) * v) := by ring
            have h3 : (σ + Complex.I * O) * (σ - Complex.I * O) = σ ^ 2 + O ^ 2 := by
              rw [add_mul, mul_sub σ σ (Complex.I * O),
                mul_sub (Complex.I * O) σ (Complex.I * O),
                mul_comm σ (Complex.I * O), ← sq (Complex.I * O), hI1]
              ring
            rw [h1, h3]
          have hR : ((σ + Complex.I * O) * (u - w)) * ((σ - Complex.I * O) * v)
              = (g * (g + n')) * ((u - w) * v) := by
            rw [hA, f2]
            linear_combination (-(g * (g + n') * (v * (u - w)))) * Complex.I_sq
          rw [← hL, ← hR]
        have hvw : (u - w) * v ≠ 0 :=
          mul_ne_zero (sub_ne_zero.mpr huw) hv0
        exact Or.inr (mul_right_cancel₀ hvw hC)
  · intro h
    rcases h with hσ | hq
    · refine ⟨1, 0, 1, Or.inl one_ne_zero, ?_, ?_, ?_⟩
      · rw [hσ]; ring
      · rw [hσ]; ring
      · rw [hσ]; ring
    · by_cases hσ0 : σ = -Complex.I * O
      · refine ⟨1, 0, 1, Or.inl one_ne_zero, ?_, ?_, ?_⟩
        · rw [hσ0]; ring
        · rw [hσ0]; ring
        · rw [hσ0]; ring
      · have hv0 : σ + Complex.I * O ≠ 0 := by
          intro hh
          apply hσ0
          rw [eq_neg_iff_add_eq_zero.mpr hh]
          ring
        refine ⟨-Complex.I * g, σ + Complex.I * O, Complex.I * n',
          Or.inr (Or.inl hv0), ?_, ?_, ?_⟩
        · ring
        · linear_combination -hq + (O ^ 2 - g * (g + n')) * Complex.I_sq
        · ring

end TrivortexN.Thomson
