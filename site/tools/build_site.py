#!/usr/bin/env python3
"""
TRIVORTEX — generator of the GitHub Pages site.

Every page shares one shell: the <head> with the Open Graph metadata, the
sticky navigation, the scroll-progress bar, the footer and the runtime
scripts.  Page bodies live in docs/tools/pages/*.html, so the design system
is edited in exactly one place and docs/site/ stays a pure static artefact
that GitHub Pages serves without a build step.

Usage:
    python3 docs/tools/build_site.py
"""
from __future__ import annotations

import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SITE = ROOT / "docs" / "site"
PAGES = ROOT / "docs" / "tools" / "pages"

# slug -> (label, title, description)
NAV = [
    ("index.html", "Overview", "TRIVORTEX — the three-body problem in the vortex model"),
    ("vortex-model.html", "Model", "The vortex model: Hamiltonian, integrals, Chaplygin invariant"),
    ("theory.html", "Theory", "Full theoretical derivations of the TRIVORTEX model"),
    ("theorem-3-1.html", "Theorem 3.1", "The closed-form rotating solution and its verification"),
    ("visualizations.html", "3D Atlas", "Nine interactive three-dimensional visualisations"),
    ("choreographies.html", "Choreographies", "The atlas of exact solutions"),
    ("verification.html", "Verification", "The independent ladder V1–V4, recomputed live"),
    ("system-presets.html", "Presets", "Real astronomical systems through the model"),
    ("research.html", "Research", "Twelve executable companion studies"),
    ("publications.html", "Publications", "The reading room: 56 monographs in four renditions"),
    ("code.html", "Code", "The 22-section executable document"),
]

META = {
    "index.html": (
        "TRIVORTEX — The Three-Body Problem in the Vortex Model",
        "A closed-form Lagrange-type rotating solution (Theorem 3.1), a Chaplygin topological integral, "
        "an interactive 22-section document and an independent four-check verification ladder.",
    ),
    "vortex-model.html": (
        "The Vortex Model — TRIVORTEX",
        "Point vortices with circulations, the Kirchhoff Hamiltonian, the four classical integrals and the "
        "Chaplygin topological integral that binds the gauge flux to the rotation.",
    ),
    "theory.html": (
        "Theory — full derivations — TRIVORTEX",
        "Every derivation of the TRIVORTEX model written out: from Euler's equation to the point-vortex "
        "Hamiltonian, the Chaplygin invariant, the proof of Theorem 3.1, the Hofstadter lattice, the "
        "Berry phase and the chaos layer.",
    ),
    "theorem-3-1.html": (
        "Theorem 3.1 — the closed form — TRIVORTEX",
        "r_k(t) = √C_Ch·(1 + ε cos(ωt + 2πk/3)) with ω = (2π/T)e^(C_Ch/π): an exact equilateral "
        "choreography, certified by ladder check V1 to 6.9×10⁻¹⁴.",
    ),
    "visualizations.html": (
        "3D Atlas — TRIVORTEX",
        "Eleven live WebGL visualisations driven by the real model: the trivortex braid, the Lagrange twin, "
        "the figure-eight choreography, the Hofstadter butterfly, the Poincaré section and the Klein quartic.",
    ),
    "choreographies.html": (
        "Choreographies — the atlas of exact solutions — TRIVORTEX",
        "Euler's collinear configurations, Lagrange's equilateral triangle, the Chenciner–Montgomery "
        "figure eight, the Trojan clouds and the Efimov ladder — with the equations that make them exact.",
    ),
    "verification.html": (
        "Verification — the ladder V1–V4 — TRIVORTEX",
        "An independent checker that shares no code with the document, re-derived from scratch: choreography, "
        "rigid rotation, integral conservation and robustness.",
    ),
    "system-presets.html": (
        "Real system presets — TRIVORTEX",
        "Sun–Earth–Moon, α Centauri, Pluto–Charon–Nix, Earth–Moon–ISS, Jupiter–Io–Europa and "
        "Saturn–Titan–Enceladus pushed through the vortex model.",
    ),
    "research.html": (
        "Research lab — TRIVORTEX",
        "Twelve executable companion studies, TRX-01 to TRX-12, each with registered acceptance checks, "
        "committed JSON protocols and a bilingual monograph.",
    ),
    "publications.html": (
        "Publications — the reading room — TRIVORTEX",
        "28 typeset PDFs, 28 editable DOCX renditions and 14 HTML sources — the complete monograph "
        "library of the program in Russian and English.",
    ),
    "code.html": (
        "Code — the 22-section document — TRIVORTEX",
        "One physics kernel in three language mirrors, an interactive fifteen-mode menu and a seven-format "
        "report engine.",
    ),
    "citation.html": (
        "Citation — TRIVORTEX",
        "CFF metadata, BibTeX, the version DOI and the concept DOI for the TRIVORTEX research program.",
    ),
    "license.html": (
        "License — TRIVORTEX",
        "IPL-RP-1.0: personal, research and educational use with attribution; redistribution and commercial "
        "use require the author's written permission.",
    ),
    "404.html": (
        "Page not found — TRIVORTEX",
        "The requested page is not part of the TRIVORTEX documentation site.",
    ),
}

SHELL = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<meta name="description" content="{description}">
<meta name="author" content="Isaev Iskhak Khamzatovich">
<meta name="theme-color" content="#070b16">
<meta property="og:type" content="website">
<meta property="og:site_name" content="TRIVORTEX">
<meta property="og:title" content="{title}">
<meta property="og:description" content="{description}">
<meta property="og:image" content="https://wild8highlander.github.io/Trivortex/assets/img/social-preview.png">
<meta property="og:url" content="https://wild8highlander.github.io/Trivortex/{slug}">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" type="image/svg+xml" href="assets/img/logo-trivortex.svg">
<link rel="preload" href="assets/fonts/space-grotesk-latin-wght-normal.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="assets/fonts/jetbrains-mono-latin-wght-normal.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="assets/vendor/katex/katex.min.css">
<link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<div class="progress-bar"></div>
<header class="site">
  <div class="wrap">
    <a class="brand" href="index.html">
      <svg class="mark" viewBox="0 0 32 32" aria-hidden="true"><g fill="none" stroke="currentColor" stroke-width="1.6">
        <circle cx="16" cy="16" r="11" stroke-opacity=".55"/><ellipse cx="16" cy="16" rx="11" ry="4.2"/>
        <ellipse cx="16" cy="16" rx="11" ry="4.2" transform="rotate(60 16 16)"/>
        <ellipse cx="16" cy="16" rx="11" ry="4.2" transform="rotate(120 16 16)"/>
      </g></svg>TRIVORTEX</a>
    <button class="nav-toggle" aria-label="Toggle navigation" aria-expanded="false">&#9776;</button>
    <nav class="main">{nav}</nav>
  </div>
</header>
<main>
{body}
</main>
<footer class="site">
  <div class="wrap">
    <div class="cols">
      <div>
        <div class="footer-title">TRIVORTEX</div>
        <p class="small muted">The three-body (and N-body) problem in the vortex model — a research
        document with a verification ladder, by Isaev Iskhak Khamzatovich. Every number on this site is
        computed live in the browser from the same equations the repository certifies.</p>
        <p class="small mono" style="color:var(--gold-l)">DOI 10.5281/zenodo.21825394</p>
        <div class="badge-row" style="margin-top:14px">
          <span class="pill"><b>22</b> sections</span>
          <span class="pill"><b>220</b> tests</span>
          <span class="pill"><b>12</b> studies</span>
          <span class="pill"><b>8</b> ports</span>
        </div>
      </div>
      <div>
        <strong>Model</strong><br>
        <a href="vortex-model.html">Vortex model</a><br>
        <a href="theory.html">Theory — full derivations</a><br>
        <a href="theorem-3-1.html">Theorem 3.1</a><br>
        <a href="choreographies.html">Choreographies</a><br>
        <a href="system-presets.html">Real system presets</a>
      </div>
      <div>
        <strong>Program</strong><br>
        <a href="visualizations.html">3D Atlas</a><br>
        <a href="verification.html">Verification V1–V4</a><br>
        <a href="research.html">Research lab</a><br>
        <a href="publications.html">Publications</a><br>
        <a href="code.html">Code — 22 sections</a><br>
        <a href="citation.html">Citation &amp; DOI</a><br>
        <a href="license.html">License</a>
      </div>
    </div>
    <p class="small footer-bottom">© 2026 Isaev Iskhak Khamzatovich · Concept DOI 10.5281/zenodo.21825393 ·
    License IPL-RP-1.0 · <a href="https://github.com/wild8highlander/Trivortex">github.com/wild8highlander/Trivortex</a></p>
  </div>
</footer>
<script defer src="assets/vendor/katex/katex.min.js"></script>
<script defer src="assets/vendor/katex/auto-render.min.js"></script>
<script type="module" src="assets/js/site.js"></script>
{extra}
</body>
</html>
"""


def build() -> int:
    missing = []
    for slug, *_ in NAV:
        frag = PAGES / slug.replace(".html", ".html")
        if not frag.exists():
            missing.append(slug)
    if missing:
        print("missing fragments:", ", ".join(missing), file=sys.stderr)
        return 1

    for frag in sorted(PAGES.glob("*.html")):
        slug = frag.name
        title, description = META.get(
            slug,
            ("TRIVORTEX", "The three-body problem in the vortex model."),
        )
        nav = "\n    ".join(
            '<a href="{h}"{c}>{t}</a>'.format(
                h=h, t=t, c=' class="active"' if h == slug else ""
            )
            for h, t, _ in NAV
        )
        body = frag.read_text(encoding="utf-8").rstrip()
        extra = ""
        page_js = PAGES / (slug.replace(".html", ".js"))
        if page_js.exists():
            extra = f'<script type="module" src="assets/js/pages/{page_js.name}"></script>'
        html = SHELL.format(title=title, description=description, slug=slug, nav=nav, body=body, extra=extra)
        (SITE / slug).write_text(html, encoding="utf-8")
        print(f"built {slug} ({len(html):,} bytes)")

    # the per-page modules ship next to the shared runtime
    target = SITE / "assets" / "js" / "pages"
    target.mkdir(parents=True, exist_ok=True)
    for module in sorted(PAGES.glob("*.js")):
        (target / module.name).write_text(module.read_text(encoding="utf-8"), encoding="utf-8")
        print(f"copied {module.name}")

    print("done")
    return 0


if __name__ == "__main__":
    raise SystemExit(build())
