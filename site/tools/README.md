# Site tooling

TRIVORTEX ships a static site in `docs/site/`. It is pure HTML, CSS and
JavaScript: no bundler, no build step at serve time and no third-party CDN —
three.js, KaTeX and both variable fonts are vendored inside the repository,
so the site renders identically offline and on GitHub Pages.

This directory holds the tooling that produced it. Everything here is
optional for a reader: the committed `docs/site/` tree is the artefact.

## Files

- `build_site.py` — assembles the fourteen pages from the fragments in
  `pages/` into one shell (head, navigation, footer, runtime scripts).
- `pages/` — the page fragments (`*.html`) and their per-page modules
  (`*.js`).
- `test_physics.mjs` — numerical self-test of the browser physics module.
- `validate_site.py` — renders every page in headless Chromium and checks
  status codes, console errors, failed requests and canvas pixels.
- `smoke_scenes.py` — mounts every 3D scene and reports console errors.
- `smoke.html` — the page that `smoke_scenes.py` drives.

## Commands

Build the site from the fragments:

```bash
python3 docs/tools/build_site.py
```

Run the physics self-test (needs Node.js):

```bash
node docs/tools/test_physics.mjs
```

Render-check the site (needs Playwright with Chromium):

```bash
python3 docs/tools/validate_site.py
python3 docs/tools/validate_site.py --pages index.html,theory.html
```

Mount every 3D scene headless:

```bash
python3 docs/tools/smoke_scenes.py
```

The same commands are wired into the top-level Makefile as `make site-build`,
`make site-test`, `make site-validate` and `make site-smoke`.

## The physics module

`docs/site/assets/js/physics.js` is the single source of truth for every
number the site displays: the Kirchhoff point-vortex equations and their RK4
integrator, the conserved integrals, the closed form of Theorem 3.1, the
Lagrange equilateral solution, the N-gon ring, the complex Hermitian Jacobi
eigensolver behind the Hofstadter spectrum, the Newtonian figure-eight
choreography, the CR3BP and its Poincare section, and the Klein quartic with
its PSL(2,7) certificate.

`test_physics.mjs` re-runs the published tolerances against that module, so
the browser reproduces the numbers the repository certifies.
