/-
   SPDX-FileCopyrightText: 2026 Isaev Iskhak Khamzatovich
   SPDX-License-Identifier: LicenseRef-Proprietary-Wild8Highlander-1.0
   -/

import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.Data.Complex.BigOperators
import Mathlib.MeasureTheory.Integral.IntervalIntegral
import Mathlib.MeasureTheory.Integral.FundThmCalculus
import Mathlib.Tactic

/-!
# TRIVORTEX-N, file 10: spectral statistics — spacing ratios, the Poisson benchmark,
picket-fence rigidity and the Harper/Hofstadter flux-1/2 spectrum

Statement (classical, with the physical meaning): for a quantum system whose energy levels
form a finite increasing sequence, the statistical signatures of the spectrum separate
integrable dynamics from quantum chaos. Three benchmarks are classical:

* the spacing-ratio statistic `r_i = min(g_i, g_(i+1))/max(g_i, g_(i+1))` of consecutive
  gaps `g_i = E_(i+1) - E_i` (Oganesyan-Huse): its ensemble mean is `2*ln 2 - 1 ≈ 0.3863`
  for the Poisson ensemble of uncorrelated (integrable) spectra, and it is level-density
  independent, which is why ratios rather than gaps are used in finite numerics;
* the two-level form factor `K(tau) = |sum_(j<N) exp(i*tau*Delta*j)|^2/N` of the
  picket-fence spectrum (equally spaced levels, the maximally rigid spectrum): for fixed
  `tau*Delta` with `2 - 2*cos(tau*Delta) != 0` the rigidity bound
  `K(tau) ≤ 4/(N*(2 - 2*cos(tau*Delta)))` decays to `0` as `N → ∞`, contrasting the flat
  form factor `K ≡ 1` of the Poisson ensemble where levels are uncorrelated;
* the Harper/Hofstadter tight-binding model at magnetic flux `1/2` per plaquette: the
  `2x2` Bloch matrix `H(kx, ky)` has trace `0` and characteristic polynomial
  `mu^2 - 4*λ^2*cos^2 kx - 4*cos^2 (ky/2)`, so the band edges are
  `±sqrt(4*λ^2*cos^2 kx + 4*cos^2 (ky/2))` and the band gap is
  `2*sqrt(4*λ^2*cos^2 kx + 4*cos^2 (ky/2))`.

Main results:
* `ratioPair` and its calculus: range `0 ≤ r ≤ 1` (`ratioPair_mem_Icc`), symmetry
  (`ratioPair_symm`), self-value (`ratioPair_self`) and scale invariance
  (`ratioPair_mul_neutral`);
* `meanRatio`, the average spacing ratio of a positive gap vector, its a-priori bounds
  (`meanRatio_mem_Icc`) and its picket-fence value `1` (`meanRatio_const`,
  `meanRatio_gapVec_const`);
* the Poisson density `p(r) = 2/(1+r)^2` is a probability density on `[0, 1]`
  (`poissonDensity_norm`) and its mean spacing ratio is the exact benchmark
  `2*ln 2 - 1` (`meanRatio_poisson`), both proved by the fundamental theorem of calculus
  on the explicit antiderivatives `-2/(1+r)` and `2*ln(1+r) + 2/(1+r)`;
* the picket-fence form factor and its rigidity bound `picketFormFactor_bound`, from the
  closed form of the geometric sum;
* the Harper flux-1/2 trace `harperTwo_trace`, characteristic polynomial `harperTwo_det`
  and the two exact eigenvalue annihilations `harperTwo_det_roots`, with the band gap
  `harperTwo_gap`.

Everything here is self-contained: only Mathlib is imported, nothing from the root module
`Trivortex.lean` and nothing from the sibling files of `TrivortexN`.

Road map. Section 1 fixes the spacing-ratio statistics (`ratioPair`, `gap`, `gapVec`,
`meanRatio`) and proves their basic calculus, including the picket-fence value `1`.
Section 2 proves the Poisson-ensemble benchmark `<r> = 2*ln 2 - 1` by interval
integration of `r*p(r)` against the normalized density `p(r) = 2/(1+r)^2`. Section 3
develops the phase factor `exp(i*θ)`, the geometric-sum closed form and the picket-fence
form-factor rigidity bound. Section 4 works out the Harper/Hofstadter `q = 2` spectrum
at flux `1/2` (trace, characteristic polynomial, eigenvalues, gap). Section 5 records
the axiom footprint.
-/

open BigOperators

namespace TrivortexN.Spectra

/-! ### Section 1: spacing-ratio statistics -/

/-- The spacing ratio of two consecutive positive gaps `a`, `b`: the smaller gap divided
    by the larger one, so the value lies in `[0, 1]` and is symmetric in `a`, `b`. -/
noncomputable def ratioPair (a b : ℝ) (_ha : 0 < a) (_hb : 0 < b) : ℝ :=
  min a b / max a b

/-- The spacing ratio is nonnegative and at most `1`. -/
theorem ratioPair_mem_Icc (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
    0 ≤ ratioPair a b ha hb ∧ ratioPair a b ha hb ≤ 1 := by
  unfold ratioPair
  rcases le_or_lt a b with h | h
  · rw [min_eq_left h, max_eq_right h]
    exact ⟨div_nonneg ha.le hb.le, (div_le_one hb).mpr h⟩
  · rw [min_eq_right h.le, max_eq_left h.le]
    exact ⟨div_nonneg hb.le ha.le, (div_le_one ha).mpr h.le⟩

/-- The spacing ratio is symmetric: swapping the two gaps gives the same value. -/
theorem ratioPair_symm (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
    ratioPair a b ha hb = ratioPair b a hb ha := by
  unfold ratioPair
  rw [min_comm a b, max_comm a b]

/-- A gap paired with itself has spacing ratio `1`. -/
theorem ratioPair_self (a : ℝ) (ha : 0 < a) : ratioPair a a ha ha = 1 := by
  unfold ratioPair
  rw [min_self, max_self, div_self ha.ne']

/-- The spacing ratio is invariant under a common positive rescaling of both gaps:
    `ratioPair (c*a) (c*b) = ratioPair a b`. -/
theorem ratioPair_mul_neutral (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    ratioPair (c * a) (c * b) (mul_pos hc ha) (mul_pos hc hb) = ratioPair a b ha hb := by
  unfold ratioPair
  rcases le_or_lt a b with h | h
  · rw [min_eq_left (mul_le_mul_of_nonneg_left h hc.le),
      max_eq_right (mul_le_mul_of_nonneg_left h hc.le),
      min_eq_left h, max_eq_right h, mul_div_mul_left a b hc.ne']
  · rw [min_eq_right (le_of_lt (mul_lt_mul_of_pos_left h hc)),
      max_eq_left (le_of_lt (mul_lt_mul_of_pos_left h hc)),
      min_eq_right h.le, max_eq_left h.le, mul_div_mul_left b a hc.ne']

/-- The `i`-th gap of a spectrum given by a finite sequence `s : Fin (n+1) → ℝ`:
    `g_i = s_(i+1) - s_i`, indexed by `i : Fin n`. -/
noncomputable def gap {n : ℕ} (s : Fin (n+1) → ℝ) (i : Fin n) : ℝ :=
  s i.succ - s i.castSucc

/-- A strictly increasing spectrum has positive gaps. -/
theorem gap_pos {n : ℕ} (s : Fin (n+1) → ℝ)
    (hstrict : ∀ i j : Fin (n+1), i < j → s i < s j) (i : Fin n) : 0 < gap s i :=
  sub_pos.mpr (hstrict i.castSucc i.succ (Fin.castSucc_lt_succ i))

/-- The gap vector of a spectrum `s : Fin (n+2) → ℝ`: the `n+1` consecutive gaps
    `s_(i+1) - s_i` collected as a function on `Fin (n+1)`. -/
noncomputable def gapVec {n : ℕ} (s : Fin (n+2) → ℝ) : Fin (n+1) → ℝ :=
  fun i => s i.succ - s i.castSucc

/-- A strictly increasing spectrum has a positive gap vector. -/
theorem gapVec_pos {n : ℕ} (s : Fin (n+2) → ℝ)
    (hstrict : ∀ i j : Fin (n+2), i < j → s i < s j) (i : Fin (n+1)) : 0 < gapVec s i :=
  sub_pos.mpr (hstrict i.castSucc i.succ (Fin.castSucc_lt_succ i))

/-- The mean spacing ratio of `n+1` positive gaps `d : Fin (n+1) → ℝ`: the average of the
    ratios of consecutive gaps, `(1/n) * ∑_(i<n) min(d_i, d_(i+1))/max(d_i, d_(i+1))`. -/
noncomputable def meanRatio {n : ℕ} (d : Fin (n+1) → ℝ) (hd : ∀ i, 0 < d i) : ℝ :=
  (∑ i : Fin n, ratioPair (d i.castSucc) (d i.succ) (hd _) (hd _)) / (n : ℝ)

/-- The mean spacing ratio is nonnegative. -/
theorem meanRatio_nonneg {n : ℕ} (d : Fin (n+1) → ℝ) (hd : ∀ i, 0 < d i) :
    0 ≤ meanRatio d hd :=
  div_nonneg (Finset.sum_nonneg fun _i _ => (ratioPair_mem_Icc _ _ _ _).1)
    (Nat.cast_nonneg _)

/-- The mean spacing ratio is at most `1`. -/
theorem meanRatio_le_one {n : ℕ} (d : Fin (n+1) → ℝ) (hd : ∀ i, 0 < d i) :
    meanRatio d hd ≤ 1 := by
  unfold meanRatio
  rcases n with _ | m
  · simp
  · rw [div_le_one (Nat.cast_pos.mpr (Nat.succ_pos m))]
    calc (∑ i : Fin (m+1), ratioPair (d i.castSucc) (d i.succ) (hd _) (hd _))
        ≤ ∑ _i : Fin (m+1), (1 : ℝ) :=
          Finset.sum_le_sum fun i _ => (ratioPair_mem_Icc _ _ _ _).2
      _ = ((m + 1 : ℕ) : ℝ) := by simp

/-- The mean spacing ratio lies in `[0, 1]`. -/
theorem meanRatio_mem_Icc {n : ℕ} (d : Fin (n+1) → ℝ) (hd : ∀ i, 0 < d i) :
    0 ≤ meanRatio d hd ∧ meanRatio d hd ≤ 1 :=
  ⟨meanRatio_nonneg d hd, meanRatio_le_one d hd⟩

/-- For a spectrum whose gaps are all equal (a picket fence) the mean spacing ratio is
    exactly `1`. -/
theorem meanRatio_const {n : ℕ} (d : Fin (n+1) → ℝ) (hd : ∀ i, 0 < d i) {c : ℝ}
    (hn : 0 < n) (hc : ∀ i, d i = c) (hc0 : 0 < c) : meanRatio d hd = 1 := by
  unfold meanRatio
  have hterm : ∀ i : Fin n, ratioPair (d i.castSucc) (d i.succ) (hd _) (hd _) = (1 : ℝ) := by
    intro i
    simp only [hc]
    exact ratioPair_self c hc0
  have hsum : (∑ i : Fin n, ratioPair (d i.castSucc) (d i.succ) (hd _) (hd _)) = ((n : ℕ) : ℝ) :=
    calc (∑ i : Fin n, ratioPair (d i.castSucc) (d i.succ) (hd _) (hd _))
        = ∑ _i : Fin n, (1 : ℝ) := Finset.sum_congr rfl fun i _ => hterm i
      _ = ((n : ℕ) : ℝ) := by simp
  rw [hsum]
  exact div_self ((Nat.cast_ne_zero).mpr hn.ne')

/-- For a spectrum `s : Fin (n+2) → ℝ` whose gap vector is constant (a picket fence) the
    mean spacing ratio of the spectrum is exactly `1`. -/
theorem meanRatio_gapVec_const {n : ℕ} (s : Fin (n+2) → ℝ) {c : ℝ}
    (hs : ∀ i : Fin (n+1), gapVec s i = c) (hc0 : 0 < c) (hn : 0 < n) :
    meanRatio (gapVec s) (fun i => by rw [hs i]; exact hc0) = 1 :=
  meanRatio_const (gapVec s) (fun i => by rw [hs i]; exact hc0) hn hs hc0

/-! ### Section 2: the Poisson ensemble benchmark `⟨r⟩ = 2*ln 2 - 1` -/

/-- The nearest-neighbour spacing-ratio density of the Poisson ensemble of uncorrelated
    energy levels: `p(r) = 2/(1+r)^2` on `[0, 1]`. -/
noncomputable def poissonDensity (r : ℝ) : ℝ :=
  2 / (1 + r) ^ 2

/-- The antiderivative `r ↦ -2/(1+r)` of the Poisson density has derivative exactly
    `p(r)` on the half-line `r ≥ 0` (in fact wherever `1 + r ≠ 0`). -/
theorem hasDerivAt_antideriv_density (x : ℝ) (hx : 0 ≤ x) :
    HasDerivAt (fun r => (-2 : ℝ) / (1 + r)) (poissonDensity x) x := by
  have hp : (0 : ℝ) < 1 + x := by linarith
  have h1 : HasDerivAt (fun y => (1 : ℝ) + y) 1 x := by
    simpa using (hasDerivAt_const x (1 : ℝ)).add (hasDerivAt_id x)
  have h2 := HasDerivAt.div (hasDerivAt_const x (-2)) h1 (ne_of_gt hp)
  simpa using h2

/-- The antiderivative of the Poisson density is continuous on `[0, 1]`. -/
theorem continuousOn_antideriv_density :
    ContinuousOn (fun r => (-2 : ℝ) / (1 + r)) (Set.Icc (0 : ℝ) 1) := by
  have hp : ∀ x ∈ Set.Icc (0 : ℝ) 1, (0 : ℝ) < 1 + x := fun x hx => by
    have := hx.1
    linarith
  have h1c : ContinuousOn (fun y => (1 : ℝ) + y) (Set.Icc (0 : ℝ) 1) := by
    simpa using ContinuousOn.add continuousOn_const continuousOn_id
  exact ContinuousOn.div continuousOn_const h1c (fun x hx => ne_of_gt (hp x hx))

/-- The Poisson density is continuous on `[0, 1]`. -/
theorem continuousOn_poissonDensity :
    ContinuousOn (fun x => poissonDensity x) (Set.Icc (0 : ℝ) 1) := by
  unfold poissonDensity
  have hp : ∀ x ∈ Set.Icc (0 : ℝ) 1, (0 : ℝ) < 1 + x := fun x hx => by
    have := hx.1
    linarith
  have h1c : ContinuousOn (fun y => (1 : ℝ) + y) (Set.Icc (0 : ℝ) 1) := by
    simpa using ContinuousOn.add continuousOn_const continuousOn_id
  have h2c : ContinuousOn (fun y => ((1 : ℝ) + y) ^ 2) (Set.Icc (0 : ℝ) 1) := h1c.pow 2
  exact ContinuousOn.div continuousOn_const h2c (fun x hx => ne_of_gt (pow_pos (hp x hx) 2))

/-- The Poisson density is a probability density: its integral over `[0, 1]` is `1`. -/
theorem poissonDensity_norm : ∫ r in (0 : ℝ)..(1 : ℝ), poissonDensity r = 1 := by
  have hint : IntervalIntegrable (fun x => poissonDensity x) MeasureTheory.volume 0 1 :=
    ContinuousOn.intervalIntegrable_of_Icc (by norm_num : (0 : ℝ) ≤ 1)
      continuousOn_poissonDensity
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by norm_num : (0 : ℝ) ≤ 1)
    continuousOn_antideriv_density
    (fun x hx => hasDerivAt_antideriv_density x (le_of_lt hx.1)) hint]
  show (-2 : ℝ) / (1 + 1) - (-2 : ℝ) / (1 + 0) = 1
  norm_num

/-- The antiderivative `r ↦ 2*ln(1+r) + 2/(1+r)` of the mean-spacing-ratio integrand
    `r*p(r)`; its derivative is exactly `r*p(r)` on the half-line `r ≥ 0`. -/
theorem hasDerivAt_antideriv_ratio (x : ℝ) (hx : 0 ≤ x) :
    HasDerivAt (fun r => 2 * Real.log (1 + r) + 2 / (1 + r))
      (x * poissonDensity x) x := by
  have hp : (0 : ℝ) < 1 + x := by linarith
  have h1 : HasDerivAt (fun y => (1 : ℝ) + y) 1 x := by
    simpa using (hasDerivAt_const x (1 : ℝ)).add (hasDerivAt_id x)
  have hlog : HasDerivAt (fun y => Real.log (1 + y)) (1 / (1 + x)) x :=
    HasDerivAt.log h1 (ne_of_gt hp)
  have hA : HasDerivAt (fun y => 2 * Real.log (1 + y)) (2 * (1 / (1 + x))) x :=
    HasDerivAt.const_mul 2 hlog
  have hB : HasDerivAt (fun y => (2 : ℝ) / (1 + y)) ((0 * (1 + x) - 2 * 1) / (1 + x) ^ 2) x :=
    HasDerivAt.div (hasDerivAt_const x 2) h1 (ne_of_gt hp)
  have hval : 2 * (1 / (1 + x)) + ((0 * (1 + x) - 2 * 1) / (1 + x) ^ 2)
      = x * poissonDensity x := by
    simp only [poissonDensity]
    field_simp
    ring
  have h2 := hA.add hB
  rw [hval] at h2
  exact h2

/-- The mean-spacing-ratio antiderivative is continuous on `[0, 1]`. -/
theorem continuousOn_antideriv_ratio :
    ContinuousOn (fun r => 2 * Real.log (1 + r) + 2 / (1 + r)) (Set.Icc (0 : ℝ) 1) := by
  have hp : ∀ x ∈ Set.Icc (0 : ℝ) 1, (0 : ℝ) < 1 + x := fun x hx => by
    have := hx.1
    linarith
  have h1 : ContinuousOn (fun y => (1 : ℝ) + y) (Set.Icc (0 : ℝ) 1) := by
    simpa using ContinuousOn.add continuousOn_const continuousOn_id
  have hlog : ContinuousOn (fun r => Real.log (1 + r)) (Set.Icc (0 : ℝ) 1) :=
    Real.continuousOn_log.comp h1 (fun x hx => ne_of_gt (hp x hx))
  have hA : ContinuousOn (fun r => 2 * Real.log (1 + r)) (Set.Icc (0 : ℝ) 1) :=
    continuousOn_const.mul hlog
  have hB : ContinuousOn (fun r => (2 : ℝ) / (1 + r)) (Set.Icc (0 : ℝ) 1) :=
    ContinuousOn.div continuousOn_const h1 (fun x hx => ne_of_gt (hp x hx))
  exact hA.add hB

/-- The mean-spacing-ratio integrand `r*p(r)` is continuous on `[0, 1]`. -/
theorem continuousOn_poissonIntegrand :
    ContinuousOn (fun x => x * poissonDensity x) (Set.Icc (0 : ℝ) 1) :=
  continuousOn_id.mul continuousOn_poissonDensity

/-- The crown theorem of the file: the mean spacing ratio of the Poisson ensemble is the
    exact benchmark `⟨r⟩ = 2*ln 2 - 1 ≈ 0.3863`, the value contrasted in numerics with
    the GOE value `≈ 0.5359` and the picket-fence value `1`. -/
theorem meanRatio_poisson : ∫ r in (0 : ℝ)..(1 : ℝ), r * poissonDensity r = 2 * Real.log 2 - 1 := by
  have hint : IntervalIntegrable (fun x => x * poissonDensity x) MeasureTheory.volume 0 1 :=
    ContinuousOn.intervalIntegrable_of_Icc (by norm_num : (0 : ℝ) ≤ 1)
      continuousOn_poissonIntegrand
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by norm_num : (0 : ℝ) ≤ 1)
    continuousOn_antideriv_ratio
    (fun x hx => hasDerivAt_antideriv_ratio x (le_of_lt hx.1)) hint]
  show 2 * Real.log (1 + 1) + 2 / (1 + 1) - (2 * Real.log (1 + 0) + 2 / (1 + 0))
      = 2 * Real.log 2 - 1
  norm_num
  ring

/-! ### Section 3: spectral rigidity of the picket fence (form factor) -/

/-- The unit phase factor `exp(i*θ)` on the unit circle. -/
noncomputable def phase (θ : ℝ) : ℂ :=
  Complex.exp (Complex.ofReal' θ * Complex.I)

/-- The squared modulus of the phase factor is `1`: `|exp(i*θ)|^2 = 1`. -/
theorem normSq_phase (θ : ℝ) : Complex.normSq (phase θ) = 1 := by
  have h1 : Real.cos θ ^ 2 + Real.sin θ ^ 2 = 1 := by
    rw [← Real.sin_sq_add_cos_sq]
    ring
  simp only [phase, Complex.normSq_apply, Complex.exp_ofReal_mul_I_re,
    Complex.exp_ofReal_mul_I_im, ← pow_two]
  exact h1

/-- The modulus of the phase factor is `1`: `|exp(i*θ)| = 1`. -/
theorem norm_phase (θ : ℝ) : ‖phase θ‖ = 1 := by
  simp only [phase]
  exact Complex.norm_exp_ofReal_mul_I θ

/-- The squared modulus of a complex number equals its norm square: `‖z‖^2 = normSq z`. -/
theorem norm_sq_eq_normSq (z : ℂ) : ‖z‖ ^ 2 = Complex.normSq z := by
  rw [Complex.norm_eq_abs, ← Complex.normSq_eq_abs]

/-- The phase factor multiplies: `exp(i*a)*exp(i*b) = exp(i*(a+b))`. -/
theorem phase_mul (a b : ℝ) : phase a * phase b = phase (a + b) := by
  show Complex.exp (Complex.ofReal' a * Complex.I) * Complex.exp (Complex.ofReal' b * Complex.I)
      = Complex.exp (Complex.ofReal' (a + b) * Complex.I)
  have h1 : Complex.exp (Complex.ofReal' a * Complex.I)
        * Complex.exp (Complex.ofReal' b * Complex.I)
      = Complex.exp ((Complex.ofReal' a + Complex.ofReal' b) * Complex.I) := by
    rw [← Complex.exp_add]
    congr 1
    ring
  have h2 : Complex.ofReal' a + Complex.ofReal' b = Complex.ofReal' (a + b) := by
    rw [Complex.ofReal_add]
  rw [h1, h2]

/-- Powers of the phase factor: `exp(i*θ)^j = exp(i*θ*j)`. -/
theorem phase_pow (θ : ℝ) (j : ℕ) : phase θ ^ j = phase (θ * j) := by
  induction j with
  | zero => simp [phase]
  | succ k ih =>
    show phase θ ^ (k + 1) = phase (θ * ((k + 1 : ℕ) : ℝ))
    rw [pow_succ', ih, phase_mul, Nat.cast_add, mul_add, Nat.cast_one, mul_one]

/-- The phase factor at `0` is `1`. -/
theorem phase_zero : phase 0 = 1 := by
  simp [phase]

/-- The elementary pairing identity for conjugate phase factors:
    `(1 + exp(i*θ))*(1 + exp(-i*θ)) = 2 + 2*cos θ`, the product of the off-diagonal
    entries of the Harper flux-1/2 Bloch matrix. -/
theorem one_add_phase_mul (θ : ℝ) :
    ((1 : ℂ) + phase θ) * ((1 : ℂ) + phase (-θ)) = (2 + 2 * Real.cos θ : ℂ) := by
  have hmul : phase θ * phase (-θ) = 1 := by
    rw [phase_mul, show (θ + -θ : ℝ) = 0 from by ring, phase_zero]
  have hsum : phase θ + phase (-θ) = Complex.ofReal' (2 * Real.cos θ) := by
    apply Complex.ext
    · simp only [phase, Complex.add_re, Complex.exp_ofReal_mul_I_re, Real.cos_neg,
        Complex.ofReal_re]
      ring
    · simp only [phase, Complex.add_im, Complex.exp_ofReal_mul_I_im, Real.sin_neg,
        Complex.ofReal_im]
      ring
  calc ((1 : ℂ) + phase θ) * ((1 : ℂ) + phase (-θ))
      = (1 : ℂ) + (phase θ + phase (-θ)) + phase θ * phase (-θ) := by ring
    _ = (1 : ℂ) + Complex.ofReal' (2 * Real.cos θ) + 1 := by rw [hsum, hmul]
    _ = (2 + 2 * Real.cos θ : ℂ) := by simp; ring

/-- The norm square of `1 - exp(i*θ)` is `2 - 2*cos θ`, the elementary chord length
    squared of the unit circle. -/
theorem normSq_sub_phase (θ : ℝ) : Complex.normSq ((1 : ℂ) - phase θ) = 2 - 2 * Real.cos θ := by
  have h1 : Real.cos θ ^ 2 + Real.sin θ ^ 2 = 1 := by
    rw [← Real.sin_sq_add_cos_sq]
    ring
  show ((1 : ℂ) - phase θ).re * ((1 : ℂ) - phase θ).re
      + ((1 : ℂ) - phase θ).im * ((1 : ℂ) - phase θ).im = 2 - 2 * Real.cos θ
  simp only [phase, Complex.sub_re, Complex.sub_im, Complex.one_re, Complex.one_im,
    Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im, ← pow_two]
  calc (1 - Real.cos θ) ^ 2 + (0 - Real.sin θ) ^ 2
      = 1 - 2 * Real.cos θ + (Real.cos θ ^ 2 + Real.sin θ ^ 2) := by ring
    _ = 2 - 2 * Real.cos θ := by rw [h1]; ring

/-- The closed form of the finite geometric sum over `Finset.range N`:
    `(1 - w) * ∑_(j<N) w^j = 1 - w^N`. -/
theorem geom_sum_range (w : ℂ) (N : ℕ) :
    ((1 : ℂ) - w) * ∑ j in Finset.range N, w ^ j = (1 : ℂ) - w ^ N := by
  induction N with
  | zero => simp
  | succ N ih =>
    calc ((1 : ℂ) - w) * ∑ j in Finset.range (N + 1), w ^ j
        = ((1 : ℂ) - w) * (∑ j in Finset.range N, w ^ j + w ^ N) := by
          rw [Finset.sum_range_succ]
      _ = ((1 : ℂ) - w) * ∑ j in Finset.range N, w ^ j + ((1 : ℂ) - w) * w ^ N := by ring
      _ = ((1 : ℂ) - w ^ N) + ((1 : ℂ) - w) * w ^ N := by rw [ih]
      _ = (1 : ℂ) - w ^ (N + 1) := by rw [pow_succ]; ring

/-- The two-level form factor of the picket-fence spectrum with level spacing `Δ` at
    frequency `τ`: `K(τ) = |∑_(j<N) exp(i*τ*Δ*j)|^2 / N`, the squared modulus of the
    geometric phase sum normalized by the level count `N` (the norm `‖·‖` on `ℂ` is the
    complex modulus: `Complex.norm_eq_abs`). -/
noncomputable def picketFormFactor (N : ℕ) (τ Δ : ℝ) : ℝ :=
  (‖∑ j in Finset.range N, phase (τ * Δ * j)‖ ^ 2) / N

/-- Spectral rigidity of the picket fence: for `τ*Δ` away from `2πℤ` (real-side form:
    `2 - 2*cos(τ*Δ) ≠ 0`) the form factor obeys
    `K(τ) ≤ 4/(N*(2 - 2*cos(τ*Δ)))`, which tends to `0` as `N → ∞` for fixed `τ*Δ`;
    this contrasts the flat form factor `K ≡ 1` of the Poisson ensemble of uncorrelated
    levels. -/
theorem picketFormFactor_bound (τ Δ : ℝ) (hN : 0 < N) (hcos : (2 - 2 * Real.cos (τ * Δ)) ≠ 0) :
    picketFormFactor N τ Δ ≤ 4 / (N * (2 - 2 * Real.cos (τ * Δ))) := by
  have hsub : Complex.normSq ((1 : ℂ) - phase (τ * Δ)) = 2 - 2 * Real.cos (τ * Δ) :=
    normSq_sub_phase (τ * Δ)
  have hne : ((1 : ℂ) - phase (τ * Δ)) ≠ 0 := by
    intro h
    exact hcos (by rw [← hsub, h]; exact Complex.normSq_zero)
  have hconv : (∑ j in Finset.range N, phase (τ * Δ * j))
      = ∑ j in Finset.range N, phase (τ * Δ) ^ j :=
    Finset.sum_congr rfl fun j _ => (phase_pow (τ * Δ) j).symm
  have hsum : (∑ j in Finset.range N, phase (τ * Δ) ^ j)
      = ((1 : ℂ) - phase (τ * Δ) ^ N) / ((1 : ℂ) - phase (τ * Δ)) :=
    (eq_div_iff hne).mpr (by rw [mul_comm]; exact geom_sum_range (phase (τ * Δ)) N)
  have habs : ‖∑ j in Finset.range N, phase (τ * Δ * j)‖
      = ‖(1 : ℂ) - phase (τ * Δ) ^ N‖ / ‖(1 : ℂ) - phase (τ * Δ)‖ := by
    rw [hconv, hsum, norm_div]
  have hden : ‖(1 : ℂ) - phase (τ * Δ)‖ ^ 2 = 2 - 2 * Real.cos (τ * Δ) := by
    rw [norm_sq_eq_normSq]
    exact normSq_sub_phase (τ * Δ)
  have hnum : ‖(1 : ℂ) - phase (τ * Δ) ^ N‖ ≤ 2 := by
    have htri : ‖(1 : ℂ) - phase (τ * Δ) ^ N‖ ≤ ‖(1 : ℂ)‖ + ‖phase (τ * Δ) ^ N‖ :=
      norm_sub_le _ _
    have habspow : ‖phase (τ * Δ) ^ N‖ = 1 := by
      rw [norm_pow, norm_phase, one_pow]
    calc ‖(1 : ℂ) - phase (τ * Δ) ^ N‖
        ≤ ‖(1 : ℂ)‖ + ‖phase (τ * Δ) ^ N‖ := htri
      _ = 1 + 1 := by rw [norm_one, habspow]
      _ = 2 := by norm_num
  have hnum2 : ‖(1 : ℂ) - phase (τ * Δ) ^ N‖ ^ 2 ≤ (4 : ℝ) := by
    have h := pow_le_pow_left (norm_nonneg _) hnum 2
    norm_num at h
    exact h
  have hge : (0 : ℝ) ≤ 2 - 2 * Real.cos (τ * Δ) := by
    linarith [Real.cos_le_one (τ * Δ)]
  have hlt : (0 : ℝ) < 2 - 2 * Real.cos (τ * Δ) :=
    lt_of_le_of_ne hge (Ne.symm hcos)
  have hpos : (0 : ℝ) < (N : ℝ) * (2 - 2 * Real.cos (τ * Δ)) :=
    mul_pos (by exact_mod_cast hN) hlt
  simp only [picketFormFactor]
  rw [habs, div_pow, hden, div_div, mul_comm (2 - 2 * Real.cos (τ * Δ)) N]
  exact (div_le_div_right hpos).mpr hnum2

/-! ### Section 4: the Harper/Hofstadter worked example (flux 1/2) -/

/-- The Harper/Hofstadter Bloch matrix at flux `1/2` (the `q = 2` rational case): the
    tight-binding `2x2` Bloch matrix `H(kx, ky)` with magnetic flux `1/2` per plaquette
    and hopping anisotropy `λ`. -/
noncomputable def harperTwo (lam kx ky : ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![2 * lam * Real.cos kx, 1 + phase ky;
     1 + phase (-ky), 2 * lam * Real.cos (kx + Real.pi)]

/-- The Harper flux-1/2 Bloch matrix is traceless: the diagonal entries `2*λ*cos kx` and
    `2*λ*cos (kx + π)` cancel since `cos (kx + π) = -cos kx`. -/
theorem harperTwo_trace (lam kx ky : ℝ) :
    Matrix.trace (harperTwo lam kx ky) = 0 := by
  have h : Matrix.trace (harperTwo lam kx ky)
      = (harperTwo lam kx ky) 0 0 + (harperTwo lam kx ky) 1 1 := by
    simp only [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_two]
  rw [h]
  have e0 : (harperTwo lam kx ky) 0 0 = (2 * lam * Real.cos kx : ℂ) := by simp [harperTwo]
  have e1 : (harperTwo lam kx ky) 1 1 = (2 * lam * Real.cos (kx + Real.pi) : ℂ) := by
    simp [harperTwo]
  rw [e0, e1, Real.cos_add_pi]
  push_cast
  ring

/-- The characteristic polynomial of the Harper flux-1/2 Bloch matrix: for every real `μ`,
    `det (H(kx, ky) - μ*1) = μ^2 - 4*λ^2*cos^2 kx - 4*cos^2 (ky/2)`; the off-diagonal
    product `(1 + e^(i*ky))*(1 + e^(-i*ky)) = 4*cos^2 (ky/2)` and the diagonal product
    `-4*λ^2*cos^2 kx` are the two classical ingredients. -/
theorem harperTwo_det (lam kx ky μ : ℝ) :
    Matrix.det (harperTwo lam kx ky - (μ : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ))
      = (μ : ℂ) ^ 2 - ((4 * lam ^ 2 * Real.cos kx ^ 2 + 4 * Real.cos (ky / 2) ^ 2 : ℝ) : ℂ) := by
  have hhalf : (2 + 2 * Real.cos ky : ℝ) = 4 * Real.cos (ky / 2) ^ 2 := by
    have h2 := Real.cos_two_mul (ky / 2)
    rw [show (2 : ℝ) * (ky / 2) = ky from by ring] at h2
    rw [h2]
    ring
  have hr2 : Complex.ofReal' 2 = (2 : ℂ) := rfl
  have hr4 : Complex.ofReal' 4 = (4 : ℂ) := rfl
  have hm : (2 * lam * Real.cos (kx + Real.pi) : ℂ) = -((2 * lam * Real.cos kx : ℂ)) := by
    rw [Real.cos_add_pi, Complex.ofReal_neg]
    ring
  have hbr : ((2 + 2 * Real.cos ky : ℂ)) = Complex.ofReal' (2 + 2 * Real.cos ky) := by
    rw [Complex.ofReal_add, Complex.ofReal_mul, hr2]
  have m00 : (harperTwo lam kx ky - (μ : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ)) 0 0
      = (2 * lam * Real.cos kx : ℂ) - (μ : ℂ) := by
    simp [harperTwo, Matrix.sub_apply, Matrix.smul_apply]
  have m11 : (harperTwo lam kx ky - (μ : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ)) 1 1
      = (2 * lam * Real.cos (kx + Real.pi) : ℂ) - (μ : ℂ) := by
    simp [harperTwo, Matrix.sub_apply, Matrix.smul_apply]
  have m01 : (harperTwo lam kx ky - (μ : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ)) 0 1
      = (1 + phase ky : ℂ) := by
    simp [harperTwo, Matrix.sub_apply, Matrix.smul_apply]
  have m10 : (harperTwo lam kx ky - (μ : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ)) 1 0
      = (1 + phase (-ky) : ℂ) := by
    simp [harperTwo, Matrix.sub_apply, Matrix.smul_apply]
  rw [Matrix.det_fin_two, m00, m11, m01, m10, hm, one_add_phase_mul, hbr, hhalf,
    Complex.ofReal_mul, Complex.ofReal_pow, hr4, Complex.ofReal_add, Complex.ofReal_mul,
    Complex.ofReal_mul, Complex.ofReal_mul, Complex.ofReal_pow, Complex.ofReal_pow,
    Complex.ofReal_pow, hr4]
  ring

/-- The band edges of the Harper flux-1/2 spectrum annihilate the characteristic
    polynomial: with `C = 4*λ^2*cos^2 kx + 4*cos^2 (ky/2)` (nonnegative, hence with real
    square root) both `det (H - √C*1) = 0` and `det (H + √C*1) = 0`, so the two exact
    eigenvalues are `±√C` and the band gap is `2*√C` (`harperTwo_gap`). -/
theorem harperTwo_det_roots (lam kx ky : ℝ) :
    Matrix.det (harperTwo lam kx ky
        - ((Real.sqrt (4 * lam ^ 2 * Real.cos kx ^ 2 + 4 * Real.cos (ky / 2) ^ 2) : ℝ) : ℂ)
          • (1 : Matrix (Fin 2) (Fin 2) ℂ)) = 0
    ∧ Matrix.det (harperTwo lam kx ky
        - ((-(Real.sqrt (4 * lam ^ 2 * Real.cos kx ^ 2 + 4 * Real.cos (ky / 2) ^ 2)) : ℝ) : ℂ)
          • (1 : Matrix (Fin 2) (Fin 2) ℂ)) = 0 := by
  have hC : (0 : ℝ) ≤ 4 * lam ^ 2 * Real.cos kx ^ 2 + 4 * Real.cos (ky / 2) ^ 2 := by
    positivity
  constructor
  · rw [harperTwo_det, ← Complex.ofReal_pow, pow_two, Real.mul_self_sqrt hC]
    ring
  · rw [harperTwo_det, ← Complex.ofReal_pow,
      show (-(Real.sqrt (4 * lam ^ 2 * Real.cos kx ^ 2 + 4 * Real.cos (ky / 2) ^ 2)) : ℝ) ^ 2
          = (Real.sqrt (4 * lam ^ 2 * Real.cos kx ^ 2 + 4 * Real.cos (ky / 2) ^ 2)) ^ 2 from
        by ring, pow_two, Real.mul_self_sqrt hC]
    ring

/-- The band gap of the Harper/Hofstadter model at flux `1/2`:
    `Δ = 2*sqrt(4*λ^2*cos^2 kx + 4*cos^2 (ky/2))`, twice the square root of the constant
    term of the characteristic polynomial `harperTwo_det`; the spectrum consists of the
    two bands `[-√C, √C]` separated by this gap. -/
noncomputable def harperTwo_gap (lam kx ky : ℝ) : ℝ :=
  2 * Real.sqrt (4 * lam ^ 2 * Real.cos kx ^ 2 + 4 * Real.cos (ky / 2) ^ 2)

/-! ### Section 5: axiom footprint -/

#print axioms ratioPair_mem_Icc
#print axioms ratioPair_symm
#print axioms ratioPair_self
#print axioms ratioPair_mul_neutral
#print axioms gap_pos
#print axioms gapVec_pos
#print axioms meanRatio_nonneg
#print axioms meanRatio_le_one
#print axioms meanRatio_mem_Icc
#print axioms meanRatio_const
#print axioms meanRatio_gapVec_const
#print axioms hasDerivAt_antideriv_density
#print axioms continuousOn_antideriv_density
#print axioms continuousOn_poissonDensity
#print axioms poissonDensity_norm
#print axioms hasDerivAt_antideriv_ratio
#print axioms continuousOn_antideriv_ratio
#print axioms continuousOn_poissonIntegrand
#print axioms meanRatio_poisson
#print axioms normSq_phase
#print axioms norm_phase
#print axioms norm_sq_eq_normSq
#print axioms phase_mul
#print axioms phase_zero
#print axioms one_add_phase_mul
#print axioms phase_pow
#print axioms normSq_sub_phase
#print axioms geom_sum_range
#print axioms picketFormFactor_bound
#print axioms harperTwo_trace
#print axioms harperTwo_det
#print axioms harperTwo_det_roots

end TrivortexN.Spectra
