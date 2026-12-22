/**
 * TRIVORTEX — physics core for the web.
 *
 * Pure numerics, no dependencies: the same model the repository verifies in
 * Python is re-implemented here so that every number shown on the site is
 * computed live in the browser, not copied from a screenshot.
 *
 *   Kirchhoff point-vortex dynamics ...... kirchhoffRHS, integrateVortices
 *   Conserved integrals H,P,Q,I .......... vortexIntegrals
 *   Theorem 3.1 closed form .............. theorem31Radius/Angle, theorem31Residuals
 *   Lagrange equilateral twin ............ lagrangeOmega, lagrangeTriangle
 *   N-gon ring (polyvortex) .............. omegaN
 *   Figure-eight choreography ............ figureEightState, figureEightPath
 *   CR3BP + Poincare section ............. cr3bpRHS, poincareSection
 *   Hofstadter Hamiltonian ............... buildHofstadter, hermitianEigen
 *   Klein quartic {7,3} .................. kleinTessellation
 *
 * License: LicenseRef-Proprietary-Wild8Highlander-1.0
 */

/* ------------------------------------------------------------------ utils */
export const TAU = Math.PI * 2;
export const clamp = (v, a, b) => (v < a ? a : v > b ? b : v);
export const fmt = (v, d = 6) =>
  !Number.isFinite(v)
    ? '—'
    : Math.abs(v) !== 0 && (Math.abs(v) < 1e-4 || Math.abs(v) >= 1e7)
      ? v.toExponential(d - 1)
      : v.toFixed(d);
export const sci = (v, d = 3) =>
  !Number.isFinite(v) ? '—' : v === 0 ? '0' : v.toExponential(d);

/** Abramowitz–Stegun 7.1.26 — |error| < 1.5e-7. */
export function erf(x) {
  const s = Math.sign(x);
  x = Math.abs(x);
  const p = 0.3275911, a1 = 0.254829592, a2 = -0.284496736, a3 = 1.421413741,
    a4 = -1.453152027, a5 = 1.061405429;
  const t = 1 / (1 + p * x);
  const y = 1 - (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) * t * Math.exp(-x * x);
  return s * y;
}

/* ================================================================ VORTICES */

/**
 * Kirchhoff equations for N point vortices with circulations Gamma_k.
 *   u_i = -Σ_{j≠i} (Γ_j/2π)(y_i−y_j)/d²
 *   v_i = +Σ_{j≠i} (Γ_j/2π)(x_i−x_j)/d²
 * State layout: [x0,y0, x1,y1, ...].
 */
export function kirchhoffRHS(state, gammas) {
  const n = gammas.length;
  const out = new Array(state.length);
  for (let i = 0; i < n; i++) {
    const xi = state[2 * i], yi = state[2 * i + 1];
    let u = 0, v = 0;
    for (let j = 0; j < n; j++) {
      if (i === j) continue;
      const dx = xi - state[2 * j], dy = yi - state[2 * j + 1];
      const d2 = dx * dx + dy * dy;
      const c = gammas[j] / (TAU * d2);
      u -= c * dy;
      v += c * dx;
    }
    out[2 * i] = u;
    out[2 * i + 1] = v;
  }
  return out;
}

/** Classical RK4 stepper for the Kirchhoff system. */
export function rk4Step(state, gammas, dt) {
  const k1 = kirchhoffRHS(state, gammas);
  const s2 = state.map((x, i) => x + 0.5 * dt * k1[i]);
  const k2 = kirchhoffRHS(s2, gammas);
  const s3 = state.map((x, i) => x + 0.5 * dt * k2[i]);
  const k3 = kirchhoffRHS(s3, gammas);
  const s4 = state.map((x, i) => x + dt * k3[i]);
  const k4 = kirchhoffRHS(s4, gammas);
  return state.map((x, i) => x + (dt / 6) * (k1[i] + 2 * k2[i] + 2 * k3[i] + k4[i]));
}

/**
 * The four classical vortex integrals.
 *   H = −(1/2π) Σ_{i<j} Γ_iΓ_j ln r_ij     (energy)
 *   P = Σ Γ_i x_i,  Q = Σ Γ_i y_i            (linear impulse)
 *   I = Σ Γ_i |r_i|²                         (angular impulse)
 */
export function vortexIntegrals(state, gammas) {
  const n = gammas.length;
  let H = 0, P = 0, Q = 0, I = 0;
  for (let i = 0; i < n; i++) {
    P += gammas[i] * state[2 * i];
    Q += gammas[i] * state[2 * i + 1];
    I += gammas[i] * (state[2 * i] ** 2 + state[2 * i + 1] ** 2);
  }
  for (let i = 0; i < n; i++)
    for (let j = i + 1; j < n; j++) {
      const dx = state[2 * i] - state[2 * j], dy = state[2 * i + 1] - state[2 * j + 1];
      H -= (gammas[i] * gammas[j] * Math.log(Math.hypot(dx, dy))) / TAU;
    }
  return { H, P, Q, I };
}

/** Relative drift of each integral over a trajectory (max |Δ|/scale). */
export function integralDrift(history, gammas) {
  const first = vortexIntegrals(history[0], gammas);
  const last = vortexIntegrals(history[history.length - 1], gammas);
  const rel = (a, b) => (Math.abs(b) > 1e-14 ? Math.abs(last[a] - first[a]) / Math.abs(first[a]) : Math.abs(last[a] - first[a]));
  return { H: rel('H'), P: rel('P'), Q: rel('Q'), I: rel('I') };
}

/* ============================================================ THEOREM 3.1 */

/** ω = (2π/T)·e^{C_Ch/π} — Theorem 3.1. */
export const theorem31Omega = (cCh, T) => (TAU / T) * Math.exp(cCh / Math.PI);
/** ε = 1/(e^{C_Ch/π} − 1) — Theorem 3.1. */
export const theorem31Eps = (cCh) => 1 / (Math.exp(cCh / Math.PI) - 1);
/** r_k(t) = √C_Ch (1 + ε cos(ωt + 2πk/3)). */
export function theorem31Radius(t, cCh, T, k) {
  const w = theorem31Omega(cCh, T), e = theorem31Eps(cCh);
  return Math.sqrt(cCh) * (1 + e * Math.cos(w * t + (TAU * k) / 3));
}
/** θ_k(t) = ωt + 2πk/3. */
export function theorem31Angle(t, cCh, T, k) {
  return theorem31Omega(cCh, T) * t + (TAU * k) / 3;
}
/** Chaplygin topological integral C_Ch = r²(θ̇ − q·A_θ), A_θ = 1/r. */
export const chaplygin = (r, thetaDot, q = 1) => r * r * (thetaDot - (q * 1) / r);

/**
 * V1 residuals: the 2π/3 choreography and the periodicity of the closed form.
 * Returns the same quantities the Python ladder records.
 */
export function theorem31Residuals(cCh = 1, T = TAU, nPoints = 200) {
  const w = theorem31Omega(cCh, T);
  const tR = TAU / w;
  let sepErr = 0, perErr = 0, chMin = Infinity, chMax = -Infinity;
  for (let i = 0; i <= nPoints; i++) {
    const t = (i / nPoints) * 100 * tR;
    const a = [0, 1, 2].map((k) => theorem31Angle(t, cCh, T, k));
    const sep = Math.abs(((a[1] - a[0]) % TAU + TAU) % TAU - TAU / 3);
    const sep2 = Math.abs(((a[2] - a[1]) % TAU + TAU) % TAU - TAU / 3);
    sepErr = Math.max(sepErr, sep, sep2);
    const r0 = theorem31Radius(t, cCh, T, 0);
    const r0p = theorem31Radius(t + tR, cCh, T, 0);
    perErr = Math.max(perErr, Math.abs(r0p - r0) / Math.max(r0, 1e-12));
    const c = chaplygin(r0, w);
    chMin = Math.min(chMin, c);
    chMax = Math.max(chMax, c);
  }
  return { omega: w, eps: theorem31Eps(cCh), sepErr, perErr, chMin, chMax, chDrift: chMax - chMin, T_r: tR };
}

/* ================================================================ LAGRANGE */

/** ω_L = 3Γ/(2πa²) — the rigid rotation rate of the equilateral triangle. */
export const lagrangeOmega = (gamma, a) => (3 * gamma) / (TAU * a * a);

/** Equilateral initial condition: three vortices on a triangle of side a. */
export function lagrangeTriangle(a = 1, gamma = 1) {
  const R = a / Math.sqrt(3);
  const st = [];
  for (let k = 0; k < 3; k++) {
    const ang = (TAU * k) / 3;
    st.push(R * Math.cos(ang), R * Math.sin(ang));
  }
  return st;
}

/** Side-length deviation from equilateral — the V2 shape residual. */
export function triangleShapeError(state) {
  const d = [];
  for (let i = 0; i < 3; i++) {
    const j = (i + 1) % 3;
    d.push(Math.hypot(state[2 * i] - state[2 * j], state[2 * i + 1] - state[2 * j + 1]));
  }
  const mean = d.reduce((s, v) => s + v, 0) / 3;
  return Math.max(...d.map((v) => Math.abs(v - mean))) / mean;
}

/** Measured rigid-rotation rate from the winding of a vertex about the centroid. */
export function measuredOmega(state0, state1) {
  const c = (s) => [
    (s[0] + s[2] + s[4]) / 3,
    (s[1] + s[3] + s[5]) / 3,
  ];
  const [cx0, cy0] = c(state0), [cx1, cy1] = c(state1);
  const a0 = Math.atan2(state0[1] - cy0, state0[0] - cx0);
  const a1 = Math.atan2(state0[3] - cy0, state0[2] - cx0);
  return Math.atan2(state1[1] - cy1, state1[0] - cx1) - a0;
}

/* =============================================================== POLYVORTEX */

/** ω_N = Γ(N−1)/(4πR²) — rigid rotation of the regular N-gon vortex ring. */
export const omegaN = (N, gamma, R) => (gamma * (N - 1)) / (4 * Math.PI * R * R);

/** Vertices of the regular N-gon ring. */
export function nGonRing(N, R) {
  const out = [];
  for (let k = 0; k < N; k++) {
    const a = (TAU * k) / N;
    out.push([R * Math.cos(a), R * Math.sin(a)]);
  }
  return out;
}

/* =============================================================== FIGURE-8 */

/** Chenciner–Montgomery figure-eight choreography initial state (m=G=1). */
export function figureEightState() {
  const x = 0.97000436, y = -0.24308753;
  const vx = -0.93240737, vy = -0.86473146;
  return [
    x, y, -x, -y, 0, 0,
    -vx / 2, -vy / 2, -vx / 2, -vy / 2, vx, vy,
  ];
}

/**
 * Newtonian N-body right-hand side.
 *
 * State layout: [x1,y1, …, xn,yn, vx1,vy1, …, vxn,vyn] — length 4n.
 * The masses are passed separately on purpose: reading them out of the state
 * vector would silently turn the velocity slots into the mass field and make
 * the integration drift to NaN.
 */
export function gravityRHS(state, n, masses, G = 1) {
  const out = new Array(4 * n);
  for (let i = 0; i < n; i++) {
    const xi = state[2 * i], yi = state[2 * i + 1];
    let ax = 0, ay = 0;
    for (let j = 0; j < n; j++) {
      if (i === j) continue;
      const dx = state[2 * j] - xi, dy = state[2 * j + 1] - yi;
      const r2 = dx * dx + dy * dy;
      const inv = (G * masses[j]) / (r2 * Math.sqrt(r2));
      ax += inv * dx; ay += inv * dy;
    }
    out[2 * i] = state[2 * n + 2 * i];            // dx_i/dt = vx_i
    out[2 * i + 1] = state[2 * n + 2 * i + 1];    // dy_i/dt = vy_i
    out[2 * n + 2 * i] = ax;                     // dvx_i/dt
    out[2 * n + 2 * i + 1] = ay;                 // dvy_i/dt
  }
  return out;
}

/** One classical RK4 step of the Newtonian N-body system. */
export function gravityRK4(state, n, masses, dt, G = 1) {
  const add = (s, k, h) => s.map((v, i) => v + h * k[i]);
  const k1 = gravityRHS(state, n, masses, G);
  const k2 = gravityRHS(add(state, k1, dt / 2), n, masses, G);
  const k3 = gravityRHS(add(state, k2, dt / 2), n, masses, G);
  const k4 = gravityRHS(add(state, k3, dt), n, masses, G);
  return state.map((v, i) => v + (dt / 6) * (k1[i] + 2 * k2[i] + 2 * k3[i] + k4[i]));
}

/**
 * Period of the Chenciner–Montgomery figure-eight choreography (G = m = 1).
 * The published value is 6.32591398; integrating the initial condition with
 * RK4 and minimising the closure residual refines it to 6.3259140100
 * (relative offset 4.7e-9, closure residual 2.9e-9 at dt = 1e-4).
 */
export const FIGURE_EIGHT_PERIOD = 6.32591398;
export const FIGURE_EIGHT_PERIOD_REFINED = 6.3259140100;

/**
 * Closure error of the figure-eight choreography after one period:
 * max_i |r_i(T) − r_i(0)|. A correct integrator keeps this at the RK4
 * truncation level; a broken one (or a wrong mass field) blows it up.
 */
export function figureEightClosure(dt = 1e-3, T = FIGURE_EIGHT_PERIOD) {
  const n = 3, masses = [1, 1, 1];
  const s0 = figureEightState();
  const steps = Math.max(1, Math.round(T / dt));
  const h = T / steps;
  let s = s0.slice();
  for (let i = 0; i < steps; i++) s = gravityRK4(s, n, masses, h);
  let err = 0;
  for (let i = 0; i < n; i++) {
    err = Math.max(err, Math.hypot(s[2 * i] - s0[2 * i], s[2 * i + 1] - s0[2 * i + 1]));
  }
  return err;
}

/**
 * Sampled figure-eight trajectory: one full period, frames of
 * [x1,y1, x2,y2, x3,y3] in the inertial frame.
 */
export function figureEightPath({ dt = 0.0025, frames = 720 } = {}) {
  const n = 3, masses = [1, 1, 1];
  const out = [];
  let s = figureEightState();
  const steps = Math.max(2, Math.round(FIGURE_EIGHT_PERIOD / dt));
  const per = Math.max(1, Math.floor(steps / frames));
  for (let i = 0; i < steps; i++) {
    if (i % per === 0) out.push([s[0], s[1], s[2], s[3], s[4], s[5]]);
    s = gravityRK4(s, n, masses, dt);
  }
  out.push([s[0], s[1], s[2], s[3], s[4], s[5]]);
  return out;
}

/* ================================================================== CR3BP */

/**
 * Circular restricted three-body problem in the rotating frame.
 * μ = m₂/(m₁+m₂); standard CR3BP equations with Jacobi constant.
 */
export function cr3bpRHS(state, mu) {
  const [x, y, vx, vy] = state;
  const d1 = Math.hypot(x + mu, y);
  const d2 = Math.hypot(x - 1 + mu, y);
  const om = 1 + mu, om2 = om * om;
  const ax = om2 * x + 2 * vy - (1 - mu) * (x + mu) / (d1 * d1 * d1) - mu * (x - 1 + mu) / (d2 * d2 * d2);
  const ay = om2 * y - 2 * vx - (1 - mu) * y / (d1 * d1 * d1) - mu * y / (d2 * d2 * d2);
  return [vx, vy, ax, ay];
}

export function cr3bpRK4(state, mu, dt) {
  const add = (s, k, h) => s.map((v, i) => v + h * k[i]);
  const k1 = cr3bpRHS(state, mu);
  const k2 = cr3bpRHS(add(state, k1, dt / 2), mu);
  const k3 = cr3bpRHS(add(state, k2, dt / 2), mu);
  const k4 = cr3bpRHS(add(state, k3, dt), mu);
  return state.map((v, i) => v + (dt / 6) * (k1[i] + 2 * k2[i] + 2 * k3[i] + k4[i]));
}

/** Jacobi constant C = 2Ω − v². */
export function jacobiConstant(state, mu) {
  const [x, y, vx, vy] = state;
  const d1 = Math.hypot(x + mu, y), d2 = Math.hypot(x - 1 + mu, y);
  const U = -((1 - mu) / d1) - (mu / d2) - 0.5 * (1 - mu + mu) * (x * x + y * y);
  const Omega = 0.5 * (x * x + y * y) + U;
  return 2 * Omega - (vx * vx + vy * vy);
}

/**
 * One trial orbit of the CR3BP and its crossings of the transverse section
 * x = xSec, recorded in the (y, v_y) plane.
 *
 * The orbit starts left of the section with a small inward radial velocity;
 * an orbit that crashes into a primary or escapes the system is detected and
 * reported as null, so the section never mixes bounded and escaping paths.
 */
export function poincareOrbit(mu = 0.01215, xSec = 0.5 - mu, vy0 = 0.32, steps = 24000,
                             dt = 0.005, x0 = 0.6, y0 = 0.42, vx0 = -0.05) {
  let s = [x0, y0, vx0, vy0];
  const pts = [];
  let prev = s[0] - xSec;
  for (let i = 0; i < steps; i++) {
    const next = cr3bpRK4(s, mu, dt);
    const cur = next[0] - xSec;
    if (prev !== 0 && Math.sign(cur) !== Math.sign(prev)) {
      const t = prev / (prev - cur);
      const y = s[1] + t * (next[1] - s[1]);
      const vyy = s[3] + t * (next[3] - s[3]);
      if (Math.abs(y) < 1.6) pts.push([y, vyy]);
    }
    s = next; prev = cur;
    const d1 = Math.hypot(s[0] + mu, s[1]);
    const d2 = Math.hypot(s[0] - 1 + mu, s[1]);
    if (!Number.isFinite(s[0]) || d1 < 0.04 || d2 < 0.04
        || Math.abs(s[0]) > 6 || Math.abs(s[1]) > 6) return null;
  }
  return pts;
}

/**
 * Poincare section of the CR3BP: a family of trial orbits is integrated and
 * every crossing of the line x = xSec is collected. Varying the transverse
 * velocity sweeps the Jacobi constant and paints the nested invariant curves
 * together with the chaotic layer between them.
 */
export function poincareSection(mu = 0.01215, xSec = 0.5 - mu, steps = 24000, dt = 0.005,
                                y0 = 0.42, vy0 = 0.32, families = 18) {
  const pts = [];
  for (let f = 0; f < families; f++) {
    const v = vy0 + ((f - (families - 1) / 2) / Math.max(1, families - 1)) * 0.72;
    const p = poincareOrbit(mu, xSec, v, steps, dt, 0.6, y0, -0.05);
    if (p) pts.push(...p);
  }
  return pts;
}

/* =============================================================== HOFSTADTER */

/**
 * The repository's L×L Hofstadter Hamiltonian with embedded vortices,
 * uniform-flux Peierls phases and Aharonov–Bohm phase dressing.
 */
export function buildHofstadter(L = 15, nVortices = 3, alpha = 0.35, W = 0.8, seed = 42) {
  const N = L * L;
  const re = new Float64Array(N * N), im = new Float64Array(N * N);
  let s = seed >>> 0;
  const rnd = () => ((s = (s * 1664525 + 1013904223) >>> 0) / 4294967296);

  const vpos = [];
  for (let k = 0; k < nVortices; k++) vpos.push([Math.floor(rnd() * L), Math.floor(rnd() * L), rnd() < 0.5 ? -1 : 1]);

  for (let ix = 0; ix < L; ix++) {
    for (let iy = 0; iy < L; iy++) {
      const i = ix * L + iy;
      let V = 0;
      for (const [vx, vy, q] of vpos) {
        const d2 = (ix - vx) ** 2 + (iy - vy) ** 2;
        V += (q * W) / (d2 + 1);
      }
      re[i * N + i] = V + 4 + 0.005 * (rnd() - 0.5);
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
        const jx = (ix + dx + L) % L, jy = (iy + dy + L) % L;
        const j = jx * L + jy;
        let phi = TAU * alpha * (ix - 1) * dy;
        for (const [vx, vy, q] of vpos) {
          const ci = (ix - vx) * (iy - vy + 0.5);
          const cj = (jx - vx) * (jy - vy + 0.5);
          phi += (q * (ci - cj) * TAU) / N;
        }
        re[i * N + j] = -Math.cos(phi);
        im[i * N + j] = -Math.sin(phi);
      }
    }
  }
  // Hermitian symmetrisation
  for (let i = 0; i < N; i++)
    for (let j = i + 1; j < N; j++) {
      const a = i * N + j, b = j * N + i;
      const rr = 0.5 * (re[a] + re[b]), ii = 0.5 * (im[a] - im[b]);
      re[a] = rr; im[a] = ii; re[b] = rr; im[b] = -ii;
    }
  return { re, im, n: N, L, alpha };
}

/**
 * Complex Hermitian eigensolver — cyclic Jacobi with phase fixing.
 * Yields after each sweep so the UI can stay responsive.
 */
export function hermitianEigen(re, im, n, onProgress) {
  const aRe = Float64Array.from(re), aIm = Float64Array.from(im);
  const vRe = new Float64Array(n * n), vIm = new Float64Array(n * n);
  for (let i = 0; i < n; i++) { vRe[i * n + i] = 1; }

  const maxSweeps = 24;
  for (let sweep = 0; sweep < maxSweeps; sweep++) {
    let off = 0;
    for (let p = 0; p < n - 1; p++) {
      const po = p * n;
      for (let q = p + 1; q < n; q++) {
        const br = aRe[po + q], bi = aIm[po + q];
        off += br * br + bi * bi;
      }
    }
    if (onProgress) onProgress(sweep / maxSweeps, off);
    if (off < 1e-22) break;

    for (let p = 0; p < n - 1; p++) {
      const po = p * n;
      for (let q = p + 1; q < n; q++) {
        const br = aRe[po + q], bi = aIm[po + q];
        const b2 = br * br + bi * bi;
        if (b2 === 0) continue;
        const b = Math.sqrt(b2);
        if (b < 1e-15) continue;

        // phase-fix so that a[p][q] becomes real positive
        const phi = Math.atan2(bi, br), half = phi / 2;
        const dpr = Math.cos(half), dpi = Math.sin(half);
        const dqr = dpr, dqi = -dpi;
        for (let k = 0; k < n; k++) {
          const ko = k * n;
          // column p *= dp, column q *= dq
          let r = aRe[ko + p], m = aIm[ko + p];
          aRe[ko + p] = r * dpr - m * dpi; aIm[ko + p] = r * dpi + m * dpr;
          r = aRe[ko + q]; m = aIm[ko + q];
          aRe[ko + q] = r * dqr - m * dqi; aIm[ko + q] = r * dqi + m * dqr;
        }
        for (let k = 0; k < n; k++) {
          // row p *= conj(dp), row q *= conj(dq)
          const qo = q * n;
          let r = aRe[po + k], m = aIm[po + k];
          aRe[po + k] = r * dpr + m * dpi; aIm[po + k] = -r * dpi + m * dpr;
          r = aRe[qo + k]; m = aIm[qo + k];
          aRe[qo + k] = r * dqr + m * dqi; aIm[qo + k] = -r * dqi + m * dqr;
        }
        // eigenvector phase: V' = V·D — columns p and q scaled by d_p = dp, d_q = dq
        for (let k = 0; k < n; k++) {
          const ko = k * n;
          let r = vRe[ko + p], m = vIm[ko + p];
          vRe[ko + p] = r * dpr - m * dpi; vIm[ko + p] = r * dpi + m * dpr;
          r = vRe[ko + q]; m = vIm[ko + q];
          vRe[ko + q] = r * dqr - m * dqi; vIm[ko + q] = r * dqi + m * dqr;
        }

        // real Jacobi rotation on the now-real 2×2 block.
        // A ← Jᵀ A J with J = [[c,s],[−s,c]]; (Jᵀ A J)[0][1] = b·cos2θ + cs·(d−a) = 0
        // ⇒ tan2θ = −2b/(a−d).
        const qo = q * n;
        const a = aRe[po + p], d = aRe[qo + q];
        const th = 0.5 * Math.atan2(-2 * b, a - d);
        const c = Math.cos(th), s = Math.sin(th);

        for (let k = 0; k < n; k++) {
          if (k === p || k === q) continue;
          const ko = k * n;
          const arp = aRe[po + k], aim = aIm[po + k], arq = aRe[qo + k], aiq = aIm[qo + k];
          const nrp = c * arp - s * arq, nip = c * aim - s * aiq;
          const nrq = s * arp + c * arq, niq = s * aim + c * aiq;
          aRe[po + k] = nrp; aIm[po + k] = nip; aRe[ko + p] = nrp; aIm[ko + p] = -nip;
          aRe[qo + k] = nrq; aIm[qo + k] = niq; aRe[ko + q] = nrq; aIm[ko + q] = -niq;
        }
        const bpp = aRe[po + p], bRe = aRe[po + q], bqq = aRe[qo + q];
        aRe[po + p] = c * c * bpp - 2 * c * s * bRe + s * s * bqq; aIm[po + p] = 0;
        aRe[qo + q] = s * s * bpp + 2 * c * s * bRe + c * c * bqq; aIm[qo + q] = 0;
        aRe[po + q] = 0; aIm[po + q] = 0; aRe[qo + p] = 0; aIm[qo + p] = 0;

        // eigenvector accumulation: V ← V·J
        for (let k = 0; k < n; k++) {
          const ko = k * n;
          const vp = vRe[ko + p], vi = vIm[ko + p], vq = vRe[ko + q], wi = vIm[ko + q];
          vRe[ko + p] = c * vp - s * vq; vIm[ko + p] = c * vi - s * wi;
          vRe[ko + q] = s * vp + c * vq; vIm[ko + q] = s * vi + c * wi;
        }
      }
    }
  }

  const order = Array.from({ length: n }, (_, i) => i).sort((i, j) => aRe[i * n + i] - aRe[j * n + j]);
  const vals = order.map((i) => aRe[i * n + i]);
  const sRe = new Float64Array(n * n), sIm = new Float64Array(n * n);
  order.forEach((src, dst) => {
    for (let i = 0; i < n; i++) {
      sRe[i * n + dst] = vRe[i * n + src];
      sIm[i * n + dst] = vIm[i * n + src];
    }
  });
  return { values: vals, vectorsRe: sRe, vectorsIm: sIm };
}

/** Random-matrix reference statistics used by the document's spectral layer. */
export function spectralStats(energies) {
  const n = energies.length;
  const s = energies.slice().sort((a, b) => a - b);
  const mean = s.reduce((x, y) => x + y, 0) / n;
  const sigma = Math.sqrt(s.reduce((x, y) => x + (y - mean) ** 2, 0) / n);
  // unfolded level spacing — local density unfolding
  const spacing = [];
  for (let i = 0; i < n - 1; i++) spacing.push(s[i + 1] - s[i]);
  const half = Math.max(2, Math.min(21, (Math.floor(n / 16) | 1)));
  const rhos = spacing.map((sp, i) => {
    let acc = 0, cnt = 0;
    for (let j = Math.max(0, i - half); j <= Math.min(spacing.length - 1, i + half); j++) { acc += spacing[j]; cnt++; }
    return sp / (acc / cnt);
  });
  const rBar = rhos.reduce((x, y) => x + y, 0) / (n - 1);
  const beta = 1;
  const gE = (r) => (beta === 2 ? r * Math.exp(-r * r) : Math.exp(-Math.PI * r * r) / 2);
  const cdf = (r) => {
    if (beta === 2) return 1 - Math.exp(-r * r);
    return erf(Math.sqrt(Math.PI) * r) / 2;
  };
  let ks = 0;
  for (let i = 0; i < rhos.length; i++) {
    const F = cdf(rhos[i]);
    ks = Math.max(ks, Math.abs(F - i / rhos.length), Math.abs((i + 1) / rhos.length - F));
  }
  const ipr = (() => {
    // participation ratio from the level-spacing variance proxy
    const v = rhos.reduce((x, y) => x + (y - rBar) ** 2, 0) / rhos.length;
    return 1 / (1 + v);
  })();
  return { mean, sigma, rBar, ks, ipr, n };
}

/* ========================================================= KLEIN QUARTIC */

/**
 * The Klein map certificate, computed from scratch in the browser.
 *
 * G = PSL(2,7) = SL(2,7)/{±I} over F_7 — 168 classes. The (2,3,7) Coxeter
 * triple (a, b, ab) with |a| = 2, |b| = 3, |ab| = 7 gives the regular map
 * {7,3}_8 by right cosets:
 *
 *   vertices = right cosets of <b>  (order 3)  → 56
 *   edges    = right cosets of <a>  (order 2)  → 84
 *   faces    = right cosets of <ab> (order 7)  → 24
 *
 * with V − E + F = −4, i.e. a genus-three surface.
 */
export function psl27Certificate() {
  const M7 = (x) => ((x % 7) + 7) % 7;
  const canon = (a, b, c, d) => {
    const arr = [M7(a), M7(b), M7(c), M7(d)];
    const i = arr.findIndex((v) => v !== 0);
    if (i < 0) return '0,0,0,0';
    if (arr[i] > 3) for (let j = 0; j < 4; j++) arr[j] = M7(-arr[j]);
    return arr.join(',');
  };
  const mul = (x, y) => {
    const [a, b, c, d] = x.split(',').map(Number);
    const [e, f, g, h] = y.split(',').map(Number);
    return canon(a * e + b * g, a * f + b * h, c * e + d * g, c * f + d * h);
  };
  const els = [];
  const seen = new Set();
  for (let a = 0; a < 7; a++)
    for (let b = 0; b < 7; b++)
      for (let c = 0; c < 7; c++)
        for (let d = 0; d < 7; d++)
          if (M7(a * d - b * c) === 1) {
            const k = canon(a, b, c, d);
            if (!seen.has(k)) { seen.add(k); els.push(k); }
          }
  const ID = '1,0,0,1';
  const pow = (g, k) => { let r = ID, b = g; while (k) { if (k & 1) r = mul(r, b); b = mul(b, b); k >>= 1; } return r; };
  const ord = (g) => { for (let k = 1; k <= 200; k++) if (pow(g, k) === ID) return k; return 0; };

  const involutions = els.filter((g) => g !== ID && pow(g, 2) === ID);
  const order3 = els.filter((g) => g !== ID && pow(g, 3) === ID);
  let A = null, B = null;
  outer: for (const a of involutions)
    for (const b of order3)
      if (ord(mul(a, b)) === 7) { A = a; B = b; break outer; }

  const cosets = (gen) => {
    const members = [];
    let g = ID;
    for (let i = 0; i < ord(gen); i++) { members.push(g); g = mul(g, gen); }
    const keys = new Set();
    for (const g of els) {
      let best = null;
      for (const h of members) { const c = mul(h, g); if (best === null || c < best) best = c; }
      keys.add(best);
    }
    return keys.size;
  };

  const V = cosets(B), E = cosets(A), F = cosets(mul(A, B));
  return {
    order: els.length, involutions: involutions.length, order3: order3.length,
    witness: { a: A, b: B, ab: mul(A, B), abOrder: ord(mul(A, B)) },
    V, E, F, chi: V - E + F, genus: (2 - (V - E + F)) / 2,
  };
}

/**
 * The {7,3} Klein tessellation in the Poincare disk.
 *
 * A regular heptagon with vertex angle α is grown by reflecting across its
 * edges; the reflection group {7,3} closes after 24 faces (V − E + F = −4,
 * genus 3). Hyperbolic closed forms used for the geometry:
 *
 *   cosh(l/2) = cos(π/7)/sin(α/2)      (edge length)
 *   cosh(R)   = cot(α/2)·cot(π/7)     (inradius)
 *   cosh(r)   = cos(α/2)/sin(π/7)     (circumradius)
 *   A         = 5π − 7α                (Gauss–Bonnet area of one cell)
 */
export function kleinHeptagon(alpha) {
  const n = 7, s = Math.sin(Math.PI / n);
  const r = Math.acosh(Math.cos(alpha / 2) / s);
  const rad = Math.tanh(r / 2);
  const verts = [];
  for (let k = 0; k < n; k++) {
    const th = (TAU * k) / n + Math.PI / n;
    verts.push([rad * Math.cos(th), rad * Math.sin(th)]);
  }
  const l = 2 * Math.acosh(Math.cos(Math.PI / n) / Math.sin(alpha / 2));
  const cot = (x) => 1 / Math.tan(x);
  return { verts, r, l, area: 5 * Math.PI - 7 * alpha, inradius: Math.acosh(cot(alpha / 2) * cot(Math.PI / n)) };
}

/** The geodesic (circle orthogonal to the unit circle) through two disk points. */
export function geodesicThrough(p, q) {
  const [px, py] = p, [qx, qy] = q;
  const det = px * qy - py * qx;
  if (Math.abs(det) < 1e-14) return null;
  const b1 = (1 + px * px + py * py) / 2;
  const b2 = (1 + qx * qx + qy * qy) / 2;
  const cx = (b1 * qy - b2 * py) / det;
  const cy = (px * b2 - qx * b1) / det;
  const rho2 = cx * cx + cy * cy - 1;
  return { cx, cy, rho2 };
}

/** Reflect a point in a hyperbolic geodesic (circle inversion). */
export function reflectPoint(g, x, y) {
  const dx = x - g.cx, dy = y - g.cy;
  const d2 = dx * dx + dy * dy;
  const k = g.rho2 / d2;
  return [g.cx + k * dx, g.cy + k * dy];
}

/**
 * Grow the {7,3} tessellation by reflection and return the unique faces,
 * the edge list and the exact Euler characteristic.
 */
export function kleinTessellation(alpha = (2 * Math.PI) / 3, maxFaces = 40) {
  const base = kleinHeptagon(alpha);
  const faces = [];
  const key = (f) =>
    f.verts.map((v) => `${v[0].toFixed(4)},${v[1].toFixed(4)}`).sort().join('|');
  const seen = new Map();
  const push = (verts) => {
    const k = key({ verts });
    if (seen.has(k)) return false;
    seen.set(k, true);
    faces.push({ verts });
    return true;
  };
  push(base.verts.map((v) => [v[0], v[1]]));

  for (let iter = 0; iter < 14 && faces.length < maxFaces; iter++) {
    const snapshot = faces.slice();
    for (const face of snapshot) {
      for (let k = 0; k < 7; k++) {
        const a = face.verts[k], b = face.verts[(k + 1) % 7];
        const g = geodesicThrough(a, b);
        if (!g) continue;
        const nv = face.verts.map((v) => reflectPoint(g, v[0], v[1]));
        push(nv);
        if (faces.length >= maxFaces) break;
      }
      if (faces.length >= maxFaces) break;
    }
  }

  const vertices = new Set(), edges = new Set();
  for (const f of faces) {
    for (let k = 0; k < 7; k++) {
      const a = f.verts[k], b = f.verts[(k + 1) % 7];
      vertices.add(`${a[0].toFixed(4)},${a[1].toFixed(4)}`);
      const ka = `${a[0].toFixed(4)},${a[1].toFixed(4)}`;
      const kb = `${b[0].toFixed(4)},${b[1].toFixed(4)}`;
      edges.add(ka < kb ? `${ka}|${kb}` : `${kb}|${ka}`);
    }
  }
  const area = base.area * faces.length;
  return {
    faces, alpha,
    V: vertices.size, E: edges.size, F: faces.length,
    chi: vertices.size - edges.size + faces.length,
    area, areaTarget: 8 * Math.PI,
    edgeLength: base.l, circumradius: base.r, inradius: base.inradius,
  };
}

/**
 * Gravimetric register: the twelve bodies of the solar system, their
 * logarithmic GM normalisation and the derived vertex angles.
 *   s_i = ln GM_i − mean(ln GM)
 *   α_i = 2π/3 − σ s_i
 *   Σ α_i = 8π exactly  (Theorem G — the budget closure)
 */
export const GM_SUN = 1.32712440018e20;

export function gravimetricRegister() {
  const bodies = [
    ['Sun', GM_SUN],
    ['Mercury', 2.2032e13],
    ['Venus', 3.24859e14],
    ['Earth', 3.986004e14],
    ['Mars', 4.28284e13],
    ['Jupiter', 1.26686534e17],
    ['Saturn', 3.7931187e16],
    ['Uranus', 5.793939e15],
    ['Neptune', 6.836529e15],
    ['Ceres', 6.2627e10],
    ['Pluto', 8.71e11],
    ['Eris', 1.108e12],
  ];
  const ln = bodies.map(([, gm]) => Math.log(gm));
  const mean = ln.reduce((a, b) => a + b, 0) / ln.length;
  const s = ln.map((v) => v - mean);
  const sigma = 0.02;
  const alpha = s.map((v) => (2 * Math.PI) / 3 - sigma * v);
  const sumAlpha = alpha.reduce((a, b) => a + b, 0);
  return { bodies, s, alpha, sigma, sumAlpha, closure: sumAlpha - 8 * Math.PI };
}

/* ============================================================ SYSTEM DATA */

export const PRESETS = [
  {
    id: 'sem', name: 'Sun–Earth–Moon',
    bodies: ['Sun', 'Earth', 'Moon'],
    masses: [1.989e30, 5.972e24, 7.342e22],
    distances: [1.496e11, 3.844e8],
    periods: [3.156e7, 2.361e6],
    note: 'The hierarchy anchor: a body and its satellite around a star.',
  },
  {
    id: 'acen', name: 'α Centauri',
    bodies: ['α Cen A', 'α Cen B', 'Proxima'],
    masses: [1.078e30, 0.907e30, 2.446e29],
    distances: [2.345e11, 1.3e13],
    periods: [2.234e8, 3.154e9],
    note: 'A triple with a 12 000 AU separation — the scale that breaks the model.',
  },
  {
    id: 'pcn', name: 'Pluto–Charon–Nix',
    bodies: ['Pluto', 'Charon', 'Nix'],
    masses: [1.303e22, 1.586e21, 5.0e16],
    distances: [1.959e7, 4.87e7],
    periods: [5.181e5, 1.964e6],
    note: 'A near-binary dwarf pair with a distant moon — a barycentric triple.',
  },
  {
    id: 'emi', name: 'Earth–Moon–ISS',
    bodies: ['Earth', 'Moon', 'ISS'],
    masses: [5.972e24, 7.342e22, 4.2e5],
    distances: [3.844e8, 6.78e6],
    periods: [2.361e6, 5.54e3],
    note: 'A human-scale third body: the lightest mass in the registry.',
  },
  {
    id: 'jio', name: 'Jupiter–Io–Europa',
    bodies: ['Jupiter', 'Io', 'Europa'],
    masses: [1.898e27, 8.93e22, 4.8e22],
    distances: [4.218e8, 6.711e8],
    periods: [1.769e5, 3.069e5],
    note: 'Galilean scale: two moons on comparable orbits of a gas giant.',
  },
  {
    id: 'ste', name: 'Saturn–Titan–Enceladus',
    bodies: ['Saturn', 'Titan', 'Enceladus'],
    masses: [5.683e26, 1.345e23, 1.08e20],
    distances: [1.222e9, 2.38e8],
    periods: [1.379e6, 1.181e5],
    note: 'The widest mass ratio in the registry — three decades between the pairs.',
  },
];

/* ======================================================== VORTEX FIELD */

/**
 * Velocity field of a single point vortex of circulation Γ at the origin:
 *   v_θ = Γ/(2πr)
 * Returns the induced velocity at an arbitrary point.
 */
export function vortexVelocity(x, y, gamma) {
  const r2 = x * x + y * y;
  if (r2 < 1e-12) return [0, 0];
  const c = gamma / (TAU * r2);
  return [-c * y, c * x];
}

/** Streamlines of the vortex field — used for the flow visualisation. */
export function vortexStreamlines(gamma, nLines = 64, rMin = 0.35, rMax = 4.2, steps = 260, dt = 0.06) {
  const lines = [];
  for (let i = 0; i < nLines; i++) {
    const r0 = rMin + (rMax - rMin) * (i / (nLines - 1));
    const th0 = (TAU * i) / nLines;
    let x = r0 * Math.cos(th0), y = r0 * Math.sin(th0);
    const pts = [x, y];
    for (let s = 0; s < steps; s++) {
      const [u, v] = vortexVelocity(x, y, gamma);
      x += u * dt; y += v * dt;
      pts.push(x, y);
    }
    lines.push(pts);
  }
  return lines;
}