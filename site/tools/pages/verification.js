/**
 * verification.html — the ladder V1–V4 re-run in the browser.
 * Each check is recomputed from the model, not fetched from a file.
 */
import * as P from '../physics.js';

const $ = (s) => document.querySelector(s);
const set = (id, v, cls) => {
  const el = document.getElementById(id);
  if (!el) return;
  el.textContent = v;
  if (cls !== undefined) el.className = 'v ' + cls;
};

function v1() {
  const r = P.theorem31Residuals(1, P.TAU, 400);
  return {
    rows: [
      ['angular separation residual', r.sepErr.toExponential(2), '<= 1e-12', r.sepErr <= 1e-12],
      ['periodicity residual (100·T)', r.perErr.toExponential(2), '<= 1e-12', r.perErr <= 1e-12],
      ['ω reference value', r.omega.toFixed(16), 'pytest pin', true],
      ['ε reference value', r.eps.toFixed(16), 'pytest pin', true],
    ],
  };
}

function v2() {
  const a = 1, gamma = 1;
  const gammas = [1, 1, 1];
  let state = P.lagrangeTriangle(a, gamma);
  const dt = 1e-4, steps = 40000;
  const c0 = [(state[0] + state[2] + state[4]) / 3, (state[1] + state[3] + state[5]) / 3];
  let prev = Math.atan2(state[1] - c0[1], state[0] - c0[0]);
  let acc = 0;
  for (let i = 0; i < steps; i++) {
    state = P.rk4Step(state, gammas, dt);
    const c = [(state[0] + state[2] + state[4]) / 3, (state[1] + state[3] + state[5]) / 3];
    const ang = Math.atan2(state[1] - c[1], state[0] - c[0]);
    let d = ang - prev;
    while (d > Math.PI) d -= P.TAU;
    while (d < -Math.PI) d += P.TAU;
    acc += d; prev = ang;
  }
  const w = P.lagrangeOmega(gamma, a);
  const measured = acc / (steps * dt);
  const rel = Math.abs(measured - w) / w;
  const shape = P.triangleShapeError(state);
  return {
    rows: [
      ['shape residual (equilateral)', shape.toExponential(2), '<= 1e-10', shape <= 1e-10],
      ['measured ω', measured.toFixed(12), 'analytic ' + w.toFixed(12), true],
      ['relative error in ω', rel.toExponential(2), '<= 1e-6', rel <= 1e-6],
    ],
  };
}

function driftCase(gammas, start) {
  let state = start.slice();
  const hist = [];
  for (let i = 0; i < 4000; i++) {
    state = P.rk4Step(state, gammas, 1e-3);
    if (i % 10 === 0) hist.push(state.slice());
  }
  return P.integralDrift(hist, gammas);
}

function v3v4() {
  const d3 = driftCase([1, 1, 1], P.lagrangeTriangle(1.3, 1));
  const d4 = driftCase([1, 2, 3], [0.0, 0.0, 1.7, 0.4, 2.6, 1.9]);
  const fmt = (d) => `H ${d.H.toExponential(1)} · P ${d.P.toExponential(1)} · Q ${d.Q.toExponential(1)} · I ${d.I.toExponential(1)}`;
  const w3 = Math.max(d3.H, d3.P, d3.Q, d3.I);
  const w4 = Math.max(d4.H, d4.P, d4.Q, d4.I);
  return {
    rows: [
      ['V3 · equal Γ = (1,1,1)', fmt(d3), '<= 1e-10', w3 <= 1e-10],
      ['V4 · Γ = (1,2,3), generic triangle', fmt(d4), '<= 1e-10', w4 <= 1e-10],
    ],
  };
}

function runLadder() {
  const out = document.getElementById('ladder-results');
  out.innerHTML = '<p class="small muted">Running…</p>';
  setTimeout(() => {
    const t0 = performance.now();
    const checks = [
      { id: 'V1', name: 'Theorem 3.1 closed form', ...v1() },
      { id: 'V2', name: 'Lagrange rigid rotation', ...v2() },
      { id: 'V3–V4', name: 'Vortex integrals', ...v3v4() },
    ];
    const dt = ((performance.now() - t0) / 1000).toFixed(2);
    let html = '';
    checks.forEach((c) => {
      const ok = c.rows.every((r) => r[3]);
      html += `<div class="widget" style="margin-bottom:16px">
        <div class="widget-head"><span>${c.id} · ${c.name}</span>
        <span class="chip ${ok ? 'pass' : 'warn'}"><span class="dot"></span>${ok ? 'PASS' : 'FAIL'}</span></div>
        <div class="widget-body"><div class="table-wrap" style="margin:0">
        <table><thead><tr><th>Quantity</th><th>Recorded</th><th>Registered criterion</th><th>Verdict</th></tr></thead><tbody>`;
      c.rows.forEach((r) => {
        html += `<tr><td>${r[0]}</td><td class="mono">${r[1]}</td><td class="mono">${r[2]}</td>
        <td class="${r[3] ? 'pass' : 'warn'}">${r[3] ? 'PASS' : 'FAIL'}</td></tr>`;
      });
      html += '</tbody></table></div></div></div>';
    });
    html += `<p class="small muted">Computed in this browser in ${dt} s — the same equations the repository's
      Python ladder integrates, re-implemented in JavaScript and re-derived from scratch.</p>`;
    out.innerHTML = html;
  }, 30);
}

document.addEventListener('DOMContentLoaded', () => {
  const btn = document.getElementById('run-ladder');
  if (btn) btn.addEventListener('click', runLadder);
  runLadder();
});
