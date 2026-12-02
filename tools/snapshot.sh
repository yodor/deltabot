#!/bin/bash
# Export every part, vitamin and assembly so two versions of the repo can be compared.
#   tools/snapshot.sh <outdir>            (run from the repo root)
#   python3 tools/snapshot_diff.py <before> <after>
# Assemblies/vitamins: CSG tree + echo (fast, exact text). Laser parts: SVG + DXF.
# Printed parts: STL (compared geometrically; OpenSCAD's triangle order varies).
set -e
O=$(realpath -m "$1"); mkdir -p "$O"
for f in parts/*.scad vitamins/*.scad assembly/*.scad; do
  n=$(echo "$f" | tr '/' '_' | sed 's/.scad$//')
  (cd "$(dirname "$f")" && openscad -o "$O/$n.csg" "$(basename "$f")" > "$O/$n.log" 2>&1 \
                        && openscad -o "$O/$n.echo" "$(basename "$f")" > /dev/null 2>&1)
done
for p in frame_plate effector_plate; do
  (cd parts && openscad -o "$O/$p.svg" $p.scad > /dev/null 2>&1 && openscad -o "$O/$p.dxf" $p.scad > /dev/null 2>&1)
done
for p in extruder_v2 hotend_mount_v2; do (cd parts && openscad -o "$O/$p.stl" $p.scad > /dev/null 2>&1); done
openscad -o "$O/report.echo" report.scad > /dev/null 2>&1 || true
echo "snapshot: $(ls "$O" | wc -l) files in $O"
