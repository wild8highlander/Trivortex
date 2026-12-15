/-
   SPDX-FileCopyrightText: 2026 Isaev Iskhak Khamzatovich
   SPDX-License-Identifier: LicenseRef-Proprietary-Wild8Highlander-1.0
   -/
import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.Data.Complex.BigOperators
import Mathlib.MeasureTheory.Integral.IntervalIntegral
import Mathlib.Tactic

/-! # TRIVORTEX-N, file 9: quantum-topological invariants

This file is the quantum-topological layer of the TRIVORTEX-N stack, built
entirely on the concrete discrete torus `Fin q × Fin q`:

* Peierls (Aharonov-Bohm) flux phases: a Landau-gauge link dressed by an
  arbitrary gauge field `g` has an oriented plaquette holonomy equal to the
  single-plaquette flux quantum `exp (-2πiφ)`, independently of `g` and of the
  plaquette position (`plaquetteProd_eq`, `plaquetteProd_indep`), and the
  Aharonov-Bohm fringe interference identity
  `|1 + exp(2πiφ)|² = 4 cos²(πφ)` (`abFringe`);
* the Fukui-Hatsugai-Suzuki lattice Chern number, defined as the torus sum of
  the plaquette link-arguments in units of `2π`, together with its INTEGER
  QUANTIZATION theorem: whenever every nearest-neighbour overlap is nonzero,
  the number is exactly an integer (`latticeChern_is_integer`);
* the Berry phase of an explicit two-level family on the Bloch circle: the
  connection integrand `im ⟨u, du⟩` is the constant `-(sin(θ/2))²` and the
  integrated Berry phase over one period is `γ = -2π sin²(θ/2) = π(cos θ - 1)`
  (`berryIntegrand_const`, `berryPhase`, `berryPhase'`);
* the TKNN Diophantine equation `r = q·s - p·t` of the integer quantum Hall
  effect: a solution with `t` in the centered window of length `q` always
  exists (`tknn_exist`), is unique (`tknn_unique`), and yields the conductance
  bound `|t/q| ≤ 1/2` (`tknn_conductance`).

The file is self-contained: it relies only on the four Mathlib imports below
and on no external definitions, and its axiom footprint is printed at the end.

Road map: Section 1 fixes the torus, the shifts and the normalized links;
Section 2 proves the Peierls gauge invariance and the AB fringe identity;
Section 3 proves the Fukui-Hatsugai-Suzuki integer quantization; Section 4
computes the Berry phase of the two-level family; Section 5 solves the TKNN
Diophantine equation and bounds the Hall conductance.
-/

open BigOperators

namespace TrivortexN.QTop

/-! ### Section 1: the torus, the shifts and the normalized links -/

/-- The Hermitian inner product of two two-component states written as pairs:
`ipair u v = conj u.1 * v.1 + conj u.2 * v.2`, where `conj` is the
complex conjugation `starRingEnd ℂ`. -/
def ipair (u v : ℂ × ℂ) : ℂ :=
  (starRingEnd ℂ) u.1 * v.1 + (starRingEnd ℂ) u.2 * v.2

/-- One step in the horizontal direction of the `q × q` torus: the first
coordinate increments by one modulo `q`, the second is unchanged. -/
def shiftR (q : ℕ) (k : Fin q × Fin q) : Fin q × Fin q :=
  ⟨⟨((k.1 : ℕ) + 1) % q, Nat.mod_lt _ (lt_of_le_of_lt (Nat.zero_le _) k.1.isLt)⟩, k.2⟩

/-- One step in the vertical direction of the `q × q` torus: the first
coordinate is unchanged, the second increments by one modulo `q`. -/
def shiftU (q : ℕ) (k : Fin q × Fin q) : Fin q × Fin q :=
  ⟨k.1, ⟨((k.2 : ℕ) + 1) % q, Nat.mod_lt _ (lt_of_le_of_lt (Nat.zero_le _) k.2.isLt)⟩⟩

/-- The horizontal shift increments the first coordinate modulo `q`. -/
@[simp] theorem shiftR_val_first (q : ℕ) (k : Fin q × Fin q) :
    ((shiftR q k).1 : ℕ) = ((k.1 : ℕ) + 1) % q := rfl

/-- The horizontal shift leaves the second coordinate unchanged. -/
@[simp] theorem shiftR_val_second (q : ℕ) (k : Fin q × Fin q) :
    (shiftR q k).2 = k.2 := rfl

/-- The vertical shift leaves the first coordinate unchanged. -/
@[simp] theorem shiftU_val_first (q : ℕ) (k : Fin q × Fin q) :
    (shiftU q k).1 = k.1 := rfl

/-- The vertical shift increments the second coordinate modulo `q`. -/
@[simp] theorem shiftU_val_second (q : ℕ) (k : Fin q × Fin q) :
    ((shiftU q k).2 : ℕ) = ((k.2 : ℕ) + 1) % q := rfl

/-- Adding one modulo `q` is injective on the integers below `q`. -/
theorem succMod_inj (q : ℕ) {a b : ℕ} (ha : a < q) (hb : b < q)
    (h : (a + 1) % q = (b + 1) % q) : a = b := by
  rcases Nat.lt_or_ge (a + 1) q with h1 | h1
  · rcases Nat.lt_or_ge (b + 1) q with h2 | h2
    · rw [Nat.mod_eq_of_lt h1, Nat.mod_eq_of_lt h2] at h; omega
    · have h2' : b + 1 = q := by omega
      rw [Nat.mod_eq_of_lt h1, h2', Nat.mod_self] at h; omega
  · have h1' : a + 1 = q := by omega
    rcases Nat.lt_or_ge (b + 1) q with h2 | h2
    · rw [Nat.mod_eq_of_lt h2, h1', Nat.mod_self] at h; omega
    · have h2' : b + 1 = q := by omega
      rw [h1', Nat.mod_self, h2', Nat.mod_self] at h; omega

/-- Adding one modulo `q` is surjective onto the integers below `q`: the
preimage of `j` is `(j + q - 1) % q`. -/
theorem succMod_surj (q : ℕ) {j : ℕ} (hj : j < q) :
    ∃ a : ℕ, a < q ∧ (a + 1) % q = j := by
  refine ⟨(j + q - 1) % q, Nat.mod_lt _ (by omega), ?_⟩
  have h1 : ((j + q - 1) % q + 1) % q = ((j + q - 1) + 1) % q := Nat.mod_add_mod _ _ _
  have h2 : (j + q - 1) + 1 = j + q := by omega
  rw [h1, h2, show (j + q) = j + 1 * q from by ring, Nat.add_mul_mod_self_right,
    Nat.mod_eq_of_lt hj]

/-- The horizontal shift is a bijection of the torus. -/
theorem shiftR_bijective (q : ℕ) : Function.Bijective (shiftR q) := by
  constructor
  · intro k l hkl
    obtain ⟨h1, h2⟩ := Prod.ext_iff.mp hkl
    have hF : ((k.1 : ℕ) + 1) % q = ((l.1 : ℕ) + 1) % q := by
      rw [← shiftR_val_first, h1, shiftR_val_first]
    exact Prod.ext (Fin.ext (succMod_inj q k.1.isLt l.1.isLt hF)) h2
  · intro z
    refine ⟨⟨⟨((z.1 : ℕ) + q - 1) % q,
      Nat.mod_lt _ (lt_of_le_of_lt (Nat.zero_le _) z.1.isLt)⟩, z.2⟩, ?_⟩
    refine Prod.ext (Fin.ext ?_) rfl
    show (((z.1 : ℕ) + q - 1) % q + 1) % q = (z.1 : ℕ)
    have h1 : (((z.1 : ℕ) + q - 1) % q + 1) % q = ((z.1 : ℕ) + q - 1 + 1) % q :=
      Nat.mod_add_mod _ _ _
    have h2 : (z.1 : ℕ) + q - 1 + 1 = (z.1 : ℕ) + q := by omega
    rw [h1, h2, show ((z.1 : ℕ) + q) = (z.1 : ℕ) + 1 * q from by ring,
      Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt z.1.isLt]

/-- The vertical shift is a bijection of the torus. -/
theorem shiftU_bijective (q : ℕ) : Function.Bijective (shiftU q) := by
  constructor
  · intro k l hkl
    obtain ⟨h1, h2⟩ := Prod.ext_iff.mp hkl
    have hF : ((k.2 : ℕ) + 1) % q = ((l.2 : ℕ) + 1) % q := by
      rw [← shiftU_val_second, h2, shiftU_val_second]
    exact Prod.ext h1 (Fin.ext (succMod_inj q k.2.isLt l.2.isLt hF))
  · intro z
    refine ⟨⟨z.1, ⟨((z.2 : ℕ) + q - 1) % q,
      Nat.mod_lt _ (lt_of_le_of_lt (Nat.zero_le _) z.2.isLt)⟩⟩, ?_⟩
    refine Prod.ext rfl (Fin.ext ?_)
    show (((z.2 : ℕ) + q - 1) % q + 1) % q = (z.2 : ℕ)
    have h1 : (((z.2 : ℕ) + q - 1) % q + 1) % q = ((z.2 : ℕ) + q - 1 + 1) % q :=
      Nat.mod_add_mod _ _ _
    have h2 : (z.2 : ℕ) + q - 1 + 1 = (z.2 : ℕ) + q := by omega
    rw [h1, h2, show ((z.2 : ℕ) + q) = (z.2 : ℕ) + 1 * q from by ring,
      Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt z.2.isLt]

/-- The horizontal and vertical shifts commute: going right then up is the
same as going up then right. -/
theorem shiftR_shiftU_comm (q : ℕ) (k : Fin q × Fin q) :
    shiftU q (shiftR q k) = shiftR q (shiftU q k) := rfl

/-- The normalized horizontal link of a two-component family `u` at site `k`:
the overlap `ipair (u k) (u (shiftR q k))` normalized to unit modulus. -/
noncomputable def linkX (q : ℕ) (u : Fin q × Fin q → ℂ × ℂ) (k : Fin q × Fin q) : ℂ :=
  ipair (u k) (u (shiftR q k)) / (Complex.abs (ipair (u k) (u (shiftR q k))) : ℂ)

/-- The normalized vertical link of the family `u` at site `k`: the overlap
`ipair (u k) (u (shiftU q k))` normalized to unit modulus. -/
noncomputable def linkY (q : ℕ) (u : Fin q × Fin q → ℂ × ℂ) (k : Fin q × Fin q) : ℂ :=
  ipair (u k) (u (shiftU q k)) / (Complex.abs (ipair (u k) (u (shiftU q k))) : ℂ)

/-- The oriented plaquette product of the normalized links around site `k`:
right along the bottom edge, up along the right edge, left along the top edge
(traversed backwards) and down along the left edge (traversed backwards). -/
noncomputable def plaquette (q : ℕ) (u : Fin q × Fin q → ℂ × ℂ) (k : Fin q × Fin q) : ℂ :=
  linkX q u k * linkY q u (shiftR q k) * (linkX q u (shiftU q k))⁻¹ * (linkY q u k)⁻¹

/-- The Fukui-Hatsugai-Suzuki lattice Chern number: the torus sum of the
plaquette arguments, measured in units of `2π`. -/
noncomputable def latticeChern (q : ℕ) (u : Fin q × Fin q → ℂ × ℂ) : ℝ :=
  ∑ k : Fin q × Fin q, Complex.arg (plaquette q u k) / (2 * Real.pi)

/-! ### Section 2: Peierls phases, gauge invariance and the AB fringe -/

/-- The horizontal Landau-gauge link with flux `φ` per plaquette, dressed by
the gauge field `g`: the Peierls phase `exp(2πiφ·y)` at height `y = k.2`
multiplied by the gauge ratio `g k / g (k+e₁)`. -/
noncomputable def peierls (q : ℕ) (g : Fin q × Fin q → ℂ) (φ : ℝ) (k : Fin q × Fin q) : ℂ :=
  g k * Complex.exp (((2 * Real.pi * φ) * ((k.2 : ℕ) : ℝ)) * Complex.I) / g (shiftR q k)

/-- The vertical link for the Landau gauge dressed by the gauge field `g`: the
pure gauge ratio `g k / g (k+e₂)` (vertical links carry no flux phase). -/
noncomputable def peierlsY (q : ℕ) (g : Fin q × Fin q → ℂ) (k : Fin q × Fin q) : ℂ :=
  g k / g (shiftU q k)

/-- The oriented product of the four dressed links around the plaquette with
lower-left corner `k`: bottom edge rightwards, right edge upwards, top edge
leftwards (reversed), left edge downwards (reversed). -/
noncomputable def plaquetteProd (q : ℕ) (g : Fin q × Fin q → ℂ) (φ : ℝ) (k : Fin q × Fin q) : ℂ :=
  peierls q g φ k * peierlsY q g (shiftR q k) * (peierls q g φ (shiftU q k))⁻¹ *
    (peierlsY q g k)⁻¹

/-- The oriented plaquette holonomy of the dressed Landau gauge equals the
single-plaquette Aharonov-Bohm flux quantum `exp (-2πiφ)`: it is independent
of the gauge field `g` and of the plaquette position. The hypothesis
`(k.2 : ℕ) + 1 < q` excludes the vertically wrapping plaquette, where the
Landau gauge is consistent only for quantized total flux `φ · q ∈ ℤ`. -/
theorem plaquetteProd_eq (q : ℕ) (g : Fin q × Fin q → ℂ) (φ : ℝ) (k : Fin q × Fin q)
    (hg : ∀ j : Fin q × Fin q, g j ≠ 0) (hk : (k.2 : ℕ) + 1 < q) :
    plaquetteProd q g φ k = Complex.exp (-(2 * Real.pi * φ) * Complex.I) := by
  have hy : ((shiftU q k).2 : ℕ) = (k.2 : ℕ) + 1 := by
    rw [shiftU_val_second, Nat.mod_eq_of_lt hk]
  have hexp : Complex.exp (((2 * Real.pi * φ) * ((k.2 : ℕ) : ℝ)) * Complex.I)
      = Complex.exp (((2 * Real.pi * φ) * (((k.2 : ℕ) + 1 : ℕ) : ℝ)) * Complex.I)
        * Complex.exp (-(2 * Real.pi * φ) * Complex.I) := by
    rw [← Complex.exp_add, Nat.cast_add_one]
    push_cast
    congr 1
    ring
  have hEtop : Complex.exp (((2 * Real.pi * φ) * (((k.2 : ℕ) + 1 : ℕ) : ℝ)) * Complex.I) ≠ 0 :=
    Complex.exp_ne_zero _
  have h0 := hg k
  have h1 := hg (shiftR q k)
  have h2 := hg (shiftU q k)
  have h4 := hg (shiftR q (shiftU q k))
  unfold plaquetteProd peierls peierlsY
  rw [shiftR_shiftU_comm, hy, hexp]
  field_simp [h0, h1, h2, h4, hEtop]
  push_cast [Complex.ofReal_add, Nat.cast_add, Nat.cast_one]
  have hD := mul_ne_zero (mul_ne_zero h2 hEtop) h0
  push_cast at hD
  field_simp [hD]
  ring

/-- The plaquette holonomy of the dressed Landau gauge depends only on the
flux `φ`, not on the gauge field nor on the plaquette: two gauge fields and
two plaquettes give the same holonomy. -/
theorem plaquetteProd_indep (q : ℕ) (g g' : Fin q × Fin q → ℂ) (φ : ℝ)
    (k k' : Fin q × Fin q) (hg : ∀ j : Fin q × Fin q, g j ≠ 0)
    (hg' : ∀ j : Fin q × Fin q, g' j ≠ 0) (hk : (k.2 : ℕ) + 1 < q)
    (hk' : (k'.2 : ℕ) + 1 < q) :
    plaquetteProd q g φ k = plaquetteProd q g' φ k' := by
  rw [plaquetteProd_eq q g φ k hg hk, plaquetteProd_eq q g' φ k' hg' hk']

/-- The Aharonov-Bohm fringe identity: the squared modulus of the coherent
sum of a reference path and a path carrying flux phase `exp(2πiφ)` equals
`4 cos²(πφ)`. -/
theorem abFringe (φ : ℝ) :
    Complex.abs (1 + Complex.exp ((2 * Real.pi * φ : ℝ) * Complex.I)) ^ 2
      = 4 * Real.cos (Real.pi * φ) ^ 2 := by
  have habs2 : Complex.abs (1 + Complex.exp ((2 * Real.pi * φ : ℝ) * Complex.I)) ^ 2
      = Complex.normSq (1 + Complex.exp ((2 * Real.pi * φ : ℝ) * Complex.I)) := by
    rw [← Complex.norm_eq_abs, ← Complex.normSq_eq_norm_sq]
  rw [habs2, Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.one_re,
    Complex.one_im, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im]
  have h1 : ∀ x : ℝ, Real.sin x ^ 2 = 1 - Real.cos x ^ 2 := by
    intro x
    have hsq := Real.sin_sq_add_cos_sq x
    linarith
  have h2 : ∀ x : ℝ, Real.cos (x * 2) = 2 * Real.cos x ^ 2 - 1 := by
    intro x
    rw [show (x : ℝ) * 2 = 2 * x from by ring]
    exact Real.cos_two_mul x
  ring_nf
  rw [h1, h2]
  ring

/-! ### Section 3: the Fukui-Hatsugai-Suzuki quantization theorem -/

/-- A nonzero overlap gives a horizontal link of unit modulus. -/
theorem linkX_unit (q : ℕ) (u : Fin q × Fin q → ℂ × ℂ) (k : Fin q × Fin q)
    (h : ipair (u k) (u (shiftR q k)) ≠ 0) : Complex.abs (linkX q u k) = 1 := by
  have hpos : 0 < Complex.abs (ipair (u k) (u (shiftR q k))) :=
    (AbsoluteValue.pos_iff Complex.abs).2 h
  rw [← Complex.norm_eq_abs]
  simp only [linkX]
  rw [norm_div, Complex.norm_eq_abs, Complex.norm_eq_abs, Complex.abs_ofReal,
    abs_of_nonneg (le_of_lt hpos)]
  exact div_self (ne_of_gt hpos)

/-- A nonzero overlap gives a vertical link of unit modulus. -/
theorem linkY_unit (q : ℕ) (u : Fin q × Fin q → ℂ × ℂ) (k : Fin q × Fin q)
    (h : ipair (u k) (u (shiftU q k)) ≠ 0) : Complex.abs (linkY q u k) = 1 := by
  have hpos : 0 < Complex.abs (ipair (u k) (u (shiftU q k))) :=
    (AbsoluteValue.pos_iff Complex.abs).2 h
  rw [← Complex.norm_eq_abs]
  simp only [linkY]
  rw [norm_div, Complex.norm_eq_abs, Complex.norm_eq_abs, Complex.abs_ofReal,
    abs_of_nonneg (le_of_lt hpos)]
  exact div_self (ne_of_gt hpos)

/-- A nonzero overlap gives a nonzero horizontal link. -/
theorem linkX_ne_zero (q : ℕ) (u : Fin q × Fin q → ℂ × ℂ) (k : Fin q × Fin q)
    (h : ipair (u k) (u (shiftR q k)) ≠ 0) : linkX q u k ≠ 0 := by
  have hpos : 0 < Complex.abs (ipair (u k) (u (shiftR q k))) :=
    (AbsoluteValue.pos_iff Complex.abs).2 h
  simp only [linkX]
  exact div_ne_zero h (Complex.ofReal_ne_zero.mpr (ne_of_gt hpos))

/-- A nonzero overlap gives a nonzero vertical link. -/
theorem linkY_ne_zero (q : ℕ) (u : Fin q × Fin q → ℂ × ℂ) (k : Fin q × Fin q)
    (h : ipair (u k) (u (shiftU q k)) ≠ 0) : linkY q u k ≠ 0 := by
  have hpos : 0 < Complex.abs (ipair (u k) (u (shiftU q k))) :=
    (AbsoluteValue.pos_iff Complex.abs).2 h
  simp only [linkY]
  exact div_ne_zero h (Complex.ofReal_ne_zero.mpr (ne_of_gt hpos))

/-- The plaquette of a family whose four oriented overlaps around `k` are
nonzero is nonzero. -/
theorem plaquette_ne_zero (q : ℕ) (u : Fin q × Fin q → ℂ × ℂ) (k : Fin q × Fin q)
    (hX : ipair (u k) (u (shiftR q k)) ≠ 0)
    (hY : ipair (u k) (u (shiftU q k)) ≠ 0)
    (hX' : ipair (u (shiftU q k)) (u (shiftR q (shiftU q k))) ≠ 0)
    (hY' : ipair (u (shiftR q k)) (u (shiftU q (shiftR q k))) ≠ 0) :
    plaquette q u k ≠ 0 := by
  simp only [plaquette]
  exact mul_ne_zero
    (mul_ne_zero (mul_ne_zero (linkX_ne_zero q u k hX)
      (linkY_ne_zero q u (shiftR q k) hY'))
      (inv_ne_zero (linkX_ne_zero q u (shiftU q k) hX')))
    (inv_ne_zero (linkY_ne_zero q u k hY))

/-- The plaquette of a family whose four oriented overlaps around `k` are
nonzero has unit modulus: each normalized link has modulus one and the
modulus is multiplicative. -/
theorem plaquette_unit (q : ℕ) (u : Fin q × Fin q → ℂ × ℂ) (k : Fin q × Fin q)
    (hX : ipair (u k) (u (shiftR q k)) ≠ 0)
    (hY : ipair (u k) (u (shiftU q k)) ≠ 0)
    (hX' : ipair (u (shiftU q k)) (u (shiftR q (shiftU q k))) ≠ 0)
    (hY' : ipair (u (shiftR q k)) (u (shiftU q (shiftR q k))) ≠ 0) :
    Complex.abs (plaquette q u k) = 1 := by
  have e1 := linkX_unit q u k hX
  have e2 := linkY_unit q u (shiftR q k) hY'
  have e3 := linkX_unit q u (shiftU q k) hX'
  have e4 := linkY_unit q u k hY
  rw [← Complex.norm_eq_abs] at e1 e2 e3 e4
  rw [← Complex.norm_eq_abs]
  simp only [plaquette]
  rw [norm_mul, norm_mul, norm_mul, norm_inv, norm_inv, e1, e2, e3, e4]
  norm_num

/-- For a nonzero complex number `z`, the exponential of `i·arg z` equals
`z / |z|`. -/
theorem exp_i_arg (z : ℂ) (hz : z ≠ 0) :
    Complex.exp (Complex.ofReal (Complex.arg z) * Complex.I) = z / (Complex.abs z : ℂ) := by
  have habz : Complex.abs z ≠ 0 := fun hc => hz ((AbsoluteValue.eq_zero Complex.abs).mp hc)
  have hC : ((Complex.abs z : ℂ)) ≠ 0 := Complex.ofReal_ne_zero.mpr habz
  have h2 := Complex.abs_mul_exp_arg_mul_I z
  have h3 : z = Complex.exp (Complex.ofReal (Complex.arg z) * Complex.I)
      * (Complex.abs z : ℂ) := by
    rw [mul_comm] at h2
    exact h2.symm
  rw [← div_eq_iff hC] at h3
  exact h3.symm

/-- **Integer quantization of the Fukui-Hatsugai-Suzuki lattice Chern number.**
For a two-component family `u` on the `q × q` torus whose nearest-neighbour
overlaps are all nonzero, the FHS Chern number is exactly an integer: the
exponential of `iΘ` (with `Θ` the total plaquette argument) equals the product
of the plaquettes, which is the lattice commutator `A·B·A⁻¹·B⁻¹ = 1` by the
bijection property of the torus shifts; hence `Θ ∈ 2πℤ` and the Chern number
`Θ / 2π` is the integer `n`. -/
theorem latticeChern_is_integer (q : ℕ) (u : Fin q × Fin q → ℂ × ℂ)
    (h : ∀ k : Fin q × Fin q, ipair (u k) (u (shiftR q k)) ≠ 0 ∧ ipair (u k) (u (shiftU q k)) ≠ 0) :
    ∃ n : ℤ, latticeChern q u = (n : ℝ) := by
  set Θ := ∑ k : Fin q × Fin q, Complex.arg (plaquette q u k) with hΘdef
  have h4 : ∀ k : Fin q × Fin q, ipair (u k) (u (shiftR q k)) ≠ 0 ∧
      ipair (u k) (u (shiftU q k)) ≠ 0 ∧
      ipair (u (shiftU q k)) (u (shiftR q (shiftU q k))) ≠ 0 ∧
      ipair (u (shiftR q k)) (u (shiftU q (shiftR q k))) ≠ 0 := fun k =>
    ⟨(h k).1, (h k).2, (h (shiftU q k)).1, (h (shiftR q k)).2⟩
  have hXA : ∏ k : Fin q × Fin q, linkX q u k ≠ 0 :=
    Finset.prod_ne_zero_iff.mpr (fun k _ => linkX_ne_zero q u k (h k).1)
  have hYA : ∏ k : Fin q × Fin q, linkY q u k ≠ 0 :=
    Finset.prod_ne_zero_iff.mpr (fun k _ => linkY_ne_zero q u k (h k).2)
  have hprod1 : ∏ k : Fin q × Fin q, plaquette q u k = 1 := by
    have hXU : ∏ k : Fin q × Fin q, linkX q u (shiftU q k) = ∏ k : Fin q × Fin q, linkX q u k :=
      (shiftU_bijective q).prod_comp _
    have hYR : ∏ k : Fin q × Fin q, linkY q u (shiftR q k) = ∏ k : Fin q × Fin q, linkY q u k :=
      (shiftR_bijective q).prod_comp _
    have hA := Complex.mul_inv_cancel hXA
    have hB := Complex.mul_inv_cancel hYA
    simp only [plaquette, Finset.prod_mul_distrib, Finset.prod_inv_distrib]
    rw [hXU, hYR]
    rw [mul_assoc (∏ k : Fin q × Fin q, linkX q u k) (∏ k : Fin q × Fin q, linkY q u k)
        ((∏ k : Fin q × Fin q, linkX q u k)⁻¹),
      mul_comm (∏ k : Fin q × Fin q, linkY q u k)
        ((∏ k : Fin q × Fin q, linkX q u k)⁻¹),
      ← mul_assoc (∏ k : Fin q × Fin q, linkX q u k) ((∏ k : Fin q × Fin q, linkX q u k)⁻¹)
        (∏ k : Fin q × Fin q, linkY q u k), hA, one_mul]
    exact hB
  have habsprod : ∏ k : Fin q × Fin q, Complex.abs (plaquette q u k) = 1 :=
    Finset.prod_eq_one (fun k _ =>
      plaquette_unit q u k (h4 k).1 (h4 k).2.1 (h4 k).2.2.1 (h4 k).2.2.2)
  have hexpΘ : Complex.exp (Complex.ofReal Θ * Complex.I)
      = ∏ k : Fin q × Fin q, plaquette q u k := by
    have hsplit : Complex.ofReal Θ * Complex.I
        = ∑ k : Fin q × Fin q, Complex.ofReal (Complex.arg (plaquette q u k)) * Complex.I := by
      rw [hΘdef]
      have h1 : Complex.ofReal (∑ k : Fin q × Fin q, Complex.arg (plaquette q u k))
          = ∑ k : Fin q × Fin q, Complex.ofReal (Complex.arg (plaquette q u k)) :=
        Complex.ofReal_sum _ _
      rw [h1, Finset.sum_mul]
    rw [hsplit, Complex.exp_sum, Finset.prod_congr rfl (fun k _ =>
      exp_i_arg (plaquette q u k)
        (plaquette_ne_zero q u k (h4 k).1 (h4 k).2.1 (h4 k).2.2.1 (h4 k).2.2.2)),
      Finset.prod_div_distrib, ← Complex.ofReal_prod, habsprod, Complex.ofReal_one, div_one]
  have hexp1 : Complex.exp (Complex.ofReal Θ * Complex.I) = 1 := by rw [hexpΘ, hprod1]
  rw [Complex.exp_eq_one_iff] at hexp1
  obtain ⟨n, hn⟩ := hexp1
  rw [← mul_assoc (n : ℂ) ((2 : ℂ) * (Real.pi : ℂ)) Complex.I] at hn
  have hcanc : (n : ℂ) * ((2 : ℂ) * (Real.pi : ℂ)) = Complex.ofReal Θ :=
    mul_right_cancel₀ Complex.I_ne_zero hn.symm
  have hΘn : Θ = (n : ℝ) * (2 * Real.pi) := by
    have hΘshow : Θ = ∑ x : Fin q, ∑ y : Fin q, Complex.arg (plaquette q u (x, y)) := by
      rw [hΘdef, Fintype.sum_prod_type]
    have h6 := congrArg Complex.re hcanc
    simp only [Complex.mul_re, Complex.ofReal_re, Complex.int_cast_re,
      Complex.int_cast_im] at h6
    norm_num at h6
    rw [hΘshow]
    exact h6.symm
  refine ⟨n, ?_⟩
  have hpi : (2 : ℝ) * Real.pi ≠ 0 := by positivity
  simp only [latticeChern]
  rw [← Finset.sum_div, ← hΘdef, hΘn, mul_comm (n : ℝ) (2 * Real.pi)]
  exact mul_div_cancel_left ((n : ℝ)) hpi

/-! ### Section 4: the Berry phase of an explicit two-level family -/

/-- The two-level family on the Bloch circle of polar angle `θ` and azimuth
`φ`: `u θ φ = (sin(θ/2)·exp(-iφ), cos(θ/2))`. -/
noncomputable def u (θ φ : ℝ) : ℂ × ℂ :=
  ((Real.sin (θ / 2) : ℝ) * Complex.exp ((-φ) * Complex.I), (Real.cos (θ / 2) : ℝ))

/-- The `φ`-derivative pair of the family: the pair of the derivatives of the
two components. -/
noncomputable def du (θ φ : ℝ) : ℂ × ℂ :=
  (deriv (fun ψ : ℝ => (u θ ψ).1) φ, deriv (fun ψ : ℝ => (u θ ψ).2) φ)

/-- The first component of the `φ`-derivative pair is the explicitly computed
derivative of the oscillating component. -/
theorem du_first (θ φ : ℝ) :
    (du θ φ).1
      = (Real.sin (θ / 2) : ℝ) * Complex.exp ((-φ) * Complex.I) * (-Complex.I) := by
  have hpt : ∀ ψ : ℝ, (-((ψ : ℝ) : ℂ)) * Complex.I
      = -(((ψ : ℝ) : ℂ) * Complex.I) := by
    intro ψ; rw [neg_mul]
  have hfun : (fun ψ : ℝ => (-((ψ : ℝ) : ℂ)) * Complex.I)
      = (fun ψ : ℝ => -(((ψ : ℝ) : ℂ) * Complex.I)) := funext hpt
  have hinner : HasDerivAt (fun ψ : ℝ => (-((ψ : ℝ) : ℂ)) * Complex.I)
      (-(Complex.ofRealCLM (1 : ℝ) * Complex.I)) φ := by
    rw [hfun]
    exact ((ContinuousLinearMap.hasDerivAt (e := Complex.ofRealCLM) (x := φ)).mul_const
      Complex.I).neg
  have hone : Complex.ofRealCLM (1 : ℝ) = (1 : ℂ) := by
    show Complex.ofReal (1 : ℝ) = (1 : ℂ)
    exact Complex.ofReal_one
  have hcomp := HasDerivAt.comp φ (Complex.hasDerivAt_exp ((-((φ : ℝ) : ℂ)) * Complex.I)) hinner
  rw [hone, one_mul] at hcomp
  rw [Function.comp_def] at hcomp
  show deriv (fun ψ : ℝ => ((Real.sin (θ / 2) : ℝ) : ℂ) * Complex.exp ((-((ψ : ℝ) : ℂ)) * Complex.I)) φ
    = ((Real.sin (θ / 2) : ℝ) : ℂ) * Complex.exp ((-φ) * Complex.I) * (-Complex.I)
  rw [(hcomp.const_mul ((Real.sin (θ / 2) : ℝ) : ℂ)).deriv]
  ring

/-- The second component of the `φ`-derivative pair vanishes: the second
component of the family is constant in `φ`. -/
theorem du_second (θ φ : ℝ) : (du θ φ).2 = 0 := by
  show deriv (fun ψ : ℝ => ((Real.cos (θ / 2) : ℝ) : ℂ)) φ = 0
  exact (hasDerivAt_const φ _).deriv

/-- The Berry-connection integrand of the family is the constant
`-(sin(θ/2))²`: the gauge term `conj(u₁)·du₁` contributes `im (-i·sin²(θ/2))`
and the second component contributes nothing. -/
theorem berryIntegrand_const (hθ : 0 < θ) (hθ2 : θ < Real.pi) (φ : ℝ) :
    Complex.im (ipair (u θ φ) (du θ φ)) = -(Real.sin (θ / 2)) ^ 2 := by
  obtain ⟨_, _⟩ := And.intro hθ hθ2
  have hconj : (starRingEnd ℂ) (Complex.exp ((-φ : ℝ) * Complex.I))
      = Complex.exp ((φ : ℝ) * Complex.I) := by
    refine Complex.ext ?_ ?_
    · rw [Complex.conj_re, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_re,
        Real.cos_neg]
    · rw [Complex.conj_im, Complex.exp_ofReal_mul_I_im, Complex.exp_ofReal_mul_I_im,
        Real.sin_neg]
      ring
  have hunit : Complex.exp ((φ : ℝ) * Complex.I)
      * Complex.exp ((-φ : ℝ) * Complex.I) = 1 := by
    rw [← Complex.exp_add, Complex.ofReal_neg, neg_mul, add_neg_self, Complex.exp_zero]
  simp only [ipair, u]
  rw [du_first, du_second]
  simp only [map_mul, star_mul, Complex.conj_ofReal, mul_zero, add_zero]
  rw [← Complex.ofReal_neg, hconj]
  have h2 : ((Real.sin (θ / 2) : ℝ) : ℂ) * Complex.exp ((φ : ℝ) * Complex.I) *
      (((Real.sin (θ / 2) : ℝ) : ℂ) * Complex.exp ((-φ : ℝ) * Complex.I)
        * (-Complex.I))
      = -(((Real.sin (θ / 2) : ℝ) : ℂ) * ((Real.sin (θ / 2) : ℝ) : ℂ) * Complex.I) := by
    calc ((Real.sin (θ / 2) : ℝ) : ℂ) * Complex.exp ((φ : ℝ) * Complex.I) *
        (((Real.sin (θ / 2) : ℝ) : ℂ) * Complex.exp ((-φ : ℝ) * Complex.I)
          * (-Complex.I))
        = ((Real.sin (θ / 2) : ℝ) : ℂ) * ((Complex.exp ((φ : ℝ) * Complex.I) *
          Complex.exp ((-φ : ℝ) * Complex.I)) *
          (((Real.sin (θ / 2) : ℝ) : ℂ) * (-Complex.I))) := by
          ring
      _ = ((Real.sin (θ / 2) : ℝ) : ℂ) * (1 * (((Real.sin (θ / 2) : ℝ) : ℂ) * (-Complex.I))) := by
          rw [hunit]
      _ = -(((Real.sin (θ / 2) : ℝ) : ℂ) * ((Real.sin (θ / 2) : ℝ) : ℂ) * Complex.I) := by
          ring
  rw [h2]
  simp only [Complex.neg_im, Complex.mul_im, Complex.mul_re, Complex.ofReal_re,
    Complex.ofReal_im, Complex.I_re, Complex.I_im]
  ring

/-- The Berry phase of the two-level family over one period: integrating the
constant connection integrand over `0 .. 2π` gives
`γ = -2π·sin²(θ/2)`. -/
theorem berryPhase (hθ : 0 < θ) (hθ2 : θ < Real.pi) :
    ∫ φ in (0)..(2 * Real.pi), Complex.im (ipair (u θ φ) (du θ φ))
      = -(2 * Real.pi) * (Real.sin (θ / 2)) ^ 2 := by
  rw [intervalIntegral.integral_congr (fun φ _ => berryIntegrand_const hθ hθ2 φ),
    intervalIntegral.integral_const, sub_zero, smul_eq_mul]
  ring

/-- The same Berry phase in the elementary form `γ = π·(cos θ - 1)`. -/
theorem berryPhase' (hθ : 0 < θ) (hθ2 : θ < Real.pi) :
    ∫ φ in (0)..(2 * Real.pi), Complex.im (ipair (u θ φ) (du θ φ))
      = Real.pi * (Real.cos θ - 1) := by
  rw [berryPhase hθ hθ2]
  have hsq : (Real.sin (θ / 2)) ^ 2 = (1 - Real.cos θ) / 2 := by
    have h1 := Real.sin_sq_eq_half_sub (θ / 2)
    have h2 : (2 : ℝ) * (θ / 2) = θ := by ring
    rw [h1, h2]
    ring
  rw [hsq]
  ring

/-! ### Section 5: the TKNN Diophantine equation -/

/-- The centered half-open window of `q` consecutive integers: `t` lies in
`[-⌊(q-1)/2⌋, ⌊q/2⌋]`; this window has exactly `q` integers, one per residue
class modulo `q`. -/
def tknnWindow (t : ℤ) (q : ℕ) : Prop :=
  -(((q - 1) / 2 : ℕ) : ℤ) ≤ t ∧ t ≤ ((q / 2 : ℕ) : ℤ)

/-- The two halves of the window sum to `q - 1`: the window is exactly
`q` integers wide. -/
theorem window_span (q : ℕ) (hq : 0 < q) :
    ((q / 2 : ℕ) : ℤ) + (((q - 1) / 2 : ℕ) : ℤ) = ((q - 1 : ℕ) : ℤ) := by
  have hnat : q / 2 + (q - 1) / 2 = q - 1 := by omega
  rw [← Int.natCast_add, hnat]

/-- Every residue class modulo `q` has exactly one representative in the
window: shifting the residue `t₀ ∈ [0, q)` down by `q` when it exceeds
`⌊q/2⌋` lands in the window. -/
theorem tknn_window_shift (q : ℕ) (hq : 0 < q) (t₀ : ℤ) (hlo : 0 ≤ t₀)
    (hhi : t₀ < (q : ℤ)) :
    tknnWindow (if t₀ ≤ ((q / 2 : ℕ) : ℤ) then t₀ else t₀ - (q : ℤ)) q := by
  split_ifs with hif
  · exact ⟨by omega, hif⟩
  · exact ⟨by omega, by omega⟩

/-- **Existence of the TKNN solution.** For coprime `p, q` with `0 < p < q`
and a gap label `r < q`, there are integers `s, t` with `r = q·s - p·t` and
`t` in the centered window: take `t` to be the window representative of
`-(r·A) mod q`, where `A = Int.gcdA p q` is the Bezout coefficient with
`p·A + q·B = 1` (so `p·A ≡ 1 mod q`); then `q ∣ p·t + r` with explicit
witness `r·B`, and `s` is the quotient. -/
theorem tknn_exist (p q r : ℕ) (hp : 0 < p) (hpq : p < q) (hcop : Nat.Coprime p q)
    (_hr : r < q) : ∃ s t : ℤ, ((r : ℤ) = (q : ℤ) * s - (p : ℤ) * t) ∧ tknnWindow t q := by
  have hqpos : 0 < q := lt_of_lt_of_le hp (Nat.le_of_lt hpq)
  have hqzi : 0 < (q : ℤ) := by omega
  have hbez := Int.gcd_eq_gcd_ab ((p : ℤ)) ((q : ℤ))
  have hgcd1 : Int.gcd (p : ℤ) (q : ℤ) = 1 := by
    rw [Int.coe_nat_gcd]
    exact_mod_cast hcop
  rw [hgcd1] at hbez
  have h1sub : (1 : ℤ) - (p : ℤ) * Int.gcdA (p : ℤ) (q : ℤ)
      = (q : ℤ) * Int.gcdB (p : ℤ) (q : ℤ) := by linear_combination hbez
  have hdvd0 : ((q : ℤ)) ∣ ((p : ℤ)) * (-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) + (r : ℤ) := by
    refine ⟨(r : ℤ) * Int.gcdB (p : ℤ) (q : ℤ), ?_⟩
    calc ((p : ℤ)) * (-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) + (r : ℤ)
        = (r : ℤ) * ((1 : ℤ) - (p : ℤ) * Int.gcdA (p : ℤ) (q : ℤ)) := by ring
      _ = (r : ℤ) * ((q : ℤ) * Int.gcdB (p : ℤ) (q : ℤ)) := by rw [h1sub]
      _ = (q : ℤ) * ((r : ℤ) * Int.gcdB (p : ℤ) (q : ℤ)) := by ring
  obtain ⟨k, hk⟩ := hdvd0
  have hmod : ((-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) % (q : ℤ))
      - (-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ)))
      = (q : ℤ) * (-((-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) / (q : ℤ))) := by
    rw [Int.emod_def]; ring
  have hdvd1 : ((q : ℤ)) ∣ ((p : ℤ)) * ((-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) % (q : ℤ)) + (r : ℤ) := by
    refine ⟨(p : ℤ) * (-((-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) / (q : ℤ))) + k, ?_⟩
    linear_combination (norm := ring_nf) hmod * (p : ℤ) + hk
  have hrepr : ∃ t : ℤ, tknnWindow t q ∧ (t - ((-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ)))
      % (q : ℤ)) = 0 ∨ t - ((-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) % (q : ℤ)) = -((q : ℤ))) := by
    refine ⟨if ((-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) % (q : ℤ)) ≤ ((q / 2 : ℕ) : ℤ)
      then ((-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) % (q : ℤ))
      else ((-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) % (q : ℤ)) - (q : ℤ), ?_, ?_⟩
    · exact tknn_window_shift q hqpos _ (Int.emod_nonneg _ (by positivity))
        (Int.emod_lt_of_pos _ hqzi)
    · split_ifs <;> simp
  obtain ⟨t, htw, hteq⟩ := hrepr
  have hdvd2 : ((q : ℤ)) ∣ ((p : ℤ)) * t + (r : ℤ) := by
    have h3 : ((p : ℤ)) * t + (r : ℤ)
        = (((p : ℤ)) * (((-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) % (q : ℤ))) + (r : ℤ))
          + (p : ℤ) * (t - ((-((r : ℤ) * Int.gcdA (p : ℤ) (q : ℤ))) % (q : ℤ))) := by ring
    rcases hteq with h0 | hnegq
    · rw [h3, h0, mul_zero, add_zero]; exact hdvd1
    · obtain ⟨m, hm⟩ := hdvd1
      refine ⟨m - (p : ℤ), ?_⟩
      rw [h3, hnegq, mul_sub, hm]
      ring
  obtain ⟨s, hs⟩ := hdvd2
  refine ⟨s, t, ?_, htw⟩
  linarith

/-- **Uniqueness of the TKNN solution.** Two integer solutions `(s, t)` and
`(s', t')` of `r = q·s - p·t` with both `t` and `t'` in the centered window
coincide: subtracting the equations gives `q·(s - s') = p·(t - t')`, hence
`q ∣ t - t'` (Bezout), and the window is strictly less than `q` wide, so
`t = t'` and then `s = s'`. -/
theorem tknn_unique (p q r : ℕ) (hp : 0 < p) (hpq : p < q) (hcop : Nat.Coprime p q)
    (_hr : r < q) (s t s' t' : ℤ) (h1 : ((r : ℤ)) = (q : ℤ) * s - (p : ℤ) * t)
    (h2 : tknnWindow t q) (h3 : ((r : ℤ)) = (q : ℤ) * s' - (p : ℤ) * t')
    (h4 : tknnWindow t' q) : s = s' ∧ t = t' := by
  have hqpos : 0 < q := lt_of_lt_of_le hp (Nat.le_of_lt hpq)
  obtain ⟨hlo1, hhi1⟩ := h2
  obtain ⟨hlo2, hhi2⟩ := h4
  have hdvd : ((q : ℤ)) ∣ (t - t') := by
    refine Int.dvd_of_dvd_mul_right_of_gcd_one
      (⟨s - s', ?_⟩ : ((q : ℤ)) ∣ ((p : ℤ)) * (t - t')) ?_
    · have e0 : ((q : ℤ)) * s - ((p : ℤ)) * t = ((q : ℤ)) * s' - ((p : ℤ)) * t' :=
        h1.symm.trans h3
      have e : ((q : ℤ)) * s - ((q : ℤ)) * s' = ((p : ℤ)) * t - ((p : ℤ)) * t' := by
        linear_combination (norm := ring_nf) e0
      have ex1 : ((q : ℤ)) * (s - s') = ((q : ℤ)) * s - ((q : ℤ)) * s' := by ring
      have ex2 : ((p : ℤ)) * (t - t') = ((p : ℤ)) * t - ((p : ℤ)) * t' := by ring
      exact ex2.trans (e.symm.trans ex1.symm)
    · rw [Int.coe_nat_gcd, Nat.gcd_comm]; exact hcop
  obtain ⟨m, hm⟩ := hdvd
  have hm0 : m = 0 := by
    by_contra hne
    have habs1 : |t - t'| = (q : ℤ) * |m| := by
      rw [hm, abs_mul, abs_of_nonneg (by omega)]
    have habs2 : |t - t'| ≤ (((q - 1 : ℕ) : ℤ)) := by
      have hsplit : q / 2 + (q - 1) / 2 = q - 1 := by omega
      have hsplitZ : ((q / 2 : ℕ) : ℤ) + (((q - 1 : ℕ) / 2 : ℕ) : ℤ)
          = ((q - 1 : ℕ) : ℤ) := by exact_mod_cast hsplit
      rw [abs_le]
      constructor
      · linarith
      · linarith
    have hq1 : ((q : ℤ)) ≤ ((q : ℤ)) * |m| := by
      calc (q : ℤ) = (q : ℤ) * 1 := (mul_one _).symm
        _ ≤ (q : ℤ) * |m| := mul_le_mul_of_nonneg_left (Int.one_le_abs hne) (by omega)
    have h9 : ((q : ℤ)) * |m| ≤ ((q - 1 : ℕ) : ℤ) := by
      rw [← habs1]
      exact habs2
    have h10 : ((q : ℤ)) ≤ ((q - 1 : ℕ) : ℤ) := hq1.trans h9
    omega
  rw [hm0, mul_zero] at hm
  have htt : t = t' := by omega
  refine ⟨?_, htt⟩
  have hq : ((q : ℤ)) * (s - s') = ((p : ℤ)) * (t - t') := by
    have e0 : ((q : ℤ)) * s - ((p : ℤ)) * t = ((q : ℤ)) * s' - ((p : ℤ)) * t' :=
      h1.symm.trans h3
    have e : ((q : ℤ)) * s - ((q : ℤ)) * s' = ((p : ℤ)) * t - ((p : ℤ)) * t' := by
      linear_combination (norm := ring_nf) e0
    have ex1 : ((q : ℤ)) * (s - s') = ((q : ℤ)) * s - ((q : ℤ)) * s' := by ring
    have ex2 : ((p : ℤ)) * (t - t') = ((p : ℤ)) * t - ((p : ℤ)) * t' := by ring
    exact ex1.trans (e.trans ex2.symm)
  rw [htt, sub_self, mul_zero, mul_sub] at hq
  have hqz : ((q : ℤ)) * s = ((q : ℤ)) * s' := by linarith
  exact mul_left_cancel₀ (by omega) hqz

/-- **Hall conductance bound.** The TKNN conductance `σ = t/q` satisfies
`|σ| ≤ 1/2` whenever `t` lies in the centered window: the window forces
`|t| ≤ ⌊q/2⌋ ≤ q/2`. -/
theorem tknn_conductance (q : ℕ) (hq : 0 < q) (t : ℤ) (h : tknnWindow t q) :
    |((t : ℝ) / (q : ℝ))| ≤ 1 / 2 := by
  obtain ⟨hlo, hhi⟩ := h
  have hsplit : q / 2 + (q - 1) / 2 = q - 1 := by omega
  have hle : (q - 1) / 2 ≤ q / 2 := by omega
  have h2c : (((q - 1 : ℕ) / 2 : ℕ) : ℤ) ≤ ((q / 2 : ℕ) : ℤ) := by exact_mod_cast hle
  have habsz : |t| ≤ ((q / 2 : ℕ) : ℤ) := by
    rw [abs_le]
    constructor
    · linarith
    · exact hhi
  have hqR : (0 : ℝ) < (q : ℝ) := by exact_mod_cast hq
  have habsR : |(t : ℝ)| ≤ ((q / 2 : ℕ) : ℝ) := by
    rw [← Int.cast_abs]
    exact Int.cast_le.mpr habsz
  have h2m : (2 : ℝ) * ((q / 2 : ℕ) : ℝ) ≤ (q : ℝ) := by
    have hnat : 2 * (q / 2 : ℕ) ≤ q := by omega
    have hnatR : (2 : ℝ) * ((q / 2 : ℕ) : ℝ) ≤ ((q : ℕ) : ℝ) := by exact_mod_cast hnat
    push_cast
    linarith
  rw [abs_div, abs_of_nonneg (le_of_lt hqR), div_le_iff hqR]
  linarith

/-! ### Axiom footprint -/

#print axioms shiftR_bijective
#print axioms shiftU_bijective
#print axioms shiftR_shiftU_comm
#print axioms plaquetteProd_eq
#print axioms plaquetteProd_indep
#print axioms abFringe
#print axioms latticeChern_is_integer
#print axioms berryPhase
#print axioms berryPhase'
#print axioms tknn_exist
#print axioms tknn_unique
#print axioms tknn_conductance

end TrivortexN.QTop
