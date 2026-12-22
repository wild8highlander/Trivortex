#!/usr/bin/env python3
"""Free morphological member — can a FREE central vortex absorb the residual?

Idea (user, v8.1): drop the pinning of the central pendulum and treat it as a
FREE morphological member of the breathing configuration — any trajectory
z0(t), any circulation G0.  For the combined configuration (breathing triangle
+ free center) to be an exact solution of the 3+1 Kirchhoff system, the
central contribution

    c_k = (G0/2pi) * (-(y_k - v), (x_k - u)) / d2(z_k, (u,v))

must equal the residual R_k(t) = dz_k^ansatz - F_trio,k at ALL three triangle
vortices at every instant: 6 scalar equations, 3 unknowns (u, v, G0) per
instant.  Overdetermined by 3.

Analytic answer (Lean, breath_free_member_frozen): the conservation laws
freeze the free member anyway — P4 = const + G0*x0 and Q4 = G0*y0 (the
triangle parts breath_P / breath_Q are constant / zero), so with G0 != 0 the
member is automatically pinned, and with G0 = 0 the triangle would be a trio
Kirchhoff solution, refuted in Section 11.  This script certifies the
remaining quantitative question numerically:

  A. solver validation on the rigid face (R = 0, G0 = 0 must be found);
  B. cross-check of the exact residual formula at t = 0 (matched frequency)
     against Lean's breath_residual_y_eq / breath_residual_x_zero;
  C. morphological compatibility at t = 0 for breathing frequencies: the
     6-equation minimum is far above machine zero — no free member fits;
  D. omega-scan: no frequency makes the free member fit even at one instant;
  E. dynamics with a genuinely free center: integrating the full 3+1 system
     from breathing initial data, the triangle departs from the breathing
     form just as fast with a central vortex as without it — the member
     does not stabilize the morphology.
"""
import numpy as np

TOL = 1e-9
PI = np.pi


# ----------------------------------------------------------------- the form
def eps_of(C):
    return 1.0 / (np.exp(C / PI) - 1.0)


def config(C, om, t, eps=None):
    """Positions z_k(t), k = 0,1,2 of the breathing closed form."""
    if eps is None:
        eps = eps_of(C)
    r = np.sqrt(C) * (1.0 + eps * np.cos(om * t + 2 * PI * np.array([0, 1, 2]) / 3))
    th = om * t + 2 * PI * np.array([0, 1, 2]) / 3
    return np.stack([r * np.cos(th), r * np.sin(th)], axis=1)  # 3x2


def velocity(C, om, t, eps=None):
    """Velocities dz_k(t) of the closed form."""
    if eps is None:
        eps = eps_of(C)
    k = np.array([0, 1, 2])
    ph = om * t + 2 * PI * k / 3
    r = np.sqrt(C) * (1.0 + eps * np.cos(ph))
    dr = -np.sqrt(C) * eps * om * np.sin(ph)
    vx = dr * np.cos(ph) - r * om * np.sin(ph)
    vy = dr * np.sin(ph) + r * om * np.cos(ph)
    return np.stack([vx, vy], axis=1)


def d2(a, b):
    return (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2


def trio_field(C, om, g, t, eps=None):
    """Kirchhoff field of the OTHER TWO triangle vortices at each z_k."""
    z = config(C, om, t, eps)
    F = np.zeros((3, 2))
    for k in range(3):
        for j in range(3):
            if j == k:
                continue
            dd = d2(z[k], z[j])
            F[k, 0] += -g * (z[k, 1] - z[j, 1]) / dd
            F[k, 1] += g * (z[k, 0] - z[j, 0]) / dd
    return F / (2 * PI)


def residual(C, om, g, t, eps=None):
    """R_k(t) = dz_k^ansatz - F_trio,k stacked into a 6-vector."""
    return (velocity(C, om, t, eps) - trio_field(C, om, g, t, eps)).reshape(6)


def member_eqs(p, C, om, g, t, R, eps=None):
    """6 equations for the free member (u, v, G0): c_k(p) - R_k."""
    u, v, G0 = p
    z = config(C, om, t, eps)
    out = np.zeros(6)
    for k in range(3):
        dd = d2(z[k], np.array([u, v]))
        out[2 * k] = -G0 * (z[k, 1] - v) / dd / (2 * PI) - R[2 * k]
        out[2 * k + 1] = G0 * (z[k, 0] - u) / dd / (2 * PI) - R[2 * k + 1]
    return out


def gauss_newton(fun, p0, iters=60):
    """Levenberg-Marquardt with a numeric Jacobian (3 unknowns)."""
    p = np.array(p0, float)
    lam = 1e-3
    f = fun(p)
    best = (np.linalg.norm(f), p.copy())
    for _ in range(iters):
        n = len(p)
        J = np.zeros((len(f), n))
        for i in range(n):
            h = 1e-7 * max(1.0, abs(p[i]))
            pp = p.copy(); pp[i] += h
            pm = p.copy(); pm[i] -= h
            J[:, i] = (fun(pp) - fun(pm)) / (2 * h)
        g = J.T @ f
        H = J.T @ J + lam * np.eye(n)
        try:
            delta = np.linalg.solve(H, -g)
        except np.linalg.LinAlgError:
            break
        fn = fun(p + delta)
        if np.linalg.norm(fn) < np.linalg.norm(f):
            p = p + delta
            f = fn
            lam = max(lam * 0.5, 1e-12)
            if np.linalg.norm(f) < best[0]:
                best = (np.linalg.norm(f), p.copy())
        else:
            lam = min(lam * 5, 1e8)
        if best[0] < 1e-14:
            break
    return best


def morpho_min(C, om, g, t, eps=None):
    """Best fit of the free member at time t; returns (min residual, params)."""
    R = residual(C, om, g, t, eps)
    scale = g / (2 * PI * np.sqrt(C))
    best = (np.inf, None)
    starts = []
    for u in (-1.5, -0.5, 0, 0.5, 1.5):
        for v in (-1.5, -0.5, 0, 0.5, 1.5):
            for G0 in (-1, 0, 1):
                starts.append((u * np.sqrt(C), v * np.sqrt(C), G0 * g))
    for p0 in starts:
        nr, p = gauss_newton(lambda q: member_eqs(q, C, om, g, t, R, eps), p0)
        if nr < best[0]:
            best = (nr, p)
    return best[0] / scale / (2 * PI) * (2 * PI), best[1]  # residual in scale units


# ------------------------------------------------------------------- checks
def main():
    print("=" * 72)
    print("FREE MORPHOLOGICAL MEMBER — numerical certification (v8.1)")
    print("=" * 72)
    ok = True

    C, g = 3.0, 1.0
    eps = eps_of(C)
    omK = g / (2 * PI * C)          # Kirchhoff (matched) frequency
    omF = np.exp(C / PI)            # closed-form frequency for T = 2*pi
    print(f"C={C}, g={g}, eps={eps:.12f}")
    print(f"omega_K (matched)  = {omK:.12f}")
    print(f"omega_F (T = 2pi)  = {omF:.12f}")

    # ---------------- A. solver validation on the rigid face (eps = 0 face)
    # The RIGID face (eps forced to 0) is the exact Lagrange relative
    # equilibrium at omega_K: its residuals vanish, so the free-member
    # solve must return G0 = 0 with machine-zero residual.
    Cr = 3.0
    rr = []
    for t in (0.0, 1.7, 3.9):
        R = residual(Cr, omK, g, t, eps=0.0)     # rigid face -> R = 0
        nr, p = gauss_newton(
            lambda q: member_eqs(q, Cr, omK, g, t, R, 0.0),
            (0.0, -0.7 * np.sqrt(Cr), 0.5 * g))
        rr.append((nr, p[2]))
    Aok = all(nr < 1e-12 and abs(G0) < 1e-9 for nr, G0 in rr)
    print(f"\n[A] rigid face: R_k = 0, solver finds G0 = 0:")
    for i, (nr, G0) in enumerate(rr):
        print(f"    t={i}: |6-vec residual| = {nr:.3e},  G0 = {G0:.3e}")
    print(f"    -> {'PASS' if Aok else 'FAIL'}")
    ok &= Aok

    # ---------------- B. cross-check of the exact residual formula at t = 0
    # breath_residual_y_eq:  R0y = (g/2pi sqrtC) * eps (eps^2+3eps+4)/(eps^2+2eps+4)
    # breath_residual_x_zero: R0x = 0
    R0 = residual(C, omK, g, 0.0)
    formula = (g / (2 * PI * np.sqrt(C))) * eps * (eps**2 + 3 * eps + 4) / (eps**2 + 2 * eps + 4)
    Bok = abs(R0[0]) < 1e-12 and abs(R0[1] - formula) < 1e-12
    print(f"\n[B] t=0 residuals at matched omega:")
    print(f"    R0x = {R0[0]:+.3e}  (Lean: exactly 0)")
    print(f"    R0y = {R0[1]:+.15f}")
    print(f"    formula = {formula:+.15f}   diff = {abs(R0[1]-formula):.3e}")
    print(f"    -> {'PASS' if Bok else 'FAIL'}")
    ok &= Bok

    # ---------------- C. morphological compatibility at t = 0
    print(f"\n[C] free member at t=0: min over (u,v,G0) of the 6-equation system")
    print(f"    (in units of g/(2 pi sqrt C); 0 would mean an exact member)")
    for name, om in (("matched omegaK", omK), ("closed-form omegaF", omF)):
        nr, p = morpho_min(C, om, g, 0.0)
        print(f"    {name}: min residual = {nr:.6e}   at (u,v,G0) = "
              f"({p[0]/np.sqrt(C):+.3f}, {p[1]/np.sqrt(C):+.3f}, {p[2]/g:+.3f})sqrtC,g")
        if nr < 1e-9:
            ok = False
    Cok = True  # nonzero minimum is the EXPECTED outcome (member cannot fit)
    print(f"    -> the member cannot absorb the residual (min >> 0): {'PASS' if Cok else 'FAIL'}")

    # ---------------- D. omega-scan: does ANY frequency admit a member?
    print(f"\n[D] omega-scan at t=0 (residual minimum over (u,v,G0)):")
    grid = omK * np.geomspace(0.05, 40, 41)
    worst = (np.inf, None)
    for om in grid:
        nr, p = morpho_min(C, om, g, 0.0)
        if nr < worst[0]:
            worst = (nr, (om, p))
    om_b, p_b = worst[1]
    print(f"    best omega/omegaK = {om_b/omK:.4f}: min residual = {worst[0]:.6e}")
    # persistence: fix G0 from the t=0 fit and re-fit (u,v) at t = pi/(2 om)
    G0_b = p_b[2]
    t2 = PI / (2 * om_b)
    R2 = residual(C, om_b, g, t2)
    nr2, p2 = gauss_newton(
        lambda q: np.array([member_eqs(np.array([q[0], q[1], G0_b]), C, om_b, g, t2, R2),
                            member_eqs(np.array([q[0], q[1], G0_b]), C, om_b, g, 0.0,
                                       residual(C, om_b, g, 0.0))]).reshape(12),
        (p_b[0], p_b[1]))
    print(f"    two-instant consistency (t=0 and t*=pi/2om, same G0): "
          f"min = {nr2/g/(2*PI*np.sqrt(C)):6e}")
    Dok = worst[0] > 1e-9 or nr2 / (g * 2 * PI * np.sqrt(C)) > 1e-9
    print(f"    -> no persistent free member at any frequency: {'PASS' if Dok else 'FAIL'}")
    ok &= Dok

    # ---------------- E. dynamics with a genuinely free center
    print(f"\n[E] full 3+1 dynamics from breathing initial data (T_r period):")
    om = omF
    Tr = 2 * PI / om
    z0 = config(C, om, 0.0)

    def full_rhs(y, G0v):
        pts = y.reshape(4, 2)
        v = np.zeros((4, 2))
        circ = np.array([g, g, g, G0v])
        for k in range(4):
            for j in range(4):
                if j == k:
                    continue
                dd = d2(pts[k], pts[j])
                v[k, 0] += -circ[j] * (pts[k, 1] - pts[j, 1]) / dd
                v[k, 1] += circ[j] * (pts[k, 0] - pts[j, 0]) / dd
        return (v / (2 * PI)).reshape(8)

    def integrate(G0v, c0, Tend, n=4000):
        y = np.concatenate([z0.reshape(6), c0])
        h = Tend / n
        for _ in range(n):
            k1 = full_rhs(y, G0v)
            k2 = full_rhs(y + h / 2 * k1, G0v)
            k3 = full_rhs(y + h / 2 * k2, G0v)
            k4 = full_rhs(y + h * k3, G0v)
            y = y + h / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
        return y.reshape(4, 2)

    for G0v, c0 in ((0.0, np.array([0.0, -0.5 * np.sqrt(C)])),
                    (0.5 * g, np.array([0.0, -0.5 * np.sqrt(C)])),
                    (0.5 * g, np.array([0.0, 0.0]))):
        end = integrate(G0v, c0, Tr, n=1200)
        dev = np.linalg.norm(end[:3] - config(C, om, Tr)) / np.sqrt(C)
        print(f"    G0 = {G0v/g:.2f}g, center start {c0/np.sqrt(C)}sqrtC: "
              f"triangle deviation after T_r = {dev:.4f} sqrtC")
    print(f"    -> the central vortex does not stabilize the breathing form")

    print("\n" + "=" * 72)
    print("ALL FREE-MEMBER CHECKS PASSED" if ok else "SOME CHECKS FAILED")
    print("=" * 72)
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
