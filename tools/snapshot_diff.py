#!/usr/bin/env python3
"""Compare two snapshots made by tools/snapshot.sh. Text files must match exactly;
STL files must match geometrically (needs numpy + trimesh + manifold3d)."""
import sys, os, filecmp
a, b = sys.argv[1], sys.argv[2]
bad = 0
for n in sorted(set(os.listdir(a)) | set(os.listdir(b))):
    pa, pb = os.path.join(a, n), os.path.join(b, n)
    if not (os.path.exists(pa) and os.path.exists(pb)):
        print(f"MISSING  {n}"); bad += 1; continue
    if filecmp.cmp(pa, pb, shallow=False):
        continue
    if n.endswith(".stl"):
        import trimesh
        A, B = trimesh.load(pa), trimesh.load(pb)
        d = (trimesh.boolean.difference([A, B], engine="manifold").volume
             + trimesh.boolean.difference([B, A], engine="manifold").volume)
        if d < 1e-3:
            continue
        print(f"CHANGED  {n}  (geometry differs by {d:.3f} mm3)")
    else:
        print(f"CHANGED  {n}")
    bad += 1
print("no differences" if not bad else f"{bad} file(s) differ")
sys.exit(1 if bad else 0)
