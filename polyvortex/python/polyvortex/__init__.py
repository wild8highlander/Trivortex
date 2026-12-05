#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
POLYVORTEX — the N-vortex extension bench of the Trivortex repository.

A self-contained mini-repository: the Kirchhoff N-vortex dynamics layer
(model), the generalized closed form of Theorem 3.1 (ansatz), the master
formula of the second generation with the circulation domain (master),
the classical N-gon relative equilibria (classical), the nine-stage
W-ladder (ladder) with JSON protocols (runner) and the publication
figure factory (figures).

License: LicenseRef-Proprietary-Wild8Highlander-1.0 (see LICENSE.md)
Year: 2026
"""

from __future__ import annotations

__version__ = "1.2.0"
__all__ = ["model", "ansatz", "classical", "master", "ladder", "runner", "figures"]
