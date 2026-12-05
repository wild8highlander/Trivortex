#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""The master formula v2 (module `master.py`) and the W8/W9 registers:
the H2 nesting, the B2 threshold family, the D2 bridge and the Theorem F
closed forms of the circulation domain."""

from __future__ import annotations

import math

import numpy as np

import polyvortex.ansatz as an
import polyvortex.classical as cl
import polyvortex.master as ms
import polyvortex.model as md

# ---------------------------------------------------------------------------
# H2 nesting
# ---------------------------------------------------------------------------


def test_master_reduces_to_h1_bit_exact() -> None:
    """rho = (1,), phases = (0,) must reproduce the H1 ansatz exactly —
    state, velocity and radius at probe times (the master formula v2
    nests the first generation, bit-for-bit)."""
    c_ch, t_period, n = 3.0, 2.0 * math.pi, 5
    for t in (0.0, 0.317, 1.041, 2.219):
        assert ms.master_radius(t, c_ch, t_period, 2, n) == an.ansatz_radius(
            t, c_ch, t_period, 2, n
        )
        assert ms.master_angle(t, c_ch, t_period, 2, n) == an.ansatz_angle(t, c_ch, t_period, 2, n)
        assert np.array_equal(
            ms.master_state(t, c_ch, t_period, n), an.ansatz_state(t, c_ch, t_period, n)
        )
        assert np.array_equal(
            ms.master_velocity(t, c_ch, t_period, n),
            an.ansatz_velocity(t, c_ch, t_period, n),
        )


def test_master_velocity_matches_finite_differences() -> None:
    """The analytic master velocity agrees with central finite differences
    of the master state (sanity of the multi-harmonic derivative)."""
    c_ch, t_period, n = 5.0, 2.0 * math.pi, 6
    rho = (1.0, 0.5, 0.25)
    t = 0.7
    dt = 1e-6
    fd = (
        ms.master_state(t + dt, c_ch, t_period, n, rho)
        - ms.master_state(t - dt, c_ch, t_period, n, rho)
    ) / (2.0 * dt)
    analytic = ms.master_velocity(t, c_ch, t_period, n, rho)
    scale = max(float(np.max(np.abs(analytic))), 1e-9)
    assert float(np.max(np.abs(fd - analytic))) / scale <= 1e-7


# ---------------------------------------------------------------------------
# Theorem B2 — the threshold family
# ---------------------------------------------------------------------------


def test_b2_h1_threshold_nesting() -> None:
    """The exact formula pi*ln(1 + E) with the H1 excursion E = 1
    reproduces the Theorem B threshold pi*ln(2) bit-for-bit."""
    assert math.pi * math.log1p(1.0) == an.C_CH_STAR
    assert ms.master_threshold((1.0,), n_grid=1 << 18) <= an.C_CH_STAR + 1e-12
    assert ms.master_threshold((1.0,), n_grid=1 << 18) >= an.C_CH_STAR - 1e-12


def test_b2_family_exact_excursions() -> None:
    """The dense-scan excursion converges to the exact algebraic values of
    the registered M <= 3 profiles, and the minimum radial factor flips
    sign exactly at the B2 threshold."""
    for rho in ms.REGISTERED_PROFILES:
        exact = ms.EXACT_EXCURSIONS[tuple(rho)]
        e_num = ms.excursion(rho, 1 << 20)
        assert abs(e_num - exact) <= 14.0 * (2.0 * math.pi / (1 << 20)) ** 2
        thr = math.pi * math.log1p(exact)
        below = ms.min_factor(thr - 1e-6, 2.0 * math.pi, rho, n_grid=1 << 16)
        above = ms.min_factor(thr + 1e-6, 2.0 * math.pi, rho, n_grid=1 << 16)
        assert below < 0.0 < above
    # the sufficient all-phase envelope dominates the exact boundary
    for rho in ms.REGISTERED_PROFILES:
        assert ms.sufficient_threshold(rho) >= math.pi * math.log1p(ms.EXACT_EXCURSIONS[tuple(rho)])


def test_b2_symmetric_h2_obstruction() -> None:
    """The symmetric multi-harmonic pulsation keeps the Lemma C pair
    cancellation: the induced radial velocity stays machine-zero for a
    two-harmonic profile (mirror symmetry is harmonic-independent)."""
    eps = 0.3
    omega = 1.0
    gamma_vec = np.ones(3)
    for t in np.linspace(0.0, 2.0 * math.pi / omega, 60, endpoint=False):
        f = eps * ms.symmetric_modulation(float(t), 5.0, 2.0 * math.pi, (1.0, 0.5))
        state = cl.ngon_initial(3, 1.0 + f, phase=omega * float(t))
        vel = md.vortex_rhs(state, gamma_vec).reshape(3, 2)
        for k in range(3):
            th = omega * float(t) + 2.0 * math.pi * k / 3
            e_r = np.array([math.cos(th), math.sin(th)])
            assert abs(float(vel[k] @ e_r)) <= 1e-13


def test_d2_bridge_two_methods_and_lemma_d_nesting() -> None:
    """Lemma D2: GL and the periodic trapezoid agree on the cycle-averaged
    factor of the two-harmonic profile; for rho = (1,) the factor equals
    the Lemma D identity (1-eps^2)^(-3/2)."""
    for eps in (0.2, 0.5, 0.8):
        gl = ms.averaged_frequency_factor_gl(eps, (1.0, 0.5), 160)
        tr = ms.averaged_frequency_factor_trap(eps, (1.0, 0.5), 8192)
        assert abs(gl - tr) / gl <= 1e-12
        gl1 = ms.averaged_frequency_factor_gl(eps, (1.0,), 160)
        exact1 = (1.0 - eps * eps) ** (-1.5)
        assert abs(gl1 - exact1) / exact1 <= 1e-12
    # the D2 compatibility period reduces to the D1 design rule at rho = (1,)
    t_h1 = ms.compatibility_period_h2(4, 5.0, 1.0, (1.0,))
    eps = an.ansatz_amplitude(5.0)
    t_d1 = (
        2.0
        * math.pi
        * math.exp(5.0 / math.pi)
        * 4.0
        * math.pi
        * 5.0
        * (1.0 - eps * eps) ** 1.5
        / (1.0 * 3.0)
    )
    assert abs(t_h1 - t_d1) / t_d1 <= 1e-12


def test_w8_obstruction_spectrum_shape() -> None:
    """The registered obstruction spectrum of the k-dependent two-harmonic
    master form: the radial mismatch rides modes 1 and 2 (the prescribed
    r_dot harmonics) and the DC channel is empty."""
    spec = ms.h2_radial_residual_spectrum(5.0, 2.0 * math.pi, 5, rho=(1.0, 0.5), n_grid=400)
    assert float(spec[0]) <= 0.01
    assert float(spec[1]) >= 0.9
    assert float(spec[2]) >= 0.9


# ---------------------------------------------------------------------------
# Theorem F — the circulation domain
# ---------------------------------------------------------------------------


def test_theorem_f_closed_forms_vs_rhs() -> None:
    """The closed-form induced velocities hold against the Kirchhoff RHS
    for arbitrary circulations (seeded scan, N = 2..8)."""
    rng = np.random.default_rng(7)
    for n in (2, 3, 4, 5, 6, 7, 8):
        for _ in range(3):
            gamma = rng.uniform(0.2, 2.0, size=n)
            vel = md.vortex_rhs(cl.ngon_initial(n, 1.0), gamma).reshape(n, 2)
            v_r_c, v_t_c = ms.polygon_induced_closed(n, gamma, 1.0)
            for k in range(n):
                th = 2.0 * math.pi * k / n
                e_r = np.array([math.cos(th), math.sin(th)])
                e_t = np.array([-math.sin(th), math.cos(th)])
                err_r = abs(float(vel[k] @ e_r) - v_r_c[k]) / max(abs(v_r_c[k]), 1e-3)
                err_t = abs(float(vel[k] @ e_t) - v_t_c[k]) / max(abs(v_t_c[k]), 1e-3)
                assert max(err_r, err_t) <= 1e-12


def test_theorem_f_equal_gamma_reduction() -> None:
    """Equal circulations: the radial closed form vanishes (cot
    antisymmetry — the closed-form face of Lemma C) and the tangential law
    reproduces the Kirchhoff rate omega_N."""
    for n in (2, 3, 4, 5, 6, 7, 8):
        gamma = np.full(n, 1.0)
        v_r_c, v_t_c = ms.polygon_induced_closed(n, gamma, 1.0)
        assert float(np.max(np.abs(v_r_c))) <= 1e-14
        assert abs(float(v_t_c[0]) - cl.ngon_omega(1.0, 1.0, n)) <= 1e-14


def test_theorem_f_triangle_arbitrary_gamma() -> None:
    """N = 3: the equilateral triangle is a relative equilibrium for
    ARBITRARY circulations — the raw Kirchhoff RHS equals
    Omega*(z_k - c)_perp with Omega = Gamma_tot/(6*pi*R^2) about the
    circulation center, to machine precision."""
    rng = np.random.default_rng(11)
    for _ in range(5):
        gamma = rng.uniform(0.2, 2.0, size=3)
        vel = md.vortex_rhs(cl.ngon_initial(3, 1.0), gamma).reshape(3, 2)
        omega = ms.triangle_rotation_rate(gamma, 1.0)
        cx, cy = ms.circulation_center(3, gamma, 1.0)
        for k in range(3):
            th = 2.0 * math.pi * k / 3
            zx, zy = math.cos(th) - cx, math.sin(th) - cy
            expected = omega * np.array([-zy, zx])
            err = float(np.linalg.norm(vel[k] - expected)) / max(
                float(np.linalg.norm(vel[k])), 1e-9
            )
            assert err <= 1e-12
        # and the pairwise rigidity residual is zero
        assert ms.rigidity_residual(3, gamma, 1.0) <= 1e-14


def test_theorem_f_pair_rigid_and_n4_nonrigid() -> None:
    """N = 2: the pair is rigid for any Gamma (residual zero). N >= 4:
    a circulation contrast breaks the rigidity, exactly linearly in the
    contrast (the residual ratio is 10 up to rounding)."""
    rng = np.random.default_rng(13)
    for _ in range(4):
        gamma = rng.uniform(0.2, 2.0, size=2)
        assert ms.rigidity_residual(2, gamma, 1.0) <= 1e-14
        assert ms.rigid_field_residual(2, gamma, 1.0) <= 1e-12
    for n in (4, 5, 8):
        u = np.linspace(1.0, -1.0, n)
        small = ms.rigidity_residual(n, 1.0 + 0.005 * u, 1.0)
        large = ms.rigidity_residual(n, 1.0 + 0.05 * u, 1.0)
        assert small > 0.0 and large > 0.0
        assert abs(large / small - 10.0) <= 1e-9
