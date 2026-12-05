#!/usr/bin/env python3
"""Build the 3 tensioner parts from parts/tensioner.scad, compare them with Todor's
reference STLs, and check that the parts don't overlap each other or the 2020.

  python3 tools/tensioner_check.py            # after changing fits in config.scad
  python3 tools/tensioner_check.py --no-ref   # skip the reference comparison

Volumes in mm^3. "only in ref" / "only in scad" under ~5 = facet slivers (match).
With changed fits the comparison shows how much material moved - that's expected.
"""
import argparse, os, subprocess, tempfile
import numpy as np, trimesh

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
REF = {  # part: (reference file, its bottom z in the Tinkercad assembly)
    "track":  ("reference/level2/tensioner-track.stl", 101.5),
    "slider": ("reference/level2/tensioner-slider.stl", 101.5),
    "shelf":  ("reference/level2/tensioner-shelf.stl", 80.5),
}
p = argparse.ArgumentParser()
p.add_argument("--no-ref", action="store_true")
a = p.parse_args()

tmp = tempfile.mkdtemp()
parts = {}
for k in REF:
    out = os.path.join(tmp, k + ".stl")
    subprocess.run(["openscad", "-q", "-D", f'part="{k}"', "-o", out, os.path.join(ROOT, "parts/tensioner.scad")], check=True)
    parts[k] = trimesh.load(out)

if not a.no_ref:
    print(f"{'part':7s} {'ref vol':>9s} {'scad vol':>9s} {'only in ref':>12s} {'only in scad':>13s}")
    for k, (f, z0) in REF.items():
        r = trimesh.load(os.path.join(ROOT, f))
        T = np.eye(4); T[0, 0] = T[1, 1] = -1; T[:3, 3] = [98, -46.5, -z0]     # Tinkercad -> part frame
        r.apply_transform(T)
        d1 = trimesh.boolean.difference([r, parts[k]], engine="manifold").volume
        d2 = trimesh.boolean.difference([parts[k], r], engine="manifold").volume
        print(f"{k:7s} {r.volume:9.1f} {parts[k].volume:9.1f} {d1:12.2f} {d2:13.2f}")

ext = trimesh.creation.box(extents=[20, 20, 400]); ext.apply_translation([0, -10, 0])
print("\noverlaps (must be 0):")
for n, x, y in (("slider/track", "slider", "track"), ("slider/2020", "slider", None),
                ("track/2020", "track", None), ("shelf/2020", "shelf", None)):
    i = trimesh.boolean.intersection([parts[x], parts[y] if y else ext], engine="manifold").volume
    print(f"  {n:13s} {i:8.3f}")
