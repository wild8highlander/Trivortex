/**
 * visualizations.html — the 3D atlas switcher.
 * One WebGL context; the scene is rebuilt when the tab changes.
 */
import { mount } from '../viz3d.js';

const SCENES = {
  braid: {
    title: 'Trivortex braid', tag: 'Theorem 3.1 — three-fold closed form', params: [],
  },
  closedform: {
    title: 'Theorem 3.1', tag: 'Closed form with live parameters', params: [
      { k: 'cCh', label: 'C_Ch', min: 0.15, max: 2.6, step: 0.01, value: 1, dec: 3 },
      { k: 'T', label: 'T', min: 2, max: 16, step: 0.1, value: 6.283185, dec: 3 },
    ],
  },
  lagrange: {
    title: 'Lagrange twin', tag: 'Kirchhoff RK4 — rigid rotation at 3Γ/2πa²', params: [],
  },
  figure8: {
    title: 'Figure eight', tag: 'Chenciner–Montgomery choreography, equal masses', params: [],
  },
  ring: {
    title: 'N-gon ring', tag: 'ω_N = Γ(N−1)/4πR²', params: [
      { k: 'N', label: 'N', min: 3, max: 8, step: 1, value: 5, dec: 0 },
      { k: 'gamma', label: 'Γ', min: 0.2, max: 2.5, step: 0.05, value: 1, dec: 2 },
      { k: 'R', label: 'R', min: 1.2, max: 3.2, step: 0.05, value: 2.1, dec: 2 },
    ],
  },
  flow: {
    title: 'Vortex field', tag: 'v_θ = Γ/2πr — the flow the model is built on', params: [
      { k: 'gamma', label: 'Γ', min: 0.2, max: 3, step: 0.05, value: 1, dec: 2 },
    ],
  },
  hofstadter: {
    title: 'Hofstadter spectrum', tag: 'Complex Hermitian Jacobi eigensolver, live', params: [
      { k: 'L', label: 'L', min: 6, max: 16, step: 1, value: 10, dec: 0 },
      { k: 'alpha', label: 'α', min: 0.05, max: 0.95, step: 0.01, value: 0.35, dec: 2 },
    ],
  },
  poincare: {
    title: 'Poincaré section', tag: 'CR3BP · RK4 · section x = ½−μ', params: [
      { k: 'mu', label: 'μ', min: 0.005, max: 0.05, step: 0.001, value: 0.01215, dec: 5 },
    ],
  },
  klein: {
    title: 'Klein quartic {7,3}', tag: 'Poincaré-disk tessellation + the PSL(2,7) certificate', params: [],
  },
  system: {
    title: 'Real system preset', tag: 'Sun–Earth–Moon pushed through the vortex model', params: [],
  },
  ladder: {
    title: 'Verification ladder', tag: 'Live integral drift of the equilateral twin', params: [
      { k: 'gamma', label: 'Γ', min: 0.2, max: 2.5, step: 0.05, value: 1, dec: 2 },
      { k: 'a', label: 'a', min: 1.2, max: 3.0, step: 0.05, value: 2.0, dec: 2 },
    ],
  },
};

let current = null;

function buildBar(scene) {
  const bar = document.getElementById('viz-bar');
  bar.innerHTML = '';
  if (!scene.params.length) {
    const s = document.createElement('span');
    s.className = 'small muted';
    s.textContent = 'Drag to orbit · scroll to zoom · double-click to reset';
    bar.appendChild(s);
    return;
  }
  scene.params.forEach((p) => {
    const label = document.createElement('label');
    label.textContent = p.label;
    const input = document.createElement('input');
    input.type = 'range';
    input.min = p.min; input.max = p.max; input.step = p.step; input.value = p.value;
    const val = document.createElement('span');
    val.className = 'val';
    val.textContent = Number(p.value).toFixed(p.dec);
    const apply = () => {
      const v = parseFloat(input.value);
      val.textContent = v.toFixed(p.dec);
      if (current && current.handle.set) current.handle.set(p.k, v);
    };
    input.addEventListener('input', apply);
    bar.appendChild(label);
    bar.appendChild(input);
    bar.appendChild(val);
  });
}

function switchScene(name) {
  const host = document.getElementById('viz-host');
  const scene = SCENES[name];
  if (!scene) return;
  document.querySelectorAll('#viz-tabs button').forEach((b) => {
    b.classList.toggle('active', b.dataset.viz === name);
  });
  document.getElementById('viz-title').textContent = scene.title;
  document.getElementById('viz-tag').textContent = scene.tag;
  if (current) { current.stage.dispose(); current = null; }
  host.querySelectorAll('canvas').forEach((c) => c.remove());
  const loading = host.querySelector('.viewer-loading');
  if (loading) loading.classList.remove('hidden');
  try {
    current = mount(host, name, { bloom: 0.78, autoRotate: 0.05 });
    if (loading) loading.classList.add('hidden');
  } catch (err) {
    console.error(err);
    if (loading) loading.textContent = 'WebGL unavailable on this device';
  }
  buildBar(scene);
  if (current && current.handle.set) {
    scene.params.forEach((p) => current.handle.set(p.k, p.value));
  }
  const hud = host.querySelector('.viewer-hud');
  let last = 0;
  const paint = () => {
    const now = performance.now();
    if (now - last > 120 && current) {
      last = now;
      const rows = Object.entries(current.stage.readout || {})
        .map(([k, v]) => `<div><b>${k}</b> ${v}</div>`).join('');
      hud.innerHTML = rows;
    }
    if (current) requestAnimationFrame(paint);
  };
  requestAnimationFrame(paint);
}

document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('#viz-tabs button').forEach((b) => {
    b.addEventListener('click', () => switchScene(b.dataset.viz));
  });
  switchScene('braid');
});
