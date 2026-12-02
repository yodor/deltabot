#!/usr/bin/env python3
"""Bigger frame + longer arms study: runs reach_map.py for tower radius / arm length / bed size
combinations, picks the best bed centre, and prints reach, centred square and build-height loss.

  python3 tools/scale_study.py --arms 360 --tower-r 220 227.5 --bed 235 256 [--slim] [--png out.png]
"""
import argparse, contextlib, io, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
p = argparse.ArgumentParser()
p.add_argument("--arms", nargs="+", type=float, default=[360.0])
p.add_argument("--tower-r", nargs="+", type=float, default=[227.5])
p.add_argument("--bed", nargs="+", type=float, default=[235.0, 256.0])
p.add_argument("--bed-cy", nargs="+", type=float, default=[0.0, 3.0, 6.0, 9.0], help="bed centre y values to try")
p.add_argument("--slim", action="store_true", help="slim tensioner: nose 29.5 deep +/-9 on a 20 deep body")
p.add_argument("--min-elev", type=float, default=26.2)
p.add_argument("--step", type=float, default=2.5)
p.add_argument("--png")
a = p.parse_args()

E, STACK = 27.703, 10 + 16 + 7 + 7.375
SLIM = ["--tensioner-r", "154", "--tensioner-lat", "9", "--tensioner-body", "163.5", "14"]


def reach(R, L, sz, cy):
    sys.argv = ["reach_map.py", "--step", str(a.step), "--ball-extra", "0", "--bed-z", "25", "--tower-r", str(R),
                "--arm-length", str(L), "--min-elev", str(a.min_elev),
                "--bed", str(-sz / 2), str(sz / 2), str(cy - sz / 2), str(cy + sz / 2)] + (SLIM if a.slim else [])
    g = {"__name__": "reach", "__file__": os.path.join(HERE, "reach_map.py")}
    with contextlib.redirect_stdout(io.StringIO()):
        exec(open(g["__file__"]).read(), g)
    xs, ys, C = g["res"][0][2:]
    return xs, ys, C, g["names"]


def centre_drop(R, L):
    dr = R - STACK - E
    return np.sqrt(L * L - dr * dr)


H0 = centre_drop(193.5, 288.15)
maps = []
print(f"{'arms':>5} {'tower r':>7} {'plate +':>7} {'bed':>4} {'cy':>5} {'reach':>6} {'square':>6} {'height loss':>11}  blockers %")
for L in a.arms:
    for R in a.tower_r:
        for sz in a.bed:
            best = None
            for cy in a.bed_cy:
                xs, ys, C, names = reach(R, L, sz, cy)
                if best is None or (C == 0).mean() > (best[3] == 0).mean():
                    best = (cy, xs, ys, C)
            cy, xs, ys, C = best
            ok = C == 0
            X, Y = np.meshgrid(xs, ys)
            sq = 0
            for s in np.arange(100, sz + 1, 5):
                if ok[(abs(X) <= s / 2) & (abs(Y - cy) <= s / 2)].all(): sq = s
                else: break
            blk = {names[k]: round(100 * (C == k).mean(), 1) for k in range(1, 7) if (C == k).any()}
            print(f"{L:5.0f} {R:7.1f} {2 * np.cos(np.radians(30)) * (R - 193.5):7.0f} {sz:4.0f} {cy:5.1f} "
                  f"{100 * ok.mean():5.1f}% {sq:6.0f} {centre_drop(R, L) - H0:11.1f}  {blk}", flush=True)
            maps.append((f"arms {L:.0f}, tower r {R}, bed {sz:.0f}: {100 * ok.mean():.1f}%", R, sz, cy, xs, ys, C, names))

if a.png:
    import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
    from matplotlib.colors import ListedColormap; import matplotlib.patches as mp
    cols = ['#cfe8cf', '#f4c542', '#e0703a', '#8b1e1e', '#6a7fdb', '#b05cc9', '#3a9d8f']
    fig, axs = plt.subplots(1, len(maps), figsize=(7.5 * len(maps), 7.5), squeeze=False)
    for ax, (lab, R, sz, cy, xs, ys, C, names) in zip(axs[0], maps):
        ax.imshow(C, origin='lower', extent=[xs[0], xs[-1], ys[0], ys[-1]], cmap=ListedColormap(cols), vmin=0, vmax=6)
        for t in (210, 330, 90): ax.plot(R * np.cos(np.radians(t)), R * np.sin(np.radians(t)), 'ks', ms=9)
        ax.add_patch(plt.Rectangle((-sz / 2, cy - sz / 2), sz, sz, fill=False, ec='k'))
        ax.set_xlim(-R - 15, R + 15); ax.set_ylim(-R * 0.6, R + 15); ax.set_aspect('equal'); ax.grid(lw=.3)
        ax.set_title(lab, fontsize=11)
    axs[0][-1].legend(handles=[mp.Patch(color=c, label=n) for c, n in zip(cols, names)], loc='upper right', fontsize=8)
    fig.savefig(a.png, dpi=65, bbox_inches='tight')
