/**
 * theory.html — live computations that sit beside the algebra.
 * The Chaplygin diagnostic, the random-matrix reference densities and the
 * V1 residuals, all recomputed in the browser from physics.js.
 */
import * as P from '../physics.js';

const $ = (s) => document.querySelector(s);
const $$ = (s) => Array.from(document.querySelectorAll(s));

/* --------------------------------------------------------- V1 residuals */
function refreshResiduals() {
  const bar = $('.viewer-bar');
  if (!bar) return;
  const cIn = bar.querySelector('[data-param="cCh"]');
  const tIn = bar.querySelector('[data-param="T"]');
  if (!cIn || !tIn) return;
  const cCh = parseFloat(cIn.value);
  const T = parseFloat(tIn.value);
  const r = P.theorem31Residuals(cCh, T, 240);
  const sep = $('#res-sep'), per = $('#res-per'), om = $('#res-omega'), ep = $('#res-eps');
  if (sep) {
    sep.textContent = `${(P.TAU / 3).toFixed(12)} ± ${r.sepErr.toExponential(2)}`;
    sep.className = 'v ' + (r.sepErr < 1e-12 ? 'ok' : 'bad');
  }
  if (per) {
    per.textContent = r.perErr.toExponential(2);
    per.className = 'v ' + (r.perErr < 1e-12 ? 'ok' : 'bad');
  }
  if (om) om.textContent = r.omega.toFixed(12);
  if (ep) ep.textContent = r.eps.toFixed(12);
}

/* --------------------------------------------------- Chaplygin diagnostic */
function drawChaplygin() {
  const cv = $('#chaplygin-plot');
  if (!cv) return;
  const ctx = cv.getContext('2d');
  const w = cv.clientWidth || 640, h = cv.clientHeight || 260;
  const dpr = Math.min(window.devicePixelRatio || 1, 2);
  cv.width = w * dpr; cv.height = h * dpr;
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

  const cCh = 1, T = P.TAU;
  const w0 = P.theorem31Omega(cCh, T);
  const tR = P.TAU / w0;
  const N = 900;
  const vals = [];
  for (let i = 0; i <= N; i++) {
    const t = (i / N) * 100 * tR;
    const r = P.theorem31Radius(t, cCh, T, 0);
    vals.push(P.chaplygin(r, w0));
  }
  const lo = Math.min(...vals), hi = Math.max(...vals);
  const pad = (hi - lo) * 0.18 || 1;
  const y0 = lo - pad, y1 = hi + pad;

  ctx.clearRect(0, 0, w, h);
  // grid
  ctx.strokeStyle = 'rgba(30,51,88,.8)';
  ctx.lineWidth = 1;
  for (let i = 0; i <= 4; i++) {
    const y = (h * i) / 4;
    ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(w, y); ctx.stroke();
  }
  // target line
  const ty = h - ((cCh - y0) / (y1 - y0)) * h;
  ctx.strokeStyle = 'rgba(89,194,255,.55)';
  ctx.setLineDash([4, 4]);
  ctx.beginPath(); ctx.moveTo(0, ty); ctx.lineTo(w, ty); ctx.stroke();
  ctx.setLineDash([]);
  ctx.fillStyle = 'rgba(89,194,255,.8)';
  ctx.font = '11px ui-monospace, monospace';
  ctx.fillText('target  C_Ch = 1', 8, ty - 6);

  // curve
  const grd = ctx.createLinearGradient(0, 0, w, 0);
  grd.addColorStop(0, '#d4af37');
  grd.addColorStop(1, '#59c2ff');
  ctx.strokeStyle = grd;
  ctx.lineWidth = 2;
  ctx.beginPath();
  vals.forEach((v, i) => {
    const x = (i / vals.length) * w;
    const y = h - ((v - y0) / (y1 - y0)) * h;
    i ? ctx.lineTo(x, y) : ctx.moveTo(x, y);
  });
  ctx.stroke();

  const mean = vals.reduce((a, b) => a + b, 0) / vals.length;
  const std = Math.sqrt(vals.reduce((a, b) => a + (b - mean) ** 2, 0) / vals.length);
  const set = (id, v) => { const el = $(id); if (el) el.textContent = v; };
  set('#ch-target', cCh.toFixed(6));
  set('#ch-mean', mean.toFixed(6));
  set('#ch-std', std.toExponential(3));
  set('#ch-drift', Math.abs(vals[vals.length - 1] - vals[0]).toExponential(3));
}

/* ------------------------------------------------ random-matrix densities */
function drawRMT() {
  const cv = $('#rmt-plot');
  if (!cv) return;
  const ctx = cv.getContext('2d');
  const w = cv.clientWidth || 640, h = cv.clientHeight || 260;
  const dpr = Math.min(window.devicePixelRatio || 1, 2);
  cv.width = w * dpr; cv.height = h * dpr;
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  ctx.clearRect(0, 0, w, h);

  const maxR = 3.2;
  const series = [
    { name: 'GUE  (β = 2)', f: (r) => r * Math.exp(-r * r), c: '#59c2ff' },
    { name: 'GOE  (β = 1)', f: (r) => Math.exp(-Math.PI * r * r) / 2, c: '#a98bff' },
    { name: 'Poisson', f: (r) => Math.exp(-r), c: '#d4af37' },
  ];
  const maxY = 1.15;
  const px = (r) => 34 + (r / maxR) * (w - 54);
  const py = (v) => h - 26 - (v / maxY) * (h - 50);

  ctx.strokeStyle = 'rgba(30,51,88,.9)';
  ctx.lineWidth = 1;
  for (let i = 0; i <= 3; i++) {
    const y = 26 + ((h - 52) * i) / 3;
    ctx.beginPath(); ctx.moveTo(34, y); ctx.lineTo(w - 20, y); ctx.stroke();
  }
  for (let r = 0; r <= maxR; r += 0.5) {
    const x = px(r);
    ctx.beginPath(); ctx.moveTo(x, 26); ctx.lineTo(x, h - 26); ctx.stroke();
    ctx.fillStyle = 'rgba(139,156,186,.9)';
    ctx.font = '11px ui-monospace, monospace';
    ctx.fillText(r.toFixed(1), x - 5, h - 10);
  }

  series.forEach((s) => {
    ctx.strokeStyle = s.c;
    ctx.lineWidth = 2.2;
    ctx.beginPath();
    for (let i = 0; i <= 200; i++) {
      const r = (i / 200) * maxR;
      const x = px(r), y = py(s.f(r));
      i ? ctx.lineTo(x, y) : ctx.moveTo(x, y);
    }
    ctx.stroke();
    ctx.fillStyle = s.c;
    ctx.font = '11px ui-monospace, monospace';
    ctx.fillText(s.name, w - 150, 18 + series.indexOf(s) * 0);
  });

  // legend, stacked
  ctx.font = '11px ui-monospace, monospace';
  series.forEach((s, i) => {
    ctx.fillStyle = s.c;
    ctx.fillRect(w - 148, 16 + i * 16, 10, 2.5);
    ctx.fillText(s.name, w - 132, 20 + i * 16);
  });

  ctx.fillStyle = 'rgba(139,156,186,.9)';
  ctx.fillText('ρ  (unfolded level spacing)', 44, h - 10);
}

/* ------------------------------------------------------------------ boot */
function boot() {
  refreshResiduals();
  drawChaplygin();
  drawRMT();
  $$('.viewer-bar input[type=range]').forEach((inp) => {
    inp.addEventListener('input', refreshResiduals);
  });
  window.addEventListener('resize', () => { drawChaplygin(); drawRMT(); });
}

if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot);
else boot();