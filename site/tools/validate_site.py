#!/usr/bin/env python3
"""
TRIVORTEX — render check of the static site.

Every page of docs/site is opened in a headless browser and inspected:
HTTP status, console errors, failed requests and the pixels of every canvas.
The canvases are measured while they are on screen, because the 3D stage
pauses its render loop for off-screen viewers.

Usage:
    python3 docs/tools/validate_site.py
    python3 docs/tools/validate_site.py --pages index.html,theory.html
"""
from __future__ import annotations

import argparse
import functools
import http.server
import json
import pathlib
import socketserver
import sys
import tempfile
import threading

ROOT = pathlib.Path(__file__).resolve().parents[1]
SITE = ROOT / "site"

PAGES = [
    "index.html",
    "theory.html",
    "visualizations.html",
    "verification.html",
    "vortex-model.html",
    "theorem-3-1.html",
    "choreographies.html",
    "system-presets.html",
    "research.html",
    "publications.html",
    "code.html",
    "citation.html",
    "license.html",
    "404.html",
]

CANVAS_PROBE = """async () => {
  const sleep = (ms) => new Promise(r => setTimeout(r, ms));
  const measure = (c) => new Promise((resolve) => {
    requestAnimationFrame(() => {
      const w = c.width, h = c.height;
      const c2 = document.createElement('canvas');
      c2.width = w; c2.height = h;
      const ctx = c2.getContext('2d');
      ctx.drawImage(c, 0, 0);
      const d = ctx.getImageData(0, 0, w, h).data;
      let mn = 255, mx = 0, sum = 0, sum2 = 0, n = 0, lit = 0;
      for (let i = 0; i < d.length; i += 4) {
        const v = (d[i] + d[i + 1] + d[i + 2]) / 3;
        if (v < mn) mn = v;
        if (v > mx) mx = v;
        sum += v; sum2 += v * v; n++;
        if (v > 12) lit++;
      }
      const mean = sum / n;
      resolve({ w, h, min: +mn.toFixed(1), max: +mx.toFixed(1), mean: +mean.toFixed(2),
                std: +Math.sqrt(Math.max(0, sum2 / n - mean * mean)).toFixed(2),
                litPct: +(100 * lit / n).toFixed(1) });
    });
  });
  const owners = [];
  document.querySelectorAll('canvas').forEach((c) => {
    const host = c.closest('[data-scene]');
    const key = host ? (host.dataset.scene || 'host') : (c.id || ('c' + owners.length));
    if (!owners.some((o) => o.key === key)) owners.push({ key, host, canvas: c });
  });
  const out = [];
  for (const o of owners) {
    if (o.host) {
      o.host.scrollIntoView({ block: 'center', behavior: 'instant' });
      await sleep(1100);
    }
    out.push(await measure(o.canvas));
  }
  window.scrollTo({ top: 0, behavior: 'instant' });
  return out;
}"""


class Quiet(http.server.SimpleHTTPRequestHandler):
    """A static file server that keeps the console clean."""

    def log_message(self, *args):
        pass

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


class Server(socketserver.TCPServer):
    allow_reuse_address = True
    daemon_threads = True


def serve(directory):
    """Serve a directory on a free port and return (httpd, port)."""
    httpd = Server(("127.0.0.1", 0), functools.partial(Quiet, directory=str(directory)))
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    return httpd, httpd.server_address[1]


def parse_args(argv):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pages", default="", help="comma separated list of pages to check")
    parser.add_argument("--shots", default="", help="directory for the screenshots")
    return parser.parse_args(argv)


def main(argv=None) -> int:
    args = parse_args(sys.argv[1:] if argv is None else argv)
    pages = [p.strip() for p in args.pages.split(",") if p.strip()] or list(PAGES)
    if args.shots:
        shots = pathlib.Path(args.shots)
    else:
        shots = pathlib.Path(tempfile.mkdtemp("trivortex-shots-"))
    shots.mkdir(parents=True, exist_ok=True)

    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        print("playwright is not installed — pip install playwright && playwright install chromium")
        return 2

    httpd, port = serve(SITE)
    report = []
    problems = []
    try:
        with sync_playwright() as pw:
            browser = pw.chromium.launch(
                args=[
                    "--use-gl=angle",
                    "--use-angle=swiftshader",
                    "--enable-unsafe-swiftshader",
                    "--disable-gpu-sandbox",
                    "--no-sandbox",
                    "--disable-dev-shm-usage",
                ]
            )
            context = browser.new_context(
                viewport={"width": 1440, "height": 1000}, device_scale_factor=1
            )
            for page in pages:
                errors, bad = [], []
                tab = context.new_page()
                tab.on("console", lambda m: errors.append(m.text) if m.type == "error" else None)
                tab.on("pageerror", lambda e: errors.append("PAGEERROR: " + str(e)))
                tab.on(
                    "response",
                    lambda r: bad.append(f"{r.status} {r.url}") if r.status >= 400 else None,
                )
                response = tab.goto(
                    f"http://127.0.0.1:{port}/{page}", wait_until="load", timeout=60000
                )
                tab.wait_for_timeout(3000)

                # scroll until every lazily mounted viewer has started
                for _ in range(4):
                    before = tab.evaluate(
                        "() => document.querySelectorAll('[data-scene] canvas').length"
                    )
                    tab.evaluate(
                        """async () => {
                            const step = Math.round(window.innerHeight * 0.6);
                            for (let i = 0; i < 80; i++) {
                                const h = document.body.scrollHeight;
                                const y = i * step;
                                if (y > h) break;
                                window.scrollTo({ top: y, left: 0, behavior: 'instant' });
                                await new Promise(r => setTimeout(r, 240));
                            }
                            window.scrollTo({ top: 0, left: 0, behavior: 'instant' });
                        }"""
                    )
                    tab.wait_for_timeout(3000)
                    after = tab.evaluate(
                        "() => document.querySelectorAll('[data-scene] canvas').length"
                    )
                    if after == before:
                        break

                stats = tab.evaluate(
                    """() => {
                        const canvases = Array.from(document.querySelectorAll('canvas'));
                        const h1 = document.querySelector('h1');
                        return {
                            title: document.title,
                            h1: h1 ? h1.innerText.trim().slice(0, 60) : null,
                            canvases: canvases.length,
                            katex: document.querySelectorAll('.katex').length,
                            bodyH: document.body.scrollHeight,
                            broken: Array.from(document.querySelectorAll('img'))
                                .filter((i) => i.complete && i.naturalWidth === 0).map((i) => i.src),
                            nav: document.querySelectorAll('nav.main a').length,
                            fonts: {
                                grotesk: document.fonts.check('16px "Space Grotesk"'),
                                mono: document.fonts.check('16px "JetBrains Mono"'),
                            },
                        };
                    }"""
                )
                canvases = tab.evaluate(CANVAS_PROBE)
                tab.screenshot(path=str(shots / page.replace(".html", ".png")))
                blank = [
                    v
                    for v in canvases
                    if not v.get("err") and (v.get("std", 0) < 0.6 or v.get("litPct", 0) < 0.5)
                ]
                flags = ""
                if errors:
                    flags += " JS-ERR"
                if bad:
                    flags += " HTTP-4xx"
                if blank:
                    flags += " BLANK-CANVAS"
                if flags:
                    problems.append(f"{page}{flags}")
                report.append(
                    {
                        "page": page,
                        "status": response.status if response else None,
                        "errors": errors[:8],
                        "http4xx": bad[:8],
                        "stats": stats,
                        "canvases": canvases,
                    }
                )
                print(
                    f"--- {page}: {response.status if response else '?'} "
                    f"canvas={stats['canvases']} katex={stats['katex']} "
                    f"errors={len(errors)} http4xx={len(bad)} {flags}",
                    flush=True,
                )
                for entry in canvases[:6]:
                    print("      canvas", entry)
                if errors:
                    print("      ERRORS:", errors[:3])
                if bad:
                    print("      HTTP:", bad[:4])
                tab.close()
            browser.close()
    finally:
        httpd.shutdown()

    (shots / "report.json").write_text(json.dumps(report, indent=1), encoding="utf-8")
    print("\n=== PROBLEMS ===")
    print("\n".join(problems) if problems else "none")
    return 0 if not problems else 1


if __name__ == "__main__":
    raise SystemExit(main())
