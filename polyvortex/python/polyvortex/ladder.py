#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
============================================================================
POLYVORTEX — THE W-LADDER: NINE VERIFICATION/RESEARCH STAGES
============================================================================
The verification-and-research ladder of the mini-repository. Stages
W1–W3 generalize the parent ladder's V1–V3 registers from N = 3 to
arbitrary N; stages W4–W7 are the first research block; stages W8–W9
are the master-formula-v2 block:

    W1  Theorem 3.1 anchor at N = 3 (cross-ladder compatibility)
    W2  Rigid rotation of the regular N-gon, N = 2..8 (omega_N formula)
    W3  Conservation of H, P, Q, I along the N-gon orbit
    W4  Spectral (in)stability: the Havelock threshold N <= 7 / N >= 8
    W5  Admissibility of the closed form: eps < 1 <=> C_Ch > pi*ln(2)
    W6  The kinematic obstruction for the pulsating ansatz (Lemma C)
    W7  The averaged-frequency bridge + the compatibility table (D1)
    W8  The master form H2: nesting, the B2 threshold family, the D2
        bridge and the obstruction spectrum
    W9  The circulation domain (Theorem F): closed-form induced
        velocities, the arbitrary-Gamma triangle, the N >= 4 non-rigidity

Every stage returns the parent ladder's check-dictionary discipline:
{"check": ..., numeric registers..., "passed": bool, "params": {...}}.
The runner (runner.py) binds every number to a JSON protocol file.

License: LicenseRef-Proprietary-Wild8Highlander-1.0 (see LICENSE.md)
Year: 2026
============================================================================
"""

from __future__ import annotations

import math

import numpy as np

from . import ansatz as an
from . import classical as cl
from . import master as ms
from . import model as md

N_VALUES = (2, 3, 4, 5, 6, 7, 8)

TOLERANCES = {
    "angular_sep": 1e-12,  # W1: the 2*pi/N separation register
    "periodicity": 1e-12,  # W1: r(t + T_r) = r(t)
    "anchor": 1e-15,  # W1: pinned literals of the N = 3 reduction
    "shape_drift": 1e-10,  # W2: chord-table deviation after the run
    "omega_rel_err": 1e-6,  # W2: measured vs analytic omega (RK4 band)
    "invariant_drift": 1e-10,  # W3: relative drifts of H, P, Q, I
    "stability_tol": 1e-7,  # W4: max Re(lambda) classifier
    "identity": 1e-12,  # W5/W6/W7: algebraic identities on grids
    "closed_form": 1e-12,  # W9: closed forms vs the Kirchhoff RHS
    "machine_zero": 1e-13,  # W8/W9: symmetric cancellation registers
}

PRESETS = {
    "quick": {
        "rotations": 1,
        "steps_per_period": 600,
        "n_points": 120,
        "cch_grid": 40,
        "quad_nodes": 80,
        "excursion_grid": 1 << 14,
        "h2_grid": 120,
    },
    "default": {
        "rotations": 2,
        "steps_per_period": 2000,
        "n_points": 400,
        "cch_grid": 200,
        "quad_nodes": 160,
        "excursion_grid": 1 << 20,
        "h2_grid": 400,
    },
    "full": {
        "rotations": 5,
        "steps_per_period": 6000,
        "n_points": 1200,
        "cch_grid": 500,
        "quad_nodes": 240,
        "excursion_grid": 1 << 22,
        "h2_grid": 1200,
    },
}


# ---------------------------------------------------------------------------
# W1 — Theorem 3.1 anchor at N = 3
# ---------------------------------------------------------------------------


def check_w1_anchor(
    c_ch: float = 1.0, t_period: float = 2.0 * math.pi, n_points: int = 400
) -> dict:
    """W1 — the N = 3 reduction of the generalized closed form must
    reproduce the parent ladder's Theorem 3.1 registers exactly:
    (a) the 2*pi/3 angular separation at all probed times;
    (b) periodicity r(t + T_r) = r(t) with T_r = 2*pi/omega;
    (c) the pinned frequency literal omega = e^(1/pi) = 1.3748022274393588
        (the parent ladder's registered value at C_Ch = 1, T = 2*pi).
    The Section-6 gauge diagnostic drift is reported as a diagnostic.
    """
    n = 3
    omega = an.ansatz_frequency(c_ch, t_period)
    t_r = 2.0 * math.pi / omega
    t_max = 100.0 * t_period

    sep_err = 0.0
    for t in (0.0, 0.25 * t_max, 0.5 * t_max, t_max):
        angles = [an.ansatz_angle(t, c_ch, t_period, k, n) for k in range(n)]
        d = [(angles[(i + 1) % n] - angles[i]) % (2.0 * math.pi) for i in range(n)]
        sep_err = max(sep_err, max(abs(x - 2.0 * math.pi / n) for x in d))

    per_res = 0.0
    for k in range(n):
        for t in (0.0, 0.137 * t_max, 0.5 * t_max, 0.811 * t_max):
            per_res = max(
                per_res,
                abs(
                    an.ansatz_radius(t + t_r, c_ch, t_period, k, n)
                    - an.ansatz_radius(t, c_ch, t_period, k, n)
                ),
            )

    anchor_err = abs(omega - 1.3748022274393588)
    amp_err = abs(an.ansatz_amplitude(c_ch) - 1.0 / (math.exp(1.0 / math.pi) - 1.0))
    diag = an.diagnostic_drift(c_ch, t_period, n, n_points=n_points)

    return {
        "check": "W1 Theorem 3.1 anchor at N=3: separation + periodicity + literals",
        "angular_separation_error": sep_err,
        "periodicity_residual": per_res,
        "frequency_anchor_error": anchor_err,
        "amplitude_anchor_error": amp_err,
        "section6_drift_diagnostic": diag,
        "params": {"C_Ch": c_ch, "T": t_period, "n_points": n_points, "omega": omega},
        "passed": (
            sep_err <= TOLERANCES["angular_sep"]
            and per_res <= TOLERANCES["periodicity"]
            and anchor_err <= TOLERANCES["anchor"]
            and amp_err <= TOLERANCES["anchor"]
        ),
    }


# ---------------------------------------------------------------------------
# W2 — rigid rotation of the regular N-gon
# ---------------------------------------------------------------------------


def check_w2_ring_rotation(
    gamma: float = 1.0,
    big_r: float = 1.0,
    rotations: int = 2,
    steps_per_period: int = 2000,
) -> dict:
    """W2 — for every N the regular N-gon rotates rigidly with the
    Kirchhoff rate omega_N = Gamma*(N-1)/(4*pi*R^2); measured via the
    unwrapped angle of vortex 0 (RK4), shape held to the chord table."""
    per_n = []
    all_pass = True
    for n in N_VALUES:
        state0 = cl.ngon_initial(n, big_r)
        gamma_vec = np.full(n, gamma)
        omega = cl.ngon_omega(gamma, big_r, n)
        period = 2.0 * math.pi / omega
        dt = period / steps_per_period
        n_steps = int(rotations * steps_per_period)
        measured = cl.measured_rotation_rate(state0, gamma_vec, dt, n_steps, omega)
        omega_rel_err = abs(measured - omega) / omega
        state = md.integrate(state0, gamma_vec, dt, n_steps)
        shape = cl.shape_deviation(state, gamma_vec, big_r)
        ok = omega_rel_err <= TOLERANCES["omega_rel_err"] and shape <= TOLERANCES["shape_drift"]
        all_pass = all_pass and ok
        per_n.append(
            {
                "N": n,
                "omega_analytic": omega,
                "omega_measured": measured,
                "omega_relative_error": omega_rel_err,
                "shape_deviation": shape,
                "passed": ok,
            }
        )
    return {
        "check": "W2 regular N-gon rigid rotation: omega_N = G(N-1)/(4 pi R^2), N=2..8",
        "per_N": per_n,
        "params": {
            "Gamma": gamma,
            "R": big_r,
            "rotations": rotations,
            "steps_per_period": steps_per_period,
        },
        "passed": all_pass,
    }


# ---------------------------------------------------------------------------
# W3 — invariants along the N-gon orbit
# ---------------------------------------------------------------------------


def check_w3_invariants(
    gamma: float = 1.0,
    big_r: float = 1.0,
    rotations: int = 2,
    steps_per_period: int = 2000,
) -> dict:
    """W3 — H, P, Q, I conserved along every N-gon trajectory."""
    per_n = []
    all_pass = True
    for n in N_VALUES:
        state = cl.ngon_initial(n, big_r)
        gamma_vec = np.full(n, gamma)
        omega = cl.ngon_omega(gamma, big_r, n)
        dt = (2.0 * math.pi / omega) / steps_per_period
        inv0 = md.invariants(state, gamma_vec)
        state = md.integrate(state, gamma_vec, dt, int(rotations * steps_per_period))
        inv1 = md.invariants(state, gamma_vec)
        drifts = md.relative_drifts(inv0, inv1)
        worst = max(drifts.values())
        ok = worst <= TOLERANCES["invariant_drift"]
        all_pass = all_pass and ok
        per_n.append({"N": n, "relative_drifts": drifts, "worst_drift": worst, "passed": ok})
    return {
        "check": "W3 vortex integrals H, P, Q, I conserved along the N-gon, N=2..8",
        "per_N": per_n,
        "params": {
            "Gamma": gamma,
            "R": big_r,
            "rotations": rotations,
            "steps_per_period": steps_per_period,
        },
        "passed": all_pass,
    }


# ---------------------------------------------------------------------------
# W4 — the Havelock stability threshold
# ---------------------------------------------------------------------------


def check_w4_stability(gamma: float = 1.0, big_r: float = 1.0) -> dict:
    """W4 — spectral stability of the N-gon relative equilibrium from
    the co-rotating spectrum; the classical Havelock threshold (stable
    for N <= 7, unstable for N >= 8) must be reproduced."""
    per_n = []
    threshold_ok = True
    for n in N_VALUES:
        state = cl.ngon_initial(n, big_r)
        gamma_vec = np.full(n, gamma)
        omega = cl.ngon_omega(gamma, big_r, n)
        spec = md.corotating_spectrum(state, gamma_vec, omega)
        max_re = float(np.max(np.real(spec)))
        stable = max_re <= TOLERANCES["stability_tol"]
        expected = n <= 7
        threshold_ok = threshold_ok and (stable == expected)
        per_n.append(
            {
                "N": n,
                "max_Re_lambda": max_re,
                "numerically_stable": stable,
                "havelock_stable": expected,
                "spectrum_re_im": [
                    [float(z.real), float(z.imag)] for z in sorted(spec, key=lambda z: -z.real)
                ],
            }
        )
    return {
        "check": "W4 Havelock threshold: N-gon stable for N<=7, unstable for N>=8",
        "per_N": per_n,
        "params": {"Gamma": gamma, "R": big_r, "stability_tolerance": TOLERANCES["stability_tol"]},
        "passed": threshold_ok,
    }


# ---------------------------------------------------------------------------
# W5 — admissibility of the closed form (Theorem B)
# ---------------------------------------------------------------------------


def check_w5_admissibility(cch_grid: int = 200, c_ch_max: float = 10.0) -> dict:
    """W5 — eps < 1 <=> C_Ch > pi*ln(2) on a dense grid; at C_Ch* the
    amplitude equals exactly 1 (exp(C_Ch*/pi) = 2); for admissible
    C_Ch the sampled minimum radius equals sqrt(C_Ch)*(1 - eps)."""
    grid = np.linspace(0.5, c_ch_max, int(cch_grid))
    equiv_ok = True
    min_r_err = 0.0
    n_admissible = 0
    for c in grid:
        eps = an.ansatz_amplitude(float(c))
        if (float(c) > an.C_CH_STAR) != (eps < 1.0):
            equiv_ok = False
        if eps < 1.0:
            n_admissible += 1
            for k in (0, 1, 2):
                exact = math.sqrt(float(c)) * (1.0 - eps)
                sampled = an.min_radius(float(c), 2.0 * math.pi, k, 3, n_grid=4096)
                min_r_err = max(min_r_err, abs(sampled - exact))  # absolute
    threshold_err = abs(an.ansatz_amplitude(an.C_CH_STAR) - 1.0)
    return {
        "check": "W5 admissibility: eps < 1 iff C_Ch > pi*ln(2) = 2.177586090303602",
        "threshold_C_Ch_star": an.C_CH_STAR,
        "amplitude_at_threshold_error": threshold_err,
        "equivalence_violations": 0 if equiv_ok else 1,
        "grid_points": int(cch_grid),
        "admissible_points": n_admissible,
        "min_radius_max_abs_error": min_r_err,
        "params": {"C_Ch_max": c_ch_max, "min_radius_grid": 4096},
        "passed": (
            equiv_ok
            and threshold_err <= TOLERANCES["identity"]
            and min_r_err <= 1e-6  # uniform-grid sampling resolution bound
        ),
    }


# ---------------------------------------------------------------------------
# W6 — the kinematic obstruction (Lemma C)
# ---------------------------------------------------------------------------


def _pulse_state(t: float, n: int, big_r: float, eps: float, omega: float) -> np.ndarray:
    """Common (phase-free) pulsation: a regular N-gon with r(t) common."""
    r = big_r * (1.0 + eps * math.cos(omega * t))
    return cl.ngon_initial(n, r, phase=omega * t)


def _pulse_radial_speed(t: float, big_r: float, eps: float, omega: float) -> float:
    """dr/dt of the common pulsation."""
    return -big_r * eps * omega * math.sin(omega * t)


def check_w6_obstruction(
    eps_grid: tuple = (0.01, 0.05, 0.1, 0.3), n_grid: int = 200, gamma: float = 1.0
) -> dict:
    """W6 — Lemma C, numerically certified.

    (a) symmetric pulsation: the induced radial velocity of the regular
        N-gon vanishes identically (pair cancellation), so the pulsating
        ansatz violates the radial equation by exactly |dr/dt| — the
        mismatch ratio |v_r - dr/dt| / (R*eps*omega) must equal 1;
    (b) the H1 phase-shifted variant (radii lag the angles by 2*pi*k/N):
        the shape register itself fails (pairwise distances leave the
        chord table) and the induced radial velocity is nonzero — the
        obstruction is recorded, not assumed.
    """
    omega = 1.0
    big_r = 1.0
    t_period = 2.0 * math.pi / omega
    t_vals = np.linspace(0.0, t_period, n_grid, endpoint=False)

    sym = []
    for n_sym in (3, 5):
        for eps in eps_grid:
            worst_vr = 0.0
            worst_ident = 0.0
            for t in t_vals:
                state = _pulse_state(float(t), n_sym, big_r, eps, omega)
                gamma_vec = np.full(n_sym, gamma)
                vel = md.vortex_rhs(state, gamma_vec)
                for k in range(n_sym):
                    th = omega * float(t) + 2.0 * math.pi * k / n_sym
                    e_r = np.array([math.cos(th), math.sin(th)])
                    v_r = float(vel[2 * k : 2 * k + 2] @ e_r)
                    worst_vr = max(worst_vr, abs(v_r))
                    r_dot = _pulse_radial_speed(float(t), big_r, eps, omega)
                    # the radial mismatch must be exactly the prescribed
                    # dr/dt: ||v_r - dr/dt| - |dr/dt|| isolates v_r
                    worst_ident = max(worst_ident, abs(abs(v_r - r_dot) - abs(r_dot)))
            sym.append(
                {
                    "N": n_sym,
                    "eps": eps,
                    "max_abs_induced_radial_velocity": worst_vr,
                    "radial_identity_max_abs_error": worst_ident,
                    "passed": worst_vr <= TOLERANCES["identity"]
                    and worst_ident <= TOLERANCES["identity"],
                }
            )

    shift = []
    for eps in eps_grid:
        worst_shape = 0.0
        worst_vr = 0.0
        for t in t_vals:
            state = np.zeros(2 * 3)
            for k in range(3):
                th = omega * float(t) + 2.0 * math.pi * k / 3.0
                r = big_r * (1.0 + eps * math.cos(th))
                state[2 * k] = r * math.cos(th)
                state[2 * k + 1] = r * math.sin(th)
            gamma_vec = np.full(3, gamma)
            worst_shape = max(worst_shape, cl.shape_deviation(state, gamma_vec, big_r))
            vel = md.vortex_rhs(state, gamma_vec)
            xy = state.reshape(3, 2)
            for k in range(3):
                pos = xy[k]
                e_r = pos / np.linalg.norm(pos)
                worst_vr = max(worst_vr, abs(float(vel[2 * k : 2 * k + 2] @ e_r)))
        shift.append(
            {
                "eps": eps,
                "max_shape_register_deviation": worst_shape,
                "max_abs_induced_radial_velocity": worst_vr,
            }
        )

    return {
        "check": (
            "W6 kinematic obstruction: symmetric pulsation violates the radial "
            "equation by |dr/dt|; the phase-shifted H1 shape is not a polygon"
        ),
        "symmetric_pulsation": sym,
        "phase_shifted_H1": shift,
        "params": {
            "R": big_r,
            "omega": omega,
            "Gamma": gamma,
            "t_grid": n_grid,
            "note": "the tangential register demands omega = G(N-1)/(4 pi r^2(t)), "
            "incompatible with any pulsation; see monograph Lemma C",
        },
        "passed": all(s["passed"] for s in sym),
    }


# ---------------------------------------------------------------------------
# W7 — the averaged-frequency bridge (Lemma D) and the D1 table
# ---------------------------------------------------------------------------


def _gauss_legendre(f, n_nodes: int) -> float:
    """INT_0^2pi f(phi) dphi by Gauss-Legendre on the mapped interval."""
    nodes, weights = np.polynomial.legendre.leggauss(int(n_nodes))
    phi = math.pi * (nodes + 1.0)  # map [-1, 1] -> [0, 2*pi]
    vals = f(phi)
    return float(math.pi * np.sum(weights * vals))


def check_w7_bridge(
    quad_nodes: int = 160, gamma: float = 1.0, cch_list: tuple = (3.0, 5.0, 10.0, 20.0)
) -> dict:
    """W7 — the averaged-frequency bridge.

    (a) integral identity: (1/2pi) * INT_0^2pi dphi/(1+eps cos phi)^2
        = (1 - eps^2)^(-3/2), certified by Gauss-Legendre quadrature;
    (b) the cycle-averaged kinematic frequency of the symmetric
        pulsating N-gon, <omega_kin> = Gamma*(N-1)/(4 pi R^2) *
        (1-eps^2)^(-3/2), independent of the modulation rate;
    (c) the compatibility table D1: the period T_comp(N, C_Ch) at which
        the Theorem 3.1 frequency law omega = (2 pi/T) e^(C_Ch/pi)
        equals <omega_kin> (with R^2 = C_Ch):
            T_comp = 2 pi e^(C_Ch/pi) * 4 pi C_Ch (1-eps^2)^(3/2) / (Gamma (N-1)).
    """
    eps_grid = (0.1, 0.3, 0.5, 0.7, 0.9)
    identity_err = 0.0
    for eps in eps_grid:
        numeric = _gauss_legendre(lambda phi: 1.0 / (1.0 + eps * np.cos(phi)) ** 2, quad_nodes)
        numeric /= 2.0 * math.pi
        exact = (1.0 - eps * eps) ** (-1.5)
        identity_err = max(identity_err, abs(numeric - exact) / exact)

    bridge_err = 0.0
    per_n = []
    for n in N_VALUES:
        freq_rows = []
        for eps in (0.2, 0.5, 0.8):
            big_r = 1.0
            base = cl.ngon_omega(gamma, big_r, n)
            numeric = _gauss_legendre(lambda phi: base / (1.0 + eps * np.cos(phi)) ** 2, quad_nodes)
            numeric /= 2.0 * math.pi
            exact = base * (1.0 - eps * eps) ** (-1.5)
            bridge_err = max(bridge_err, abs(numeric - exact) / exact)
            freq_rows.append({"eps": eps, "numeric": numeric, "exact": exact})
        per_n.append({"N": n, "avg_kinematic_frequency": freq_rows})

    table = []
    self_err = 0.0
    for c_ch in cch_list:
        eps = an.ansatz_amplitude(c_ch)
        if eps >= 1.0:
            table.append({"C_Ch": c_ch, "eps": eps, "admissible": False})
            continue
        for n in (3, 4, 5, 6, 7, 8):
            t_comp = (
                2.0
                * math.pi
                * math.exp(c_ch / math.pi)
                * 4.0
                * math.pi
                * c_ch
                * (1.0 - eps * eps) ** 1.5
                / (gamma * (n - 1))
            )
            omega_ans = an.ansatz_frequency(c_ch, t_comp)
            omega_avg = cl.ngon_omega(gamma, math.sqrt(c_ch), n) * (1.0 - eps * eps) ** (-1.5)
            self_err = max(self_err, abs(omega_ans - omega_avg) / omega_ans)
            table.append(
                {
                    "C_Ch": c_ch,
                    "N": n,
                    "eps": eps,
                    "T_comp": t_comp,
                    "omega_at_T_comp": omega_ans,
                    "admissible": True,
                }
            )
    return {
        "check": (
            "W7 averaged-frequency bridge: <omega_kin> = omega_N (1-eps^2)^(-3/2); "
            "compatibility periods T_comp(N, C_Ch) for the D1 design rule"
        ),
        "integral_identity_max_relative_error": identity_err,
        "bridge_max_relative_error": bridge_err,
        "compatibility_selfcheck_max_relative_error": self_err,
        "per_N": per_n,
        "compatibility_table": table,
        "params": {
            "Gamma": gamma,
            "quad_nodes": quad_nodes,
            "registered_pair_note": "the parent default (C_Ch=1, T=2pi) lies below "
            "the admissibility threshold pi*ln(2); see monograph Section 7",
        },
        "passed": (
            identity_err <= 1e-8  # quadrature resolution at eps = 0.9 (quick nodes)
            and bridge_err <= 1e-12
            and self_err <= TOLERANCES["identity"]
        ),
    }


# ---------------------------------------------------------------------------
# W8 — the master formula v2 (Hypothesis H2, Theorem B2, Lemma D2)
# ---------------------------------------------------------------------------


def check_w8_master_form(
    excursion_grid: int = 1 << 20,
    n_grid: int = 400,
    quad_nodes: int = 160,
    c_ch: float = 3.0,
) -> dict:
    """W8 — the master formula of the second generation, certified.

    (a) H1 nesting: the master form with rho = (1,), phases = (0,) must
        reproduce the H1 ansatz state and velocity bit-for-bit at probe
        times (the reduction register of the master formula v2);
    (b) Theorem B2 family: for each registered harmonic profile the
        excursion E(rho) converges to its exact algebraic value (for the
        registered M <= 3 profiles), the threshold C_Ch* = pi*ln(1+E)
        flips the sign of the sampled minimum radial factor exactly at
        the boundary, and rho = (1,) reproduces pi*ln(2) (Theorem B);
    (c) Lemma D2: the cycle-averaged frequency factor of the symmetric
        master form agrees between Gauss-Legendre and the periodic
        trapezoid to machine precision, and for rho = (1,) it equals the
        Lemma D identity (1-eps^2)^(-3/2);
    (d) the symmetric multi-harmonic pulsation keeps the Lemma C pair
        cancellation (induced radial velocity machine-zero at every
        harmonic content);
    (e) the obstruction spectrum of the k-dependent master form is
        registered (the mode-by-mode distance from a Kirchhoff orbit).
    """
    # (a) H1 nesting — bit-for-bit
    n_nest = 5
    nesting_err = 0.0
    for t in (0.0, 0.317, 1.041, 2.219):
        nesting_err = max(
            nesting_err,
            float(
                np.max(
                    np.abs(
                        ms.master_state(t, c_ch, 2.0 * math.pi, n_nest)
                        - an.ansatz_state(t, c_ch, 2.0 * math.pi, n_nest)
                    )
                )
            ),
            float(
                np.max(
                    np.abs(
                        ms.master_velocity(t, c_ch, 2.0 * math.pi, n_nest)
                        - an.ansatz_velocity(t, c_ch, 2.0 * math.pi, n_nest)
                    )
                )
            ),
        )

    # (b) Theorem B2 family
    family = []
    excursion_err = 0.0
    threshold_flip_ok = True
    # worst-case sampling bound of the dense scan: (dx)^2 * max |f''| with
    # dx = 2*pi/n_grid and max |f''| = sum_m rho_m*m^2 = 14 over the
    # registered profiles (the same "grid-resolution bound" discipline as
    # the W5 min-radius register)
    grid_res_bound = 14.0 * (2.0 * math.pi / excursion_grid) ** 2
    h1_threshold_err = math.inf
    for rho in ms.REGISTERED_PROFILES:
        e_num = ms.excursion(rho, excursion_grid)
        thr = math.pi * math.log1p(e_num)
        exact = ms.EXACT_EXCURSIONS.get(tuple(rho))
        e_exact_err = abs(e_num - exact) if exact is not None else None
        if e_exact_err is not None:
            excursion_err = max(excursion_err, e_exact_err)
        if tuple(rho) == (1.0,):
            h1_threshold_err = abs(thr - an.C_CH_STAR)
        # the min-factor sign must flip exactly at the threshold
        min_below = ms.min_factor(
            thr - 1e-6, 2.0 * math.pi, rho, n_grid=max(1 << 16, excursion_grid // 4)
        )
        min_above = ms.min_factor(
            thr + 1e-6, 2.0 * math.pi, rho, n_grid=max(1 << 16, excursion_grid // 4)
        )
        flip_ok = min_below < 0.0 < min_above
        threshold_flip_ok = threshold_flip_ok and flip_ok
        family.append(
            {
                "rho": list(rho),
                "E_numeric": e_num,
                "E_exact": exact,
                "excursion_abs_error": e_exact_err,
                "threshold_C_Ch_star": thr,
                "sufficient_threshold": ms.sufficient_threshold(rho),
                "min_factor_below": min_below,
                "min_factor_above": min_above,
                "sign_flip": flip_ok,
            }
        )

    # (c) Lemma D2 — two quadrature methods + the Lemma D nesting
    d2_two_method_err = 0.0
    d2_lemma_d_err = 0.0
    rho_d2 = (1.0, 0.5)
    for eps in (0.2, 0.5, 0.8):
        gl = ms.averaged_frequency_factor_gl(eps, rho_d2, quad_nodes)
        tr = ms.averaged_frequency_factor_trap(eps, rho_d2, 8192)
        d2_two_method_err = max(d2_two_method_err, abs(gl - tr) / gl)
        gl1 = ms.averaged_frequency_factor_gl(eps, (1.0,), quad_nodes)
        exact1 = (1.0 - eps * eps) ** (-1.5)
        d2_lemma_d_err = max(d2_lemma_d_err, abs(gl1 - exact1) / exact1)

    # (d) the symmetric H2 pulsation keeps the Lemma C cancellation
    eps_probe = an.ansatz_amplitude(5.0)
    if eps_probe >= 1.0:
        eps_probe = 0.3
    omega_probe = 1.0
    t_cycle = 2.0 * math.pi / omega_probe
    t_vals = np.linspace(0.0, t_cycle, min(n_grid, 200), endpoint=False)
    sym_h2_worst = 0.0
    gamma_vec = np.ones(3)
    for t in t_vals:
        r = 1.0 + eps_probe * ms.symmetric_modulation(float(t), 5.0, 2.0 * math.pi, (1.0, 0.5))
        state = cl.ngon_initial(3, r, phase=omega_probe * float(t))
        vel = md.vortex_rhs(state, gamma_vec).reshape(3, 2)
        for k in range(3):
            th = omega_probe * float(t) + 2.0 * math.pi * k / 3
            e_r = np.array([math.cos(th), math.sin(th)])
            sym_h2_worst = max(sym_h2_worst, abs(float(vel[k] @ e_r)))

    # (e) the obstruction spectrum of the k-dependent master form
    spectrum = ms.h2_radial_residual_spectrum(
        5.0,
        2.0 * math.pi,
        5,
        rho=(1.0, 0.5),
        n_grid=n_grid,
    )
    spectrum_head = [float(x) for x in spectrum[:6]]

    passed = (
        nesting_err == 0.0
        and excursion_err <= grid_res_bound
        and threshold_flip_ok
        and h1_threshold_err <= grid_res_bound
        and d2_two_method_err <= 1e-12
        and d2_lemma_d_err <= 1e-12
        and sym_h2_worst <= TOLERANCES["machine_zero"]
    )
    return {
        "check": (
            "W8 master formula v2: H1 nesting, the B2 threshold family, "
            "the D2 bridge, the symmetric-H2 obstruction, the spectrum register"
        ),
        "h1_nesting_max_abs_error": nesting_err,
        "b2_family": family,
        "excursion_max_abs_error": excursion_err,
        "excursion_grid_resolution_bound": grid_res_bound,
        "h1_threshold_nesting_error": h1_threshold_err,
        "d2_two_method_max_relative_error": d2_two_method_err,
        "d2_lemma_d_max_relative_error": d2_lemma_d_err,
        "symmetric_h2_max_abs_induced_radial_velocity": sym_h2_worst,
        "obstruction_spectrum_head": spectrum_head,
        "params": {
            "excursion_grid": int(excursion_grid),
            "spectrum_grid": int(n_grid),
            "quad_nodes": int(quad_nodes),
            "C_Ch_nesting": c_ch,
            "spectrum_rho": [1.0, 0.5],
            "spectrum_N": 5,
            "spectrum_C_Ch": 5.0,
        },
        "passed": passed,
    }


# ---------------------------------------------------------------------------
# W9 — the circulation domain of the polygon fixture (Theorem F)
# ---------------------------------------------------------------------------


def check_w9_circulation_domain(n_trials: int = 3, seed: int = 7) -> dict:
    """W9 — Theorem F, numerically certified.

    (a) the closed-form induced velocities (tangential and radial) agree
        with the Kirchhoff RHS to machine precision for N = 2..8 over
        seeded random circulation vectors;
    (b) the equal-Gamma reduction: v_r == 0 (cot antisymmetry) and the
        tangential law reproduces omega_N = Gamma*(N-1)/(4*pi*R^2);
    (c) the N = 3 part: the equilateral triangle is a relative equilibrium
        for ARBITRARY Gamma — v_k = Omega*(z_k - c)_perp with
        Omega = Gamma_tot/(6*pi*R^2) about the circulation center;
    (d) the N = 2 part: the pair is rigid for any Gamma (rotating about
        the circulation center with Omega = Gamma_tot/(8*pi*R^2));
    (e) the N >= 4 part: non-constant Gamma breaks the rigidity — the
        pairwise residual is nonzero and exactly linear in the contrast.
    """
    rng = np.random.default_rng(seed)

    # (a) closed forms vs the Kirchhoff RHS
    worst_closed = 0.0
    rhs_rows = []
    for n in N_VALUES:
        for _trial in range(n_trials):
            gamma = rng.uniform(0.2, 2.0, size=n)
            state = cl.ngon_initial(n, 1.0)
            vel = md.vortex_rhs(state, gamma).reshape(n, 2)
            v_r_c, v_t_c = ms.polygon_induced_closed(n, gamma, 1.0)
            for k in range(n):
                th = 2.0 * math.pi * k / n
                e_r = np.array([math.cos(th), math.sin(th)])
                e_t = np.array([-math.sin(th), math.cos(th)])
                v_r = float(vel[k] @ e_r)
                v_t = float(vel[k] @ e_t)
                worst_closed = max(
                    worst_closed,
                    abs(v_r - v_r_c[k]) / max(abs(v_r_c[k]), 1e-3),
                    abs(v_t - v_t_c[k]) / max(abs(v_t_c[k]), 1e-3),
                )
        rhs_rows.append({"N": n, "trials": n_trials})

    # (b) the equal-Gamma reduction
    worst_equal = 0.0
    for n in N_VALUES:
        gamma = np.full(n, 1.0)
        v_r_c, v_t_c = ms.polygon_induced_closed(n, gamma, 1.0)
        worst_equal = max(worst_equal, float(np.max(np.abs(v_r_c))))
        omega_from_vt = float(v_t_c[0])  # v_t/R with R = 1
        worst_equal = max(worst_equal, abs(omega_from_vt - cl.ngon_omega(1.0, 1.0, n)))

    # (c) N = 3: arbitrary-Gamma relative equilibrium about the circulation center
    worst_triangle = 0.0
    triangle_rates = []
    for _trial in range(n_trials + 2):
        gamma = rng.uniform(0.2, 2.0, size=3)
        worst_triangle = max(worst_triangle, ms.rigid_field_residual(3, gamma, 1.0))
        triangle_rates.append(ms.triangle_rotation_rate(gamma, 1.0))

    # (d) N = 2: the pair is rigid for any Gamma
    worst_pair = 0.0
    for _trial in range(n_trials + 2):
        gamma = rng.uniform(0.2, 2.0, size=2)
        worst_pair = max(worst_pair, ms.rigid_field_residual(2, gamma, 1.0))
        worst_pair = max(worst_pair, ms.rigidity_residual(2, gamma, 1.0))

    # (e) N >= 4: non-rigidity, exactly linear in the circulation contrast
    nonrigid_rows = []
    worst_linearity = 0.0
    for n in (4, 5, 8):
        u = np.linspace(1.0, -1.0, n)  # deterministic contrast pattern
        res_small = ms.rigidity_residual(n, 1.0 + 0.005 * u, 1.0)
        res_large = ms.rigidity_residual(n, 1.0 + 0.05 * u, 1.0)
        ratio = res_large / res_small if res_small > 0.0 else float("inf")
        worst_linearity = max(worst_linearity, abs(ratio - 10.0))
        nonrigid_rows.append(
            {
                "N": n,
                "residual_at_contrast_0.005": res_small,
                "residual_at_contrast_0.05": res_large,
                "linearity_ratio": ratio,
            }
        )

    passed = (
        worst_closed <= TOLERANCES["closed_form"]
        and worst_equal <= TOLERANCES["machine_zero"]
        and worst_triangle <= TOLERANCES["closed_form"]
        and worst_pair <= TOLERANCES["machine_zero"]
        and all(row["residual_at_contrast_0.005"] > 0.0 for row in nonrigid_rows)
        and worst_linearity <= 1e-9
    )
    return {
        "check": (
            "W9 circulation domain (Theorem F): closed-form induced velocities, "
            "arbitrary-Gamma triangle rigidity, N>=4 non-rigidity, N=2 exception"
        ),
        "closed_form_vs_rhs_max_relative_error": worst_closed,
        "equal_gamma_reduction_max_abs_error": worst_equal,
        "triangle_arbitrary_gamma_max_relative_error": worst_triangle,
        "triangle_rotation_rates": triangle_rates,
        "pair_arbitrary_gamma_max_relative_error": worst_pair,
        "nonrigidity": nonrigid_rows,
        "nonrigidity_linearity_max_abs_error": worst_linearity,
        "params": {
            "R": 1.0,
            "seed": seed,
            "trials_per_N": n_trials,
            "contrast_pattern": "linspace(1, -1, N)",
        },
        "passed": passed,
    }


# ---------------------------------------------------------------------------
# Runner of the whole ladder
# ---------------------------------------------------------------------------


def run_ladder(preset: str = "default") -> list:
    """Run W1..W9 with the named preset; returns the check dicts."""
    cfg = PRESETS[preset]
    return [
        check_w1_anchor(n_points=cfg["n_points"]),
        check_w2_ring_rotation(
            rotations=cfg["rotations"], steps_per_period=cfg["steps_per_period"]
        ),
        check_w3_invariants(rotations=cfg["rotations"], steps_per_period=cfg["steps_per_period"]),
        check_w4_stability(),
        check_w5_admissibility(cch_grid=cfg["cch_grid"]),
        check_w6_obstruction(),
        check_w7_bridge(quad_nodes=cfg["quad_nodes"]),
        check_w8_master_form(
            excursion_grid=cfg["excursion_grid"],
            n_grid=cfg["h2_grid"],
            quad_nodes=cfg["quad_nodes"],
        ),
        check_w9_circulation_domain(),
    ]
