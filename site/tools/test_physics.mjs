/**
 * Numerical self-test of the site physics module.
 *
 * These are the same checks the repository's ladder performs in Python —
 * re-run here to guarantee the browser reproduces the published numbers.
 *
 * Usage:
 *     node docs/tools/test_physics.mjs
 */
import * as P from '../site/assets/js/physics.js';

let failures = 0;
const ok = (name, cond, detail = '') => {
  if (cond) console.log(`  PASS  ${name}${detail ? '  ' + detail : ''}`);
  else { console.log(`  FAIL  ${name}  ${detail}`); failures++; }
};
const near = (a, b, tol) => Math.abs(a - b) <= tol;

console.log('\nTRIVORTEX — site physics self-test\n');

/* ---------------------------------------------------------------- V1 */
console.log('V1 · Theorem 3.1 closed form');
{
  const r = P.theorem31Residuals(1, P.TAU, 400);
  ok('separation residual ≤ 1e-12', r.sepErr <= 1e-12, r.sepErr.toExponential(2));
  ok('periodicity residual ≤ 1e-12', r.perErr <= 1e-12, r.perErr.toExponential(2));
  ok('ω reference value', near(r.omega, 1.3748022274393588, 1e-15), r.omega.toFixed(16));
  ok('ε reference value', near(r.eps, 2.6680737914285615, 1e-15), r.eps.toFixed(16));
}

/* ---------------------------------------------------------------- V2 */
console.log('V2 · Lagrange equilateral twin');
{
  const a = 1, gamma = 1;
  const w = P.lagrangeOmega(gamma, a);
  ok('ω_L = 3Γ/2πa²', near(w, 3 / (2 * Math.PI), 1e-15), w.toFixed(16));

  const gammas = [1, 1, 1];
  let state = P.lagrangeTriangle(a, gamma);
  const dt = 1e-4;
  const steps = 60000;
  const c0 = [(state[0] + state[2] + state[4]) / 3, (state[1] + state[3] + state[5]) / 3];
  let prevAng = Math.atan2(state[1] - c0[1], state[0] - c0[0]);
  let acc = 0;
  for (let i = 0; i < steps; i++) {
    state = P.rk4Step(state, gammas, dt);
    const c = [(state[0] + state[2] + state[4]) / 3, (state[1] + state[3] + state[5]) / 3];
    const ang = Math.atan2(state[1] - c[1], state[0] - c[0]);
    let d = ang - prevAng;
    while (d > Math.PI) d -= P.TAU;
    while (d < -Math.PI) d += P.TAU;
    acc += d;
    prevAng = ang;
  }
  const measured = acc / (steps * dt);
  ok('measured ω vs analytic', near(measured, w, w * 1e-6),
    `${measured.toFixed(12)} vs ${w.toFixed(12)} (rel ${(Math.abs(measured - w) / w).toExponential(2)})`);
  ok('shape residual ≤ 1e-10', P.triangleShapeError(state) <= 1e-10,
    P.triangleShapeError(state).toExponential(2));
}

/* -------------------------------------------------------------- V3/V4 */
console.log('V3–V4 · vortex integrals');
for (const [label, gammas] of [['equal Γ', [1, 1, 1]], ['Γ = (1,2,3)', [1, 2, 3]]]) {
  let state = gammas.length === 3 && label === 'equal Γ'
    ? P.lagrangeTriangle(1.3, 1)
    : [0.0, 0.0, 1.7, 0.4, 2.6, 1.9];
  const hist = [];
  for (let i = 0; i < 4000; i++) {
    state = P.rk4Step(state, gammas, 1e-3);
    if (i % 10 === 0) hist.push(state.slice());
  }
  const drift = P.integralDrift(hist, gammas);
  const worst = Math.max(drift.H, drift.P, drift.Q, drift.I);
  ok(`${label}: worst integral drift ≤ 1e-10`, worst <= 1e-10, worst.toExponential(2));
}

/* ---------------------------------------------------------- polyvortex */
console.log('W2 · N-gon ring');
{
  for (const N of [3, 4, 5, 7, 8]) {
    const R = 2, gamma = 1;
    const w = P.omegaN(N, gamma, R);
    const gammas = new Array(N).fill(gamma);
    let state = [];
    P.nGonRing(N, R).forEach(([x, y]) => state.push(x, y));
    const dt = 2e-4, steps = 40000;
    const c0 = [0, 0];
    let prevAng = Math.atan2(state[1], state[0]);
    let acc = 0;
    for (let i = 0; i < steps; i++) {
      state = P.rk4Step(state, gammas, dt);
      let cx = 0, cy = 0;
      for (let k = 0; k < N; k++) { cx += state[2 * k]; cy += state[2 * k + 1]; }
      cx /= N; cy /= N;
      const ang = Math.atan2(state[1] - cy, state[0] - cx);
      let d = ang - prevAng;
      while (d > Math.PI) d -= P.TAU;
      while (d < -Math.PI) d += P.TAU;
      acc += d;
      prevAng = ang;
    }
    const measured = acc / (steps * dt);
    const rel = Math.abs(measured - w) / w;
    ok(`N=${N}: ω_N matches`, rel < 1e-6, `rel ${rel.toExponential(2)}`);
  }
}

/* ------------------------------------------------- Hermitian eigensolver */
console.log('Eigen · complex Hermitian Jacobi');
{
  const n = 14;
  const re = new Float64Array(n * n), im = new Float64Array(n * n);
  let seed = 12345;
  const rnd = () => ((seed = (seed * 1664525 + 1013904223) >>> 0) / 4294967296 - 0.5);
  for (let i = 0; i < n; i++)
    for (let j = 0; j < n; j++) {
      re[i * n + j] = rnd();
      im[i * n + j] = rnd();
    }
  for (let i = 0; i < n; i++)
    for (let j = i + 1; j < n; j++) {
      const a = i * n + j, b = j * n + i;
      const rr = 0.5 * (re[a] + re[b]), ii = 0.5 * (im[a] - im[b]);
      re[a] = rr; im[a] = ii; re[b] = rr; im[b] = -ii;
    }
  for (let i = 0; i < n; i++) im[i * n + i] = 0; // a Hermitian matrix has a real diagonal
  const { values, vectorsRe, vectorsIm } = P.hermitianEigen(re, im, n);

  // A v = λ v
  let maxRes = 0;
  for (let k = 0; k < n; k++) {
    for (let i = 0; i < n; i++) {
      let sr = 0, si = 0;
      for (let j = 0; j < n; j++) {
        const ar = re[i * n + j], ai = im[i * n + j];
        const vr = vectorsRe[j * n + k], vi = vectorsIm[j * n + k];
        sr += ar * vr - ai * vi;
        si += ar * vi + ai * vr;
      }
      const vr = vectorsRe[i * n + k], vi = vectorsIm[i * n + k];
      const lr = values[k] * vr, li = values[k] * vi;
      maxRes = Math.max(maxRes, Math.hypot(sr - lr, si - li));
    }
  }
  ok('A·v = λ·v residual', maxRes < 1e-9, maxRes.toExponential(2));

  // orthonormality
  let maxOrth = 0;
  for (let a = 0; a < n; a++)
    for (let b = 0; b < n; b++) {
      let sr = 0, si = 0;
      for (let j = 0; j < n; j++) {
        const ar = vectorsRe[j * n + a], ai = vectorsIm[j * n + a];
        const br = vectorsRe[j * n + b], bi = vectorsIm[j * n + b];
        sr += ar * br + ai * bi;
        si += ar * bi - ai * br;
      }
      maxOrth = Math.max(maxOrth, Math.hypot(sr - (a === b ? 1 : 0), si));
    }
  ok('eigenvectors orthonormal', maxOrth < 1e-10, maxOrth.toExponential(2));

  const sorted = values.every((v, i) => i === 0 || v >= values[i - 1] - 1e-12);
  ok('eigenvalues sorted', sorted);
}

/* --------------------------------------------------------- Hofstadter */
console.log('Hofstadter · spectrum');
{
  const t0 = Date.now();
  const { re, im, n } = P.buildHofstadter(9, 3, 0.35, 0.8);
  const { values } = P.hermitianEigen(re, im, n);
  const span = values[n - 1] - values[0];
  ok('spectrum finite and non-degenerate span', span > 1 && Number.isFinite(span), `span ${span.toFixed(4)}`);
  const st = P.spectralStats(values);
  ok('⟨r⟩ close to 1', near(st.rBar, 1, 0.15), st.rBar.toFixed(4));
  console.log(`  (${Date.now() - t0} ms for L=9)`);
}

/* ------------------------------------------------------------- Klein */
console.log('Klein · PSL(2,7) certificate and {7,3} tessellation');
{
  const cert = P.psl27Certificate();
  ok('|PSL(2,7)| = 168', cert.order === 168, String(cert.order));
  ok('21 involutions', cert.involutions === 21, String(cert.involutions));
  ok('56 elements of order 3', cert.order3 === 56, String(cert.order3));
  ok('(2,3,7) witness: |ab| = 7', cert.witness.abOrder === 7, String(cert.witness.abOrder));
  ok('Klein map V = 56', cert.V === 56, String(cert.V));
  ok('Klein map E = 84', cert.E === 84, String(cert.E));
  ok('Klein map F = 24', cert.F === 24, String(cert.F));
  ok('V − E + F = −4', cert.chi === -4, String(cert.chi));
  ok('genus 3', cert.genus === 3, String(cert.genus));

  const t = P.kleinTessellation((2 * Math.PI) / 3, 40);
  ok('tessellation patch grows', t.F >= 24, `${t.F} faces, ${t.V} vertices, ${t.E} edges`);
  ok('patch faces are heptagons', t.faces.every((f) => f.verts.length === 7));

  const reg = P.gravimetricRegister();
  ok('Σα_i = 8π exactly', Math.abs(reg.closure) < 1e-12, reg.closure.toExponential(2));
  ok('12 gravimetric registers', reg.bodies.length === 12);
}

/* ------------------------------------------------------------ presets */
console.log('Presets · real systems');
{
  ok('6 presets', P.PRESETS.length === 6);
  const p = P.PRESETS[0];
  ok('Sun–Earth–Moon masses', p.masses[0] > 1e30 && p.masses[2] < 1e23);
}

/* ------------------------------------------------------ figure-eight */
console.log('Figure-eight · Newtonian choreography');
{
  const T = P.FIGURE_EIGHT_PERIOD;
  ok('period reference value', near(T, 6.32591398, 1e-8), T.toFixed(8));

  const closure = P.figureEightClosure(1e-3);
  ok('closure error after one period ≤ 1e-6', closure <= 1e-6, closure.toExponential(2));

  const path = P.figureEightPath({ dt: 0.0025, frames: 720 });
  ok('path sampled over one period', path.length > 600, `${path.length} frames`);
  ok('path contains no NaN/Infinity', path.every((f) => f.every(Number.isFinite)));

  const rmax = Math.max(...path.map((f) => Math.hypot(f[0], f[1])));
  ok('figure-eight extent ≈ 1.081', near(rmax, 1.08102, 1e-4), rmax.toFixed(6));

  const refined = P.figureEightClosure(1e-4, P.FIGURE_EIGHT_PERIOD_REFINED);
  ok('refined period closes to ≤ 1e-8', refined <= 1e-8, refined.toExponential(2));

  const com = path.map((f) => [(f[0] + f[2] + f[4]) / 3, (f[1] + f[3] + f[5]) / 3]);
  const comMax = Math.max(...com.map((c) => Math.hypot(c[0], c[1])));
  ok('centre of mass stays at the origin', comMax < 1e-12, comMax.toExponential(2));
}

/* ------------------------------------------------------ Poincare section */
console.log('Poincare · CR3BP transverse section');
{
  const mu = 0.01215, xSec = 0.5 - mu;
  const orbit = P.poincareOrbit(mu, xSec, 0.32, 24000, 0.005, 0.6, 0.42, -0.05);
  ok('single trial orbit crosses the section', orbit !== null && orbit.length > 10,
     orbit ? `${orbit.length} crossings` : 'orbit escaped');
  ok('crossings are finite', orbit.every(([y, vy]) => Number.isFinite(y) && Number.isFinite(vy)));
  ok('crossings stay inside the section window',
     orbit.every(([y]) => Math.abs(y) < 1.6));

  const sec = P.poincareSection(mu, xSec, 24000, 0.005, 0.42, 0.32, 18);
  ok('section has a few hundred crossings', sec.length > 150, `${sec.length} points`);
  ok('section is finite', sec.every(([y, vy]) => Number.isFinite(y) && Number.isFinite(vy)));
  const span = Math.max(...sec.map((p) => Math.abs(p[0]))) - Math.min(...sec.map((p) => p[0]));
  ok('section spans the section window', span > 0.5, `Δy = ${span.toFixed(3)}`);
}

console.log(`\n${failures === 0 ? 'ALL CHECKS PASSED' : failures + ' CHECK(S) FAILED'}\n`);
process.exit(failures === 0 ? 0 : 1);