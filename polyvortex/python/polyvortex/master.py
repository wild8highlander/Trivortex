#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
============================================================================
POLYVORTEX — THE MASTER FORMULA v2 (Layer G, Hypothesis H2)
            + THE CIRCULATION DOMAIN OF THE POLYGON FIXTURE (Theorem F)
============================================================================
The second generation of the master closed form. Hypothesis H2 lifts the
H1 radial modulation to a full multi-harmonic Fourier profile while
keeping the uniform phase choreography:

    r_k(t)     = sqrt(C_Ch) * (1 + sum_{m=1..M} rho_m * eps
                                * cos(m*omega*t + phi_m + 2*pi*k*m/N)),
    theta_k(t) = omega*t + 2*pi*k/N,            k = 0..N-1,
    omega      = (2*pi/T) * exp(C_Ch/pi),
    eps        = 1/(exp(C_Ch/pi) - 1),

where rho = (rho_1..rho_M) is the harmonic profile (rho_1 = 1 nests the
Hypothesis H1 ansatz of `ansatz.py` exactly) and phi = (phi_1..phi_M) is
the phase convention (canonical: phi = 0).

Theorem B2 — the threshold family of the master form. For the canonical
vortex k = 0 and phases phi = 0 the minimum of the radial factor over one
modulation cycle is 1 - eps*E(rho), where

    E(rho) = -min_{x in [0, 2*pi]} sum_m rho_m * cos(m*x)

is the excursion of the profile. The master form degenerates (touches
r = 0) exactly at

    C_Ch* = pi * ln(1 + E(rho)),

which for rho = (1) reproduces Theorem B: C_Ch* = pi*ln(2). For M <= 3
the registered profiles have exact algebraic excursions:

    E(1)         = 1,
    E(1, 1)      = 9/8,
    E(1, 1/2)    = 3/4,
    E(1, 1, 1)   = (17 + 7*sqrt(7))/27.

The sufficient all-phase guarantee is C_Ch > pi*ln(1 + sum_m rho_m)
(positivity for every vortex and every phase convention).

Theorem F — the circulation domain of the polygon fixture (Layer K). For
ARBITRARY circulations {Gamma_k} at the vertices of a regular N-gon of
radius R the induced velocity of vortex k decomposes exactly as

    v_t,k = (Gamma_tot - Gamma_k)/(4*pi*R),
    v_r,k = (1/(4*pi*R)) * sum_{j != k} Gamma_j * cot(pi*(j-k)/N),

with consequences:
    (i)   equal Gamma: v_r == 0 (cot antisymmetry) and
          v_t = Gamma*(N-1)/(4*pi*R) — the Kirchhoff rate (Theorem A),
          so Lemma C's pair cancellation is the cot antisymmetry;
    (ii)  N = 3: the equilateral triangle is a relative equilibrium for
          ARBITRARY Gamma: v_k = Omega * (z_k - c)perp with
          Omega = Gamma_tot/(6*pi*R^2) about the circulation center c;
    (iii) N >= 4 with non-constant Gamma: rigidity fails — the pairwise
          residual (z_k - z_l) . (v_k - v_l) is nonzero and exactly
          linear in the circulation contrast;
    (iv)  N = 2: the pair is rigid for any Gamma, rotating with
          Omega = Gamma_tot/(8*pi*R^2) about the circulation center.

Every function here is deterministic; the ladder stages W8/W9 certify
the registers and the test suite pins the closed forms against the
Kirchhoff RHS of `model.py`.

License: LicenseRef-Proprietary-Wild8Highlander-1.0 (see LICENSE.md)
Year: 2026
============================================================================
"""

from __future__ import annotations

import math

import numpy as np

from .ansatz import ansatz_amplitude, ansatz_angle, ansatz_frequency

# ---------------------------------------------------------------------------
# The exact algebraic excursions of the registered profiles (Theorem B2)
# ---------------------------------------------------------------------------
# E(rho) = -min_x sum_m rho_m cos(m*x); for these four profiles the minimum
# is exact algebra (stationary points of the cosine polynomial):

EXACT_EXCURSIONS: dict[tuple, float] = {
    (1.0,): 1.0,
    (1.0, 1.0): 9.0 / 8.0,
    (1.0, 0.5): 3.0 / 4.0,
    (1.0, 1.0, 1.0): (17.0 + 7.0 * math.sqrt(7.0)) / 27.0,
}

REGISTERED_PROFILES: tuple[tuple, ...] = (
    (1.0,),
    (1.0, 1.0),
    (1.0, 0.5),
    (1.0, 1.0, 1.0),
)


# ---------------------------------------------------------------------------
# The master form H2 (Layer G, multi-harmonic)
# ---------------------------------------------------------------------------


def master_amplitudes(c_ch: float, rho) -> np.ndarray:
    """eps_m = rho_m * eps with eps = 1/(exp(C_Ch/pi) - 1) — the gauge law
    shared by every harmonic of the master form."""
    eps = ansatz_amplitude(c_ch)
    return np.asarray(rho, dtype=float) * eps


def master_radius(
    t: float,
    c_ch: float,
    t_period: float,
    k: int,
    n: int,
    rho=(1.0,),
    phases=None,
) -> float:
    """r_k(t) = sqrt(C_Ch)*(1 + sum_m rho_m*eps*cos(m*omega*t + phi_m + 2*pi*k*m/N)).

    rho = (1,) with phases = (0,) reproduces `ansatz.ansatz_radius`
    bit-for-bit (the H1 nesting register of stage W8).
    """
    omega = ansatz_frequency(c_ch, t_period)
    eps = ansatz_amplitude(c_ch)
    r0 = math.sqrt(c_ch) if c_ch > 0.0 else 0.0
    rho_t = tuple(rho)
    phi_t = tuple(phases) if phases is not None else (0.0,) * len(rho_t)
    factor = 1.0
    for m_i, rho_m in enumerate(rho_t):
        m = m_i + 1
        factor += rho_m * eps * math.cos(m * omega * t + phi_t[m_i] + 2.0 * math.pi * k * m / n)
    return r0 * factor


def master_angle(t: float, c_ch: float, t_period: float, k: int, n: int) -> float:
    """theta_k(t) = omega*t + 2*pi*k/N — the uniform phase choreography
    is unchanged by the harmonic upgrade (an alias of the H1 law)."""
    return ansatz_angle(t, c_ch, t_period, k, n)


def master_state(
    t: float,
    c_ch: float,
    t_period: float,
    n: int,
    rho=(1.0,),
    phases=None,
) -> np.ndarray:
    """Flat state [x0, y0, ..., y_{N-1}] of the master form at time t."""
    out = np.zeros(2 * n)
    for k in range(n):
        r = master_radius(t, c_ch, t_period, k, n, rho, phases)
        th = master_angle(t, c_ch, t_period, k, n)
        out[2 * k] = r * math.cos(th)
        out[2 * k + 1] = r * math.sin(th)
    return out


def master_velocity(
    t: float,
    c_ch: float,
    t_period: float,
    n: int,
    rho=(1.0,),
    phases=None,
) -> np.ndarray:
    """Analytic time derivative of `master_state`.

    d/dt z_k = exp(i*theta_k) * (r_dot_k + i*r_k*omega) with
    r_dot_k = -sqrt(C_Ch)*sum_m rho_m*eps*m*omega*sin(m*omega*t + phi_m
    + 2*pi*k*m/N).
    """
    omega = ansatz_frequency(c_ch, t_period)
    eps = ansatz_amplitude(c_ch)
    r0 = math.sqrt(c_ch) if c_ch > 0.0 else 0.0
    rho_t = tuple(rho)
    phi_t = tuple(phases) if phases is not None else (0.0,) * len(rho_t)
    out = np.zeros(2 * n)
    for k in range(n):
        th = master_angle(t, c_ch, t_period, k, n)
        factor = 1.0
        r_dot = 0.0
        for m_i, rho_m in enumerate(rho_t):
            m = m_i + 1
            psi = m * omega * t + phi_t[m_i] + 2.0 * math.pi * k * m / n
            factor += rho_m * eps * math.cos(psi)
            # r0 enters each term at the innermost product so that the
            # single-harmonic reduction reproduces `ansatz_velocity`
            # bit-for-bit (the same floating-point associativity)
            r_dot -= r0 * rho_m * eps * m * omega * math.sin(psi)
        r = r0 * factor
        out[2 * k] = r_dot * math.cos(th) - r * omega * math.sin(th)
        out[2 * k + 1] = r_dot * math.sin(th) + r * omega * math.cos(th)
    return out


def symmetric_modulation(t: float, c_ch: float, t_period: float, rho, phases=None) -> float:
    """The k-independent pulsation factor f(t) = eps*sum_m rho_m*cos(m*omega*t + phi_m).

    The symmetric pulsation r(t) = sqrt(C_Ch)*(1 + f(t)) is the H2 analogue
    of the Lemma C fixture: every vortex rides the same radius, so the
    mirror symmetry cancels the induced radial velocity identically and
    only the averaging bridge (Lemma D2) can meet the kinematics.
    """
    omega = ansatz_frequency(c_ch, t_period)
    eps = ansatz_amplitude(c_ch)
    rho_t = tuple(rho)
    phi_t = tuple(phases) if phases is not None else (0.0,) * len(rho_t)
    factor = 0.0
    for m_i, rho_m in enumerate(rho_t):
        m = m_i + 1
        factor += rho_m * eps * math.cos(m * omega * t + phi_t[m_i])
    return factor


def min_factor(
    c_ch: float,
    t_period: float,
    rho,
    phases=None,
    k: int = 0,
    n: int = 1,
    n_grid: int = 1 << 18,
) -> float:
    """Sampled minimum of the radial factor 1 + sum_m eps_m*cos(...) over
    one modulation cycle — the geometric degeneracy diagnostic."""
    omega = ansatz_frequency(c_ch, t_period)
    eps = ansatz_amplitude(c_ch)
    rho_t = tuple(rho)
    phi_t = tuple(phases) if phases is not None else (0.0,) * len(rho_t)
    t_r = 2.0 * math.pi / omega
    grid = np.linspace(0.0, t_r, int(n_grid), endpoint=False)
    m_arr = np.arange(1, len(rho_t) + 1)
    psi = np.outer(grid, m_arr) * omega + np.asarray(phi_t) + 2.0 * math.pi * k * m_arr / n
    vals = 1.0 + eps * (np.cos(psi) @ rho_t)
    return float(np.min(vals))


# ---------------------------------------------------------------------------
# Theorem B2 — the threshold family of the master form
# ---------------------------------------------------------------------------


def excursion(rho, n_grid: int = 1 << 20) -> float:
    """E(rho) = -min_{x in [0, 2*pi)} sum_m rho_m*cos(m*x) — the excursion
    of the harmonic profile, by dense periodic scan.

    E(rho) = 1 recovers the H1 excursion exactly (Theorem B nested), and
    the registered M <= 3 profiles carry exact algebraic values (see
    EXACT_EXCURSIONS) that the scan converges to.
    """
    rho_t = tuple(float(x) for x in rho)
    x = np.linspace(0.0, 2.0 * math.pi, int(n_grid), endpoint=False)
    m_arr = np.arange(1, len(rho_t) + 1)
    vals = np.cos(np.outer(x, m_arr)) @ np.asarray(rho_t)
    return float(-np.min(vals))


def master_threshold(rho, n_grid: int = 1 << 20) -> float:
    """C_Ch* = pi*ln(1 + E(rho)) — the exact degeneracy boundary of the
    canonical vortex k = 0 under the zero phase convention (Theorem B2).
    For rho = (1) this equals pi*ln(2) = C_CH_STAR bit-for-bit."""
    return math.pi * math.log1p(excursion(rho, n_grid))


def sufficient_threshold(rho) -> float:
    """C_Ch > pi*ln(1 + sum_m rho_m) guarantees strictly positive radii
    for EVERY vortex and EVERY phase convention (the all-phase envelope
    of Theorem B2)."""
    return math.pi * math.log1p(float(np.sum(np.asarray(rho, dtype=float))))


# ---------------------------------------------------------------------------
# Theorem F — the circulation domain of the polygon fixture (Layer K)
# ---------------------------------------------------------------------------


def induced_tangential_closed(n: int, gamma: np.ndarray, big_r: float) -> np.ndarray:
    """v_t,k = (Gamma_tot - Gamma_k)/(4*pi*R) — the exact tangential law
    at the vertices of a regular N-gon for ARBITRARY circulations."""
    gamma = np.asarray(gamma, dtype=float)
    return (float(np.sum(gamma)) - gamma) / (4.0 * math.pi * big_r)


def induced_radial_closed(n: int, gamma: np.ndarray, big_r: float) -> np.ndarray:
    """v_r,k = (1/(4*pi*R)) * sum_{j != k} Gamma_j * cot(pi*(j-k)/N) —
    the exact radial law. Equal Gamma kills it by cot antisymmetry
    (the Lemma C pair cancellation, in closed form)."""
    gamma = np.asarray(gamma, dtype=float)
    out = np.zeros(n)
    for k in range(n):
        s = 0.0
        for j in range(n):
            if j == k:
                continue
            s += gamma[j] / math.tan(math.pi * (j - k) / n)
        out[k] = s / (4.0 * math.pi * big_r)
    return out


def polygon_induced_closed(n: int, gamma: np.ndarray, big_r: float) -> tuple:
    """Both closed-form laws at once: (v_r array, v_t array)."""
    return induced_radial_closed(n, gamma, big_r), induced_tangential_closed(n, gamma, big_r)


def circulation_center(n: int, gamma: np.ndarray, big_r: float) -> tuple:
    """c = sum_k Gamma_k z_k / Gamma_tot — the center of circulation."""
    gamma = np.asarray(gamma, dtype=float)
    g_tot = float(np.sum(gamma))
    cx = sum(gamma[k] * big_r * math.cos(2.0 * math.pi * k / n) for k in range(n)) / g_tot
    cy = sum(gamma[k] * big_r * math.sin(2.0 * math.pi * k / n) for k in range(n)) / g_tot
    return cx, cy


def triangle_rotation_rate(gamma: np.ndarray, big_r: float) -> float:
    """Omega = Gamma_tot/(6*pi*R^2) — the equilateral-triangle relative
    equilibrium rate for ARBITRARY circulations (Theorem F, part ii)."""
    return float(np.sum(gamma)) / (6.0 * math.pi * big_r * big_r)


def pair_rotation_rate(gamma: np.ndarray, big_r: float) -> float:
    """Omega = Gamma_tot/(8*pi*R^2) — the two-vortex pair rotates rigidly
    about the circulation center for any Gamma (Theorem F, part iv)."""
    return float(np.sum(gamma)) / (8.0 * math.pi * big_r * big_r)


def rigid_field_residual(
    n: int, gamma: np.ndarray, big_r: float, omega_probe: float | None = None
) -> float:
    """Worst |v_k - omega*(z_k - c)_perp| / max(|v_k|) — how far the
    induced velocities are from a rigid rotation about the circulation
    center c. With omega_probe=None the probe rate is the registered one:
    the triangle rate for N = 3 and the pair rate for N = 2 (Theorem F,
    parts ii and iv); any other N uses the triangle rate as a probe, and
    the register is the shape of the mismatch, not the rate choice."""
    gamma = np.asarray(gamma, dtype=float)
    g_tot = float(np.sum(gamma))
    if omega_probe is None:
        if n == 2:
            omega_probe = g_tot / (8.0 * math.pi * big_r * big_r)
        else:
            omega_probe = g_tot / (6.0 * math.pi * big_r * big_r)
    v_r, v_t = polygon_induced_closed(n, gamma, big_r)
    cx, cy = circulation_center(n, gamma, big_r)
    worst = 0.0
    for k in range(n):
        th = 2.0 * math.pi * k / n
        e_r = np.array([math.cos(th), math.sin(th)])
        e_t = np.array([-math.sin(th), math.cos(th)])
        v = v_r[k] * e_r + v_t[k] * e_t
        zx, zy = big_r * math.cos(th) - cx, big_r * math.sin(th) - cy
        expected = omega_probe * np.array([-zy, zx])
        scale = max(float(np.linalg.norm(v)), 1e-12)
        worst = max(worst, float(np.linalg.norm(v - expected)) / scale)
    return worst


def rigidity_residual(n: int, gamma: np.ndarray, big_r: float) -> float:
    """max_{k<l} |(z_k - z_l) . (v_k - v_l)| with the closed-form induced
    velocities — the pairwise rigidity residual. A relative equilibrium
    requires exactly zero; equal Gamma gives zero for every N, and the
    residual is exactly linear in the circulation contrast."""
    gamma = np.asarray(gamma, dtype=float)
    v_r, v_t = polygon_induced_closed(n, gamma, big_r)
    xy = np.zeros((n, 2))
    e_r = np.zeros((n, 2))
    e_t = np.zeros((n, 2))
    for k in range(n):
        th = 2.0 * math.pi * k / n
        xy[k] = (big_r * math.cos(th), big_r * math.sin(th))
        e_r[k] = (math.cos(th), math.sin(th))
        e_t[k] = (-math.sin(th), math.cos(th))
    vel = v_r[:, None] * e_r + v_t[:, None] * e_t
    worst = 0.0
    for k in range(n):
        for l in range(k + 1, n):
            d = xy[k] - xy[l]
            worst = max(worst, abs(float(d @ (vel[k] - vel[l]))))
    return worst


# ---------------------------------------------------------------------------
# Lemma D2 — the averaged-frequency bridge of the symmetric master form
# ---------------------------------------------------------------------------


def _gl_over_period(f, n_nodes: int) -> float:
    """INT_0^{2*pi} f(phi) dphi by Gauss-Legendre on the mapped interval."""
    nodes, weights = np.polynomial.legendre.leggauss(int(n_nodes))
    phi = math.pi * (nodes + 1.0)  # map [-1, 1] -> [0, 2*pi]
    return float(math.pi * np.sum(weights * f(phi)))


def averaged_frequency_factor_gl(eps: float, rho, quad_nodes: int = 160) -> float:
    """(1/2*pi) * INT_0^{2*pi} dphi / (1 + eps*sum_m rho_m*cos(m*phi))^2
    — the cycle-averaged inverse-square-radius factor of the symmetric
    master form, by Gauss-Legendre quadrature (Lemma D2)."""
    rho_t = tuple(float(x) for x in rho)
    m_arr = np.arange(1, len(rho_t) + 1)

    def f(phi):
        return 1.0 / (1.0 + eps * (np.cos(np.outer(phi, m_arr)) @ rho_t)) ** 2

    return _gl_over_period(f, quad_nodes) / (2.0 * math.pi)


def averaged_frequency_factor_trap(eps: float, rho, n_grid: int = 8192) -> float:
    """The same factor by the periodic trapezoidal rule — the independent
    second method of the W8 register (exponentially convergent on
    periodic integrands, so agreement with GL certifies both)."""
    rho_t = tuple(float(x) for x in rho)
    m_arr = np.arange(1, len(rho_t) + 1)
    phi = np.linspace(0.0, 2.0 * math.pi, int(n_grid), endpoint=False)
    vals = 1.0 / (1.0 + eps * (np.cos(np.outer(phi, m_arr)) @ rho_t)) ** 2
    return float(np.mean(vals))


def compatibility_period_h2(n: int, c_ch: float, gamma: float, rho, quad_nodes: int = 160) -> float:
    """T_comp^H2(N, C_Ch, rho) — the D2 design rule: the period at which
    the gauge frequency law omega = (2*pi/T)*exp(C_Ch/pi) meets the
    cycle-averaged kinematic frequency of the symmetric master form,
        <omega_kin> = Gamma*(N-1)/(4*pi*C_Ch) * <(1 + f)^{-2}>.
    For rho = (1) this reduces to the W7 D1 period."""
    eps = ansatz_amplitude(c_ch)
    factor = averaged_frequency_factor_gl(eps, rho, quad_nodes)
    omega_kin = gamma * (n - 1) / (4.0 * math.pi * c_ch) * factor
    return 2.0 * math.pi * math.exp(c_ch / math.pi) / omega_kin


# ---------------------------------------------------------------------------
# The H2 obstruction spectrum (the W8 register)
# ---------------------------------------------------------------------------


def h2_radial_residual_spectrum(
    c_ch: float,
    t_period: float,
    n: int,
    rho=(1.0,),
    phases=None,
    n_grid: int = 400,
) -> np.ndarray:
    """The Fourier spectrum of the radial mismatch of the k-dependent
    master form along vortex k = 0 over one modulation cycle:

        residual(t) = v_r,0(t) - r_dot_0(t),

    where v_r is the induced radial velocity of the Kirchhoff RHS at the
    master-form configuration and r_dot is the prescribed radial speed.
    Returns the |FFT| magnitudes (first n_grid//2 modes), normalized to
    the strongest mode. For the symmetric pulsation the induced part is
    identically zero (Lemma C at every harmonic) and the residual is
    -r_dot itself; the k-dependent form mixes both channels, and the
    spectrum records exactly how far the master form sits from a
    Kirchhoff orbit, mode by mode.
    """
    from .model import vortex_rhs

    omega = ansatz_frequency(c_ch, t_period)
    t_cycle = 2.0 * math.pi / omega
    grid = np.linspace(0.0, t_cycle, int(n_grid), endpoint=False)
    gamma = np.ones(n)
    residual = np.zeros(int(n_grid))
    for i, t in enumerate(grid):
        state = master_state(float(t), c_ch, t_period, n, rho, phases)
        vel = vortex_rhs(state, gamma).reshape(n, 2)
        th = master_angle(float(t), c_ch, t_period, 0, n)
        e_r = np.array([math.cos(th), math.sin(th)])
        v_r = float(vel[0] @ e_r)
        r_dot = float(master_velocity(float(t), c_ch, t_period, n, rho, phases)[0:2] @ e_r)
        residual[i] = v_r - r_dot
    spec = np.abs(np.fft.rfft(residual))
    top = float(np.max(spec)) if float(np.max(spec)) > 0.0 else 1.0
    return spec / top
