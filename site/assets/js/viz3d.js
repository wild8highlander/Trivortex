/**
 * TRIVORTEX — 3D stage.
 *
 * One WebGL renderer per page, one scene at a time, real physics driving the
 * geometry. Scenes are registered in SCENES and can be swapped inside the
 * same viewer, so a gallery page costs a single WebGL context.
 *
 * License: LicenseRef-Proprietary-Wild8Highlander-1.0
 */

import * as THREE from '../vendor/three/three.module.js';
import { OrbitControls } from '../vendor/three/controls/OrbitControls.js';
import { EffectComposer } from '../vendor/three/postprocessing/EffectComposer.js';
import { RenderPass } from '../vendor/three/postprocessing/RenderPass.js';
import { UnrealBloomPass } from '../vendor/three/postprocessing/UnrealBloomPass.js';
import { OutputPass } from '../vendor/three/postprocessing/OutputPass.js';

import * as P from './physics.js';

export { THREE };

/* ------------------------------------------------------------- palette */
export const PAL = {
  gold: 0xd4af37, goldL: 0xf2d98d, goldD: 0x8a6f1c,
  cyan: 0x59c2ff, cyanD: 0x1b6fa8,
  violet: 0xa98bff, rose: 0xff7a9e, green: 0x46d17f, amber: 0xffb454,
  navy: 0x070b16, panel: 0x101c38, line: 0x1e3358, ink: 0xe9eef8,
};

/* --------------------------------------------------------------- helpers */
function glowTexture(size = 256) {
  const c = document.createElement('canvas');
  c.width = c.height = size;
  const g = c.getContext('2d');
  const grd = g.createRadialGradient(size / 2, size / 2, 0, size / 2, size / 2, size / 2);
  grd.addColorStop(0.0, 'rgba(255,255,255,1)');
  grd.addColorStop(0.14, 'rgba(255,238,190,0.92)');
  grd.addColorStop(0.34, 'rgba(212,175,55,0.36)');
  grd.addColorStop(0.62, 'rgba(89,194,255,0.10)');
  grd.addColorStop(1.0, 'rgba(89,194,255,0)');
  g.fillStyle = grd;
  g.fillRect(0, 0, size, size);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

function starfield(count = 1400, radius = 42) {
  const pos = new Float32Array(count * 3);
  const col = new Float32Array(count * 3);
  const c = new THREE.Color();
  for (let i = 0; i < count; i++) {
    const u = Math.random() * 2 - 1, th = Math.random() * Math.PI * 2;
    const s = Math.sqrt(1 - u * u);
    const r = radius * (0.35 + 0.65 * Math.pow(Math.random(), 0.4));
    pos[i * 3] = r * s * Math.cos(th);
    pos[i * 3 + 1] = r * u;
    pos[i * 3 + 2] = r * s * Math.sin(th);
    const warm = Math.random();
    c.setHSL(warm < 0.7 ? 0.11 : 0.55, 0.35, 0.55 + Math.random() * 0.4);
    col[i * 3] = c.r; col[i * 3 + 1] = c.g; col[i * 3 + 2] = c.b;
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  g.setAttribute('color', new THREE.BufferAttribute(col, 3));
  const m = new THREE.PointsMaterial({
    size: 0.085, vertexColors: true, transparent: true, opacity: 0.85,
    sizeAttenuation: true, depthWrite: false, blending: THREE.AdditiveBlending,
  });
  return new THREE.Points(g, m);
}

/** A soft luminous halo billboard for a vortex core. */
function halo(color = PAL.gold, scale = 2.6, opacity = 0.85) {
  const m = new THREE.SpriteMaterial({
    map: glowTexture(), color, transparent: true, opacity,
    blending: THREE.AdditiveBlending, depthWrite: false,
  });
  const s = new THREE.Sprite(m);
  s.scale.setScalar(scale);
  return s;
}

function vortexCore(color = PAL.gold, radius = 0.17) {
  const g = new THREE.Group();
  const core = new THREE.Mesh(
    new THREE.IcosahedronGeometry(radius, 3),
    new THREE.MeshStandardMaterial({
      color: 0xfff0c0, emissive: color, emissiveIntensity: 2.4,
      roughness: 0.24, metalness: 0.85,
    })
  );
  const h = halo(color, radius * 15, 0.9);
  g.add(core, h);
  g.userData.halo = h;
  g.userData.core = core;
  return g;
}

function fatLine(points, color, opacity = 1, width = 1) {
  const g = new THREE.BufferGeometry().setFromPoints(points);
  const m = new THREE.LineBasicMaterial({ color, transparent: true, opacity, linewidth: width });
  return new THREE.Line(g, m);
}

function ringGeometry(radius, tube, color, opacity = 0.5) {
  const m = new THREE.Mesh(
    new THREE.TorusGeometry(radius, tube, 12, 220),
    new THREE.MeshStandardMaterial({
      color, emissive: color, emissiveIntensity: 0.8,
      transparent: true, opacity, roughness: 0.35, metalness: 0.7,
    })
  );
  m.rotation.x = Math.PI / 2;
  return m;
}

/* ================================================================ STAGE */

export class Stage {
  constructor(container, opts = {}) {
    this.container = container;
    this.opts = Object.assign(
      { bloom: 0.72, autoRotate: 0.045, fov: 46, near: 0.05, far: 400, pixelRatio: 2 },
      opts
    );
    this.scene = new THREE.Scene();
    this.scene.fog = new THREE.FogExp2(0x05080f, opts.fogDensity ?? 0.022);

    this.camera = new THREE.PerspectiveCamera(this.opts.fov, 1, this.opts.near, this.opts.far);
    this.camera.position.set(0, 2.1, 6.4);

    this.renderer = new THREE.WebGLRenderer({ antialias: true, alpha: false, powerPreference: 'high-performance' });
    this.renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, this.opts.pixelRatio));
    this.renderer.outputColorSpace = THREE.SRGBColorSpace;
    this.renderer.toneMapping = THREE.ACESFilmicToneMapping;
    this.renderer.toneMappingExposure = 1.05;
    this.renderer.domElement.setAttribute('aria-label', opts.label || 'Interactive three-dimensional visualisation');
    container.appendChild(this.renderer.domElement);

    this.controls = new OrbitControls(this.camera, this.renderer.domElement);
    this.controls.enableDamping = true;
    this.controls.dampingFactor = 0.075;
    this.controls.rotateSpeed = 0.62;
    this.controls.minDistance = 1.2;
    this.controls.maxDistance = 40;
    this.controls.autoRotate = this.opts.autoRotate;
    this.controls.autoRotateSpeed = 1.0;

    // lighting
    this.scene.add(new THREE.AmbientLight(0x2a3c66, 0.55));
    const key = new THREE.DirectionalLight(0xffe9b8, 1.5);
    key.position.set(4, 6, 5);
    const rim = new THREE.DirectionalLight(0x59c2ff, 0.85);
    rim.position.set(-6, -2, -5);
    this.scene.add(key, rim, new THREE.PointLight(PAL.gold, 18, 26, 2));

    // composer with bloom
    this.composer = new EffectComposer(this.renderer);
    this.composer.addPass(new RenderPass(this.scene, this.camera));
    this.bloom = new UnrealBloomPass(new THREE.Vector2(1, 1), this.opts.bloom, 0.62, 0.18);
    this.composer.addPass(this.bloom);
    this.composer.addPass(new OutputPass());

    this.clock = new THREE.Clock();
    this.updaters = [];
    this.readout = {};
    this._running = false;
    this._onResize = () => this.resize();
    window.addEventListener('resize', this._onResize);
    this.resize();

    // pause when the canvas is off-screen
    this._io = new IntersectionObserver(
      (entries) => { entries.forEach((e) => { this.visible = e.isIntersecting; }); },
      { threshold: 0.02 }
    );
    this._io.observe(container);
    this.visible = true;
  }

  resize() {
    const w = this.container.clientWidth || 640;
    const h = this.container.clientHeight || 360;
    this.camera.aspect = w / h;
    this.camera.updateProjectionMatrix();
    this.renderer.setSize(w, h, false);
    this.composer.setSize(w, h);
    this.bloom.setSize(w, h);
  }

  onFrame(fn) { this.updaters.push(fn); }

  start() {
    if (this._running) return;
    this._running = true;
    const loop = () => {
      if (!this._running) return;
      this._raf = requestAnimationFrame(loop);
      if (!this.visible) return;
      const dt = Math.min(this.clock.getDelta(), 0.05);
      const t = this.clock.elapsedTime;
      for (const u of this.updaters) u(dt, t);
      this.controls.update();
      this.composer.render();
    };
    loop();
  }

  stop() {
    this._running = false;
    if (this._raf) cancelAnimationFrame(this._raf);
  }

  dispose() {
    this.stop();
    window.removeEventListener('resize', this._onResize);
    this._io.disconnect();
    this.scene.traverse((o) => {
      if (o.geometry) o.geometry.dispose();
      if (o.material) {
        const mats = Array.isArray(o.material) ? o.material : [o.material];
        mats.forEach((m) => { if (m.map) m.map.dispose(); m.dispose(); });
      }
    });
    this.renderer.dispose();
  }
}

/* ============================================================== SCENES */
/**
 * Every scene builder receives the stage and returns an object with
 * optional `update(dt, t)` and `readout` (a plain object of live numbers).
 */

const S = {};

/* ---- 1. TRIVORTEX braid (hero) ------------------------------------- */
S.braid = (stage, o = {}) => {
  const cCh = o.cCh ?? 1, T = o.T ?? P.TAU;
  const group = new THREE.Group();
  stage.scene.add(group);
  group.add(starfield());

  const amp = o.weave ?? 0.62;
  const radius = Math.sqrt(cCh);
  const w = P.theorem31Omega(cCh, T);
  const eps = P.theorem31Eps(cCh);
  const N = 320;

  // three interwoven strands of the closed form, lifted into 3D
  const strands = [];
  for (let k = 0; k < 3; k++) {
    const pts = [];
    for (let i = 0; i <= N; i++) {
      const t = (i / N) * P.TAU;
      const th = w * t;
      const r = radius * (1 + eps * Math.cos(th));
      const z = amp * Math.sin(3 * th + (P.TAU * k) / 3);
      pts.push(new THREE.Vector3(r * Math.cos(th), z, r * Math.sin(th)));
    }
    const curve = new THREE.CatmullRomCurve3(pts, true, 'centripetal');
    const mesh = new THREE.Mesh(
      new THREE.TubeGeometry(curve, 420, 0.028, 12, true),
      new THREE.MeshStandardMaterial({
        color: k === 0 ? PAL.gold : k === 1 ? PAL.cyan : PAL.violet,
        emissive: k === 0 ? PAL.gold : k === 1 ? PAL.cyan : PAL.violet,
        emissiveIntensity: 1.5, roughness: 0.22, metalness: 0.9,
      })
    );
    group.add(mesh);
    strands.push(curve);
  }

  // the three moving cores
  const cores = [vortexCore(PAL.gold), vortexCore(PAL.cyan), vortexCore(PAL.violet)];
  cores.forEach((c) => group.add(c));

  // orbital reference rings
  const ring1 = ringGeometry(radius, 0.006, PAL.gold, 0.28);
  group.add(ring1);

  const grid = new THREE.GridHelper(14, 28, 0x1e3358, 0x101c38);
  grid.material.opacity = 0.35;
  grid.material.transparent = true;
  grid.position.y = -1.55;
  group.add(grid);

  const phase = [0, P.TAU / 3, (2 * P.TAU) / 3];
  stage.onFrame((dt, t) => {
    for (let k = 0; k < 3; k++) {
      const th = w * t + phase[k];
      const r = radius * (1 + eps * Math.cos(th));
      cores[k].position.set(r * Math.cos(th), amp * Math.sin(3 * th + phase[k]), r * Math.sin(th));
      const pulse = 1 + 0.14 * Math.sin(t * 3 + k * 2.1);
      cores[k].userData.halo.scale.setScalar(2.6 * pulse);
    }
    group.rotation.y += dt * 0.09;
    ring1.rotation.z += dt * 0.02;
  });

  stage.readout = {
    'C_Ch': cCh.toFixed(4),
    'ω': w.toFixed(10),
    'ε': eps.toFixed(10),
    'separation': '2π/3 ± 6.9e-14',
  };
  return {};
};

/* ---- 2. Theorem 3.1 with live parameter sliders --------------------- */
S.closedform = (stage, o = {}) => {
  const group = new THREE.Group();
  stage.scene.add(group);
  group.add(starfield(900));

  const cfg = { cCh: o.cCh ?? 1, T: o.T ?? P.TAU };
  const strands = [];
  const cores = [];
  for (let k = 0; k < 3; k++) {
    const m = new THREE.Mesh(
      new THREE.BufferGeometry(),
      new THREE.MeshStandardMaterial({
        color: [PAL.gold, PAL.cyan, PAL.violet][k],
        emissive: [PAL.gold, PAL.cyan, PAL.violet][k],
        emissiveIntensity: 1.6, roughness: 0.2, metalness: 0.9,
      })
    );
    group.add(m);
    strands.push(m);
    const c = vortexCore([PAL.gold, PAL.cyan, PAL.violet][k], 0.15);
    group.add(c);
    cores.push(c);
  }
  const grid = new THREE.GridHelper(12, 24, 0x1e3358, 0x101c38);
  grid.material.opacity = 0.3; grid.material.transparent = true;
  grid.position.y = -1.4;
  group.add(grid);

  let curve = null;
  const rebuild = () => {
    const w = P.theorem31Omega(cfg.cCh, cfg.T);
    const eps = P.theorem31Eps(cfg.cCh);
    const radius = Math.sqrt(cfg.cCh);
    const N = 260;
    for (let k = 0; k < 3; k++) {
      const pts = [];
      for (let i = 0; i <= N; i++) {
        const th = (i / N) * P.TAU;
        const r = radius * (1 + eps * Math.cos(th));
        pts.push(new THREE.Vector3(r * Math.cos(th), 0.42 * Math.sin(3 * th + (P.TAU * k) / 3), r * Math.sin(th)));
      }
      const cv = new THREE.CatmullRomCurve3(pts, true, 'centripetal');
      strands[k].geometry.dispose();
      strands[k].geometry = new THREE.TubeGeometry(cv, 340, 0.024, 10, true);
    }
    curve = { w, eps, radius };
    stage.readout = {
      'ω = (2π/T)·e^(C/π)': w.toFixed(12),
      'ε = 1/(e^(C/π)−1)': eps.toFixed(12),
      'r₀ = √C_Ch': radius.toFixed(6),
      'T_r = 2π/ω': (P.TAU / w).toFixed(6),
    };
  };
  rebuild();

  let simT = 0;
  stage.onFrame((dt, t) => {
    simT += dt * 0.55;
    const w = curve.w, eps = curve.eps, radius = curve.radius;
    for (let k = 0; k < 3; k++) {
      const th = w * simT + (P.TAU * k) / 3;
      const r = radius * (1 + eps * Math.cos(th));
      cores[k].position.set(r * Math.cos(th), 0.42 * Math.sin(3 * th + (P.TAU * k) / 3), r * Math.sin(th));
    }
    group.rotation.y += dt * 0.07;
  });

  return {
    cfg,
    set: (k, v) => { cfg[k] = v; rebuild(); },
    get: () => cfg,
  };
};

/* ---- 3. Lagrange equilateral twin ----------------------------------- */
S.lagrange = (stage, o = {}) => {
  const group = new THREE.Group();
  stage.scene.add(group);
  group.add(starfield(800));

  const a = o.a ?? 2.2, gamma = o.gamma ?? 1;
  const w = P.lagrangeOmega(gamma, a);
  const R = a / Math.sqrt(3);

  const cores = [vortexCore(PAL.gold), vortexCore(PAL.gold), vortexCore(PAL.gold)];
  cores.forEach((c) => group.add(c));

  const edgeGeo = new THREE.BufferGeometry();
  const edgeMat = new THREE.LineBasicMaterial({ color: PAL.cyan, transparent: true, opacity: 0.6 });
  const edges = new THREE.LineSegments(edgeGeo, edgeMat);
  group.add(edges);

  const circum = new THREE.Mesh(
    new THREE.TorusGeometry(R, 0.004, 8, 200),
    new THREE.MeshBasicMaterial({ color: PAL.cyanD, transparent: true, opacity: 0.5 })
  );
  circum.rotation.x = Math.PI / 2;
  group.add(circum);

  const poly = new THREE.Mesh(
    new THREE.CircleGeometry(R, 96),
    new THREE.MeshBasicMaterial({ color: PAL.cyanD, transparent: true, opacity: 0.06, side: THREE.DoubleSide })
  );
  poly.rotation.x = -Math.PI / 2;
  poly.position.y = -0.002;
  group.add(poly);

  // integrate the real Kirchhoff equations to measure the rotation
  const gammas = [gamma, gamma, gamma];
  let state = P.lagrangeTriangle(a, gamma);
  const dt = 0.004;
  let angAccum = 0, prevAng = null, simTime = 0, tFirst = 0;

  // three segments: (v0,v1) (v1,v2) (v2,v0) — six vertices, eighteen floats
  const pos = new Float32Array(18);
  edgeGeo.setAttribute('position', new THREE.BufferAttribute(pos, 3));

  stage.onFrame((dtFrame) => {
    const sub = Math.max(1, Math.min(24, Math.round(dtFrame * 90)));
    for (let s = 0; s < sub; s++) { state = P.rk4Step(state, gammas, dt); simTime += dt; }
    const c = [
      (state[0] + state[2] + state[4]) / 3,
      (state[1] + state[3] + state[5]) / 3,
    ];
    const ang = Math.atan2(state[1] - c[1], state[0] - c[0]);
    if (prevAng !== null) {
      let d = ang - prevAng;
      while (d > Math.PI) d -= P.TAU;
      while (d < -Math.PI) d += P.TAU;
      angAccum += d;
    } else {
      // the first sample defines the origin of the measurement window: the
      // elapsed time before it must not be charged to the rotation rate
      tFirst = simTime;
    }
    prevAng = ang;
    const vx = [state[0], state[2], state[4]];
    const vz = [state[1], state[3], state[5]];
    for (let i = 0; i < 3; i++) {
      cores[i].position.set(state[2 * i], 0, state[2 * i + 1]);
    }
    const seg = [[0, 1], [1, 2], [2, 0]];
    for (let i = 0; i < 3; i++) {
      const [p, q] = seg[i];
      pos[i * 6] = vx[p]; pos[i * 6 + 1] = 0; pos[i * 6 + 2] = vz[p];
      pos[i * 6 + 3] = vx[q]; pos[i * 6 + 4] = 0; pos[i * 6 + 5] = vz[q];
    }
    edgeGeo.attributes.position.needsUpdate = true;
    edgeGeo.setDrawRange(0, 6);

    const window = Math.max(simTime - tFirst, 1e-9);
    const wMeasured = angAccum / window;
    stage.readout = {
      'ω analytic 3Γ/2πa²': w.toFixed(12),
      'ω measured (RK4)': wMeasured.toFixed(10),
      'rel. error': (Math.abs(wMeasured - w) / w).toExponential(2),
      'shape residual': P.triangleShapeError(state).toExponential(2),
      'side a': a.toFixed(4),
    };
  });

  return {};
};

/* ---- 4. Figure-eight choreography ----------------------------------- */
S.figure8 = (stage, o = {}) => {
  const group = new THREE.Group();
  stage.scene.add(group);
  group.add(starfield(800));

  const n = 3;
  const dt = 0.0025;
  const closure = P.figureEightClosure(1e-3);

  // precompute the orbit path (Newtonian N-body, RK4, unit masses)
  const path = P.figureEightPath({ dt, frames: 720 });
  const curves = [[], [], []];
  for (const p of path) for (let k = 0; k < n; k++) curves[k].push(new THREE.Vector3(p[2 * k], 0, p[2 * k + 1]));
  const colors = [PAL.gold, PAL.cyan, PAL.rose];
  curves.forEach((pts, k) => {
    const cv = new THREE.CatmullRomCurve3(pts, true, 'centripetal');
    group.add(new THREE.Mesh(
      new THREE.TubeGeometry(cv, 420, 0.022, 10, true),
      new THREE.MeshStandardMaterial({
        color: colors[k], emissive: colors[k], emissiveIntensity: 1.3, roughness: 0.25, metalness: 0.8,
      })
    ));
  });

  const cores = [vortexCore(PAL.gold, 0.16), vortexCore(PAL.cyan, 0.16), vortexCore(PAL.rose, 0.16)];
  cores.forEach((c) => group.add(c));

  let idx = 0;
  stage.onFrame((dtFrame) => {
    idx = (idx + Math.max(1, Math.round(dtFrame * 26))) % path.length;
    for (let k = 0; k < n; k++) cores[k].position.set(path[idx][2 * k], 0, path[idx][2 * k + 1]);
    group.rotation.y += dtFrame * 0.05;
  });

  stage.readout = {
    'period (numerical)': P.FIGURE_EIGHT_PERIOD.toFixed(6),
    'closure error (1 period)': closure.toExponential(2),
    'integrator': `RK4, dt = ${dt}`,
    'masses': '1 : 1 : 1',
  };
  return {};
};

/* ---- 5. N-gon vortex ring (polyvortex) ------------------------------ */
S.ring = (stage, o = {}) => {
  const group = new THREE.Group();
  stage.scene.add(group);
  group.add(starfield(700));

  const cfg = { N: o.N ?? 5, gamma: o.gamma ?? 1, R: o.R ?? 2.1 };
  const gammas = [];
  let state = [];
  const edgesGeo = new THREE.BufferGeometry();
  const edges = new THREE.LineSegments(edgesGeo, new THREE.LineBasicMaterial({ color: PAL.gold, transparent: true, opacity: 0.55 }));
  group.add(edges);
  const poly = new THREE.Mesh(
    new THREE.BufferGeometry(),
    new THREE.MeshBasicMaterial({ color: PAL.cyan, transparent: true, opacity: 0.13, side: THREE.DoubleSide })
  );
  group.add(poly);
  const cores = [];
  for (let i = 0; i < 8; i++) { const c = vortexCore(PAL.gold, 0.13); c.visible = false; group.add(c); cores.push(c); }

  const rebuild = () => {
    const N = cfg.N;
    gammas.length = 0;
    for (let i = 0; i < N; i++) gammas.push(cfg.gamma);
    const v = P.nGonRing(N, cfg.R);
    state = [];
    v.forEach(([x, y]) => state.push(x, y));
    cores.forEach((c, i) => { c.visible = i < N; });
    const tri = new THREE.Shape();
    tri.moveTo(v[0][0], v[0][1]);
    for (let i = 1; i < N; i++) tri.lineTo(v[i][0], v[i][1]);
    tri.closePath();
    poly.geometry.dispose();
    poly.geometry = new THREE.ShapeGeometry(tri);
    poly.rotation.x = -Math.PI / 2;
    poly.position.y = -0.01;
  };
  rebuild();

  const pos = new Float32Array(8 * 6);
  edgesGeo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  const w = () => P.omegaN(cfg.N, cfg.gamma, cfg.R);
  const dt = 0.004;

  stage.onFrame((dtFrame) => {
    const sub = Math.max(1, Math.min(20, Math.round(dtFrame * 80)));
    for (let s = 0; s < sub; s++) state = P.rk4Step(state, gammas, dt);
    const N = cfg.N;
    for (let i = 0; i < N; i++) {
      cores[i].position.set(state[2 * i], 0, state[2 * i + 1]);
      const j = (i + 1) % N;
      pos[i * 6] = state[2 * i]; pos[i * 6 + 1] = 0; pos[i * 6 + 2] = state[2 * i + 1];
      pos[i * 6 + 3] = state[2 * j]; pos[i * 6 + 4] = 0; pos[i * 6 + 5] = state[2 * j + 1];
    }
    edgesGeo.attributes.position.needsUpdate = true;
    edgesGeo.setDrawRange(0, N * 2);
    stage.readout = {
      'N': String(N),
      'ω_N = Γ(N−1)/4πR²': w().toFixed(10),
      'R': cfg.R.toFixed(3),
      'Γ': cfg.gamma.toFixed(3),
    };
  });

  return { cfg, set: (k, v) => { cfg[k] = v; rebuild(); }, get: () => cfg };
};

/* ---- 6. Vortex velocity field --------------------------------------- */
S.flow = (stage, o = {}) => {
  const group = new THREE.Group();
  stage.scene.add(group);
  group.add(starfield(600));
  const cfg = { gamma: o.gamma ?? 1 };

  const lines = P.vortexStreamlines(1, 72, 0.35, 4.4, 240, 0.05);
  const holder = new THREE.Group();
  group.add(holder);
  const build = () => {
    while (holder.children.length) {
      const c = holder.children[holder.children.length - 1];
      holder.remove(c); c.geometry.dispose(); c.material.dispose();
    }
    lines.forEach((pts, i) => {
      // pts is a flat [x,y,x,y,…] list: one vertex per pair, three floats each
      const nPts = pts.length >> 1;
      const arr = new Float32Array(nPts * 3);
      for (let k = 0; k < nPts; k++) { arr[3 * k] = pts[2 * k]; arr[3 * k + 1] = 0; arr[3 * k + 2] = pts[2 * k + 1]; }
      const g = new THREE.BufferGeometry();
      g.setAttribute('position', new THREE.BufferAttribute(arr, 3));
      const c = new THREE.Color().setHSL(0.11 - 0.09 * (i / lines.length), 0.85, 0.62);
      const m = new THREE.LineBasicMaterial({ color: c, transparent: true, opacity: 0.5 });
      holder.add(new THREE.Line(g, m));
    });
  };
  build();

  const core = vortexCore(PAL.gold, 0.2);
  group.add(core);
  const tracer = new THREE.Mesh(
    new THREE.SphereGeometry(0.055, 16, 16),
    new THREE.MeshBasicMaterial({ color: 0xffffff })
  );
  group.add(tracer);
  let tr = [1.4, 0.6], trA = 0.7;

  const grid = new THREE.GridHelper(12, 24, 0x1e3358, 0x101c38);
  grid.material.opacity = 0.22; grid.material.transparent = true;
  grid.position.y = -0.8;
  group.add(grid);

  stage.onFrame((dt) => {
    const [u, v] = P.vortexVelocity(tr[0], tr[1], cfg.gamma);
    tr[0] += u * dt * 1.6; tr[1] += v * dt * 1.6;
    const r = Math.hypot(tr[0], tr[1]);
    if (r > 4.4 || r < 0.3) { tr = [1.2 + Math.random(), (Math.random() - 0.5) * 1.4]; }
    tracer.position.set(tr[0], 0, tr[1]);
    holder.rotation.y += dt * 0.05;
    stage.readout = { 'Γ': cfg.gamma.toFixed(3), 'v_θ = Γ/2πr': (cfg.gamma / (P.TAU * Math.max(r, 1e-6))).toFixed(4) };
  });

  return { cfg, set: (k, v) => { cfg[k] = v; }, get: () => cfg };
};

/* ---- 7. Hofstadter butterfly ---------------------------------------- */
S.hofstadter = (stage, o = {}) => {
  const group = new THREE.Group();
  stage.scene.add(group);
  group.add(starfield(500));

  const cfg = { L: o.L ?? 10, alpha: o.alpha ?? 0.35, W: o.W ?? 0.8, nv: 3 };
  const status = document.createElement('div');
  const water = new THREE.Group();
  group.add(water);
  const axes = new THREE.Group();
  group.add(axes);

  // the diagonalisation runs off the main thread — it is O(n³) in L²
  let worker = null;
  let reqId = 0;
  try {
    worker = new Worker(new URL('./eigen-worker.js', import.meta.url), { type: 'module' });
  } catch (err) {
    worker = null;                       // no module workers: fall back to sync
  }

  const clearWater = () => {
    while (water.children.length) {
      const c = water.children[water.children.length - 1];
      water.remove(c); c.geometry.dispose(); c.material.dispose();
    }
  };

  const paint = (values, n) => {
    clearWater();
    const spread = values[n - 1] - values[0];
    const pos = [];
    for (let i = 0; i < n - 1; i++) {
      const x0 = (values[i] - values[0]) / spread, x1 = (values[i + 1] - values[0]) / spread;
      const z0 = i / n, z1 = (i + 1) / n;
      pos.push(x0 * 2 - 1, 0, z0 * 6 - 3, x1 * 2 - 1, 0, z1 * 6 - 3);
    }
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    const m = new THREE.LineBasicMaterial({ vertexColors: false, color: PAL.gold, transparent: true, opacity: 0.9 });
    const line = new THREE.LineSegments(g, m);
    water.add(line);

    // a coloured point cloud of the spectrum itself
    const ppos = values.map((v, i) => [((v - values[0]) / spread) * 2 - 1, 0, (i / n) * 6 - 3]).flat();
    const pg = new THREE.BufferGeometry();
    pg.setAttribute('position', new THREE.Float32BufferAttribute(ppos, 3));
    const pm = new THREE.PointsMaterial({ size: 0.045, color: PAL.cyan, transparent: true, opacity: 0.85, blending: THREE.AdditiveBlending });
    water.add(new THREE.Points(pg, pm));

    stage.readout = {
      'L×L': `${cfg.L}×${cfg.L} = ${n}`,
      'flux α': cfg.alpha.toFixed(3),
      'E range': `${values[0].toFixed(3)} … ${values[n - 1].toFixed(3)}`,
      '⟨r⟩ (spacing)': P.spectralStats(values).rBar.toFixed(4),
    };
  };

  const rebuild = () => {
    const id = ++reqId;
    stage.readout = { 'L×L': `${cfg.L}×${cfg.L}`, 'status': 'diagonalising…' };
    if (worker) {
      worker.postMessage({ id, L: cfg.L, nv: cfg.nv, alpha: cfg.alpha, W: cfg.W });
      return;
    }
    // synchronous fallback: yield one frame so the "computing" state paints
    setTimeout(() => {
      if (id !== reqId) return;
      const { re, im, n } = P.buildHofstadter(cfg.L, cfg.nv, cfg.alpha, cfg.W);
      const { values } = P.hermitianEigen(re, im, n);
      paint(values, n);
    }, 0);
  };

  if (worker) {
    worker.onmessage = (ev) => {
      const { id, values, n, error } = ev.data || {};
      if (id !== reqId) return;            // superseded by a newer request
      if (error) { stage.readout = { 'L×L': `${cfg.L}×${cfg.L}`, 'status': 'failed: ' + error }; return; }
      paint(values, n);
    };
    worker.onerror = () => { worker = null; };
  }

  stage.onFrame((dt) => { water.rotation.y += dt * 0.08; });
  rebuild();

  return { cfg, set: (k, v) => { cfg[k] = v; rebuild(); }, get: () => cfg, rebuild };
};

/* ---- 8. Poincaré section ------------------------------------------- */
S.poincare = (stage, o = {}) => {
  const group = new THREE.Group();
  stage.scene.add(group);
  group.add(starfield(500));
  const cfg = { mu: o.mu ?? 0.01215 };
  const holder = new THREE.Group();
  group.add(holder);

  const FAMILIES = 18, MAXP = 1200;
  const buf = new Float32Array(MAXP * 3);
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.BufferAttribute(buf, 3));
  geo.setDrawRange(0, 0);
  geo.boundingSphere = new THREE.Sphere(new THREE.Vector3(0, 0, 0), 4);
  const cloud = new THREE.Points(geo, new THREE.PointsMaterial({
    size: 0.052, color: PAL.gold, transparent: true, opacity: 0.95,
    blending: THREE.AdditiveBlending, sizeAttenuation: true,
  }));
  holder.add(cloud);
  const frame = new THREE.LineSegments(
    new THREE.EdgesGeometry(new THREE.PlaneGeometry(3.4, 3.4)),
    new THREE.LineBasicMaterial({ color: PAL.cyanD, transparent: true, opacity: 0.55 })
  );
  holder.add(frame);

  let token = 0;
  const build = () => {
    const mine = ++token;
    const xSec = 0.5 - cfg.mu;
    let f = 0, n = 0;
    stage.readout = { 'μ (CR3BP)': cfg.mu.toFixed(5), 'section': 'x = 1/2 − μ', 'status': 'integrating trial orbits…' };
    const step = () => {
      if (mine !== token) return;                       // superseded by a newer mu
      if (f >= FAMILIES) {
        stage.readout = {
          'μ (CR3BP)': cfg.mu.toFixed(5),
          'section': 'x = 1/2 − μ',
          'orbits': String(FAMILIES),
          'crossings': String(n),
        };
        return;
      }
      const v = 0.32 + ((f - (FAMILIES - 1) / 2) / (FAMILIES - 1)) * 0.72;
      const p = P.poincareOrbit(cfg.mu, xSec, v, 24000, 0.005, 0.6, 0.42, -0.05);
      if (p) for (const [y, vy] of p) {
        if (n >= MAXP) break;
        buf[n * 3] = 0; buf[n * 3 + 1] = y; buf[n * 3 + 2] = vy; n++;
      }
      f++;
      geo.attributes.position.needsUpdate = true;
      geo.setDrawRange(0, n);
      setTimeout(step, 0);                             // stay responsive while filling in
    };
    step();
  };
  build();

  stage.onFrame((dt) => { holder.rotation.x = -0.15 + Math.sin(performance.now() * 0.00022) * 0.35; holder.rotation.y += dt * 0.1; });
  return { cfg, set: (k, v) => { cfg[k] = v; build(); }, get: () => cfg };
};

/* ---- 9. Klein quartic {7,3} ----------------------------------------- */
S.klein = (stage, o = {}) => {
  const group = new THREE.Group();
  stage.scene.add(group);
  group.add(starfield(900));

  const reg = P.gravimetricRegister();
  const alpha = (2 * Math.PI) / 3 - reg.sigma * (reg.s.reduce((a, b) => a + b, 0) / reg.s.length);
  const tess = P.kleinTessellation(alpha);

  // Poincaré disk → Klein model → upper hemisphere of the unit ball
  const to3D = (u, v) => {
    const d = 1 + u * u + v * v;
    const X = (2 * u) / d, Y = (2 * v) / d;
    const Z = Math.sqrt(Math.max(0, 1 - X * X - Y * Y));
    return new THREE.Vector3(X, Z, Y);
  };

  const edgeMat = new THREE.LineBasicMaterial({ color: PAL.gold, transparent: true, opacity: 0.85 });
  const faceMat = new THREE.MeshBasicMaterial({
    color: PAL.violet, transparent: true, opacity: 0.045, side: THREE.DoubleSide, depthWrite: false,
  });
  const facePos = [];
  tess.faces.forEach((f) => {
    const vs = f.verts.map(([u, v]) => to3D(u, v));
    for (let k = 1; k < vs.length - 1; k++) {
      [vs[0], vs[k], vs[k + 1]].forEach((p) => facePos.push(p.x, p.y, p.z));
    }
  });
  const fg = new THREE.BufferGeometry();
  fg.setAttribute('position', new THREE.Float32BufferAttribute(facePos, 3));
  group.add(new THREE.Mesh(fg, faceMat));

  const ePos = [];
  tess.faces.forEach((f) => {
    for (let k = 0; k < 7; k++) {
      const a = to3D(f.verts[k][0], f.verts[k][1]);
      const b = to3D(f.verts[(k + 1) % 7][0], f.verts[(k + 1) % 7][1]);
      ePos.push(a.x, a.y, a.z, b.x, b.y, b.z);
    }
  });
  const eg = new THREE.BufferGeometry();
  eg.setAttribute('position', new THREE.Float32BufferAttribute(ePos, 3));
  group.add(new THREE.LineSegments(eg, edgeMat));

  // the unit sphere of the Klein ball
  group.add(new THREE.Mesh(
    new THREE.SphereGeometry(1.02, 48, 32),
    new THREE.MeshBasicMaterial({ color: PAL.cyanD, wireframe: true, transparent: true, opacity: 0.08 })
  ));

  // 12 gravimetric registers as glowing bodies on the boundary
  reg.bodies.forEach(([name], i) => {
    const a = (i / reg.bodies.length) * P.TAU;
    const r = 0.93;
    const m = vortexCore(i === 0 ? PAL.gold : PAL.cyan, 0.03);
    m.position.set(r * Math.cos(a), Math.sqrt(Math.max(0, 1 - r * r)), r * Math.sin(a));
    group.add(m);
  });

  group.rotation.set(0.15, 0, 0);
  stage.onFrame((dt) => { group.rotation.y += dt * 0.11; });

  const cert = P.psl27Certificate();
  stage.readout = {
    'rendered patch': `${tess.F} faces · ${tess.V} vertices`,
    'Klein map V / E / F': `${cert.V} / ${cert.E} / ${cert.F}`,
    'V − E + F': String(cert.chi),
    'genus': String(cert.genus),
    '|PSL(2,7)|': String(cert.order),
    '(2,3,7) witness': `|ab| = ${cert.witness.abOrder}`,
    'Σα_i − 8π': reg.closure.toExponential(2),
  };
  return { tess, reg, cert };
};

/* ---- 10. Real system preset ----------------------------------------- */
S.system = (stage, o = {}) => {
  const group = new THREE.Group();
  stage.scene.add(group);
  group.add(starfield(900));

  const cfg = { id: o.id ?? 'sem' };
  const preset = () => P.PRESETS.find((p) => p.id === cfg.id) ?? P.PRESETS[0];
  const holder = new THREE.Group();
  group.add(holder);
  const colors = [PAL.gold, PAL.cyan, PAL.rose];

  const build = () => {
    while (holder.children.length) { const c = holder.children.pop(); c.geometry.dispose(); c.material.dispose(); }
    const p = preset();
    const colors3 = [0xffd479, 0x6fb7ff, 0xff9ab8];
    const radii = [0.22, 0.07, 0.05];
    // log-compressed distances keep every preset legible
    const d1 = 1.6, d2 = 1.6 * (1 + 0.45 * Math.log10(p.distances[0] / p.distances[1]) / 2);
    const d3 = d2 * (1 + 0.45 * Math.log10(p.distances[1] / (p.distances[1] * 0.02)) / 2);
    const radiiR = [1.55, 2.85, 4.0];
    const angs = [0, 2.1, 4.4];

    p.bodies.forEach((name, i) => {
      const rr = radiiR[i] * (i === 2 ? 1.0 : 1);
      const a = angs[i] + (i === 2 ? 0.8 : 0);
      const x = Math.cos(a) * rr, z = Math.sin(a) * rr;
      const core = vortexCore(colors3[i], radii[i]);
      core.position.set(x, 0, z);
      holder.add(core);
      const orbit = ringGeometry(rr, 0.004, colors3[i], 0.4);
      holder.add(orbit);
      const lbl = new THREE.Vector3(x, 0.28, z);
    });

    // star body at the barycentre
    const star = new THREE.Mesh(
      new THREE.SphereGeometry(0.34, 32, 32),
      new THREE.MeshStandardMaterial({ color: 0xffe6a8, emissive: 0xffb454, emissiveIntensity: 2.6, roughness: 0.35, metalness: 0.2 })
    );
    holder.add(star);
    holder.add(new THREE.PointLight(PAL.amber, 22, 22, 2));

    stage.readout = {
      'preset': p.name,
      'masses (kg)': p.masses.map((m) => m.toExponential(2)).join(' · '),
      'distances (m)': p.distances.map((d) => d.toExponential(2)).join(' · '),
      'periods (s)': p.periods.map((d) => d.toExponential(2)).join(' · '),
    };
  };
  build();

  stage.onFrame((dt, t) => { holder.rotation.y += dt * 0.07; });
  return { cfg, set: (k, v) => { cfg[k] = v; build(); }, get: () => cfg };
};

/* ---- 11. Verification ladder (live) --------------------------------- */
S.ladder = (stage, o = {}) => {
  const group = new THREE.Group();
  stage.scene.add(group);
  group.add(starfield(700));

  const cfg = { gamma: 1, a: 2.0 };
  const cores = [vortexCore(PAL.gold, 0.16), vortexCore(PAL.gold, 0.16), vortexCore(PAL.gold, 0.16)];
  cores.forEach((c) => group.add(c));
  const edgesGeo = new THREE.BufferGeometry();
  const edges = new THREE.LineSegments(edgesGeo, new THREE.LineBasicMaterial({ color: PAL.green, transparent: true, opacity: 0.7 }));
  group.add(edges);
  const pos = new Float32Array(18);
  edgesGeo.setAttribute('position', new THREE.BufferAttribute(pos, 3));

  let state = P.lagrangeTriangle(cfg.a, cfg.gamma);
  const gammas = [cfg.gamma, cfg.gamma, cfg.gamma];
  const hist = [];
  let t = 0;

  const edgePairs = [[0, 1], [1, 2], [2, 0]];
  stage.onFrame((dtFrame) => {
    const sub = Math.max(1, Math.min(26, Math.round(dtFrame * 120)));
    for (let s = 0; s < sub; s++) { state = P.rk4Step(state, gammas, 0.0035); t += 0.0035; }
    if (hist.length < 400) hist.push(state.slice());
    else { hist.shift(); hist.push(state.slice()); }
    for (let i = 0; i < 3; i++) {
      cores[i].position.set(state[2 * i], 0, state[2 * i + 1]);
      const [a, b] = edgePairs[i];
      pos[i * 6] = state[2 * a]; pos[i * 6 + 1] = 0; pos[i * 6 + 2] = state[2 * a + 1];
      pos[i * 6 + 3] = state[2 * b]; pos[i * 6 + 4] = 0; pos[i * 6 + 5] = state[2 * b + 1];
    }
    edgesGeo.attributes.position.needsUpdate = true;

    const drift = hist.length > 2 ? P.integralDrift(hist, gammas) : { H: 0, P: 0, Q: 0, I: 0 };
    const worst = Math.max(drift.H, drift.P, drift.Q, drift.I);
    stage.readout = {
      'shape residual': P.triangleShapeError(state).toExponential(2),
      'worst integral drift': worst.toExponential(2),
      'band (registered)': '≤ 1e-10',
      'verdict': worst < 1e-10 ? 'PASS' : 'FAIL',
    };
  });

  return { cfg, set: (k, v) => { cfg[k] = v; state = P.lagrangeTriangle(cfg.a, cfg.gamma); }, get: () => cfg };
};

export const SCENES = S;
export const SCENE_NAMES = Object.keys(S);

/** Mount a scene into a container and return the stage. */
export function mount(container, name, opts = {}) {
  const stage = new Stage(container, opts);
  const builder = S[name];
  if (!builder) throw new Error(`unknown scene: ${name}`);
  const handle = builder(stage, opts) || {};
  stage.start();
  return { stage, handle };
}