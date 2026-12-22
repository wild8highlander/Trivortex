<!-- SPDX-FileCopyrightText: 2026 Isaev Iskhak Khamzatovich -->
<!-- SPDX-License-Identifier: LicenseRef-Proprietary-Wild8Highlander-1.0 -->

# Auditor's map — Lean 4 verification (`Trivortex.lean`)

This page is the entry point for an independent reviewer. It states,
claim by claim, **what is proved, what is computed, and what is only
recorded**, where the proof lives, and how to reproduce every check.
It was added in response to a specific critique (gap between Theorem 3.1
and `KirchhoffSol`; ports presented as multiplicity; non-blocking CI and
closed license vs. auditability; one large file) — §9 maps each point of
that critique to the change that answers it.

## 1. Reproduce everything (three commands)

```bash
# 1. pinned toolchain (elan reads lean-toolchain: Lean v4.6.0)
curl https://elan.lean-lang.org/elan-init.sh -sSf | sh -s -- -y
# 2. pinned Mathlib oleans (tag v4.6.0) + build
cd verification/lean4 && lake exe cache get && lake build
# 3. the full gate, exactly as CI runs it
bash tools/ci_gate.sh
```

Expected: build succeeds with **no warnings and no errors** (the gate
treats any `warning:` as failure), every `#print axioms` footprint
(177 statements) closes on exactly
`[propext, Classical.choice, Quot.sound]`, `grep -c sorry` /
`grep -c '^axiom '` on `Trivortex.lean` both read `0`, and the statement
index regenerates byte-identically:

```bash
python3 ../notes/make_statement_index.py   # then: git diff --exit-code -- docs/STATEMENTS.md
```

Docker equivalent (pinned image, builds at image-build time):
`docker build -t trivortex-lean verification/docker/lean4`.

## 2. What `KirchhoffSol` assumes — no hidden narrowing

`KirchhoffSol g1 g2 g3` (§5) is a structure with six trajectory fields
and nine proof fields. Verbatim obligations:

| Field | Obligation | Reading |
|---|---|---|
| `x1,y1,x2,y2,x3,y3 : ℝ → ℝ` | the six coordinate functions | arbitrary functions — no regularity is *assumed* beyond the derivative fields |
| `hx1 … hy3` | `∀ t, HasDerivAt (xᵢ) (kxᵢ …) t` (and `y`) | the trajectory satisfies the Kirchhoff ODE at **every** `t`, with derivative literally equal to the field `kx/ky` |
| `hd12, hd13, hd23` | `∀ t, d2 … ≠ 0` | no two vortices ever collide, so the field denominators are legitimate |

That is the entire hypothesis load. Notes for the auditor:

- Circulations `g1,g2,g3` range over all of `ℝ` (zero and negative
  values included); individual theorems add `g ≠ 0`, `G ≠ 0` etc.
  explicitly where needed — the §11 non-solution theorem, for instance,
  is stated for equal circulations `g ≠ 0`, no more, no less.
- `HasDerivAt … ∀ t` is *stronger* than the almost-everywhere notion in
  most textbooks; nothing is quotiented away.
- `ToleranceBands` (§4) is a data record of the framework's numeric
  tolerance numbers, never a hypothesis of a dynamical theorem.
- Package hygiene: `lakefile.lean` sets `autoImplicit false` (no phantom
  hypotheses from unbound identifiers); the only imports are
  `Mathlib.Tactic`, `Mathlib.Analysis.SpecialFunctions.Sqrt`,
  `Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv`.
- The seal (`seal/manifest.json`, SHA-256 of every theorem statement)
  freezes all 341 theorem statements; weakening any statement silently
  fails `seal_check.py --check`. Updates are explicit (`--update`) and
  visible in review diffs.

## 3. Section map (§1–§11)

| § | Content | Status of its claims |
|---|---|---|
| §1 | Theorem 3.1 closed form: `omega, eps, rClosed, thetaClosed` | **Kinematics proved:** 2π/3 separation, periodicity, positivity for `π·ln2 < C` (`rClosed_pos`). No claim that the breathing form solves Kirchhoff — that is §11's question. |
| §2 | Chaplygin combination `r²θ̇ − q·r` | Algebraic shape proved (`chaplygin_shape`, `gauge_inverse`). Conservation of `C_Ch(t)` along any dynamics is **not** claimed anywhere; its oscillation is recorded as a diagnostic in the ladder. |
| §3 | Vortex integrals `H,P,Q,I`; equilateral anchors | Definitions + exact anchor values proved. |
| §4 | Lagrange frequency `3Γ/(2πa²)`; tolerance bands | Specification data. |
| §5 | Kirchhoff system `kx/ky`, `KirchhoffSol`; conservation | **Proved for every `KirchhoffSol`:** `P,Q,I,H` constant (`*_kirchhoff_conserved`). |
| §6 | Lagrange equilateral solution | **Proved solution:** `lagrangeSol` is a `KirchhoffSol` at exactly `ω = 3Γ/(2πa²)`; anchors hold ∀t. |
| §7 | Complete triangle theory (forcing, period, scaling, distances) | Proved (classical rigid-triangle theory). |
| §8 | Linear stability of the Lagrange triangle (rotating frame) | Proved: six eigenmodes certified against the true field; no exponential growth (Thomson). |
| §9 | Nonlinear continuation; bifurcation at `Π = Γ₁Γ₂+Γ₂Γ₃+Γ₃Γ₁ = 0` | Proved: branch continues for arbitrary circulations (`s9_rel_eq`); instability across `Π = 0`. |
| §10 | Lyapunov stability via H/I; collinear bifurcations | Proved: coercive certificate + in-time bound; pitchfork triple root; both rational asymmetric equilibria. |
| §11 | **Theorem 3.1 ↔ KirchhoffSol boundary** | **Proved both ways:** rigid polar form `polarKirchhoffSol` *is* a `KirchhoffSol`; breathing form is *not* (`breath_not_kirchhoffSol`, via `breathH_half_lt_zero`), although it preserves `P,Q,I` (`breath_P/Q/I`). |

## 4. Claim map — headline claims and where each stands

| Claim | Status | Where |
|---|---|---|
| Angular separation exactly `2π/3` | **Proved** (kinematics) | Lean §1 `theta_separation`; ladder V1 (numeric) |
| Periodicity `T_r = 2π/ω` | **Proved** (kinematics) | Lean §1 `r_periodic`, `theta_periodic`; V1 |
| Radii positive ∀t | **Proved in regime** `C_Ch > π·ln 2` | Lean §1 `rClosed_pos`. Canonical `C_Ch = 1` is outside this regime (ε ≈ 2.668 > 1) — float pins only |
| Breathing form has constant `P, Q, I` | **Proved** | Lean §11 `breath_P`, `breath_Q`, `breath_I` |
| Breathing form is a Kirchhoff solution | **Disproved** (equal `Γ ≠ 0`, `C_Ch > π·ln 2`, `T > 0`; strengthened to *all* `Γ₁, Γ₂, Γ₃` in `breath_not_kirchhoffSol_any`) | Lean §11 `breath_not_kirchhoffSol` via `breathH_half_lt_zero`; sharp form via `P`/`Q` at the third-period shift (exact gap `27ε³/2`) |
| Rigid triangle is a Kirchhoff solution at `ω = 3Γ/(2πa²)` | **Proved** | Lean §6 `lagrangeSol`, §9 `s9_rel_eq`, §11 `polarKirchhoffSol`; ladder V2 (numeric) |
| `H,P,Q,I` conserved along Kirchhoff trajectories | **Proved** | Lean §5; ladder V3/V4 (numeric) |
| Linear (Thomson) stability at `N = 3` | **Proved** | Lean §8 |
| Nonlinear Lyapunov stability via H/I | **Proved** | Lean §10 `s10_lyapunov_stab` |
| Collinear pitchfork at `γ = −5/4`, degenerate `γ = −1, −2`, second asymmetric RE | **Proved** | Lean §10.2–§10.3 |
| `C_Ch(t)` is a conserved quantity of the dynamics | **Not claimed** (diagnostic) | §2 proves only its algebraic shape; oscillation recorded by the ladder (document §6) |
| Berry phases / Chern numbers / spectral statistics of the core document | **Outside this folder** | Numeric/document-level claims; no Lean proof is asserted for them here |

## 5. The other ports — what each one actually establishes

All ports mirror the same statement layer (`verify.py` @ `557bff8`), so
agreement between them checks transcription of shared statements. It is
**not** eight independent verifications of the dynamics, and this folder
does not present it as such.

| Port | Artifact | Proves | Computes | CI lane |
|---|---|---|---|---|
| Python ladder (M0) | `trivortex/python/verify.py` | — | V1–V4 numeric checks + JSON protocol (the original every port mirrors) | blocking in `ci.yml` (quick preset + pytest guard) |
| Lean 4 (M1+) | `Trivortex.lean` §1–§11 | §1 kinematics, §5 conservation, §6–§10 classical theory, §11 boundary | — | **blocking** (`verification-lean.yml`, `lean-verify.yml`) |
| Coq (M1) | `Trivortex.v` | §1 kinematics + §3 anchors (statement layer) | — | non-blocking (ports contract) |
| Isabelle (M2) | `Trivortex.thy` (+ optional SMT) | §1 kinematics + anchors; tolerance bands as decidable record | — | non-blocking |
| Agda (M2) | `Trivortex.agda` | constructive C3 lattice arithmetic; periodicity rests on **two declared postulates** (cosine atom + period) — stated in its header | — | non-blocking |
| Rust (M1) | `verification/rust` | — | float twin of the ladder, pinned references | non-blocking |
| C++ (M3) | `verification/cpp` | — | compiled twin + CTest guard | non-blocking |
| Haskell (M3) | `verification/haskell` | — (anchors by exact computation over ℚ(√3)) | dual-ladder re-measurement | non-blocking |

## 6. CI lanes — what blocks `main`

| Workflow | Blocking? | Enforces |
|---|---|---|
| `verification-lean.yml` | **Yes** | full `ci_gate.sh` on any `verification/lean4/**` change: imports → build+axioms (warning = fail) → seal → lint → bridge |
| `lean-verify.yml` | **Yes** | pinned build + axiom-footprint guard + statement-index freshness |
| `ci.yml` (repo root) | **Yes** | syntax checks, Python ladder (quick), pytest guards |
| `verification-ports.yml` | No (by contract) | 8 port jobs incl. `formal-lean4`, the Docker-route duplicate of the Lean gate. Promotion rule (framework §10): a port flips to blocking after three consecutive green days |

The non-blocking status of the ports workflow is a property of the
*ports contract*, not of the Lean certificate, which the two dedicated
workflows above enforce unconditionally.

## 7. Gates inside `verification/lean4/tools/`

- `check_imports.py` — single-root-module contract (exactly
  `Trivortex.lean`), pinned toolchain/Mathlib tag.
- `axioms_gate.py` — full compile; any warning fails; every printed
  footprint must be exactly the classical triad; counts prints vs
  directives; bans `sorry`/`axiom`/`native_decide`/`unsafe`.
- `seal_check.py` — statement-seal hashes (§2 above).
- `lint_conventions.py` — naming conventions + docstring ratchet
  (coverage may only rise; raising the baseline is an explicit,
  review-visible `--update-baseline`).
- `export_verified_params.py --check` — the bridge constants exported
  to `trivortex_master` still match the sealed statements.
- `../notes/make_statement_index.py` — deterministic (date-free)
  regeneration of `docs/STATEMENTS.md`; freshness is a blocking diff
  in `lean-verify.yml`.

## 8. License and audit rights

The Work is proprietary under IPL-RP-1.0 (`LICENSE.md`, repository
root). The narrow exception in [`../LICENSE-AUDIT.md`](../LICENSE-AUDIT.md)
permits anyone to copy, build and run `verification/` solely to
reproduce and audit the proofs, and to publish audit results with
attribution. It grants no redistribution, commercial or AI/ML-training
rights.

## 9. Critique → resolution crosswalk

| Critique (as received) | Resolution in this tree |
|---|---|
| Theorem 3.1 presented as central, but not joined to `KirchhoffSol` as a solution of the classical equations | **Joined — in both directions, as theorems (§11).** Rigid face: `polarKirchhoffSol` (identifies with `lagrangeSol`). Breathing face: `breath_not_kirchhoffSol` proves it is *not* a Kirchhoff solution (equal `Γ ≠ 0`), via the exact `H` obstruction `breathH_half_lt_zero`; `breath_P/Q/I` record what it does preserve. Root README §4, this README, and `theorem-3-1.html` rewritten to state the boundary instead of implying solutionhood; false "equilateral/rigid" wording for the breathing case removed. |
| "Eight-language choir" as a showcase of scale, ports mirroring the same objects | **Reframed honestly.** §5 above maps each port to what it proves/computes; READMEs now state multiplicity = transcription cross-check over one statement layer, not independence and not peer review. No claim of external review is made. |
| Closed license (IPL-RP-1.0) limits reproducible audit | **Audit exception added** (`LICENSE-AUDIT.md`): copy/build/run `verification/` for reproduction and audit is expressly permitted; the proprietary terms otherwise stand. |
| Lean CI non-blocking (`formal-lean4` in ports workflow) | **Was already two-lane; now documented as such and tightened.** Blocking gates `verification-lean.yml` + `lean-verify.yml` are the certificate (READMEs pointed at the non-blocking duplicate — corrected). The one soft step found — statement-index freshness in `lean-verify.yml` (warning-only, wrong path) — is now blocking with a correct path, and the generator is date-free so the diff is a true content check. Ports remain non-blocking under the framework's three-green-days promotion rule, stated openly in §6. |
| One 6,589-line file; structures/hypotheses not auditable in isolation | **Audit surface added without breaking the seal:** this map (structure fields verbatim in §2, section map §3, claim map §4), the regenerated `docs/STATEMENTS.md` index, and the seal itself. The single-file shape is itself enforced by `check_imports.py` (one-root contract); a modular split would be a deliberate gate-contract change, recorded here as a limitation rather than disguised. |

## 9a. Pre-existing gate failures found on `main` — disclosure

Auditing the tree on 2026-12-22 found that several gates were already
red on `main` *before* the §11 work (verified by recompiling the
unmodified file). What failed and what was done:

- **Two proofs in §10.3 did not elaborate** (`s10_col_count_neg1`,
  `s10_col_count_neg2`): the `mul_eq_zero` case splits were ordered for
  the wrong association, so the two theorems elaborated only with
  `sorryAx` despite "175/175 clean" documentation. The case splits are
  now corrected; the statements are unchanged.
- **Seventy-two `linter.unusedVariables` warnings** (renaming
  opportunity only — e.g. unused `g1/g2/g3` in `kx1`/`ky1`) made the
  axioms gate fail under its any-warning rule. The flagged binders are
  now named `_`-prefixed; no statement or proof term changed.
- **The seal was stale** (305 sealed statements vs 340 in source, 46
  diffs, including 35 statements from §§9–10 that were never sealed).
  The seal was regenerated explicitly (`seal_check.py --update`) and
  now passes `--check`; the diff is visible in review.
- **A second root-level module** (`Trivortex_audit.lean`, a statement
  layer without proofs) broke the one-root contract in
  `check_imports.py`. It is **moved, unchanged, to
  `docs/audit/Trivortex_audit.lean`** — still readable, no longer a
  package root module.

With these repairs, `tools/ci_gate.sh` is green end-to-end (see §7),
the full file elaborates with zero errors and zero warnings, and all
177 `#print axioms` resolve to
`[propext, Classical.choice, Quot.sound]` with no `sorryAx`.

## 10. Residual limitations (stated, not hidden)

- **Single file.** `Trivortex.lean` is one module by gate contract
  (`check_imports.py`); navigation aids are the statement index, the
  seal list (`seal_check.py --list`), and §3 above. Splitting into
  modules requires amending that contract — a future, explicit change.
- **Old pin.** Lean v4.6.0 + Mathlib v4.6.0 (2024) is a deliberate
  reproducibility pin; proofs use long-stable API only, so an upgrade
  should be mechanical, but it is unverified until run.
- **No external peer review is claimed.** The gates above make the
  *internal* claims machine-checkable; scientific acceptance rests on
  the usual literature process, which this repository does not simulate
  by counting languages.
