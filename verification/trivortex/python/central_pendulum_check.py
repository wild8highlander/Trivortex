#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Central-pendulum numerical companion for the Trivortex 3+1 extension (Section 12).

Verifies, in IEEE double precision, every identity that the new Lean section
`Section 12 — the central pendulum` formalizes:

  A. the exact 3+1 relative equilibrium (triangle + central vortex Gamma0 at
     the origin, omega4 = 3(g+Gamma0)/(2*pi*a^2)): H4, P4, Q4, I4 conserved
     to machine zero along the Kirchhoff 4-vortex flow;
  B. the "central pendulum" regime: a displaced central vortex swings through
     the origin while H4 stays constant (exchange of angular impulse);
  C. the Theorem 3.1 breathing gap: P1 - P0 = 27*eps^3/2 and the central
     companion identity Q0 - Q1 = eps^3/2, H(0) vs H(pi/omega) for the
     3-vortex system, cubic scaling of the gap;
  D. the velocity residual of the breathing ansatz at t = 0 with the
     Kirchhoff-matched period (omega = g/(2*pi*C)):
     residual_x = 0, residual_y = (g/(2*pi*sqrt(C)))*eps*(eps^2+3*eps+4)/(eps^2+2*eps+4)
     <= (g/(pi*sqrt(C)))*eps;
  E. the pinned-central obstruction: with the central vortex pinned at the
     origin, the breathing triangle forces d/dt x0 = (g/(2*pi))*sum_k sin(theta_k)/r_k
     = -(g/(2*pi*sqrt(C)))*(3*eps^2/4)/(1-3*eps^2/4) != 0 at t* = pi/(2*omega),
     so no 4-vortex solution with a pinned center realizes the breathing form;
  F. the symmetric-manifold freezing: inside the symmetric class (equilateral
     triangle + central vortex at the centroid) the radius cannot breathe;
     pulsations exist only outside the symmetric class.
"""

import numpy as np
from scipy.integrate import solve_ivp

TWO_PI = 2.0 * np.pi
failures = []


def check(name, value, tol, target=None):
    status = "OK " if abs(value) <= tol else "FAIL"
    line = f"[{status}] {name}: {value:.3e} (tol {tol:.1e})"
    if target is not None:
        line += f"  target {target:.6e}"
    print(line)
    if status == "FAIL":
        failures.append(name)


def check_pos(name, value, floor):
    """Assert value > floor (strict positivity checks)."""
    status = "OK " if value > floor else "FAIL"
    print(f"[{status}] {name}: {value:.3e} > {floor:.1e}")
    if status == "FAIL":
        failures.append(name)


def check_nonzero(name, value, floor):
    """Assert |value| >= floor (non-vanishing checks)."""
    status = "OK " if abs(value) >= floor else "FAIL"
    print(f"[{status}] {name}: |{value:.3e}| >= {floor:.1e}")
    if status == "FAIL":
        failures.append(name)


# ----------------------------------------------------------------------
# 4-vortex Kirchhoff system: state = (x0,y0,x1,y1,x2,y2,x3,y3)
# Gamma[0] is the CENTRAL vortex circulation Gamma0; Gamma[1..3] the triangle.
# v_i = (1/2pi) sum_{j != i} Gamma_j * J(z_i - z_j)/r_ij^2,  J(a,b) = (-b, a)
# (identical to the repository convention kx1/ky1 of Trivortex.lean).
# ----------------------------------------------------------------------
def rhs4(t, u, Gam):
    z = u.reshape(4, 2)
    g = Gam
    v = np.zeros((4, 2))
    for i in range(4):
        acc = np.zeros(2)
        for j in range(4):
            if j == i:
                continue
            d = z[i] - z[j]
            r2 = d @ d
            acc += g[j] * np.array([-d[1], d[0]]) / r2
        v[i] = acc / TWO_PI
    return v.reshape(8)


def integrals4(u, Gam):
    z = u.reshape(4, 2)
    g = Gam
    H = 0.0
    for i in range(4):
        for j in range(i + 1, 4):
            d = z[i] - z[j]
            H -= g[i] * g[j] * np.log(np.hypot(d[0], d[1])) / TWO_PI
    P = float(np.sum(g * z[:, 0]))
    Q = float(np.sum(g * z[:, 1]))
    I = float(np.sum(g * (z[:, 0] ** 2 + z[:, 1] ** 2)))
    return H, P, Q, I


def triangle_part_I(u, Gam):
    z = u.reshape(4, 2)
    g = Gam
    return float(np.sum(g[1:] * (z[1:, 0] ** 2 + z[1:, 1] ** 2)))


# ======================================================================
print("=" * 72)
print("A. exact 3+1 relative equilibrium (centralPendulumSol): rigid rotation")
print("=" * 72)
g, g0, a = 1.0, 0.6, np.sqrt(3.0)          # triangle side a, central Gamma0
R = a / np.sqrt(3.0)                        # circumradius
omega4 = (3.0 * (g + g0)) / (TWO_PI * a**2) # centralOmega g0 g a
Gam = np.array([g0, g, g, g])
phi = np.array([0.0, TWO_PI / 3, 4 * np.pi / 3])
z_tri = R * np.stack([np.cos(phi), np.sin(phi)], axis=1)
u0 = np.concatenate([np.zeros(2), z_tri.reshape(6)])
H0, P0, Q0, I0 = integrals4(u0, Gam)
print(f"omega4 (exact)  = {omega4:.12f}   (lagrangeOmega (g+g0) a = {3*(g+g0)/(TWO_PI*a**2):.12f})")
sol = solve_ivp(rhs4, (0.0, 3.0 * TWO_PI / omega4), u0, args=(Gam,),
                rtol=1e-13, atol=1e-14, dense_output=True, max_step=0.05)
# measured angular velocity of vortex 1 (angle swept over the integration)
zf = sol.y.reshape(4, 2, -1)
ang = np.unwrap(np.arctan2(zf[1, 1], zf[1, 0]))
omega_meas = (ang[-1] - ang[0]) / (sol.t[-1] - sol.t[0])
check("measured omega - omega4", omega_meas - omega4, 1e-10)
Hf, Pf, Qf, If = integrals4(sol.y[:, -1], Gam)
check("H4 drift  (Delta H_4)", Hf - H0, 1e-12)
check("P4 drift", Pf - P0, 1e-12)
check("Q4 drift", Qf - Q0, 1e-12)
check("I4 drift", If - I0, 1e-12)
print(f"H4 anchor  = {H0:.12f}  exact formula -(1/2pi)[3g^2 ln a + 3 g g0 ln R] = "
      f"{-(3*g*g*np.log(a) + 3*g*g0*np.log(R))/TWO_PI:.12f}")
check("H4 anchor vs formula", H0 - (-(3 * g * g * np.log(a) + 3 * g * g0 * np.log(R)) / TWO_PI), 1e-12)
print(f"I4 anchor  = {I0:.12f}  exact g*a^2 = {g * a**2:.12f}")
check("I4 anchor vs g*a^2", I0 - g * a**2, 1e-12)
check("central vortex stayed at origin", np.hypot(*zf[0, :, -1]), 1e-9)

# ======================================================================
print()
print("=" * 72)
print("B. the central pendulum: displaced central vortex swings through origin")
print("=" * 72)
delta = 0.15 * R
u0b = u0.copy()
u0b[0] = delta                              # central vortex displaced along x
H0b, P0b, Q0b, I0b = integrals4(u0b, Gam)
Tswing = 4.0 * TWO_PI / omega4              # a few triangle rotations
solb = solve_ivp(rhs4, (0.0, Tswing), u0b, args=(Gam,), rtol=1e-13, atol=1e-14,
                 dense_output=True, max_step=0.02)
zb = solb.y.reshape(4, 2, -1)
r0 = np.hypot(zb[0, 0], zb[0, 1])
Hb, Pb, Qb, Ib = integrals4(solb.y[:, -1], Gam)
check("H4 drift along the swing", Hb - H0b, 1e-12)
check("P4 drift along the swing", Pb - P0b, 1e-12)
check("Q4 drift along the swing", Qb - Q0b, 1e-12)
check("I4 drift along the swing", Ib - I0b, 1e-12)
# the swing: |z0| oscillates (crosses near zero = pendulum through the origin)
n_cross = int(np.sum(np.diff(np.sign(zb[0, 0])) != 0))
osc_amp = (r0.max() - r0.min()) / max(r0.max(), 1e-30)
It = np.array([triangle_part_I(u, Gam) for u in solb.y.T])
I0c = float(Gam[0] * delta**2)
print(f"central |z0(t)|: min {r0.min():.4e}, max {r0.max():.4f}  "
      f"(starts {delta:.4f}); sign crossings of x0(t): {n_cross}")
print(f"triangle angular impulse oscillates between {It.min():.6f} and {It.max():.6f} "
      f"(mean {It.mean():.6f}; constant value would be {I0b - I0c:.6f})")
check_pos("pendulum swing: x0(t) crosses the origin repeatedly", float(n_cross), 2.0)
check_pos("pendulum swing is nonlinear (|z0| exceeds 2*delta)", r0.max(), 2 * delta)
check_pos("impulse exchange with the triangle (antiphase, not frozen)",
          It.max() - It.min(), 0.5)
central_impulse = Gam[0] * r0**2
print(f"antiphase check: corr(triangle I, Gamma0*|z0|^2) = "
      f"{np.corrcoef(It, central_impulse)[0,1]:+.4f} (negative = exchange)")

# ======================================================================
print()
print("=" * 72)
print("C. the Theorem 3.1 breathing gap: 27 eps^3 / 2, and cubic scaling")
print("=" * 72)
def closed_form(C, T, t, k):
    """r_k(t), theta_k(t) of the closed form of Theorem 3.1."""
    omega = (TWO_PI / T) * np.exp(C / np.pi)
    eps = 1.0 / (np.exp(C / np.pi) - 1.0)
    r = np.sqrt(C) * (1.0 + eps * np.cos(omega * t + TWO_PI * k / 3))
    th = omega * t + TWO_PI * k / 3
    return r, th, eps, omega

def breath_H3(C, T, g, t):
    H = 0.0
    pos = []
    for k in range(3):
        r, th, _, _ = closed_form(C, T, t, k)
        pos.append((r * np.cos(th), r * np.sin(th)))
    for i in range(3):
        for j in range(i + 1, 3):
            d = np.hypot(pos[i][0] - pos[j][0], pos[i][1] - pos[j][1])
            H -= g * g * np.log(d) / TWO_PI
    return H

for C in [3.0, 5.0, 8.0, 30.0]:                 # regime C > pi*ln 2 => eps < 1
    g = 1.0
    Tstar = 4 * np.pi**2 * np.exp(C / np.pi) * C / g   # Kirchhoff-matched period
    r0, th0, eps, om = closed_form(C, Tstar, 0.0, 0)
    half = np.pi / om
    # product identities at t=0 and t=pi/omega
    rvals0 = [closed_form(C, Tstar, 0.0, k)[0] for k in range(3)]
    rvals1 = [closed_form(C, Tstar, half, k)[0] for k in range(3)]
    P0 = ((rvals0[0]**2 + rvals0[1]**2 + rvals0[0]*rvals0[1])
          * (rvals0[0]**2 + rvals0[2]**2 + rvals0[0]*rvals0[2])
          * (rvals0[1]**2 + rvals0[2]**2 + rvals0[1]*rvals0[2]))
    P1 = ((rvals1[0]**2 + rvals1[1]**2 + rvals1[0]*rvals1[1])
          * (rvals1[0]**2 + rvals1[2]**2 + rvals1[0]*rvals1[2])
          * (rvals1[1]**2 + rvals1[2]**2 + rvals1[1]*rvals1[2]))
    # the Lean identity is stated on the DIMENSIONLESS factors with (3/4):
    # A0 = (3/4)(eps^2+2eps+4), B0 = (3/4)(2-eps)^2; each d^2_ij = C*A0, hence
    # A0^2*B0 = P0/C^3 and the identity A1^2*B1 - A0^2*B0 = 27 eps^3 / 2 reads
    P0lean, P1lean = P0 / C**3, P1 / C**3
    Q0 = (1 + eps) * (1 - eps/2)**2
    Q1 = (1 - eps) * (1 + eps/2)**2
    check(f"C={C:5.1f}: P1lean - P0lean - 27/2*eps^3", P1lean - P0lean - 27/2*eps**3, 1e-9)
    check(f"C={C:5.1f}: Q0 - Q1 - eps^3/2", Q0 - Q1 - eps**3/2, 1e-9)
    H0c, H1c = breath_H3(C, Tstar, g, 0.0), breath_H3(C, Tstar, g, half)
    check_pos(f"C={C:5.1f}: H(0) - H(pi/w) > 0 (breathing loses Hamiltonian)",
              H0c - H1c, 0.0)
    print(f"        eps = {eps:.3e},  H(0)-H(pi/w) = {H0c-H1c:.3e}  ~ eps^3 "
          f"(gap/eps^3 = {(H0c-H1c)/eps**3:.3f})")

# ======================================================================
print()
print("=" * 72)
print("D. velocity residual of the breathing ansatz at t = 0 (matched period)")
print("=" * 72)
def kirchhoff3_field(pos, g):
    """3-vortex Kirchhoff field (equal circulations g), repository convention."""
    v = []
    for i in range(3):
        ax = ay = 0.0
        for j in range(3):
            if j == i:
                continue
            dx, dy = pos[i][0] - pos[j][0], pos[i][1] - pos[j][1]
            r2 = dx*dx + dy*dy
            ax += -g * dy / r2
            ay +=  g * dx / r2
        v.append(np.array([ax, ay]) / TWO_PI)
    return v

for C in [3.0, 5.0, 8.0]:
    g = 1.0
    Tstar = 4 * np.pi**2 * np.exp(C / np.pi) * C / g
    _, _, eps, om = closed_form(C, Tstar, 0.0, 0)
    assert abs(om - g / (2 * np.pi * C)) < 1e-12 * max(1.0, om), "matching failed"
    pos = []
    for k in range(3):
        r, th, _, _ = closed_form(C, Tstar, 0.0, k)
        pos.append((r * np.cos(th), r * np.sin(th)))
    F = kirchhoff3_field(pos, g)
    # ansatz velocity at t=0:  d/dt r_k e^{i theta_k} = (rdot + i r omega) e^{i theta}
    res = []
    for k in range(3):
        r, th, _, _ = closed_form(C, Tstar, 0.0, k)
        rdot = -np.sqrt(C) * eps * om * np.sin(th)
        vel = np.array([rdot*np.cos(th) - r*om*np.sin(th),
                        rdot*np.sin(th) + r*om*np.cos(th)])
        res.append(vel - F[k])
    res0 = res[0]
    formula = (g / (2*np.pi*np.sqrt(C))) * eps * (eps**2 + 3*eps + 4) / (eps**2 + 2*eps + 4)
    check(f"C={C:5.1f}: residual_x(v0) = 0", res0[0], 1e-12)
    check(f"C={C:5.1f}: residual_y(v0) - formula", res0[1] - formula, 1e-9)
    bound = (g / (np.pi * np.sqrt(C))) * eps
    check_pos(f"C={C:5.1f}: |res(v0)| <= (g/(pi*sqrt C))*eps (slack)", bound - np.linalg.norm(res0), 0.0)
    worst = max(np.linalg.norm(res[k]) / ((g/(np.pi*np.sqrt(C)))*eps) for k in range(3))
    print(f"        max over vortices of |res|/((g/(pi*sqrt C))*eps) = {worst:.3f}")

# ======================================================================
print()
print("=" * 72)
print("E. pinned-central obstruction: the center will NOT stay put")
print("=" * 72)
for C in [3.0, 8.0]:
    g = 1.0
    Tstar = 4 * np.pi**2 * np.exp(C / np.pi) * C / g
    _, _, eps, om = closed_form(C, Tstar, 0.0, 0)
    tstar = np.pi / (2 * om)
    s = 0.0   # sum_k sin(theta_k)/r_k
    for k in range(3):
        r, th, _, _ = closed_form(C, Tstar, tstar, k)
        s += np.sin(th) / r
    formula = -(3 * eps**2 / 4) / (np.sqrt(C) * (1 - 3 * eps**2 / 4))
    check(f"C={C:5.1f}: sum sin/r - formula", s - formula, 1e-9)
    k4x0 = g * s / TWO_PI
    check_nonzero(f"C={C:5.1f}: k4x0 at t* (would-be d/dt x0)", k4x0, 1e-6)
    print(f"        k4x0(t*) = {k4x0:.6e}  => pinned central vortex is inconsistent")

# ======================================================================
print()
print("=" * 72)
print("F. symmetric manifold is frozen; pulsations live outside it")
print("=" * 72)
g, g0, a = 1.0, 0.6, np.sqrt(3.0)
Gam = np.array([g0, g, g, g])
R = a / np.sqrt(3.0)
omega4 = (3.0 * (g + g0)) / (TWO_PI * a**2)
u_sym = np.concatenate([np.zeros(2), (R * np.stack([np.cos(phi), np.sin(phi)], 1)).reshape(6)])
# exact symmetric start: radius of vortex 1 must stay R
solf = solve_ivp(rhs4, (0.0, 2.0 * TWO_PI / omega4), u_sym, args=(Gam,),
                 rtol=1e-13, atol=1e-14, max_step=0.05)
zf = solf.y.reshape(4, 2, -1)
rad = np.hypot(zf[1, 0], zf[1, 1])
check("symmetric start: circumradius frozen (max deviation)", np.max(np.abs(rad - R)), 1e-9)
# non-symmetric start: shrink one vertex slightly => genuine pulsation
u_p = u_sym.copy()
u_p[2:4] *= 0.98
Hp0, *_ = integrals4(u_p, Gam)
solp = solve_ivp(rhs4, (0.0, 2.0 * TWO_PI / omega4), u_p, args=(Gam,),
                 rtol=1e-13, atol=1e-14, max_step=0.02)
zp = solp.y.reshape(4, 2, -1)
radp = np.hypot(zp[1, 0], zp[1, 1])
sidep = np.hypot(zp[1, 0]-zp[2, 0], zp[1, 1]-zp[2, 1])
Hp, Pp, Qp, Ip = integrals4(solp.y[:, -1], Gam)
print(f"perturbed start: side length varies in [{sidep.min():.4f}, {sidep.max():.4f}] "
      f"(start {np.hypot(*(u_p[2:4]))*np.sqrt(3):.4f})  -> pulsation outside the symmetric class")
check_pos("pulsating regime: side length oscillates", sidep.max() - sidep.min(),
          0.01)
check("pulsating regime: H4 still conserved", Hp - Hp0, 1e-12)
check("pulsating regime: I4 conserved", Ip - integrals4(u_p, Gam)[3], 1e-12)

print()
print("=" * 72)
if failures:
    print("FAILED CHECKS:", failures)
    raise SystemExit(1)
print("ALL NUMERICAL CHECKS PASSED")
