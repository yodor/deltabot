#!/usr/bin/env python3
"""Bed size vs frame size study (machine frame, mm, nozzle at the bed surface).

For a tower radius (centre -> 2020 axis) and a square bed:
  fit    - the bed corners must clear the tower obstacles: 2020 extrusion, MGN15
           rail and (optionally) the bottom corner brackets at the bed height;
  reach  - a nozzle position is reachable when the effector outline clears the
           extrusion + rail of every tower and every arm is at least --min-elev
           degrees above horizontal.
Reports the best bed offset (y) and how much of the bed is reachable.

  python3 tools/bed_study.py --tower-r 193.5 205 215 --bed 256
"""
import argparse
import numpy as np
from shapely.geometry import Polygon, box, Point
from shapely import affinity
from shapely.prepared import prep

p = argparse.ArgumentParser()
p.add_argument("--tower-r", nargs="+", type=float, default=[193.5])
p.add_argument("--bed", type=float, default=256)
p.add_argument("--bed-y", nargs="*", type=float, help="bed centre y values to try (default: scan)")
p.add_argument("--bracket-h", type=float, default=None,
               help="bed surface height above plate 2 (mm); omit = bed above the corner brackets")
p.add_argument("--margin", type=float, default=2.0)
p.add_argument("--min-elev", type=float, default=None, help="flattest allowed arm (deg); default = today's mesh area")
p.add_argument("--step", type=float, default=4.0)
p.add_argument("--arm-length", type=float, default=288.15)
a = p.parse_args()

TOWERS = [210, 330, 90]
L0, SP, E = 288.15, 70.0, 27.703         # today's arm length, spacing, effector joint offset
EDGE, TIP, ROUND = 34.806, 50.5, 4.0     # effector outline
STACK = 10 + 16 + 7 + 7.375              # 2020 half + MGN15 + carriage + ball offset


def effector_outline():
    big = 1000
    def tri(d, angs):
        P = box(-big, -big, big, big)
        for ang in angs:
            hp = box(-big, -big, d, big)              # x <= d
            P = P.intersection(affinity.rotate(hp, ang, origin=(0, 0)))
        return P
    o = tri(EDGE, TOWERS).intersection(tri(TIP, [t + 180 for t in TOWERS]))
    return o.buffer(-ROUND).buffer(ROUND)


EFF = effector_outline()


def bracket_profile(h):
    """bottom corner bracket at height h above plate 2: (inward reach from the tower axis, half width)"""
    zs = [1, 13, 25, 37, 49]
    reach = [31.5, 26.1, 14.1, 2.1, -9.9]
    half = [41.6, 41.6, 36.8, 29.9, 22.1]
    if h >= 50: return None
    return float(np.interp(h, zs, reach)), float(np.interp(h, zs, half))


def tower_obstacles(R, with_bracket):
    obs = []
    for ang in TOWERS:
        parts = [box(R - 10, -10, R + 10, 10),           # 2020
                 box(R - 20, -7.5, R - 10, 7.5)]         # MGN15 rail (15 wide, 10 high)
        if with_bracket is not None:
            reach, half = with_bracket
            parts.append(box(R - reach, -half, R + 20, half))
        for q in parts:
            obs.append(affinity.rotate(q, ang, origin=(0, 0)))
    return obs


def elev_min(px, py, DR, L):
    m = 90.0
    for ang in TOWERS:
        c, s = np.cos(np.radians(ang - 90)), np.sin(np.radians(ang - 90))
        for side in (-1, 1):
            jx, jy = side * SP / 2, E
            je = np.array([c * jx - s * jy, s * jx + c * jy])
            cy = DR + E
            jc = np.array([c * jx - s * cy, s * jx + c * cy]) - (px, py)
            d = np.linalg.norm(jc - je)
            if d >= L: return -90
            m = min(m, np.degrees(np.arccos(d / L)))
    return m


def reach_grid(R, xs, ys, L):
    DR = R - STACK - E
    obs = [prep(o.buffer(a.margin)) for o in tower_obstacles(R, None)]
    out = {}
    for x in xs:
        for y in ys:
            eff = affinity.translate(EFF, x, y)
            hit = any(o.intersects(eff) for o in obs)
            out[(x, y)] = (not hit, elev_min(x, y, DR, L))
    return out


# baseline: flattest arm inside today's mesh area on today's frame
if a.min_elev is None:
    xs = np.arange(-100, 100.01, a.step); ys = np.arange(-113, 87.01, a.step)
    base = reach_grid(193.5, xs, ys, L0)
    a.min_elev = min(v[1] for v in base.values())
    print(f"baseline: flattest arm inside today's mesh area (x +-100, y -113..87, tower 193.5): {a.min_elev:.1f} deg")

brk = None if a.bracket_h is None else bracket_profile(a.bracket_h)
print(f"arms {a.arm_length}, bed {a.bed:.0f} x {a.bed:.0f}, margin {a.margin}, bracket {'ignored (bed above it)' if brk is None else f'at {a.bracket_h} mm: reach {brk[0]:.1f}, half width {brk[1]:.1f}'}, min arm elevation {a.min_elev:.1f} deg")
print(" tower_r  delta_r  bed y range that fits   best y   reachable  reachable square  flattest arm (reachable)")
for R in a.tower_r:
    DR = R - STACK - E
    obs = [o.buffer(a.margin) for o in tower_obstacles(R, brk)]
    half = a.bed / 2
    yscan = a.bed_y if a.bed_y else np.arange(-60, 60.01, 1.0)
    fits = [y for y in yscan if not any(o.intersects(box(-half, y - half, half, y + half)) for o in obs)]
    if not fits:
        print(f" {R:7.1f}  {DR:7.2f}  bed does not fit"); continue
    best = None
    for y in ([np.median(fits)] if len(fits) > 1 else fits) + ([fits[0], fits[-1]] if len(fits) > 2 else []):
        xs = np.arange(-half, half + 0.01, a.step); ys = np.arange(y - half, y + half + 0.01, a.step)
        g = reach_grid(R, xs, ys, a.arm_length)
        ok = {k: v for k, v in g.items() if v[0] and v[1] >= a.min_elev}
        frac = len(ok) / len(g)
        # largest square, centred on the bed centre, fully reachable
        sq = 0
        for s in np.arange(a.step, a.bed + 0.01, a.step):
            pts = [k for k in g if abs(k[0]) <= s / 2 and abs(k[1] - y) <= s / 2]
            if all(k in ok for k in pts): sq = s
            else: break
        flat = min(v[1] for v in ok.values()) if ok else float("nan")
        if best is None or (frac, sq) > (best[1], best[2]): best = (y, frac, sq, flat)
    print(f" {R:7.1f}  {DR:7.2f}  {min(fits):6.1f} .. {max(fits):6.1f}       {best[0]:6.1f}   {100*best[1]:6.1f}%   {best[2]:6.0f} x {best[2]:<6.0f}    {best[3]:5.1f}")
