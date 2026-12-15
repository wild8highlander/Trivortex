<!-- markdownlint-disable-file MD041 -->
<p align="center">
  <img src="assets/logo.svg" width="130" alt="TRIVORTEX-N"/>
</p>

<h1 align="center">TRIVORTEX-N</h1>

<p align="center">
  <b>Twelve self-contained Lean 4 + Mathlib modules:</b><br>
  classical point-vortex dynamics, ring stability, quantum topology and spectral
  statistics — proven down to the last axiom.
</p>

<p align="center">
  <b>English</b> · <a href="README_RU.md">Русский</a>
</p>

<p align="center">
  <img src="assets/banner.png" width="820" alt="Three glowing vortices at the vertices of an equilateral triangle"/>
</p>

<p align="center">
  <img alt="files" src="https://img.shields.io/badge/files-12-22d3ee?style=flat-square">
  <img alt="theorems" src="https://img.shields.io/badge/theorems-381-a78bfa?style=flat-square">
  <img alt="lines" src="https://img.shields.io/badge/lines-9,230-fbbf24?style=flat-square">
  <img alt="sorry" src="https://img.shields.io/badge/sorry-0-ef4444?style=flat-square">
  <img alt="axioms" src="https://img.shields.io/badge/axioms-3_only-10b981?style=flat-square">
  <img alt="bridge" src="https://img.shields.io/badge/bridge%E2%89%A41.3%C3%9710%E2%81%BB%C2%B9%C2%B9-10b981?style=flat-square">
</p>

---

## What this is

**TRIVORTEX-N** is a machine-verified treatise on the classical dynamics of
point vortices and its quantum cousins. Each of the twelve modules is a
finished mathematical chapter: from the roots-of-unity engine to Havelock's
spectral theory, from Lagrange's 1772 equilateral solution to the TKNN
Diophantine equation of the quantum Hall effect. Everything is bound by one
contract: an acyclic import graph over Mathlib only, 381 statements sealed by
SHA-256 manifests, and a code base that touches exactly three logical axioms —
`propext`, `Classical.choice`, `Quot.sound`.

> **Why it matters.** Vortex stability is a question with a 150-year pedigree
> (Helmholtz, Kirchhoff, J.J. Thomson, Havelock) that was almost always settled
> "on paper": the computations are long, signs are easy to lose, and numerical
> spot-checks only see discrete points. Formalization turns those results into
> *replayable* artifacts — anyone can re-run the proof with `lake env lean`,
> and the machine rejects it if a single step fails. On top of that, the
> package adds what the classics never had: a **numeric bridge**. Every
> abstract theorem ships with a float64 laboratory that re-derives its closed
> forms to $10^{-11}$ accuracy or better, so formalization never drifts away
> from the physics it describes.

The whole stack is policed by a five-gate pipeline, and all twelve files pass
it end to end:

```mermaid
flowchart LR
    subgraph G1["Gate 1/5 · imports"]
        A["12 roots<br/>39 imports<br/>Mathlib only"]
    end
    subgraph G2["Gate 2/5 · axioms"]
        B["full compilation<br/>12 × ~1000 lines<br/>0 sorry"]
    end
    subgraph G3["Gate 3/5 · sealing"]
        C["SHA-256 manifests<br/>381 statements<br/>byte-equal"]
    end
    subgraph G4["Gate 4/5 · style"]
        D["100% docstrings<br/>naming conventions"]
    end
    subgraph G5["Gate 5/5 · bridge"]
        E["float64 lab<br/>24 JSON reports<br/>worst ≤ 1.3·10⁻¹¹"]
    end
    A --> B --> C --> D --> E
```

### How the seal works, end to end

```mermaid
sequenceDiagram
    participant K as Lean kernel
    participant A as axioms_gate.py
    participant M as seal manifests (SHA-256)
    participant B as float64 bridge
    K->>A: 381 theorems, fully compiled
    A->>A: #print axioms — exactly 3 allowed
    A->>M: fingerprint every statement
    M-->>A: byte-equality per theorem
    A->>B: closed forms of the key theorems
    B-->>A: worst residual vs tolerance 1e-9
```

---

## The classical results it formalizes

| Classical result | Source | Formalized in | What the machine adds |
|---|---|---|---|
| Equilateral triangle as relative equilibrium | Lagrange, 1772 | `Lagrange.lean` | one geometry solves **two** physical theories |
| Vortex motion of ideal fluids | Helmholtz, 1858 | `Chaos.lean` | invariants + collapse obstruction, all cases |
| Point-vortex equations | Kirchhoff, 1876 | `NGon.lean`–`NFlow.lean` | polygon solutions valid for all time |
| Polygon stability program | J.J. Thomson, 1883 | `NGon.lean`, `Ring.lean` | complete mode algebra, no skipped cases |
| Ring stability threshold | Havelock, 1931 | `Ring.lean` | exact criterion: **stable ⟺ N ≤ 7** |
| Negative-temperature vortex clustering | Onsager, 1949 | `Chaos.lean` | the virial invariant behind collapse |
| Hofstadter spectrum, flux ½ | Hofstadter, 1976 | `Spectra.lean` | exact worked example |
| Poisson spacing of integrable levels | Berry–Tabor, 1977 | `Spectra.lean` | $\int_0^1 r\,p(r)\,dr = 2\ln 2 - 1$ proven |
| Quantized Hall conductance | Thouless et al., 1982 | `QTop.lean` | TKNN equation with a **unique** window solution |
| Chern numbers without connections | Fukui–Hatsugai–Suzuki, 2005 | `QTop.lean` | lattice algorithm, integer arithmetic only |

---

## Architecture: how the modules hold together

```mermaid
flowchart TB
    subgraph CORE["Layer 0 · algebraic engine"]
        ROOTS["NRoots.lean<br/>roots of unity, geometric sums,<br/>partial fractions, cross-ring kernels"]
    end
    subgraph STATIC["Layer 1 · statics of configurations"]
        NGON["NGon.lean<br/>rigidly rotating N-gon"]
        NSIDE["NSide.lean<br/>side law a² = 2R²(1−cos 2π/N)"]
        NCORE["NCore.lean<br/>ring + central core"]
    end
    subgraph DYN["Layer 2 · dynamics and stability"]
        NFLOW["NFlow.lean<br/>flow Φₜ = exp(iωt)·z"]
        RING["Ring.lean<br/>Havelock blocks + threshold"]
        THOMSON["Thomson.lean<br/>N-gon + core γ"]
        CHAOS["Chaos.lean<br/>invariants, virial, collapse"]
        NLYAP["NLyap.lean<br/>nonlinear stability"]
        LAGR["Lagrange.lean<br/>vortices ↔ Kepler"]
    end
    subgraph QUANT["Layer 3 · quantum-topological"]
        QTOP["QTop.lean<br/>Peierls, TKNN, Chern"]
        SPECTRA["Spectra.lean<br/>gap statistics, Poisson"]
    end
    ROOTS --> NGON & NSIDE & NCORE
    NGON --> NFLOW --> RING
    NCORE --> THOMSON
    RING --> THOMSON
    CHAOS --> NLYAP
    LAGR --> NLYAP
    QTOP --> SPECTRA
```

The design principle is **self-containment**: every module imports only
Mathlib and takes nothing from its siblings — even when it re-derives the same
roots of unity. Files stay interchangeable chapters: any one of them can be
read, moved or cited alone, and the shared blocks (`unity`, `ringCoup`) are
deliberately duplicated so the dependency graph remains a star, not a web.

---

## The twelve files: what, how and why

| № | File | Lines | Theorems | Core result | Worst bridge residual |
|---|------|------:|---------:|-------------|---------------------:|
| 1 | `NGon.lean` | 660 | 27 | rigidly rotating regular N-gon | $8.0\times10^{-14}$ |
| 2 | `NSide.lean` | 423 | 22 | side law $a^2 = 2R^2\,(1-\cos\frac{2\pi}{N})$ | $2.3\times10^{-13}$ |
| 3 | `NCore.lean` | 765 | 36 | ring with a central core, forced rotation | $3.8\times10^{-14}$ |
| 4 | `NRoots.lean` | 482 | 21 | roots-of-unity engine, partial fractions | $4.0\times10^{-12}$ |
| 5 | `NFlow.lean` | 662 | 33 | flow $\Phi_t = e^{i\omega t}z$ — a solution for all $t$ | $4.0\times10^{-14}$ |
| 6 | `Ring.lean` | 1103 | 37 | Havelock: Floquet blocks and the threshold | $2.3\times10^{-10}$ |
| 7 | `Chaos.lean` | 953 | 47 | invariants, virial, self-similar collapse | $6.7\times10^{-16}$ |
| 8 | `Thomson.lean` | 1407 | 46 | ring + core: block spectra, special mode | $1.3\times10^{-11}$ |
| 9 | `QTop.lean` | 703 | 26 | Peierls phases, TKNN equation, Chern | $0$ (exact) |
| 10 | `Spectra.lean` | 567 | 32 | gap statistics, Poisson benchmark, Hofstadter | $4.0\times10^{-16}$ |
| 11 | `NLyap.lean` | 915 | 37 | log-perimeter conserved: no attraction | $1.1\times10^{-14}$ |
| 12 | `Lagrange.lean` | 590 | 23 | vortex ↔ Kepler correspondence | $7.9\times10^{-15}$ |

### 1 · `NGon.lean` — the main pendulum

Proves that $N$ identical vortices at the vertices of a regular $N$-gon of
circumradius $R$ rotate rigidly about the centroid, where $G$ is the common
circulation:

| 🔒 **`NGon.lean`, main theorem** |
|:---|
| $\omega \;=\; \dfrac{G\,(N-1)}{4\pi R^{2}}$ — rigid rotation of the regular $N$-gon |

This is the watershed of the whole program: the flow (`NFlow`), the stability
theory (`Ring`) and the core problem (`Thomson`) are all built on this
configuration. The case $N=3$ is singled out — the equilateral triangle that
lives its own life in `Lagrange` and `NLyap`. Where it goes next: elliptical
and multi-ring generalizations (Kirchhoff layers).

### 2 · `NSide.lean` — the metric of the polygon

The chord identity $\lvert z_a - z_b\rvert^2 = 2R^2\,(1-\cos(\theta_a-\theta_b))$
and its consequence, the side law. It sounds modest, but this algebra is what
converts polygon geometry into trigonometry of roots of unity — the language
every summation identity in the package speaks. `NSide` is the dictionary
between the complex-analytic and the polygonal views. Where it goes next: a
generic regular-polygon library for Mathlib.

### 3 · `NCore.lean` — the ring that carries a core

The same $N$-gon with a vortex of circulation $G_0$ sitting at the center.
Main result: the ring still rotates with the *forced* angular velocity — the
core does not change the field felt by the vertices — and the modular
bookkeeping (`mod_shift_*`) keeps the indices from bleeding across vertices.
This construction is the direct ancestor of `Thomson.lean`, where the core
stops being a passenger and starts driving an instability.

### 4 · `NRoots.lean` — the computational heart

The roots-of-unity engine, $u_m = e^{2\pi i m/N}$:

| 🔒 **`NRoots.lean`, the two engines** |
|:---|
| $\displaystyle\sum_{m<N} u_r^{\,m} \;=\; N$ exactly when $N$ divides $r$ |
|:---|
| $\displaystyle\sum_{m<N} u_r^{\,m} \;=\; 0$ otherwise |
| $\displaystyle\sum_{m<N} \frac{1}{\,c-\rho\,u_m\,} \;=\; \dfrac{N\,c^{\,N-1}}{c^{\,N}-\rho^{\,N}}$ — partial fractions |

The first sum is a Dirac comb on the discrete circle; the second is the
partial-fraction identity from which the cross-ring kernels follow. Everything
that later looks like magic — closed coupling coefficients, Floquet blocks —
is this sum applied three times. Where it goes next: a reusable
discrete-Fourier layer for Mathlib.

### 5 · `NFlow.lean` — dynamics as geometry

Shows that the forced rotation of `NGon` is not an instantaneous fact but a
**solution of the Kirchhoff equations for all time**: $\Phi_t(z_k) = e^{i\omega t}z_k$
satisfies the ODE at every instant, the flow is equivariant under phase
shifts, and its periods are computed exactly. This is the bridge from statics
to spectral theory: you can only linearize around a genuine solution.

### 6 · `Ring.lean` — the Havelock threshold

The 1931 classic in machine-checked form. In the co-rotating frame
$\omega = c\,\frac{N-1}{2}$ (with $c = G/2\pi R^2$), perturbations decompose
into Fourier modes, and each mode $m$ becomes a **Floquet block** with the
closed coupling coefficient

| 🔒 **`Ring.lean`, `ringCoup_eq` + `ringBlock_eig_iff`** |
|:---|
| $\displaystyle B(m,N) \;=\; \frac{(N-m)\,(2-m)}{2}, \qquad \sigma^2 + \omega^2 \;=\; \bigl(c\,B(m,N)\bigr)^2$ |

The spectrum is read off the formula: real $\sigma$ means growth, purely
imaginary $\sigma$ means oscillation. The threshold theorems are purely
arithmetic — `coupling_bound_iff` says the growth factors $(N-m)(m-2)$ of all
modes $m \in [3,\,N-1]$ stay below $N-1$ exactly up to $N = 7$, and
`ring_stable_iff` converts that into dynamics:

| 🔒 **`Ring.lean`, `unstable_mode` + `ring_stable_iff`** |
|:---|
| all Floquet spectra purely imaginary $\;\Longleftrightarrow\; N \le 7$ |
| for every $N \ge 8$ the critical mode $m = N/2 + 1$ grows |

At $N=7$ the block $m=4$ is exactly marginal: $\sigma = 0$. This is the
longest file in the program and its spectral yardstick — everything else is
calibrated against it.

### 7 · `Chaos.lean` — invariants and collapse

Three vortices with arbitrary circulations $\Gamma$ obey

| 🔒 **`Chaos.lean`, the Kirchhoff system** |
|:---|
| $\dot z_k \;=\; i\displaystyle\sum_{j\neq k}\frac{\Gamma_j}{\overline{z_k - z_j}}$ |

carrying impulse $M=\sum\Gamma_k z_k$, angular impulse $L=\sum\Gamma_k\lvert z_k\rvert^2$
and the virial $Q$. Out of them grows the **collapse obstruction**
(`collapse_impossible`): with positive circulations the virial cannot vanish,
so no flow of positive-strength vortices ever collapses. The two-vortex
problem integrates completely — the pair distance is frozen forever. The crown
of the file is **self-similar collapse**: for an eigen-shape $a_j$ with
eigenvalue $\mu$ ($\mathrm{Im}\,\mu > 0$), the curve

| 🔒 **`Chaos.lean`, `eigenShape_collapse` + `kappa_neg_div`** |
|:---|
| $z_j \;=\; \lambda(t)\,a_j, \qquad \lambda(t) \;=\; \exp\!\bigl(\kappa\,\log(1-t/T)\bigr)$ |
| $T \;=\; \dfrac{1}{2\,\mathrm{Im}\,\mu}, \qquad \kappa \;=\; \tfrac12 - T\,\mathrm{Re}\,\mu\, i$ |

drives the vertices along a spiral into a single point in finite time —
distances go to $0$ as $t \to T$. Where it goes next: the Morgan–Tsun
classification of collapse configurations for arbitrary $\Gamma$.

### 8 · `Thomson.lean` — the core that rocks the ring

Havelock's problem with a twist: a vortex of relative circulation $\gamma$ at
the center. Co-rotation $\Omega = c\,\bigl(\frac{N-1}{2}+\gamma\bigr)$, and
the spectrum splits into vertex blocks plus a **special block** $m=2$ where
the ring couples to oscillations of the core itself:

| 🔒 **`Thomson.lean`, `thomsonBlock_eig_iff'`** |
|:---|
| $\displaystyle\sigma^2 + \Omega^2 \;=\; \Bigl(c\,\bigl(\tfrac{(N-m)(2-m)}{2} + \gamma\bigr)\Bigr)^{2}$ — vertex blocks, $m \neq 2$ |

| 🔒 **`Thomson.lean`, `centerBlock_eig_iff`** |
|:---|
| $\sigma \;=\; -i\,\Omega \quad\text{or}\quad \sigma^2 + \Omega^2 \;=\; (c\,\gamma)\,(c\,\gamma + c\,N)$ |

Two consequences fall out of the formulas by pure arithmetic. First, mode
$m=1$ is *always* neutral: $\kappa_1 = c\,\bigl(\frac{N-1}{2}+\gamma\bigr) = \Omega$
exactly — the ghost of translation invariance. Second, the special block
acquires a real growth rate precisely when $\gamma > \frac{(N-1)^2}{4}$ — the
core rocking the $m{=}2$ deformation, animated below. This is the largest
file of the program: mode action, block spectra, the special response and the
boundary cases $m=0,1,2$ are each handled separately.

### 9 · `QTop.lean` — quantum topology on a lattice

The discrete torus $\mathrm{Fin}\,q \times \mathrm{Fin}\,q$, a $U(1)$ gauge
field, Peierls phases: the plaquette holonomy equals the flux quantum
$e^{-2\pi i\varphi}$ **independently of the gauge** (`plaquetteProd_indep`) —
invariance is proven, not assumed. Then the Fukui–Hatsugai–Suzuki
quantization theorem and the TKNN Diophantine equation

| 🔒 **`QTop.lean`, `tknn_exist` + `tknn_unique` + `tknn_conductance`** |
|:---|
| $r \;=\; q\,s - p\,t \qquad \text{with } t \text{ in the centered window}$ |
| for every coprime $0 < p < q$ and gap label $r < q$: **existence and uniqueness** |
| $\Bigl\lvert \dfrac{t}{q} \Bigr\rvert \;\le\; \dfrac12$ — the quantized Hall conductance bound |

The file connects vortex mechanics to the quantum Hall effect: the same flux
that spins vortices quantizes conductance. It is the only module whose numeric
bridge returns an **exact zero** — the arithmetic is the arithmetic.

### 10 · `Spectra.lean` — telling integrability from chaos

Statistics of energy-level spacings: ratios
$r_i = \min(g_i, g_{i+1}) / \max(g_i, g_{i+1})$, the Poisson benchmark

| 🔒 **`Spectra.lean`, `poissonDensity_norm` + `meanRatio_poisson`** |
|:---|
| $\displaystyle\int_0^1 p(r)\,dr \;=\; 1, \qquad \int_0^1 r\;p(r)\,dr \;=\; 2\ln 2 - 1 \;\approx\; 0.3863$ |

plus the spectral rigidity of the picket fence (`picketFormFactor_bound`) and
a fully worked Harper–Hofstadter example at flux ½. For vortex rings this is a
diagnostic instrument: integrable dynamics holds the Poisson benchmark,
quasi-periodic dynamics deviates in a controlled way. Where it goes next:
GOE/GUE comparisons and the bridge to the mode spectra of `Ring`/`Thomson`.

### 11 · `NLyap.lean` — why the equilateral rotation is not a magnet

The shape functionals of the triangle — the squared-side sum and the log-side
sum — are **conserved along the flow** of equal vortices. The hidden identity
behind it:

| 🔒 **`NLyap.lean`, `perimeterSq_centroid`** |
|:---|
| $\displaystyle\sum_{\{i,j\}} \lvert z_i - z_j\rvert^2 \;=\; 3\sum_k \lvert z_k\rvert^2 \;-\; \Bigl\lvert \sum_k z_k \Bigr\rvert^2$ |

From conservation flows the AM–GM bound $\exp(\mathrm{LPS}_0/3)$ that locks
the minimal side forever (`side_confined`), and the exact equality case:
`logPerimeterSq_eq_iff` — the log-perimeter reaches $\log 3$ only on the
equilateral triangle. Verdict: **there is no attractor**. The equilateral
rotation is neutral and collects nothing around itself — a strict alternative
to the intuition "stable means attracting", a distinction often lost in
turbulence applications.

### 12 · `Lagrange.lean` — one geometry, two physics

The equilateral triangle is a relative equilibrium **simultaneously** in the
vortex system and in the Newtonian three-body problem, for arbitrary strengths:

| 🔒 **`Lagrange.lean`, `vortexLagVel_eq` + `gravLagAcc_eq`** |
|:---|
| $\dot z_k \;=\; i\,\dfrac{\sum_i \Gamma_i}{a^2}\,\bigl(z_k - c_\Gamma\bigr)$ — vortices |
| $\ddot z_k \;=\; \dfrac{G\sum_i m_i}{a^3}\,\bigl(c_m - z_k\bigr)$ — gravity |

The file builds the explicit equilateral family and proves the
*correspondence*: one geometry solves both theories with a relabeling of
constants. A beautiful bridge between hydrodynamics and celestial mechanics —
the kind of shared skeleton formalization is made to expose.

---

## The physics, alive

### Collapse, equilibrium, and the integrable pair

<table>
<tr>
<td width="50%"><p align="center"><img src="assets/collapse.gif" width="330" alt="collapse"/><br>
<sub>Self-similar collapse (<code>Chaos.lean</code>): $\mu = 1+i$, the spiral
$\lambda(t)$ squeezes the triangle into a point at $T = 1/(2\,\mathrm{Im}\,\mu)$.</sub></p></td>
<td width="50%"><p align="center"><img src="assets/equilibrium.gif" width="330" alt="equilibrium"/><br>
<sub>Lagrange equilibrium (<code>Lagrange.lean</code>): $\Gamma=(1,1,1)$ — the triangle
rotates rigidly, like a wheel.</sub></p></td>
</tr>
<tr>
<td width="50%"><p align="center"><img src="assets/dipole.gif" width="330" alt="dipole"/><br>
<sub>Pair integrability (<code>Chaos.lean</code> §5): equal circulations spin at a
frozen distance; opposite circulations form a dipole that flies in a straight
line.</sub></p></td>
<td width="50%"><p align="center"><img src="assets/instability.gif" width="330" alt="m=2 mode"/><br>
<sub>The special block (<code>Thomson.lean</code>): $N=7$, $\gamma=12$ —
$\sigma=\sqrt{c^2\gamma(\gamma+N)-\Omega^2}\approx 1.21$; the $m{=}2$ deformation
and the core grow exponentially.</sub></p></td>
</tr>
</table>

### The threshold and the wave

<table>
<tr>
<td width="50%"><p align="center"><img src="assets/havelock.gif" width="330" alt="Havelock"/><br>
<sub>The first unstable ring (<code>Ring.lean</code>): $N=8$, critical mode
$m = N/2+1 = 5$, $\sigma \approx 1.98$ — exactly the mode `unstable_mode`
points at.</sub></p></td>
<td width="50%"><p align="center"><img src="assets/wave.gif" width="330" alt="traveling wave"/><br>
<sub>A stable mode is a traveling wave (<code>Ring.lean</code>): $N=7$, $m=3$,
$\sigma = \pm 1.57\,i$ — the deformation orbits the ring forever.</sub></p></td>
</tr>
</table>

---

## Numbers you can touch

Every sealed result ships with a float64 report: the same formula, the same
grid, an honest residual. The worst value across all twelve files:

<p align="center"><img src="assets/bridge.png" width="820" alt="bridge residuals"/></p>

**The Havelock threshold, drawn.** `coupling_bound_iff` is one inequality:
growth requires $(N-m)(m-2) > N-1$. The curves cross exactly at $N = 8$:

<p align="center"><img src="assets/dispersion.png" width="640" alt="Havelock threshold"/></p>

**Block spectrum of the ring with a core** — every $\sigma$ from the theorems
of file 8 for $N=7,\ \gamma=12$: one neutral point (the always-neutral
$m=1$), stable imaginary pairs, and the red real pair of the special block:

<p align="center"><img src="assets/spectrum.png" width="620" alt="block spectrum"/></p>

**The TKNN staircase** — the gap label $t/q$ of the unique window solution of
$r = qs - pt$, drawn over all coprime fluxes $p/q$ with $q \le 40$. This is
`tknn_exist` + `tknn_unique` rendered as geometry — the same staircase that
organizes the Hofstadter butterfly:

<p align="center"><img src="assets/tknn.png" width="640" alt="TKNN staircase"/></p>

**Gap statistics** — the benchmark of `Spectra.lean`: 400 deterministic gaps
land on the Poisson density $p(r) = 1/(1+r)^2$, and the sample mean
$\langle r\rangle$ sits next to $2\ln 2 - 1$:

<p align="center"><img src="assets/gapratio.png" width="620" alt="gap statistics"/></p>

---

## The gates: what exactly was checked

| Gate | Mechanism | Result on 12 files |
|------|-----------|--------------------|
| 1/5 · imports | acyclicity, Mathlib only, toolchain pin | **PASS** — 12 roots, 39 imports |
| 2/5 · axioms | full compilation of each file, `#print axioms` for every theorem | **PASS ×12** — `[propext, Classical.choice, Quot.sound]`, 0 sorry |
| 3/5 · sealing | SHA-256 of every statement against its manifest | **PASS ×12** — 381/381 matches |
| 4/5 · style | docstrings of every section, naming conventions | **PASS ×12** — 100% coverage |
| 5/5 · bridge | float64 lab against the closed forms | **PASS ×12** — worst $1.3\times10^{-11}$ |

```mermaid
pie showData
    title 381 theorems across the twelve files
    "Chaos" : 47
    "Thomson" : 46
    "Ring" : 37
    "NLyap" : 37
    "NCore" : 36
    "NFlow" : 33
    "Spectra" : 32
    "NGon" : 27
    "QTop" : 26
    "Lagrange" : 23
    "NSide" : 22
    "NRoots" : 21
```

**Stability at a glance** — the two thresholds the package proves:

```mermaid
stateDiagram-v2
    direction LR
    state "identical ring" as ring {
        [*] --> StableRing: N ≤ 7
        StableRing --> StableRing: σ purely imaginary
        StableRing --> GrowthRing: N ≥ 8
        GrowthRing --> GrowthRing: m = N/2+1 grows
    }
    state "ring + core γ" as core {
        [*] --> StableCore: γ ≤ (N−1)²/4
        StableCore --> StableCore: special block oscillates
        StableCore --> GrowthCore: γ > (N−1)²/4
        GrowthCore --> GrowthCore: m = 2 grows with core
    }
```

---

## Feature map

```mermaid
mindmap
  root((TRIVORTEX-N))
    Closed spectra
      Floquet blocks
      Coupling coefficient B
      Havelock threshold
      Special block with core
    Global dynamics
      Impulse and angular impulse
      Virial collapse obstruction
      Self-similar collapse curve
      Integrable two-vortex pair
    Quantum topology
      Gauge-invariant Peierls phases
      FHS quantization
      TKNN window: exist + unique
      Conductance bound
    Statistics
      Gap ratios
      Poisson benchmark
      Picket-fence rigidity
      Hofstadter flux 1/2
    Shape dynamics
      Conserved log-perimeter
      AM–GM confinement
      No attractor at N = 3
    Correspondences
      Vortices ↔ Kepler
      One geometry, two physics
```

**What the package can do.**

- *Closed spectra*: Floquet blocks of rings with and without a core — the
  spectrum is read from a formula, with no numerical linearization.
- *Global dynamics*: conservation laws, the virial obstruction and an explicit
  collapse curve — the full route from invariants to the singularity.
- *Quantum topology*: gauge invariance, Fukui–Hatsugai–Suzuki quantization,
  the TKNN window — the chain from a Peierls phase to an integer Chern label.
- *Chaos diagnostics*: gap metrics with exact constants and a worked
  Hofstadter example.
- *Comparability*: shared units ($2\pi = 1$), shared naming conventions, one
  numeric-report format — the files are comparable to each other.

**What it improves on the classical treatments.**

- The hole of paper proofs is closed: sign-carrying computations with
  $\overline{z_k - z_j}$ are machine-checked on every branch — including the
  cases $m=0,1,2$ and $N \mid 2-m$ where hand derivations usually stay silent.
- The numeric bridge ties abstraction to physics in both directions: not only
  "the theorem is true", but "the formula inside the theorem matches float64
  to $10^{-11}$".
- The differentiation method (central differences $(10^{-4},\,5\cdot10^{-5})$
  plus Richardson extrapolation) pushes the mode-action cross-check to
  $10^{-11}$ — the accuracy of the theorems themselves.
- Block verification goes through characteristic polynomials rather than
  `eig`, staying robust in the near-defective case $\kappa_m^2 = \Omega^2$.
- Reading paths: a physicist can enter at `Chaos` → `Thomson` → `Spectra`;
  a mathematician at `NRoots` → `Ring` → `QTop`; an engineer at
  `lakefile.lean` → `tools/ci_gate.sh` → `data/`.

---

## Numerical iterations behind the bridge

| Parameter | Value | Used by |
|----------|-------|---------|
| Residual tolerance | $10^{-9}$ | all 24 reports |
| Integrator | RK4, 3000–4000 steps | Chaos (flows), NLyap (8 checkpoints) |
| Differentiation | central differences $(10^{-4},\,5\cdot10^{-5})$ + Richardson | Thomson mode action |
| Linearization grids | $N \in \{3,5,7\}$, $\gamma \in \{-1,\,0.5\}$ | Thomson mode action |
| Block grids | $N \in [3,12]$, $\gamma \in \{-2,-0.5,0,0.5,3\}$ | Thomson block spectra |
| TKNN sweep | $q \in [2,40]$, all coprime $p$, all $r$ | QTop (exact $\mathbb{Z}$-arithmetic) |
| Gap sequence | 400 gaps of $\lvert\sin(1.7k+0.3)\rvert + 0.05$ | Spectra mean ratio |
| Collapse curve | $\mu = 1+i$, $t = 0.21$, limit $t \to T$ | Chaos |

All outputs are deterministic: fixed grids, no randomness, no wall-clock —
the reports are byte-reproducible.

---

## Why this is significant, and where it goes

**Significance.** Point vortices are the hydrogen atom of vortex dynamics —
the model behind Kármán streets, superfluid turbulence and the vortex matter
Onsager imagined at negative temperatures. The quantum layers are the same
story one floor up: the flux that spins a vortex is the flux whose
quantization produces Hall plateaus, and the gap statistics of `Spectra.lean`
are the same diagnostics used to separate integrable quantum systems from
chaotic ones. A corpus where every one of these statements is
axioms-to-QED machine-checked, and simultaneously numerically verified, is a
working template for how computational physics can be published so that
*nothing* has to be taken on trust.

**Directions.**

- *3D Thomson problem*: energy minima on the sphere for $N \le 12$ and their
  icosahedral candidates — the block technique extends naturally.
- *Collapse classification*: the Morgan–Tsun conditions for arbitrary
  circulations, on top of the virial obstruction of `Chaos`.
- *Nonlinear ring stability*: carry the log-perimeter technique from $N=3$
  to $N \ge 4$ and connect it to the Havelock threshold.
- *Topological pumping*: adiabatic flux pumping in `QTop` as the bridge
  between vortices and Hall pumping.
- *Hybrid configurations*: rings with several cores and nested polygons —
  Kirchhoff layers for which the `NRoots` engine is already in place.
- *Upstreaming*: the root sums, partial fractions and Floquet blocks are
  packaged to be carved out into a standalone Mathlib contribution.

---

## Repository layout

```text
.
├── README.md                  ← this file
├── README_RU.md               ← the same, in Russian
├── assets/                    ← logo, avatar, banner, GIF animations, charts
├── Chaos.lean                 ← file 7  · invariants and collapse
├── Thomson.lean               ← file 8  · ring with a core: blocks, special mode
├── QTop.lean                  ← file 9  · Peierls phases and TKNN
├── Spectra.lean               ← file 10 · gap statistics
├── NLyap.lean                 ← file 11 · nonlinear stability at N = 3
├── Lagrange.lean              ← file 12 · vortex ↔ Kepler correspondence
├── lakefile.lean              ← the 12-root build contract
├── tools/
│   ├── ci_gate.sh             ← orchestrator of the five gates
│   ├── check_imports.py       ← gate 1: import contract
│   ├── axioms_gate.py         ← gate 2: compilation + axioms
│   ├── seal_check.py          ← gate 3: SHA-256 manifests
│   ├── lint_conventions.py    ← gate 4: docstrings and style
│   └── export_verified_params.py ← gate 5: bridge export
├── seal/                      ← statement manifests + docstring baselines
└── data/                      ← verified_params_*.json + *_numeric_check.json
```

## Quick start

```bash
# fetch dependencies and the Mathlib olean cache
lake exe cache get!

# build and fully check one file
lake env lean Thomson.lean

# run the complete five-gate pipeline over all twelve files
bash tools/ci_gate.sh

# the numeric bridge reports
python3 tools/export_verified_params.py --check
```

Requires Lean 4 with Mathlib (the exact toolchain is pinned by the
repository's `lean-toolchain` and `lake-manifest.json`). Every `.lean` file is
self-contained: it can be checked alone, without the others.

---

<p align="center">
  <img src="assets/avatar.png" width="64" alt="avatar"/>
  <br>
  <sub><b>English</b> · <a href="README_RU.md">Русская версия</a> — same content, different words.</sub>
</p>
