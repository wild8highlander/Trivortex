/**
 * TRIVORTEX — site runtime.
 * Navigation, reveal, math rendering, counters, and the viewer glue that
 * binds a 3D stage to its HUD and control bar.
 *
 * License: LicenseRef-Proprietary-Wild8Highlander-1.0
 */

export const TVX = (() => {
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));

  /* ------------------------------------------------------------ chrome */
  function initChrome() {
    // mobile nav
    const toggle = $('.nav-toggle');
    const nav = $('nav.main');
    if (toggle && nav) {
      toggle.addEventListener('click', () => {
        nav.classList.toggle('open');
        toggle.textContent = nav.classList.contains('open') ? '✕' : '☰';
      });
    }

    // scroll progress
    const bar = $('.progress-bar');
    if (bar) {
      const upd = () => {
        const h = document.documentElement.scrollHeight - window.innerHeight;
        bar.style.width = `${h > 0 ? (window.scrollY / h) * 100 : 0}%`;
      };
      window.addEventListener('scroll', upd, { passive: true });
      upd();
    }

    // reveal on scroll
    const targets = $$('.reveal');
    if (targets.length) {
      const io = new IntersectionObserver(
        (entries) => entries.forEach((e) => {
          if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); }
        }),
        { threshold: 0.08, rootMargin: '0px 0px -40px 0px' }
      );
      targets.forEach((t) => io.observe(t));
    }

    // counters
    const nums = $$('[data-count]');
    if (nums.length) {
      const cio = new IntersectionObserver((entries) => entries.forEach((e) => {
        if (!e.isIntersecting) return;
        const el = e.target;
        cio.unobserve(el);
        const target = parseFloat(el.dataset.count);
        const dec = parseInt(el.dataset.decimals || '0', 10);
        const dur = 1100;
        const t0 = performance.now();
        const step = (t) => {
          const k = Math.min(1, (t - t0) / dur);
          const e2 = 1 - Math.pow(1 - k, 3);
          el.textContent = (target * e2).toFixed(dec);
          if (k < 1) requestAnimationFrame(step);
        };
        requestAnimationFrame(step);
      }), { threshold: 0.4 });
      nums.forEach((n) => cio.observe(n));
    }

    // copy buttons on code blocks
    $$('pre').forEach((pre) => {
      const wrap = pre.parentElement;
      if (!wrap || wrap.classList.contains('code-block')) return;
      wrap.classList.add('code-block');
      const btn = document.createElement('button');
      btn.className = 'btn btn-ghost copy small';
      btn.textContent = 'copy';
      btn.addEventListener('click', async () => {
        try {
          await navigator.clipboard.writeText(pre.innerText);
          btn.textContent = 'copied ✓';
        } catch { btn.textContent = 'select & copy'; }
        setTimeout(() => { btn.textContent = 'copy'; }, 1600);
      });
      wrap.appendChild(btn);
    });

    // tabs
    $$('[data-tabs]').forEach((group) => {
      const btns = $$('button', group);
      btns.forEach((b) => b.addEventListener('click', () => {
        btns.forEach((x) => x.classList.remove('active'));
        b.classList.add('active');
        const id = b.dataset.tab;
        const scope = document.getElementById(group.dataset.tabs);
        if (scope) $$('.tab-panel', scope).forEach((p) => p.classList.toggle('active', p.id === id));
      }));
    });

    // copy for citation blocks
    $$('[data-copy-target]').forEach((btn) => {
      btn.addEventListener('click', async () => {
        const src = document.getElementById(btn.dataset.copyTarget);
        if (!src) return;
        try { await navigator.clipboard.writeText(src.innerText); } catch { /* ignore */ }
        const old = btn.textContent;
        btn.textContent = 'copied ✓';
        setTimeout(() => { btn.textContent = old; }, 1500);
      });
    });

    // footnote-style anchors
    $$('a[href^="#"]').forEach((a) => {
      a.addEventListener('click', (e) => {
        const t = document.querySelector(a.getAttribute('href'));
        if (t) { e.preventDefault(); t.scrollIntoView({ behavior: 'smooth', block: 'start' }); }
      });
    });
  }

  /* -------------------------------------------------------------- math */
  function renderMath() {
    if (window.katex) {
      const render = window.renderMathInElement || window.katex?.renderMathInElement;
      if (render) {
        render(document.body, {
          delimiters: [
            { left: '$$', right: '$$', display: true },
            { left: '\\[', right: '\\]', display: true },
            { left: '$', right: '$', display: false },
            { left: '\\(', right: '\\)', display: false },
          ],
          throwOnError: false,
          ignoredClasses: ['no-math'],
        });
      }
    }
    // number equations that carry an .eq-tag sibling
    $$('.eq').forEach((eq, i) => {
      if (!eq.dataset.tag) {
        const t = document.createElement('span');
        t.className = 'eq-tag';
        t.textContent = `(${i + 1})`;
        eq.appendChild(t);
      }
    });
  }

  /* ----------------------------------------------------------- viewers */
  const viewers = new Map();

  /**
   * Mount a 3D scene into [data-scene] containers.
   * Each container may carry a sibling .viewer-bar with range inputs bound to
   * the scene handle's set()/get() methods.
   */
  async function mountViewers() {
    const { mount } = await import('./viz3d.js');
    const hosts = $$('[data-scene]');

    const mountOne = (host) => {
      const name = host.dataset.scene;
      const loading = host.querySelector('.viewer-loading');
      try {
        const { stage, handle } = mount(host, name, {
          bloom: parseFloat(host.dataset.bloom || '0.72'),
          autoRotate: parseFloat(host.dataset.rotate ?? '0.045'),
          label: host.dataset.label || '',
        });
        const hud = host.parentElement?.querySelector('.viewer-hud') || host.querySelector('.viewer-hud');
        let last = 0;
        const paint = () => {
          const now = performance.now();
          if (now - last < 110) return;
          last = now;
          if (!hud) return;
          const rows = Object.entries(stage.readout || {})
            .map(([k, v]) => `<div><b>${k}</b> ${v}</div>`)
            .join('');
          hud.innerHTML = rows;
        };
        const tick = () => { paint(); if (viewers.get(host)) requestAnimationFrame(tick); };
        tick();
        viewers.set(host, { stage, handle });

        // control bar
        const bar = host.parentElement?.querySelector('.viewer-bar');
        if (bar && handle.set) {
          $$('input[type=range]', bar).forEach((inp) => {
            const param = inp.dataset.param;
            const out = bar.querySelector(`[data-val="${param}"]`);
            const apply = () => {
              const v = parseFloat(inp.value);
              if (out) out.textContent = v.toFixed(parseInt(inp.dataset.decimals || '3', 10));
              handle.set(param, v);
            };
            inp.addEventListener('input', apply);
            apply();
          });
          $$('select[data-param]', bar).forEach((sel) => {
            sel.addEventListener('change', () => {
              const raw = sel.value;
              handle.set(sel.dataset.param, isNaN(parseFloat(raw)) ? raw : parseFloat(raw));
            });
          });
          $$('button[data-scene-action]', bar).forEach((btn) => {
            btn.addEventListener('click', () => {
              const act = btn.dataset.sceneAction;
              if (act === 'rebuild' && handle.rebuild) handle.rebuild();
            });
          });
        }
        if (loading) loading.classList.add('hidden');
      } catch (err) {
        console.error('[tvx] scene failed', name, err);
        if (loading) loading.textContent = '3D unavailable on this device';
      }
    };

    // Scenes mount lazily. A single page can carry six WebGL contexts, and the
    // Hofstadter spectrum and the Poincare section are expensive to build, so
    // each viewer starts only when it comes close to the viewport.
    if (!('IntersectionObserver' in window)) { hosts.forEach(mountOne); return; }
    const pending = new Set(hosts);
    const mountPending = (host) => {
      if (!pending.has(host)) return;
      pending.delete(host);
      io.unobserve(host);
      mountOne(host);
    };
    const io = new IntersectionObserver((entries) => {
      for (const en of entries) {
        // On a busy main thread the observer can be delivered late, long after
        // the element has scrolled past: such a viewer must still come alive.
        const passed = en.boundingClientRect.bottom < 0;
        if (en.isIntersecting || passed) mountPending(en.target);
      }
    }, { rootMargin: '300px 0px' });
    hosts.forEach((h) => io.observe(h));

    // A fast scroll can jump over a viewer without the observer ever seeing
    // it cross the viewport. The sweep catches those: a viewer is due once the
    // deepest scroll position has reached its top edge.
    let queued = false;
    let deepest = 0;
    const sweep = () => {
      queued = false;
      deepest = Math.max(deepest, window.scrollY);
      for (const host of pending) {
        const top = host.getBoundingClientRect().top + window.scrollY;
        if (top <= deepest + window.innerHeight) mountPending(host);
      }
    };
    const schedule = () => {
      if (queued) return;
      queued = true;
      requestAnimationFrame(sweep);
    };
    window.addEventListener('scroll', schedule, { passive: true });
    const timer = setInterval(() => {
      sweep();
      if (!pending.size) clearInterval(timer);
    }, 400);
    sweep();
  }

  /* -------------------------------------------------- canvas-2d posters */
  /** Lightweight Canvas2D posters for the gallery cards (no WebGL context). */
  function posters() {
    const draws = {
      orbits: (ctx, w, h) => {
        ctx.fillStyle = '#05080f'; ctx.fillRect(0, 0, w, h);
        const g = ctx.createRadialGradient(w / 2, h / 2, 0, w / 2, h / 2, w * 0.6);
        g.addColorStop(0, 'rgba(89,194,255,.16)'); g.addColorStop(1, 'rgba(5,8,15,0)');
        ctx.fillStyle = g; ctx.fillRect(0, 0, w, h);
        const cols = ['#d4af37', '#59c2ff', '#a98bff'];
        for (let k = 0; k < 3; k++) {
          ctx.beginPath();
          for (let i = 0; i <= 240; i++) {
            const th = (i / 240) * Math.PI * 2;
            const r = (w * 0.3) * (1 + 0.28 * Math.cos(th + (k * 2 * Math.PI) / 3));
            const x = w / 2 + r * Math.cos(th), y = h / 2 + r * Math.sin(th) * 0.62;
            i ? ctx.lineTo(x, y) : ctx.moveTo(x, y);
          }
          ctx.closePath();
          ctx.strokeStyle = cols[k]; ctx.globalAlpha = 0.75; ctx.lineWidth = 1.6; ctx.stroke();
        }
        ctx.globalAlpha = 1;
      },
      ring: (ctx, w, h) => {
        ctx.fillStyle = '#05080f'; ctx.fillRect(0, 0, w, h);
        const cx = w / 2, cy = h / 2, R = Math.min(w, h) * 0.32;
        ctx.strokeStyle = 'rgba(212,175,55,.35)';
        ctx.beginPath(); ctx.arc(cx, cy, R, 0, 7); ctx.stroke();
        for (let k = 0; k < 7; k++) {
          const a = (k / 7) * Math.PI * 2;
          const x = cx + R * Math.cos(a), y = cy + R * Math.sin(a);
          ctx.beginPath(); ctx.arc(x, y, 5.5, 0, 7);
          ctx.fillStyle = '#f2d98d'; ctx.shadowColor = '#d4af37'; ctx.shadowBlur = 16; ctx.fill();
          ctx.shadowBlur = 0;
          ctx.beginPath(); ctx.moveTo(cx, cy); ctx.lineTo(x, y);
          ctx.strokeStyle = 'rgba(89,194,255,.25)'; ctx.lineWidth = 1; ctx.stroke();
        }
      },
      spectrum: (ctx, w, h) => {
        ctx.fillStyle = '#05080f'; ctx.fillRect(0, 0, w, h);
        const n = 150;
        for (let i = 0; i < n; i++) {
          const u = i / n;
          const x = w * (0.1 + 0.8 * u);
          const y = h * 0.5 + Math.sin(u * 34) * h * 0.26 * Math.exp(-u * 1.1);
          ctx.fillStyle = `rgba(212,175,55,${0.25 + 0.6 * Math.exp(-u * 1.4)})`;
          ctx.fillRect(x, y - 1.2, 1.4, 2.4);
        }
        ctx.strokeStyle = 'rgba(89,194,255,.2)';
        ctx.beginPath(); ctx.moveTo(0, h / 2); ctx.lineTo(w, h / 2); ctx.stroke();
      },
      section: (ctx, w, h) => {
        ctx.fillStyle = '#05080f'; ctx.fillRect(0, 0, w, h);
        for (let i = 0; i < 900; i++) {
          const x = w / 2 + (Math.random() - 0.5) * w * 0.78;
          const y = h / 2 + Math.sin(x * 0.02 + Math.random()) * h * 0.33;
          ctx.fillStyle = `rgba(212,175,55,${0.25 + Math.random() * 0.6})`;
          ctx.fillRect(x, y, 1.3, 1.3);
        }
        ctx.strokeStyle = 'rgba(89,194,255,.22)';
        ctx.strokeRect(w * 0.11, h * 0.16, w * 0.78, h * 0.68);
      },
      klein: (ctx, w, h) => {
        ctx.fillStyle = '#05080f'; ctx.fillRect(0, 0, w, h);
        const cx = w / 2, cy = h / 2, R = Math.min(w, h) * 0.42;
        ctx.strokeStyle = 'rgba(169,139,255,.35)';
        ctx.beginPath(); ctx.arc(cx, cy, R, 0, 7); ctx.stroke();
        for (let f = 0; f < 24; f++) {
          const a0 = (f / 24) * Math.PI * 2, a1 = ((f + 1) / 24) * Math.PI * 2;
          ctx.beginPath();
          for (let k = 0; k <= 7; k++) {
            const a = a0 + ((a1 - a0) * k) / 7;
            const rr = R * (0.42 + 0.2 * Math.cos(k - 1));
            const x = cx + rr * Math.cos(a + f * 0.3), y = cy + rr * Math.sin(a + f * 0.3);
            k ? ctx.lineTo(x, y) : ctx.moveTo(x, y);
          }
          ctx.closePath();
          ctx.strokeStyle = 'rgba(212,175,55,.5)'; ctx.lineWidth = 1; ctx.stroke();
        }
      },
      field: (ctx, w, h) => {
        ctx.fillStyle = '#05080f'; ctx.fillRect(0, 0, w, h);
        const cx = w / 2, cy = h / 2;
        ctx.strokeStyle = 'rgba(89,194,255,.5)';
        for (let i = 1; i <= 8; i++) {
          ctx.beginPath();
          ctx.arc(cx, cy, (Math.min(w, h) * 0.055) * i, 0, 7);
          ctx.stroke();
        }
        ctx.beginPath(); ctx.arc(cx, cy, 7, 0, 7);
        ctx.fillStyle = '#f2d98d'; ctx.shadowColor = '#d4af37'; ctx.shadowBlur = 22; ctx.fill();
        ctx.shadowBlur = 0;
      },
    };
    $$('[data-poster]').forEach((cv) => {
      const kind = cv.dataset.poster;
      const fn = draws[kind];
      if (!fn) return;
      const render = () => {
        const dpr = Math.min(window.devicePixelRatio || 1, 2);
        const w = cv.clientWidth || 320, h = cv.clientHeight || 200;
        cv.width = w * dpr; cv.height = h * dpr;
        const ctx = cv.getContext('2d');
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        fn(ctx, w, h);
      };
      render();
      window.addEventListener('resize', render);
    });
  }

  /* --------------------------------------------------------------- boot */
  function boot() {
    initChrome();
    renderMath();
    posters();
    mountViewers();
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot);
  else boot();

  return { $, $$, initChrome, renderMath, mountViewers, posters, viewers, boot };
})();

export default TVX;