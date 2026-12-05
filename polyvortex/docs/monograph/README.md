# THE POLYVORTEX MONOGRAPH — the big book (RU + EN, md + docx + pdf)

The complete research narrative of the N-vortex extension bench as one
volume, in two languages and three formats each:

| rendition | language | format | role |
|-----------|:--------:|--------|------|
| [`monograph_EN.md`](monograph_EN.md) | EN | Markdown | the committed source |
| [`monograph_EN.docx`](monograph_EN.docx) | EN | DOCX | the editable master (field TOC) |
| [`monograph_EN.pdf`](monograph_EN.pdf) | EN | PDF | the typeset, print-ready edition |
| [`monograph_RU.md`](monograph_RU.md) | RU | Markdown | the committed source |
| [`monograph_RU.docx`](monograph_RU.docx) | RU | DOCX | the editable master (field TOC) |
| [`monograph_RU.pdf`](monograph_RU.pdf) | RU | PDF | the typeset, print-ready edition |

## What is inside

The big monograph carries the whole W-ladder program in one volume: the
two layers of the model (Layer K numeric, Layer G analytic) and the
question of where they touch; the seven statements — Theorem A (the rigid
rotation generalized to $N$-gon), Theorem B (the admissibility threshold
$\pi\ln 2$), Theorem E (the Havelock stability threshold), Lemma C (the
kinematic obstruction), Lemma D (the averaged-frequency bridge, the
D1 curve), Theorem B2 (the master-formula-v2 threshold family) and
Theorem F (the circulation domain of the polygon fixture) — with
statements, proofs and protocol bindings; the W1–W9
ladder with its registered tolerance bands; all four figures embedded at
300 dpi; the relation map to the parent framework's registers V1–V4 and
roadmap items T1/T3/T5/P4; and the honesty chapter that keeps H1 and H2
honestly obstructed.

## The quoting rule

Every number printed in the monograph originates from the committed
protocols in [`../../results/protocols/`](../../results/protocols/).
The monograph quotes the protocols verbatim — it never recomputes,
approximates or rounds beyond the printed precision of its sources.

## The rendition status (v1.2.0)

The Markdown sources are the committed source of truth and are current
with v1.2.0 (the master formula v2 sections 8–9, the W8/W9 protocol
summary, the extended formalization queue). The DOCX/PDF renditions
still carry the v1.1.0 styled build: the house rendition pass embeds
the 300-dpi figures and the navy-gold design system on top of these
Markdown sources, so the styled rebuild is run by the same tooling that
produced the previous volumes (pandoc `--reference-doc` + the figure
embed). Until that pass is re-run, quote the Markdown sources for the
v1.2.0 numbers.

## The rendition pipeline

`monograph_<LANG>.md` → (pandoc + the navy-gold design system) →
`monograph_<LANG>.docx` → (LibreOffice headless) →
`monograph_<LANG>.pdf` — the identical pipeline as the parent
repository's reading room ([`publications/`](../../../publications/)).
The language rule: **RU and EN are separate volumes**, each complete and
citable on its own.
