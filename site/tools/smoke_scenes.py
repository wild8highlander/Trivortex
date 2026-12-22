#!/usr/bin/env python3
"""
TRIVORTEX — per-scene smoke test.

Every 3D scene of the site is mounted in a headless browser and the console
is watched: a scene that throws, or that produces a three.js warning (a NaN
geometry, for instance), is reported.  The scenes live in docs/site/assets/
js/viz3d.js and are served straight from the repository root.

Usage:
    python3 docs/tools/smoke_scenes.py
"""

from __future__ import annotations

import functools
import http.server
import json
import pathlib
import socketserver
import threading

ROOT = pathlib.Path(__file__).resolve().parents[2]


class Quiet(http.server.SimpleHTTPRequestHandler):
    """A static file server that keeps the console clean."""

    def log_message(self, *args):
        pass


class Server(socketserver.TCPServer):
    allow_reuse_address = True
    daemon_threads = True


def serve(directory):
    """Serve a directory on a free port and return (httpd, port)."""
    httpd = Server(("127.0.0.1", 0), functools.partial(Quiet, directory=str(directory)))
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    return httpd, httpd.server_address[1]


def main() -> int:
    from playwright.sync_api import sync_playwright

    httpd, port = serve(ROOT)
    failures = 0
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
            page = browser.new_page(viewport={"width": 1280, "height": 900})
            page.goto(
                f"http://127.0.0.1:{port}/docs/tools/smoke.html",
                wait_until="load",
                timeout=60000,
            )
            page.wait_for_function("() => window.__result && window.__result.done", timeout=180000)
            result = page.evaluate("() => window.__result")
            browser.close()
    finally:
        httpd.shutdown()

    for name, info in result["scenes"].items():
        clean = not info["threw"] and info["count"] == 0
        if not clean:
            failures += 1
        state = "OK " if clean else "BAD"
        print(f"{state} {name:12} threw={info['threw']} consoleErrors={info['count']}")
        for sample in info["sample"]:
            print("      ", sample[:160])

    print(json.dumps({"scenes": len(result["scenes"]), "failures": failures}))
    print("\nALL SCENES CLEAN" if failures == 0 else f"\n{failures} SCENE(S) FAILED")
    return 0 if failures == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
