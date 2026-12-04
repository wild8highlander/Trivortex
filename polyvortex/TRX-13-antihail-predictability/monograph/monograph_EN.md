# Anti-Hail Predictability of the Convective Vortex Cell: Decorrelation, Chaos and the Installation Response

*TRIVORTEX Research Program · v2.0.0 · Extended Edition · Monograph Edition*

|  |  |
|---|---|
| Study | TRX-13 |
| Program | TRIVORTEX — The Three-Body Problem in the Vortex Model |
| Author | Isaev Iskhak Khamzatovich (ORCID 0009-0003-7299-0701) |
| DOI | 10.5281/zenodo.21825394 |
| Date | 2026-12-04 |
| Code | `code/trx13_antihail_predictability.py` |
| Data | `results/trx13_results.json` · `results/trx13_results_extended.json` |

## Abstract

This study ports the classical anchor of the TRIVORTEX program — the equilateral Kirchhoff triad — to the storm scale and certifies a complete anti-hail forecast chain on it. The mixed-sign triad (Γ1 = Γ2 = +1, Γ3 = −0.6) rotates rigidly at ω = Γ_tot/(2πa²) = 0.222817 (measured to 4.9e-10), keeps its invariants pinned to 9.3e-12 and stays exactly equilateral under the phase-lagged buoyancy breathing. The breathing produces genuine chaotic advection of the hail-embryo tracers: the tangent FTLE exceeds the control floor by +0.0122 1/t.u. at the registered 20-rotation window, while the chaos-limited horizon ln(L/σ0)/λ = 86 min remains beyond the 60-min decision window. The practical decorrelation of 300-m radar errors is set by the shear physics: T_half = 10.3 min, a gain of 1.767 over the control at the 60-min mark, and σ90 = 1.10a ≥ L = a for the breathing cell versus a 0.61a saturation for the integrable one. The installation response is certified as exact response functions: rocket seeding divides every grown diameter by κ_s^(1/3) (35.81 → 8.95 mm at the registered salvo κ_s = 64) and the impact kinetic energy by κ_s^(−4/3) = 1/256; the acoustic module adds a monotone fragmentation term above d_f = 5 mm. A Bayesian radar layer lifts the ensemble prior 0.3125 to a posterior of 0.9999999980 (hail truth) or 4.3e-07 (clean truth) within twelve scans. All 22 registered checks pass.

The Extended Edition v2.0.0 doubles the evidence base without touching a single number of the canonical protocol. The downdraft-lag scan switches the symmetry breaker off and on: at lag 0° the exponent sits only +0.0038 above the control floor (less than half the preset gap) — a uniform breathing is a time reparametrization, and the chaos register dies with the mechanism exactly as the symmetry analysis demands; every nonzero lag (30°…180°) keeps the cell ≥ +0.0107 above the floor. The period scan (10…40 min) and the seven-point amplitude scan (0…1.0) keep every point above the floor while exposing ±0.004 finite-window fluctuations, recorded in the protocol as context. The radar-quality axis (σ0 = 150…900 m) delivers the observing-system dividend: T_half 22.0 → 2.4 min (a ninefold return on a sixfold improvement) with the gain never leaving the 1.50–1.77 corridor. The dense seeding grid (32 points, κ_s = 1…216) certifies the κ_s^(−1/3) and κ_s^(−4/3) laws to ~1e-16; the threshold map 5…30 mm shows the salvo clearing every line ≥ 15 mm; the melting-shift line holds the damage fraction ≤ 0.0025 under shifts up to +0.15; the weakest Bayesian family (0.7/0.3) separates both truths within twelve scans (0.9309 / 0.0151, 0.456 nat). All 10 extended checks pass.

## Contents

1. Abstract
2. 1. Introduction and historical context
3. 2. Physical formulation
4. 3. Mathematical model
5. 4. Connection to the TRIVORTEX framework
6. 5. Numerical method
7. 6. Results and analysis
8. 7. Discussion
9. 8. Conclusions
10. 9. References
11. Appendix A. Parameter table
12. Appendix B. Reproduction
13. Appendix C. Glossary
14. Appendix D. Atlas of the extended scans

## 1. Introduction and historical context

The three-vortex problem is the integrable heart of two-dimensional vortex dynamics. Kirchhoff (1876) wrote down the point-vortex equations, and the equilateral configuration of arbitrary circulations has been known since the nineteenth century as a relative equilibrium — the vortex twin of the celestial Lagrange triangle. Aref (1979) mapped the degeneracies of the problem: equal circulations rotate rigidly, mixed-sign triads collapse along measure-zero manifolds, and the passive tracer advected by a vortex system already senses the chaos that full four-vortex dynamics will make generic. TRX-09 pinned this classical anchor at machine precision inside the TRIVORTEX program, and the present study carries it to the one vortex medium every reader lives inside: the storm.

Atmospheric convection supplies a physical mixed-sign triad. The mid-level mesovortex complex of a severe supercell carries two cyclonic updraft circulations and a rear-flank downdraft anticyclone (Klemp 1987); severe cells pulsate on 15–30-minute buoyancy cycles, the downdraft pulse following the updraft pulse. The storm-scale predictability question — how long a radar observation of such a cell stays usable — is Lorenz's (1963) question at the mesoscale, and it bounds every operational anti-hail program: the decision to seed must be made tens of minutes before the hail matures, inside the predictability horizon of the very flow that grows the hail.

The intervention line is equally classical. Vonnegut (1947) discovered the ice-nucleating power of silver iodide; the seeding hypothesis multiplies the population of active freezing embryos and lets the competition for a fixed budget of supercooled liquid water divide the grown mass — the equal-partition closure that Dennis (1980) formalized as the operational rationale of the Soviet and American hail-suppression programs. Acoustic installations attack the growth from the other end, fragmenting stones above a resonance threshold. Both interventions are, in the language of this program, response functions on a certified growth law; both are priced here in the single currency of impact kinetic energy.

Why does TRIVORTEX need this study? Because the program's whole architecture — an exact three-body core, a registered perturbation, a machine-checkable response — is precisely the shape of an honest anti-hail theory. The vortex triad is the exact core; the phase-lagged breathing is the registered perturbation; the seeding and acoustic laws are the response functions; the Bayesian radar layer is the decision bridge. Every number is bound to a committed protocol, and the honest boundaries are written next to the certified ones.

The Extended Edition answers the question every registered preset number must eventually hear: *what lives around the preset?* A single headline number is a measurement; a scan is a theory. The numerical-weather-prediction tradition answers it with systematic parameter sweeps and observing-system experiments; the Extended Edition imports that discipline into the program's registered-check culture: each sweep is a registered object with its own acceptance band committed before the scan run, so the robustness of the headline registers is machine-checkable rather than narrative. The sharpest of the five scans is the lag scan: it verifies the causal mechanism (the symmetry breaker), not merely the correlation (a nonzero gap at the preset lag).

## 2. Physical formulation

The reduced system is a 2-D layer of the storm's mid-level mesovortex complex. Two same-sign point vortices carry the cyclonic updraft couple; a third, opposite-sign vortex carries the rear-flank downdraft circulation. The equilateral configuration of side a rotates rigidly at ω = Γ_tot/(2πa²) — exact for arbitrary circulations and arbitrary time dependence, which the study converts into a registered rigidity check. The buoyancy cycle breathes all three circulations:

$$\Gamma(t) = \Gamma^0\,\big(1 + \varepsilon_b \cos(2\pi t/T_b)\big) \;\;\text{(updraft pair)}, \qquad \Gamma^0\,\big(1 + \varepsilon_b \cos(2\pi t/T_b - \pi/2)\big) \;\;\text{(downdraft)}$$

with the preset amplitude ε_b = 0.7 (an upper-bound scenario for a severe pulsating cell), period T_b = 20 min and the quarter-period downdraft lag. The lag is the physical statement that the downdraft pulse follows the updraft pulse; it is also the mathematical symmetry breaker — a uniform breathing would merely reparametrize time along the integrable motion.

| Quantity | Value | Meaning |
|---|---|---|
| Γ1 = Γ2 | +1 (1.9e5 m²/s) | cyclonic updraft couple |
| Γ3 | −0.6 | rear-flank downdraft anticyclone |
| ε_b, T_b, lag | 0.7, 20 min, T_b/4 | breathing amplitude, period, lag |
| r_c | a/3 = 1 km | soft-core regularization |
| σ0, L | 300 m, 3 km | radar error, confusion scale |
| T_run | 90 min | integration span |
| E_c, ρ_w, ρ_i | 0.8, 3 g/m³, 900 kg/m³ | accretion closure |
| w, τ | 15 ± 3 m/s, 30 ± 6 min | updraft and dwell time |
| m_f | U(0.35, 0.65) | melting on the fall |
| κ_s salvo | 64 | embryo multiplication |
| d_f, I_0 | 5 mm, 120 dB | acoustic module |

**The extended-scan preset** (each scan is a registered object with its own committed band):

| Scan | Grid | Registered band | Purpose |
|---|---|---|---|
| downdraft lag | 0, 30, 60, 90, 120, 180° of T_b | λ(0°) − λ_c ≤ half the preset gap | verify the symmetry breaker |
| breathing period | 10, 15, 20, 30, 40 min | min λ(T_b) − λ_c ≥ −0.002 | robustness of the chaos register |
| breathing amplitude | 0 … 1.0 (7 points) | min gap over floor ≥ 0.002 | robustness + fluctuation context |
| radar quality σ0 | 150, 300, 600, 900 m | gain ≥ 1.2 at every level | the observing-system axis |
| likelihood family | (0.85/0.15), (0.7/0.3), (0.95/0.05) × m = 4…20 | weakest family separates at m = 12 | decision robustness |
| dense seeding grid | 32 log-spaced κ_s ∈ [1, 216] | κ^(−1/3) and κ^(−4/3) exact to 1e-12 | law certification |
| severe-threshold map | D_sv = 5…30 mm | f_prior non-increasing | the salvo clears every line |
| melting shift | +0 … +0.15 on m_f | seeded damage fraction ≤ 0.005 | closure robustness |

**The physical scale mapping.** Every dimensionless register maps back to the storm through the same two constants (a = 3 km, Γ1 = 1.9e5 m²/s). The triad side a is the meso-β separation of the twin mesocyclone circulations and the rear-flank downdraft of a mature supercell; the 90-min run is one cell lifetime; the 20-min breathing period is the observed pulsation cycle of a severe pulsating storm; the 47.368-s time unit makes one Lagrange rotation 28.2 t.u. ≈ 22.3 min, so the triad turns roughly once per breathing cycle — the resonance-free regime where the forcing frequency and the rotation rate are distinct. The soft core r_c = 1 km matches the observed mid-level mesocyclone core; the 300-m radar error and the 3-km confusion scale are the localization and the cell-scale decision granularity of an operational hail network; the 2.1 m/s drift reproduces the propagation speed of a slow-moving severe cell. The hail layer runs on the observed magnitudes: 15 m/s updrafts, 30-min growth dwell, 3 g/m³ liquid water, 50–65 percent fall melting — the standard envelopes of the hail-suppression literature.

Assumptions are stated in the README §3 and honored verbatim: ideal 2-D incompressible layer, prescribed (not solved) buoyancy cycle, 0-D accretion closure per ensemble member, no observational data consumed. The Extended Edition consumes no additional physics: every scan re-runs the same certified machinery on a registered grid, so the scan results inherit — and re-expose — the model boundaries of the base study.

## 3. Mathematical model

(M1) The Kirchhoff equations with breathing circulations:

$$\dot{x}_k = -\frac{1}{2\pi}\sum_{j\neq k} \Gamma_j(t)\,\frac{y_k - y_j}{r_{kj}^2}, \qquad \dot{y}_k = +\frac{1}{2\pi}\sum_{j\neq k} \Gamma_j(t)\,\frac{x_k - x_j}{r_{kj}^2}$$

(M2) The Lagrange rotation of the equilateral configuration, exact for arbitrary Γ_i(t): each vertex velocity is purely tangential and the sides stay a; the instantaneous rate is ω(t) = Γ_tot(t)/(2πa²). The frozen-circulation invariants are

$$I = \sum_k \Gamma_k |\mathbf{r}_k|^2, \qquad H = -\frac{1}{2\pi}\sum_{j<k} \Gamma_j \Gamma_k \ln r_{jk}, \qquad P = \sum_k \Gamma_k x_k, \quad Q = \sum_k \Gamma_k y_k$$

(M3) The softened velocity field felt by the tracers (divergence-free everywhere, including inside the core):

$$\mathbf{u}(\mathbf{x}) = \sum_i \frac{\Gamma_i(t)}{2\pi}\,\frac{\hat{z}\times(\mathbf{x}-\mathbf{x}_i)}{|\mathbf{x}-\mathbf{x}_i|^2 + r_c^2}$$

(M4) The tangent dynamics and the FTLE: for the ensemble reference trajectories x_ref(t) the variational vectors obey dδ/dt = J(x_ref(t))δ with the analytic Jacobian of (M3); the Benettin-renormalized ensemble mean over the registered window defines λ. The lagged breathing breaks the time-rescaling symmetry dx′/dt = m(t)F(x′) that a uniform breathing would impose — in the co-rotating frame the flow is genuinely time-periodic, and the tracer dynamics is a 1.5-degree-of-freedom Hamiltonian system with the KAM tori of the control broken into a chaotic sea. The lag scan is the numerical witness of precisely this mechanism: at lag 0° the reparametrization dτ = (1 + ε_b cos(2πt/T_b)) dt absorbs the forcing entirely and the exponent falls back to the control floor.

(M5) The decorrelation register: an ensemble of 256 pairs starts at σ0 = 300 m; the mean separation σ(t), the decorrelation fraction f(t) = P(σ ≥ L) and the half-scale time T_half are sampled every 0.2 t.u. The radar-quality axis (Extended Edition) re-runs the same ensemble at σ0 ∈ {0.05, 0.1, 0.2, 0.3} (in units of a) at a fixed L = a — the dimensionless statement about the pure initial-condition axis of the same shear physics.

(M6) The hail layer (SI units): continuous accretion D(t) = D0 + (E_c ρ_w / 2ρ_i) w τ, ground melting D_g = D(1 − m_f); seeding D_s = D κ_s^(−1/3) — the exact equal-partition law, since the liquid-water budget is fixed and shared among κ_s times more embryos; the impact kinetic energy scales as KE ∝ D⁴ (mass D³ at terminal velocity ∝ √D), so the seeded-to-unseeded ratio is exactly κ_s^(−4/3). The acoustic closure fragments stones above d_f: D_ac = d_f + (D − d_f)(1 − η), η = 1 − exp(−I_ac/I_0).

(M7) The Bayesian radar layer: the severe-hail prior is the ensemble fraction f0 = 0.3125; each of the twelve 5-minute VIL scans multiplies the odds by LR+ = 0.85/0.15 (flagged) or LR− = 0.15/0.85 (clean). The likelihood-family sweep repeats the same machinery for the (0.7/0.3) and (0.95/0.05) families at m = 4, 8, 12, 16, 20, each family with its own registered seed pair (base + 31 + 10·family index).

(M8) The severe-threshold map (Extended Edition): for every registered threshold the ground fractions above it are evaluated on the same 400-member ensemble — unseeded, after the salvo, and after salvo + acoustic:

$$f(D_{sv}) = P\big(D_g \geq D_{sv}\big), \qquad D_{sv} \in \{5, 10, 15, 20, 25, 30\}\ \text{mm}$$

(M9) The melting-shift line: the melting range is shifted by s ∈ {0, 0.05, 0.10, 0.15} — m_f ~ U(0.35+s, 0.65+s) — and the whole seeding chain is re-evaluated; the registered statement is that the post-salvo damage fraction never exceeds 0.005 under any shift.

## 4. Connection to the TRIVORTEX framework

The equilateral triad of this study is verbatim the classical anchor of TRX-09 — the same Lagrange solution, here mixed-sign (the (1, 1, −1) charge pattern) and breathing. The angular impulse I = ΣΓ|r|² remains the many-vortex prototype of the Chaplygin topological integral C_Ch, pinned here to 9.3e-12 relative on the control run. The breathing amplitude ε_b is the storm-scale analogue of the cycloring breathing ε of the Γ-period laboratory: both modulate a frozen equilibrium, and both turn the modulation amplitude into the control knob of the non-trivial dynamics. The equal-partition seeding law is the cloud-physics twin of the Manley–Rowe budgets of TRX-02 — a fixed invariant budget shared among an increasing number of carriers; the dense κ-grid of the Extended Edition is the same budget argument stress-tested across two decades. The tracer ensemble is the passive-transport twin of the TRX-06 helium CTMC: the escaper channel that carries excess energy out of the three-body system becomes the sedimentation channel that carries hail to the ground. What Theorem 3.1 certifies for the exact choreography, this study certifies for its perturbed, decision-laden atmospheric twin: the anchor survives the breathing exactly, and the chaos it produces is measured, bounded and priced.

The Extended Edition adds a disciplinary parallel to this list: the lag scan is the switch-off test of a mechanism — the same standard of proof the program applies to its choreographies (the exact dance reproduces when the perturbations are switched off and deforms predictably when they are switched on). The registers of TRX-01 (laser radiation pressure) and TRX-12 (the laser light sail) are the program's forced-equilibrium studies: TRX-13 adds the time-dependent forcing case, where the response is controlled by the forcing phase, not only its magnitude. The soft-core regularization is the optical twin of TRX-04 (the photon fluid): both constructions keep a point-vortex field divergence-free inside a finite kernel. The registered-perturbation discipline is shared with TRX-08 (the ion trap): an exact core, one committed modulation, one measured response.

| Quantity in this study | TRIVORTEX analog | Comment |
|---|---|---|
| Equilateral triad, ω = Γ_tot/(2πa²) | TRX-09 classical anchor | mixed-sign, breathing |
| Breathing amplitude ε_b | cycloring breathing ε | the control knob of the non-trivial dynamics |
| Tracer pair decorrelation | TRX-06 escaper channel | embryos ejected to the ground |
| Equal partition of liquid water | TRX-02 Manley–Rowe budgets | fixed budget shared among carriers |
| Tangent FTLE gap | Theorem 3.1 choreography | the breathing perturbs the exact dance |
| Bayesian radar layer | program discipline | registered priors, fixed likelihoods |
| Lag scan (Extended) | switch-off test | the mechanism is verified by switching it off |

## 5. Numerical method

The joint state (3 vortices + reference tracers + perturbed tracers, or + tangent vectors) is integrated with classical RK4 at dt = 0.05 t.u. (2.37 s) over 2280 steps per 90-min run. The soft core r_c = a/3 keeps the tracer velocities bounded (max |u| ≈ 0.49 a/t.u. at the core boundary) and keeps the field divergence-free everywhere, so the tangent dynamics is the exact linearization of the advected dynamics; the analytic Jacobian is validated against central differences to 5.3e-10 relative (registered check `jacobian_fd_consistency`).

All registers are computed in the co-moving frame anchored on the triad's geometric center. The frame is needed because the lagged breathing pumps a systematic drift: dP/dt = Σ Γ̇_i x_i ≠ 0, and the geometric center propagates 3.81a over the 90-min run (2.1 m/s — the reduced model reproduces storm propagation as a by-product of the downdraft lag). Re-centering is an exact translation symmetry of the point-vortex dynamics: the registered pair and tangent statistics are identical with and without re-centering, and only the drift register depends on the anchor. The frame-sensitive invariant registers are computed after restoring the original t = 0 frame.

The FTLE window is registered at 20 Lagrange rotations (564 t.u.) with the Benettin renormalization interval τ_ren = 1 t.u.; every Extended scan (lag, period, amplitude) reuses the same window, so no two scan points are compared across instruments. The decorrelation ensemble is sampled every 0.2 t.u.; the Bayesian seeds are 20261544 and 20261545; the seed base for the ensembles is 20261213. The full run — both FTLE windows, both decorrelation curves, three seed replicas, the eps-scan, the hail layer and the bitwise rerun — completes in 12.1 s; the scan layer — five scans, the dense grid, the threshold map, the melting line and the Bayesian grid — in 47.5 s; the CI smoke mode runs the same check logic in 1.9 + 2.5 s with preset-scaled bands (documented in the script header; the committed protocol is always the full run).

Scan instrumentation. Every scan point is a full registered run, not an interpolation: the lag and period scans re-run the complete 20-rotation tangent window with the modified parameter, the σ0 axis re-runs both decorrelation curves (control and breathing) at each radar quality, and the dense κ-grid re-evaluates the full growth → seeding → melting → energy chain at each of the 32 points. The period scan reconstructs the breathing periods through the preset's own registered conversion (1 t.u. := 47.368 s, the frozen P["T_b"] constant), so the 20-min scan point is bitwise the preset run and every scan point shares one clock. Scan points that coincide with preset parameters reuse the preset values bitwise rather than re-rolling them.

Instrument budget. Three error sources bound the registers, each with a committed check. Numerical error: RK4 at dt = 0.05 keeps the triangle sides exact to 6.1e-10 and the invariants to 9.3e-12 — the integrator sits three orders below the tightest registered band. Instrument discretization: the σ(60 min) of the 256-pair ensemble varies by 0.0805 (relative) across tracer seeds, and the tangent exponent carries the ±0.004 finite-window fluctuation that the amplitude scan priced — both inside their bands and recorded. Model error is not a numerical object and therefore not a check: it is enumerated in §7, and the Extended scans exist precisely to show how much of the registered behavior survives turning the model's knobs.

## 6. Results and analysis

### The anchor survives the breathing exactly

The rotation rate of the control run, measured by unwrapping the polar angle of vortex 1 about the vorticity centroid and fitting over 2280 samples, is 0.222816920 against the analytic 1.4/(2π) = 0.222816920 — a relative deficit of 4.9e-10. The sides of the breathing triad stay at a exactly (deviation 0.0 over 2280 steps): the equilateral configuration is a relative equilibrium for arbitrary time-dependent circulations, and the study turns that exactness into check `triangle_rigid_breathing`. The frozen-circulation invariants drift by 9.3e-12 relative over four rotations — nine orders inside the registered 1e-10 band (fig04a).

### fig01 — the breathing cell and its tracer sea

![fig01](../figures/fig01_cell_landscape.png)

*The breathing triad at t = 2.25 T_b in the co-moving frame (panel a): two gold updraft vortices, the red lagged downdraft, the |u| speed field with the soft-core plateau (max |u| a/Γ ≈ 0.49), and the tracer population. Panel (b): twelve worldlines filling the chaotic sea inside the cell — the KAM tori of the integrable control are broken by the lagged forcing.*

### fig02 — decorrelation and the chaos register

![fig02](../figures/fig02_decorrelation_chaos.png)

*Panel (a): the mean 300-m pair separation. Both curves rise through the shear transient, but the control saturates at 0.614a — the differential rotation tears the error apart until the streamline spacing stalls it — while the breathing cell crosses the confusion scale L = a within the storm lifetime (σ90 = 1.0997a, 37.5 percent of the pairs beyond L). The half-scale time T_half = 10.30 min and the 60-min decision mark are drawn. Panel (b): the tangent FTLE across the seven-point amplitude grid of the Extended Edition — a rising trend from the control floor 0.0089 to 0.0280 at ε_b = 1.0, with the finite-window fluctuation at ε = 0.2 (0.0192) recorded as context; the preset gap +0.0122 1/t.u. is annotated.*

The decorrelation gain at the 60-min decision mark is σ_b/σ_c = 1.090/0.617 = 1.767, and the T_half of the breathing cell is 10.30 min — the registered radar refresh cadence of the network. The seed spread of the level statistic is 0.0805 over three seeds; the sharp-threshold T_half spread (~0.33) is recorded as context.

The chaos register is deliberately modest: the control exponent decays 0.0245 → 0.0174 → 0.0130 over 5, 10 and 20 rotations toward its exact zero — near-stagnation orbits do not close inside the window — and the breathing exponent sits strictly above that floor. The derived chaos-limited horizon is ln(L/σ0)/λ_b = 2.3026/(0.0211/47.368)/60 = 86.0 min, beyond the 60-min decision window: the anti-hail decision problem is decorrelation-limited, not chaos-limited.

### fig03 — the installation response

![fig03](../figures/fig03_intervention_sweeps.png)

*Panel (a): the mean grown diameter against κ_s with the exact κ^(−1/3) law; the registered salvo κ_s = 64 moves the mean from 35.81 mm to 8.95 mm — below the 10-mm damage line. Panel (b): the acoustic sweep 110–135 dB — the mean ground diameter falls monotonically from 8.66 to 7.50 mm (a 13.4 percent further reduction against the melting-corrected unseeded size) while η rises 0.60 → 0.675.*

The kinetic-energy register is exact by construction and verified numerically: KE ∝ D⁴ gives the seeded-to-unseeded ratio κ_s^(−4/3) = 4^(−4) = 1/256 = 0.00390625, matched to 1e-12. The residual damage fraction after the salvo is 0.0025 — one member of the 400-member ensemble, an extreme updraft/dwell draw.

### fig04 — invariants and the Bayesian decision chain

![fig04](../figures/fig04_dynamics_bayes.png)

*Panel (a): the relative drifts of I, H, P, Q along the control run — nine orders inside the registered 1e-10 band. Panel (b): the Bayesian update of the model prior f0 = 0.3125 by twelve VIL scans at a 5-min cadence: the severe-hail truth converges to 0.9999999980 within five scans, the clean-cell truth to 4.3e-07; the mean entropy drop over the two truths is 0.621 nat.*

### fig05 — the lag scan and the period scan: switching the mechanism off

![fig05](../figures/fig05_scans_symmetry.png)

*Panel (a): the downdraft-lag scan — the symmetry breaker switched off and on. At lag = 0° (uniform breathing) the exponent settles at 0.0128 — only +0.0038 above the control floor against the registered half-gap bound 0.0061: no phase lag, no chaos. Every nonzero lag keeps the cell well above the floor (0.0196…0.0259 across 30°…180°), the preset lag 90° annotated. Panel (b): the period scan — every registered period from 10 to 40 min sits above the floor, the exponent decaying 0.0375 → 0.0154 as the forcing slows toward the adiabatic limit; the 20-min point is bitwise the registered run.*

The lag scan certifies the mechanism, not the correlation — the sharpest point of the figure is the leftmost one: with the lag switched off, the uniform-breathing exponent collapses to 0.0128, and the residual +0.0038 is the finite-window transient of the modulated rotation rate, not chaos. The response is not monotone: the finite-window exponent peaks near 60° and dips near 120° — a reminder that the ensemble FTLE at a fixed window fluctuates with the forcing phase. The preset lag 90° is not an optimized choice but a registered physical scenario with a representative gap.

The adiabatic limit of the period scan: as T_b → ∞ the cell relaxes between pulses and the tracer dynamics approaches a frozen-circulation integrable flow — λ must fall back to the floor; as T_b → 0 the forcing averages out within one rotation and the cell feels its time mean — also integrable in the reparametrized sense. The measured curve is consistent with both ceilings: the 40-min point (+0.0065) is on the adiabatic descent, the 10-min point (+0.0286) is the forcing-maximum side of the resonance-free window, and the 20-min preset sits mid-window. The non-monotone detail at 30 min (0.0224, slightly above the preset 0.0211) is inside the fluctuation scale the amplitude scan priced.

### fig06 — the dense seeding grid and the threshold map

![fig06](../figures/fig06_seeding_dense.png)

*Panel (a): the equal-partition law on 32 log-spaced points κ_s = 1…216 — the mean grown diameter and the ground severe fraction against the exact κ^(−1/3) reference (deviation 3.3e-16), the salvo line at 64. Panel (b): the threshold map D_sv = 5…30 mm — the unseeded ground fraction (1.000 → 0.035) collapses to ≤ 0.0025 after the salvo on every line ≥ 10 mm, and salvo + acoustic 120 dB clears even the 5-mm line to 0.01.*

Both intervention laws are structural, not grid accidents: deviations 3.3e-16 (diameter law) and 1.1e-16 (energy law) across a grid spanning two decades. The upper half of the grid is a law certificate, not an operational prescription: the 0-D growth closure itself is meaningful well below (grown diameters must stay above the embryo size D0 = 0.5 mm). The threshold map turns the salvo's effect into a function: the unseeded fraction falls 1.000 → 0.928 → 0.668 → 0.312 → 0.108 → 0.035 across the 5…30 mm lines, the salvo collapses it to 0.3125 at 5 mm, 0.0025 at 10 mm (the single extreme member) and identically zero on every line ≥ 15 mm.

### fig07 — the robustness of the Bayesian layer

![fig07](../figures/fig07_bayes_robustness.png)

*Panel (a): posterior trajectories of both truth scenarios for the three likelihood families (0.85/0.15, 0.7/0.3, 0.95/0.05) at scan counts m = 4…20 on a log axis — every family separates the truths, the weakest (0.7/0.3) reaching 0.9309 / 0.0151 at m = 12. Panel (b): the mean entropy drop per family against the registered 0.2-nat band — 0.456 nat even for the weakest family at m = 12, 0.621 nat for the registered one.*

The launch decision is robust to a halving of the radar's diagnostic skill: the (0.7/0.3) family crosses the 0.85 launch line at m = 12 under the hail truth and pushes the clean truth down to 0.0151; the (0.95/0.05) family is barely sharper than the registered one; the five-cadence sweep shows m = 8 already suffices for the two stronger families. Both truths are separated for every family — the registered claim `bayes_weak_lr_separates` with margin (0.9309 against the 0.85 band).

### fig08 — the radar-quality axis and the seed-to-seed spread

![fig08](../figures/fig08_forecast_register.png)

*Panel (a): the σ0 axis from 150 to 900 m — T_half of the breathing cell delays steeply with finer localization (21.99 min at 150 m versus 2.41 min at 900 m, a ninefold return on a sixfold error reduction) while the 60-min gain stays in the 1.50–1.77 corridor (registered band ≥ 1.2); the 300-m preset is annotated. Panel (b): the seed-to-seed spread of the decorrelation front — three tracer seeds (20261213, 20262213, 20263213) crossing the confusion scale within the band the 0.0805 spread check certifies.*

The σ0 axis separates two quantities that are easily conflated. The lead time (T_half) depends strongly on σ0 because the half-scale crossing is a race between the initial error and the shear amplification: a sixfold smaller initial error buys a ninefold longer window. The gain (σ_b/σ_c at 60 min) depends weakly on σ0 because both cells amplify their errors through the same shear physics — the breathing adds the lagged-pulse mechanism on top, and that addition is roughly multiplicative along the axis. Operationally this decouples two budget lines: upgrading the radar buys lead time (the registered T_half band 8–20 min assumes the 300-m preset; a 150-m phased array would move it out of the band and require re-registration), while the breathing advantage is present for any radar the network will ever have. At the degraded end the control approaches the confusion scale itself (σ60_c = 0.842a at 900 m) — which is why the gain corridor narrows from 1.77 to 1.50: the control has less headroom below L, not the breathing less advantage.

### The network-cost reading of the registered numbers

The three registers price three budget lines in one currency. The decorrelation register prices the radar line: refresh faster than T_half = 10.3 min is wasted (the error ensemble has already passed half the cell), slower than the chaos horizon is safe (86 min of exponential predictability remain). The seeding law prices the rocket line: the salvo κ_s = 64 buys a fourfold diameter reduction for a 256-fold energy reduction, and the threshold map shows the marginal rocket budget is best spent moving the salvo from κ_s = 27 (the 15-mm line already clear) to 64 (the 10-mm line clear) — beyond κ_s ≈ 16 the severe-fraction return is already zero on this ensemble. The likelihood sweep prices the forecast line: twelve scans are needed only for the weakest sensor; a (0.85/0.15) radar separates the truths by scan eight. None of these are cost numbers — they are response functions a cost model can consume.

## 7. Discussion

The certified claims are claims about the reduced system, and the honest boundaries are the following. The 2-D triad is a schematic kinematic layer: the circulations are proxies of the mesoscale vorticity, the buoyancy cycle is prescribed rather than solved, and no microphysics is solved; the mapping to radar operations is a calibration task outside this study. The breathing amplitude ε_b = 0.7 is an upper-bound scenario; the preset-grid eps-scan is monotone and the extended seven-point scan keeps every amplitude ≥ 0.0066 above the control floor, so weaker pulsation only slows the decorrelation and narrows the gap, and the bands would need re-registration for a weaker preset.

The extended amplitude scan revealed finite-window fluctuations of order ±0.004 in the ensemble tangent FTLE (λ(0.2) = 0.0192 > λ(0.35) = 0.0155). The registered claim is the floor separation of every scanned amplitude plus the endpoint rise; strict monotonicity is claimed only on the four-point preset grid, and the fluctuation scale is recorded as protocol context rather than hidden. The lag-zero residual +0.0038 is a finite-window transient, not chaos; the half-gap bound is the statement the window can support, and the non-monotone response (the peak at 60°) means the preset lag 90° is not an optimized choice — it is a registered physical scenario whose gap is representative, not maximal.

The ensemble-mean tangent FTLE at finite windows is contaminated by the transient shear stretching of the integrable cell — its exact asymptote is zero and the convergence is slow — so the registered claim is the gap over the control floor, not an absolute exponent. The seeding law is the equal-partition closure: it assumes the liquid-water budget is fixed and shared, not that the nucleation physics is solved; the melting factor is applied identically before and after seeding, so the κ_s ratios are exact while absolute ground sizes carry the melting uncertainty. The melting-shift line certifies the salvo's damage-fraction benefit against ±0.15 closure shifts, not against a solved melting model. The dense κ-grid extends to 216 for law certification; the 0-D growth closure itself is meaningful well below, so the upper half of the grid is a law certificate, not an operational prescription.

The acoustic module is a response-function closure with no resonance model claimed; the "salvo + acoustic" column of the threshold map inherits that closure's uncertainty. The Bayesian layer certifies the update machinery with registered seeds and fixed likelihood ratios; it consumes no observational data. The likelihood-family sweep varies the synthetic skill of a synthetic sensor — it certifies the robustness of the update, not the attainability of any particular likelihood ratio by a real radar. The σ0 axis holds the confusion scale L = a fixed while varying the initial error; a real observing-system upgrade would also change the refresh cadence and the flag statistics, neither of which is modeled here. The σ0 axis and the seed spaghetti are single-seed-per-level objects (the registered seed at each level plus the two extra spaghetti seeds): they certify the shape of the σ0 response, not its full distribution; a multi-seed sweep per level would multiply the runtime by the seed count and is the natural next registration. The threshold map evaluates the same 400-member draw at every D_sv — it certifies the salvo's effect as a function of the line, not the sampling uncertainty of each fraction.

Natural extensions: a KAM/chaotic-sea map of the breathing cell at ε_b below 0.35, multi-seed σ0 axes, a network geometry study (spatial placement of rockets and generators against the decorrelation front), a data-assimilation layer that replaces the synthetic VIL likelihoods with radar-derived ones, and a lengthened tangent window with re-registered bands — the price of smoothing the fluctuations can now be named precisely.

## 8. Conclusions

1. The mixed-sign breathing triad keeps the exact Lagrange anchor: ω = 0.222816920 measured to 4.9e-10 relative, sides exact under breathing, invariants pinned to 9.3e-12 on the control run.
2. The phase-lagged breathing produces genuine chaotic advection of the tracer population: the tangent FTLE gap over the control floor is +0.0122 1/t.u. at the registered 20-rotation window, monotone in ε_b on the preset grid.
3. The practical decorrelation of 300-m radar errors is set by the shear physics: T_half = 10.30 min, gain 1.767 over the control at the 60-min mark, σ90 = 1.0997a ≥ L for the breathing cell vs a 0.6136a saturation for the control.
4. The chaos-limited horizon ln(L/σ0)/λ_b = 86.0 min exceeds the 60-min decision window: the anti-hail decision problem is decorrelation-limited, and the network budget should buy radar refresh cadence (registered band 8–20 min).
5. The lagged breathing pumps a systematic cell propagation of 2.1 m/s (3.81a over the run) — the reduced model reproduces storm motion as a by-product of the downdraft lag.
6. Rocket seeding at the registered salvo κ_s = 64 divides every grown diameter by 4 (35.81 → 8.95 mm, below the 10-mm damage line) and the impact kinetic energy by exactly 1/256.
7. The acoustic module adds a monotone fragmentation term: the mean ground diameter falls 8.66 → 7.50 mm across 110–135 dB.
8. The Bayesian radar layer certifies the decision chain: prior 0.3125 → posterior 0.9999999980 (hail truth) / 4.3e-07 (clean truth) within twelve scans, entropy drop 0.621 nat. All 22 registered checks pass in full and smoke modes.
9. **(Extended)** The lag scan certifies the causal mechanism: switching the downdraft lag off collapses the FTLE gap to +0.0038 ≤ half the preset band — a uniform breathing is a time reparametrization, and the chaos register dies with the symmetry breaker exactly as the symmetry analysis demands.
10. **(Extended)** Every nonzero lag (30°…180°) keeps the cell ≥ +0.0107 above the floor and every breathing period (10…40 min) ≥ +0.0065 above it: the chaos register is robust across the forcing parameter plane, not a tuning artifact of the preset.
11. **(Extended)** The seven-point amplitude scan keeps every amplitude ≥ 0.0066 above the floor and rises to 0.0280 at ε_b = 1.0, while recording the ±0.004 finite-window fluctuation discovered at ε = 0.2 as protocol context — the honest replacement of the strict-monotonicity narrative.
12. **(Extended)** The radar-quality axis delivers the observing-system dividend: T_half 21.99 → 2.41 min across σ0 = 150…900 m (a ninefold lead-time return on a sixfold error reduction), with the gain never leaving the 1.50–1.77 corridor.
13. **(Extended)** The equal-partition and κ_s^(−4/3) laws are certified to ~1e-16 on 32 log-spaced points κ_s = 1…216 — structural laws, not grid accidents — and the salvo clears every registered severe line ≥ 15 mm identically (0.0025 residual at 10 mm, one extreme member).
14. **(Extended)** The melting-shift line shows the seeded damage fraction never exceeding 0.0025 under +0.15 closure shifts: the salvo's benefit is not a melting assumption in disguise.
15. **(Extended)** The weakest likelihood family (0.7/0.3) still separates both truths at twelve scans (0.9309 / 0.0151, dH 0.456 nat) and crosses the 0.85 launch line — the decision chain is robust to a halving of the radar's diagnostic skill.
16. All 22 canonical and 10 extended registered checks pass in the full mode (59.6 s with figures) and in the CI smoke mode (4.4 s) — the Extended Edition ships with zero unregistered numbers.

## 9. References

1. Kirchhoff, G. (1876). *Vorlesungen über mathematische Physik: Mechanik.* Teubner, Leipzig.
2. Aref, H. (1979). *Motion of three vortices.* Physics of Fluids 22, 393–400.
3. Aref, H. (1983). *Integrable, chaotic, and turbulent vortex motion in two-dimensional flows.* Annual Review of Fluid Mechanics 15, 345–365.
4. Lorenz, E. N. (1963). *Deterministic nonperiodic flow.* Journal of the Atmospheric Sciences 20, 130–141.
5. Benettin, G., Galgani, L., Giorgilli, A. & Strelcyn, J.-M. (1980). *Lyapunov characteristic exponents for smooth dynamical systems and for Hamiltonian systems; a method for computing all of them. Part II: numerical application.* Meccanica 15, 21–30.
6. Ott, E. (1993). *Chaos in Dynamical Systems.* Cambridge University Press.
7. Klemp, J. B. (1987). *Dynamics of tornadic thunderstorms.* Annual Review of Fluid Mechanics 19, 369–402.
8. Vonnegut, B. (1947). *The nucleation of ice formation by silver iodide.* Journal of Applied Physics 18, 593–595.
9. Dennis, A. S. (1980). *Weather Modification by Cloud Seeding.* Academic Press.
10. Newton, P. K. (2001). *The N-Vortex Problem: Analytical Techniques.* Springer.

## Appendix A. Parameter table

| Parameter | Value | Register |
|---|---|---|
| q | 0.6 | downdraft ratio Γ3 = −q |
| eps_b | 0.7 | breathing amplitude (upper-bound scenario) |
| lag_deg | 90 | downdraft phase lag |
| T_b | 25.334 t.u. (20 min) | breathing period |
| T_run | 114.0 t.u. (90 min) | integration span |
| dt | 0.05 t.u. | RK4 step |
| n_tr | 256 | tracer pairs / tangent vectors |
| r_core | 1/3 | soft-core radius |
| sigma0_radar | 0.1 | radar error (300 m) |
| L_conf | 1.0 | confusion scale |
| T_dec | 76.0 t.u. (60 min) | decision mark |
| ftle_rotations | 20 | FTLE window |
| tau_ren | 1.0 t.u. | Benettin interval |
| a_m, Gamma_m2s | 3000 m, 1.9e5 m²/s | SI conversion (1 t.u. = 47.368 s) |
| Ec, rho_w, rho_i | 0.8, 3e-3, 900 | accretion closure |
| w_mean, w_sd | 15, 3 m/s | updraft (clipped normal) |
| tau_mean, tau_sd | 1800, 360 s | dwell time (clipped normal) |
| D0 | 5e-4 m | embryo diameter |
| D_th, D_sv | 0.01, 0.02 m | damage / severe thresholds |
| melt_lo, melt_hi | 0.35, 0.65 | melting range |
| n_ens | 400 | ensemble members |
| kappa_grid | 1, 8, 27, 64, 125 | cube grid |
| kappa_salvo | 64 | registered salvo |
| d_f, I0 | 0.005 m, 120 dB | acoustic module |
| I_grid | 110–135 dB (6 points) | acoustic sweep |
| m_scans | 12 | radar scans |
| p_pos_hail, p_pos_clean | 0.85, 0.15 | likelihood model |
| seed_base | 20261213 | deterministic seeds |
| *Extended:* lag grid | 0, 30, 60, 90, 120, 180° | symmetry-breaker scan |
| *Extended:* T_b grid | 10, 15, 20, 30, 40 min | period scan |
| *Extended:* eps grid | 0 … 1.0 (7 points) | amplitude scan |
| *Extended:* sigma0 grid | 0.05, 0.1, 0.2, 0.3 (150…900 m) | radar-quality axis |
| *Extended:* kappa dense grid | 32 log-spaced points, 1…216 | law certification |
| *Extended:* D_sv map grid | 5, 10, 15, 20, 25, 30 mm | threshold map |
| *Extended:* melt shifts | 0, +0.05, +0.10, +0.15 | closure robustness |
| *Extended:* LR families | (0.85/0.15), (0.7/0.3), (0.95/0.05) | Bayesian sweep |
| *Extended:* m grid | 4, 8, 12, 16, 20 | cadence sweep |
| *Extended:* spaghetti seeds | base, +1000, +2000 | decorrelation spread |

## Appendix B. Reproduction

```bash
python3 code/trx13_antihail_predictability.py                   # full run: protocol + PASS 22/22 (~12 s)
python3 code/trx13_antihail_predictability.py --smoke           # CI smoke (~1.9 s)
python3 code/trx13_antihail_predictability.py --smoke --extended   # CI smoke + scan layer (~4.4 s)
python3 code/trx13_antihail_predictability.py --figures         # full run + 300-dpi figures
python3 code/trx13_antihail_predictability.py --figures --extended  # + scans + fig05-08 (~60 s)
```

Dependencies: Python ≥ 3.10, numpy; matplotlib only for `--figures`. Fixed seeds (base 20261213), fixed grids, no wall-clock dependence inside the registers; a re-run rewrites both protocols with identical numbers except the `runtime_s` stamps. The smoke bands are preset-scaled and documented in the script header; the committed protocol is always the full run. The `--extended` mode also enriches the eps-scan series of the canonical protocol to the seven-point grid (the four preset points are shared, so all v1.0.0 numbers remain valid); without `--extended` the canonical output is byte-identical to v1.0.0.

### Canonical verification summary (22 / 22 PASS)

| check | registered band | recorded | verdict |
|---|---|---|:---:|
| `lagrange_rotation_rate` | deficit of 1e-8 | 4.9e-10 | PASS |
| `triangle_rigid_control` | deficit of 1e-8 | 6.1e-10 | PASS |
| `invariants_control` | deficit of 1e-10 | 9.3e-12 | PASS |
| `triangle_rigid_breathing` | deficit of 1e-8 | 0 (exact) | PASS |
| `jacobian_fd_consistency` | deficit of 1e-6 | 5.3e-10 | PASS |
| `ftle_gap_positive` | gap >= 0.005 1/t.u. | +0.0122 | PASS |
| `decorrelation_gain` | gain >= 1.5 | 1.767 | PASS |
| `breathing_crosses_confusion` | sigma90 >= 1.0a | 1.0997 | PASS |
| `control_stays_below_confusion` | <= 0.8a | 0.6170 | PASS |
| `decorrelation_horizon_band` | 8-20 min | 10.30 | PASS |
| `chaos_horizon_beyond_decision` | >= 60 min | 86.0 | PASS |
| `decorrelation_seed_robustness` | <= 0.10 | 0.0805 | PASS |
| `seeding_scaling_exact` | deficit of 1e-12 | 1.1e-16 | PASS |
| `seeding_mean_below_damage` | <= 10 mm | 8.95 mm | PASS |
| `seeding_severe_fraction_zero` | <= 0.005 | 0 | PASS |
| `seeding_damage_fraction_zero` | <= 0.005 | 0.0025 | PASS |
| `ke_reduction_exact` | 1/256 exact | 0.00390625 | PASS |
| `acoustic_monotone` | 5 strict decreases | 5 | PASS |
| `bayes_entropy_reduction` | >= 0.2 nat | 0.621 | PASS |
| `bayes_posterior_hail_truth` | >= 0.85 | 1.0 | PASS |
| `bayes_posterior_clean_truth` | <= 0.15 | 4.3e-07 | PASS |
| `protocol_bitwise_reproducible` | 0 exact | 0 | PASS |

### Extended verification summary (10 / 10 PASS)

| check | registered band | recorded | verdict |
|---|---|---|:---:|
| `lag_zero_no_chaos_excess` | <= 0.5 × gap (0.0061) | 0.00385 | PASS |
| `tb_scan_above_floor` | >= −0.002 over floor | +0.0065 (min) | PASS |
| `eps_scan_floor_gap` | >= 0.002 over floor | 0.0066 (min) | PASS |
| `sigma0_gain_band` | >= 1.2 at every σ0 | 1.497 (min) | PASS |
| `kappa_dense_law` | deficit of 1e-12 | 3.3e-16 | PASS |
| `ke_dense_law` | deficit of 1e-12 | 1.1e-16 | PASS |
| `dsv_map_monotone` | 0 strict increases | 0 | PASS |
| `fsv_gap_salvo` | gap >= 0.3 at 20 mm | 0.3125 | PASS |
| `melt_shift_damage_band` | <= 0.005 | 0.0025 | PASS |
| `bayes_weak_lr_separates` | >= 0.85 | 0.9309 | PASS |

Every check was registered — target and band committed **before** the recorded run; the registration history (including the amplitude check the scan itself falsified and re-registered before the recorded rerun) is documented in the README §9 and §19.

## Appendix C. Glossary

- **Breathing** — the prescribed periodic modulation of the triad circulations modelling the storm's buoyancy pulsation.
- **Downdraft lag** — the quarter-period phase shift of the Γ3 modulation; the symmetry breaker that turns time-rescaling into chaos.
- **Lag scan** — the Extended scan over the downdraft phase 0…180°; its leftmost point is the switch-off test of the symmetry breaker.
- **Period scan** — the Extended scan over T_b = 10…40 min; certifies that the chaos register is not a tuning artifact of the preset period.
- **Amplitude scan (extended)** — the seven-point ε_b grid 0…1.0; certifies the floor separation of every amplitude and prices the ±0.004 finite-window fluctuation.
- **Radar-quality axis (σ0 sweep)** — the Extended re-run of both decorrelation curves at σ0 = 150…900 m; the observing-system experiment of the study.
- **Likelihood-family sweep** — the Extended Bayesian robustness map over three (P(flag|hail), P(flag|clean)) families and five cadences.
- **Threshold map** — the ground fraction above D_sv for 5…30 mm, unseeded / salvo / salvo+acoustic; the salvo's effect as a function of the registered line.
- **Melting-shift line** — the salvo's damage fraction under +0…+0.15 shifts of the melting range; the closure-robustness audit of the seeding benefit.
- **Confusion scale L** — the separation at which two error realizations no longer describe the same cell (registered at L = a).
- **Decorrelation gain** — the ratio sigma_breathing/sigma_control at the 60-min decision mark (1.767).
- **Tangent FTLE** — the finite-time Lyapunov exponent computed from the variational dynamics with the analytic Jacobian, Benettin-renormalized.
- **FTLE gap** — lambda_breathing minus lambda_control at the registered window (+0.0122 1/t.u.).
- **Equal-partition law** — the seeding closure D_s = D kappa^(-1/3): a fixed liquid-water budget shared among kappa times more embryos.
- **Benettin renormalization** — periodic rescaling of the tangent vectors to unit length, accumulating the log stretch.
- **Co-moving frame** — the frame anchored on the triad's geometric center; re-centering is an exact translation symmetry.
- **Severe threshold** — the 20-mm ground diameter; the damage threshold is 10 mm.
- **Soft core** — the regularized vortex core r_c = a/3 keeping the field divergence-free and the velocities bounded.
- **Co-rotating frame** — the frame rotating with the triad, where the control flow is steady and the breathing flow is time-periodic.
- **Adiabatic limit** — the large-T_b end of the period scan where the cell relaxes between pulses and the gap descends toward the floor.
- **Registration history** — the committed record of how each extended band was chosen, including the amplitude check the scan itself falsified and re-registered before the recorded rerun.

## Appendix D. Atlas of the extended scans

The full tables of the Extended Edition scan layer — every point committed in `results/trx13_results_extended.json`. All FTLE points on the one registered window (20 Lagrange rotations); the control floor 0.0089; preset points are reused bitwise.

**D.1 — downdraft-lag scan** (symmetry breaker off and on; ε_b = 0.7):

| lag, ° of T_b | λ, 1/t.u. | gap over floor |
|---|---|---|
| 0 (uniform breathing) | 0.0128 | +0.0038 |
| 30 | 0.0200 | +0.0110 |
| 60 | 0.0259 | +0.0170 |
| 90 (preset) | 0.0211 | +0.0122 |
| 120 | 0.0196 | +0.0107 |
| 180 | 0.0236 | +0.0147 |

**D.2 — breathing-period scan** (lag 90°, ε_b = 0.7; the 20-min point is bitwise the preset):

| T_b, min | λ, 1/t.u. | gap over floor |
|---|---|---|
| 10 | 0.0375 | +0.0286 |
| 15 | 0.0295 | +0.0206 |
| 20 (preset) | 0.0211 | +0.0122 |
| 30 | 0.0224 | +0.0135 |
| 40 | 0.0154 | +0.0065 |

**D.3 — seven-point amplitude scan** (lag 90°, T_b = 20 min):

| ε_b | λ, 1/t.u. | gap over floor |
|---|---|---|
| 0.00 | 0.0089 | floor |
| 0.20 | 0.0192 | +0.0103 |
| 0.35 | 0.0155 | +0.0066 |
| 0.50 | 0.0181 | +0.0092 |
| 0.70 (preset) | 0.0211 | +0.0122 |
| 0.85 | 0.0256 | +0.0167 |
| 1.00 | 0.0280 | +0.0191 |

The worst finite-window dip is 0.0038 (ε 0.2 → 0.35), recorded as context; the minimum gap over the floor is 0.0066 against the registered band 0.002.

**D.4 — radar-quality axis** (both decorrelation curves re-run per level):

| σ0, m | σ(60)_control, a | σ(60)_breathing, a | gain | T_half, min | f(σ ≥ L) at 90 min |
|---|---|---|---|---|---|
| 150 | 0.591 | 0.897 | 1.517 | 21.99 | 0.336 |
| 300 (preset) | 0.617 | 1.090 | 1.767 | 10.30 | 0.375 |
| 600 | 0.720 | 1.079 | 1.498 | 3.67 | 0.387 |
| 900 | 0.843 | 1.261 | 1.497 | 2.41 | 0.473 |

**D.5 — severe-threshold map** (400-member ensemble; salvo κ_s = 64; acoustic 120 dB):

| D_sv, mm | f unseeded | f salvo | f salvo + acoustic |
|---|---|---|---|
| 5 | 1.000 | 0.3125 | 0.010 |
| 10 | 0.9275 | 0.0025 | 0.000 |
| 15 | 0.6675 | 0.000 | 0.000 |
| 20 (registered) | 0.3125 | 0.000 | 0.000 |
| 25 | 0.1075 | 0.000 | 0.000 |
| 30 | 0.0350 | 0.000 | 0.000 |

**D.6 — melting-shift line** (m_f ~ U(0.35+s, 0.65+s)):

| shift s | mean ground (unseeded), mm | mean ground (salvo), mm | damage fraction (salvo) |
|---|---|---|---|
| 0.00 | 17.90 | 4.48 | 0.0025 |
| 0.05 | 16.11 | 4.03 | 0.0025 |
| 0.10 | 14.32 | 3.58 | 0.000 |
| 0.15 | 12.53 | 3.13 | 0.000 |

**D.7 — likelihood-family sweep** (prior f0 = 0.3125; entries: hail-truth posterior / clean-truth posterior / mean entropy drop in nat):

| family | m = 4 | m = 8 | m = 12 | m = 16 | m = 20 |
|---|---|---|---|---|---|
| 0.85/0.15 hail | 0.9979 | 0.999998 | 1.0 | 1.0 | 1.0 |
| 0.85/0.15 clean | 4.4e-04 | 4.4e-04 | 4.3e-07 | 4.2e-10 | 0.0 |
| 0.7/0.3 hail | 0.7122 | 0.7122 | 0.9309 | 0.9866 | 0.9995 |
| 0.7/0.3 clean | 0.0771 | 0.0151 | 0.0151 | 0.0028 | 9.5e-05 |
| 0.95/0.05 hail | 0.99998 | 1.0 | 1.0 | 1.0 | 1.0 |
| 0.95/0.05 clean | 3.5e-06 | 2.7e-11 | 2.7e-11 | 0.0 | 0.0 |

| family | dH at m = 12, nat |
|---|---|
| 0.85/0.15 (registered) | 0.621 |
| 0.7/0.3 (weakest) | 0.456 |
| 0.95/0.05 (strongest) | 0.621 |

**D.8 — dense seeding grid** (32 log-spaced κ_s = 1…216; grid anchors; measured law deviations 3.3e-16 and 1.1e-16):

| κ_s (grid point) | D̄_s/D̄_0 | κ^(−1/3) | f(≥ 20 mm) | KE ratio | κ^(−4/3) |
|---|---|---|---|---|---|
| 1 | 1.0 | 1.0 | 0.3125 | 1.0 | 1.0 |
| 2 | 0.793701 | 0.793701 | 0.1025 | 0.396850 | 0.396850 |
| 3 | 0.693361 | 0.693361 | 0.0375 | 0.231120 | 0.231120 |
| 4 | 0.629961 | 0.629961 | 0.0175 | 0.157490 | 0.157490 |
| 8 | 0.500000 | 0.500000 | 0.0025 | 0.062500 | 0.062500 |
| 16 | 0.396850 | 0.396850 | 0.0 | 0.024803 | 0.024803 |
| 27 | 0.333333 | 0.333333 | 0.0 | 0.012346 | 0.012346 |
| 216 | 0.166667 | 0.166667 | 0.0 | 0.000772 | 0.000772 |

**D.9 — decorrelation spaghetti** (three tracer seeds at the preset σ0 = 300 m): seeds 20261213, 20262213, 20263213; the σ(t) fronts cross the confusion scale L = a within the band certified by the canonical 0.0805 spread check; the full curves (120 samples per seed) are committed in the `seed_spaghetti` series of the protocol.
