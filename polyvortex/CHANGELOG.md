# Changelog

All notable changes to the polyvortex mini-repository are documented here.
The format follows Keep a Changelog; this file is excluded from the
markdownlint contract of the parent repository.

## [1.2.0] — 2026-12-05

### Added

- `python/polyvortex/master.py` — the master formula of the second
  generation: the multi-harmonic master form H2 (uniform phase
  choreography, the harmonic profile rho, the shared gauge laws), the
  Theorem B2 threshold family C_Ch* = pi*ln(1 + E(rho)) with the exact
  algebraic excursions E(1) = 1, E(1,1) = 9/8, E(1,1/2) = 3/4,
  E(1,1,1) = (17 + 7*sqrt(7))/27, the sufficient all-phase envelope
  pi*ln(1 + sum rho_m), the Lemma D2 averaged-frequency factor with two
  independent quadrature methods and the H2 compatibility period, the
  k-dependent obstruction spectrum, and the Theorem F closed forms of
  the polygon circulation domain:
  v_t,k = (Gamma_tot - Gamma_k)/(4*pi*R),
  v_r,k = (1/(4*pi*R)) * sum_{j!=k} Gamma_j * cot(pi*(j-k)/N).
- Ladder stages **W8** (master form v2: H1 nesting bit-for-bit, the B2
  family vs the algebraic excursions, the D2 two-method bridge, the
  symmetric-H2 obstruction, the obstruction spectrum register) and
  **W9** (Theorem F: closed forms vs the Kirchhoff RHS at 5.1e-14, the
  equal-Gamma reduction, the arbitrary-Gamma equilateral-triangle
  relative equilibrium Omega = Gamma_tot/(6*pi*R^2) at 3.6e-16, the
  N = 2 pair exception, the N >= 4 non-rigidity exactly linear in the
  circulation contrast, ratio 10.0 at 4.7e-13) — the ladder is now
  W1..W9, all nine stages PASS on the default preset (7.6 s).
- `tests/test_master.py` — 11 new tests (the H2->H1 bit-exact nesting,
  the B2 family against the exact algebraic excursions, the D2 bridge
  and its Lemma-D nesting, the obstruction spectrum shape, the Theorem F
  closed forms, the triangle/pair/non-rigidity registers): the guard is
  now 37 tests.
- `results/protocols/W8_master_form_default.json`,
  `results/protocols/W9_circulation_domain_default.json` — the two new
  committed protocols (suite version 1.2.0).

### Changed

- Version bumped to 1.2.0 across the package; all nine protocols
  regenerated with the new suite version.
- README/README_RU: the master-formula-v2 sections (2.6, 2.7), the
  nine-stage ladder table, the module guide, the 37-test guard table,
  the P4/P5 roadmap update.
- Monograph (RU + EN): new sections 8 (master formula v2: H2, B2, D2)
  and 9 (Theorem F, the circulation domain), the formalization queue
  extended with TW6 and TW7, the protocol summary extended with W8/W9.
- Makefile/python/tests/results READMEs: the W1..W9 and 37-test counts.

### Findings

- The H1 ansatz nests into the master form bit-for-bit (state and
  velocity error 0.0) — the floating-point associativity of the
  single-harmonic reduction is preserved deliberately.
- The multi-harmonic threshold family is exact algebra for M <= 3: the
  B2 boundary flips the sign of the minimum radial factor exactly at
  C_Ch* = pi*ln(1 + E(rho)) for every registered profile.
- The equilateral triangle carries ARBITRARY circulations as a relative
  equilibrium rotating about the circulation center with
  Omega = Gamma_tot/(6*pi*R^2) — certified against the raw Kirchhoff
  RHS, not only the closed forms.
- For N >= 4 the polygon fixture loses rigidity under any circulation
  contrast, and the pairwise residual is exactly linear in the contrast
  (the Kirchhoff RHS is linear in Gamma).

## [1.0.0] — 2026-10-08

### Added

- The self-contained mini-repository `polyvortex/` inside the TRIVORTEX
  framework: the N-vortex extension bench with its own codes, monograph,
  ladder and protocols.
- `python/polyvortex/model.py` — Layer K: vectorized Kirchhoff RHS for N
  vortices, RK4, the integrals H, P, Q, I, the analytic pair-Jacobian and
  the co-rotating stability spectrum.
- `python/polyvortex/ansatz.py` — Layer G: the generalized Theorem 3.1
  closed form (Hypothesis H1), the admissibility threshold
  `C_CH_STAR = pi*ln(2)`, the minimum-radius register and the Section-6
  gauge diagnostic.
- `python/polyvortex/classical.py` — the regular N-gon relative
  equilibria: `omega_N = Gamma*(N-1)/(4*pi*R^2)`, the chord table, the
  unwrap discipline for measured rotation rates.
- `python/polyvortex/ladder.py` — the seven-stage W-ladder:
  W1 anchor (pinned Theorem 3.1 literals at N=3), W2 ring rotation
  (N=2..8), W3 invariant conservation, W4 Havelock stability threshold,
  W5 admissibility, W6 kinematic obstruction, W7 averaged-frequency
  bridge with the T_comp compatibility table.
- `python/polyvortex/runner.py` — the JSON protocol CLI
  (`--preset quick|default|full`, `--stage W1..W7`).
- `tests/` — 26 tests: cross-validation against the parent ladder (RHS,
  invariants, the diagnostic), the Jacobian vs finite differences, the
  pinned literals, the threshold identities, the committed-protocol
  re-derivation ("bound to a run").
- `results/protocols/` — seven committed JSON protocols (default preset),
  deterministic file names.
- `docs/monograph.md` — the research monograph: Theorem B
  (admissibility, pi*ln 2), Lemma C (the radial pair-cancellation
  obstruction), Lemma D (the (1-eps^2)^(-3/2) averaged-frequency
  identity), the D1 compatibility table, the TB1..TW5 formalization
  queue aligned with the parent roadmap T1/T3/T5.
- `Makefile` — ladder / quick / test / lint / clean.

### Findings

- The parent default pair (C_Ch, T) = (1, 2*pi) lies below the
  admissibility threshold pi*ln(2): the closed form crosses r = 0 there
  (structural registers unaffected, polar registers degenerate).
- Hypothesis H1 is dynamically obstructed: the induced radial velocity of
  the symmetric pulsation vanishes identically (Lemma C), and the
  phase-shifted variant fails the shape register linearly with slope
  sqrt(3)/2 while its induced radial velocity scales as ~0.04*eps^2.
- The Havelock threshold is reproduced spectrally: stable N<=7 with
  max Re(lambda) <= 7e-9, unstable N=8 with max Re(lambda) = +0.450.
- Cross-ladder handshake: omega_N at (N=7, R=1, Gamma=1) equals
  6/(4*pi) = 3/(2*pi) = 0.477464829275686 — the parent's registered
  Lagrange literal (locked by a unit test).

## [1.1.0] — 2026-10-08

### Added

- `python/polyvortex/figures.py` — the publication figure factory: four
  300 dpi PNG figures + the architecture scheme SVG, every plotted register
  read from the committed W1..W7 protocols; the `make figures` target.
- `figures/` — fig01 two layers, fig02 ring rotation, fig03 stability scan,
  fig04 admissibility + D1, scheme_polyvortex.svg.
- `docs/monograph/` — the big research monograph in two renditions
  (monograph_RU.md new full translation; monograph_EN.md moved from
  docs/monograph.md) and its DOCX + PDF renditions (LibreOffice pipeline,
  field TOCs, embedded figures).
- `docs/monographs/` — the theorem monograph edition: five separate
  bilingual monographs (Theorems A, B, E; Lemmas C, D), each with the
  statement, the full proof, the protocol certification, the discussion,
  the roadmap link and the references — 20 files (RU + EN, DOCX + PDF).

### Changed

- Version bumped to 1.1.0 across the package; the committed protocols
  regenerated with the new suite version.
- README/README_RU: the publication-stack section and the updated layout.
