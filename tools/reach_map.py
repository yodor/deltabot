#!/usr/bin/env python3
"""Reach map of the bed: which nozzle positions are reachable and what blocks the rest.

Blocks: effector outline vs 2020 + MGN15 rail; flattest arm below --min-elev;
arms (6 mm rod, 12 x 36 cups at both ends) vs the belt strip on each tower
(radial >= tower r - --belt-inset, lateral band --belt-lat, full height); carriage floor: the
carriage cannot go below the belt tensioner (--tensioner-z/-h above plate 2), so
the arm's vertical drop is limited; arms vs the tensioner housing box; tool head
(effector plate, extruder stack, ducts — footprints from reference/ STLs, by
height) vs the tensioner housing box.
Heights are above the top of plate 2; --bed-z is the bed surface.

  python3 tools/reach_map.py --ball-extra 0 11 --png render/reach.png
"""
import argparse, numpy as np
from shapely.geometry import box
from shapely import affinity
from shapely.prepared import prep

p = argparse.ArgumentParser()
p.add_argument("--ball-extra", nargs="+", type=float, default=[0.0], help="extra ball standoff toward the centre")
p.add_argument("--tower-r", type=float, default=193.5)
p.add_argument("--arm-length", type=float, default=288.15)
p.add_argument("--bed", nargs=4, type=float, default=[-117.5, 117.5, -121.49, 113.51], metavar=("X0", "X1", "Y0", "Y1"))
p.add_argument("--min-elev", type=float, default=26.2)
p.add_argument("--belt-inset", type=float, default=35.0,
               help="belt inner side, measured inward from the 2020 centre (measured: 45 from the profile back -> 35; "
                    "belt 3 mm inside the MGN15 carriage face at 26)")
p.add_argument("--belt-lat", nargs=2, type=float, default=[-6.5, 6.5], help="belt strip lateral band (both runs, +/-5 + belt)")
p.add_argument("--no-belt", action="store_true")
p.add_argument("--bed-z", nargs="+", type=float, default=[None], help="bed surface above plate 2 (enables tensioner checks)")
p.add_argument("--tensioner-z", type=float, default=60.0, help="tensioner bottom (shelf) above plate 2")
p.add_argument("--tensioner-h", type=float, default=51.0, help="shelf + gap + track")
p.add_argument("--tensioner-r", type=float, default=152.0, help="tensioner front face radius (v2: 31.5 deep)")
p.add_argument("--tensioner-lat", type=float, default=14.0, help="housing half width")
p.add_argument("--tensioner-body", nargs=2, type=float, metavar=("FACE_R", "LAT"),
               help="optional stepped housing: wide body (face radius at today's frame, half width) behind a narrow "
                    "nose given by --tensioner-r / --tensioner-lat")
p.add_argument("--ball-above-carriage-bottom", type=float, default=13.5)
p.add_argument("--nozzle-to-joint", type=float, default=28.4 + 11.375, help="bed surface -> effector ball centre")
p.add_argument("--nozzle-to-effector", type=float, default=28.4, help="bed surface -> effector underside")
p.add_argument("--step", type=float, default=2.5)
p.add_argument("--png")
a = p.parse_args()

TOW, SP, E, EDGE, TIP, ROUND = [210, 330, 90], 70.0, 27.703, 34.806, 50.5, 4.0
L, R = a.arm_length, a.tower_r
STACK = 10 + 16 + 7 + 7.375


def outline():
    big = 1000
    def tri(d, angs):
        P = box(-big, -big, big, big)
        for g in angs: P = P.intersection(affinity.rotate(box(-big, -big, d, big), g, origin=(0, 0)))
        return P
    return tri(EDGE, TOW).intersection(tri(TIP, [g + 180 for g in TOW])).buffer(-ROUND).buffer(ROUND)


EFF = outline()


def toolhead_pieces():
    """(2D footprint, z_low, z_high) relative to the effector underside, from the reference STLs"""
    import os, trimesh
    from shapely.geometry import MultiPoint
    G = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "reference", "effector_group") + "/"
    T = np.eye(4); T[1, 3] = 10
    H = np.eye(4); H[:3, 3] = [16.13 - 72, -1.1 - 29.5 + 10, 62.4 - 75]
    def load(f, M=T):
        m = trimesh.load(G + f); m.apply_transform(M); return m
    up = [load(f) for f in ("hotend-mount.stl", "extruder-bottom.stl", "extruder-top.stl",
                            "extruder-lever.stl", "lever-holder.stl")]
    up.append(load("nema8-attachment-and-fan-holder.stl", H))
    mot = trimesh.creation.box(extents=[20.3, 20.3, 39.3]); mot.apply_translation([16.13, 8.9, 66.4 + 19.65]); up.append(mot)
    out = [(EFF, 0.0, 4.0)]
    for m in (trimesh.util.concatenate(up), load("fanduct-layers.stl"), load("fanduct-hotend.stl")):
        out.append((MultiPoint(m.vertices[:, :2]).convex_hull, float(m.bounds[0, 2]), float(m.bounds[1, 2])))
    return out
t = np.linspace(0, 1, 300)
RAD = np.where((t * L <= 36) | (t * L >= L - 36), 6.0, 3.0)


def classify(extra, bed_z=None):
    rc = R - STACK - extra
    if bed_z is not None:
        jz = bed_z + a.nozzle_to_joint                                        # effector ball height
        h_min = a.tensioner_z + a.tensioner_h + a.ball_above_carriage_bottom - jz
        tr = a.tensioner_r + (a.tower_r - 193.5)                              # housing moves with the tower
        zt0, zt1 = a.tensioner_z, a.tensioner_z + a.tensioner_h
        eff_z = bed_z + a.nozzle_to_effector                                  # effector underside above plate 2
        pieces = [(prep_poly, zl, zh) for prep_poly, zl, zh in TOOL
                  if eff_z + zh > zt0 - 1 and eff_z + zl < zt1 + 1]          # height overlaps the housing
        hboxes = [(tr, a.tensioner_lat)]                                       # (face radius, half width)
        if a.tensioner_body: hboxes.append((a.tensioner_body[0] + (a.tower_r - 193.5), a.tensioner_body[1]))
        housings = [affinity.rotate(box(fr, -hl, R + 10, hl), g, origin=(0, 0)).buffer(1.0)
                    for g in TOW for fr, hl in hboxes]
    rails = [prep(affinity.rotate(q, g, origin=(0, 0)).buffer(2.0)) for g in TOW
             for q in (box(R - 10, -10, R + 10, 10), box(R - 20, -7.5, R - 10, 7.5))]
    xs = np.arange(a.bed[0], a.bed[1] + 1e-9, a.step); ys = np.arange(a.bed[2], a.bed[3] + 1e-9, a.step)
    C = np.zeros((len(ys), len(xs)), int)
    for j, y in enumerate(ys):
        for i, x in enumerate(xs):
            code = 0
            for g in TOW:
                u = np.array([np.cos(np.radians(g)), np.sin(np.radians(g))]); v = np.array([-u[1], u[0]])
                for sd in (-1, 1):
                    er, el = x * u[0] + y * u[1] + E, x * v[0] + y * v[1] + sd * SP / 2
                    d = np.hypot(rc - er, sd * SP / 2 - el)
                    if d >= L or np.degrees(np.arccos(d / L)) < a.min_elev: code = max(code, 1)
                    if bed_z is not None and d < L:
                        h = np.sqrt(L * L - d * d)
                        if h < h_min: code = max(code, 4)                     # carriage would sit on the tensioner
                        z = jz + t * h                                         # arm points vs housing box
                        rad, lat = er + t * (rc - er), el + t * (sd * SP / 2 - el)
                        inz = (z >= a.tensioner_z - 6) & (z <= a.tensioner_z + a.tensioner_h + 6)
                        for fr, hl in hboxes:
                            dr = np.maximum(fr - rad, 0); dl = np.maximum(np.abs(lat) - hl, 0)
                            if ((np.hypot(dr, dl) - RAD < 1) & inz).any(): code = max(code, 5)
                    if not a.no_belt:
                        rad, lat = er + t * (rc - er), el + t * (sd * SP / 2 - el)
                        dr = np.maximum(R - a.belt_inset - rad, 0)
                        dl = np.maximum(np.maximum(a.belt_lat[0] - lat, lat - a.belt_lat[1]), 0)
                        near = np.hypot(dr, dl) - RAD < 1
                        if bed_z is not None and d < L:      # belt only exists above the idler
                            near &= (jz + t * np.sqrt(L * L - d * d)) >= a.tensioner_z + a.tensioner_h / 2
                        if near.any(): code = max(code, 2)
            if any(o.intersects(affinity.translate(EFF, x, y)) for o in rails): code = 3
            if bed_z is not None and code == 0:
                if any(hb.intersects(affinity.translate(pc, x, y)) for pc, _, _ in pieces for hb in housings): code = 6
            C[j, i] = code
    return xs, ys, C


names = ["reachable", "arm flatter than limit", "arm/cup touches belt strip", "effector hits rail/extrusion",
         "carriage would go below the tensioner", "arm touches tensioner housing", "tool head touches tensioner housing"]
TOOL = toolhead_pieces() if a.bed_z != [None] else []
res = []
for bz in a.bed_z:
    for extra in a.ball_extra:
        xs, ys, C = classify(extra, bz)
        res.append((extra, bz, xs, ys, C))
        counts = {names[k]: f"{100 * (C == k).mean():.1f}%" for k in range(7) if (C == k).any()}
        ok = C == 0
        mid = ok[np.argmin(abs(ys - (a.bed[2] + a.bed[3]) / 2))]
        xspan = f"x {xs[mid].min():.0f}..{xs[mid].max():.0f}" if mid.any() else "none"
        col = ok[:, np.argmin(abs(xs))]
        yspan = f"y {ys[col].min():.0f}..{ys[col].max():.0f}" if col.any() else "none"
        print(f"bed z {bz}, ball offset +{extra:g} (delta_radius {R - STACK - extra - E:.1f}): "
              f"centre row {xspan}, centre column {yspan} | {counts}")
if a.png:
    import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
    from matplotlib.colors import ListedColormap
    import matplotlib.patches as mp
    cols = ['#cfe8cf', '#f4c542', '#e0703a', '#8b1e1e', '#6a7fdb', '#b05cc9', '#3a9d8f']
    fig, axs = plt.subplots(1, len(res), figsize=(8 * len(res), 8), squeeze=False)
    for ax, (extra, bz, xs, ys, C) in zip(axs[0], res):
        ax.imshow(C, origin='lower', extent=[xs[0], xs[-1], ys[0], ys[-1]], cmap=ListedColormap(cols), vmin=0, vmax=6)
        for g in TOW: ax.plot(R * np.cos(np.radians(g)), R * np.sin(np.radians(g)), 'ks', ms=9)
        ax.add_patch(plt.Rectangle((a.bed[0], a.bed[2]), a.bed[1] - a.bed[0], a.bed[3] - a.bed[2], fill=False, ec='k'))
        ax.set_xlim(-R - 10, R + 10); ax.set_ylim(-150, R + 25); ax.set_aspect('equal'); ax.grid(lw=.3)
        ax.set_title(f"ball +{extra:g} mm, bed {bz} above plate 2: {100 * (C == 0).mean():.1f}% reachable", fontsize=11)
    axs[0][-1].legend(handles=[mp.Patch(color=c, label=n) for c, n in zip(cols, names)], loc='upper right')
    fig.savefig(a.png, dpi=70, bbox_inches='tight')
