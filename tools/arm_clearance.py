#!/usr/bin/env python3
"""Arm clearance check: the six MagBall arms against a box on the effector.

Sweeps the effector over the print area (default: the 235x235 bed), solves each arm's direction from the
parallelogram geometry, and reports the closest approach of any arm (6 mm rod with
12 x 36 mm magnet cups at the effector end) to the box. Effector frame, mm; Z0 = underside of
the effector plate (as in config.scad).

  python3 tools/arm_clearance.py --box 6.1 -30.9 5.35 26.4 -10.6 44.65
  python3 tools/arm_clearance.py --stl part1.stl part2.stl
"""
import argparse
import numpy as np

p = argparse.ArgumentParser()
p.add_argument("--box", nargs=6, type=float, metavar=("X0", "Y0", "Z0", "X1", "Y1", "Z1"))
p.add_argument("--stl", nargs="+", help="check real meshes instead of a box (machine frame)")
p.add_argument("--arm-length", type=float, default=288.15)
p.add_argument("--spacing", type=float, default=70.0)
p.add_argument("--effector-offset", type=float, default=27.703)
p.add_argument("--delta-radius", type=float, default=125.04, help="Klipper delta_radius")
p.add_argument("--joint-z", type=float, default=11.4, help="ball centre above the effector underside (4 plate + 7.4)")
p.add_argument("--rod-r", type=float, default=3.0, help="carbon rod radius")
p.add_argument("--cup-r", type=float, default=6.0, help="magnet cup radius")
p.add_argument("--cup-len", type=float, default=36.0, help="cup length from the ball centre")
p.add_argument("--area", nargs="+", type=float, default=[-117.5, 117.5, -130.5, 104.5],
               help="x0 x1 y0 y1 (rectangle, default: 235x235 bed centred at y -13) or a single radius")
p.add_argument("--step", type=float, default=5.0)
a = p.parse_args()

TOWERS = [210, 330, 90]
if a.stl:
    import trimesh
    meshes = [trimesh.load(f) for f in a.stl]
    PTS = np.vstack([np.vstack([m.vertices, m.sample(4000)]) for m in meshes])
    def clearance(A, u):          # points to the arm segment, minus the arm radius profile
        tt = np.clip((PTS - A) @ u, 0, REACH)
        d = np.linalg.norm(PTS - (A + tt[:, None] * u), axis=1)
        return (d - np.where(tt <= a.cup_len, a.cup_r, a.rod_r)).min()
else:
    lo, hi = np.array(a.box[:3]), np.array(a.box[3:])
    def clearance(A, u):
        pts = A + t * (u * REACH)
        return (np.linalg.norm(np.maximum(np.maximum(lo - pts, 0), pts - hi), axis=1) - rad).min()
REACH = 150.0
t = np.linspace(0, 1, 600)
rad = np.where(t * REACH <= a.cup_len, a.cup_r, a.rod_r)   # cup near the effector ball, then rod
t = t[:, None]
if len(a.area) == 1:
    inside = lambda x, y: x * x + y * y <= a.area[0] ** 2
    xs = ys = np.arange(-a.area[0], a.area[0] + 1e-9, a.step)
else:
    inside = lambda x, y: True
    xs = np.arange(a.area[0], a.area[1] + 1e-9, a.step)
    ys = np.arange(a.area[2], a.area[3] + 1e-9, a.step)


def rot(deg):
    c, s = np.cos(np.radians(deg)), np.sin(np.radians(deg))
    return np.array([[c, -s], [s, c]])


rows = []
for ex in xs:
    for ey in ys:
        if not inside(ex, ey):
            continue
        worst = (1e9, None)
        for tw in TOWERS:
            R = rot(tw - 90)
            for side in (-1, 1):
                je = R @ np.array([side * a.spacing / 2, a.effector_offset])
                jc = R @ np.array([side * a.spacing / 2, a.delta_radius + a.effector_offset]) - (ex, ey)
                h2 = a.arm_length ** 2 - np.sum((jc - je) ** 2)
                if h2 <= 0:
                    continue
                v = np.array([*(jc - je), np.sqrt(h2)])
                d = clearance(np.array([*je, a.joint_z]), v / np.linalg.norm(v))
                if d < worst[0]:
                    worst = (d, (tw, side))
        rows.append((ex, ey, worst[0], *worst[1]))

M = np.array(rows)
bad = M[M[:, 2] < 1.0]
i = M[:, 2].argmin()
print(f"min clearance {M[i, 2]:.1f} mm at effector ({M[i, 0]:.0f}, {M[i, 1]:.0f}), tower {int(M[i, 3])} arm {'+' if M[i, 4] > 0 else '-'}")
print(f"positions with < 1 mm clearance: {100 * len(bad) / len(M):.1f}% of the area")
if len(bad):
    print(f"  effector x {bad[:, 0].min():.0f}..{bad[:, 0].max():.0f}, y {bad[:, 1].min():.0f}..{bad[:, 1].max():.0f}")
