<!-- SPDX-FileCopyrightText: 2026 Isaev Iskhak Khamzatovich -->
<!-- SPDX-License-Identifier: LicenseRef-Proprietary-Wild8Highlander-1.0 -->

# Audit exception to IPL-RP-1.0 — verification materials

The repository is proprietary under **IPL-RP-1.0** (`LICENSE.md` at the
repository root); that license is unchanged and remains the governing
license for the Work as a whole. This short exception-note is an
**additional** permission granted by the Copyright Holder, solely for the
`verification/` tree, so that the formal claims in this repository can be
independently reproduced and audited. A closed license that forbids even
building the checked sources would exempt the proofs from the very
reproduction they are meant to survive; this exception removes that
objection without surrendering any other right.

## What is granted

To every person who obtains a copy of this repository, permission is
granted — irrevocably, for copies lawfully obtained while this exception
is published — to, **solely for the purposes of scientific verification,
reproduction, audit, peer review, and teaching of verification methods**:

1. copy and run the materials under `verification/` (including
   `verification/lean4/Trivortex.lean` and its gate scripts), with their
   pinned toolchains;
2. make local modifications strictly necessary to perform that audit
   (for example, adding `#print axioms` probes or regenerating the
   statement index);
3. publish the *results* of such an audit — build logs, axiom footprints,
   discrepancies found — with attribution to the Author and a link to
   this repository.

## What is not granted

Nothing in this exception grants rights beyond the audit purposes above:
no redistribution of the Work or of derivative works, no commercial use,
and no text-and-data-mining / AI/ML-training use, each of which remains
governed exclusively by IPL-RP-1.0 (Sections 5–7). Third-party components
(Mathlib, Lean, Coq, …) remain under their own licenses, unaffected.

## Practical recipe

```bash
git clone https://github.com/wild8highlander/Trivortex.git
cd Trivortex/verification/lean4
# install the pinned toolchain (lean-toolchain: Lean v4.6.0) via elan, then
lake exe cache get && lake build            # full Mathlib-backed build
bash tools/ci_gate.sh                       # imports → axioms → seal → lint → bridge
python3 ../notes/make_statement_index.py    # regenerate docs/STATEMENTS.md
```

See [`docs/AUDIT.md`](docs/AUDIT.md) for the auditor's map of what each
section and each port actually proves.
